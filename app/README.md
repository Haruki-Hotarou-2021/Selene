# Fix SAF picker + init.lua (1.3.9)

## Causa
1. `SafFolder.openPicker()` era chamado da **thread nativa** via JNI.
   No Android o seletor so aparece de forma confiavel na **UI thread**.
2. Se WaitOpenFolder falhasse, o init engolia o erro e so mostrava "main.lua not found".

## Correções
- `openPicker()` → `activity.runOnUiThread(...)`
- `takePersistablePermission` no `onActivityResult`
- `init.lua` reporta falha do seletor
- Gerador 1.3.9: SAF APIs com `rawset`

## Instalar
```bash
cp java/SafFolder.java app/src/main/java/com/raylib/raymob/
cp cpp/deps/api/selene/init.lua app/src/main/cpp/deps/api/selene/
cp cpp/generate_lua_bindings.py app/src/main/cpp/

python3 app/src/main/cpp/generate_lua_bindings.py   # Version: 1.3.9
rm -rf app/.cxx app/build
./gradlew assembleDebug
```

Coloque `main.lua` na pasta que voce selecionar no seletor (sem assets).
