import unittest

import generate_lua_bindings as generator


class BindingGeneratorTests(unittest.TestCase):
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


if __name__ == "__main__":
    unittest.main()
