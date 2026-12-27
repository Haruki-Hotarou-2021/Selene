import unittest
from selene_c_parser import parse_exported_functions, parse_header, parse_declarator, parse_declaration

class ParserTests(unittest.TestCase):
    def test_unsupported_exported_declarations_fail_loudly(self):
        with self.assertRaisesRegex(ValueError, "Unsupported exported declaration"):
            parse_exported_functions("API extern int PublicVariable;", "API")

    def test_export_macro_definition_is_not_a_function(self):
        source = "#define API __declspec(dllexport)\nAPI void Actual(void);"
        self.assertEqual([item.name for item in parse_exported_functions(source, "API")], ["Actual"])

    def test_preprocessor_directives_do_not_create_false_api_functions(self):
        source = """
        #ifndef RLAPI
        #define RLAPI
        #endif
        #ifndef DEG2RAD
        #define DEG2RAD (PI/180.0f)
        #endif
        RLAPI void Actual(void);
        """
        self.assertEqual(
            [item.name for item in parse_exported_functions(source, "RLAPI")],
            ["Actual"],
        )

    def test_unmarked_prototypes_inside_extern_c_are_extracted(self):
        source = """
        #include <stddef.h>
        #ifdef __cplusplus
        extern "C" {
        #endif
        void SelenePlatformInitialize(lua_State *state);
        const char *SelenePlatformGetName(void);
        int SelenePlatformWrite(const void *data, size_t size);
        typedef void (*SeleneCallback)(int result);
        #ifdef __cplusplus
        }
        #endif
        """
        ast = parse_header(source)
        self.assertEqual(
            [function.name for function in ast.functions],
            [
                "SelenePlatformInitialize",
                "SelenePlatformGetName",
                "SelenePlatformWrite",
            ],
        )
        self.assertEqual(
            [function.return_type for function in ast.functions],
            ["void", "const char *", "int"],
        )

    def test_array_field_name_is_not_confused_with_array_bound(self):
        ast = parse_header(
            "typedef struct Example { int values[MAX_ITEMS]; } Example;"
        )
        self.assertEqual(ast.types[0].fields[0].name, "values")

    def test_ast_preserves_forward_declared_opaque_types(self):
        ast = parse_header("struct NativeWindow; union NativePayload;")
        self.assertEqual(
            [(item.name, item.kind, item.fields) for item in ast.types],
            [("NativeWindow", "struct", ()), ("NativePayload", "union", ())],
        )

    def test_compiler_attributes_are_not_mistaken_for_function_parameters(self):
        source = """
        API __attribute__((visibility("default"))) int Visible(int value);
        API __declspec(dllexport) void Exported(void);
        """
        parsed = parse_exported_functions(source, "API")
        self.assertEqual([item.name for item in parsed], ["Visible", "Exported"])
        self.assertEqual([item.return_type for item in parsed], ["int", "void"])

    def test_calling_conventions_are_preserved_separately(self):
        source = """
        API unsigned long WINAPI GetNativeValue(void);
        API void __cdecl ResetNativeState(void);
        """
        parsed = parse_exported_functions(source, "API")
        self.assertEqual([item.return_type for item in parsed], ["unsigned long", "void"])
        self.assertEqual(
            [item.calling_convention for item in parsed],
            ["stdcall", "cdecl"],
        )

    def test_multiline_and_nested_function_pointer(self):
        source = """
        API int First(
            const char *name,
            void (*callback)(int, void *),
            int values[4]
        );
        """
        parsed = parse_exported_functions(source, "API")
        self.assertEqual([x.name for x in parsed], ["First"])
        self.assertEqual(len(parsed[0].parameters), 3)
        self.assertEqual(parsed[0].parameters[1].name, "callback")

    def test_function_parameter_declarators_are_preserved(self):
        source = """
        API void Register(
            void (*callback)(int code, void *user_data),
            const unsigned char bytes[16],
            ...
        );
        """
        function = parse_exported_functions(source, "API")[0]
        declarations = [parameter.declaration for parameter in function.parameters]
        self.assertIn("void ( * callback ) ( int code , void * user_data )", declarations)
        self.assertIn("const unsigned char bytes [ 16 ]", declarations)
        self.assertEqual(declarations[-1], "...")

    def test_abstract_parameters_do_not_get_false_names(self):
        source = """
        API void Accept(
            Vector2,
            struct NativeHandle *,
            void (*)(int callback_code, void *user_data),
            void *named_data,
            Vector2 position
        );
        """
        parameters = parse_exported_functions(source, "API")[0].parameters
        self.assertEqual(
            [parameter.name for parameter in parameters],
            [None, None, None, "named_data", "position"],
        )

    def test_ast_extracts_struct_enum_callback_and_typedef(self):
        source = """
        typedef struct Thing { int value; } Thing;
        typedef enum Mode { MODE_A, MODE_B = 4 } Mode;
        typedef void (*DoneCallback)(int result, void *userData);
        typedef unsigned long Handle;
        """
        ast = parse_header(source)
        self.assertEqual([item.name for item in ast.types], ["Thing"])
        self.assertEqual([field.name for field in ast.types[0].fields], ["value"])
        self.assertEqual(ast.enums[0].name, "Mode")
        self.assertEqual([item.name for item in ast.enums[0].enumerators], ["MODE_A", "MODE_B"])
        self.assertEqual(ast.callbacks[0].name, "DoneCallback")
        self.assertEqual(ast.typedefs[0].name, "Handle")

    def test_ast_extracts_standalone_struct_union_and_enum(self):
        source = """
        struct NativeHandle { void *value; int kind; };
        union NativeValue { int integer; float real; };
        enum NativeMode { NATIVE_OFF = 0, NATIVE_ON = 1 };
        API void UseNative(struct NativeHandle *handle);
        """
        ast = parse_header(source, "API")
        self.assertEqual(
            [(item.name, item.kind) for item in ast.types],
            [("NativeHandle", "struct"), ("NativeValue", "union")],
        )
        self.assertEqual(
            [field.name for field in ast.types[0].fields],
            ["value", "kind"],
        )
        self.assertEqual(ast.enums[0].name, "NativeMode")
        self.assertEqual(
            [item.name for item in ast.enums[0].enumerators],
            ["NATIVE_OFF", "NATIVE_ON"],
        )

    def test_comments_are_ignored_and_inline_functions_are_included(self):
        source = """
        // API void Fake(void);
        API static inline float Real(float x) { return x; }
        /* API void AlsoFake(void); */
        API void Next(void);
        """
        self.assertEqual([x.name for x in parse_exported_functions(source, "API")], ["Real", "Next"])


    def test_declarator_precedence_function_returning_pointer(self):
        parsed = parse_declarator("*factory(int count)")
        self.assertEqual(parsed.name, "factory")
        self.assertEqual([item.kind for item in parsed.derived], ["function", "pointer"])
        self.assertEqual(parsed.derived[0].parameters, ("int count",))

    def test_declarator_precedence_pointer_to_function(self):
        parsed = parse_declarator("(*callback)(int code, void *data)")
        self.assertEqual(parsed.name, "callback")
        self.assertEqual([item.kind for item in parsed.derived], ["pointer", "function"])
        self.assertEqual(parsed.derived[1].parameters, ("int code", "void * data"))

    def test_declarator_arrays_and_qualified_pointers(self):
        parsed = parse_declarator("* const values[16]")
        self.assertEqual(parsed.name, "values")
        self.assertEqual([item.kind for item in parsed.derived], ["array", "pointer"])
        self.assertEqual(parsed.derived[0].extent, "16")
        self.assertEqual(parsed.derived[1].qualifiers, ("const",))

    def test_declarator_rejects_unconsumed_syntax(self):
        with self.assertRaisesRegex(ValueError, "trailing tokens"):
            parse_declarator("value unexpected")


    def test_lexer_matches_compound_c_punctuators(self):
        from selene_c_parser.lexer import tokenize
        values = [token.value for token in tokenize("a->b && c <<= 2 ... d ## e")]
        self.assertEqual(values, ["a", "->", "b", "&&", "c", "<<=", "2", "...", "d", "##", "e"])

    def test_lexer_tracks_lines_after_escaped_newline_in_literal(self):
        from selene_c_parser.lexer import tokenize
        source = '"first\\' + '\n' + 'second"\nAPI void Next(void);'
        tokens = tokenize(source)
        api = next(token for token in tokens if token.value == "API")
        self.assertEqual(api.line, 3)

    def test_lexer_does_not_treat_hash_after_code_as_directive(self):
        from selene_c_parser.lexer import tokenize
        values = [token.value for token in tokenize("int value; # not_a_directive\\n")]
        self.assertIn("#", values)
        self.assertIn("not_a_directive", values)


    def test_declaration_parser_splits_builtin_and_typedef_specifiers(self):
        cases = [
            ("const unsigned char bytes[16]", ("const", "unsigned", "char"), "bytes", ["array"]),
            ("Vector2 position", ("Vector2",), "position", []),
            ("struct NativeHandle *handle", ("struct", "NativeHandle"), "handle", ["pointer"]),
            ("void (*callback)(int code, void *data)", ("void",), "callback", ["pointer", "function"]),
            ("unsigned long", ("unsigned", "long"), None, []),
        ]
        for source, specifiers, name, derived in cases:
            with self.subTest(source=source):
                parsed = parse_declaration(source)
                self.assertEqual(parsed.specifiers, specifiers)
                self.assertEqual(parsed.declarator.name, name)
                self.assertEqual([item.kind for item in parsed.declarator.derived], derived)

    def test_declaration_parser_rejects_multiple_declarators_and_initializers(self):
        with self.assertRaises(ValueError):
            parse_declaration("int first, second")
        with self.assertRaises(ValueError):
            parse_declaration("int value = 3")


    def test_function_parameters_include_structured_declarator_ast(self):
        function = parse_exported_functions(
            "API void Register(const unsigned char *bytes, void (*callback)(int code));",
            "API",
        )[0]
        self.assertEqual(function.parameters[0].type_specifiers, ("const", "unsigned", "char"))
        self.assertEqual(function.parameters[0].declarator.name, "bytes")
        self.assertEqual(
            [item.kind for item in function.parameters[0].declarator.derived],
            ["pointer"],
        )
        self.assertEqual(function.parameters[1].type_specifiers, ("void",))
        self.assertEqual(function.parameters[1].declarator.name, "callback")
        self.assertEqual(
            [item.kind for item in function.parameters[1].declarator.derived],
            ["pointer", "function"],
        )

if __name__ == "__main__":
    unittest.main()
