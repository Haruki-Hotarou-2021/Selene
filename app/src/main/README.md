# Fix selene bootstrap + SAF

## init.lua (ordem obrigatória)
1. Carrega raylib, raymob, raymath, rlgl, rcamera
2. Une tudo na tabela `selene` (lookup unificado)
3. `_G.selene = selene` e `_G.rl = selene`
4. `package.loaded["selene"] = selene` → `require("selene")`
5. Globais sem prefixo via `__index` de `_G`
6. `dofile("main.lua")`; se falhar → seletor SAF → `dofile` de novo

## Uso no jogo
```lua
local selene = require("selene")
-- ou
rl.InitWindow(800, 450, "jogo")
-- ou
InitWindow(800, 450, "jogo")
```

## Instalar
```bash
cp java/SafFolder.java          app/src/main/java/com/raylib/raymob/
cp cpp/deps/api/selene/init.lua app/src/main/cpp/deps/api/selene/
cp cpp/generate_lua_bindings.py app/src/main/cpp/   # 1.3.10

python3 app/src/main/cpp/generate_lua_bindings.py
rm -rf app/.cxx app/build
./gradlew assembleDebug
```
