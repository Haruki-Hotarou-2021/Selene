import unittest
from selene_c_parser import parse_exported_functions

class ParserTests(unittest.TestCase):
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

    def test_comments_and_inline_body_are_not_mistaken_for_api(self):
        source = """
        // API void Fake(void);
        API static inline float Real(float x) { return x; }
        /* API void AlsoFake(void); */
        API void Next(void);
        """
        self.assertEqual([x.name for x in parse_exported_functions(source, "API")], ["Next"])

if __name__ == "__main__":
    unittest.main()
