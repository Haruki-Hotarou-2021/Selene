"""Structured C declarator parsing.

This module models the declarator portion of C declarations independently
from type-specifier parsing. Derived operators are stored from the identifier
outwards, preserving C precedence (function returning pointer vs pointer to
function). It intentionally rejects syntax it cannot parse.
"""
from dataclasses import dataclass
from .lexer import tokenize


@dataclass(frozen=True)
class DerivedDeclarator:
    kind: str
    qualifiers: tuple[str, ...] = ()
    extent: str | None = None
    parameters: tuple[str, ...] = ()


@dataclass(frozen=True)
class CDeclarator:
    name: str | None
    derived: tuple[DerivedDeclarator, ...]
    consumed: int


class _DeclaratorParser:
    def __init__(self, values):
        self.values = values
        self.index = 0

    def peek(self):
        return self.values[self.index] if self.index < len(self.values) else None

    def take(self, expected=None):
        value = self.peek()
        if value is None:
            raise ValueError("Unexpected end of C declarator")
        if expected is not None and value != expected:
            raise ValueError(f"Expected '{expected}' in C declarator, got '{value}'")
        self.index += 1
        return value

    def balanced(self, opening, closing):
        self.take(opening)
        start = self.index
        depth = 1
        while self.index < len(self.values):
            value = self.take()
            if value == opening:
                depth += 1
            elif value == closing:
                depth -= 1
                if depth == 0:
                    return self.values[start:self.index - 1]
        raise ValueError(f"Unbalanced '{opening}' in C declarator")

    @staticmethod
    def split_parameters(values):
        parts, current = [], []
        paren = bracket = brace = 0
        for value in values:
            if value == "," and paren == bracket == brace == 0:
                parts.append(current)
                current = []
                continue
            current.append(value)
            if value == "(":
                paren += 1
            elif value == ")":
                paren -= 1
            elif value == "[":
                bracket += 1
            elif value == "]":
                bracket -= 1
            elif value == "{":
                brace += 1
            elif value == "}":
                brace -= 1
        if current:
            parts.append(current)
        if len(parts) == 1 and parts[0] == ["void"]:
            return ()
        return tuple(" ".join(part) for part in parts)

    def parse(self):
        pointers = []
        while self.peek() == "*":
            self.take("*")
            qualifiers = []
            while self.peek() in ("const", "volatile", "restrict", "_Atomic"):
                qualifiers.append(self.take())
            pointers.append(DerivedDeclarator("pointer", tuple(qualifiers)))

        if self.peek() == "(":
            saved = self.index
            inner = self.balanced("(", ")")
            nested = _DeclaratorParser(inner)
            try:
                direct = nested.parse()
                if nested.index != len(inner):
                    raise ValueError("Trailing tokens in parenthesized declarator")
                name = direct.name
                derived = list(direct.derived)
            except ValueError:
                self.index = saved
                name = None
                derived = []
        elif self.peek() and (self.peek()[0].isalpha() or self.peek()[0] == "_"):
            name = self.take()
            derived = []
        else:
            name = None
            derived = []

        while self.peek() in ("[", "("):
            if self.peek() == "[":
                extent = " ".join(self.balanced("[", "]"))
                derived.append(DerivedDeclarator("array", extent=extent or None))
            else:
                parameters = self.split_parameters(self.balanced("(", ")"))
                derived.append(DerivedDeclarator("function", parameters=parameters))

        derived.extend(reversed(pointers))
        return CDeclarator(name, tuple(derived), self.index)


def parse_declarator(source: str) -> CDeclarator:
    """Parse one C declarator, excluding its base type and trailing semicolon."""
    values = [token.value for token in tokenize(source)]
    if not values:
        raise ValueError("Empty C declarator")
    parser = _DeclaratorParser(values)
    result = parser.parse()
    if parser.index != len(values):
        raise ValueError(
            "Unsupported trailing tokens in C declarator: "
            + " ".join(values[parser.index:])
        )
    return result
