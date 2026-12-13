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

def tokenize(source: str) -> list[Token]:
    # Skip directives lexically, rather than preprocessing the source.
    # This avoids treating '#' inside comments or literals as directives.
    tokens: list[Token] = []
    i = 0
    line = 1
    n = len(source)
    line_has_code = False
    while i < n:
        c = source[i]
        if c == "\n":
            line += 1
            line_has_code = False
            i += 1
            continue
        if c in (" ", "\t", "\r", "\f", "\v"):
            i += 1
            continue
        # Skip preprocessor logical lines without confusing '#' inside
        # comments or literals with a directive.
        if c == "#" and not line_has_code:
            while i < n:
                newline = source.find("\n", i)
                if newline < 0:
                    i = n
                    break
                tail = source[i:newline].rstrip("\r\t ")
                line += 1
                i = newline + 1
                if tail.endswith("\\"):
                    continue
                line_has_code = False
                break
            continue
        if source.startswith("//", i):
            j = source.find("\n", i)
            i = n if j < 0 else j
            continue
        if source.startswith("/*", i):
            j = source.find("*/", i + 2)
            if j < 0:
                raise ValueError(f"Unterminated block comment at line {line}")
            newlines = source[i:j + 2].count("\n")
            line += newlines
            if newlines:
                line_has_code = False
            i = j + 2
            continue
        if c in ('"', "'"):
            quote = c
            start = i
            start_line = line
            i += 1
            while i < n:
                if source[i] == "\n":
                    line += 1
                if source[i] == "\\":
                    i += 2
                    continue
                if source[i] == quote:
                    i += 1
                    break
                i += 1
            else:
                raise ValueError(f"Unterminated literal at line {start_line}")
            tokens.append(Token(source[start:i], start_line))
            line_has_code = True
            continue
        # Keep C numeric preprocessing tokens intact (array bounds, enum
        # values, integer suffixes, floating exponents, etc.).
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
        if source.startswith("...", i):
            tokens.append(Token("...", line))
            line_has_code = True
            i += 3
            continue
        tokens.append(Token(c, line))
        line_has_code = True
        i += 1
    return tokens
