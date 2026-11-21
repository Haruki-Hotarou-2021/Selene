# Selene 0.0.9

Atualização focada na API Lua: o sistema `safe_once` foi removido e as
tabelas `selene`, `sel` e `rl` agora podem ser configuradas como somente
leitura em runtime. As tabelas dos bindings (`raylib`, `raymath`, `rlgl`,
`rcamera` e `raymob`) continuam sempre somente leitura.

## O que mudou

### Remoção do `safe_once`

- O módulo `selene/safe_once.lua` foi **removido**.
- `InitWindow`, `CloseWindow`, `SetConfigFlags`, `InitAudioDevice` e
  `CloseAudioDevice` voltaram a ser as funções **originais da raylib**,
  sem wrappers, sem estado global e sem retorno especial de "já existia".
- Chamadas repetidas de inicialização agora seguem o comportamento da
  própria raylib; o jogo é responsável por chamar `InitWindow` uma única
  vez e `CloseWindow` ao terminar.
- As telas internas (erro e No Game) continuam reutilizando a janela
  existente quando `IsWindowReady()` é verdadeiro.

### Hot reload compatível com a remoção

Sem o `safe_once`, `InitWindow` realmente reinicializa a plataforma. Como
isso não é seguro no Android com uma janela/EGL já criados:

- se ainda **não** existe janela, o estado Lua é recriado no mesmo
  processo (como antes);
- se já existe janela, o aplicativo é reiniciado automaticamente pelo
  `AlarmManager` (`RaymobRestartApp`), garantindo uma janela nova e
  consistente;
- `WindowShouldClose()` continua encerrando o loop do jogo quando um
  arquivo `.lua` muda, e `CloseWindow()` continua sendo no-op durante a
  recarga pendente.

### Read-only configurável para `selene`, `sel` e `rl`

Novas funções no bootstrap:

```lua
selene.set_readonly(spec)
selene.get_readonly()
```

Exemplos:

```lua
selene.set_readonly(true)                        -- todas read-only
selene.set_readonly(false)                       -- todas graváveis (padrão)
selene.set_readonly({ all = true })              -- todas read-only
selene.set_readonly({ rl = true })               -- só `rl` read-only
selene.set_readonly({ all = true, sel = false }) -- todas, menos `sel`
```

Regras:

- `true`/`false` valem para as três tabelas.
- Em uma tabela, `all` define o valor base; nomes não listados ficam
  graváveis (configuração completa).
- Chaves aceitas: `selene`, `sel`, `rl` e `all`. Qualquer outra chave (ou
  valor que não seja boolean) gera erro com `level 2`.
- `get_readonly()` devolve uma cópia:
  `{ selene = false, sel = false, rl = false }`.
- Uma escrita via alias (`sel`, `rl`) só é aceita quando o alias **e** a
  tabela canônica `selene` estão graváveis; o valor é gravado diretamente
  em `selene`.
- `selene` é a tabela canônica. Por limitação do Lua 5.1/LuaJIT,
  `__newindex` só dispara para chaves inexistentes; para proteção total
  (inclusive sobrescrever chaves existentes) use os aliases, que são
  proxies e bloqueiam qualquer escrita.
- `pairs()` em um alias retorna vazio (LuaJIT sem `__pairs`); itere
  `pairs(selene)`.

### Documentação

- README atualizado com a nova API de read-only, os três nomes
  (`selene`, `sel`, `rl`) e o novo comportamento do hot reload.
- A lista de módulos embutidos não inclui mais `selene.safe_once`.

## Versão

- `app.version_name`: **0.0.9**
- `app.version_code`: **5**
- Pacote: `io.raylib.raymob.selene`
- Build: Debug, ABIs `armeabi-v7a`, `arm64-v8a`, `x86`, `x86_64` e
  universal.

## Instalação

Cada APK é independente. Instale o universal quando não souber a ABI do
dispositivo; nos demais casos, prefira o APK da ABI correta para ocupar
menos espaço.

```bash
adb install -r app-universal-debug.apk
```

## Observações

- Os jogos continuam sem FFI: toda a API passa pelos bindings gerados.
- As tabelas `raylib`, `raymath`, `rlgl`, `rcamera` e `raymob` continuam
  sempre somente leitura.
- O read-only é uma proteção de runtime em Lua; `rawset` continua sendo
  uma escotilha de escape consciente.
