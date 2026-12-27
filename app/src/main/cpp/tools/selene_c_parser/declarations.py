"""C declaration-specifier and declarator composition.

This is a conservative declaration layer over the declarator grammar. It
recognizes standard C storage/type/qualifier specifiers and a single
implementation-defined typedef-name specifier. It preserves source spelling
and rejects ambiguous or unsupported declaration forms.
"""
from dataclasses import dataclass

from .declarators import CDeclarator, parse_declarator
from .lexer import tokenize


_STORAGE = {"typedef", "extern", "static", "auto", "register", "_Thread_local"}
_QUALIFIERS = {"const", "volatile", "restrict", "_Atomic"}
_FUNCTION_SPECIFIERS = {"inline", "_Noreturn"}
_BUILTIN_TYPES = {
    "void", "char", "short", "int", "long", "float", "double",
    "signed", "unsigned", "_Bool", "_Complex", "_Imaginary",
}
_TAG_TYPES = {"struct", "union", "enum"}


@dataclass(frozen=True)
class CDeclaration:
    specifiers: tuple[str, ...]
    declarator: CDeclarator | None
    source: str


def _valid_specifiers(values: list[str]) -> bool:
    if not values:
        return False
    i = 0
    saw_type = False
    builtin_count = 0
    while i < len(values):
        value = values[i]
        if value in _STORAGE or value in _QUALIFIERS or value in _FUNCTION_SPECIFIERS:
            i += 1
            continue
        if value in _BUILTIN_TYPES:
            saw_type = True
            builtin_count += 1
            i += 1
            continue
        if value in _TAG_TYPES:
            saw_type = True
            i += 1
            if i < len(values) and values[i] not in _QUALIFIERS:
                i += 1
            continue
        if not saw_type and value and (value[0].isalpha() or value[0] == "_"):
            saw_type = True
            i += 1
            continue
        return False

    if builtin_count > 1:
        meaningful = [v for v in values if v in _BUILTIN_TYPES]
        if meaningful.count("void") or meaningful.count("float") or meaningful.count("double") > 1:
            return False
        if "char" in meaningful and any(v in meaningful for v in ("short", "int", "long", "float", "double")):
            return False
        if "float" in meaningful and any(v in meaningful for v in ("short", "int", "long", "double", "char")):
            return False
    return saw_type


def parse_declaration(source: str) -> CDeclaration:
    """Parse declaration specifiers plus one optional C declarator."""
    tokens = tokenize(source)
    values = [token.value for token in tokens]
    if not values:
        raise ValueError("Empty C declaration")
    if values[-1] == ";":
        values = values[:-1]
    if not values:
        raise ValueError("Declaration has no type specifier")

    candidates: list[tuple[int, CDeclarator]] = []
    for split in range(1, len(values) + 1):
        prefix = values[:split]
        if not _valid_specifiers(prefix):
            continue
        suffix = values[split:]
        if not suffix:
            candidates.append((split, CDeclarator(None, (), split)))
            continue
        try:
            declarator = parse_declarator(" ".join(suffix))
        except ValueError:
            continue
        if declarator.name in _BUILTIN_TYPES or declarator.name in _TAG_TYPES:
            continue
        candidates.append((split, declarator))

    for split, declarator in candidates:
        if split < len(values) and declarator.consumed:
            return CDeclaration(tuple(values[:split]), declarator, source)
    if candidates:
        split, declarator = candidates[-1]
        return CDeclaration(tuple(values[:split]), declarator, source)
    raise ValueError("Unsupported or ambiguous C declaration: " + " ".join(values))
