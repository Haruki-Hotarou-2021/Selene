"""Small, dependency-free C lexer used by Selene's binding pipeline.

It preserves source locations and treats comments and literals atomically. It
removes directive lines but does not evaluate conditional compilation.
"""
from dataclasses import dataclass
import re

@dataclass(frozen=True)
class Token:
    value: str
    line: int

def tokenize(source: str) -> list[Token]:
    # Remove preprocessing directive lines (including continuations), retaining
    # newlines for accurate diagnostics. Conditional branches remain unexpanded.
    source = re.sub(
        r"(?m)^[ \t]*#.*(?:\\\n[ \t]*.*)*",
        lambda match: "\n" * match.group(0).count("\n"),
        source,
    )
    tokens: list[Token] = []
    i = 0
    line = 1
    n = len(source)
    while i < n:
        c = source[i]
        if c == "\n":
            line += 1
            i += 1
            continue
        if c.isspace():
            i += 1
            continue
        if source.startswith("//", i):
            j = source.find("\n", i)
            i = n if j < 0 else j
            continue
        if source.startswith("/*", i):
            j = source.find("*/", i + 2)
            if j < 0:
                raise ValueError(f"Unterminated block comment at line {line}")
            line += source[i:j + 2].count("\n")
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
            continue
        if c.isalpha() or c == "_":
            j = i + 1
            while j < n and (source[j].isalnum() or source[j] == "_"):
                j += 1
            tokens.append(Token(source[i:j], line))
            i = j
            continue
        if source.startswith("...", i):
            tokens.append(Token("...", line))
            i += 3
            continue
        tokens.append(Token(c, line))
        i += 1
    return tokens
