import unittest
import tempfile
from pathlib import Path

import generate_lua_bindings as generator


class BindingGeneratorTests(unittest.TestCase):
    def test_manifest_runtime_modules_generate_native_and_lua_preload_entries(self):
        runtime = {
            "id": "network",
            "lua_modules": [{"name": "socket.http", "file": "http.lua"}],
            "native_modules": [{"name": "socket.core", "symbol": "luaopen_socket_core"}],
        }
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "http.lua").write_text("return { request = function() end }", encoding="utf-8")
            header, source = generator.render_runtime_module_sources(runtime, root)
        self.assertIn("SeleneRegisterNetworkModules", header)
        self.assertIn("luaopen_socket_core", source)
        self.assertIn("socket.core", source)
        self.assertIn("socket.http", source)
        self.assertIn("luaL_loadbuffer", source)
        self.assertIn("selene_preload_socket_http", source)

    def test_runtime_module_generation_fails_for_missing_source(self):
        runtime = {
            "id": "network",
            "lua_modules": [{"name": "socket", "file": "socket.lua"}],
            "native_modules": [],
        }
        with tempfile.TemporaryDirectory() as temporary:
            with self.assertRaises(RuntimeError):
                generator.render_runtime_module_sources(runtime, Path(temporary))

    def test_rlparser_json_decodes_legacy_windows_1252_comments(self):
        raw = b'{"description":"caf' + bytes([0xE6]) + b'"}'
        data = generator.decode_rlparser_json(raw, Path("rlgl.json"))
        self.assertEqual(data["description"], "café")

    def test_rlparser_json_preserves_valid_utf8(self):
        raw = '{"description":"café"}'.encode("utf-8")
        data = generator.decode_rlparser_json(raw, Path("raylib.json"))
        self.assertEqual(data["description"], "café")

    def test_rlparser_json_still_rejects_invalid_json(self):
        with self.assertRaises(RuntimeError):
            generator.decode_rlparser_json(b'{invalid}', Path("rlgl.json"))

    def test_numeric_macro_inventory_ignores_function_macros(self):
        source = """
#define B2_LIMIT 16
#define B2_NEGATIVE (-3)
#define B2_FUNCTION(x) ((x) + 1)
#define B2_COMMENTED 8 // inline note
"""
        values = generator.manifest_numeric_macros(source)
        self.assertEqual(values["B2_LIMIT"], "16")
        self.assertEqual(values["B2_NEGATIVE"], "-3")
        self.assertEqual(values["B2_COMMENTED"], "8")
        self.assertNotIn("B2_FUNCTION", values)

    def test_numeric_macro_inventory_resolves_integer_expressions(self):
        source = """
#define B3_SHAPE_POWER 5
#define B3_CHILD_POWER (64 - 2 * B3_SHAPE_POWER)
#define B3_MAX_CHILD_SHAPES (1 << B3_CHILD_POWER)
"""
        values = generator.manifest_numeric_macros(source)
        self.assertEqual(values["B3_SHAPE_POWER"], "5")
        self.assertEqual(values["B3_CHILD_POWER"], "54")
        self.assertEqual(values["B3_MAX_CHILD_SHAPES"], str(1 << 54))

    def test_object_macro_inventory_excludes_code_macros(self):
        source = """
#define B2_HUGE (100000.0f * b2_lengthUnitsPerMeter)
#define B2_NULL_INDEX (-1)
#define B2_NULL_ID { 0 }
#define B2_IS_NULL(id) ((id).index1 == 0)
#define B2_API BOX2D_EXPORT
#define B2_VERSION_STRING "3.1.0"
#define B2_VERSION B2_VERSION_STRING
"""
        values = generator.manifest_object_macros(source)
        self.assertIn("B2_HUGE", values)
        self.assertIn("B2_NULL_INDEX", values)
        self.assertNotIn("B2_NULL_ID", values)
        self.assertNotIn("B2_IS_NULL", values)
        self.assertNotIn("B2_API", values)
        string_names = generator.manifest_string_macro_names(values)
        self.assertIn("B2_VERSION_STRING", string_names)
        self.assertIn("B2_VERSION", string_names)

    def test_declaration_splitter_keeps_types_and_drops_inline_bodies(self):
        source = """
typedef struct b2Vec2 { float x; float y; } b2Vec2;
typedef enum b2BodyType { b2_staticBody = 0, b2_dynamicBody = 2 } b2BodyType;
static inline b2Vec2 b2Add(b2Vec2 a, b2Vec2 b) { return a; }
B2_API b2Vec2 b2World_GetPosition(void);
"""
        declarations = generator.split_manifest_declarations(source)
        self.assertEqual(len(declarations), 2)
        self.assertTrue(declarations[0].startswith("typedef struct b2Vec2"))
        self.assertTrue(declarations[1].startswith("typedef enum b2BodyType"))

    def test_enum_expression_evaluator_handles_bitwise_flags(self):
        value = generator.evaluate_manifest_integer_expression(
            "b3_flatEdge1 | b3_flatEdge2 | 0x04",
            {"b3_flatEdge1": 0x11, "b3_flatEdge2": 0x22},
        )
        self.assertEqual(value, 0x37)

    def test_enum_expression_evaluator_handles_implicit_symbol_values(self):
        value = generator.evaluate_manifest_integer_expression(
            "0x01 << 4",
            {},
        )
        self.assertEqual(value, 16)

    def test_enum_expression_evaluator_preserves_negative_values(self):
        self.assertEqual(generator.evaluate_manifest_integer_expression("-1", {}), -1)

    def test_preprocessor_selects_single_abi_branch(self):
        source = """
#ifndef HEADER_GUARD
#define HEADER_GUARD
#ifdef __cplusplus
extern "C" {
#else
#define API
#endif
#if defined(BOX2D_DOUBLE_PRECISION)
typedef struct b2Pos { double x; double y; } b2Pos;
#else
typedef float b2Pos;
#endif
#endif
"""
        library = {
            "id": "box2d",
            "preprocessor_defines": {"__GNUC__": 1, "NDEBUG": 1},
            "preprocessor_undefines": ["__cplusplus", "BOX2D_DOUBLE_PRECISION"],
        }
        prepared = generator.prepare_manifest_header(source, library)
        self.assertIn("typedef float b2Pos;", prepared)
        self.assertNotIn("double x", prepared)
        self.assertNotIn('extern "C"', prepared)

    def test_preprocessor_removes_doxygen_internal_declarations(self):
        source = """
//! @cond
B2_API void b2InternalAssert(void);
//! @endcond
B2_API void b2PublicFunction(void);
"""
        prepared = generator.prepare_manifest_header(source, {"id": "box2d"})
        self.assertNotIn("b2InternalAssert", prepared)
        self.assertIn("b2PublicFunction", prepared)
        self.assertEqual(len(prepared.splitlines()), len(source.splitlines()))

    def test_core_define_renderer_targets_module_table(self):
        rendered = generator.render_define(
            {"name": "SELENE_TEST_FLAG", "type": "INT", "value": "7"},
            "M",
        )
        self.assertIn("M.SELENE_TEST_FLAG", rendered)
        self.assertIn("7", rendered)


if __name__ == "__main__":
    unittest.main()
