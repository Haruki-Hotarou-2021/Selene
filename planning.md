# Planejamento — próximas alterações do Selene

> **Status:** documento de planejamento. Nenhuma alteração de código foi executada.
> **Data:** 2026-11-21
> **Foco definido pelo usuário:** (1) integrar física Box2D/Box3D; (2) estabilizar build e release.

---

## 1. Objetivo e estratégia geral

Transformar o Selene de um runtime Android funcional, mas com release frágil e dependências de física
apenas "vendidas" no repositório, em um projeto com:

1. **Release confiável e seguro** — token fora do código, tag criada só depois de build e APKs
   verificados, artefatos assinados, árvore limpa após builds.
2. **Física utilizável pela API Lua** — começando por um núcleo 2D estável (Box2D), evoluindo para
   cobertura ampla e, depois, Box3D.
3. **Documentação coerente com o código** — README/root e READMEs antigos sem versões obsoletas,
   `deps` e limitações reais descritos.

Princípios que orientam o plano:

- **Commits pequenos e reversíveis**, um assunto por commit (higiene ≠ release ≠ física).
- **Nenhuma quebra de compatibilidade** com jogos Lua existentes: novos nomes são `b2*`/`b3*` e
  novas chaves em `selene`, sem sobrescrever globais já existentes.
- **Não regredir o gerador atual**: raylib/raymob/selene continuam gerando idênticamente antes de
  qualquer generalização.
- **Validar antes de publicar**: build + APKs + assinatura vêm antes de commit/tag/push/Telegram.

---

## 2. Diagnóstico do estado atual

### 2.1 Física (Box2D / Box3D)

- `app/src/main/cpp/deps/box2d` e `deps/box3d` são **gitlinks (mode 160000)** fixados em:
  - `box2d` → `2b14ae3feebce864131e24799e3c1c5484b431bc` (`https://github.com/erincatto/box2d.git`)
  - `box3d` → `be8c7318901dbb14b9fbb26fe0a7a48850f53b0e` (`https://github.com/erincatto/box3d.git`)
- **Não existe `.gitmodules`**. Um clone fresco tende a criar diretórios vazios nesses caminhos —
  hoje os fontes só existem porque as cópias locais possuem `.git` próprio. **Bloqueante** para qualquer
  integração.
- Nenhuma referência a `box2d`/`box3d` em `CMakeLists.txt`, `main.c`, gerador ou README.
- Tamanho da API: ~510 declarações `B2_API` e ~624 `B3_API` nos cabeçalhos públicos. Binding
  completo de uma vez é arriscado (see §5.2).

### 2.2 Gerador de bindings (`generate_lua_bindings.py`, v1.4.0)

- É especializado em raylib/raymob: `validate_raylib_function_count()`, validação de `Color`,
  `build_raymob_types()`, injeção de SAF, `is_primary=True` com checagens raylib-only.
- `rlparser` espera estilo raylib (uma linha por declaração); os cabeçalhos Box usam:
  - 48 (2D) / 38 (3D) funções com assinatura multilinha;
  - 95 / 118 `typedef struct` com `{` na linha seguinte (inclui todos os IDs opacos por valor);
  - 8 / 13 enums nomeados com `{` na linha seguinte;
  - 18 / 23 callbacks no formato `typedef ret Name(...)`, não `typedef ret (*Name)(...)`;
  - unions/bitfields (principalmente 3D), arrays dimensionados por macro e `static const` IDs nulos.
- Ponto positivo: `generate_raylib_multi_header()` (linhas 5881-5889) incorpora **todo `*.lua`** de
  `deps/api/raylib/` em `package.preload`. Isso permite um MVP sem alterar o gerador.

### 2.3 Runtime Lua (`main.c`, `init.lua`)

- Não há `luaopen_*`: módulos viram chunks em `package.preload` via
  `RegisterRaylibEmbeddedModules()` (`raylib-lua.h:11933`) e `RegisterEmbeddedModule()`
  (`main.c:2529-2545`, usado para `raymob` em `2547-2571`).
- Módulos `selene.*` são privados: `IsSeleneSubmodule()` (`main.c:1620-1635`) bloqueia
  `require("selene.box2d")` vindo do jogo. Use nomes públicos `box2d`/`box3d`.
- `init.lua:47-83` unifica módulos com precedência "primeiro vence"; globais só são criados se
  `rawget(_G, key) == nil` (`254-260`).
- `ffi.C` resolve símbolos via `dlopen(NULL, RTLD_GLOBAL)` (`main.c:5102`) +
  `--export-dynamic` (`CMakeLists.txt:510-514`). O build de release usa `-fvisibility=hidden`
  (`430-441`), então as libs estáticas Box precisam de visibilidade padrão.
- Crash nativo (SIGSEGV/SIGABRT em física) → handler → `longjmp` → **só log**, sem tela de erro Lua.
  Wrappers devem validar IDs e lançar erro Lua, não deixar o C falhar.

### 2.4 Build e release

| Sev. | Achado | Evidência |
|---|---|---|
| **Crítica** | Token do Telegram hardcoded e no histórico desde `f95c469` | `send_to_telegram.sh:11` |
| **Crítica** | 650 arquivos de cache `.cxx` versionados; 256 novos em `RelWithDebInfo` não versionados nem ignorados | `git ls-files app/.cxx \| wc -l`; `git check-ignore` falha |
| **Alta** | `release.sh` commita, faz push e cria tag **antes** de buildar | `release.sh:103-110` |
| **Alta** | Tags `v0.0.11`/`v0.0.12` jamais existiram: mensagens de commit com ANSI escapado viraram refname inválido | `git log --oneline -10`; `git check-ref-format` |
| **Alta** | Nenhum `signingConfig`: `assembleRelease` gera APK não assinado que é enviado ao Telegram | `app/build.gradle` (0 ocorrências de `signingConfig`) |
| **Média** | `((x++))` sob `set -e` quebra bumps `minor`/`major` a partir de 0 | `release.sh:39-44` |
| **Média** | `python3 build.py releas` silenciosamente vira debug; `.cxx` apagado a cada build | `build.py:28,48` |
| **Média** | `AndroidManifest.xml:9-13` usa `android:required` em `<uses-permission>` (inválido); flags `requirements.*` não funcionam | manifesto empacotado mantém o atributo |
| **Média** | `preBuild.doLast` / `buildFinished` reescrevem fontes versionados in-place | `app/build.gradle:93-130` |
| **Baixa** | Documentação obsoleta: `app/README.md` diz 1.3.9; README root omite box2d/box3d e PhysicsFS; tabela desktop contradiz `FATAL_ERROR` do CMake | `app/README.md:15,21`; `README.md:17-22,32-37,13-15` |

`release.sh` está **não versionado** (`?? release.sh`) — o fluxo de release não tem histórico nem
revisão.

---

## 3. Plano de execução por fases

### Fase 0 — Bloqueantes de segurança e higiene (fazer primeiro)

| # | Ação | Arquivos | Como validar |
|---|---|---|---|
| 0.1 | **Rotacionar o token do Telegram fora do repositório** (revogar o atual no BotFather; apenas removê-lo do arquivo não basta, pois ele está no histórico). | externo + `send_to_telegram.sh` | Novo token funciona; antigo rejeitado |
| 0.2 | Trocar literais por env vars obrigatórias: `: "${TELEGRAM_BOT_TOKEN:?}"`, `: "${TELEGRAM_CHAT_ID:?}"`; usar `--form-string "caption=..."` (evita curl interpretar `;`/`=`/`@`) e validar `jq -e '.ok'` na resposta (Telegram responde HTTP 200 com `ok:false`). | `send_to_telegram.sh:11-26` | Envio de teste com token inválido falha explicitamente |
| 0.3 | Adicionar `.cxx/` ao `.gitignore` e `git rm -r --cached --quiet app/.cxx` em commit separado. **Não apaga arquivos do disco.** | `.gitignore`, índice git | `git status` limpo após `python3 build.py`; `git check-ignore -v` confirma |
| 0.4 | Versionar `release.sh` **depois** das correções da Fase 1 (ou agora, se a correção for no mesmo commit). | `release.sh` | `git log -- release.sh` existe |

> Não planejado: reescrita de histórico para purgar token/blobs (force-push + invalidação de tags).
> Risco alto, benefício baixo depois da rotação. Reavaliar apenas se o repositório for público.

### Fase 1 — Release confiável

**1.1 `release.sh` — nova ordem do `main()`**

```
preflight → bump → build + verificação → commit → tag → push (commit + tag) → Telegram
```

- Preflight: árvore limpa; branch == `main`; `git fetch` e fast-forward; tag `v$NOVA_VER` inexistente;
  versão casa com `^[0-9]+\.[0-9]+\.[0-9]+$`.
- Eliminar captura `new_version=$(bump_version ...)`: usar variável global `NEW_VERSION` e funções
  com saída apenas em stderr; nunca `echo -e` em caminho capturado (causa das tags ANSI).
- Substituir `((major++))` / `((minor++))` / `((patch++))` por `x=$((x + 1))`.
- `local current_version; current_version=$(get_version)` (evita `local` mascarar falha).
- Derivar branch com `git rev-parse --abbrev-ref HEAD`, validar `main`, `git push -u origin "$branch"`.
- Adicionar `--dry-run` (imprime versão, comandos e APKs esperados sem alterar nada).
- Verificar pós-build: exatamente 5 APKs, `apksigner verify --print-certs`, tamanhos razoáveis;
  falhar antes de commitar se algo faltar.
- Telegram: filtrar/limitar explicitamente quais APKs enviar e conferir `ok:true`.

**1.2 `build.py`**

- `argparse`: `--variant {debug,release}`, `--skip-generate`, `--clean-native`, `--dry-run`,
  `-- <gradle args...>`; rejeitar argumentos desconhecidos em vez de cair em debug.
- Remover `app/.cxx` de `CLEAN_DIRS` padrão; `--clean-native` mantém a opção para corrupção de cache.
  Isso reduz drasticamente o tempo de build (hoje força LuaJIT + raylib + PhysFS para 4 ABIs).
- Não usar `ignore_errors=True` silencioso: reportar falha de limpeza.
- Após o build, assertar 5 APKs e imprimir tamanhos; mensagem de sucesso só se verification passar.

**1.3 Assinatura de release (decisão de chave necessária)**

- Criar `signingConfigs.release` lendo keystore/senhas de env ou `keystore.properties` ignorado
  (nunca commitar segredos), ligar em `release { signingConfig ... }`.
- Adicionar gate `apksigner verify` no release. **Mudança arriscada**: exige definir quem guarda a
  chave e como o CI/local a obtém.

**1.4 Correções menores**

- `AndroidManifest.xml`: remover `android:required` de `<uses-permission>` (inválido) e implementar
  `requirements.*` via `tools:node="remove"` ou source sets condicionais.
- Substituir a manipulação in-place de `preBuild.doLast`/`buildFinished` por fontes geradas em `build/generated`
  + templates canônicos versionados. Fazer em commit separado (risco médio: JNI/package names).

### Fase 2 — Fundação nativa da física

**2.1 Reprodutibilidade das dependências (bloqueante)**

Escolher uma opção e registrar a decisão:

- **Recomendado:** criar `.gitmodules` apontando para os dois repositórios upstream nas revisions
  fixadas, documentar `git submodule update --init --recursive` e adicionar essa checagem ao
  `build.py`/README. Preserva os gitlinks já existentes.
- Alternativa: "vender" os fontes necessários como arquivos tracked (remove a dependência de rede,
  mas aumenta muito o repositório e dificulta atualizações).

Critério: `git clone` limpo + `python3 build.py` precisa compilar sem intervenção manual.

**2.2 CMake (`app/src/main/cpp/CMakeLists.txt`)**

- Após o bloco RayMob (~linha 141), adicionar `add_subdirectory(.../deps/box2d EXCLUDE_FROM_ALL)` e
  `.../box3d`. Como são adicionados como subdiretórios, `PROJECT_IS_TOP_LEVEL` é falso e
  samples/testes não entram; ainda assim forçar `BOX*_SAMPLES/UNIT_TESTS/BENCHMARKS/DOCS = OFF`.
- Manter `BOX2D_DOUBLE_PRECISION` / `BOX3D_DOUBLE_PRECISION` **desligados** na primeira fase e
  registrar isso como parte do contrato de ABI dos cdefs.
- `target_include_directories` (~454-465): incluir `deps/box2d/include`, `deps/box3d/include`,
  `deps/api/box2d`, `deps/api/box3d`.
- `target_link_libraries` (~483-490): colocar `box2d` e `box3d` dentro do grupo
  `--whole-archive`/`--no-whole-archive`, ao lado de raylib/raymob.
- Visibilidade: garantir `B2_API`/`B3_API` com `__attribute__((visibility("default")))` nos targets
  (ou equivalente), senão `ffi.C.b2*` falha em release por causa de `-fvisibility=hidden`.
- Validação desta fase (antes de qualquer Lua): `nm -D libselene.so | grep -E ' b2(CreateWorld|World_Step)| b3(CreateWorld)'`.
  Se os símbolos não aparecerem, parar.

### Fase 3 — Bindings Lua (abordagem em dois degraus)

**3.1 MVP recomendado (Fase 3a) — fachada manual, sem mexer no gerador**

Criar `app/src/main/cpp/deps/api/raylib/box2d.lua` (e depois `box3d.lua`). O gerador já os incorpora
automaticamente (`generate_lua_bindings.py:5881-5889`) em `raylib_embedded_modules[]`, que é
registrado por `RegisterRaylibEmbeddedModules()` — **nenhuma alteração em `main.c`**.

Escopo inicial sugerido (2D, Curado):

- Tipos: `b2Vec2`, `b2WorldId`, `b2BodyId`, `b2ShapeId`; constantes nulas (cdata zero).
- Mundo: `b2CreateWorld`, `b2DestroyWorld`, `b2World_SetGravity`, `b2World_Step`, `b2World_IsValid`.
- Corpo: `b2CreateBody`, `b2DestroyBody`, `b2Body_SetTransform`, `b2Body_GetPosition`,
  `b2Body_SetLinearVelocity`, `b2Body_GetLinearVelocity`, `b2Body_ApplyForceToCenter`.
- Forma: `b2CreatePolygonShape` / `b2CreateCircleShape`, `b2DestroyShape`.
- Utilitários: conversão explícita `b2Vec2 ↔ Vector2` (são layout-compatíveis, mas **tipos
  distintos**; não aliases globais).

Regras obrigatórias para esses arquivos:

- `local ok, err = pcall(ffi.cdef, [[ ... ]])` e `error()` se falhar (padrão raymob, evita quebrar
  outros cdefs por duplicata).
- Declarar apenas símbolos `b2*`/`b3*`: **nunca** redeclarar `Vector2`, `uint8_t`, `bool`, etc.
- Tabela de módulo readonly via metatable, padrão dos bindings gerados.
- Validar IDs antes de chamar C e converter falha em `error()` Lua (a tela de erro funciona; crash
  nativo não).
- Helpers de conversão com `ffi.new("b2Vec2", x, y)` e leitura de campos — sem `ffi.C` fora dos
  wrappers.

Critério de aceite da Fase 3a: um script Lua de teste cria mundo, chão, corpo, roda 120 passos e
imprime posição final — sem crash e sem erro de cdef.

**3.2 Generalização do gerador (Fase 3b, opcional, após 3a estável)**

Só se desejar cobertura ampla da API. Passos:

1. Bump `GENERATOR_VERSION` para `1.5.0` (linha 15).
2. Novas constantes de path perto de 22-121: `BOX2D_DIR/HEADER`, `BOX3D_DIR/HEADER`,
   `BOX*_API_DIR`, `BOX*_LUA`, `BOX*_H`, `BOX*_JSON`, `BOX*_PARSER_HEADER`.
3. Usar `generate_raymob()` (6189-6506) como template de módulo não-raylib; `merge_api_data()`
   (5656-5690) para juntar os vários cabeçalhos; `extract_source_enums()`/`merge_enums()` para os
   enums que o `rlparser` perde.
4. Camada de normalização Box-specific antes do parser:
   - juntar declarações multilinha;
   - transformar `typedef struct N\n{...} N;` em forma aceita ou gerar cdef manual;
   - converter `typedef ret N(...)` para `typedef ret (*N)(...)`;
   - resolver branches `#if BOX*_DOUBLE_PRECISION` de acordo com a opção do CMake;
   - emitir manualmente IDs nulos/`static const` e tratar unions/bitfields/arrays macro como
     blocos opacos + helpers.
5. Refatorar validações raylib-only do caminho `is_primary` (`validate_raylib_function_count()` em
   5728; `validate_raylib_color_defines()` em 5872) para não quebrar módulos Box; generalizar
   checagem de contagem para `B2_API`/`B3_API`.
6. Gerar `deps/api/box2d/{box2d.lua,box2d-lua.h}` e `deps/api/box3d/{box3d.lua,box3d-lua.h}`.
7. `main.c`: `#include "box2d-lua.h"` / `"box3d-lua.h"` (~10-12), descritores estilo `raymob_module`
   (~2547-2552) e `RegisterEmbeddedModule()` em `ProtectedRegisterCoreModules()` (~2558-2571).
8. `CMakeLists.txt`: incluir os diretórios `deps/api/box2d` e `deps/api/box3d` se os headers gerados
   forem incluídos diretamente.
9. Rodar o gerador e comparar os arquivos raylib/raymob/selene com o baseline — **diff deve ser zero**
   (a menos do número da versão nos cabeçalhos).

**3.3 Box3D**

Somente após 3a/3b estáveis. A API 3D tem mais unions/bitfields e o custo de binding é maior;
reutilizar a mesma arquitetura, começando por `b3WorldId`, `b3Vec3`, `b3CreateWorld`,
`b3World_SetGravity`, `b3World_Step`, `b3CreateBody`, `b3Body_GetPosition`.

### Fase 4 — Integração na API unificada

Arquivo: `app/src/main/cpp/deps/api/selene/init.lua`

- Linhas 4-15: documentar `box2d`/`box3d` na lista de bindings.carregados.
- Linhas 47-51: `local box2d = try_require("box2d")` e `local box3d = try_require("box3d")`
  (`try_require` engole falhas — considerar logar quando módulo physics esperado faltar).
- Linhas 57-61: anexar ao array `modules` **no fim** (precedência primeiro-vence, sem conflito com
  raylib porque os nomes são `b2*`/`b3*`).
- Linhas 63-69: expor `box2d = box2d`, `box3d = box3d` na tabela canônica.
- Opcional: `hot_reload.install(box2d)` / `(box3d)` se esses módulos passarem a ter wrappers de
  ciclo de vida (hoje só `raylib` e `selene` são instrumentados, linhas 98-99).
- Regenerar `selene.h` (`python3 app/src/main/cpp/generate_lua_bindings.py`).
- **Não** colocar os módulos em `deps/api/selene/` como `selene.box2d`: game code não consegue
  fazer `require()` deles por causa de `IsSeleneSubmodule()`.

### Fase 5 — Validação e critérios de aceite

Checklist de saída (todas as caixas precisam marcar antes da tag de release):

- [ ] `git clone` limpo + inicialização de dependências → build funciona sem passos manuais.
- [ ] `python3 build.py --variant debug` e `--variant release` terminam com 5 APKs.
- [ ] APKs por ABI abaixo do limite documentado; tamanho real medido e registrado no README.
- [ ] `apksigner verify --print-certs` passa para todos os APKs de release.
- [ ] `python3 build.py releas` falha com erro claro (não vira debug silenciosamente).
- [ ] `python3 build.py --dry-run ...` não altera nada.
- [ ] `git status --short` limpo antes e depois do build (sem `.cxx` sujo).
- [ ] `nm -D libselene.so` contém os símbolos `b2*`/`b3*` expostos.
- [ ] Script Lua de smoke test (mundo + corpo + 120 passos) roda sem crash e sem erro de cdef.
- [ ] IDs inválidos passados para wrappers geram erro Lua tratado pela tela de erro, não SIGSEGV.
- [ ] Jogo embutido atual (`assets/main.lua`) continua funcionando igual (regressão zero).
- [ ] `release.sh --dry-run` mostra ordem correta e nenhuma modificação.

### Fase 6 — Documentação

- `README.md`: Stack (adicionar PhysicsFS e física), estrutura (`deps/box2d`, `deps/box3d`),
  dependências/submodules, seção "Física" com API `box2d`/`box3d` e conversão de vetores, tabela de
  alvos (desktop = planejado, não "em desenvolvimento" implementado), tamanhos reais medidos, e
  explicar que `build.py` não apaga `.cxx` por padrão.
- `app/README.md`: atualizar 1.3.9 → 1.4.0 (ou outra versão escolhida) e converter de "instruções
  de instalação de fix" para nota histórica/ponteiro ao README root.
- `release.sh`: adicionar `docs` curto no topo (pré-requisitos: token, chat id, keystore, branch).

---

## 4. Sequência sugerida de commits

| # | Título do commit | Conteúdo | Risco |
|---|---|---|---|
| 1 | `chore: stop tracking .cxx native build cache` | `.gitignore` + `git rm --cached` | baixo |
| 2 | `fix(telegram): rotate token and read credentials from env` | `send_to_telegram.sh` | operacional |
| 3 | `fix(release): build and verify before tagging` | `release.sh` + `build.py` | **médio** (muda fluxo) |
| 4 | `chore: track release.sh` | versionar o script corrigido | baixo |
| 5 | `build: add release signing config` | `app/build.gradle` + arquivo de keystore ignorado | **alto** |
| 6 | `build: add Box2D/Box3D submodules and native targets` | `.gitmodules`, `CMakeLists.txt` | médio |
| 7 | `feat(box2d): embed minimal Lua facade` | `deps/api/raylib/box2d.lua` | baixo |
| 8 | `feat(selene): unify box2d module into selene table` | `init.lua` + bindings regerados | baixo |
| 9 | `feat(box3d): embed minimal Lua facade` | `deps/api/box3d/*` (ou `raylib/box3d.lua`) | médio |
| 10 | `docs: refresh README, build sizes and physics API` | READMEs | baixo |
| 11 | `refactor(generator): generalize bindings to box2d/box3d` | `generate_lua_bindings.py`, `main.c`, headers | **alto** (só se 3b for necessário) |
| 12 | `build: remove in-place source mutation` | `app/build.gradle`, templates | médio |

> Os commits 1-4 podem ir juntos em um único release de estabilização se o usuário preferir menos
> commits; a recomendação é separá-los para permitir `git revert` seletivo.

---

## 5. Riscos e mitigações

| Risco | Impacto | Mitigação |
|---|---|---|
| Token vazado continuar válido | Alto | Rotação primeiro; remover do arquivo é insuficiente |
| Tag/publicação antes de build quebrado | Alto | Reordenar `release.sh` + dry-run + verificação de APKs |
| APK release sem assinatura | Alto | `signingConfig` + `apksigner verify` como gate |
| Clone sem fontes Box (gitlinks órfãos) | Alto | `.gitmodules` + checagem no `build.py`/README |
| `ffi.cdef` duplicado/incompatível | Alto | `pcall(ffi.cdef, ...)`, só tipos `b2*`/`b3*`, baseline de diff |
| Símbolos C invisíveis em release | Alto | visibilidade default + whole-archive + `nm -D` |
| Crash nativo sem tela de erro | Médio | validar IDs/pointers nos wrappers → `error()` Lua |
| ABI float vs double divergente | Alto | uma opção fixa no CMake; gerador segue a mesma branch |
| Regressão nos bindings atuais | Alto | rodar gerador antes/depois e comparar outputs |
| Inchaço do APK com física completa | Médio | começar com API curada; medir tamanho a cada fase |
| `preBuild` sujar fonte versionado | Médio | gerar em `build/`, commits separados |

---

## 6. Decisões em aberto (confirmar antes de executar)

1. **Submodules vs. vendor dos fontes Box?** Recomendação: submodules com `.gitmodules`.
2. **API curada (MVP) vs. binding completo desde o início?** Recomendação: curada 2D primeiro;
   generalizar o gerador só se a demanda real aparecer.
3. **Box3D entra neste ciclo ou no próximo?** Recomendação: após 2D estável.
4. **Quem guarda a keystore de release e como o build a acessa?** Necessário para o item 1.3.
5. **Reescrever histórico para remover token/blobs?** Recomendação: não (rotação resolve).

---

## 7. Referências rápidas (linhas conferidas)

| Tema | Local |
|---|---|
| Versão do gerador | `app/src/main/cpp/generate_lua_bindings.py:15` (1.4.0) |
| Auto-embed de `*.lua` | `generate_lua_bindings.py:5881-5889` |
| Registro de módulos raylib | `app/src/main/cpp/deps/api/raylib/raylib-lua.h:11908-11957` |
| `EmbeddedLuaModule` / `RegisterEmbeddedModule` | `app/src/main/cpp/main.c:137-143`, `2508-2545` |
| Registro de raymob (modelo) | `main.c:2547-2571` |
| Módulos selene embutidos | `app/src/main/cpp/deps/api/selene/selene.h:3024-3057` |
| Isolamento `selene.*` | `main.c:1620-1635`, `1798-1814` |
| Unificação Lua | `deps/api/selene/init.lua:47-83`, `254-269` |
| `dlopen(NULL)` / FFI | `main.c:5101-5107` |
| `-fvisibility=hidden` / export | `app/src/main/cpp/CMakeLists.txt:430-441`, `472-476`, `510-514` |
| Signal handler → longjmp | `main.c:93-130`, `5044-5059` |
| Gitlinks box2d/box3d | `git ls-files -s app/src/main/cpp/deps/box{2,3}d` (mode 160000) |
| Limpeza problemática | `build.py:22-29` |
| Ordem do release | `release.sh:97-116` |
| Chaves do Telegram | `send_to_telegram.sh:11-26` |
| Split ABI / packaging | `app/build.gradle:132-147` |
| Mutação de fontes no build | `app/build.gradle:93-130` |
| Permissões inválidas | `app/src/main/AndroidManifest.xml:9-13` |
