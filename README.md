# Selene

Selene é um runtime de aplicações gráficas multiplataforma escrito em C, com
scripts em LuaJIT e renderização via [raylib](https://www.raylib.com/).
No Android, a camada nativa de sistema é fornecida pelo
[raymob](https://github.com/Bigfoot71/raymob); no desktop, o mesmo núcleo roda
diretamente sobre raylib.

## Alvos

| Plataforma | Status | Camada de sistema |
| --- | --- | --- |
| Android | funcional | raymob + Java |
| Windows | planejado | raylib |
| Linux | planejado | raylib |

## Stack

- **raylib** — janela, entrada, áudio, gráficos 2D/3D
- **LuaJIT** — runtime e API de script do aplicativo
- **raymob** — ciclo de vida, VFS, sensores, teclado virtual e SAF no Android
- **PhysicsFS** — sistema de arquivos virtual multiplataforma
- **Java** — ponte Android (`NativeLoader`, `DisplayManager`, `SoftKeyboard`, `SafFolder`)

## Estrutura do projeto

```
app/src/main/
├── cpp/
│   ├── main.c                     # entrada nativa e runtime Lua/Selene
│   ├── CMakeLists.txt             # build Android (raylib + raymob + LuaJIT + PhysicsFS)
│   ├── generate_lua_bindings.py   # gerador dos bindings Lua
│   └── deps/
│       ├── api/                   # bindings gerados (raylib, raymob, selene)
│       ├── luajit/
│       ├── physfs/
│       ├── raylib/
│       └── raymob/
├── java/com/raylib/raymob/        # ponte Java do Android
└── res/                           # ícones, manifest e strings
build.py                           # gera bindings + build Android
```

## Android

Requisitos: SDK API 34 e NDK compatível com CMake 3.30.3.

```bash
python3 build.py                     # APK debug
python3 build.py --variant release   # APK release (assinado)
python3 build.py --clean-native      # também apaga app/.cxx (rebuild nativo completo)
```

O script remove `build/` e `app/build/`, regenera os bindings e executa o
Gradle. O cache nativo `app/.cxx/` é preservado por padrão para builds
incrementais; use `--clean-native` para apagá-lo. A saída inclui um APK por ABI
e um APK universal:

```
app/build/outputs/apk/release/app-armeabi-v7a-release.apk
app/build/outputs/apk/release/app-arm64-v8a-release.apk
app/build/outputs/apk/release/app-x86-release.apk
app/build/outputs/apk/release/app-x86_64-release.apk
app/build/outputs/apk/release/app-universal-release.apk
```

Os APKs de release são **assinados** com a chave em `keystore.properties`
(gitignored). Sem esse arquivo, o build cai na assinatura de debug para que o
APK continue instalável localmente.

### Release

```bash
./release.sh patch    # 0.0.14 -> 0.0.15, build, verifica assinatura, tag, push, Telegram
./release.sh minor
./release.sh major
./release.sh --dry-run patch   # mostra o plano sem alterar nada
```

O fluxo é: preflight → bump de versão → build + verificação de assinatura →
commit → tag → push → envio ao Telegram.

### Tamanho do APK

Os APKs por ABI de release ficam **bem abaixo de 5 MB** (medidos após um build
limpo e minificado):

| APK | Tamanho aproximado |
| --- | --- |
| `app-armeabi-v7a-release.apk` | ~1,1 MB |
| `app-arm64-v8a-release.apk` | ~1,2 MB |
| `app-x86-release.apk` | ~1,3 MB |
| `app-x86_64-release.apk` | ~1,2 MB |
| `app-universal-release.apk` | ~4,6 MB (quatro ABIs) |

Isso vem de:

- uma APK por ABI (o `libselene.so` só é incluído uma vez em cada uma);
- `packaging { jniLibs { useLegacyPackaging = true } }` em `app/build.gradle`,
  que comprime as bibliotecas nativas dentro do APK (o Android as extrai na
  instalação, então o APK fica menor e o app instalado um pouco maior);
- nenhum asset binário grande — o jogo embutido é apenas Lua.

Valide o tamanho sempre a partir de um `python3 build.py` limpo. Um
`./gradlew assembleDebug` incremental pode produzir APKs inflados por
preenchimento de página do `zipalign`.

## Jogo embutido

`app/src/main/assets/main.lua` contém **Test Chamber 01**, um jogo 3D em
primeira pessoa no estilo *Portal*, escrito em Lua puro sobre a API unificada
(`selene`), sem usar FFI. O APK abre direto nesse jogo, sem precisar de pasta
externa.

Objetivo da câmara: atravessar o abismo com dois portais, levar o cubo até o
botão vermelho e passar pela porta de saída.

Controles:

| Ação | Desktop | Android |
| --- | --- | --- |
| Mover | `WASD` | direcional virtual (esquerda) |
| Olhar | mouse | arrastar na metade direita |
| Portal azul | botão esquerdo | botão `BLUE` |
| Portal laranja | botão direito | botão `ORNG` |
| Pegar/soltar cubo | `E` | botão `CUBE` |
| Pular | `Espaço` | botão `JUMP` |
| Reiniciar | `R` | tocar após vencer |

Os portais só podem ser criados nos painéis claros das paredes. O teleporte
funciona ao caminhar para dentro de um portal e preserva a direção da câmera.

Se `assets/main.lua` for removido, o bootstrap (`deps/api/selene/init.lua`)
volta a abrir o seletor SAF para carregar um `main.lua` de qualquer pasta.

## VFS e armazenamento

O jogo pode ler arquivos de **todos** os armazenamentos do VFS. Leituras sem
protocolo usam esta ordem:

1. **raiz do jogo** — armazenamento e pasta onde o `main.lua` foi encontrado
2. `internal:` — armazenamento privado do app (gravável)
3. `external:` — `Android/data/<pacote>/files` (gravável)
4. `user:` — storage opcional configurado pela aplicação
5. `assets:` — arquivos embutidos no APK (somente leitura)
6. mounts SAF selecionados pelo usuário

A raiz do jogo é configurada automaticamente quando o bootstrap carrega o
`main.lua`: se ele está em `jogos/meujogo/main.lua`, então `jogos/meujogo` vira
a raiz e `require("lib.util")` procura primeiro
`jogos/meujogo/lib/util.lua` naquele armazenamento. Se o arquivo não existir
ali, a busca continua automaticamente nos demais armazenamentos (inclusive nos
mounts SAF), sem precisar de caminho explícito.

Caminhos explícitos ignoram a busca automática e usam exatamente o protocolo ou
alias indicado:

```lua
require("internal:lib.util")        -- internal/lib/util.lua
dofile("assets:dados/init.lua")     -- assets/dados/init.lua
loadfile("MinhaPasta:fases/fase1.lua")
io.open("external:save.dat", "w")
```

`require`, `dofile`, `loadfile`, `io.open`, `io.lines`, `os.remove` e
`os.rename` usam o mesmo resolvedor.

### Isolamento da API

Código do jogo (`main.lua` e arquivos carregados por ele) **não** pode ler a
pasta da API: caminhos que começam com `api/`, `deps/api/`, `selene/` ou
`selene.` são recusados com `[Access Denied]`. O bootstrap
(`deps/api/selene/init.lua`) roda em contexto interno e mantém acesso total.

Escritas sem protocolo vão para a raiz do jogo. Em Android, quando a raiz é
`assets:` (somente leitura), as escritas são redirecionadas para `internal:`.

Quando nenhum `main.lua` é encontrado, o runtime mostra a tela **No Game**
(`selene/no_game.lua`), que oferece o seletor de pasta SAF, uma nova busca e a
opção de sair. A escolha é persistida e restaurada nas próximas execuções.

Erros reais do jogo (sintaxe, acesso negado ou erro em tempo de execução) **não**
abrem o seletor nem a tela No Game: eles são exibidos na tela de erro em Lua.

## Bindings Lua

Os bindings são gerados a partir dos cabeçalhos C e podem ser recriados a
qualquer momento:

```bash
python3 app/src/main/cpp/generate_lua_bindings.py
```

Saídas em `app/src/main/cpp/deps/api/`:

- `raylib/` — `raylib`, `raymath`, `rlgl`, `rcamera`
- `raymob/` — `raymob`
- `selene/` — módulos Lua embutidos do runtime (`selene`, `selene.game`,
  `selene.ui`, `selene.hot_reload`, `selene.no_game`, `selene.error_screen`)

O gerador (versão 1.4.0) valida que **toda** função declarada nos cabeçalhos
tenha um campo explícito na tabela Lua (`rawset`), com conversão automática de
tipos e sem fallback para `ffi.C`.

## API Lua

O runtime unifica `raylib`, `raymath`, `rlgl`, `rcamera` e `raymob` em uma
única tabela `selene`. Ela fica disponível por três nomes:

```lua
local selene = require("selene")  -- módulo unificado (tabela canônica)
local sel = require("sel")        -- alias curto
local rl = require("rl")          -- alias histórico (compatibilidade)
```

`sel` e `rl` são proxies de `selene`: leem os mesmos campos e gravam
diretamente na tabela canônica. `selene`, `sel` e `rl` são **graváveis por
padrão**; veja abaixo como ativar o modo somente leitura.

Todas as funções e constantes unificadas também são expostas como **globais**
(`InitWindow`, `DrawText`, `Vector3`, `GREEN`, ...). Globais já existentes
(`print`, `math`, ...) nunca são sobrescritos; em caso de nome duplicado entre
módulos, vence o primeiro na ordem `raylib` → `raymath` → `rlgl` → `rcamera`
→ `raymob`.

```lua
InitWindow(800, 450, "Selene")   -- global, sem require
SetTargetFPS(60)

while not WindowShouldClose() do
    BeginDrawing()
    ClearBackground(RAYWHITE)
    DrawText("Olá, Selene!", 20, 20, 20, DARKGRAY)
    EndDrawing()
end

CloseWindow()
```

### Tabelas somente leitura

As tabelas de módulo (`raylib`, `raymath`, `rlgl`, `rcamera` e `raymob`) são
**sempre somente leitura**: atribuir um campo novo gera erro
(`... table is readonly`). Use `rawset` apenas dentro dos bindings gerados.

As tabelas `selene`, `sel` e `rl` são graváveis por padrão e podem ser
protegidas em runtime:

```lua
selene.set_readonly(true)                          -- todas read-only
selene.set_readonly(false)                         -- todas graváveis (padrão)
selene.set_readonly({ all = true })                -- todas read-only
selene.set_readonly({ rl = true })                 -- só `rl` read-only
selene.set_readonly({ all = true, sel = false })   -- todas, menos `sel`

local cfg = selene.get_readonly()
-- { selene = false, sel = false, rl = true }
```

Em uma tabela, `all` define o valor base e os nomes não listados ficam
graváveis. Com read-only ativo, uma escrita em `selene` que crie uma chave
nova gera erro; para proteção total (inclusive sobrescrever chaves
existentes) use os aliases `sel` e `rl`, que são proxies e bloqueiam
qualquer escrita. Observação de Lua 5.1/LuaJIT: `pairs()` em um alias
retorna vazio (não há `__pairs`); use `pairs(selene)` para iterar.

### Conversão automática Lua ↔ C

O gerador emite cada função como um campo real da tabela, com conversão
automática — os jogos **não precisam de FFI** (`require("ffi")` é proibido no
código do jogo).

| Lua | C |
| --- | --- |
| `{x=1, y=2, z=3}` ou `{1, 2, 3}` | `Vector3` (por valor) |
| tabela de tabelas | `Vector3 *` / arrays de structs |
| `{r=255, g=0, b=0, a=255}` | `Color` |
| tabela simples | ponteiro de escrita (`int *`, `float *`, ...) |
| `"texto"` / string binária | `const char *`, `unsigned char *`, `void *` |
| `function(...)` | callbacks C (`AudioCallback`, `TraceLogCallback`, ...) |
| tabela de strings | `char **` |
| retorno `char *` | string Lua (memória liberada automaticamente) |
| retorno `char **` | tabela de strings |
| retorno 64-bit | número Lua |

Structs de retorno continuam como `cdata` (com metatabela, então
`v.x`, `v.y`, ... funcionam). Parâmetros de ponteiro não constantes são
escritos de volta na tabela passada:

```lua
-- struct por valor
local p = Vector3Add({1, 2, 3}, {4, 5, 6})       -- p.z == 9

-- ponteiro de escrita de volta
local size = {0}
local cp = GetCodepoint("hello", size)            -- size[1] == 5

-- array de structs
DrawLineStrip({{x=1,y=2}, {x=3,y=4}}, 2, {r=10,g=20,b=30,a=40})

-- varargs com cast automático (%d, %s, %.2f)
local txt = TextFormat("%d itens: %.1f", 3, 12.5)

-- callback
SetAudioStreamCallback(stream, function(buffer, frames)
    -- ...
end)
```

O bootstrap embutido (`selene/init.lua`) carrega os bindings, monta a tabela
unificada, instala os globais e executa `main.lua` pelo VFS. Se o arquivo não
for encontrado no Android, a tela No Game é exibida.

### Telas e utilitários do runtime

Todas as telas internas são **responsivas**: o layout é desenhado em uma
referência de 960×540 e escalado para qualquer tamanho de tela (celular em
retrato/paisagem, tablet, desktop).

- `selene/ui.lua` — kit compartilhado de UI (paleta, escala, fundo, painéis,
  botões, quebra de texto, ponteiro/toque e barra de rolagem). É a base das
  telas internas.
- `selene/error_screen.lua` — **mini terminal** de erro em Lua, no estilo
  TIC-80: barra de título, log com numeração de linhas, rolagem por arraste ou
  roda do mouse, cursor piscando e os comandos sempre visíveis
  `> copiar erro` (clipboard) e `> reiniciar` (reinicia o aplicativo). É
  chamada pelo C quando `main.lua` falha.
- `selene/no_game.lua` — tela **No Game** no estilo LÖVE, com botões
  responsivos para selecionar a pasta do jogo, tentar novamente e sair.
- `selene/hot_reload.lua` — hot reload de arquivos `.lua` (veja abaixo).

```lua
local rl = require("selene")

rl.InitWindow(1280, 720, "Meu Jogo")
```

### Hot reload

O runtime registra cada arquivo `.lua` carregado com sucesso (armazenamento,
alias SAF e caminho relativo) e verifica o *stamp* (mtime + tamanho) cerca de
uma vez por segundo. Quando algo muda:

1. `WindowShouldClose()` passa a retornar `true`, encerrando o loop do jogo;
2. `CloseWindow()` vira no-op enquanto a recarga está pendente;
3. quando já existe uma janela, o aplicativo é reiniciado pelo
   `AlarmManager` (o `InitWindow` da raylib inicializa a plataforma de
   verdade e não pode ser chamado duas vezes com segurança); quando ainda
   não há janela, o estado Lua é recriado no mesmo processo.

Os wrappers são instalados automaticamente em `raylib` e `selene` pelo
bootstrap, então o jogo não precisa fazer nada. A API opcional fica em
`selene.hot_reload`:

```lua
local hot = require("selene.hot_reload")

hot.set_enabled(false)   -- desliga a verificação
hot.reload()             -- força uma recarga no próximo frame
hot.files()              -- lista os arquivos monitorados
```

Arquivos internos da API (`selene/`, `api/`, `deps/api/`) não são monitorados.


## Identidade do aplicativo

Definida em `gradle.properties`:

```properties
projectName=Selene
app.name=Selene
app.native_library_name=selene
app.application_id=io.raylib.raymob.selene
```

## Licença

MIT — veja [LICENSE](LICENSE).
