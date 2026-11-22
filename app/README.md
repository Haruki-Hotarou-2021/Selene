# Selene — notas do módulo Android

> Documento histórico. Para instalação, build, API e uso, consulte o
> [README principal](../README.md).

## Nota histórica: correção do seletor SAF + init.lua (1.3.9)

Esta nota registra a correção que originou a versão 1.3.9 do gerador. O
gerador atual está na versão **1.4.0** e já incorpora todas essas mudanças.

### Causa

1. `SafFolder.openPicker()` era chamado da **thread nativa** via JNI. No
   Android o seletor só aparece de forma confiável na **UI thread**.
2. Se `WaitOpenFolder` falhasse, o `init.lua` engolia o erro e só mostrava
   "main.lua not found".

### Correções (já aplicadas)

- `openPicker()` → `activity.runOnUiThread(...)`
- `takePersistablePermission` no `onActivityResult`
- `init.lua` reporta falha do seletor
- Gerador 1.4.0: APIs SAF com `rawset`

### Build

Não é mais necessário copiar arquivos manualmente. A partir da raiz do
projeto:

```bash
python3 build.py --variant release
```

Os bindings são regenerados automaticamente e os APKs de release são assinados.
