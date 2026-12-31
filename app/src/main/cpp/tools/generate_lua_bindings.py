#!/usr/bin/env python3

from pathlib import Path
from dataclasses import asdict
import argparse
import ast as py_ast
import hashlib
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest

from selene_c_parser import parse_exported_functions, parse_header


# ============================================================
# Generator version
# ============================================================

GENERATOR_VERSION = "3.2.0"


# ============================================================
# Paths
# ============================================================

TOOLS_DIR = Path(__file__).resolve().parent
CPP_DIR = TOOLS_DIR.parent

DEPS_DIR = CPP_DIR / "deps"

RAYLIB_DIR = DEPS_DIR / "raylib"
RAYLIB_HEADER = RAYLIB_DIR / "src" / "raylib.h"
RAYMATH_HEADER = RAYLIB_DIR / "src" / "raymath.h"
RLGL_HEADER = RAYLIB_DIR / "src" / "rlgl.h"
RCAMERA_HEADER = RAYLIB_DIR / "src" / "rcamera.h"


RLPARSER_SOURCE = TOOLS_DIR / "rlparser.c"

API_DIR = DEPS_DIR / "api"

RAYLIB_API_DIR = API_DIR / "raylib"
SELENE_API_DIR = API_DIR / "selene"

# Per-header Lua modules (one file per public header)
RAYLIB_MOD_LUA = RAYLIB_API_DIR / "raylib.lua"
RAYMATH_MOD_LUA = RAYLIB_API_DIR / "raymath.lua"
RLGL_MOD_LUA = RAYLIB_API_DIR / "rlgl.lua"
RCAMERA_MOD_LUA = RAYLIB_API_DIR / "rcamera.lua"

# Legacy combined name kept as alias path for tooling; no longer the primary output
RAYLIB_LUA = RAYLIB_MOD_LUA

RAYLIB_H = (
    RAYLIB_API_DIR
    / "raylib-lua.h"
)

SELENE_H = (
    SELENE_API_DIR
    / "selene.h"
)


# ============================================================
# Temporary rlparser files
# ============================================================

WORK_DIR = (
    Path(tempfile.gettempdir())
    / "selene-rlparser"
)

RLPARSER_BINARY = (
    WORK_DIR
    / "rlparser"
)

RAYLIB_JSON = (
    WORK_DIR
    / "raylib.json"
)

RAYMATH_JSON = (
    WORK_DIR
    / "raymath.json"
)

RLGL_JSON = (
    WORK_DIR
    / "rlgl.json"
)

RCAMERA_JSON = (
    WORK_DIR
    / "rcamera.json"
)

CORE_FLAT_HEADER = WORK_DIR / "selene-core.h"
CORE_JSON = WORK_DIR / "selene-core.json"

# ============================================================
# LuaJIT FFI native types
# ============================================================

FFI_NATIVE_TYPES = {
    "void",
    "char",
    "signed char",
    "unsigned char",
    "short",
    "unsigned short",
    "int",
    "unsigned int",
    "long",
    "unsigned long",
    "long long",
    "unsigned long long",
    "float",
    "double",
    "size_t",
    "ptrdiff_t",
    "bool",
}


# ============================================================
# FFI integer aliases supplied by generator
# ============================================================

FFI_BASE_ALIASES = {
    "uint8_t",
    "uint16_t",
    "uint32_t",
    "uint64_t",
    "int8_t",
    "int16_t",
    "int32_t",
    "int64_t",
    "uintptr_t",
    "intptr_t",
}


# ============================================================
# Manual platform/opaque types
# ============================================================

MANUAL_OPAQUE_TYPES = {
}

RAYLIB_EXTERNAL_TYPES = {
    "Vector2", "Vector3", "Vector4", "Matrix", "Color", "Rectangle",
    "Image", "Texture", "Texture2D", "RenderTexture", "RenderTexture2D",
    "NPatchInfo", "GlyphInfo", "Font", "Camera3D", "Camera2D",
    "Mesh", "Shader", "MaterialMap", "Material", "Transform",
    "BoneInfo", "Model", "ModelAnimation", "Ray", "RayCollision",
    "BoundingBox", "Wave", "AudioStream", "Sound", "Music",
    "VrDeviceInfo", "VrStereoConfig",
}



# ============================================================
# C keywords / qualifiers
# ============================================================

C_QUALIFIERS = {
    "const",
    "volatile",
    "restrict",
    "struct",
    "enum",
    "union",
    "signed",
    "unsigned",
}


# ============================================================
# Utility
# ============================================================

def fail(message: str) -> None:
    raise RuntimeError(message)


def read_text(path: Path) -> str:
    return path.read_text(
        encoding="utf-8",
        errors="replace"
    )


def write_text(
    path: Path,
    content: str
) -> None:

    path.parent.mkdir(
        parents=True,
        exist_ok=True
    )

    path.write_text(
        content,
        encoding="utf-8"
    )


def lua_string(
    value: str
) -> str:

    value = (
        str(value)
        .replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\r", "\\r")
        .replace("\n", "\n")
    )

    return f'"{value}"'


def sanitize_comment(
    text: str
) -> str:

    if not text:
        return ""

    text = (
        str(text)
        .replace("\r", " ")
        .replace("\n", " ")
    )

    return re.sub(
        r"\s+",
        " ",
        text
    ).strip()


def is_valid_lua_identifier(
    name: str
) -> bool:

    if not name:
        return False

    return (
        re.fullmatch(
            r"[A-Za-z_][A-Za-z0-9_]*",
            str(name)
        )
        is not None
    )


# ============================================================
# C source helpers
# ============================================================

def strip_c_comments(
    text: str
) -> str:

    result = []

    i = 0
    length = len(text)

    in_block_comment = False
    in_line_comment = False
    in_string = False
    in_char = False
    escaped = False

    while i < length:

        current = text[i]

        # ----------------------------------------------------
        # Block comment
        # ----------------------------------------------------

        if in_block_comment:

            if (
                current == "*"
                and i + 1 < length
                and text[i + 1] == "/"
            ):

                result.append(" ")
                result.append(" ")

                i += 2

                in_block_comment = False

                continue

            if current == "\n":

                result.append("\n")

            else:

                result.append(" ")

            i += 1

            continue

        # ----------------------------------------------------
        # Line comment
        # ----------------------------------------------------

        if in_line_comment:

            if current == "\n":

                result.append("\n")

                in_line_comment = False

            else:

                result.append(" ")

            i += 1

            continue

        # ----------------------------------------------------
        # String
        # ----------------------------------------------------

        if in_string:

            result.append(current)

            if escaped:

                escaped = False

            elif current == "\\":

                escaped = True

            elif current == '"':

                in_string = False

            i += 1

            continue

        # ----------------------------------------------------
        # Character literal
        # ----------------------------------------------------

        if in_char:

            result.append(current)

            if escaped:

                escaped = False

            elif current == "\\":

                escaped = True

            elif current == "'":

                in_char = False

            i += 1

            continue

        # ----------------------------------------------------
        # Enter block comment
        # ----------------------------------------------------

        if (
            current == "/"
            and i + 1 < length
            and text[i + 1] == "*"
        ):

            result.append(" ")
            result.append(" ")

            i += 2

            in_block_comment = True

            continue

        # ----------------------------------------------------
        # Enter line comment
        # ----------------------------------------------------

        if (
            current == "/"
            and i + 1 < length
            and text[i + 1] == "/"
        ):

            result.append(" ")
            result.append(" ")

            i += 2

            in_line_comment = True

            continue

        # ----------------------------------------------------
        # Enter string
        # ----------------------------------------------------

        if current == '"':

            result.append(current)

            in_string = True

            i += 1

            continue

        # ----------------------------------------------------
        # Enter char
        # ----------------------------------------------------

        if current == "'":

            result.append(current)

            in_char = True

            i += 1

            continue

        result.append(current)

        i += 1

    return "".join(result)


# ============================================================
# Raylib version
# ============================================================

def detect_raylib_version(
    source: str
) -> str:

    match = re.search(
        r'^[ \t]*#define[ \t]+RAYLIB_VERSION[ \t]+"([^"]+)"',
        source,
        re.MULTILINE
    )

    if match:

        return match.group(1)

    major = re.search(
        r'^[ \t]*#define[ \t]+RAYLIB_VERSION_MAJOR[ \t]+([0-9]+)',
        source,
        re.MULTILINE
    )

    minor = re.search(
        r'^[ \t]*#define[ \t]+RAYLIB_VERSION_MINOR[ \t]+([0-9]+)',
        source,
        re.MULTILINE
    )

    patch = re.search(
        r'^[ \t]*#define[ \t]+RAYLIB_VERSION_PATCH[ \t]+([0-9]+)',
        source,
        re.MULTILINE
    )

    if major and minor and patch:

        return (
            f"{major.group(1)}."
            f"{minor.group(1)}."
            f"{patch.group(1)}"
        )

    return "unknown"


# ============================================================
# Raylib function counting
# ============================================================

def extract_rlapi_function_names(
    source: str
) -> list[str]:

    names = []

    pattern = re.compile(
        r"(?m)^[ \t]*RLAPI[ \t]+"
        r".*?"
        r"\b([A-Za-z_][A-Za-z0-9_]*)"
        r"\s*\("
    )

    for match in pattern.finditer(
        source
    ):

        name = match.group(1)

        if name not in names:

            names.append(name)

    return names


def extract_api_function_names(source: str, api_define: str) -> list[str]:
    """Use Selene's independent C declaration parser for public API inventory."""
    return [
        declaration.name
        for declaration in parse_exported_functions(source, api_define)
    ]


def ast_functions_for_ffi(header_ast) -> list[dict]:
    """Lower parsed function declarations directly to LuaJIT FFI cdecls.

    Parameter declarations are retained verbatim because splitting C
    declarators into a base type and identifier is not ABI-safe for arrays,
    callbacks, and nested pointer declarators.
    """
    lowered = []
    for function in header_ast.functions:
        parameters = [
            parameter.declaration.strip()
            for parameter in function.parameters
            if parameter.declaration.strip()
        ]
        if not parameters:
            parameters = ["void"]
        elif parameters == ["void"]:
            pass
        cdecl = (
            f"{function.return_type.strip()} {function.name}"
            f"({', '.join(parameters)});"
        )
        lowered.append({
            "name": function.name,
            "returnType": function.return_type.strip(),
            "callingConvention": function.calling_convention,
            "params": [],
            "description": "",
            "_ast_cdecl": cdecl,
        })
    return lowered


def validate_enum_inventory(ast_enums, legacy_enums, context: str) -> None:
    # C/C++ compatibility headers may expose the language boolean
    # literals as enum-like tokens after platform preprocessing. They are
    # not public library constants and rlparser correctly omits them.
    ast_names = {
        item.name
        for enum in ast_enums
        for item in enum.enumerators
        if item.name not in {"true", "false"}
    }
    legacy_names = {
        value.get("name")
        for enum in legacy_enums
        for value in enum.get("values", [])
        if value.get("name")
    }
    if ast_names != legacy_names:
        missing = sorted(legacy_names - ast_names)
        extra = sorted(ast_names - legacy_names)
        fail(
            f"AST/legacy enum inventory mismatch for {context}: "
            f"AST={len(ast_names)}, legacy={len(legacy_names)}, "
            f"missing_from_AST={missing[:12]}, extra_in_AST={extra[:12]}"
        )


def validate_header_function_inventory(
    source: str,
    data: dict,
    api_define: str,
    header_name: str,
) -> None:
    expected = set(extract_api_function_names(source, api_define))
    parsed = {
        item.get("name")
        for item in data.get("functions", [])
        if item.get("name")
    }
    missing = sorted(expected - parsed)
    extra = sorted(parsed - expected)
    if missing or extra:
        details = [
            f"Public API inventory mismatch for {header_name} ({api_define}).",
            f"  Header declarations: {len(expected)}",
            f"  rlparser functions:  {len(parsed)}",
        ]
        if missing:
            details.append("Missing from rlparser:")
            details.extend(f"  - {name}" for name in missing)
        if extra:
            details.append("Not declared by header:")
            details.extend(f"  - {name}" for name in extra)
        fail("\n".join(details))


def validate_raylib_function_count(
    source: str,
    data: dict
) -> None:

    header_functions = (
        extract_rlapi_function_names(
            source
        )
    )

    json_functions = (
        data.get(
            "functions",
            []
        )
    )

    header_count = len(
        header_functions
    )

    json_count = len(
        json_functions
    )

    if header_count != json_count:

        json_names = {
            item.get(
                "name"
            )
            for item in json_functions
            if item.get("name")
        }

        header_names = set(
            header_functions
        )

        missing = sorted(
            header_names - json_names
        )

        extra = sorted(
            json_names - header_names
        )

        message = (
            "Raylib function count mismatch.\n\n"
            f"  raylib.h RLAPI functions: {header_count}\n"
            f"  rlparser JSON functions:  {json_count}\n"
        )

        if missing:

            message += (
                "\nMissing from rlparser JSON:\n"
                + "\n".join(
                    f"  - {name}"
                    for name in missing
                )
                + "\n"
            )

        if extra:

            message += (
                "\nExtra in rlparser JSON:\n"
                + "\n".join(
                    f"  - {name}"
                    for name in extra
                )
                + "\n"
            )

        fail(
            message
        )


# ============================================================
# Numeric literals
# ============================================================

def normalize_c_numeric_literal(
    literal: str
) -> str | None:

    literal = str(
        literal
    ).strip()

    # --------------------------------------------------------
    # Remove outer parentheses
    # --------------------------------------------------------

    while (
        literal.startswith("(")
        and literal.endswith(")")
    ):

        inner = literal[
            1:-1
        ].strip()

        if not inner:
            break

        literal = inner

    # --------------------------------------------------------
    # Hexadecimal integer
    # --------------------------------------------------------

    if re.fullmatch(
        r"[+-]?0[xX][0-9A-Fa-f]+[uUlL]*",
        literal
    ):

        return re.sub(
            r"[uUlL]+$",
            "",
            literal
        )

    # --------------------------------------------------------
    # Decimal integer
    # --------------------------------------------------------

    if re.fullmatch(
        r"[+-]?[0-9]+[uUlL]*",
        literal
    ):

        return re.sub(
            r"[uUlL]+$",
            "",
            literal
        )

    # --------------------------------------------------------
    # Floating point
    # --------------------------------------------------------

    if re.fullmatch(
        r"[+-]?(?:"
        r"(?:[0-9]+\.[0-9]*|\.[0-9]+)"
        r"(?:[eE][+-]?[0-9]+)?"
        r"|"
        r"[0-9]+[eE][+-]?[0-9]+"
        r")"
        r"[fFlL]?",
        literal
    ):

        return re.sub(
            r"[fFlL]$",
            "",
            literal
        )

    return None


# ============================================================
# Direct source #define extraction
#
# rlparser is authoritative for the C API, but some important
# Raylib constants are C macros that do not become exported
# ffi.C symbols.
#
# Example:
#
#   #define GREEN CLITERAL(Color){ 0, 228, 48, 255 }
#
# These must become:
#
#   raylib.GREEN = raylib.Color(0, 228, 48, 255)
# ============================================================

def join_preprocessor_lines(
    source: str
) -> str:

    lines = source.splitlines()

    result = []

    current = ""

    for line in lines:

        stripped = line.rstrip()

        if current:

            current += stripped.lstrip()

        else:

            current = stripped

        if current.endswith("\\"):

            current = current[:-1]

            continue

        result.append(
            current
        )

        current = ""

    if current:

        result.append(
            current
        )

    return "\n".join(
        result
    )


def classify_source_define(
    name: str,
    value: str
) -> str:

    del name

    value = str(
        value
    ).strip()

    if not value:

        return "GUARD"

    # --------------------------------------------------------
    # Raylib Color compound literals.
    #
    # Supported:
    #
    #   CLITERAL(Color){...}
    #   (Color){...}
    #   Color{...}
    # --------------------------------------------------------

    color_pattern = re.compile(
        r"^(?:"
        r"CLITERAL\s*\(\s*Color\s*\)"
        r"|\(\s*Color\s*\)"
        r"|Color"
        r")\s*\{"
    )

    if color_pattern.match(
        value
    ):

        return "COLOR"

    # --------------------------------------------------------
    # String literal.
    # --------------------------------------------------------

    if (
        value.startswith('"')
        and value.endswith('"')
    ):

        return "STRING"

    # --------------------------------------------------------
    # Character literal.
    # --------------------------------------------------------

    if (
        len(value) >= 3
        and value.startswith("'")
        and value.endswith("'")
    ):

        return "CHAR"

    # --------------------------------------------------------
    # Numeric literal.
    # --------------------------------------------------------

    numeric = normalize_c_numeric_literal(
        value
    )

    if numeric is not None:

        if (
            "." in numeric
            or "e" in numeric.lower()
        ):

            return "FLOAT"

        return "INT"

    # --------------------------------------------------------
    # Simple macro alias.
    # --------------------------------------------------------

    if re.fullmatch(
        r"[A-Za-z_][A-Za-z0-9_]*",
        value
    ):

        return "MACRO"

    # --------------------------------------------------------
    # Simple expression.
    # --------------------------------------------------------

    if re.fullmatch(
        r"[A-Za-z0-9_().+\-*/% \t]+",
        value
    ):

        return "UNKNOWN"

    return "UNKNOWN"



def extract_source_enums(source: str) -> list[dict]:
    """Parse typedef enum { ... } Name; blocks from a C header.

    rlparser sometimes misses enums (especially in non-raylib headers).
    Returns a list compatible with build_ffi_declarations / render_enum:
        { "name": "Orientation", "description": "", "values": [
            {"name": "ORIENTATION_PORTRAIT", "value": "0", "description": ""}, ...
        ]}
    """
    import re

    enums: list[dict] = []
    # Match typedef enum { body } Name;
    pattern = re.compile(
        r"typedef\s+enum\s*(?:\w+)?\s*\{([^}]*)\}\s*(\w+)\s*;",
        re.MULTILINE | re.DOTALL,
    )

    for match in pattern.finditer(source):
        body = match.group(1)
        name = match.group(2)
        values = []
        # Split on commas, ignore empty
        for part in body.split(","):
            part = part.strip()
            if not part:
                continue
            # Remove trailing comments
            part = re.sub(r"/\*.*?\*/", "", part)
            part = re.sub(r"//.*?$", "", part, flags=re.MULTILINE)
            part = part.strip()
            if not part:
                continue
            if "=" in part:
                vname, vval = part.split("=", 1)
                vname = vname.strip()
                vval = vval.strip()
            else:
                vname = part
                vval = ""
            if not re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", vname):
                continue
            values.append(
                {
                    "name": vname,
                    "value": vval,
                    "description": "",
                }
            )
        # Assign sequential values where omitted
        next_val = 0
        for v in values:
            raw = v.get("value")
            if raw is None or raw == "":
                v["value"] = str(next_val)
                next_val += 1
            else:
                try:
                    next_val = int(str(raw), 0) + 1
                except ValueError:
                    next_val += 1

        if name and values:
            enums.append(
                {
                    "name": name,
                    "description": "",
                    "values": values,
                }
            )
    return enums


def merge_enums(parser_enums: list[dict], source_enums: list[dict]) -> list[dict]:
    by_name = {}
    for e in parser_enums or []:
        n = e.get("name")
        if n:
            by_name[n] = e
    for e in source_enums or []:
        n = e.get("name")
        if n and n not in by_name:
            by_name[n] = e
        elif n and n in by_name:
            # Prefer source if parser has empty values
            existing = by_name[n]
            if not existing.get("values") and e.get("values"):
                by_name[n] = e
    return list(by_name.values())


def extract_source_defines(
    source: str
) -> list[dict]:

    cleaned = strip_c_comments(
        source
    )

    cleaned = join_preprocessor_lines(
        cleaned
    )

    pattern = re.compile(
        r"(?m)^[ \t]*#define[ \t]+"
        r"([A-Za-z_][A-Za-z0-9_]*)"
        r"(\([^)]*\))?"
        r"[ \t]*(.*)$"
    )

    defines = []

    for match in pattern.finditer(
        cleaned
    ):

        name = match.group(1)

        parameters = match.group(2)

        value = (
            match.group(3)
            or ""
        ).strip()

        # ----------------------------------------------------
        # Function-like macros are never emitted as Lua fields.
        # ----------------------------------------------------

        if parameters is not None:

            continue

        defines.append(
            {
                "name": name,
                "type": classify_source_define(
                    name,
                    value
                ),
                "value": value,
            }
        )

    return defines


def merge_defines(
    parser_defines: list[dict],
    source_defines: list[dict]
) -> list[dict]:

    merged = {}

    # --------------------------------------------------------
    # Start from rlparser.
    # --------------------------------------------------------

    for define in parser_defines:

        if not isinstance(
            define,
            dict
        ):

            continue

        name = define.get(
            "name"
        )

        if not name:

            continue

        merged[name] = dict(
            define
        )

    # --------------------------------------------------------
    # Supplement/repair using original source definitions.
    # --------------------------------------------------------

    for define in source_defines:

        name = define.get(
            "name"
        )

        if not name:

            continue

        existing = merged.get(
            name
        )

        if existing is None:

            merged[name] = dict(
                define
            )

            continue

        source_type = define.get(
            "type"
        )

        existing_type = existing.get(
            "type"
        )

        # Color macros are always taken from the original header.
        if source_type == "COLOR":

            merged[name] = dict(
                define
            )

            continue

        # Improve missing/weak parser information.
        if existing_type in {
            None,
            "",
            "UNKNOWN",
            "MACRO",
        } and source_type not in {
            "UNKNOWN",
            "MACRO",
        }:

            merged[name] = dict(
                define
            )

            continue

        if not existing.get(
            "value"
        ) and define.get(
            "value"
        ):

            merged[name]["value"] = define[
                "value"
            ]

    return [
        define
        for define in merged.values()
        if is_valid_lua_identifier(
            define.get(
                "name",
                ""
            )
        )
    ]


def validate_raylib_color_defines(
    source: str,
    lua_source: str
) -> None:

    source_defines = extract_source_defines(
        source
    )

    expected = [
        define.get(
            "name"
        )
        for define in source_defines
        if define.get("type") == "COLOR"
        and define.get("name")
    ]

    missing = []

    for name in expected:

        pattern = re.compile(
            rf"(?m)^[ \t]*"
            rf"raylib\.{re.escape(name)}"
            rf"[ \t]*="
        )

        if not pattern.search(
            lua_source
        ):

            missing.append(
                name
            )

    if missing:

        fail(
            "Raylib Color defines were not generated:\n"
            + "\n".join(
                f"  - {name}"
                for name in missing
            )
        )


# ============================================================
# C type helpers
# ============================================================

def normalize_c_type(
    type_name: str
) -> str:

    if not type_name:
        return ""

    type_name = str(
        type_name
    ).strip()

    type_name = type_name.replace(
        " *",
        "*"
    )

    type_name = re.sub(
        r"\s+",
        " ",
        type_name
    )

    return type_name.strip()


def extract_type_names(
    type_name: str
) -> set[str]:

    if not type_name:
        return set()

    return set(
        re.findall(
            r"\b[A-Za-z_][A-Za-z0-9_]*\b",
            type_name
        )
    )



def build_alias_map(aliases: list[dict]) -> dict[str, str]:
    """Map alias name -> underlying type string (one level)."""
    mapping: dict[str, str] = {}
    for alias in aliases or []:
        name = alias.get("name") or ""
        atype = normalize_c_type(alias.get("type") or "")
        if name and atype and name != "bool":
            mapping[name] = atype
    return mapping


def resolve_type_aliases(type_str: str, alias_map: dict[str, str], depth: int = 0) -> str:
    """Replace alias type tokens with their underlying types (recursive, safe).

    Example: Texture2D -> Texture, RenderTexture2D -> RenderTexture, Camera -> Camera3D
    Handles pointers/qualifiers: 'const Texture2D *' -> 'const Texture *'
    """
    if not type_str or depth > 8:
        return type_str

    type_str = normalize_c_type(type_str)
    base = base_type_name(type_str)
    if not base or base not in alias_map:
        return type_str

    underlying = alias_map[base]
    # Replace only the base token, preserve pointers/arrays/qualifiers
    # e.g. "Texture2D*" or "const Texture2D *"
    import re
    resolved = re.sub(
        rf"\b{re.escape(base)}\b",
        underlying,
        type_str,
        count=1,
    )
    return resolve_type_aliases(resolved, alias_map, depth + 1)


def base_type_name(
    type_name: str
) -> str:

    type_name = normalize_c_type(
        type_name
    )

    type_name = re.sub(
        r"\bconst\b",
        "",
        type_name
    )

    type_name = re.sub(
        r"\bvolatile\b",
        "",
        type_name
    )

    type_name = re.sub(
        r"\brestrict\b",
        "",
        type_name
    )

    type_name = type_name.strip()

    type_name = type_name.replace(
        "*",
        ""
    )

    type_name = re.sub(
        r"\[[^\]]*\]",
        "",
        type_name
    )

    type_name = type_name.strip()

    if type_name.startswith(
        "struct "
    ):

        type_name = type_name[
            len("struct "):
        ].strip()

    if type_name.startswith(
        "enum "
    ):

        type_name = type_name[
            len("enum "):
        ].strip()

    return type_name


def is_pointer_type(
    type_name: str
) -> bool:

    return "*" in normalize_c_type(
        type_name
    )


def is_native_type(
    type_name: str
) -> bool:

    normalized = normalize_c_type(
        type_name
    )

    return (
        normalized in FFI_NATIVE_TYPES
        or normalized in FFI_BASE_ALIASES
    )


# ============================================================
# rlparser
# ============================================================

def ensure_rlparser() -> Path:
    """Build rlparser with a content-addressed cache."""
    if not RLPARSER_SOURCE.is_file():
        fail("rlparser source not found: " + str(RLPARSER_SOURCE))
    WORK_DIR.mkdir(parents=True, exist_ok=True)
    configured_cc = os.environ.get("CC", "").strip()
    compiler = shlex.split(configured_cc) if configured_cc else []
    if not compiler:
        found = next((shutil.which(x) for x in ("cc", "clang", "gcc") if shutil.which(x)), None)
        if not found:
            fail("No host C compiler found. Install cc, clang or gcc, or set CC.")
        compiler = [found]
    compiler_path = shutil.which(compiler[0]) or compiler[0]
    try:
        version = subprocess.run([compiler_path, "--version"], stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT, text=True, check=False).stdout.splitlines()[0]
    except (OSError, IndexError):
        version = compiler_path
    digest = hashlib.sha256(RLPARSER_SOURCE.read_bytes() + version.encode("utf-8")).hexdigest()[:16]
    suffix = ".exe" if os.name == "nt" else ""
    binary = WORK_DIR / ("rlparser-" + digest + suffix)
    if not binary.is_file():
        print("Building rlparser...")
        temporary = binary.with_name(binary.name + "." + str(os.getpid()) + ".tmp")
        command = compiler + ["-O2", "-std=c99", str(RLPARSER_SOURCE), "-o", str(temporary)]
        try:
            result = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, check=False)
            if result.returncode != 0:
                fail("Failed to build rlparser:\n" + result.stdout + result.stderr)
            if not temporary.is_file():
                fail("Compiler succeeded but did not create rlparser.")
            temporary.replace(binary)
        finally:
            if temporary.exists():
                temporary.unlink()
    else:
        print("Using cached rlparser...")
    return binary


def decode_rlparser_json(raw: bytes, output: Path) -> dict:
    """Decode parser JSON, falling back to Windows-1252 for legacy comments.

    rlparser copies comment bytes from headers into JSON strings. A few
    upstream headers may contain Windows-1252 bytes; keep UTF-8 as the
    preferred encoding and fall back only after strict UTF-8 decoding fails.
    JSON syntax is still parsed strictly in either encoding.
    """
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        text = raw.decode("cp1252", errors="replace")
    try:
        return json.loads(text)
    except json.JSONDecodeError as exc:
        fail(
            "Invalid JSON generated by rlparser:\n"
            f"  {output}\n\n"
            f"{exc}"
        )


def run_rlparser(
    parser: Path,
    header: Path,
    output: Path,
    define: str,
    truncate_after: str | None = None,
) -> dict:

    output.parent.mkdir(
        parents=True,
        exist_ok=True
    )

    if output.exists():

        output.unlink()

    command = [
        str(parser),

        "--input",
        str(header),

        "--output",
        str(output),

        "--format",
        "JSON",

        "--define",
        define,
    ]

    # rlgl.h contains a large implementation section after its public API.
    # rlparser is intentionally a lightweight line parser with fixed limits;
    # use its native truncation option so it only scans the declaration section.
    if truncate_after:
        command.extend(["--truncate", truncate_after])

    result = subprocess.run(
        command,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        encoding="utf-8",
        errors="replace",
        check=False,
    )

    if result.returncode != 0:

        fail(
            f"rlparser failed for:\n"
            f"  {header}\n\n"
            f"stdout:\n"
            f"{result.stdout}\n"
            f"stderr:\n"
            f"{result.stderr}"
        )

    if not output.exists():

        fail(
            "rlparser completed successfully "
            "but did not generate:\n"
            f"  {output}"
        )

    data = decode_rlparser_json(output.read_bytes(), output)

    validate_parser_data(
        data,
        header.name
    )

    return data


def validate_parser_data(
    data: dict,
    module_name: str
) -> None:

    if not isinstance(
        data,
        dict
    ):

        fail(
            f"Invalid rlparser result for {module_name}: "
            "expected JSON object."
        )

    required = {
        "defines",
        "structs",
        "aliases",
        "enums",
        "callbacks",
        "functions",
    }

    missing = (
        required
        - set(data.keys())
    )

    if missing:

        fail(
            f"{module_name} JSON is missing fields:\n"
            + "\n".join(
                f"  - {name}"
                for name in sorted(missing)
            )
        )

    for field in required:

        if not isinstance(
            data.get(field),
            list
        ):

            fail(
                f"{module_name} JSON field "
                f"'{field}' must be a list."
            )


# ============================================================
# Type filtering
# ============================================================

def filter_structs(
    structs: list[dict],
    module_name: str | None = None,
) -> list[dict]:
    # The module name is accepted by per-header generators so callers can
    # apply module-specific filtering later. Structs are currently shared
    # across generated Raylib-family modules.
    del module_name
    return list(structs)


def filter_aliases(
    aliases: list[dict]
) -> list[dict]:

    result = []

    for alias in aliases:

        name = alias.get(
            "name",
            ""
        )

        if not name:

            continue

        if name == "bool":

            continue

        if name in FFI_BASE_ALIASES:

            continue

        result.append(
            alias
        )

    return result


def is_function_like_define(
    define: dict
) -> bool:

    # --------------------------------------------------------
    # Direct parameter information from rlparser.
    # --------------------------------------------------------

    for key in (
        "params",
        "parameters",
        "arguments",
        "args",
    ):

        value = define.get(
            key
        )

        if value:

            return True

    # --------------------------------------------------------
    # Some parser versions encode parameters in the name.
    # --------------------------------------------------------

    name = str(
        define.get(
            "name",
            ""
        )
    )

    if re.search(
        r"\([^)]*\)",
        name
    ):

        return True

    return False


def filter_defines(
    defines: list[dict]
) -> list[dict]:

    result = []

    for define in defines:

        if not isinstance(
            define,
            dict
        ):

            continue

        if is_function_like_define(
            define
        ):

            continue

        name = define.get(
            "name",
            ""
        )

        if not is_valid_lua_identifier(
            name
        ):

            continue

        result.append(
            define
        )

    return result


# ============================================================
# Known type collection
# ============================================================

def collect_known_type_names(
    data: dict,
    module_name: str
) -> set[str]:

    known = set()

    known.update(
        FFI_NATIVE_TYPES
    )

    known.update(
        FFI_BASE_ALIASES
    )

    known.update(
        MANUAL_OPAQUE_TYPES
    )

    for struct in filter_structs(
        data.get(
            "structs",
            []
        ),
        module_name
    ):

        name = struct.get(
            "name"
        )

        if name:

            known.add(
                name
            )

    for enum in data.get(
        "enums",
        []
    ):

        name = enum.get(
            "name"
        )

        if name:

            known.add(
                name
            )

    for alias in filter_aliases(
        data.get(
            "aliases",
            []
        )
    ):

        name = alias.get(
            "name"
        )

        if name:

            known.add(
                name
            )

    for callback in data.get(
        "callbacks",
        []
    ):

        name = callback.get(
            "name"
        )

        if name:

            known.add(
                name
            )

    return known


# ============================================================
# Opaque pointer types
# ============================================================

def collect_opaque_pointer_types(
    data: dict,
    module_name: str
) -> list[str]:

    known = collect_known_type_names(
        data,
        module_name
    )

    candidates = set()

    def inspect_type(
        type_name: str
    ) -> None:

        type_name = normalize_c_type(
            type_name
        )

        if not type_name:
            return

        if not is_pointer_type(
            type_name
        ):

            return

        if "(*" in type_name:

            return

        tokens = extract_type_names(
            type_name
        )

        for token in tokens:

            if token in known:
                continue

            if token in C_QUALIFIERS:
                continue

            if token in MANUAL_OPAQUE_TYPES:
                continue

            if token in FFI_NATIVE_TYPES:
                continue

            if token in FFI_BASE_ALIASES:
                continue

            candidates.add(
                token
            )

    # --------------------------------------------------------
    # Struct fields
    # --------------------------------------------------------

    for struct in filter_structs(
        data.get(
            "structs",
            []
        ),
        module_name
    ):

        for field in struct.get(
            "fields",
            []
        ):

            inspect_type(
                field.get(
                    "type",
                    ""
                )
            )

    # --------------------------------------------------------
    # Callback return / parameters
    # --------------------------------------------------------

    for callback in data.get(
        "callbacks",
        []
    ):

        inspect_type(
            callback.get(
                "returnType",
                ""
            )
        )

        for param in callback.get(
            "params",
            []
        ):

            inspect_type(
                param.get(
                    "type",
                    ""
                )
            )

    # --------------------------------------------------------
    # Function return / parameters
    # --------------------------------------------------------

    for function in data.get(
        "functions",
        []
    ):

        inspect_type(
            function.get(
                "returnType",
                ""
            )
        )

        for param in function.get(
            "params",
            []
        ):

            inspect_type(
                param.get(
                    "type",
                    ""
                )
            )

    # Keep only valid C identifiers (filter preprocessor noise from rlgl etc.)
    import re
    ident = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
    cleaned = [
        c for c in candidates
        if ident.match(c)
        and c not in ("if", "defined", "else", "endif")
        and not c.startswith("GRAPHICS_API")
        and "OPEN" not in c
    ]
    return sorted(cleaned)


def render_opaque_forward_declarations(
    opaque_types: list[str]
) -> list[str]:

    lines = []

    if not opaque_types:

        return lines

    lines.append(
        "/* Opaque internal types */"
    )

    lines.append("")

    for name in opaque_types:

        lines.append(
            f"typedef struct {name} {name};"
        )

    lines.append("")

    return lines


# ============================================================
# Struct dependency ordering
# ============================================================

def struct_dependencies(
    struct: dict,
    struct_names: set[str],
    aliases: dict[str, dict]
) -> set[str]:

    name = struct.get(
        "name",
        ""
    )

    dependencies = set()

    for field in struct.get(
        "fields",
        []
    ):

        field_type = normalize_c_type(
            field.get(
                "type",
                ""
            )
        )

        if not field_type:

            continue

        if is_pointer_type(
            field_type
        ):

            continue

        base = base_type_name(
            field_type
        )

        if base in struct_names:

            if base != name:

                dependencies.add(
                    base
                )

            continue

        alias = aliases.get(
            base
        )

        if alias is None:

            continue

        alias_type = normalize_c_type(
            alias.get(
                "type",
                ""
            )
        )

        alias_base = base_type_name(
            alias_type
        )

        if (
            alias_base
            and alias_base in struct_names
            and alias_base != name
        ):

            dependencies.add(
                alias_base
            )

    dependencies.discard(
        name
    )

    return dependencies


def order_structs(
    structs: list[dict],
    aliases: list[dict]
) -> list[dict]:

    if not structs:

        return []

    struct_map = {
        struct["name"]: struct
        for struct in structs
        if struct.get("name")
    }

    struct_names = set(
        struct_map
    )

    alias_map = {
        alias.get("name"): alias
        for alias in aliases
        if alias.get("name")
    }

    dependencies = {
        name: struct_dependencies(
            struct,
            struct_names,
            alias_map
        )
        for name, struct in struct_map.items()
    }

    ordered = []

    emitted = set()

    while len(emitted) < len(
        struct_map
    ):

        progress = False

        for name, struct in struct_map.items():

            if name in emitted:

                continue

            if dependencies[name].issubset(
                emitted
            ):

                ordered.append(
                    struct
                )

                emitted.add(
                    name
                )

                progress = True

        if progress:

            continue

        for name, struct in struct_map.items():

            if name not in emitted:

                ordered.append(
                    struct
                )

                emitted.add(
                    name
                )

        break

    return ordered


# ============================================================
# Alias ordering
# ============================================================

def alias_dependencies(
    alias: dict,
    alias_names: set[str]
) -> set[str]:

    alias_type = normalize_c_type(
        alias.get(
            "type",
            ""
        )
    )

    dependencies = set()

    for token in extract_type_names(
        alias_type
    ):

        if token in alias_names:

            dependencies.add(
                token
            )

    dependencies.discard(
        alias.get(
            "name",
            ""
        )
    )

    return dependencies


def order_aliases(
    aliases: list[dict]
) -> list[dict]:

    if not aliases:

        return []

    alias_map = {
        alias.get("name"): alias
        for alias in aliases
        if alias.get("name")
    }

    alias_names = set(
        alias_map
    )

    dependencies = {
        name: alias_dependencies(
            alias,
            alias_names
        )
        for name, alias in alias_map.items()
    }

    ordered = []

    emitted = set()

    while len(emitted) < len(
        alias_map
    ):

        progress = False

        for name, alias in alias_map.items():

            if name in emitted:

                continue

            if dependencies[name].issubset(
                emitted
            ):

                ordered.append(
                    alias
                )

                emitted.add(
                    name
                )

                progress = True

        if progress:

            continue

        for name, alias in alias_map.items():

            if name not in emitted:

                ordered.append(
                    alias
                )

                emitted.add(
                    name
                )

        break

    return ordered


# ============================================================
# Struct forward declarations
# ============================================================

def render_struct_forward_declarations(
    structs: list[dict]
) -> list[str]:

    lines = []

    if not structs:

        return lines

    lines.append(
        "/* Structure forward declarations */"
    )

    lines.append("")

    for struct in structs:

        name = struct.get(
            "name",
            ""
        )

        if not name:

            continue

        lines.append(
            f"typedef struct {name} {name};"
        )

    lines.append("")

    return lines


# ============================================================
# Struct rendering
# ============================================================

def render_struct(
    struct: dict,
    alias_map: dict[str, str] | None = None,
) -> list[str]:

    lines = []

    name = struct["name"]
    alias_map = alias_map or {}

    description = sanitize_comment(
        struct.get(
            "description",
            ""
        )
    )

    if description:

        lines.append(
            f"/* {description} */"
        )

    lines.append(
        f"struct {name} {{"
    )

    for field in struct.get(
        "fields",
        []
    ):

        field_type = resolve_type_aliases(
            normalize_c_type(
                field.get(
                    "type",
                    ""
                )
            ),
            alias_map,
        )

        field_name = field.get(
            "name",
            ""
        )

        if (
            not field_type
            or not field_name
        ):

            continue

        # LuaJIT FFI does not accept preprocessor / switch / keyword garbage
        if "#" in field_type or "#" in field_name:
            continue
        if "defined(" in field_type or "defined(" in field_name:
            continue
        if ":" in field_type or ":" in field_name or ";" in field_type:
            continue
        if field_name in {
            "auto", "break", "case", "char", "const", "continue", "default", "do",
            "double", "else", "enum", "extern", "float", "for", "goto", "if",
            "inline", "int", "long", "register", "restrict", "return", "short",
            "signed", "sizeof", "static", "struct", "switch", "typedef", "union",
            "unsigned", "void", "volatile", "while",
        }:
            continue

        # ----------------------------------------------------
        # Arrays
        # ----------------------------------------------------

        array_match = re.match(
            r"^(.*)\[(.*?)\]$",
            field_type
        )

        if array_match:

            field_type = (
                array_match.group(1)
                .strip()
            )

            array_size = (
                array_match.group(2)
                .strip()
            )

            field_name = (
                f"{field_name}"
                f"[{array_size}]"
            )

        field_description = sanitize_comment(
            field.get(
                "description",
                ""
            )
        )

        line = (
            f"    {field_type} "
            f"{field_name};"
        )

        if field_description:

            line += (
                f" /* "
                f"{field_description}"
                f" */"
            )

        lines.append(
            line
        )

    lines.append(
        "};"
    )

    return lines


# ============================================================
# Alias rendering
# ============================================================

def render_alias(
    alias: dict
) -> str:

    alias_type = normalize_c_type(
        alias.get(
            "type",
            ""
        )
    )

    alias_name = alias.get(
        "name",
        ""
    )

    if (
        not alias_type
        or not alias_name
    ):

        return ""

    if alias_name == "bool":

        return ""

    if alias_name in FFI_BASE_ALIASES:

        return ""

    return (
        f"typedef "
        f"{alias_type} "
        f"{alias_name};"
    )


# ============================================================
# Enum rendering
# ============================================================

def render_enum(
    enum: dict
) -> list[str]:

    lines = []

    name = enum.get(
        "name",
        ""
    )

    if not name:

        return lines

    description = sanitize_comment(
        enum.get(
            "description",
            ""
        )
    )

    if description:

        lines.append(
            f"/* {description} */"
        )

    lines.append(
        "typedef enum {"
    )

    values = enum.get(
        "values",
        []
    )

    valid_values = [
        value
        for value in values
        if value.get("name")
    ]

    for index, value in enumerate(
        valid_values
    ):

        value_name = value.get(
            "name"
        )

        value_integer = value.get(
            "value"
        )

        numeric = normalize_c_numeric_literal(
            value_integer
        )

        if numeric is None and value_integer not in (None, ""):
            numeric = str(value_integer)

        value_description = sanitize_comment(
            value.get(
                "description",
                ""
            )
        )

        suffix = ","

        if index == len(
            valid_values
        ) - 1:

            suffix = ""

        if numeric is None or numeric == "":
            # C allows omitting value (sequential)
            line = f"    {value_name}{suffix}"
        else:
            line = (
                f"    {value_name}"
                f" = {numeric}"
                f"{suffix}"
            )

        if value_description:

            line += (
                f" /* "
                f"{value_description}"
                f" */"
            )

        lines.append(
            line
        )

    lines.append(
        f"}} {name};"
    )

    return lines


# ============================================================
# Callback rendering
# ============================================================

def render_callback(
    callback: dict
) -> list[str]:

    lines = []

    description = sanitize_comment(
        callback.get(
            "description",
            ""
        )
    )

    if description:

        lines.append(
            f"/* {description} */"
        )

    return_type = normalize_c_type(
        callback.get(
            "returnType",
            "void"
        )
    )

    name = callback.get(
        "name",
        ""
    )

    if not name:

        return lines

    params = []

    for param in callback.get(
        "params",
        []
    ):

        param_type = normalize_c_type(
            param.get(
                "type",
                ""
            )
        )

        param_name = param.get(
            "name",
            ""
        )

        if not param_type:

            continue

        # ----------------------------------------------------
        # Variadic parameter.
        # ----------------------------------------------------

        if param_type == "...":

            params.append(
                "..."
            )

            continue

        if param_name:

            params.append(
                f"{param_type} "
                f"{param_name}"
            )

        else:

            params.append(
                param_type
            )

    if not params:

        params.append(
            "void"
        )

    lines.append(
        f"typedef "
        f"{return_type} "
        f"(*{name})"
        f"({', '.join(params)});"
    )

    return lines


# ============================================================
# Function declaration rendering
# ============================================================

def render_function_cdecl(
    function: dict,
    alias_map: dict[str, str] | None = None,
) -> str:

    # Selene's parser preserves complete C parameter declarators. Prefer that
    # representation over reconstructing types from split type/name fields:
    # reconstruction loses arrays, qualifiers and function-pointer syntax.
    ast_cdecl = function.get("_ast_cdecl")
    if ast_cdecl:
        return ast_cdecl

    alias_map = alias_map or {}

    return_type = resolve_type_aliases(
        normalize_c_type(
            function.get(
                "returnType",
                "void"
            )
        ),
        alias_map,
    )

    name = function.get(
        "name",
        ""
    )

    params = []

    for param in function.get(
        "params",
        []
    ):

        param_type = resolve_type_aliases(
            normalize_c_type(
                param.get(
                    "type",
                    ""
                )
            ),
            alias_map,
        )

        param_name = param.get(
            "name",
            ""
        )

        if not param_type:

            continue

        # ----------------------------------------------------
        # Variadic parameter.
        #
        # C/CFFI:
        #
        #     ...
        #
        # Never:
        #
        #     ... args
        # ----------------------------------------------------

        if param_type == "...":

            params.append(
                "..."
            )

            continue

        if param_name:

            params.append(
                f"{param_type} "
                f"{param_name}"
            )

        else:

            params.append(
                param_type
            )

    if not params:

        params.append(
            "void"
        )

    return (
        f"{return_type} "
        f"{name}"
        f"({', '.join(params)});"
    )


# ============================================================
# FFI base types
# ============================================================

def build_ffi_base_types() -> list[str]:

    return [
        "/* Basic integer types */",

        "typedef unsigned char uint8_t;",
        "typedef unsigned short uint16_t;",
        "typedef unsigned int uint32_t;",
        "typedef unsigned long long uint64_t;",

        "typedef signed char int8_t;",
        "typedef short int16_t;",
        "typedef int int32_t;",
        "typedef long long int64_t;",
        "typedef size_t uintptr_t;",
        "typedef ptrdiff_t intptr_t;",

        "",

    ]


def generate_ffi_types_module() -> None:
    """Generate the shared LuaJIT FFI primitive typedef module."""
    declarations = "\n".join(build_ffi_base_types())
    lua_source = (
        "-- AUTO-GENERATED FILE. Do not edit manually.\n"
        "local ffi = require('ffi')\n"
        "ffi.cdef[[\n" + declarations + "\n]]\n"
        "return true\n"
    )
    write_text(API_DIR / "ffi_types.lua", lua_source)
    # The C compiler already provides these standard typedefs. Do not
    # replay LuaJIT's portable FFI aliases here: va_list and fixed-width
    # integer types differ by target ABI (notably MinGW).
    write_text(
        API_DIR / "ffi_types_ffi_validate.c",
        "#include <stdbool.h>\n#include <stddef.h>\n"
        "#include <stdint.h>\n#include <stdarg.h>\n",
    )


def validate_ffi_declarations(declarations: str, module_name: str) -> None:
    """Catch use-before-define of struct/typedef names in the generated cdef.

    Walks the declaration text top-to-bottom, recording defined type names,
    and fails if a non-builtin identifier is used as a type before definition.
    """
    import re

    known = set(FFI_NATIVE_TYPES) | set(FFI_BASE_ALIASES) | {
        "va_list", "__va_list_tag", "size_t", "ptrdiff_t", "uintptr_t", "intptr_t",
    }

    # Also common opaque / system
    known.update({"FILE", "time_t", "off_t"})

    problems: list[str] = []

    # Track typedef struct X X and struct X { ... }
    for line_no, raw in enumerate(declarations.splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith("/*") or line.startswith("*") or line.startswith("//"):
            continue

        # typedef struct Name Name;
        m = re.match(r"typedef\s+struct\s+(\w+)\s+(\w+)\s*;", line)
        if m:
            known.add(m.group(1))
            known.add(m.group(2))
            continue

        # typedef <type> Alias;
        m = re.match(r"typedef\s+(.+?)\s+(\w+)\s*;", line)
        if m:
            known.add(m.group(2))
            continue

        # struct Name {
        m = re.match(r"struct\s+(\w+)\s*\{", line)
        if m:
            known.add(m.group(1))
            continue

        # enum Name {
        m = re.match(r"(?:typedef\s+)?enum\s+(\w+)?", line)
        if m and m.group(1):
            known.add(m.group(1))
            continue

        # typedef void (*Callback)(...);
        m = re.match(r"typedef\s+.+\(\s*\*\s*(\w+)\s*\)", line)
        if m:
            known.add(m.group(1))
            continue

        # Field or function: look for unknown type tokens used as types
        # Heuristic: words before '*' or field name or function name
        # Skip lines that are only closing braces / enum values
        if line.startswith("}") or "=" in line and not line.startswith("typedef"):
            # enum value lines
            if re.match(r"^[A-Z_][A-Z0-9_]*\s*=", line):
                continue

        # Function declaration: ReturnType Name(
        m = re.match(r"^([\w\s\*]+?)\s+(\w+)\s*\(", line)
        if m:
            ret = m.group(1).strip()
            for tok in extract_type_names(ret):
                if tok not in known and tok not in C_QUALIFIERS and not tok.startswith("__"):
                    # might be struct tag used without struct keyword
                    problems.append(
                        f"{module_name}:{line_no}: unknown return type token '{tok}' in: {line}"
                    )

        # Struct field: Type name;
        m = re.match(r"^([\w\s\*]+?)\s+(\w+(?:\s*\[\w*\])?)\s*;", line)
        if m and not line.startswith("typedef") and not line.startswith("struct"):
            ftype = m.group(1).strip()
            for tok in extract_type_names(ftype):
                if tok not in known and tok not in C_QUALIFIERS and not tok.startswith("__"):
                    problems.append(
                        f"{module_name}:{line_no}: unknown field type token '{tok}' in: {line}"
                    )

    if problems:
        # Only fail on clear alias-like issues to avoid false positives
        serious = [p for p in problems if any(
            x in p for x in (
                "Texture2D", "TextureCubemap", "RenderTexture2D", "Camera ",
                "Quaternion", "Vector4", "Vector2", "Vector3",
            )
        ) or "unknown" in p]
        # Dedup
        serious = list(dict.fromkeys(serious))
        if serious:
            preview = "\n".join(serious[:20])
            fail(
                f"FFI declaration order validation failed for module '{module_name}':\n"
                f"{preview}"
            )


# ============================================================
# Raylib-specific types
# ============================================================

def build_raylib_types() -> list[str]:

    return []


# ============================================================
# FFI declaration generation
# ============================================================

def build_ffi_declarations(
    data: dict,
    module_name: str,
    type_config: dict | None = None
) -> tuple[
    str,
    list[dict],
    list[dict],
    list[dict],
    list[dict],
    list[dict],
    list[dict]
]:

    structs = filter_structs(
        data.get(
            "structs",
            []
        )
    )

    aliases = filter_aliases(
        data.get(
            "aliases",
            []
        )
    )

    enums = list(
        data.get(
            "enums",
            []
        )
    )

    callbacks = list(
        data.get(
            "callbacks",
            []
        )
    )

    functions = list(
        data.get(
            "functions",
            []
        )
    )

    defines = filter_defines(
        data.get(
            "defines",
            []
        )
    )

    aliases = order_aliases(
        aliases
    )

    structs = order_structs(
        structs,
        aliases
    )

    alias_map = build_alias_map(aliases)

    opaque_types = (
        collect_opaque_pointer_types(
            data,
            module_name
        )
    )

    manual_opaque = set()

    if type_config:

        manual_opaque = set(
            type_config.get(
                "opaque",
                []
            )
        )

    # --------------------------------------------------------
    # Combine automatically detected and manual opaque types.
    # --------------------------------------------------------

    all_opaque = set(
        opaque_types
    )

    all_opaque.update(
        manual_opaque
    )

    # --------------------------------------------------------
    # Build declarations.
    # --------------------------------------------------------

    lines = []

    lines.extend(build_raylib_types())

    # --------------------------------------------------------
    # Opaque declarations
    # --------------------------------------------------------

    if all_opaque:

        lines.extend(
            render_opaque_forward_declarations(
                sorted(
                    all_opaque
                )
            )
        )

    # --------------------------------------------------------
    # Enums
    # --------------------------------------------------------

    if enums:

        lines.append(
            "/* Enums */"
        )

        lines.append("")

        for enum in enums:

            lines.extend(
                render_enum(
                    enum
                )
            )

            lines.append("")

    # --------------------------------------------------------
    # Struct forward declarations
    # --------------------------------------------------------

    lines.extend(
        render_struct_forward_declarations(
            structs
        )
    )

    # --------------------------------------------------------
    # Callbacks (MUST come before structs that reference them)
    # --------------------------------------------------------

    if callbacks:

        lines.append(
            "/* Callbacks */"
        )

        lines.append("")

        for callback in callbacks:

            lines.extend(
                render_callback(
                    callback
                )
            )

            lines.append("")

    # --------------------------------------------------------
    # Struct definitions (full bodies before aliases that
    # reference them, e.g. typedef Vector4 Quaternion)
    # --------------------------------------------------------

    if structs:

        lines.append(
            "/* Struct definitions */"
        )

        lines.append("")

        for struct in structs:

            lines.extend(
                render_struct(
                    struct,
                    alias_map,
                )
            )

            lines.append("")

    # --------------------------------------------------------
    # Aliases (after struct bodies so Vector4 etc. exist)
    # --------------------------------------------------------

    if aliases:

        lines.append(
            "/* Type aliases */"
        )

        lines.append("")

        for alias in aliases:

            rendered = render_alias(
                alias
            )

            if rendered:

                lines.append(
                    rendered
                )

        lines.append("")

    # --------------------------------------------------------
    # Functions
    # --------------------------------------------------------

    if functions:

        lines.append(
            "/* API */"
        )

        lines.append("")

        for function in functions:

            description = sanitize_comment(
                function.get(
                    "description",
                    ""
                )
            )

            if description:

                lines.append(
                    f"/* {description} */"
                )

            lines.append(
                render_function_cdecl(
                    function,
                    alias_map,
                )
            )

        lines.append("")

    declarations = "\n".join(
        lines
    )

    # Secondary modules intentionally omit shared struct definitions;
    # they require("raylib") first so types already exist in FFI.
    if module_name == "raylib":
        validate_ffi_declarations(declarations, module_name)

    return (
        declarations,
        defines,
        enums,
        aliases,
        structs,
        callbacks,
        functions
    )


# ============================================================
# Lua define rendering
# ============================================================

def render_color_define(
    module_name: str,
    name: str,
    value: str
) -> str | None:

    if not value:

        return None

    value = str(
        value
    ).strip()

    # --------------------------------------------------------
    # Remove CLITERAL(Color).
    # --------------------------------------------------------

    value = re.sub(
        r"^CLITERAL\s*\(\s*Color\s*\)",
        "",
        value
    ).strip()

    # --------------------------------------------------------
    # Remove (Color).
    # --------------------------------------------------------

    value = re.sub(
        r"^\(\s*Color\s*\)",
        "",
        value
    ).strip()

    # --------------------------------------------------------
    # Remove Color prefix.
    # --------------------------------------------------------

    value = re.sub(
        r"^Color",
        "",
        value
    ).strip()

    # --------------------------------------------------------
    # Remove outer parentheses.
    # --------------------------------------------------------

    while (
        value.startswith("(")
        and value.endswith(")")
    ):

        inner = value[
            1:-1
        ].strip()

        if not inner:

            break

        value = inner

    # --------------------------------------------------------
    # Match four components.
    # --------------------------------------------------------

    match = re.fullmatch(
        r"\{\s*"
        r"([^,]+)\s*,\s*"
        r"([^,]+)\s*,\s*"
        r"([^,]+)\s*,\s*"
        r"([^}]+)"
        r"\s*\}",
        value
    )

    if not match:

        return None

    components = []

    for component in match.groups():

        normalized = (
            normalize_c_numeric_literal(
                component.strip()
            )
        )

        if normalized is None:

            return None

        components.append(
            normalized
        )

    return (
        f"{module_name}.{name} = "
        f"{module_name}.Color("
        f"{components[0]}, "
        f"{components[1]}, "
        f"{components[2]}, "
        f"{components[3]}"
        f")"
    )


def render_define(
    define: dict,
    module_name: str
) -> str | None:

    # --------------------------------------------------------
    # NEVER emit function-like macros.
    # --------------------------------------------------------

    if is_function_like_define(
        define
    ):

        return None

    name = define.get(
        "name"
    )

    define_type = define.get(
        "type"
    )

    value = define.get(
        "value"
    )

    if not name:

        return None

    if not is_valid_lua_identifier(
        name
    ):

        return None

    if value is None:

        return None

    value_string = str(
        value
    ).strip()

    # --------------------------------------------------------
    # Empty defines / guards.
    # --------------------------------------------------------

    if not value_string:

        return None

    if define_type == "GUARD":

        return None

    # --------------------------------------------------------
    # Numeric defines.
    # --------------------------------------------------------

    if define_type in {
        "INT",
        "INT_MATH",
        "LONG",
        "LONG_MATH",
        "FLOAT",
        "FLOAT_MATH",
        "DOUBLE",
        "DOUBLE_MATH",
    }:

        # ----------------------------------------------------
        # Special Raylib conversion constants.
        # ----------------------------------------------------

        if (
            module_name == "raylib"
            and name == "DEG2RAD"
        ):

            return (
                "raylib.DEG2RAD = "
                "raylib.PI / 180.0"
            )

        if (
            module_name == "raylib"
            and name == "RAD2DEG"
        ):

            return (
                "raylib.RAD2DEG = "
                "180.0 / raylib.PI"
            )

        numeric = normalize_c_numeric_literal(
            value_string
        )

        if numeric is not None:

            return (
                f"{module_name}.{name} = "
                f"{numeric}"
            )

        # ----------------------------------------------------
        # Simple Lua-compatible arithmetic.
        # ----------------------------------------------------

        if re.fullmatch(
            r"[A-Za-z_][A-Za-z0-9_]*"
            r"(?:\s*"
            r"[+\-*/%]"
            r"\s*"
            r"(?:[A-Za-z_][A-Za-z0-9_]*|"
            r"[0-9]+(?:\.[0-9]+)?)"
            r")+",
            value_string
        ):

            return (
                f"{module_name}.{name} = "
                f"{value_string}"
            )

        return None

    # --------------------------------------------------------
    # Strings.
    # --------------------------------------------------------

    if define_type == "STRING":

        return (
            f"{module_name}.{name} = "
            f"{lua_string(value_string)}"
        )

    # --------------------------------------------------------
    # Characters.
    # --------------------------------------------------------

    if define_type == "CHAR":

        return (
            f"{module_name}.{name} = "
            f"{lua_string(value_string)}"
        )

    # --------------------------------------------------------
    # Colors.
    # --------------------------------------------------------

    if define_type == "COLOR":

        return render_color_define(
            module_name,
            name,
            value_string
        )

    # --------------------------------------------------------
    # Simple macro aliases.
    # --------------------------------------------------------

    if define_type in {
        "MACRO",
        "UNKNOWN",
    }:

        identifier = re.fullmatch(
            r"[A-Za-z_][A-Za-z0-9_]*",
            value_string
        )

        if identifier:

            target = identifier.group(0)

            return (
                f"{module_name}.{name} = "
                f"{module_name}.{target}"
            )

        # ----------------------------------------------------
        # String-like macro.
        # ----------------------------------------------------

        if (
            value_string.startswith('"')
            and value_string.endswith('"')
        ):

            return (
                f"{module_name}.{name} = "
                f"{value_string}"
            )

        return None

    return None


# ============================================================
# Lua binding validation
# ============================================================

def validate_generated_lua(
    content: str,
    module_name: str,
    functions: list[dict]
) -> None:

    errors = []

    # ========================================================
    # Locate cdef.
    # ========================================================

    # Accept both ffi.cdef[[...]] and pcall(ffi.cdef, [[...]])
    match = re.search(
        r"(?:pcall\s*\(\s*)?ffi\.cdef\s*(?:,\s*)?\[\[(.*?)\]\]",
        content,
        re.DOTALL
    )

    if not match:

        errors.append(
            f"{module_name}: "
            "ffi.cdef[[...]] not found"
        )

    else:

        cdef = match.group(1)

        cdef_code = strip_c_comments(
            cdef
        )

        # ====================================================
        # Float suffixes.
        # ====================================================

        float_pattern = re.compile(
            r"(?<![A-Za-z0-9_])"
            r"[+-]?(?:"
            r"(?:[0-9]+\.[0-9]*|\.[0-9]+)"
            r"(?:[eE][+-]?[0-9]+)?"
            r"|"
            r"[0-9]+[eE][+-]?[0-9]+"
            r")"
            r"[fF]"
            r"(?![A-Za-z0-9_])"
        )

        for item in float_pattern.finditer(
            cdef_code
        ):

            line = (
                cdef_code[
                    :item.start()
                ]
                .count("\n")
                + 1
            )

            errors.append(
                f"{module_name}: "
                f"C float suffix at cdef line "
                f"{line}: {item.group(0)}"
            )

        # ====================================================
        # Integer suffixes.
        # ====================================================

        integer_pattern = re.compile(
            r"(?<![A-Za-z0-9_])"
            r"(?:0[xX][0-9A-Fa-f]+|[0-9]+)"
            r"[uUlL]+"
            r"(?![A-Za-z0-9_])"
        )

        for item in integer_pattern.finditer(
            cdef_code
        ):

            line = (
                cdef_code[
                    :item.start()
                ]
                .count("\n")
                + 1
            )

            errors.append(
                f"{module_name}: "
                f"C integer suffix at cdef line "
                f"{line}: {item.group(0)}"
            )

        # ====================================================
        # bool typedef.
        # ====================================================

        if re.search(
            r"\btypedef\s+[^;]*\s+bool\s*;",
            cdef_code
        ):

            errors.append(
                f"{module_name}: "
                "manual bool typedef detected"
            )

        # ====================================================
        # Duplicate struct forward declarations.
        # ====================================================

        forward_names = re.findall(
            r"\btypedef\s+struct\s+"
            r"([A-Za-z_][A-Za-z0-9_]*)\s+"
            r"\1\s*;",
            cdef_code
        )

        forward_counts = {}

        for name in forward_names:

            forward_counts[name] = (
                forward_counts.get(
                    name,
                    0
                )
                + 1
            )

        for name, count in forward_counts.items():

            if count > 1:

                errors.append(
                    f"{module_name}: "
                    f"forward declaration of "
                    f"{name} appears "
                    f"{count} times"
                )

        # ====================================================
        # Duplicate struct definitions.
        # ====================================================

        struct_names = re.findall(
            r"\bstruct\s+"
            r"([A-Za-z_][A-Za-z0-9_]*)"
            r"\s*\{",
            cdef_code
        )

        struct_counts = {}

        for name in struct_names:

            struct_counts[name] = (
                struct_counts.get(
                    name,
                    0
                )
                + 1
            )

        for name, count in struct_counts.items():

            if count > 1:

                errors.append(
                    f"{module_name}: "
                    f"struct {name} "
                    f"defined {count} times"
                )

        # ====================================================
        # Duplicate enum typedefs.
        # ====================================================

        enum_names = re.findall(
            r"\btypedef\s+enum\s*\{"
            r".*?"
            r"\}\s*"
            r"([A-Za-z_][A-Za-z0-9_]*)\s*;",
            cdef_code,
            re.DOTALL
        )

        enum_counts = {}

        for name in enum_names:

            enum_counts[name] = (
                enum_counts.get(
                    name,
                    0
                )
                + 1
            )

        for name, count in enum_counts.items():

            if count > 1:

                errors.append(
                    f"{module_name}: "
                    f"enum typedef {name} "
                    f"appears {count} times"
                )

        # ====================================================
        # Ensure every rlparser function is in cdef.
        # ====================================================

        expected_names = {
            function.get("name")
            for function in functions
            if function.get("name")
        }

        missing_functions = []

        for name in sorted(
            expected_names
        ):

            pattern = re.compile(
                rf"(?m)^[ \t]*"
                rf"(?!typedef\b)"
                rf".*\b"
                rf"{re.escape(name)}"
                rf"\s*\("
            )

            if not pattern.search(
                cdef_code
            ):

                missing_functions.append(
                    name
                )

        if missing_functions:

            errors.append(
                f"{module_name}: "
                f"{len(missing_functions)} "
                "functions missing from generated cdef:\n"
                + "\n".join(
                    f"  - {name}"
                    for name in missing_functions
                )
            )

        # ====================================================
        # Expected API count.
        # ====================================================

        detected_function_names = set()

        for name in expected_names:

            pattern = re.compile(
                rf"(?m)^[ \t]*"
                rf"(?!typedef\b)"
                rf".*\b"
                rf"{re.escape(name)}"
                rf"\s*\("
            )

            if pattern.search(
                cdef_code
            ):

                detected_function_names.add(
                    name
                )

        detected_count = len(
            detected_function_names
        )

        expected_count = len(
            expected_names
        )

        if (
            expected_count > 0
            and detected_count != expected_count
        ):

            errors.append(
                f"{module_name}: "
                f"expected {expected_count} "
                f"C API functions but detected "
                f"{detected_count}"
            )

    # ========================================================
    # Ensure old wrappers were not generated.
    # ========================================================

    wrapper_pattern = re.compile(
        rf"^[ \t]*function[ \t]+"
        rf"{re.escape(module_name)}\."
        rf"([A-Za-z_][A-Za-z0-9_]*)\s*\(",
        re.MULTILINE
    )

    wrappers = wrapper_pattern.findall(
        content
    )

    allowed = {
        "new"
    }

    if module_name == "raylib":
        allowed.add("Color")
        # Structs use ffi.metatype; string/API wrappers match C names below.

    # C API names may have explicit Lua wrappers (string conversion, etc.)
    for fn in functions or []:
        name = fn.get("name") if isinstance(fn, dict) else None
        if name:
            allowed.add(name)

    for wrapper in wrappers:

        if wrapper not in allowed:

            errors.append(
                f"{module_name}: "
                f"unexpected Lua wrapper: "
                f"{module_name}.{wrapper}()"
            )

    # ========================================================
    # Every parsed function must be an explicit table field.
    # ========================================================

    missing_fields = []

    for fn in functions or []:

        name = fn.get("name") if isinstance(fn, dict) else None

        if not name:

            continue

        if (
            f"rawset({module_name}, '{name}'" not in content
            and f'rawset({module_name}, "{name}"' not in content
        ):

            missing_fields.append(name)

    if missing_fields:

        errors.append(
            f"{module_name}: "
            f"{len(missing_fields)} functions missing "
            "explicit binding field:\n"
            + "\n".join(
                f"  - {name}"
                for name in missing_fields
            )
        )

    # ========================================================
    # Function-like define protection.
    # ========================================================

    invalid_macro_assignment = re.compile(
        rf"^[ \t]*"
        rf"{re.escape(module_name)}\."
        rf"[A-Za-z_][A-Za-z0-9_]*"
        rf"\([^)]*\)"
        rf"[ \t]*=",
        re.MULTILINE
    )

    if invalid_macro_assignment.search(
        content
    ):

        errors.append(
            f"{module_name}: "
            "function-like macro was emitted "
            "as invalid Lua assignment"
        )

    if errors:

        raise RuntimeError(
            "Generated Lua validation failed:\n\n"
            + "\n".join(
                errors
            )
        )


# ============================================================
# C string escaping
# ============================================================

def c_escape(
    text: str
) -> str:

    text = (
        text
        .replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\r\n", "\n")
        .replace("\r", "\n")
    )

    lines = text.split("\n")

    escaped = []

    for index, line in enumerate(
        lines
    ):

        # The final empty element represents the position after
        # the final newline and must not create another newline.
        if (
            index == len(lines) - 1
            and line == ""
        ):

            continue

        escaped.append(
            f'"{line}\\n"'
        )

    return "\n".join(
        escaped
    )


# ============================================================
# Lua -> C header
# ============================================================

def generate_module_header(
    lua_path: Path,
    header_path: Path,
    module_name: str,
    raylib_version: str
) -> None:

    lua_source = read_text(
        lua_path
    )

    guard = (
        f"{module_name.upper()}_LUA_H"
    )

    variable_name = (
        f"{module_name}_lua_source"
    )

    size_name = (
        f"{module_name}_lua_source_size"
    )

    escaped = c_escape(
        lua_source
    )

    output = []

    output.append(
        f"#ifndef {guard}"
    )

    output.append(
        f"#define {guard}"
    )

    output.append("")

    output.append(
        "#include <stddef.h>"
    )

    output.append("")

    output.append(
        "/*"
    )

    output.append(
        " * AUTO-GENERATED FILE."
    )

    output.append(
        f" * Source: {lua_path}"
    )

    output.append(
        f" * Embedded Lua module: {module_name}"
    )

    output.append(
        f" * Raylib version: {raylib_version}"
    )

    output.append(
        f" * Binding generator: {GENERATOR_VERSION}"
    )

    output.append(
        " * DO NOT EDIT MANUALLY."
    )

    output.append(
        " */"
    )

    output.append("")

    output.append(
        f"static const char {variable_name}[] ="
    )

    output.append(
        escaped
    )

    output.append(";")

    output.append("")

    output.append(
        f"static const size_t "
        f"{size_name} = "
        f"sizeof({variable_name}) - 1;"
    )

    output.append("")

    output.append(
        f"#endif /* {guard} */"
    )

    output.append("")

    write_text(
        header_path,
        "\n".join(output)
    )


KNOWN_STRUCTS: dict[str, list[dict]] = {}
KNOWN_ALIASES: dict[str, str] = {}
KNOWN_CALLBACKS: set[str] = set()


def _norm_type(value: str | None) -> str:
    return re.sub(r"\s+", " ", (value or "").strip())


def _lua_ident(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_]", "_", value)


def _register_structs(
    structs: list[dict] | None,
    aliases: list[dict] | None,
) -> None:
    for struct in structs or []:
        name = struct.get("name")
        if name:
            KNOWN_STRUCTS[name] = struct.get("fields") or []

    for alias in aliases or []:
        name = alias.get("name")
        base = alias.get("type")
        if name and base:
            KNOWN_ALIASES[name] = base

    # Resolve aliases to the struct fields of their base type.
    for name, base in list(KNOWN_ALIASES.items()):
        if name in KNOWN_STRUCTS:
            continue
        seen = set()
        resolved = base
        while resolved in KNOWN_ALIASES and resolved not in seen:
            seen.add(resolved)
            resolved = KNOWN_ALIASES[resolved]
        if resolved in KNOWN_STRUCTS:
            KNOWN_STRUCTS[name] = KNOWN_STRUCTS[resolved]


def _pointer_info(value: str) -> tuple[bool, str, int]:
    """Return (is_const, base_type, pointer_depth)."""
    text = _norm_type(value)
    is_const = text.startswith("const ")
    if is_const:
        text = text[6:].strip()
    depth = 0
    while text.endswith("*"):
        depth += 1
        text = text[:-1].strip()
    return is_const, text, depth


def _struct_base(value: str) -> str | None:
    is_const, base, depth = _pointer_info(value)
    if depth == 0 and base in KNOWN_STRUCTS:
        return base
    return None


def _collect_struct_closure(functions: list[dict]) -> set[str]:
    needed: set[str] = set()

    def add_type(value: str) -> None:
        _, base, depth = _pointer_info(value)
        if depth <= 1 and base in KNOWN_STRUCTS:
            needed.add(base)

    for fn in functions or []:
        if not isinstance(fn, dict):
            continue
        add_type(fn.get("returnType") or "")
        for param in fn.get("params") or []:
            add_type(param.get("type") or "")

    changed = True
    while changed:
        changed = False
        for name in list(needed):
            for field in KNOWN_STRUCTS.get(name, []):
                field_type = _norm_type(field.get("type"))
                array_match = re.match(
                    r"^(.+?)\s*\[\s*(\d+)\s*\]$",
                    field_type,
                )
                if array_match:
                    element = _norm_type(array_match.group(1))
                    if element in KNOWN_STRUCTS and element not in needed:
                        needed.add(element)
                        changed = True
                    continue
                _, base, depth = _pointer_info(field_type)
                if depth <= 1 and base in KNOWN_STRUCTS and base not in needed:
                    needed.add(base)
                    changed = True

    return needed


# Primitive pointer types that get a dedicated int/float/... buffer
# helper.  char/unsigned char/void are handled by specialized helpers.
PRIMITIVE_POINTER_TYPES = {
    "signed char": "signed char",
    "short": "short",
    "unsigned short": "unsigned short",
    "int": "int",
    "unsigned int": "unsigned int",
    "long": "long",
    "unsigned long": "unsigned long",
    "long long": "long long",
    "unsigned long long": "unsigned long long",
    "float": "float",
    "double": "double",
    "size_t": "size_t",
    "bool": "bool",
    "int8_t": "int8_t",
    "uint8_t": "uint8_t",
    "int16_t": "int16_t",
    "uint16_t": "uint16_t",
    "int32_t": "int32_t",
    "uint32_t": "uint32_t",
    "int64_t": "int64_t",
    "uint64_t": "uint64_t",
    "PHYSFS_sint64": "long long",
    "PHYSFS_uint64": "unsigned long long",
}


def _gen_struct_fill(fields: list[dict]) -> list[str]:
    lines: list[str] = []
    index = 0

    for field in fields:
        field_type = _norm_type(field.get("type"))
        name = field.get("name")

        if not name or not re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", name):
            continue

        index += 1

        if not field_type or "#" in field_type:
            continue

        array_match = re.match(
            r"^(.+?)\s*\[\s*(\d+)\s*\]$",
            field_type,
        )

        if array_match:
            element = _norm_type(array_match.group(1))
            size = int(array_match.group(2))

            if element == "char":
                lines.append(
                    f"    if type(v.{name}) == 'string' then "
                    f"ffi.copy(o.{name}, v.{name}, "
                    f"math.min(#v.{name}, {size - 1})) end"
                )
            elif element in KNOWN_STRUCTS:
                ident = _lua_ident(element)
                lines.append(
                    f"    do local a = v.{name}; "
                    f"if type(a) == 'table' then "
                    f"for i = 1, {size} do "
                    f"if a[i] ~= nil then "
                    f"o.{name}[i-1] = _sv_{ident}(a[i]) end "
                    f"end end end"
                )
            else:
                lines.append(
                    f"    do local a = v.{name}; "
                    f"if type(a) == 'table' then "
                    f"for i = 1, {size} do "
                    f"o.{name}[i-1] = a[i] or 0 end "
                    f"end end"
                )
            continue

        if "[" in field_type:
            # Macro-sized array (e.g. RL_MAX_MATRIX_STACK_SIZE):
            # cannot be filled generically.
            continue

        if field_type.endswith("*"):
            lines.append(
                f"    if _isc(v.{name}) then o.{name} = v.{name} end"
            )
            continue

        base = _struct_base(field_type)

        if base:
            ident = _lua_ident(base)
            lines.append(
                f"    if v.{name} ~= nil then "
                f"o.{name} = _sv_{ident}(v.{name}) end"
            )
            continue

        default = "false" if field_type == "bool" else "0"
        lines.append(
            f"    o.{name} = _f(v, '{name}', {index}, {default})"
        )

    return lines


def _gen_struct_copy(fields: list[dict]) -> list[str]:
    lines: list[str] = []
    index = 0

    for field in fields:
        field_type = _norm_type(field.get("type"))
        name = field.get("name")

        if not name or not re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", name):
            continue

        index += 1

        if not field_type or "#" in field_type:
            continue

        array_match = re.match(
            r"^(.+?)\s*\[\s*(\d+)\s*\]$",
            field_type,
        )

        if array_match:
            element = _norm_type(array_match.group(1))
            size = int(array_match.group(2))

            if element == "char":
                continue

            if element in KNOWN_STRUCTS:
                ident = _lua_ident(element)
                lines.append(
                    f"    if type(t.{name}) == 'table' then "
                    f"for i = 1, {size} do "
                    f"if t.{name}[i] ~= nil then "
                    f"_cp_{ident}(q.{name}[i-1], t.{name}[i]) end "
                    f"end end"
                )
            else:
                lines.append(
                    f"    if type(t.{name}) == 'table' then "
                    f"for i = 1, {size} do "
                    f"t.{name}[i] = q.{name}[i-1] end end"
                )
            continue

        if "[" in field_type or field_type.endswith("*"):
            continue

        base = _struct_base(field_type)

        if base:
            ident = _lua_ident(base)
            lines.append(
                f"    if type(t.{name}) == 'table' then "
                f"_cp_{ident}(q.{name}, t.{name}) end"
            )
            continue

        lines.append(f"    t.{name} = q.{name}")
        lines.append(
            f"    if t[{index}] ~= nil then t[{index}] = q.{name} end"
        )

    return lines


def _gen_struct_helpers(needed: set[str]) -> list[str]:
    lines: list[str] = []
    names = sorted(needed)

    if not names:
        return lines

    lines.append(
        "-- Struct conversion helpers "
        "(table <-> cdata, by value and by pointer)"
    )

    for name in names:
        ident = _lua_ident(name)
        lines.append(
            f"local _sv_{ident}, _sp_{ident}, "
            f"_cp_{ident}, _sb_{ident}"
        )

    lines.append("")

    for name in names:
        ident = _lua_ident(name)
        fields = KNOWN_STRUCTS.get(name, [])

        lines.append(f"_sv_{ident} = function(v)")
        lines.append("    if v == nil or _isc(v) then return v end")
        lines.append("    if type(v) ~= 'table' then return v end")
        lines.append(f"    local o = ffi.new('{name}')")
        lines.extend(_gen_struct_fill(fields))
        lines.append("    return o")
        lines.append("end")
        lines.append("")

        lines.append(f"_sp_{ident} = function(v)")
        lines.append("    if v == nil or _isc(v) then return v end")
        lines.append("    if type(v) ~= 'table' then return v end")
        lines.append("    if type(v[1]) == 'table' then")
        lines.append("        local n = #v")
        lines.append(f"        local o = ffi.new('{name}[?]', n)")
        lines.append(
            f"        for i = 1, n do o[i-1] = _sv_{ident}(v[i]) end"
        )
        lines.append("        return o")
        lines.append("    end")
        lines.append(f"    local o = ffi.new('{name}[1]')")
        lines.append(f"    o[0] = _sv_{ident}(v)")
        lines.append("    return o")
        lines.append("end")
        lines.append("")

        lines.append(f"_cp_{ident} = function(q, t)")
        lines.extend(_gen_struct_copy(fields))
        lines.append("end")
        lines.append("")

        lines.append(f"_sb_{ident} = function(p, v)")
        lines.append("    if p == nil or type(v) ~= 'table' then return end")
        lines.append("    if type(v[1]) == 'table' then")
        lines.append("        for i = 1, #v do")
        lines.append(f"            _cp_{ident}(p[i-1], v[i])")
        lines.append("        end")
        lines.append("        return")
        lines.append("    end")
        lines.append(f"    _cp_{ident}(p[0], v)")
        lines.append("end")
        lines.append("")

    return lines


def _gen_primitive_helpers(types: set[str]) -> list[str]:
    lines: list[str] = []

    for ctype in sorted(types):
        ident = _lua_ident(ctype)

        lines.append(f"local function _p_{ident}(v, out)")
        lines.append("    if v == nil then")
        lines.append(f"        if out then return ffi.new('{ctype}[1]') end")
        lines.append("        return nil")
        lines.append("    end")
        lines.append("    if _isc(v) then return v end")
        lines.append("    if type(v) ~= 'table' then return v end")
        lines.append("    local n = #v")
        lines.append("    if n > 1 then")
        lines.append(f"        local o = ffi.new('{ctype}[?]', n)")
        lines.append("        for i = 1, n do o[i-1] = v[i] end")
        lines.append("        return o")
        lines.append("    end")
        lines.append(f"    local o = ffi.new('{ctype}[1]')")
        lines.append("    o[0] = v[1] or 0")
        lines.append("    return o")
        lines.append("end")
        lines.append("")

        lines.append(f"local function _b_{ident}(p, v)")
        lines.append("    if p == nil or type(v) ~= 'table' then return end")
        lines.append("    local n = #v")
        lines.append("    if n > 1 then")
        if ctype == "bool":
            lines.append("        for i = 1, n do v[i] = p[i-1] end")
        else:
            lines.append(
                "        for i = 1, n do v[i] = tonumber(p[i-1]) end"
            )
        lines.append("    else")
        if ctype == "bool":
            lines.append("        v[1] = p[0]")
        else:
            lines.append("        v[1] = tonumber(p[0])")
        lines.append("    end")
        lines.append("end")
        lines.append("")

    return lines


def _gen_base_helpers() -> list[str]:
    return [
        "-- ========================================================",
        "-- Automatic Lua <-> C conversion helpers",
        "-- ========================================================",
        "",
        "local function _isc(v) return type(v) == 'cdata' end",
        "",
        "-- Keep Lua callback functions alive while C holds their",
        "-- trampoline pointers.",
        "local _cb_keep = {}",
        "",
        "local function _cb(ct, v)",
        "    if type(v) == 'function' then",
        "        local p = ffi.cast(ct, v)",
        "        _cb_keep[#_cb_keep + 1] = v",
        "        return p",
        "    end",
        "    return v",
        "end",
        "",
        "local function _f(t, k, i, d)",
        "    local v = t[k]",
        "    if v == nil then v = t[i] end",
        "    if v == nil then v = d end",
        "    return v",
        "end",
        "",
        "local function _cstr(p)",
        "    if p == nil or p == ffi.NULL then return nil end",
        "    if type(p) == 'string' then return p end",
        "    return ffi.string(p)",
        "end",
        "",
        "-- Writable char* buffer (string/number/cdata -> char[])",
        "local function _pchar(v, hint)",
        "    if _isc(v) then return v end",
        "    local n = hint",
        "    if type(n) ~= 'number' or n <= 0 then n = 256 end",
        "    if type(v) == 'string' and #v + 1 > n then n = #v + 1 end",
        "    if type(v) == 'number' and v > 0 then n = v end",
        "    local o = ffi.new('char[?]', n)",
        "    if type(v) == 'string' and #v > 0 then",
        "        ffi.copy(o, v, #v)",
        "    end",
        "    return o",
        "end",
        "",
        "-- char** input (Lua array of strings -> const char*[])",
        "local function _pstrv(v)",
        "    if v == nil or _isc(v) then return v end",
        "    if type(v) ~= 'table' then return v end",
        "    local n = #v",
        "    local o = ffi.new('const char *[?]', n)",
        "    for i = 1, n do o[i-1] = v[i] end",
        "    return o",
        "end",
        "",
        "-- unsigned char* / byte buffers (Lua string or number array)",
        "local function _pbytes(v)",
        "    if v == nil or _isc(v) then return v end",
        "    if type(v) == 'string' then",
        "        local o = ffi.new('unsigned char[?]', #v)",
        "        if #v > 0 then ffi.copy(o, v, #v) end",
        "        return o",
        "    end",
        "    if type(v) == 'table' then",
        "        local n = #v",
        "        local o = ffi.new('unsigned char[?]', n)",
        "        for i = 1, n do o[i-1] = v[i] end",
        "        return o",
        "    end",
        "    return v",
        "end",
        "",
        "local function _bbytes(p, v)",
        "    if p == nil or type(v) ~= 'table' then return end",
        "    for i = 1, #v do v[i] = tonumber(p[i-1]) end",
        "end",
        "",
        "-- void* input (Lua string or number array)",
        "local function _pvoid(v)",
        "    if v == nil or _isc(v) then return v end",
        "    if type(v) == 'string' then",
        "        local o = ffi.new('char[?]', #v + 1)",
        "        if #v > 0 then ffi.copy(o, v, #v) end",
        "        return o",
        "    end",
        "    if type(v) == 'table' then",
        "        local n = #v",
        "        local o = ffi.new('unsigned char[?]', n)",
        "        for i = 1, n do o[i-1] = v[i] end",
        "        return o",
        "    end",
        "    return v",
        "end",
        "",
        "local function _bvoid(p, v)",
        "    if p == nil or type(v) ~= 'table' then return end",
        "    for i = 1, #v do v[i] = tonumber(p[i-1]) end",
        "end",
        "",
        "-- Varargs: Lua numbers are passed as double by the FFI, but",
        "-- printf-style formats such as %d expect int.  Parse the",
        "-- format string and cast each argument to the right C type.",
        "local function _varargs(fmt, ...)",
        "    local n = select('#', ...)",
        "    if n == 0 then return end",
        "    if type(fmt) ~= 'string' then return ... end",
        "    local args = {...}",
        "    local out = {}",
        "    local ai = 1",
        "    local i = 1",
        "    local len = #fmt",
        "    while i <= len do",
        "        if fmt:sub(i, i) == '%' then",
        "            i = i + 1",
        "            if fmt:sub(i, i) == '%' then",
        "                i = i + 1",
        "            else",
        "                while i <= len do",
        "                    local f = fmt:sub(i, i)",
        "                    if f:match('[%-%+% #0-9%.%*]') then",
        "                        i = i + 1",
        "                    else",
        "                        break",
        "                    end",
        "                end",
        "                local lm = ''",
        "                local lc = fmt:sub(i, i)",
        "                if lc == 'h' or lc == 'l' then",
        "                    lm = lc",
        "                    i = i + 1",
        "                    if fmt:sub(i, i) == lc then",
        "                        lm = lm .. lc",
        "                        i = i + 1",
        "                    end",
        "                elseif lc == 'z' or lc == 'j' or lc == 't'",
        "                    or lc == 'L' then",
        "                    lm = lc",
        "                    i = i + 1",
        "                end",
        "                local spec = fmt:sub(i, i)",
        "                i = i + 1",
        "                local v = args[ai]",
        "                ai = ai + 1",
        "                if spec == 'd' or spec == 'i' or spec == 'o'",
        "                    or spec == 'u' or spec == 'x'",
        "                    or spec == 'X' or spec == 'c' then",
        "                    if type(v) == 'number' then",
        "                        if lm == 'll' then",
        "                            v = ffi.new('long long', v)",
        "                        elseif lm == 'l' then",
        "                            v = ffi.new('long', v)",
        "                        elseif lm == 'z' then",
        "                            v = ffi.new('size_t', v)",
        "                        elseif lm == 'h' then",
        "                            v = ffi.new('short', v)",
        "                        else",
        "                            v = ffi.new('int', v)",
        "                        end",
        "                    end",
        "                elseif spec == 'f' or spec == 'F'",
        "                    or spec == 'e' or spec == 'E'",
        "                    or spec == 'g' or spec == 'G'",
        "                    or spec == 'a' or spec == 'A' then",
        "                    if type(v) == 'number' then v = v + 0.0 end",
        "                elseif spec == 's' then",
        "                    if type(v) == 'number' then",
        "                        v = tostring(v)",
        "                    end",
        "                end",
        "                out[#out + 1] = v",
        "            end",
        "        else",
        "            i = i + 1",
        "        end",
        "    end",
        "    while ai <= n do",
        "        out[#out + 1] = args[ai]",
        "        ai = ai + 1",
        "    end",
        "    return unpack(out, 1, #out)",
        "end",
        "",
    ]


# Functions that must not use the generic wrapper.
SPECIAL_WRAPPERS = {
    "LoadFileText",
    "LoadFileData",
    "TextFormat",
    "TraceLog",
}

# char* return values that are heap-allocated and can be freed
# automatically after being converted to a Lua string.
FREE_STRING_RETURNS = {
    "EncodeDataBase64": "MemFree",
    "LoadUTF8": "UnloadUTF8",
    "GetTextBetween": "MemFree",
    "TextReplace": "MemFree",
    "TextReplaceBetween": "MemFree",
    "TextInsert": "MemFree",
    "TextJoin": "MemFree",
    "TextToUpper": "MemFree",
    "TextToLower": "MemFree",
    "TextToPascal": "MemFree",
    "TextToSnake": "MemFree",
    "TextToCamel": "MemFree",
}

# 64-bit integer returns are boxed as cdata by LuaJIT; convert them to
# plain Lua numbers so they behave like native Lua values.
INT64_RETURN_TYPES = {
    "long",
    "unsigned long",
    "long long",
    "unsigned long long",
    "int64_t",
    "uint64_t",
    "PHYSFS_sint64",
    "PHYSFS_uint64",
}

# char** returns converted to a Lua array.  The value is the free
# function (or None when the strings are static and must not be freed).
STRING_LIST_RETURNS = {
    "LoadTextLines": "UnloadTextLines",
    "TextSplit": None,
}


def _size_hint(params: list[dict], index: int) -> str:
    """Name of a following size/count parameter, or 'nil'."""
    for j in range(index, len(params)):
        param_type = _norm_type(params[j].get("type"))
        if param_type in (
            "size_t",
            "int",
            "unsigned int",
            "long",
            "unsigned long",
        ):
            return f"a{j + 1}"
    return "nil"


def _plan_param(
    param_type: str,
    arg_name: str,
    index: int,
    params: list[dict],
) -> dict:
    """Return pre/call/post fragments for one parameter."""
    pre: list[str] = []
    post: list[str] = []
    is_const, base, depth = _pointer_info(param_type)

    if depth == 0:
        if base == "char":
            pre.append(
                f"    local _a{index} = "
                f"(type({arg_name}) == 'string') and "
                f"string.byte({arg_name}) or {arg_name}"
            )
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
            }
        if base in KNOWN_CALLBACKS:
            pre.append(
                f"    local _a{index} = _cb('{base}', {arg_name})"
            )
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
            }
        if base in KNOWN_STRUCTS:
            ident = _lua_ident(base)
            pre.append(
                f"    local _a{index} = _sv_{ident}({arg_name})"
            )
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
            }
        return {"pre": pre, "call": None, "post": post}

    if depth == 1:
        if base == "char":
            if is_const:
                return {"pre": pre, "call": None, "post": post}
            hint = _size_hint(params, index)
            pre.append(
                f"    local _a{index} = _pchar({arg_name}, {hint})"
            )
            pre.append(
                f"    local _o{index} = "
                f"(type({arg_name}) ~= 'cdata')"
            )
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
                "char_out": f"_a{index}",
                "char_flag": f"_o{index}",
            }

        if base == "void":
            pre.append(
                f"    local _a{index} = _pvoid({arg_name})"
            )
            if not is_const:
                post.append(f"    _bvoid(_a{index}, {arg_name})")
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
            }

        if base == "unsigned char":
            pre.append(
                f"    local _a{index} = _pbytes({arg_name})"
            )
            if not is_const:
                post.append(f"    _bbytes(_a{index}, {arg_name})")
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
            }

        if base in KNOWN_STRUCTS:
            ident = _lua_ident(base)
            pre.append(
                f"    local _a{index} = _sp_{ident}({arg_name})"
            )
            if not is_const:
                post.append(f"    _sb_{ident}(_a{index}, {arg_name})")
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
            }

        if base in PRIMITIVE_POINTER_TYPES:
            ctype = PRIMITIVE_POINTER_TYPES[base]
            ident = _lua_ident(ctype)
            out_flag = "" if is_const else ", true"
            pre.append(
                f"    local _a{index} = "
                f"_p_{ident}({arg_name}{out_flag})"
            )
            if not is_const:
                post.append(f"    _b_{ident}(_a{index}, {arg_name})")
            return {
                "pre": pre,
                "call": f"_a{index}",
                "post": post,
            }

        # Opaque pointer (PHYSFS_File*, JNIEnv*, struct android_app*, ...)
        return {"pre": pre, "call": None, "post": post}

    if depth == 2 and base == "char":
        pre.append(
            f"    local _a{index} = _pstrv({arg_name})"
        )
        return {"pre": pre, "call": f"_a{index}", "post": post}

    # Pointer to pointer of structs (e.g. Rectangle **): pass through.
    return {"pre": pre, "call": None, "post": post}


def _find_count_buffer(params: list[dict], args: list[str]) -> str | None:
    """Return the local buffer name used for the last int* count param."""
    for index in range(len(params) - 1, -1, -1):
        param = params[index]
        param_type = _norm_type(param.get("type"))
        is_const, base, depth = _pointer_info(param_type)
        if depth != 1 or is_const:
            continue
        if base not in ("int", "unsigned int"):
            continue
        name = (param.get("name") or "").lower()
        if "count" in name or "size" in name or "length" in name:
            return f"_a{index + 1}"
    return None


def _gen_wrapper(module_name: str, fn: dict) -> list[str]:
    name = fn.get("name")
    if not name:
        return []

    params = fn.get("params") or []
    return_type = _norm_type(fn.get("returnType"))

    pre: list[str] = []
    post: list[str] = []
    call_args: list[str] = []
    char_outs: list[tuple[str, str]] = []
    has_varargs = False

    for index, param in enumerate(params, 1):
        param_type = _norm_type(param.get("type"))
        arg_name = f"a{index}"

        if param_type == "...":
            has_varargs = True
            continue

        plan = _plan_param(param_type, arg_name, index, params)
        pre.extend(plan["pre"])
        post.extend(plan["post"])

        if plan.get("char_out"):
            char_outs.append(
                (plan["char_out"], plan["char_flag"])
            )

        call_args.append(plan["call"] or arg_name)

    if has_varargs:
        call_args.append("...")

    signature = ", ".join(
        f"a{i}"
        for i, param in enumerate(params, 1)
        if _norm_type(param.get("type")) != "..."
    )
    if has_varargs:
        signature = (signature + ", ...") if signature else "..."

    call = f"ffi.C.{name}({', '.join(call_args)})"
    lines: list[str] = []

    lines.append(
        f"rawset({module_name}, '{name}', function({signature})"
    )
    lines.extend(pre)

    # char** return -> Lua array
    if return_type == "char **" and name in STRING_LIST_RETURNS:
        count_buffer = _find_count_buffer(params, call_args)
        free_fn = STRING_LIST_RETURNS[name]

        lines.append(f"    local _r = {call}")
        lines.extend(post)
        lines.append("    if _r == nil or _r == ffi.NULL then return nil end")
        if count_buffer:
            lines.append(
                f"    local _n = tonumber({count_buffer}[0]) or 0"
            )
        else:
            lines.append("    local _n = 0")
        lines.append("    local _t = {}")
        lines.append("    for i = 1, _n do")
        lines.append("        local _s = _r[i-1]")
        lines.append("        if _s ~= nil and _s ~= ffi.NULL then")
        lines.append("            _t[i] = ffi.string(_s)")
        lines.append("        end")
        lines.append("    end")
        if free_fn:
            lines.append(f"    ffi.C.{free_fn}(_r, _n)")
        lines.append("    return _t")
        lines.append("end)")
        lines.append("")
        return lines

    # String return
    is_string_return = return_type in ("const char *", "char *")

    if is_string_return:
        if name in FREE_STRING_RETURNS:
            free_fn = FREE_STRING_RETURNS[name]
            lines.append(f"    local _p = {call}")
            lines.extend(post)
            lines.append(
                "    if _p == nil or _p == ffi.NULL then return nil end"
            )
            lines.append("    local _s = ffi.string(_p)")
            lines.append(f"    ffi.C.{free_fn}(_p)")
            lines.append("    return _s")
            lines.append("end)")
            lines.append("")
            return lines

        expr = f"_cstr({call})"
    elif return_type in INT64_RETURN_TYPES:
        expr = f"tonumber({call})"
    else:
        expr = call

    if return_type == "void":
        lines.append(f"    {call}")
        lines.extend(post)
        if char_outs:
            for value, flag in char_outs:
                lines.append(
                    f"    local _x_{value[1:]} = "
                    f"{flag} and _cstr({value}) or nil"
                )
            returns = ", ".join(
                f"_x_{value[1:]}" for value, _ in char_outs
            )
            lines.append(f"    return {returns}")
        lines.append("end)")
        lines.append("")
        return lines

    if char_outs:
        lines.append(f"    local _r = {expr}")
        lines.extend(post)
        for value, flag in char_outs:
            lines.append(
                f"    local _x_{value[1:]} = "
                f"{flag} and _cstr({value}) or nil"
            )
        returns = ", ".join(
            ["_r"] + [f"_x_{value[1:]}" for value, _ in char_outs]
        )
        lines.append(f"    return {returns}")
    else:
        if post:
            lines.append(f"    local _r = {expr}")
            lines.extend(post)
            lines.append("    return _r")
        else:
            lines.append(f"    return {expr}")

    lines.append("end)")
    lines.append("")
    return lines


def _gen_special_wrappers(module_name: str) -> list[str]:
    if module_name != "raylib":
        return []

    return [
        "-- LoadFileText: owned char* -> Lua string",
        "rawset(raylib, 'LoadFileText', function(path)",
        "    local p = ffi.C.LoadFileText(path)",
        "    if p == nil or p == ffi.NULL then return nil end",
        "    local s = ffi.string(p)",
        "    ffi.C.UnloadFileText(p)",
        "    return s",
        "end)",
        "",
        "-- LoadFileData: owned buffer -> Lua string (+ size)",
        "rawset(raylib, 'LoadFileData', function(path)",
        "    local size = ffi.new('int[1]', 0)",
        "    local p = ffi.C.LoadFileData(path, size)",
        "    if p == nil or p == ffi.NULL then return nil, 0 end",
        "    local n = tonumber(size[0]) or 0",
        "    local s = (n > 0) and ffi.string(p, n) or ''",
        "    ffi.C.UnloadFileData(p)",
        "    return s, n",
        "end)",
        "",
        "-- TextFormat: printf-style varargs with automatic casts",
        "rawset(raylib, 'TextFormat', function(fmt, ...)",
        "    return _cstr(ffi.C.TextFormat(fmt, _varargs(fmt, ...)))",
        "end)",
        "",
        "-- TraceLog: printf-style varargs with automatic casts",
        "rawset(raylib, 'TraceLog', function(level, fmt, ...)",
        "    ffi.C.TraceLog(level, fmt, _varargs(fmt, ...))",
        "end)",
        "",
    ]


# ============================================================
# Lua binding generation
# ============================================================


# ============================================================
# Lua binding generation
# ============================================================

# ============================================================
# Lua <-> C automatic conversion helpers
# ============================================================

# Struct registry filled while modules are generated.  Secondary
# modules (raymath/rlgl/rcamera) reuse the structs that were
# already declared by the primary raylib module.

# ============================================================
# Selene Core API bindings
# ============================================================

CORE_PUBLIC_HEADER = CPP_DIR / "core.h"
CORE_LUA = SELENE_API_DIR / "core.lua"


def _expand_core_header(header: Path, visited: set[Path] | None = None) -> str:
    """Expand quoted project headers reachable from the single core.h entry point."""
    if visited is None:
        visited = set()
    header = header.resolve()
    if header in visited:
        return ""
    if not header.is_file():
        fail(f"Included Selene Core header not found: {header}")
    try:
        header.relative_to(CPP_DIR.resolve())
    except ValueError:
        fail(f"Core header escapes cpp source tree: {header}")

    # The Core public API must never pull platform adapters or third-party
    # implementation headers into its generated FFI surface.
    for forbidden in (CPP_DIR / "platform", CPP_DIR / "deps"):
        try:
            header.relative_to(forbidden.resolve())
        except ValueError:
            continue
        fail(f"Core public headers cannot include adapter/dependency files: {header}")

    visited.add(header)
    output = []
    include_pattern = re.compile(r'^\s*#\s*include\s*"([^"]+)"')
    for line in read_text(header).splitlines():
        match = include_pattern.match(line)
        if match:
            child = (header.parent / match.group(1)).resolve()
            output.append(_expand_core_header(child, visited))
            continue
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if stripped in ('extern "C" {', "}"):
            continue
        output.append(line)
    return "\n".join(output)


def generate_core_lua_binding(parser: Path) -> None:
    """Generate Core FFI declarations with rlparser, using core.h as the sole entry point."""
    if not CORE_PUBLIC_HEADER.is_file():
        fail(f"Selene Core umbrella header not found: {CORE_PUBLIC_HEADER}")

    # Resolve only quoted headers reachable from core.h. Platform adapters and
    # third-party headers are rejected by _expand_core_header().
    expanded = _expand_core_header(CORE_PUBLIC_HEADER)
    if not expanded.strip():
        fail("core.h does not expose any public Core declarations.")

    # rlparser expects each API declaration on one line. Keep struct/enum
    # formatting intact, while folding only Selene function prototypes.
    # rlparser has a deliberately small C grammar. Normalize the one opaque
    # forward declaration to a void alias; pointer ABI remains identical.
    expanded = re.sub(
        r"(?m)^typedef struct SeleneVFSStream SeleneVFSStream;$",
        "typedef void SeleneVFSStream;",
        expanded,
    )
    # rlparser expects enum values at column zero.
    expanded = re.sub(
        r"(?m)^[ \t]+([A-Z][A-Z0-9_]*[ \t]*(?:=|,))",
        r"\1",
        expanded,
    )
    expanded = re.sub(
        r"(?ms)^[ \t]*((?:const[ \t]+)?[A-Za-z_][A-Za-z0-9_]*"
        r"(?:[ \t]+[A-Za-z_][A-Za-z0-9_]*)*[ \t]+\*{0,}[ \t]*"
        r"Selene[A-Za-z0-9_]*[ \t]*\()(.*?)\)\s*;",
        lambda match: "SELENE_API " + re.sub(r"\s+", " ", match.group(1) + match.group(2) + ");").strip(),
        expanded,
    )
    # rlparser counts newline characters to size its line table. Always
    # terminate the flattened input exactly like the public headers it parsed
    # successfully before Core was added; otherwise the final line would be
    # parsed into an unallocated slot.
    expanded = expanded.rstrip("\r\n") + "\n"
    write_text(CORE_FLAT_HEADER, expanded)

    # Give rlparser an explicit API marker. The marker exists only in the
    # temporary flattened header and does not leak into public headers.
    data = sanitize_api_data(
        run_rlparser(parser, CORE_FLAT_HEADER, CORE_JSON, "SELENE_API")
    )
    core_ast = parse_header(expanded, "SELENE_API")
    core_ast_functions = ast_functions_for_ffi(core_ast)
    core_ast_names = {item["name"] for item in core_ast_functions}
    core_legacy_names = {
        item.get("name") for item in data.get("functions", [])
        if item.get("name")
    }
    if core_ast_names != core_legacy_names:
        fail(
            "Selene Core AST/legacy function inventory mismatch: "
            f"AST={len(core_ast_names)}, legacy={len(core_legacy_names)}"
        )
    validate_enum_inventory(core_ast.enums, data.get("enums", []), "core.h")
    # Keep legacy ABI lowering until AST output has full ABI-equivalence coverage.
    write_text(
        CORE_JSON.with_suffix(".ast.json"),
        json.dumps(asdict(core_ast), indent=2) + "\n",
    )
    (
        declarations,
        defines,
        enums,
        aliases,
        structs,
        callbacks,
        functions,
    ) = build_ffi_declarations(data, "selene.core")

    parsed_functions = {item.get("name") for item in functions}
    required_functions = {
        "SeleneCoreInitialize",
        "SeleneCoreShutdown",
        "SeleneCorePump",
        "SeleneEventsEmit",
        "SeleneVFSInitialize",
        "SeleneVFSOpenFile",
        "SeleneCoreGetPlatformName",
        "SeleneCoreIsAndroid",
        "SeleneCoreIsLinux",
        "SeleneCoreIsWindows",
        "SeleneCoreHasPlatformCapability",
        "SeleneCoreGetPlatformCapabilityCount",
        "SeleneCoreGetPlatformCapability",
        "SeleneCoreAndroidSetOrientation",
        "SeleneCoreAndroidGetOrientation",
        "SeleneCoreAndroidGetRequestedOrientation",
        "SeleneCoreAndroidSensorsInitialize",
        "SeleneCoreAndroidSensorEnable",
        "SeleneCoreAndroidSensorDisable",
        "SeleneCoreAndroidSensorIsAvailable",
        "SeleneCoreAndroidGetAccelerometer",
        "SeleneCoreAndroidGetGyroscope",
        "SeleneCoreAndroidGetSafMountCount",
        "SeleneCoreAndroidSetStartupGameAlias",
        "SeleneCoreAndroidGetStartupGameAlias",
        "SeleneCoreAndroidExitApplication",
        "SeleneCoreAndroidShowSoftKeyboard",
        "SeleneCoreAndroidHideSoftKeyboard",
        "SeleneCoreAndroidGetLastSoftKeyCode",
        "SeleneCoreAndroidGetLastSoftKeyLabel",
        "SeleneCoreAndroidGetLastSoftKeyUnicode",
        "SeleneCoreAndroidClearLastSoftKey",
        "SeleneCoreAndroidShowToast",
        "SeleneCoreAndroidShowNotificationJson",
        "SeleneCoreAndroidCancelNotification",
        "SeleneCoreAndroidCancelAllNotifications",
        "SeleneCoreAndroidRequestNotificationPermission",
        "SeleneCoreAndroidHasNotificationPermission",
        "SeleneCoreAndroidConsumeNotificationReply",
        "SeleneCoreAndroidConsumeNotificationAction",
        "SeleneCoreAndroidGetAccelerometerX",
        "SeleneCoreAndroidGetAccelerometerY",
        "SeleneCoreAndroidGetAccelerometerZ",
        "SeleneCoreAndroidGetGyroscopeX",
        "SeleneCoreAndroidGetGyroscopeY",
        "SeleneCoreAndroidGetGyroscopeZ",
        "SeleneCoreTakeDroppedFile",

        "SeleneCoreAndroidGetSafMountCount",
        "SeleneCoreAndroidSetStartupGameAlias",
        "SeleneCoreAndroidGetStartupGameAlias",
        "SeleneCoreAndroidExitApplication",
        "SeleneCoreAndroidShowSoftKeyboard",
        "SeleneCoreAndroidHideSoftKeyboard",
        "SeleneCoreAndroidGetLastSoftKeyCode",
        "SeleneCoreAndroidGetLastSoftKeyLabel",
        "SeleneCoreAndroidGetLastSoftKeyUnicode",
        "SeleneCoreAndroidClearLastSoftKey",
        "SeleneCoreAndroidShowToast",
        "SeleneCoreAndroidShowNotificationJson",
        "SeleneCoreAndroidCancelNotification",
        "SeleneCoreAndroidCancelAllNotifications",
        "SeleneCoreAndroidRequestNotificationPermission",
        "SeleneCoreAndroidHasNotificationPermission",
        "SeleneCoreAndroidConsumeNotificationReply",
        "SeleneCoreAndroidConsumeNotificationAction",
    }
    missing_functions = sorted(required_functions - parsed_functions)
    if missing_functions:
        fail(
            "rlparser returned an incomplete Selene Core API; missing functions:\\n"
            + "\\n".join(f"  - {name}" for name in missing_functions)
        )

    if not any(item.get("name") == "SeleneVFSStorage" for item in enums):
        fail("rlparser did not return the SeleneVFSStorage enum.")
    if not any(item.get("name") == "SeleneEventCallback" for item in callbacks):
        fail("rlparser did not return the SeleneEventCallback type.")

    core_constant_lines: list[str] = []
    for enum in enums:
        for value in enum.get("values", []):
            value_name = value.get("name")
            if value_name and is_valid_lua_identifier(value_name):
                core_constant_lines.append(
                    f"M[{lua_string(value_name)}] = C[{lua_string(value_name)}]\n"
                )
    for define in defines:
        rendered = render_define(define, "M")
        if rendered:
            core_constant_lines.append(rendered + "\n")

    lua = (
        "-- AUTO-GENERATED FILE. Do not edit manually.\n"
        "-- Parsed by rlparser from core.h and its quoted includes.\n"
        'local ffi = require("ffi")\n'
        'require("ffi_types")\n\n'
        "ffi.cdef[[\n" + declarations.strip() + "\n]]\n\n"
        "local C = ffi.C\n"
        "local M = {}\n"
        + "".join(core_constant_lines)
        # Materialize exported functions so pairs() can merge them into the
        # global Selene namespace and its sel/rl aliases during init.lua.
        + "".join(
            (
                (
                    "do local ok, value = pcall(function() return C["
                    + lua_string(function_name)
                    + "] end); if ok then rawset(M, "
                    + lua_string(function_name)
                    + ", function() local buffer = ffi.new('char[4096]'); local status = value(buffer, 4096); if status == -1 then return nil elseif status == 0 then return '' else return ffi.string(buffer) end end) end end\\n"
                )
                if function_name == "SeleneCoreTakeDroppedFile"
                else
                (
                    "do local ok, value = pcall(function() return C["
                    + lua_string(function_name)
                    + "] end); if ok then rawset(M, "
                    + lua_string(function_name)
                    + ", function() local buffer = ffi.new('char["
                    + str(256 if function_name == "SeleneCoreAndroidGetStartupGameAlias" else 4096)
                    + "]'); if value(buffer, "
                    + str(256 if function_name == "SeleneCoreAndroidGetStartupGameAlias" else 4096)
                    + ") ~= 0 then return ffi.string(buffer) end; return nil end) end end\\n"
                    if function_name in {
                        "SeleneCoreAndroidGetStartupGameAlias",
                        "SeleneCoreAndroidConsumeNotificationReply",
                        "SeleneCoreAndroidConsumeNotificationAction",
                    }
                    else
                    (
                        "do local ok, value = pcall(function() return C["
                        + lua_string(function_name)
                        + "] end); if ok then rawset(M, "
                        + lua_string(function_name)
                        + ", function(...) local result = value(...); return result ~= nil and ffi.string(result) or nil end) end end\\n"
                        if function_name in {
                            "SeleneCoreGetPlatformName",
                            "SeleneCoreGetPlatformCapability",
                        }
                        else
                        "do local ok, value = pcall(function() return C["
                        + lua_string(function_name)
                        + "] end); if ok then rawset(M, "
                        + lua_string(function_name)
                        + ", value) end end\\n"
                    )
                )
            )
            for function_name in sorted(parsed_functions)
            if function_name
        )
        + "setmetatable(M, {\n"
        "    __index = function(_, name)\n"
        "        error('Unknown Selene Core binding: ' .. tostring(name), 2)\n"
        "    end,\n"
        "    __newindex = function() error('Selene Core API is read-only', 2) end,\n"
        "})\n"
        "return M\n"
    )
    write_text(CORE_LUA, lua)
    print(
        f"  Core FFI: {len(functions)} functions, {len(structs)} structs, "
        f"{len(enums)} enums -> {CORE_LUA}"
    )



# ============================================================
# Lua binding generation
# ============================================================

def generate_lua_binding(
    module_name: str,
    declarations: str,
    defines: list[dict],
    enums: list[dict],
    raylib_version: str,
    functions: list[dict] | None = None,
    structs: list[dict] | None = None,
    aliases: list[dict] | None = None,
    callbacks: list[dict] | None = None,
) -> str:

    _register_structs(structs, aliases)

    KNOWN_CALLBACKS.clear()
    for callback in callbacks or []:
        callback_name = callback.get("name")
        if callback_name:
            KNOWN_CALLBACKS.add(callback_name)

    functions = functions or []

    output: list[str] = []

    # ========================================================
    # Header
    # ========================================================

    output.append("-- AUTO-GENERATED FILE.")
    output.append(f"-- Module: {module_name}")
    output.append(f"-- Raylib version: {raylib_version}")
    output.append(f"-- Binding generator: {GENERATOR_VERSION}")
    output.append("-- DO NOT EDIT MANUALLY.")
    output.append("")

    # ========================================================
    # LuaJIT
    # ========================================================

    output.append('local ffi = require("ffi")')
    output.append('require("ffi_types")')
    output.append("")

    # ========================================================
    # FFI declarations
    # ========================================================

    output.append("ffi.cdef[[")
    output.append("")
    output.append(declarations)
    output.append("")
    output.append("]]")
    output.append("")

    # ========================================================
    # Module table
    # ========================================================

    output.append(f"local {module_name} = {{}}")
    output.append("")

    # ========================================================
    # FFI helpers
    # ========================================================

    output.append("-- ========================================================")
    output.append("-- FFI helpers")
    output.append("-- ========================================================")
    output.append("")
    output.append(f"function {module_name}.new(ctype, ...)")
    output.append("    return ffi.new(ctype, ...)")
    output.append("end")
    output.append("")

    # ========================================================
    # Raylib helpers
    # ========================================================

    if module_name == "raylib":
        output.append(
            "rawset(raylib, 'Color', function(r, g, b, a)"
        )
        output.append("    return raylib.new('Color', {")
        output.append("        r or 0,")
        output.append("        g or 0,")
        output.append("        b or 0,")
        output.append("        a or 255")
        output.append("    })")
        output.append("end)")
        output.append("")

        output.append("-- Struct constructors (ffi.metatype)")
        output.append("do")
        for type_name in (
            "Vector2",
            "Vector3",
            "Vector4",
            "Quaternion",
            "Rectangle",
            "Camera2D",
            "Camera3D",
            "Camera",
            "Ray",
            "BoundingBox",
            "Transform",
            "Matrix",
        ):
            output.append(
                f'    local ok_{type_name}, mt_{type_name} = '
                f'pcall(ffi.metatype, "{type_name}", {{}})'
            )
            output.append(
                f"    if ok_{type_name} then "
                f"rawset(raylib, '{type_name}', mt_{type_name}) end"
            )
        output.append("end")
        output.append("")

    # ========================================================
    # Enum constants
    # ========================================================

    if enums:
        output.append("-- ========================================================")
        output.append("-- Enum constants")
        output.append("-- ========================================================")
        output.append("")

        for enum in enums:
            for value in enum.get("values", []):
                value_name = value.get("name")
                if not value_name:
                    continue
                if not is_valid_lua_identifier(value_name):
                    continue
                output.append(
                    f"{module_name}.{value_name} = ffi.C.{value_name}"
                )

        output.append("")

    # ========================================================
    # Defines / constants
    # ========================================================

    rendered_defines = []

    for define in defines:
        rendered = render_define(define, module_name)
        if rendered:
            rendered_defines.append(rendered)

    if rendered_defines:
        output.append("-- ========================================================")
        output.append("-- Constants / defines")
        output.append("-- ========================================================")
        output.append("")
        output.extend(rendered_defines)
        output.append("")

    # ========================================================
    # Conversion helpers
    # ========================================================

    output.extend(_gen_base_helpers())

    needed_structs = _collect_struct_closure(functions)
    output.extend(_gen_struct_helpers(needed_structs))

    primitive_types: set[str] = set()
    for fn in functions:
        for param in fn.get("params") or []:
            param_type = _norm_type(param.get("type"))
            if param_type == "...":
                continue
            _, base, depth = _pointer_info(param_type)
            if depth != 1:
                continue
            if base in ("char", "void", "unsigned char"):
                continue
            if base in KNOWN_STRUCTS:
                continue
            if base in PRIMITIVE_POINTER_TYPES:
                primitive_types.add(PRIMITIVE_POINTER_TYPES[base])

    output.extend(_gen_primitive_helpers(primitive_types))

    # ========================================================
    # Explicit per-function wrappers
    # ========================================================

    output.append("-- ========================================================")
    output.append("-- Binding functions (explicit table fields)")
    output.append("-- ========================================================")
    output.append("")

    output.extend(_gen_special_wrappers(module_name))

    seen: set[str] = set()

    for fn in functions:
        name = fn.get("name")
        if not name or name in seen:
            continue
        seen.add(name)
        if name in SPECIAL_WRAPPERS:
            continue
        output.extend(_gen_wrapper(module_name, fn))

    # ========================================================
    # Readonly protection
    # ========================================================

    output.append("-- ========================================================")
    output.append("-- Readonly module table")
    output.append("-- ========================================================")
    output.append("")
    output.append(f"setmetatable({module_name}, {{")
    output.append("    __newindex = function()")
    output.append(f'        error("{module_name} table is readonly", 2)')
    output.append("    end")
    output.append("})")
    output.append("")

    # ========================================================
    # Return
    # ========================================================

    output.append(f"return {module_name}")
    output.append("")

    return "\n".join(output)


# ============================================================
# Raylib
# ============================================================



def sanitize_api_data(data: dict) -> dict:
    """Drop parser artifacts that are not valid C identifiers (from preprocessor noise).
    Also clean struct fields that contain #if / preprocessor fragments from rlgl.h.
    """
    import re
    ident = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")

    C_KEYWORDS = {
        "auto", "break", "case", "char", "const", "continue", "default", "do",
        "double", "else", "enum", "extern", "float", "for", "goto", "if",
        "inline", "int", "long", "register", "restrict", "return", "short",
        "signed", "sizeof", "static", "struct", "switch", "typedef", "union",
        "unsigned", "void", "volatile", "while",
        "_Bool", "_Complex", "_Imaginary",
        "defined", "endif", "ifdef", "ifndef", "elif", "pragma",
    }

    def is_clean_name(name: str) -> bool:
        if not name or not ident.match(name):
            return False
        if name in C_KEYWORDS:
            return False
        if name.startswith("GRAPHICS_API"):
            return False
        return True

    def clean_list(items, key="name"):
        out = []
        for item in items or []:
            if not isinstance(item, dict):
                continue
            name = item.get(key)
            if name is None or is_clean_name(str(name)):
                out.append(item)
        return out

    def clean_struct_fields(struct: dict) -> dict:
        fields = struct.get("fields") or []
        cleaned = []
        seen_names = set()
        for f in fields:
            if not isinstance(f, dict):
                continue
            fname = str(f.get("name") or "")
            ftype = str(f.get("type") or "")
            # Drop preprocessor / switch / garbage noise from rlgl parser
            if "#" in fname or "#" in ftype:
                continue
            if "defined(" in ftype or "defined(" in fname:
                continue
            if ":" in fname or ":" in ftype:  # e.g. "default: break"
                continue
            if ";" in fname or ";" in ftype:
                continue
            if not is_clean_name(fname):
                continue
            # Field TYPES may be C type keywords (float, int, ...). That is valid.
            # Only reject empty types or preprocessor garbage already handled above.
            if not ftype.strip():
                continue
            # Prefer Android/ES-friendly indices type if duplicates appear
            if fname in seen_names:
                # keep unsigned short* over unsigned int* for mobile
                if "unsigned short" in ftype:
                    # replace previous
                    cleaned = [x for x in cleaned if x.get("name") != fname]
                    cleaned.append(f)
                continue
            seen_names.add(fname)
            cleaned.append(f)
        s = dict(struct)
        s["fields"] = cleaned
        return s

    data = dict(data)
    for field in ("aliases", "enums", "callbacks", "functions", "defines"):
        data[field] = clean_list(data.get(field, []))

    # Internal rlgl implementation types – not needed by game scripts and
    # often contain platform-specific / incomplete field sets for FFI.
    INTERNAL_STRUCTS = {
        "rlglData",
        "rl_float16",  # parser artifact from rlgl switch/default noise
    }

    structs = []
    for s in data.get("structs") or []:
        if not isinstance(s, dict):
            continue
        name = s.get("name")
        if name is None or not is_clean_name(str(name)):
            continue
        if str(name) in INTERNAL_STRUCTS:
            continue
        cleaned = clean_struct_fields(s)
        # Drop structs that have no usable fields (parser garbage)
        if not cleaned.get("fields"):
            continue
        structs.append(cleaned)
    data["structs"] = structs
    return data


def merge_api_data(base: dict, extra: dict, source_label: str) -> dict:
    """Merge functions/structs/enums/defines/aliases/callbacks from extra into base.
    Prefer base (raylib.h) on name collisions for structs/enums; append unique functions.
    """
    result = dict(base)

    def by_name(items, key="name"):
        return {item.get(key): item for item in items if item.get(key)}

    # Structs / aliases / enums / callbacks: keep base, add missing
    for field in ("structs", "aliases", "enums", "callbacks"):
        base_map = by_name(result.get(field, []))
        for item in extra.get(field, []):
            name = item.get("name")
            if name and name not in base_map:
                base_map[name] = item
        result[field] = list(base_map.values())

    # Functions: append unique by name
    func_map = by_name(result.get("functions", []))
    added = 0
    for item in extra.get("functions", []):
        name = item.get("name")
        if name and name not in func_map:
            func_map[name] = item
            added += 1
    result["functions"] = list(func_map.values())
    print(f"  Merged from {source_label}: +{added} functions")

    # Defines: use existing merge_defines
    result["defines"] = merge_defines(
        filter_defines(result.get("defines", [])),
        filter_defines(extra.get("defines", [])),
    )
    return result



def generate_single_header_binding(
    parser: Path,
    header: Path,
    json_path: Path,
    api_define: str,
    module_name: str,
    lua_out: Path,
    raylib_version: str,
    *,
    is_primary: bool,
    known_function_names: set[str] | None = None,
    truncate_after: str | None = None,
) -> tuple[dict, set[str]]:
    """Parse one public header and write a standalone Lua module.

    is_primary=True  -> emit full types/enums/structs (raylib.h)
    is_primary=False -> emit only NEW functions (and unique types if any),
                       assuming raylib types already exist when the module is required.
    """

    if not header.exists():
        fail(f"Header not found:\n  {header}")

    source = read_text(header)

    print(f"Parsing {header.name} ({api_define}) ...")

    data = run_rlparser(
        parser,
        header,
        json_path,
        api_define,
        truncate_after=truncate_after,
    )
    data = sanitize_api_data(data)

    # Validate every header independently before de-duplicating functions
    # across modules. A successful parser exit is not proof of completeness.
    inventory_source = source
    if truncate_after and truncate_after in inventory_source:
        marker_index = inventory_source.find(truncate_after)
        # Some headers place the implementation marker inside a large
        # banner comment. Cutting at the marker text leaves an unterminated
        # comment, so remove the complete enclosing comment instead.
        comment_start = inventory_source.rfind("/*", 0, marker_index)
        comment_end = inventory_source.find("*/", comment_start, marker_index) if comment_start >= 0 else -1
        if comment_start >= 0 and comment_end < 0:
            inventory_source = inventory_source[:comment_start]
        else:
            inventory_source = inventory_source[:marker_index]
    # Parse the complete public declaration surface into Selene's AST.
    # rlparser remains a temporary legacy lowering backend while AST-to-FFI
    # lowering is completed; the AST is independently persisted for auditing.
    header_ast = parse_header(inventory_source, api_define)
    validate_header_function_inventory(
        inventory_source, data, api_define, header.name
    )
    # The independent parser is now the source of truth for exported function
    # declarations. The legacy parser remains temporarily responsible for
    # non-function type/enum/define lowering only.
    ast_functions = ast_functions_for_ffi(header_ast)
    ast_names = {item["name"] for item in ast_functions}
    legacy_names = {
        item.get("name") for item in data.get("functions", [])
        if item.get("name")
    }
    if ast_names != legacy_names:
        fail(
            f"AST/legacy function inventory mismatch for {header.name}: "
            f"AST={len(ast_names)}, legacy={len(legacy_names)}"
        )
    validate_enum_inventory(header_ast.enums, data.get("enums", []), header.name)
    # Keep legacy ABI lowering until AST output has full ABI-equivalence coverage.
    ast_path = json_path.with_suffix(".ast.json")
    write_text(ast_path, json.dumps(asdict(header_ast), indent=2) + "\n")
    print(
        f"  Selene AST: {len(header_ast.functions)} functions, "
        f"{len(header_ast.types)} structs/unions, {len(header_ast.enums)} enums, "
        f"{len(header_ast.callbacks)} callbacks, {len(header_ast.typedefs)} typedefs"
    )

    # Supplement defines from source for the primary module
    if is_primary:
        parser_defines = filter_defines(data.get("defines", []))
        source_defines = filter_defines(extract_source_defines(source))
        data["defines"] = merge_defines(parser_defines, source_defines)

    if known_function_names is None:
        known_function_names = set()

    # Drop functions already emitted by a previous module (avoid duplicate cdecls)
    unique_functions = []
    new_names: set[str] = set()
    for fn in data.get("functions", []):
        name = fn.get("name")
        if not name:
            continue
        if name in known_function_names:
            continue
        unique_functions.append(fn)
        new_names.add(name)
    data["functions"] = unique_functions

    if not is_primary:
        # Secondary modules must NOT re-emit Raylib core types (Vector2/3/4,
        # Matrix, Color, ...) — those come from require("raylib").
        # They MUST still emit types that exist only in this header
        # (e.g. raymath float3 / float16).
        shared_types = set(RAYLIB_EXTERNAL_TYPES) | {
            # Aliases defined by the primary raylib module
            "Quaternion", "Texture2D", "TextureCubemap",
            "RenderTexture2D", "Camera",
        }
        # Enums already emitted by raylib.h — redefining them in FFI fails
        shared_enums = {
            "ConfigFlags", "TraceLogLevel", "KeyboardKey", "MouseButton",
            "MouseCursor", "GamepadButton", "GamepadAxis", "MaterialMapIndex",
            "ShaderLocationIndex", "ShaderUniformDataType", "ShaderAttributeDataType",
            "PixelFormat", "TextureFilter", "TextureWrap", "CubemapLayout",
            "FontType", "BlendMode", "Gesture", "CameraMode", "CameraProjection",
            "NPatchLayout", "ShaderLocationIndex",
        }

        # Keep aliases in data temporarily so function signatures can resolve
        # Quaternion -> Vector4, etc., then strip the typedef from output later.
        alias_map_secondary = build_alias_map(data.get("aliases") or [])

        data["structs"] = [
            s for s in (data.get("structs") or [])
            if s.get("name") and s.get("name") not in shared_types
        ]
        # Keep aliases for resolution inside build_ffi_declarations
        # but we will strip typedef lines for shared aliases after.
        data["enums"] = [
            e for e in (data.get("enums") or [])
            if e.get("name") and e.get("name") not in shared_enums
            and e.get("name") not in shared_types
        ]
        data["defines"] = [
            d for d in filter_defines(data.get("defines", []))
            if d.get("type") not in (None, "GUARD", "MACRO", "UNKNOWN")
        ]

    opaque_cfg = {
        "opaque": ["rAudioBuffer", "rAudioProcessor"]
    } if is_primary else {"opaque": []}

    (
        declarations,
        defines,
        enums,
        aliases,
        structs,
        callbacks,
        functions,
    ) = build_ffi_declarations(data, module_name, opaque_cfg)

    if not is_primary:
        # Strip only the shared boilerplate that raylib already provided:
        # basic integer typedefs, va_list, opaque noise. Keep unique
        # structs/enums/aliases/functions from this header.
        skip_substrings = (
            "Basic integer types",
            "typedef unsigned char uint8_t",
            "typedef unsigned short uint16_t",
            "typedef unsigned int uint32_t",
            "typedef unsigned long long uint64_t",
            "typedef signed char int8_t",
            "typedef short int16_t",
            "typedef int int32_t",
            "typedef long long int64_t",
            "stdarg",
            "typedef struct __va_list_tag",
            "Opaque internal types",
        )
        filtered_lines = []
        for line in declarations.splitlines():
            stripped = line.strip()
            if any(s in line for s in skip_substrings):
                continue
            # Drop forward decls of shared raylib types
            if stripped.startswith("typedef struct "):
                parts = stripped.replace(";", "").split()
                if len(parts) >= 4 and parts[-1] in RAYLIB_EXTERNAL_TYPES:
                    continue
            # Drop alias typedefs that redeclare raylib names
            if stripped.startswith("typedef ") and not stripped.startswith("typedef struct") and not stripped.startswith("typedef enum") and "(*" not in stripped:
                # typedef Vector4 Quaternion;
                parts = stripped.replace(";", "").split()
                if parts and parts[-1] in (
                    "Quaternion", "Texture2D", "TextureCubemap",
                    "RenderTexture2D", "Camera",
                ):
                    continue
            filtered_lines.append(line)
        declarations = "\n".join(filtered_lines)

    # For secondary modules, prefix the lua with a require("raylib") so types exist
    lua_source = generate_lua_binding(
        module_name,
        declarations,
        defines,
        enums,
        raylib_version,
        functions,
        structs,
        aliases,
        callbacks,
    )

    if not is_primary:
        # Inject dependency on raylib so Vector3/Matrix/etc. are already in ffi
        inject = (
            f"-- Depends on raylib for shared types\n"
            f'local _raylib = require("raylib")\n\n'
        )
        # Insert after the header comments / before ffi.cdef if possible
        marker = 'local ffi = require("ffi")'
        if marker in lua_source:
            lua_source = lua_source.replace(
                marker,
                marker + "\n\n" + inject.rstrip(),
                1,
            )
        else:
            lua_source = inject + lua_source

    if is_primary:
        validate_generated_lua(lua_source, module_name, functions)
        validate_raylib_color_defines(source, lua_source)

    write_text(lua_out, lua_source)

    print(f"  Module '{module_name}': {len(functions)} functions -> {lua_out}")

    return data, known_function_names | new_names


def generate_raylib_multi_header(raylib_version: str) -> None:
    """Embed Raylib and manifest-library Lua modules into raylib-lua.h."""
    ffi_types_module = API_DIR / "ffi_types.lua"
    if not ffi_types_module.is_file():
        fail(f"Shared FFI typedef module was not generated: {ffi_types_module}")
    module_files: list[tuple[Path, str]] = [(ffi_types_module, "ffi_types")]
    module_files.extend(
        (path, path.stem)
        for path in sorted(RAYLIB_API_DIR.glob("*.lua"))
        if path.name != "raylib-lua.lua"
    )

    # Third-party C libraries use the same embedded-module loader as Raylib.
    manifest = load_binding_manifest()
    expected_library_modules = {
        library["id"] for library in manifest["libraries"]
        if library.get("id") and library.get("id") != "raylib"
    }
    for library_id in sorted(expected_library_modules):
        module_path = API_DIR / library_id / f"{library_id}.lua"
        if not module_path.is_file():
            fail(f"Cannot embed missing manifest binding module: {module_path}")
        module_files.append((module_path, library_id))

    embedded_names = {name for _, name in module_files}
    missing_embedded = sorted(expected_library_modules - embedded_names)
    if missing_embedded:
        fail("Generated library modules are missing from the embedded registry: " + ", ".join(missing_embedded))

    output: list[str] = []
    output.extend([
        "#ifndef RAYLIB_LUA_H",
        "#define RAYLIB_LUA_H",
        "",
        "#include <stddef.h>",
        "#include <string.h>",
        '#include "lua.h"',
        '#include "lauxlib.h"',
        "",
        "/*",
        " * AUTO-GENERATED FILE.",
        f" * Source directory: {API_DIR}",
        " * Embedded public library Lua modules.",
        f" * Raylib version: {raylib_version}",
        f" * Binding generator: {GENERATOR_VERSION}",
        " * DO NOT EDIT MANUALLY.",
        " */",
        "",
    ])

    print("Generating embedded public library Lua modules...")
    modules = []
    for lua_file, module_name in module_files:
        source = read_text(lua_file)
        safe_name = re.sub(r"[^A-Za-z0-9_]", "_", module_name)
        variable_name = f"raylib_mod_{safe_name}_source"
        size_name = f"{variable_name}_size"
        output.extend([
            f"/* Module: {module_name} */",
            f"static const char {variable_name}[] =",
            c_escape(source),
            ";",
            "",
            f"static const size_t {size_name} = sizeof({variable_name}) - 1;",
            "",
        ])
        modules.append({
            "name": module_name,
            "source": variable_name,
            "size": size_name,
        })
        print(f"  embed {module_name}")

    primary = next((item for item in modules if item["name"] == "raylib"), None)
    if primary is None and modules:
        primary = modules[0]
    if primary is not None:
        output.extend([
            "/* Back-compat symbols used by main.c */",
            f"#define raylib_lua_source {primary['source']}",
            f"#define raylib_lua_source_size {primary['size']}",
            "",
        ])

    output.extend([
        "typedef struct RaylibEmbeddedModule {",
        "    const char *name;",
        "    const char *source;",
        "    size_t size;",
        "} RaylibEmbeddedModule;",
        "",
        "static const RaylibEmbeddedModule raylib_embedded_modules[] = {",
    ])
    for item in modules:
        output.extend([
            "    {",
            f'        "{item["name"]}",',
            f'        {item["source"]},',
            f'        {item["size"]}',
            "    },",
        ])
    output.extend([
        "};",
        "",
        "static const size_t raylib_embedded_module_count = "
        "sizeof(raylib_embedded_modules) / sizeof(raylib_embedded_modules[0]);",
        "",
        "static int RegisterRaylibEmbeddedModules(lua_State *L)",
        "{",
        "    if (L == NULL) return 0;",
        '    lua_getglobal(L, "package");',
        '    if (!lua_istable(L, -1)) { lua_pop(L, 1); return 0; }',
        '    lua_getfield(L, -1, "preload");',
        '    if (!lua_istable(L, -1)) { lua_pop(L, 2); return 0; }',
        "",
        "    for (size_t i = 0; i < raylib_embedded_module_count; ++i)",
        "    {",
        "        const RaylibEmbeddedModule *mod = &raylib_embedded_modules[i];",
        "        if (mod->name == NULL || mod->source == NULL) continue;",
        "        if (luaL_loadbufferx(L, mod->source, mod->size, mod->name, NULL) != LUA_OK)",
        "            return lua_error(L);",
        "        lua_setfield(L, -2, mod->name);",
        "    }",
        "",
        "    lua_pop(L, 2);",
        "    return 1;",
        "}",
        "",
        "#endif /* RAYLIB_LUA_H */",
        "",
    ])
    write_text(RAYLIB_H, "\n".join(output))
    print(f"  C header: {RAYLIB_H}")


def validate_generated_library_modules() -> None:
    """Require every manifest library to have a complete generated FFI module."""
    shared_types = API_DIR / "ffi_types.lua"
    shared_types_probe = API_DIR / "ffi_types_ffi_validate.c"
    if not shared_types.is_file() or not shared_types_probe.is_file():
        fail("Shared FFI primitive typedef module or compiler validation source is missing.")
    manifest = load_binding_manifest()
    for library in manifest["libraries"]:
        library_id = library.get("id")
        if not library_id or library_id == "raylib":
            continue
        module_path = API_DIR / library_id / f"{library_id}.lua"
        if not module_path.is_file():
            fail(f"Manifest library binding was not generated: {module_path}")
        source = read_text(module_path)
        names_path = module_path.with_suffix(".functions.json")
        constants_path = module_path.with_suffix(".constants.json")
        enum_constants_path = module_path.with_suffix(".enum_constants.json")
        abi_source_path = API_DIR / library_id / f"{library_id}_abi.c"
        ffi_validation_path = API_DIR / library_id / f"{library_id}_ffi_validate.c"
        if not names_path.is_file():
            fail(f"{library_id} function inventory was not written: {names_path}")
        if not constants_path.is_file():
            fail(f"{library_id} constant inventory was not written: {constants_path}")
        if not enum_constants_path.is_file():
            fail(f"{library_id} enum constant inventory was not written: {enum_constants_path}")
        if not abi_source_path.is_file():
            fail(f"{library_id} target ABI probe was not generated: {abi_source_path}")
        if not ffi_validation_path.is_file():
            fail(f"{library_id} FFI syntax validation source was not generated: {ffi_validation_path}")
        function_names = json.loads(read_text(names_path))
        constant_names = json.loads(read_text(constants_path))
        enum_constant_names = json.loads(read_text(enum_constants_path))
        for enum_name in enum_constant_names:
            expected = f"M[{lua_string(enum_name)}] = ffi.C[{lua_string(enum_name)}]"
            if expected not in source:
                fail(f"{library_id} binding omits enum constant {enum_name}.")
        for constant_name in constant_names:
            if f'records[{constant_names.index(constant_name)}].name = "{constant_name}"' not in read_text(abi_source_path):
                fail(f"{library_id} constant probe omits {constant_name}.")
        abi_function = f"Selene{library_id.title()}GetAbiRecords"
        constant_function = f"Selene{library_id.title()}GetConstants"
        if f"ffi.C[{lua_string(abi_function)}](count)" not in source:
            fail(f"{library_id} binding omits runtime ABI validation.")
        if f"ffi.C[{lua_string(constant_function)}](count)" not in source:
            fail(f"{library_id} binding omits public constant loading.")
        if 'require("ffi_types")' not in source:
            fail(f"{library_id} binding does not load shared FFI primitive typedefs.")
        for name in function_names:
            if f'M[{lua_string(name)}] = ffi.C[{lua_string(name)}]' not in source:
                fail(f"{library_id} binding omits generated function {name}.")

def validate_generated_raylib_modules() -> None:
    """
    Fail generation if a public Raylib family module is missing or if its
    representative API surface was not emitted. Audio is part of raylib.h:
    upstream Raylib ships raudio.c as an implementation unit, not raudio.h.
    """
    required = {
        RAYLIB_MOD_LUA: ("InitAudioDevice", "LoadSound", "LoadMusicStream", "LoadDirectoryFiles"),
        RAYMATH_MOD_LUA: ("Vector2Add", "MatrixMultiply"),
        RLGL_MOD_LUA: ("rlBegin", "rlDrawRenderBatchActive"),
        RCAMERA_MOD_LUA: ("CameraYaw", "GetCameraViewMatrix"),
    }

    for module_path, functions in required.items():
        if not module_path.is_file():
            fail(f"Raylib binding module was not generated: {module_path}")

        source = read_text(module_path)
        module_name = module_path.stem
        missing = [
            name for name in functions
            if (
                f"rawset({module_name}, '{name}'" not in source
                and f'rawset({module_name}, "{name}"' not in source
            )
        ]
        if missing:
            fail(
                f"Incomplete Raylib binding module {module_path.name}; "
                f"missing generated functions: {', '.join(missing)}"
            )



BINDING_MANIFEST = TOOLS_DIR / "binding_manifest.json"


def load_binding_manifest() -> dict:
    """Load and validate the declarative library/platform registry."""
    if not BINDING_MANIFEST.is_file():
        fail(f"Binding manifest not found: {BINDING_MANIFEST}")
    try:
        manifest = json.loads(read_text(BINDING_MANIFEST))
    except json.JSONDecodeError as exc:
        fail(f"Invalid binding manifest {BINDING_MANIFEST}: {exc}")
    if not isinstance(manifest, dict) or manifest.get("schema_version") != 1:
        fail("Unsupported binding manifest schema_version (expected 1).")
    for collection in ("libraries", "platforms"):
        entries = manifest.get(collection)
        if not isinstance(entries, list) or not entries:
            fail(f"Binding manifest must define a non-empty '{collection}' list.")
        ids = []
        for entry in entries:
            if not isinstance(entry, dict) or not entry.get("id"):
                fail(f"Every '{collection}' entry must be an object with an id.")
            ids.append(entry["id"])
        if len(ids) != len(set(ids)):
            fail(f"Duplicate id in binding manifest '{collection}'.")
    for library in manifest["libraries"]:
        if library.get("id") == "raylib":
            continue
        if library.get("kind") != "c":
            fail(f"Manifest library {library.get('id')!r} must use kind='c'.")
        if not isinstance(library.get("root"), str) or not library["root"]:
            fail(f"Manifest library {library['id']} is missing its header root.")
        patterns = library.get("public_header_globs")
        if not isinstance(patterns, list) or not patterns or not all(isinstance(item, str) for item in patterns):
            fail(f"Manifest library {library['id']} needs public_header_globs.")
        if not isinstance(library.get("export_macro"), str) or not library["export_macro"]:
            fail(f"Manifest library {library['id']} needs an export_macro.")
        umbrella = library.get("umbrella_header")
        if not isinstance(umbrella, str) or not umbrella or Path(umbrella).is_absolute() or ".." in Path(umbrella).parts:
            fail(f"Manifest library {library['id']} needs a safe relative umbrella_header.")
        if not isinstance(library.get("preprocessor_defines", {}), dict):
            fail(f"Manifest library {library['id']} has invalid preprocessor_defines.")
        if not isinstance(library.get("preprocessor_undefines", []), list):
            fail(f"Manifest library {library['id']} has invalid preprocessor_undefines.")

    runtime_modules = manifest.get("runtime_modules", [])
    if not isinstance(runtime_modules, list):
        fail("Binding manifest 'runtime_modules' must be a list.")
    runtime_ids = set()
    for runtime in runtime_modules:
        if not isinstance(runtime, dict) or not runtime.get("id"):
            fail("Every runtime module group must be an object with an id.")
        if runtime["id"] in runtime_ids:
            fail(f"Duplicate runtime module group id: {runtime['id']}")
        runtime_ids.add(runtime["id"])
        if runtime.get("kind") != "lua_c_preload":
            fail(f"Unsupported runtime module kind: {runtime.get('kind')!r}")
        for key in ("output_header", "output_source"):
            value = runtime.get(key)
            if not isinstance(value, str) or not value or Path(value).is_absolute() or ".." in Path(value).parts:
                fail(f"Runtime module group {runtime['id']} needs a safe {key}.")
        for key in ("lua_modules", "native_modules"):
            entries = runtime.get(key)
            if not isinstance(entries, list):
                fail(f"Runtime module group {runtime['id']} needs a {key} list.")
            names = set()
            for entry in entries:
                if not isinstance(entry, dict) or not isinstance(entry.get("name"), str) or not entry["name"]:
                    fail(f"Runtime module group {runtime['id']} has an invalid {key} entry.")
                if entry["name"] in names:
                    fail(f"Duplicate preload module {entry['name']!r} in {runtime['id']}.")
                names.add(entry["name"])
                if key == "lua_modules":
                    filename = entry.get("file")
                    if not isinstance(filename, str) or not filename or Path(filename).is_absolute() or len(Path(filename).parts) != 1:
                        fail(f"Lua preload module {entry['name']!r} needs a filename.")
                else:
                    symbol = entry.get("symbol")
                    if not isinstance(symbol, str) or not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", symbol):
                        fail(f"Native preload module {entry['name']!r} needs a C loader symbol.")
        overlap = {item["name"] for item in runtime["lua_modules"]} & {item["name"] for item in runtime["native_modules"]}
        if overlap:
            fail(f"Runtime preload names are duplicated across loader types: {sorted(overlap)}")

    policy = manifest.get("policy", {})
    required_policy = {
        "lua_native_access": "generated_ffi_bindings_only",
        "platform_dispatch": "core_public_api",
        "platform_adapters": "core_private_not_generated_as_lua_modules",
    }
    for key, expected in required_policy.items():
        if policy.get(key) != expected:
            fail(
                f"Binding manifest policy '{key}' must be {expected!r}; "
                "platform implementation details must remain behind the Core API."
            )

    parser = manifest.get("parser", {})
    if parser.get("implementation") != "selene-c-parser":
        fail("The manifest must select the generic Selene C parser.")
    compatibility = manifest.get("compatibility_parser", {})
    if compatibility.get("implementation") != "raylib-rlparser" or compatibility.get("must_remain_unmodified") is not True:
        fail("The original Raylib rlparser must remain an unmodified compatibility backend.")
    return manifest


def get_registered_library(manifest: dict, library_id: str) -> dict:
    matches = [item for item in manifest["libraries"] if item["id"] == library_id]
    if len(matches) != 1:
        fail(f"Library '{library_id}' must be registered exactly once.")
    return matches[0]


def expand_manifest_header(header: Path, root: Path, seen: set[Path] | None = None) -> str:
    """Expand quoted includes for one public library header, preserving order."""
    if seen is None:
        seen = set()
    header = header.resolve()
    if header in seen:
        return ""
    try:
        header.relative_to(root.resolve())
    except ValueError:
        fail(f"Quoted include escapes library root: {header}")
    seen.add(header)
    source = read_text(header)

    include_pattern = re.compile(
        r'(?m)^[ \t]*#[ \t]*include[ \t]+"([^"]+)"[^\n]*$'
    )

    def replace_include(match):
        name = match.group(1)
        candidates = (header.parent / name, root / name)
        included = next((candidate.resolve() for candidate in candidates if candidate.is_file()), None)
        if included is None:
            fail(f"Unable to resolve quoted include {name!r} from {header}")
        return expand_manifest_header(included, root, seen)

    expanded = include_pattern.sub(replace_include, source)
    seen.remove(header)
    return expanded


def manifest_numeric_macros(source: str) -> dict[str, str]:
    """Resolve numeric object-like macros for array bounds and enum expressions."""
    raw_values: dict[str, str] = {}
    pattern = re.compile(
        r"(?m)^[ \t]*#[ \t]*define[ \t]+([A-Za-z_][A-Za-z0-9_]*)"
        r"(?![A-Za-z0-9_])(?!\()(.*)$"
    )
    for match in pattern.finditer(source):
        name, raw = match.groups()
        raw = raw.split("//", 1)[0].split("/*", 1)[0].strip()
        if raw:
            raw_values[name] = raw

    integer_symbols: dict[str, int] = {
        "UINT8_MAX": 0xFF,
        "UINT16_MAX": 0xFFFF,
        "UINT32_MAX": 0xFFFFFFFF,
        "UINT64_MAX": 0xFFFFFFFFFFFFFFFF,
        "INT8_MAX": 0x7F,
        "INT16_MAX": 0x7FFF,
        "INT32_MAX": 0x7FFFFFFF,
        "INT64_MAX": 0x7FFFFFFFFFFFFFFF,
        "INT8_MIN": -0x80,
        "INT16_MIN": -0x8000,
        "INT32_MIN": -0x80000000,
        "INT64_MIN": -0x8000000000000000,
    }
    values: dict[str, str] = {name: str(value) for name, value in integer_symbols.items()}
    for _ in range(len(raw_values) + 1):
        changed = False
        for name, raw in raw_values.items():
            if name in values:
                continue
            normalized = normalize_c_numeric_literal(raw)
            if normalized is not None:
                values[name] = normalized
                try:
                    integer_symbols[name] = int(normalized, 0)
                except ValueError:
                    try:
                        integer_symbols[name] = int(normalized)
                    except ValueError:
                        pass
                changed = True
                continue
            try:
                resolved = evaluate_manifest_integer_expression(raw, integer_symbols)
            except (ValueError, SyntaxError, ZeroDivisionError):
                continue
            values[name] = str(resolved)
            integer_symbols[name] = resolved
            changed = True
        if not changed:
            break
    return values



def is_c_string_literal(expression: str) -> bool:
    return bool(re.fullmatch(
        r'\s*"(?:\\.|[^"\\])*"(?:\s*"(?:\\.|[^"\\])*")*\s*',
        expression,
    ))


def manifest_string_macro_names(macros: dict[str, str]) -> set[str]:
    """Find string-valued macros, including simple aliases to other strings."""
    names = {name for name, value in macros.items() if is_c_string_literal(value)}
    changed = True
    while changed:
        changed = False
        for name, value in macros.items():
            candidate = value.strip()
            while candidate.startswith("(") and candidate.endswith(")"):
                candidate = candidate[1:-1].strip()
            if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", candidate) and candidate in names and name not in names:
                names.add(name)
                changed = True
    return names


def manifest_object_macros(source: str) -> dict[str, str]:
    """Collect public object-like B2_/B3_ macros that represent C expressions."""
    excluded_suffixes = (
        "_API", "_INLINE", "_ALIGN_AS", "_FORCE_INLINE", "_LITERAL",
        "_ZERO_INIT", "_BREAKPOINT", "_ASSERT", "_VALIDATE",
        "_NULL_ID", "_ID_INLINE", "_IS_NULL", "_IS_NON_NULL",
        "_ID_EQUALS", "_PRINTF_FORMAT", "_ENABLE_VALIDATION",
    )
    values: dict[str, str] = {}
    pattern = re.compile(
        r"(?m)^[ \t]*#[ \t]*define[ \t]+([A-Za-z_][A-Za-z0-9_]*)(?![A-Za-z0-9_])(?!\()(.*)$"
    )
    for match in pattern.finditer(source):
        name, raw = match.groups()
        if not (name.startswith("B2_") or name.startswith("B3_")):
            continue
        if name.endswith(excluded_suffixes):
            continue
        expression = raw.split("//", 1)[0].split("/*", 1)[0].strip()
        if not expression:
            continue
        if any(token in expression for token in ("{", "}", ";", "'", "#")):
            continue
        if '"' in expression and not is_c_string_literal(expression):
            continue
        if re.search(
            r"\b(?:static|inline|extern|__attribute__|__declspec|"
            r"__builtin_trap|__debugbreak|assert)\b",
            expression,
        ):
            continue
        values[name] = expression
    return values


def split_manifest_declarations(source: str) -> list[str]:
    """Split expanded C headers into complete top-level type/typedef declarations."""
    from selene_c_parser.lexer import tokenize

    tokens = tokenize(source)
    declarations: list[str] = []
    current: list[str] = []
    paren = bracket = brace = 0

    for token in tokens:
        value = token.value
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
            if brace == 0 and current:
                first = current[0]
                if first not in ("typedef", "struct", "union", "enum"):
                    # Inline/static function bodies are not FFI declarations.
                    current = []
                    paren = bracket = 0
                    continue

        if value == ";" and brace == 0 and paren == 0 and bracket == 0:
            if current:
                first = current[0]
                if first in ("typedef", "struct", "union", "enum"):
                    declarations.append(" ".join(current))
            current = []

    if brace != 0 or paren != 0 or bracket != 0:
        fail("Unbalanced declaration while collecting manifest C headers.")
    return declarations


def evaluate_manifest_integer_expression(expression: str, symbols: dict[str, int]) -> int:
    """Safely evaluate integer and boolean expressions used by C headers."""
    expression = expression.strip()
    for name, value in sorted(symbols.items(), key=lambda item: -len(item[0])):
        expression = re.sub(rf"\b{re.escape(name)}\b", str(value), expression)
    expression = re.sub(r"\b(0[xX][0-9A-Fa-f]+|0[bB][01]+|[0-9]+)[uUlL]+\b", r"\1", expression)
    expression = re.sub(r"\b0([0-7]+)\b", lambda match: str(int(match.group(0), 8)), expression)
    tree = py_ast.parse(expression, mode="eval")
    binary = {
        py_ast.Add: lambda a, b: a + b, py_ast.Sub: lambda a, b: a - b,
        py_ast.Mult: lambda a, b: a * b, py_ast.Div: lambda a, b: int(a / b),
        py_ast.FloorDiv: lambda a, b: int(a / b), py_ast.Mod: lambda a, b: a % b,
        py_ast.LShift: lambda a, b: a << b, py_ast.RShift: lambda a, b: a >> b,
        py_ast.BitOr: lambda a, b: a | b, py_ast.BitAnd: lambda a, b: a & b,
        py_ast.BitXor: lambda a, b: a ^ b,
    }
    unary = {
        py_ast.UAdd: lambda value: value,
        py_ast.USub: lambda value: -value,
        py_ast.Invert: lambda value: ~value,
        py_ast.Not: lambda value: not value,
    }
    comparisons = {
        py_ast.Eq: lambda a, b: a == b,
        py_ast.NotEq: lambda a, b: a != b,
        py_ast.Lt: lambda a, b: a < b,
        py_ast.LtE: lambda a, b: a <= b,
        py_ast.Gt: lambda a, b: a > b,
        py_ast.GtE: lambda a, b: a >= b,
    }

    def visit(node):
        if isinstance(node, py_ast.Expression):
            return visit(node.body)
        if isinstance(node, py_ast.Constant) and isinstance(node.value, (int, bool)):
            return node.value
        if isinstance(node, py_ast.BinOp) and type(node.op) in binary:
            return binary[type(node.op)](visit(node.left), visit(node.right))
        if isinstance(node, py_ast.UnaryOp) and type(node.op) in unary:
            return unary[type(node.op)](visit(node.operand))
        if isinstance(node, py_ast.BoolOp):
            values = [visit(value) for value in node.values]
            if isinstance(node.op, py_ast.And):
                return all(values)
            if isinstance(node.op, py_ast.Or):
                return any(values)
        if isinstance(node, py_ast.Compare):
            left = visit(node.left)
            for operator, comparator in zip(node.ops, node.comparators):
                if type(operator) not in comparisons:
                    raise ValueError("unsupported comparison in C expression")
                right = visit(comparator)
                if not comparisons[type(operator)](left, right):
                    return False
                left = right
            return True
        raise ValueError("unsupported C integer expression: " + expression)

    return int(visit(tree))


def strip_doxygen_internal_sections(source: str) -> str:
    """Remove declarations explicitly hidden inside Doxygen @cond blocks."""
    output = []
    hidden = False
    for line in source.splitlines(keepends=True):
        if re.match(r"^\s*//!\s*@cond\b", line):
            hidden = True
            output.append("\n" if line.endswith("\n") else "")
            continue
        if hidden:
            if re.match(r"^\s*//!\s*@endcond\b", line):
                hidden = False
            output.append("\n" if line.endswith("\n") else "")
            continue
        output.append(line)
    if hidden:
        fail("Unterminated Doxygen @cond section in public C header.")
    return "".join(output)


def preprocess_manifest_conditionals(source: str, library: dict) -> str:
    """Resolve the supported public-header preprocessor conditions fail-closed."""
    definitions = dict(library.get("preprocessor_defines", {}))
    for name in library.get("preprocessor_undefines", []):
        definitions.pop(name, None)

    lines = source.splitlines(keepends=True)
    output = []
    stack = []
    index = 0

    def condition_value(expression: str) -> bool:
        expression = expression.split("//", 1)[0].split("/*", 1)[0].strip()
        expression = re.sub(
            r"\bdefined\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)",
            lambda match: "1" if match.group(1) in definitions else "0",
            expression,
        )
        expression = re.sub(
            r"\bdefined\s+([A-Za-z_][A-Za-z0-9_]*)",
            lambda match: "1" if match.group(1) in definitions else "0",
            expression,
        )
        expression = expression.replace("&&", " and ").replace("||", " or ")
        expression = re.sub(r"!(?!=)", " not ", expression)
        expression = re.sub(r"\b[A-Za-z_][A-Za-z0-9_]*\b", lambda match: match.group(0) if match.group(0) in ("and", "or", "not") else str(definitions.get(match.group(0), 0)), expression)
        try:
            return bool(evaluate_manifest_integer_expression(expression, {}))
        except (ValueError, SyntaxError, ZeroDivisionError) as exc:
            fail(f"Unsupported preprocessor condition in {library['id']}: {expression} ({exc})")

    while index < len(lines):
        logical = lines[index]
        physical_count = 1
        while logical.rstrip("\r\n").endswith("\\") and index + 1 < len(lines):
            logical = logical.rstrip("\r\n")[:-1] + " " + lines[index + 1]
            index += 1
            physical_count += 1

        directive = re.match(r"^\s*#\s*([A-Za-z_]+)\b(.*)$", logical, re.S)
        active = all(frame["active"] for frame in stack)
        if directive:
            command = directive.group(1)
            argument = directive.group(2).strip()
            blank = "\n" * physical_count

            if command in ("if", "ifdef", "ifndef"):
                parent_active = active
                if not parent_active:
                    result = False
                elif command == "ifdef":
                    result = argument.split()[0] in definitions
                elif command == "ifndef":
                    result = argument.split()[0] not in definitions
                else:
                    result = condition_value(argument)
                stack.append({
                    "parent": parent_active,
                    "active": parent_active and result,
                    "taken": parent_active and result,
                    "else": False,
                })
                output.append(blank)
            elif command == "elif":
                if not stack or stack[-1]["else"]:
                    fail(f"Unmatched #elif in {library['id']} header.")
                frame = stack[-1]
                result = condition_value(argument) if frame["parent"] and not frame["taken"] else False
                frame["active"] = frame["parent"] and not frame["taken"] and result
                frame["taken"] = frame["taken"] or frame["active"]
                output.append(blank)
            elif command == "else":
                if not stack or stack[-1]["else"]:
                    fail(f"Unmatched #else in {library['id']} header.")
                frame = stack[-1]
                frame["else"] = True
                frame["active"] = frame["parent"] and not frame["taken"]
                frame["taken"] = True
                output.append(blank)
            elif command == "endif":
                if not stack:
                    fail(f"Unmatched #endif in {library['id']} header.")
                stack.pop()
                output.append(blank)
            elif command == "define" and active:
                match = re.match(r"([A-Za-z_][A-Za-z0-9_]*)(.*)$", argument, re.S)
                if match:
                    name, tail = match.groups()
                    if tail.startswith("("):
                        definitions[name] = 1
                    else:
                        value = tail.split("//", 1)[0].split("/*", 1)[0].strip()
                        if not value:
                            definitions[name] = 1
                        else:
                            try:
                                definitions[name] = evaluate_manifest_integer_expression(value, definitions)
                            except (ValueError, SyntaxError, ZeroDivisionError):
                                definitions[name] = 1
                output.append(logical + "\n" * (physical_count - 1))
            elif command == "undef" and active:
                definitions.pop(argument.split()[0], None)
                output.append(blank)
            elif active:
                output.append(logical + "\n" * (physical_count - 1))
            else:
                output.append(blank)
        elif active:
            output.append(logical + "\n" * (physical_count - 1))
        else:
            output.append("\n" * physical_count)
        index += 1

    if stack:
        fail(f"Unterminated preprocessor conditional in {library['id']} headers.")
    return "".join(output)


def prepare_manifest_header(source: str, library: dict) -> str:
    return strip_doxygen_internal_sections(
        preprocess_manifest_conditionals(source, library)
    )



def render_manifest_library_binding(
    library: dict,
    headers: list[Path],
    root: Path,
    inventory_root: Path,
) -> dict:
    """Generate an FFI module for a manifest C library from its public headers."""
    library_id = library["id"]
    export_macro = library.get("export_macro")
    expanded_parts = [
        expand_manifest_header(header, root)
        for header in headers
    ]
    expanded = prepare_manifest_header("\n".join(expanded_parts), library)
    if not expanded.strip():
        fail(f"Library '{library_id}' produced an empty expanded public header.")

    if re.search(r"(?m)^[ \t]*#[ \t]*pragma[ \t]+pack", expanded):
        fail(f"Library '{library_id}' uses pragma pack; ABI lowering must handle it explicitly.")

    ast = parse_header(expanded, export_macro)
    if export_macro and not ast.functions:
        fail(f"Library '{library_id}' has no parsed exported functions.")

    macro_values = manifest_numeric_macros(expanded)
    constant_macros = manifest_object_macros(expanded)
    constant_names = sorted(constant_macros)
    string_constant_names = manifest_string_macro_names(constant_macros)
    if not constant_names:
        fail(f"Library '{library_id}' has no exportable object-like constants.")
    enum_constant_names = sorted({
        enumerator.name
        for enum in ast.enums
        for enumerator in enum.enumerators
        if enumerator.name and enumerator.name not in {"true", "false"}
    })
    type_declarations = split_manifest_declarations(expanded)
    # Keep incomplete struct/union typedefs in the FFI preamble. They are
    # required when public callbacks refer to opaque types that have no
    # complete definition in the selected header set (e.g. b3DebugShape).
    opaque_typedefs = [
        item.declaration.strip()
        for item in ast.typedefs
        if re.fullmatch(
            r"typedef\s+(?:struct|union)\s+[A-Za-z_][A-Za-z0-9_]*"
            r"\s+\*?\s*[A-Za-z_][A-Za-z0-9_]*\s*;",
            item.declaration.strip(),
        )
    ]
    opaque_typedefs.extend(
        f"typedef struct {name} {name};"
        for name in library.get("opaque_types", [])
        if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", name)
    )
    for declaration in opaque_typedefs:
        if declaration not in type_declarations:
            type_declarations.insert(0, declaration)
    parsed_aggregate_declarations = {
        " ".join(item.declaration.split())
        for item in (*ast.types, *ast.enums)
        if "{" in item.declaration
    }
    missing_aggregate_declarations = [
        declaration
        for declaration in type_declarations
        if "{" in declaration
        and re.match(r"^(?:typedef\\s+)?(?:struct|union|enum)\\b", declaration)
        and " ".join(declaration.split()) not in parsed_aggregate_declarations
    ]
    if missing_aggregate_declarations:
        fail(
            f"Selene C parser omitted aggregate declarations from {library_id}: "
            + "; ".join(item[:160] for item in missing_aggregate_declarations[:5])
        )
    rendered_types: list[str] = []
    seen_types: dict[str, str] = {}

    for declaration in type_declarations:
        if any(marker in declaration for marker in (
            "B2_ALIGN_AS", "B3_ALIGN_AS", "__attribute__", "__declspec",
            "_Alignas", "alignas",
        )):
            fail(
                f"Library '{library_id}' contains an ABI attribute that the "
                f"LuaJIT FFI lowerer does not yet support: {declaration[:180]}"
            )
        normalized = declaration
        for name, value in sorted(macro_values.items(), key=lambda item: -len(item[0])):
            normalized = re.sub(rf"\b{re.escape(name)}\b", value, normalized)
        normalized = re.sub(r"\s+", " ", normalized).strip()
        # Keep both forward declarations and definitions when they differ;
        # duplicate identical declarations are harmless but need not be emitted.
        type_name = None
        match = re.match(
            r"(?:typedef\s+)?(?:struct|union|enum)\s+([A-Za-z_][A-Za-z0-9_]*)",
            normalized,
        )
        if match:
            type_name = match.group(1)
        if type_name and type_name in seen_types:
            previous = seen_types[type_name]
            previous_is_definition = "{" in previous
            current_is_definition = "{" in normalized
            previous_is_typedef = previous.startswith("typedef ")
            current_is_typedef = normalized.startswith("typedef ")
            if previous_is_definition and current_is_definition and previous != normalized:
                fail(f"Conflicting definitions for {library_id} type {type_name}.")
            if previous == normalized:
                continue
            if previous_is_definition:
                if current_is_typedef and not previous_is_typedef:
                    pass
                else:
                    continue
            elif current_is_definition:
                if not (previous_is_typedef and not current_is_typedef):
                    rendered_types = [item for item in rendered_types if item != previous]
        if type_name:
            seen_types[type_name] = normalized
        if normalized not in rendered_types:
            rendered_types.append(normalized)

    # Generate target-compiled sizeof/alignof/offsetof probes. These are
    # compiled into the host executable and checked by LuaJIT when the module
    # loads, so the binding is validated against the actual target ABI.
    abi_types = []
    seen_abi_types = set()
    for declaration in ast.types:
        if "{" not in declaration.declaration or declaration.name in seen_abi_types:
            continue
        seen_abi_types.add(declaration.name)
        c_type = (
            declaration.name
            if declaration.declaration.lstrip().startswith("typedef ")
            else f"{declaration.kind} {declaration.name}"
        )
        abi_types.append((declaration.name, c_type, declaration.fields))
    for declaration in ast.enums:
        if not declaration.name or "{" not in declaration.declaration or declaration.name in seen_abi_types:
            continue
        seen_abi_types.add(declaration.name)
        c_type = (
            declaration.name
            if declaration.declaration.lstrip().startswith("typedef ")
            else f"enum {declaration.name}"
        )
        abi_types.append((declaration.name, c_type, ()))
    if not abi_types:
        fail(f"Library '{library_id}' has no complete aggregate or enum types for ABI validation.")

    probe_records = []
    for type_name, c_type, fields in abi_types:
        probe_records.append(
            f'    {{ "{c_type}", NULL, sizeof({c_type}), '
            f'SELENE_ABI_ALIGNOF({c_type}), 0 }},'
        )
        for field in fields:
            field_name = field.name
            field_text = field.declaration
            if (
                not field_name
                or "," in field_text
                or ":" in field_text
                or "{" in field_text
                or "}" in field_text
            ):
                continue
            probe_records.append(
                f'    {{ "{c_type}", "{field_name}", 0, 0, '
                f'offsetof({c_type}, {field_name}) }},'
            )

    abi_c_path = API_DIR / library_id / f"{library_id}_abi.c"
    abi_function = f"Selene{library_id.title()}GetAbiRecords"
    abi_record_type = f"Selene{library_id.title()}FFIAbiRecord"
    constant_function = f"Selene{library_id.title()}GetConstants"
    constant_record_type = f"Selene{library_id.title()}ConstantRecord"
    umbrella_header = library.get("umbrella_header") or f"{library_id}/{library_id}.h"
    abi_c_source = [
        "/* AUTO-GENERATED ABI probe. Do not edit. */",
        "#include <stddef.h>",
        "#include <stdint.h>",
        f"#include <{umbrella_header}>",
        "#if defined(_WIN32)",
        "#define SELENE_FFI_EXPORT __declspec(dllexport)",
        "#else",
        '#define SELENE_FFI_EXPORT __attribute__((visibility("default")))',
        "#endif",
        "",
        "#if defined(_MSC_VER)",
        "#define SELENE_ABI_ALIGNOF(T) __alignof(T)",
        "#else",
        "#define SELENE_ABI_ALIGNOF(T) offsetof(struct { char c; T value; }, value)",
        "#endif",
        "",
        f"typedef struct {abi_record_type} {{",
        "    const char *type_name;",
        "    const char *field_name;",
        "    size_t size;",
        "    size_t alignment;",
        "    size_t offset;",
        f"}} {abi_record_type};",
        "",
        f"static const {abi_record_type} selene_ffi_abi_records[] = {{",
        *probe_records,
        "};",
        "",
        f"SELENE_FFI_EXPORT const {abi_record_type} *{abi_function}(size_t *count)",
        "{",
        "    if (count != NULL) *count = sizeof(selene_ffi_abi_records) / sizeof(selene_ffi_abi_records[0]);",
        "    return selene_ffi_abi_records;",
        "}",
        "",
    ]
    constant_c_source = [
        f"typedef struct {constant_record_type} {{",
        "    const char *name;",
        "    int kind;",
        "    union { int64_t signed_value; uint64_t unsigned_value; double float_value; const char *string_value; } value;",
        f"}} {constant_record_type};",
        "",
        "#define SELENE_CONSTANT_KIND(V) _Generic((V), float: 2, double: 2, long double: 2, unsigned char: 1, unsigned short: 1, unsigned int: 1, unsigned long: 1, unsigned long long: 1, default: 0)",
        "",
        f"SELENE_FFI_EXPORT const {constant_record_type} *{constant_function}(size_t *count)",
        "{",
        f"    static {constant_record_type} records[{len(constant_names)}];",
    ]
    for index, name in enumerate(constant_names):
        constant_c_source.extend([
            f'    records[{index}].name = "{name}";',
            *(
                [
                    f"    records[{index}].kind = 3;",
                    f"    records[{index}].value.string_value = (const char *)({name});",
                ]
                if name in string_constant_names
                else [
                    f"    records[{index}].kind = SELENE_CONSTANT_KIND(({name}));",
                    f"    if (records[{index}].kind == 2) records[{index}].value.float_value = (double)({name});",
                    f"    else if (records[{index}].kind == 1) records[{index}].value.unsigned_value = (uint64_t)({name});",
                    f"    else records[{index}].value.signed_value = (int64_t)({name});",
                ]
            ),
        ])
    constant_c_source.extend([
        f"    if (count != NULL) *count = {len(constant_names)};",
        "    return records;",
        "}",
        "",
    ])
    abi_c_source.extend(["", *constant_c_source])

    write_text(abi_c_path, "\n".join(abi_c_source))

    cdef_lines = [
        f"typedef struct {abi_record_type} {{ const char *type_name; const char *field_name; size_t size; size_t alignment; size_t offset; }} {abi_record_type};",
        f"const {abi_record_type} *{abi_function}(size_t *count);",
        f"typedef struct {constant_record_type} {{ const char *name; int kind; union {{ int64_t signed_value; uint64_t unsigned_value; double float_value; const char *string_value; }} value; }} {constant_record_type};",
        f"const {constant_record_type} *{constant_function}(size_t *count);",
        "",
        *rendered_types,
        "",
    ]

    function_names: list[str] = []
    excluded_functions = library.get("excluded_functions", {})
    if not isinstance(excluded_functions, dict):
        fail(f"Library '{library_id}' excluded_functions must be an object mapping names to reasons.")
    declared_function_names = {function.name for function in ast.functions}
    unknown_exclusions = sorted(set(excluded_functions) - declared_function_names)
    if unknown_exclusions:
        fail(
            f"Library '{library_id}' excludes functions not declared by its public headers: "
            + ", ".join(unknown_exclusions)
        )
    for name, reason in excluded_functions.items():
        if not isinstance(reason, str) or not reason.strip():
            fail(f"Library '{library_id}' exclusion for {name} must include a non-empty reason.")
        print(f"  Explicitly excluding unavailable public symbol {name}: {reason}")

    for function in ast.functions:
        if function.name in excluded_functions:
            continue
        parameters = [
            parameter.declaration.strip()
            for parameter in function.parameters
            if parameter.declaration.strip()
        ]
        if not parameters:
            parameters = ["void"]
        cdecl = (
            f"{function.return_type.strip()} {function.name}"
            f"({', '.join(parameters)});"
        )
        if any(marker in cdecl for marker in (
            "__attribute__", "__declspec", "_Alignas", "alignas",
        )):
            fail(f"Unsupported function ABI attribute in {library_id}: {cdecl}")
        cdef_lines.append(cdecl)
        function_names.append(function.name)

    if len(function_names) != len(set(function_names)):
        fail(f"Duplicate function names in generated {library_id} binding.")

    cdef = "\n".join(cdef_lines)
    ffi_validation_path = API_DIR / library_id / f"{library_id}_ffi_validate.c"
    write_text(
        ffi_validation_path,
        "\n".join([
            "/* AUTO-GENERATED C syntax validation for LuaJIT FFI declarations. */",
            "#include <stdbool.h>",
            "#include <stddef.h>",
            "#include <stdint.h>",
            "#include <stdarg.h>",
            cdef,
            "",
        ]),
    )
    # Catch declarations that the FFI backend cannot safely interpret rather
    # than emitting a partial module.
    unsupported_tokens = ("B2_API", "B3_API", "B2_INLINE", "B3_INLINE", "B2_ALIGN_AS", "B3_ALIGN_AS")
    for token in unsupported_tokens:
        if re.search(rf"\b{token}\b", cdef):
            fail(f"Unlowered macro {token} remains in {library_id} FFI declarations.")

    module_dir = API_DIR / library_id
    module_path = module_dir / f"{library_id}.lua"
    lua_lines = [
        "-- AUTO-GENERATED FILE. Do not edit manually.",
        f"-- Library: {library_id}",
        f"-- Binding generator: {GENERATOR_VERSION}",
        'local ffi = require("ffi")',
        'require("ffi_types")',
        "",
        "ffi.cdef[[",
        cdef,
        "]]",
        "",
        "local M = {}",
        "M.new = function(ctype, ...) return ffi.new(ctype, ...) end",
        "do",
        "    local count = ffi.new('size_t[1]')",
        f"    local records = ffi.C[{lua_string(abi_function)}](count)",
        "    for i = 0, tonumber(count[0]) - 1 do",
        "        local record = records[i]",
        "        local type_name = ffi.string(record.type_name)",
        "        if record.field_name == nil then",
        "            assert(ffi.sizeof(type_name) == tonumber(record.size), 'ABI sizeof mismatch: ' .. type_name)",
        "            assert(ffi.alignof(type_name) == tonumber(record.alignment), 'ABI alignof mismatch: ' .. type_name)",
        "        else",
        "            local field_name = ffi.string(record.field_name)",
        "            assert(ffi.offsetof(type_name, field_name) == tonumber(record.offset), 'ABI offsetof mismatch: ' .. type_name .. '.' .. field_name)",
        "        end",
        "    end",
        "end",
    ]
    for name in function_names:
        lua_lines.append(f"M[{lua_string(name)}] = ffi.C[{lua_string(name)}]")
    lua_lines.extend([
        "local function decode_constant(constant)",
        "    if constant.kind == 3 then return ffi.string(constant.value.string_value) end",
        "    if constant.kind == 2 then return constant.value.float_value end",
        "    if constant.kind == 1 then",
        "        local value = constant.value.unsigned_value",
        "        if value <= 9007199254740991 then return tonumber(value) end",
        "        return value",
        "    end",
        "    local value = constant.value.signed_value",
        "    if value >= -9007199254740991 and value <= 9007199254740991 then return tonumber(value) end",
        "    return value",
        "end",
        "do",
        "    local count = ffi.new('size_t[1]')",
        f"    local records = ffi.C[{lua_string(constant_function)}](count)",
        "    for i = 0, tonumber(count[0]) - 1 do",
        "        local constant = records[i]",
        "        M[ffi.string(constant.name)] = decode_constant(constant)",
        "    end",
        "end",
        "function M.get_constant(name)",
        "    local count = ffi.new('size_t[1]')",
        f"    local records = ffi.C[{lua_string(constant_function)}](count)",
        "    for i = 0, tonumber(count[0]) - 1 do",
        "        local constant = records[i]",
        "        if ffi.string(constant.name) == name then return decode_constant(constant) end",
        "    end",
        "    return nil",
        "end",
    ])
    for name in enum_constant_names:
        if is_valid_lua_identifier(name):
            lua_lines.append(
                f"M[{lua_string(name)}] = ffi.C[{lua_string(name)}]"
            )
    lua_lines.extend([
        "",
        "return setmetatable(M, {",
        "    __index = function(_, name)",
        "        local ok, value = pcall(function() return ffi.C[name] end)",
        "        if ok then return value end",
        "        return nil",
        "    end,",
        "    __newindex = function() error('Library binding is read-only', 2) end,",
        "})",
        "",
    ])
    write_text(module_path, "\n".join(lua_lines))
    write_text(
        module_path.with_suffix(".functions.json"),
        json.dumps(sorted(function_names), indent=2) + "\n",
    )
    write_text(
        module_path.with_suffix(".constants.json"),
        json.dumps(constant_names, indent=2) + "\n",
    )
    write_text(
        module_path.with_suffix(".enum_constants.json"),
        json.dumps(enum_constant_names, indent=2) + "\n",
    )

    ast_path = inventory_root / library_id / "umbrella.ast.json"
    ast_path.parent.mkdir(parents=True, exist_ok=True)
    write_text(ast_path, json.dumps(asdict(ast), indent=2) + "\n")
    return {
        "id": library_id,
        "function_count": len(function_names),
        "function_names": sorted(function_names),
        "type_count": len(rendered_types),
        "abi_type_count": len(abi_types),
        "abi_field_count": len(probe_records) - len(abi_types),
        "constant_count": len(constant_names),
        "enum_constant_count": len(enum_constant_names),
        "header_count": len(headers),
        "binding": str(module_path.relative_to(CPP_DIR)).replace("\\", "/"),
        "abi_validation": "target-size-alignof-and-parsed-field-offset-probes",
    }


def generate_manifest_ast_inventory() -> None:
    """Generate AST inventories and LuaJIT FFI modules for every C library.

    Platform connector APIs remain private to the Core and are intentionally
    excluded from this library binding pipeline.
    """
    manifest = load_binding_manifest()
    inventory_root = WORK_DIR / "manifest-ast"
    inventory_root.mkdir(parents=True, exist_ok=True)
    summary = {"schema_version": 1, "libraries": []}

    for library in manifest["libraries"]:
        if library.get("id") == "raylib":
            continue
        if library.get("kind") != "c":
            fail(f"Unsupported manifest library kind: {library.get('kind')!r}")

        root = Path(library.get("root", ""))
        if not root.is_absolute():
            root = CPP_DIR / root
        root = root.resolve()
        try:
            root.relative_to(CPP_DIR.resolve())
        except ValueError:
            fail(f"Library header root escapes the C++ source tree: {root}")

        patterns = library.get("public_header_globs", [])
        if not patterns:
            fail(f"Library '{library['id']}' has no public_header_globs.")
        headers = sorted({
            header.resolve()
            for pattern in patterns
            for header in root.glob(pattern)
            if header.is_file()
        })
        if not headers:
            fail(f"No public headers found for library '{library['id']}'.")

        export_macro = library.get("export_macro")
        library_report = {
            "id": library["id"],
            "headers": [],
            "function_names": [],
            "function_count": 0,
            "type_count": 0,
            "enum_count": 0,
            "callback_count": 0,
            "typedef_count": 0,
        }
        all_functions: set[str] = set()
        for header in headers:
            try:
                relative = header.relative_to(root)
            except ValueError:
                fail(f"Header escaped library root: {header}")
            source = prepare_manifest_header(read_text(header), library)
            ast = parse_header(source, export_macro)
            names = [function.name for function in ast.functions]
            duplicate_names = sorted(set(names) & all_functions)
            if duplicate_names:
                fail(
                    f"Duplicate exported declarations in {library['id']}: "
                    + ", ".join(duplicate_names)
                )
            all_functions.update(names)

            output = inventory_root / library["id"] / relative
            output = output.with_suffix(output.suffix + ".ast.json")
            output.parent.mkdir(parents=True, exist_ok=True)
            write_text(output, json.dumps(asdict(ast), indent=2) + "\n")

            library_report["headers"].append(str(relative).replace("\\", "/"))
            library_report["function_count"] += len(ast.functions)
            library_report["type_count"] += len(ast.types)
            library_report["enum_count"] += len(ast.enums)
            library_report["callback_count"] += len(ast.callbacks)
            library_report["typedef_count"] += len(ast.typedefs)

        if export_macro and not all_functions:
            fail(f"No exported functions found for library '{library['id']}'.")
        library_report["function_names"] = sorted(all_functions)

        generated = render_manifest_library_binding(
            library, headers, root, inventory_root
        )
        excluded_functions = library.get("excluded_functions", {})
        expected_generated_functions = all_functions - set(excluded_functions)
        generated_function_names = set(generated["function_names"])
        if generated_function_names != expected_generated_functions:
            missing = sorted(expected_generated_functions - generated_function_names)
            unexpected = sorted(generated_function_names - expected_generated_functions)
            fail(
                f"Generated {library['id']} function inventory mismatch: "
                f"headers={len(all_functions)}, excluded={len(excluded_functions)}, "
                f"expected={len(expected_generated_functions)}, "
                f"generated={generated['function_count']}, "
                f"missing={missing[:12]}, unexpected={unexpected[:12]}"
            )
        library_report["excluded_function_names"] = sorted(excluded_functions)
        library_report.update(generated)
        summary["libraries"].append(library_report)
        print(
            f"  {library['id']}: {len(headers)} headers, "
            f"{library_report['function_count']} functions, "
            f"{library_report['type_count']} types, "
            f"{library_report['constant_count']} macros, "
            f"{library_report['enum_constant_count']} enum constants, "
            f"ABI {library_report['abi_type_count']} types/"
            f"{library_report['abi_field_count']} fields -> "
            f"{library_report['binding']}"
        )

    write_text(
        inventory_root / "summary.json",
        json.dumps(summary, indent=2) + "\n",
    )

def generate_raylib(
    parser: Path
) -> tuple[
    str,
    str,
    dict
]:

    if not RAYLIB_HEADER.exists():
        fail(f"Raylib header not found:\n  {RAYLIB_HEADER}")

    source = read_text(RAYLIB_HEADER)
    raylib_version = detect_raylib_version(source)

    print("Parsing Raylib family headers...")
    print(f"  Version: {raylib_version}")

    RAYLIB_API_DIR.mkdir(parents=True, exist_ok=True)

    manifest = load_binding_manifest()
    library = get_registered_library(manifest, "raylib")
    module_specs = library.get("modules")
    if not isinstance(module_specs, list) or not module_specs:
        fail("Raylib manifest entry has no module definitions.")

    known: set[str] = set()
    raylib_data = None
    generated_ids = set()
    for spec in module_specs:
        module_id = spec.get("id")
        header_name = spec.get("header")
        api_define = spec.get("export_macro")
        if not module_id or not header_name or not api_define:
            fail(f"Invalid Raylib module definition: {spec!r}")
        if module_id in generated_ids:
            fail(f"Duplicate Raylib module id: {module_id}")
        generated_ids.add(module_id)

        header = Path(library["root"])
        if not header.is_absolute():
            header = CPP_DIR / header
        header = header / header_name
        lua_out = RAYLIB_API_DIR / f"{module_id}.lua"
        json_out = WORK_DIR / f"{module_id}.json"
        is_primary = bool(spec.get("primary", False))
        data, known = generate_single_header_binding(
            parser,
            header,
            json_out,
            api_define,
            module_id,
            lua_out,
            raylib_version,
            is_primary=is_primary,
            known_function_names=known,
            truncate_after=spec.get("truncate_after"),
        )
        if is_primary:
            if raylib_data is not None:
                fail("Raylib manifest declares more than one primary module.")
            raylib_data = data

    if raylib_data is None:
        fail("Raylib manifest must declare exactly one primary module.")
    expected_modules = {"raylib", "raymath", "rlgl", "rcamera"}
    missing_modules = sorted(expected_modules - generated_ids)
    if missing_modules:
        fail("Raylib manifest omits required public modules: " + ", ".join(missing_modules))

    # Validate the full public Raylib module family before embedding.
    validate_generated_raylib_modules()

    # Embed all generated Lua modules into raylib-lua.h

    print("Raylib family:")
    print(f"  Modules: raylib, raymath, rlgl, rcamera (audio APIs are in raylib)")
    print(f"  C header: {RAYLIB_H}")

    return (
        raylib_version,
        RAYLIB_MOD_LUA.read_text(encoding="utf-8"),
        raylib_data,
    )




def generate_selene_header(
    raylib_version: str
) -> None:

    """
    Reproduces the runtime-registration behavior of the old
    generate_lua_headers.py.

    Mapping:

        init.lua
            -> selene

        graphics.lua
            -> selene.graphics

        graphics/shapes.lua
            -> selene.graphics.shapes
    """

    lua_files = sorted(
        SELENE_API_DIR.rglob("*.lua")
    )

    output = []

    output.append(
        "#ifndef SELENE_H"
    )

    output.append(
        "#define SELENE_H"
    )

    output.append("")

    output.append(
        "#include <stddef.h>"
    )

    output.append(
        "#include <string.h>"
    )

    output.append(
        '#include "lua.h"'
    )

    output.append(
        '#include "lauxlib.h"'
    )

    output.append("")

    output.append(
        "/*"
    )

    output.append(
        " * AUTO-GENERATED FILE."
    )

    output.append(
        f" * Source directory: {SELENE_API_DIR}"
    )

    output.append(
        " * Embedded Selene Lua modules."
    )

    output.append(
        f" * Raylib version: {raylib_version}"
    )

    output.append(
        f" * Binding generator: {GENERATOR_VERSION}"
    )

    output.append(
        " * DO NOT EDIT MANUALLY."
    )

    output.append(
        " */"
    )

    output.append("")

    print(
        "Generating Selene..."
    )

    if not lua_files:

        output.append(
            "/* No Selene modules found. */"
        )

        output.append("")

        print(
            f"  No Lua files found in "
            f"{SELENE_API_DIR}"
        )

    # ========================================================
    # Embedded modules
    # ========================================================

    modules = []

    for lua_file in lua_files:

        source = read_text(
            lua_file
        )

        relative = lua_file.relative_to(
            SELENE_API_DIR
        )

        relative_path = str(
            relative
        ).replace(
            "\\",
            "/"
        )

        module_path = relative_path[
            :-4
        ]

        # ----------------------------------------------------
        # init.lua is the root module.
        # ----------------------------------------------------

        if module_path == "init":

            module_name = "selene"

        else:

            module_name = (
                "selene."
                + module_path.replace(
                    "/",
                    "."
                )
            )

        safe_name = re.sub(
            r"[^A-Za-z0-9_]",
            "_",
            module_path
        )

        variable_name = (
            f"selene_{safe_name}_source"
        )

        size_name = (
            f"{variable_name}_size"
        )

        output.append(
            f"/* Module: {module_name} */"
        )

        output.append(
            f"static const char "
            f"{variable_name}[] ="
        )

        output.append(
            c_escape(source)
        )

        output.append(
            ";"
        )

        output.append("")

        output.append(
            f"static const size_t "
            f"{size_name} = "
            f"sizeof({variable_name}) - 1;"
        )

        output.append("")

        modules.append(
            {
                "name": module_name,
                "source": variable_name,
                "size": size_name,
            }
        )

        print(
            f"  {module_name}"
        )

    # ========================================================
    # Module table
    # ========================================================

    output.append(
        "typedef struct SeleneEmbeddedModule {"
    )

    output.append(
        "    const char *name;"
    )

    output.append(
        "    const char *source;"
    )

    output.append(
        "    size_t size;"
    )

    output.append(
        "} SeleneEmbeddedModule;"
    )

    output.append("")

    if modules:

        output.append(
            "static const SeleneEmbeddedModule "
            "selene_modules[] = {"
        )

        for module in modules:

            output.append(
                "    {"
            )

            output.append(
                f'        "{module["name"]}",'
            )

            output.append(
                f'        {module["source"]},'
            )

            output.append(
                f'        {module["size"]}'
            )

            output.append(
                "    },"
            )

        output.append(
            "};"
        )

        output.append("")

        output.append(
            "static const size_t "
            "selene_module_count = "
            "sizeof(selene_modules) / "
            "sizeof(selene_modules[0]);"
        )

    else:

        output.append(
            "static const SeleneEmbeddedModule "
            "selene_modules[1] = {"
        )

        output.append(
            "    { NULL, NULL, 0 }"
        )

        output.append(
            "};"
        )

        output.append("")

        output.append(
            "static const size_t "
            "selene_module_count = 0;"
        )

    output.append("")

    # ========================================================
    # Embedded searcher
    # ========================================================

    output.append(
        "static int selene_searcher(lua_State *L)"
    )

    output.append(
        "{"
    )

    output.append(
        "    const char *name = "
        "luaL_checkstring(L, 1);"
    )

    output.append("")

    output.append(
        "    for (size_t i = 0; "
        "i < selene_module_count; ++i)"
    )

    output.append(
        "    {"
    )

    output.append(
        "        const SeleneEmbeddedModule *module = "
        "&selene_modules[i];"
    )

    output.append("")

    output.append(
        "        if (strcmp(name, module->name) == 0)"
    )

    output.append(
        "        {"
    )

    output.append(
        "            if (luaL_loadbufferx("
    )

    output.append(
        "                    L,"
    )

    output.append(
        "                    module->source,"
    )

    output.append(
        "                    module->size,"
    )

    output.append(
        "                    module->name,"
    )

    output.append(
        "                    NULL"
    )

    output.append(
        "                ) != LUA_OK)"
    )

    output.append(
        "            {"
    )

    output.append(
        "                return lua_error(L);"
    )

    output.append(
        "            }"
    )

    output.append("")

    output.append(
        "            return 1;"
    )

    output.append(
        "        }"
    )

    output.append(
        "    }"
    )

    output.append("")

    output.append(
        "    lua_pushfstring("
    )

    output.append(
        "        L,"
    )

    output.append(
        "        \"\\n\\tno embedded Selene module '%s'\","
    )

    output.append(
        "        name"
    )

    output.append(
        "    );"
    )

    output.append("")

    output.append(
        "    return 1;"
    )

    output.append(
        "}"
    )

    output.append("")

    # ========================================================
    # Register function
    # ========================================================

    output.append(
        "static int RegisterSeleneModule(lua_State *L)"
    )

    output.append(
        "{"
    )

    output.append(
        "    if (L == NULL)"
    )

    output.append(
        "        return 0;"
    )

    output.append("")

    output.append(
        "    lua_getglobal(L, \"package\");"
    )

    output.append("")

    output.append(
        "    if (!lua_istable(L, -1))"
    )

    output.append(
        "    {"
    )

    output.append(
        "        lua_pop(L, 1);"
    )

    output.append(
        "        return 0;"
    )

    output.append(
        "    }"
    )

    output.append("")

    # ========================================================
    # LuaJIT 2.1:
    #
    # package.loaders
    #
    # Lua 5.2+:
    #
    # package.searchers
    # ========================================================

    output.append(
        '    lua_getfield(L, -1, "loaders");'
    )

    output.append("")

    output.append(
        "    if (!lua_istable(L, -1))"
    )

    output.append(
        "    {"
    )

    output.append(
        "        lua_pop(L, 1);"
    )

    output.append(
        '        lua_getfield(L, -1, "searchers");'
    )

    output.append(
        "    }"
    )

    output.append("")

    output.append(
        "    if (!lua_istable(L, -1))"
    )

    output.append(
        "    {"
    )

    output.append(
        "        lua_pop(L, 2);"
    )

    output.append(
        "        return 0;"
    )

    output.append(
        "    }"
    )

    output.append("")

    output.append(
        "    int length = "
        "(int)lua_objlen(L, -1);"
    )

    output.append("")

    # ========================================================
    # Shift existing loaders/searchers.
    # ========================================================

    output.append(
        "    for (int i = length + 1; i > 1; --i)"
    )

    output.append(
        "    {"
    )

    output.append(
        "        lua_rawgeti(L, -1, i - 1);"
    )

    output.append(
        "        lua_rawseti(L, -2, i);"
    )

    output.append(
        "    }"
    )

    output.append("")

    # ========================================================
    # Insert our searcher at position 1.
    # ========================================================

    output.append(
        "    lua_pushcfunction("
    )

    output.append(
        "        L,"
    )

    output.append(
        "        selene_searcher"
    )

    output.append(
        "    );"
    )

    output.append("")

    output.append(
        "    lua_rawseti(L, -2, 1);"
    )

    output.append("")

    output.append(
        "    lua_pop(L, 2);"
    )

    output.append("")

    output.append(
        "    return 1;"
    )

    output.append(
        "}"
    )

    output.append("")

    output.append(
        "#endif /* SELENE_H */"
    )

    output.append("")

    write_text(
        SELENE_H,
        "\n".join(
            output
        )
    )


# ============================================================
# Manifest-driven Lua/C runtime module generation
# ============================================================

def c_string_literal(data: bytes) -> str:
    """Encode arbitrary source bytes as a portable C string literal."""
    chunks = []
    for byte in data:
        if byte == 0x5C:
            chunks.append(r"\\")
        elif byte == 0x22:
            chunks.append(r'\"')
        elif byte == 0x0A:
            chunks.append(r"\n")
        elif byte == 0x0D:
            chunks.append(r"\r")
        elif byte == 0x09:
            chunks.append(r"\t")
        elif 0x20 <= byte <= 0x7E:
            chunks.append(chr(byte))
        else:
            chunks.append(f"\\{byte:03o}")
    return '"' + "".join(chunks) + '"'


def render_runtime_module_sources(runtime: dict, source_root: Path) -> tuple[str, str]:
    """Render package.preload C registration from manifest-described Lua/C modules."""
    source_root = source_root.resolve()
    modules = []
    c_lines = [
        "/* AUTO-GENERATED FILE. Do not edit manually. */",
        '#include "network_modules.h"',
        '#include "lauxlib.h"',
        "",
    ]

    for entry in runtime.get("native_modules", []):
        symbol = entry["symbol"]
        c_lines.append(f"extern int {symbol}(lua_State *L);")
        modules.append((entry["name"], symbol))

    if runtime.get("native_modules"):
        c_lines.append("")

    for entry in runtime.get("lua_modules", []):
        path = (source_root / entry["file"]).resolve()
        try:
            path.relative_to(source_root)
        except ValueError:
            fail(f"Lua module path escapes source root: {entry['file']}")
        if not path.is_file():
            fail(f"Lua runtime module source not found: {path}")
        data = path.read_bytes()
        safe_name = re.sub(r"[^A-Za-z0-9_]", "_", entry["name"])
        symbol = f"selene_preload_{safe_name}"
        source_symbol = f"{symbol}_source"
        c_lines.append(f"static const char {source_symbol}[] =")
        for offset in range(0, len(data), 72):
            c_lines.append("    " + c_string_literal(data[offset:offset + 72]))
        c_lines.extend([
            ";",
            f"static int {symbol}(lua_State *L)",
            "{",
            f'    if (luaL_loadbuffer(L, {source_symbol}, sizeof({source_symbol}) - 1, {c_string_literal(entry["name"].encode("utf-8"))}) != 0)',
            "        return lua_error(L);",
            "    lua_call(L, 0, 1);",
            "    return 1;",
            "}",
            "",
        ])
        modules.append((entry["name"], symbol))

    c_lines.extend([
        "typedef struct SeleneRuntimePreload {",
        "    const char *name;",
        "    lua_CFunction loader;",
        "} SeleneRuntimePreload;",
        "",
        "static const SeleneRuntimePreload selene_runtime_preloads[] = {",
    ])
    for name, symbol in modules:
        c_lines.extend([
            "    {",
            f"        {c_string_literal(name.encode('utf-8'))},",
            f"        {symbol},",
            "    },",
        ])
    c_lines.extend([
        "};",
        "",
        "static void selene_set_preload(lua_State *L, const char *name, lua_CFunction loader)",
        "{",
        '    lua_getglobal(L, "package");',
        '    if (!lua_istable(L, -1)) { lua_pop(L, 1); return; }',
        '    lua_getfield(L, -1, "preload");',
        "    if (lua_istable(L, -1)) {",
        "        lua_pushcfunction(L, loader);",
        "        lua_setfield(L, -2, name);",
        "    }",
        "    lua_pop(L, 2);",
        "}",
        "",
        "int SeleneRegisterNetworkModules(lua_State *L)",
        "{",
        "    if (L == NULL) return 0;",
        "    for (size_t i = 0; i < sizeof(selene_runtime_preloads) / sizeof(selene_runtime_preloads[0]); ++i)",
        "        selene_set_preload(L, selene_runtime_preloads[i].name, selene_runtime_preloads[i].loader);",
        "    return 1;",
        "}",
        "",
    ])

    header = "\n".join([
        "/* AUTO-GENERATED FILE. Do not edit manually. */",
        "#ifndef SELENE_NETWORK_MODULES_H",
        "#define SELENE_NETWORK_MODULES_H",
        '#include "lua.h"',
        "int SeleneRegisterNetworkModules(lua_State *L);",
        "#endif",
        "",
    ])
    return header, "\n".join(c_lines)


def generate_runtime_modules(output_dir: Path, source_roots: dict[str, Path]) -> None:
    manifest = load_binding_manifest()
    for runtime in manifest.get("runtime_modules", []):
        runtime_id = runtime["id"]
        if runtime_id not in source_roots:
            fail(f"No source directory supplied for runtime module group '{runtime_id}'.")
        header, source = render_runtime_module_sources(runtime, source_roots[runtime_id])
        write_text(output_dir / runtime["output_header"], header)
        write_text(output_dir / runtime["output_source"], source)
        print(f"  {runtime_id}: {len(runtime['lua_modules'])} Lua modules, "
              f"{len(runtime['native_modules'])} native modules -> "
              f"{output_dir / runtime['output_source']}")


# ============================================================
# Main
# ============================================================

def run_parser_tests() -> None:
    """Run parser regression tests as part of every binding/build invocation."""
    suite = unittest.defaultTestLoader.discover(
        str(TOOLS_DIR / "tests"),
        pattern="test_*.py",
        top_level_dir=str(TOOLS_DIR),
    )
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    if not result.wasSuccessful():
        fail("Selene generic C parser regression tests failed.")


def main() -> None:

    print(
        "========================================"
    )

    print(
        " Selene Lua Binding Generator"
    )

    print(
        f" Version: {GENERATOR_VERSION}"
    )

    print(
        "========================================"
    )

    print()

    # Parser regression suite must pass before generating any bindings.
    run_parser_tests()

    # ========================================================
    # Validate source files
    # ========================================================

    if not RAYLIB_HEADER.exists():

        fail(
            "Raylib header not found:\n"
            f"  {RAYLIB_HEADER}"
        )

    if not RLPARSER_SOURCE.exists():

        fail(
            "Raylib rlparser source not found:\n"
            f"  {RLPARSER_SOURCE}"
        )

    # ========================================================
    # Prepare directories
    # ========================================================

    API_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    RAYLIB_API_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    SELENE_API_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    # Shared primitive typedefs must be generated before any module cdef.
    generate_ffi_types_module()

    # ========================================================
    # Detect Raylib version
    # ========================================================

    raylib_source = read_text(
        RAYLIB_HEADER
    )

    raylib_version = detect_raylib_version(
        raylib_source
    )

    # Selene's generated API and runtime are maintained against Raylib 5.6+
    # (the currently pinned submodule is 6.5-dev). Refuse to generate stale
    # or incompatible bindings from an older/unknown header set.
    version_match = re.fullmatch(r"(\d+)\.(\d+)(?:\.(\d+))?(?:[-+].*)?", raylib_version)
    if not version_match:
        fail(f"Unsupported or unknown Raylib version: {raylib_version}")
    raylib_version_tuple = tuple(int(part or 0) for part in version_match.groups())
    if raylib_version_tuple < (5, 6, 0):
        fail(
            f"Raylib 5.6 or newer is required; found {raylib_version}."
        )

    print(
        f"Raylib version: {raylib_version}"
    )

    print()

    # ========================================================
    # Build/load rlparser
    # ========================================================

    parser = ensure_rlparser()

    print(
        f"rlparser: {parser}"
    )

    print()

    # ========================================================
    # Raylib
    # ========================================================

    (
        raylib_version,
        _,
        raylib_data
    ) = generate_raylib(
        parser
    )

    print()

    # Parse Box2D and Box3D with the generic parser and emit their
    # ABI-checked LuaJIT FFI modules. Platform connectors remain Core-private.
    print("Manifest C API bindings:")
    generate_manifest_ast_inventory()
    validate_generated_library_modules()
    # Embed Raylib, shared FFI types, Box2D, and Box3D modules.
    generate_raylib_multi_header(raylib_version)

    print()

    # ========================================================
    print()

    # Selene
    # ========================================================

    # core.h is the only Core binding generator input.
    generate_core_lua_binding(parser)

    generate_selene_header(
        raylib_version
    )

    print()

    # ========================================================
    # JSON
    # ========================================================

    print(
        "JSON:"
    )

    print(
        f"  Raylib:    {RAYLIB_JSON}"
    )

    print()

    # ========================================================
    # Final summary
    # ========================================================

    raylib_functions = len(
        raylib_data.get(
            "functions",
            []
        )
    )

    raylib_color_defines = sum(
        1
        for define in extract_source_defines(
            raylib_source
        )
        if define.get("type") == "COLOR"
    )

    print(
        "========================================"
    )

    print(
        " Generation complete."
    )

    print(
        f" Generator version: {GENERATOR_VERSION}"
    )

    print(
        f" Raylib version:    {raylib_version}"
    )

    print(
        f" Raylib functions:  {raylib_functions}"
    )

    print(
        f" Raylib colors:     {raylib_color_defines}"
    )

    print(
        "========================================"
    )


# ============================================================
# Entry point
# ============================================================

if __name__ == "__main__":

    try:
        cli = argparse.ArgumentParser(description="Generate Selene Lua bindings and runtime module registries.")
        cli.add_argument("--network-only", action="store_true",
                         help="Generate manifest-declared network preload sources only.")
        cli.add_argument("--network-luasocket-src", type=Path,
                         help="LuaSocket src directory containing pure-Lua modules.")
        cli.add_argument("--network-output-dir", type=Path,
                         help="Output directory for generated network_modules.h/.c.")
        args = cli.parse_args()

        if args.network_only:
            if args.network_luasocket_src is None or args.network_output_dir is None:
                cli.error("--network-only requires --network-luasocket-src and --network-output-dir")
            generate_runtime_modules(args.network_output_dir, {"network": args.network_luasocket_src})
        elif args.network_luasocket_src is not None or args.network_output_dir is not None:
            if args.network_luasocket_src is None or args.network_output_dir is None:
                cli.error("--network-luasocket-src and --network-output-dir must be provided together")
            main()
            generate_runtime_modules(args.network_output_dir, {"network": args.network_luasocket_src})
        else:
            main()

    except KeyboardInterrupt:

        print(
            "\nGeneration cancelled.",
            file=sys.stderr
        )

        sys.exit(130)

    except Exception as exc:

        print(
            "\nERROR:",
            file=sys.stderr
        )

        print(
            str(exc),
            file=sys.stderr
        )

        sys.exit(1)
