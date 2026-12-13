"""Public C API declaration parser for Selene.

The parser intentionally extracts declaration structure rather than generating
FFI text. It supports multiline declarations, nested parameter expressions,
function-pointer parameters and balanced delimiters. Unsupported/ambiguous
declarations are reported instead of silently omitted.
"""
from dataclasses import dataclass
from .lexer import tokenize
from .declarations import parse_declaration
from .declarators import CDeclarator

@dataclass(frozen=True)
class Parameter:
    declaration: str
    name: str | None
    type_specifiers: tuple[str, ...] = ()
    declarator: CDeclarator | None = None

@dataclass(frozen=True)
class Function:
    name: str
    return_type: str
    parameters: tuple[Parameter, ...]
    declaration: str
    line: int
    calling_convention: str | None = None

@dataclass(frozen=True)
class TypeDeclaration:
    name: str
    kind: str
    declaration: str
    line: int
    fields: tuple[Parameter, ...] = ()

@dataclass(frozen=True)
class Enumerator:
    name: str
    value: str | None

@dataclass(frozen=True)
class EnumDeclaration:
    name: str | None
    enumerators: tuple[Enumerator, ...]
    declaration: str
    line: int

@dataclass(frozen=True)
class Callback:
    name: str
    return_type: str
    parameters: tuple[Parameter, ...]
    declaration: str
    line: int

@dataclass(frozen=True)
class HeaderAST:
    functions: tuple[Function, ...]
    types: tuple[TypeDeclaration, ...]
    enums: tuple[EnumDeclaration, ...]
    callbacks: tuple[Callback, ...]
    typedefs: tuple[TypeDeclaration, ...]

def _split_top_level(tokens, delimiter=","):
    result=[]; current=[]; par=bracket=brace=angle=0
    for token in tokens:
        v=token.value
        if v == delimiter and par == bracket == brace == angle == 0:
            result.append(current); current=[]; continue
        current.append(token)
        if v=="(": par+=1
        elif v==")": par-=1
        elif v=="[": bracket+=1
        elif v=="]": bracket-=1
        elif v=="{": brace+=1
        elif v=="}": brace-=1
        elif v=="<": angle+=1
        elif v==">" and angle: angle-=1
    if current: result.append(current)
    return result

def _make_parameter(text: str, name: str | None) -> Parameter:
    try:
        parsed = parse_declaration(text)
    except ValueError:
        return Parameter(text, name)
    return Parameter(text, name, parsed.specifiers, parsed.declarator)


def _parameter(tokens):
    text = " ".join(t.value for t in tokens).strip()
    if not text or text == "void":
        return _make_parameter(text, None)

    # Parse the complete declarator before applying name heuristics. In
    # particular, the final identifier in an array declaration is often its
    # bound (e.g. values[MAX_ITEMS]), not the field name.
    try:
        parsed = parse_declaration(text)
    except ValueError:
        parsed = None
    if parsed is not None and parsed.declarator is not None:
        if parsed.declarator.name:
            return Parameter(
                text, parsed.declarator.name,
                parsed.specifiers, parsed.declarator,
            )

    values = [token.value for token in tokens]
    keywords = {
        "const", "volatile", "restrict", "struct", "union", "enum",
        "signed", "unsigned", "void", "char", "short", "int", "long",
        "float", "double", "_Bool", "_Atomic",
    }

    # Named function-pointer declarator: (*callback)(...).
    for i in range(len(values) - 3):
        if (values[i] == "(" and values[i + 1] == "*"
                and values[i + 2] not in ("const", "volatile")
                and values[i + 3] == ")"):
            return _make_parameter(text, values[i + 2])

    # Abstract function-pointer declarator: (*) (...). Do not mistake a
    # nested callback parameter name for the outer parameter's name.
    for i in range(len(values) - 2):
        if values[i:i + 3] == ["(", "*", ")"]:
            return _make_parameter(text, None)

    identifiers = [
        (i, value) for i, value in enumerate(values)
        if value and (value[0].isalpha() or value[0] == "_")
    ]
    candidates = [(i, value) for i, value in identifiers if value not in keywords]
    name = None

    if candidates:
        candidate_index, candidate = candidates[-1]
        previous = values[candidate_index - 1] if candidate_index else ""
        builtin_type_present = any(
            value in {"void", "char", "short", "int", "long", "float", "double", "_Bool"}
            for _, value in identifiers
        )
        # A name immediately following a pointer star is unambiguous
        # (e.g. void *data or struct Handle *handle).
        if previous == "*":
            name = candidate
        # For ordinary declarators, require evidence of a type before the
        # candidate. A lone user-defined identifier is an abstract type
        # (Vector2), not a parameter name.
        elif len(candidates) >= 2 or builtin_type_present:
            name = candidate

    return _make_parameter(text, name)

def _without_compiler_attributes(tokens):
    """Remove compiler-only attributes from a declaration token sequence."""
    attribute_names = {
        "__attribute__", "__attribute", "__declspec", "__asm__",
        "__asm", "asm", "_Alignas", "alignas",
    }
    result = []
    i = 0
    while i < len(tokens):
        if (tokens[i].value in attribute_names and i + 1 < len(tokens)
                and tokens[i + 1].value == "("):
            i += 2
            depth = 1
            while i < len(tokens) and depth:
                if tokens[i].value == "(":
                    depth += 1
                elif tokens[i].value == ")":
                    depth -= 1
                i += 1
            if depth:
                raise ValueError(
                    f"Unterminated compiler attribute at line {tokens[i - 1].line}"
                )
            continue
        result.append(tokens[i])
        i += 1
    return result


def parse_exported_functions(source: str, export_macro: str) -> list[Function]:
    tokens=tokenize(source)
    found=[]; seen=set(); i=0
    while i<len(tokens):
        if tokens[i].value != export_macro:
            i+=1; continue
        # Ignore the macro's own #define, e.g. RLAPI -> __declspec(dllexport).
        # Otherwise the attribute's opening parenthesis is mistaken for the
        # exported function's parameter list.
        if i >= 2 and tokens[i - 1].line == tokens[i].line and tokens[i - 1].value == "define" and tokens[i - 2].line == tokens[i].line and tokens[i - 2].value == "#":
            i += 1
            continue
        start=i; line=tokens[i].line; i+=1
        # Skip declaration specifiers/attributes until the first top-level
        # opening parenthesis; in exported APIs this is the function declarator.
        paren=None
        attribute_names = {
            "__attribute__", "__attribute", "__declspec", "__asm__",
            "__asm", "asm", "_Alignas", "alignas",
        }
        while i<len(tokens):
            v=tokens[i].value
            if v=="(":
                previous = tokens[i - 1].value if i > start + 1 else ""
                if previous in attribute_names:
                    # Skip balanced compiler attributes; their parentheses
                    # are not the exported function's parameter list.
                    depth = 1
                    i += 1
                    while i < len(tokens) and depth:
                        if tokens[i].value == "(":
                            depth += 1
                        elif tokens[i].value == ")":
                            depth -= 1
                        i += 1
                    if depth:
                        raise ValueError(
                            f"Unterminated compiler attribute after {export_macro} at line {line}"
                        )
                    continue
                paren=i; break
            if v in (";","{","}"): break
            i+=1
        if paren is None:
            raise ValueError(
                f"Unsupported exported declaration after {export_macro} at line {line}"
            )
        # Function name is the identifier immediately before its parameter list.
        name_index=paren-1
        if name_index<start+1 or not (
            tokens[name_index].value
            and (tokens[name_index].value[0].isalpha() or tokens[name_index].value[0]=="_")
        ):
            raise ValueError(
                f"Unsupported exported declarator after {export_macro} at line {line}"
            )
        name=tokens[name_index].value
        depth=1; j=paren+1
        while j<len(tokens) and depth:
            if tokens[j].value=="(": depth+=1
            elif tokens[j].value==")": depth-=1
            j+=1
        if depth:
            raise ValueError(f"Unterminated parameter list for {name} at line {line}")
        # Require a declaration terminator; skip attributes between ')' and ';'.
        k=j
        while k<len(tokens) and tokens[k].value not in (";","{","}"): k+=1
        if k>=len(tokens) or tokens[k].value not in (";", "{"):
            raise ValueError(
                f"Missing declaration terminator for exported function {name} at line {line}"
            )
        declaration_tokens=tokens[start:k+1]
        params_tokens=tokens[paren+1:j-1]
        params=tuple(_parameter(p) for p in _split_top_level(params_tokens))
        if len(params)==1 and params[0].declaration=="void": params=()
        return_tokens = _without_compiler_attributes(tokens[start+1:name_index])
        calling_conventions = {
            "__cdecl": "cdecl", "_cdecl": "cdecl",
            "__stdcall": "stdcall", "_stdcall": "stdcall",
            "WINAPI": "stdcall", "APIENTRY": "stdcall",
            "CALLBACK": "stdcall", "PASCAL": "stdcall",
            "__fastcall": "fastcall", "_fastcall": "fastcall",
            "__vectorcall": "vectorcall", "__thiscall": "thiscall",
        }
        convention = None
        filtered_return_tokens = []
        for token in return_tokens:
            mapped = calling_conventions.get(token.value)
            if mapped is not None:
                convention = mapped
            else:
                filtered_return_tokens.append(token)
        return_type = " ".join(t.value for t in filtered_return_tokens)
        if not return_type:
            raise ValueError(f"Missing return type for {name} at line {line}")
        if name not in seen:
            found.append(Function(name,return_type,params," ".join(t.value for t in declaration_tokens),line,convention))
            seen.add(name)
        i=k+1
    return found


def _find_matching_brace(tokens, opening_index):
    depth = 0
    for index in range(opening_index, len(tokens)):
        if tokens[index].value == "{":
            depth += 1
        elif tokens[index].value == "}":
            depth -= 1
            if depth == 0:
                return index
    raise ValueError(f"Unbalanced declaration body at line {tokens[opening_index].line}")

def _tokens_text(tokens):
    return " ".join(token.value for token in tokens)

def parse_unmarked_functions(source: str) -> list[Function]:
    """Extract ordinary file-scope C prototypes from headers without export macros."""
    tokens = tokenize(source)
    found = []
    seen = set()
    brace_depth = 0
    linkage_depth = 0
    i = 0
    control_names = {"if", "while", "for", "switch", "sizeof", "return"}

    while i < len(tokens):
        value = tokens[i].value

        if value == "{":
            is_c_linkage = (
                i >= 2
                and tokens[i - 2].value == "extern"
                and tokens[i - 1].value == '"C"'
            )
            if is_c_linkage and brace_depth == 0:
                linkage_depth += 1
            else:
                brace_depth += 1
            i += 1
            continue

        if value == "}":
            if brace_depth:
                brace_depth -= 1
            elif linkage_depth:
                linkage_depth -= 1
            i += 1
            continue

        if value != "(" or brace_depth:
            i += 1
            continue

        name_index = i - 1
        if name_index < 0:
            i += 1
            continue
        name = tokens[name_index].value
        if (not name or name in control_names
                or not (name[0].isalpha() or name[0] == "_")):
            i += 1
            continue

        start = name_index - 1
        while start >= 0 and tokens[start].value not in (";", "{", "}"):
            start -= 1
        start += 1
        prefix = tokens[start:name_index]
        if not prefix or any(token.value in ("typedef", "=", "return") for token in prefix):
            i += 1
            continue

        depth = 1
        close = i + 1
        while close < len(tokens) and depth:
            if tokens[close].value == "(":
                depth += 1
            elif tokens[close].value == ")":
                depth -= 1
            close += 1
        if depth:
            raise ValueError(f"Unterminated parameter list for {name} at line {tokens[i].line}")

        terminator = close
        while terminator < len(tokens):
            current = tokens[terminator].value
            if current == "__attribute__" and terminator + 1 < len(tokens) and tokens[terminator + 1].value == "(":
                terminator += 2
                attribute_depth = 1
                while terminator < len(tokens) and attribute_depth:
                    if tokens[terminator].value == "(":
                        attribute_depth += 1
                    elif tokens[terminator].value == ")":
                        attribute_depth -= 1
                    terminator += 1
                continue
            if current in (";", "{", "}"):
                break
            terminator += 1
        if terminator >= len(tokens) or tokens[terminator].value != ";":
            i = max(close, terminator + 1)
            continue

        return_tokens = [
            token for token in _without_compiler_attributes(prefix)
            if token.value not in ("extern", "static", "inline", "register")
        ]
        if not return_tokens:
            i = terminator + 1
            continue

        parameters = tuple(
            _parameter(part)
            for part in _split_top_level(tokens[i + 1:close - 1])
        )
        if len(parameters) == 1 and parameters[0].declaration == "void":
            parameters = ()

        if name not in seen:
            found.append(Function(
                name,
                " ".join(token.value for token in return_tokens),
                parameters,
                " ".join(token.value for token in tokens[start:terminator + 1]),
                tokens[start].line,
            ))
            seen.add(name)
        i = terminator + 1

    return found


def parse_header(source: str, export_macro: str | None = None) -> HeaderAST:
    """Build a declaration AST for public C headers.

    Full declarators are retained verbatim for later ABI lowering. The parser
    does not guess layouts or silently discard constructs it cannot classify.
    """
    tokens = tokenize(source)
    functions = tuple(parse_exported_functions(source, export_macro)) if export_macro else tuple(parse_unmarked_functions(source))
    types = []
    enums = []
    callbacks = []
    typedefs = []
    i = 0
    while i < len(tokens):
        if tokens[i].value != "typedef":
            i += 1
            continue
        start = i
        line = tokens[i].line
        j = i + 1
        if j < len(tokens) and tokens[j].value in ("struct", "union"):
            kind = tokens[j].value
            j += 1
            tag = None
            if j < len(tokens) and tokens[j].value != "{":
                tag = tokens[j].value
                j += 1
            if j < len(tokens) and tokens[j].value == "{":
                close = _find_matching_brace(tokens, j)
                end = close + 1
                while end < len(tokens) and tokens[end].value != ";":
                    end += 1
                if end < len(tokens):
                    names = [t.value for t in tokens[close + 1:end] if t.value != "*"]
                    name = names[-1] if names else tag
                    if name:
                        fields = tuple(
                            _parameter(part)
                            for part in _split_top_level(tokens[j + 1:close], delimiter=";")
                            if part
                        )
                        types.append(TypeDeclaration(name, kind, _tokens_text(tokens[start:end + 1]), line, fields))
                    i = end + 1
                    continue
        if j < len(tokens) and tokens[j].value == "enum":
            j += 1
            tag = None
            if j < len(tokens) and tokens[j].value != "{":
                tag = tokens[j].value
                j += 1
            if j < len(tokens) and tokens[j].value == "{":
                close = _find_matching_brace(tokens, j)
                end = close + 1
                while end < len(tokens) and tokens[end].value != ";":
                    end += 1
                if end < len(tokens):
                    enumerators = []
                    for item in _split_top_level(tokens[j + 1:close]):
                        if not item:
                            continue
                        equals = next((n for n, t in enumerate(item) if t.value == "="), None)
                        enumerators.append(Enumerator(item[0].value, _tokens_text(item[equals + 1:]) if equals is not None else None))
                    names = [t.value for t in tokens[close + 1:end] if t.value != "*"]
                    enums.append(EnumDeclaration(names[-1] if names else tag, tuple(enumerators), _tokens_text(tokens[start:end + 1]), line))
                    i = end + 1
                    continue
        end = next((n for n in range(j, len(tokens)) if tokens[n].value == ";"), None)
        if end is None:
            i += 1
            continue
        segment = tokens[start:end + 1]
        callback_name = None
        callback_marker = None
        for n in range(len(segment) - 3):
            if segment[n].value == "(" and segment[n + 1].value == "*" and segment[n + 2].value not in ("const", "volatile") and segment[n + 3].value == ")":
                callback_name = segment[n + 2].value
                callback_marker = n
                break
        if callback_name is not None:
            param_open = next((n for n in range(callback_marker + 4, len(segment)) if segment[n].value == "("), None)
            if param_open is not None:
                depth = 1
                param_end = param_open + 1
                while param_end < len(segment) and depth:
                    if segment[param_end].value == "(":
                        depth += 1
                    elif segment[param_end].value == ")":
                        depth -= 1
                    param_end += 1
                params = tuple(_parameter(part) for part in _split_top_level(segment[param_open + 1:param_end - 1]))
                if len(params) == 1 and params[0].declaration == "void":
                    params = ()
                callbacks.append(Callback(callback_name, _tokens_text(segment[1:callback_marker]), params, _tokens_text(segment), line))
        else:
            identifiers = [t.value for t in segment[1:-1] if t.value and (t.value[0].isalpha() or t.value[0] == "_")]
            if identifiers:
                typedefs.append(TypeDeclaration(identifiers[-1], "typedef", _tokens_text(segment), line))
        i = end + 1
    # Also collect named aggregate definitions that are not introduced by
    # typedef (a common pattern in C APIs and platform headers). Only inspect
    # file-scope declarations; braces inside function bodies are ignored.
    existing_types = {item.name for item in types}
    existing_enums = {item.name for item in enums if item.name}
    depth = 0
    i = 0
    while i < len(tokens):
        value = tokens[i].value
        if depth == 0 and value in ("struct", "union", "enum"):
            kind = value
            if i + 2 < len(tokens):
                tag_token = tokens[i + 1]
                # Preserve incomplete tagged declarations as opaque types.
                if (tag_token.value not in ("{", ";")
                        and tokens[i + 2].value == ";"
                        and kind in ("struct", "union")
                        and tag_token.value not in existing_types):
                    types.append(TypeDeclaration(
                        tag_token.value, kind,
                        _tokens_text(tokens[i:i + 3]), tokens[i].line,
                    ))
                    existing_types.add(tag_token.value)
                    i += 3
                    continue
                if (tag_token.value not in ("{", ";")
                        and tokens[i + 2].value == "{"):
                    opening = i + 2
                    closing = _find_matching_brace(tokens, opening)
                    declaration_end = closing + 1
                    if declaration_end < len(tokens) and tokens[declaration_end].value == ";":
                        declaration_end += 1
                    declaration = _tokens_text(tokens[i:declaration_end])
                    if kind == "enum":
                        if tag_token.value not in existing_enums:
                            enumerators = []
                            for item in _split_top_level(tokens[opening + 1:closing]):
                                if not item:
                                    continue
                                equals = next((n for n, t in enumerate(item) if t.value == "="), None)
                                enumerators.append(Enumerator(
                                    item[0].value,
                                    _tokens_text(item[equals + 1:]) if equals is not None else None,
                                ))
                            enums.append(EnumDeclaration(
                                tag_token.value, tuple(enumerators), declaration,
                                tokens[i].line,
                            ))
                            existing_enums.add(tag_token.value)
                    elif tag_token.value not in existing_types:
                        fields = tuple(
                            _parameter(part)
                            for part in _split_top_level(
                                tokens[opening + 1:closing], delimiter=";"
                            )
                            if part
                        )
                        types.append(TypeDeclaration(
                            tag_token.value, kind, declaration, tokens[i].line,
                            fields,
                        ))
                        existing_types.add(tag_token.value)
                    i = declaration_end
                    continue
        if value == "{":
            depth += 1
        elif value == "}":
            depth = max(0, depth - 1)
        i += 1

    return HeaderAST(tuple(functions), tuple(types), tuple(enums), tuple(callbacks), tuple(typedefs))
