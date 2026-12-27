#!/usr/bin/env python3
"""Embed LuaSocket's pure-Lua modules as package.preload loaders."""

from pathlib import Path
import sys

MODULES = {
    "socket": "socket.lua",
    "mime": "mime.lua",
    "ltn12": "ltn12.lua",
    "socket.http": "http.lua",
    "socket.url": "url.lua",
    "socket.tp": "tp.lua",
    "socket.ftp": "ftp.lua",
    "socket.headers": "headers.lua",
    "socket.smtp": "smtp.lua",
}


def c_string(data: bytes) -> str:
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


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit("usage: embed_network_modules.py <luasocket-src> <output-header>")

    source = Path(sys.argv[1])
    output = Path(sys.argv[2])
    lines = [
        "#ifndef SELENE_NETWORK_LUA_MODULES_H",
        "#define SELENE_NETWORK_LUA_MODULES_H",
        '#include "lua.h"',
        '#include "lauxlib.h"',
        "",
    ]

    for module, filename in MODULES.items():
        data = (source / filename).read_bytes()
        symbol = "selene_open_" + module.replace(".", "_")
        lines.append(f"static const char {symbol}_source[] =")
        for offset in range(0, len(data), 72):
            lines.append(c_string(data[offset:offset + 72]))
        lines.append(";")
        lines.extend([
            f"static int {symbol}(lua_State *L)",
            "{",
            f"    if (luaL_loadbuffer(L, {symbol}_source, sizeof({symbol}_source) - 1, {c_string(module.encode())}) != 0)",
            "        return lua_error(L);",
            "    lua_call(L, 0, 1);",
            "    return 1;",
            "}",
            "",
        ])

    lines.append("#endif")
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
