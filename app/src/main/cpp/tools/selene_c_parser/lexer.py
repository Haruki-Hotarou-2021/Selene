"""Small, dependency-free C lexer used by Selene's binding pipeline.

It preserves source locations and treats comments and literals atomically.
Preprocessor logical lines are skipped (including continuations), but
conditional compilation is not evaluated.
"""
from dataclasses import dataclass


@dataclass(frozen=True)
class Token:
    value: str
    line: int


# C punctuators are matched longest-first. Keeping compound operators intact is
# important for expressions in array bounds, enum values and attributes.
_PUNCTUATORS = (
    "%:%:", ">>=", "<<=", "...", "->*", "##", "->", "++", "--",
    "<<", ">>", "<=", ">=", "==", "!=", "&&", "||", "*=", "/=",
    "%=", "+=", "-=", "&=", "^=", "|=", "<:", ":>", "<%", "%>",
    "%:",
)


def tokenize(source: str) -> list[Token]:
    tokens: list[Token] = []
    i = 0
    line = 1
    n = len(source)
    line_has_code = False

    while i < n:
        c = source[i]
        if c == "\\n":
            line += 1
            line_has_code = False
            i += 1
            continue
        if c in (" ", "\\t", "\\r", "\\f", "\\v"):
            i += 1
            continue

        # A preprocessing directive starts only at the first non-whitespace
        # position of a logical line. Continued lines remain part of it.
        if c == "#" and not line_has_code:
            while i < n:
                newline = source.find("\\n", i)
                if newline < 0:
                    i = n
                    break
                tail = source[i:newline].rstrip("\\r\\t ")
                line += 1
                i = newline + 1
                if tail.endswith("\\\\"):
                    continue
                line_has_code = False
                break
            continue

        if source.startswith("//", i):
            newline = source.find("\\n", i)
            i = n if newline < 0 else newline
            continue

        if source.startswith("/*", i):
            start_line = line
            end = source.find("*/", i + 2)
            if end < 0:
                raise ValueError(f"Unterminated block comment at line {start_line}")
            comment = source[i:end + 2]
            newlines = comment.count("\\n")
            if newlines:
                line += newlines
                line_has_code = False
            i = end + 2
            continue

        if c in ('"', "'"):
            quote = c
            start = i
            start_line = line
            i += 1
            while i < n:
                current = source[i]
                if current == "\\\\":
                    # Escaped newlines are part of the literal but still
                    # advance the physical source line counter.
                    if i + 1 < n and source[i + 1] == "\\n":
                        line += 1
                    i += 2
                    continue
                if current == "\\n":
                    line += 1
                if current == quote:
                    i += 1
                    break
                i += 1
            else:
                raise ValueError(f"Unterminated literal at line {start_line}")
            tokens.append(Token(source[start:i], start_line))
            line_has_code = True
            continue

        if c.isdigit() or (c == "." and i + 1 < n and source[i + 1].isdigit()):
            j = i + 1
            while j < n and (source[j].isalnum() or source[j] in "._"):
                j += 1
            tokens.append(Token(source[i:j], line))
            line_has_code = True
            i = j
            continue

        if c.isalpha() or c == "_":
            j = i + 1
            while j < n and (source[j].isalnum() or source[j] == "_"):
                j += 1
            tokens.append(Token(source[i:j], line))
            line_has_code = True
            i = j
            continue

        punctuator = next(
            (item for item in _PUNCTUATORS if source.startswith(item, i)),
            None,
        )
        if punctuator is not None:
            tokens.append(Token(punctuator, line))
            line_has_code = True
            i += len(punctuator)
            continue

        tokens.append(Token(c, line))
        line_has_code = True
        i += 1

    return tokens
