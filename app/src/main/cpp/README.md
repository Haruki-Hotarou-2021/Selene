# Fix 1.3.18 — init sem FFI + raymob SAF no gerador

## init.lua
- require raylib / raymob / extras
- unifica em selene / rl / require("selene")
- dofile("main.lua"); se falhar → WaitOpenFolder → dofile de novo
- **sem FFI**

## Gerador
Corrige o cdef do raymob (sem redefinir tipos do Raylib) e garante
WaitOpenFolder no binding.

## Instalar
```bash
cp cpp/deps/api/selene/init.lua app/src/main/cpp/deps/api/selene/
cp cpp/generate_lua_bindings.py app/src/main/cpp/
cp java/SafFolder.java app/src/main/java/com/raylib/raymob/  # se houver

python3 app/src/main/cpp/generate_lua_bindings.py   # Version: 1.3.18
rm -rf app/.cxx app/build
./gradlew assembleDebug
```
