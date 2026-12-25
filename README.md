# Selene Framework

**Selene** é um framework/runtime multiplataforma para criar jogos e aplicações gráficas em **LuaJIT**, com núcleo nativo em C. Ele combina a [Raylib](https://www.raylib.com/) para gráficos, áudio e entrada, bindings Lua gerados, física 2D/3D, um sistema de arquivos virtual (VFS) e um Launcher para gerenciar jogos e cenas.

O objetivo é permitir que desenvolvedores criem jogos em Lua sem precisar escrever código C, acessar diretamente o FFI ou implementar uma camada de plataforma para cada sistema.

> **Comece aqui:** [Guia completo de desenvolvimento de jogos](docs/GUIA_DE_DESENVOLVIMENTO.md).

## Recursos

- **LuaJIT:** lógica de jogo em Lua.
- **Raylib:** renderização 2D/3D, câmera, janela, teclado, mouse, toque, gamepad e áudio.
- **Raymath, RLGL e RCamera:** matemática e utilitários gráficos.
- **Box2D e Box3D:** bindings para física 2D e 3D.
- **API unificada:** funções e constantes disponíveis como globais e nos aliases `selene`, `sel` e `rl`.
- **Sem FFI no jogo:** os bindings fazem a conversão de tipos Lua/C.
- **VFS:** caminhos virtuais para arquivos do jogo, dados privados, assets empacotados e pastas selecionadas pelo usuário.
- **Launcher:** execução de cenas/jogos com histórico de navegação em uma janela nativa compartilhada.
- **Eventos:** callbacks para resize, orientação, foco e encerramento.
- **Android:** integração com ciclo de vida, SAF, orientação, sensores, teclado virtual, toast e notificações.
- **Gerador de bindings:** parser C próprio, inventário de API e validação ABI.

## Plataformas

O código contém adaptadores para Android, Linux, Windows e Web. O script `build.py` disponibiliza builds para Android, Linux e Windows. O adaptador Web está presente no repositório, mas o fluxo de build e a persistência no navegador ainda não devem ser considerados um pacote Web pronto para distribuição.

Consulte os workflows em [`.github/workflows`](.github/workflows) e os documentos de plataforma antes de escolher o alvo de distribuição.

## Primeiros passos: criar um jogo

Um jogo é um projeto Lua com um arquivo de entrada chamado `main.lua`. Quando o runtime encontra esse arquivo, prepara a API e executa o script através do VFS.

Não é necessário importar Raylib ou Selene com `require` no código principal: os símbolos são publicados como globais. Também é possível usar `selene`, `sel` ou `rl`.

Crie `main.lua`:

```lua
SetWindowTitle("Meu primeiro jogo")
SetTargetFPS(60)

local x = 100
local y = 100
local speed = 220

while not WindowShouldClose() do
    local dt = GetFrameTime()

    if IsKeyDown(KEY_LEFT) then x = x - speed * dt end
    if IsKeyDown(KEY_RIGHT) then x = x + speed * dt end
    if IsKeyDown(KEY_UP) then y = y - speed * dt end
    if IsKeyDown(KEY_DOWN) then y = y + speed * dt end

    BeginDrawing()
        ClearBackground({ r = 20, g = 24, b = 34, a = 255 })
        DrawText("Olá, Selene!", 20, 20, 24, RAYWHITE)
        DrawCircle(math.floor(x), math.floor(y), 18, SKYBLUE)
    EndDrawing()
end
```

Execute o runtime Selene e selecione a pasta que contém o `main.lua` quando solicitado. O Launcher/bootstrap já possui a janela principal; não é necessário criar uma janela nativa separada.

Para aprender a estruturar projetos, desenhar em 2D/3D, usar toque, áudio, modelos GLB, física, VFS, cenas e recursos Android, siga o **[Guia completo de desenvolvimento](docs/GUIA_DE_DESENVOLVIMENTO.md)**.

## Estrutura do repositório

```text
Selene/
├── docs/
│   └── GUIA_DE_DESENVOLVIMENTO.md  # documentação para criadores de jogos
├── app/
│   └── src/main/
│       ├── java/                   # ponte Android
│       └── cpp/
│           ├── main.c              # inicialização do runtime Lua
│           ├── core.c              # Selene Core
│           ├── events/             # sistema de eventos
│           ├── vfs/                # interface VFS
│           ├── platform/           # adaptadores por plataforma
│           ├── deps/
│           │   ├── api/            # bindings Lua gerados e módulos Selene
│           │   ├── raylib/
│           │   ├── box2d/
│           │   ├── box3d/
│           │   ├── luajit/
│           │   └── physfs/
│           └── tools/              # parser e gerador de bindings
├── build.py                        # build multiplataforma
├── release.sh                      # automação de release
└── .github/workflows/              # CI por plataforma
```

## Compilar

### Requisitos gerais

- Git e submódulos;
- Python 3;
- CMake e Ninja;
- compilador C/C++;
- dependências específicas do alvo.

Clone e prepare as dependências:

```bash
git clone https://github.com/Haruki-Hotarou-2021/Selene.git
cd Selene
git switch development
git submodule update --init --recursive
```

### Android

Instale Android SDK/NDK e as ferramentas configuradas pelo projeto. Depois:

```bash
python3 build.py --platform android
```

Outros exemplos:

```bash
python3 build.py --platform android --variant release
python3 build.py --platform android --arch arm64-v8a
python3 build.py --platform android --clean-native
```

ABIs configuradas: `armeabi-v7a`, `arm64-v8a`, `x86` e `x86_64`.

### Linux

Instale CMake, Ninja, compilador C/C++, OpenGL e bibliotecas X11 de desenvolvimento usadas pela Raylib:

```bash
python3 build.py --platform linux
```

### Windows

Use um ambiente MinGW-w64/MSYS2 com CMake, Ninja e Git:

```bash
python build.py --platform windows
```

### Opções do build

```bash
python3 build.py --help
python3 build.py --platform linux --build-type Debug
python3 build.py --platform android --dry-run
```

Por padrão, `build.py` regenera os bindings antes de compilar. `--skip-generate` ignora essa etapa e deve ser usado somente quando os arquivos gerados já correspondem às versões dos submódulos.

## API Lua

A API unificada está disponível por três nomes:

```lua
-- Globais:
InitWindow -- exemplo de símbolo da API
DrawText

-- Tabelas equivalentes:
selene.DrawText
sel.DrawText
rl.DrawText

-- Namespaces de bibliotecas:
selene.raylib
selene.raymath
selene.rlgl
selene.rcamera
selene.box2d
selene.box3d
selene.android
selene.vfs
```

Os jogos devem usar a API Lua pública, não `ffi.C` nem ponteiros nativos. A documentação de referência das funções está nos bindings e headers correspondentes, indicados no guia.

## VFS e armazenamento

O VFS abstrai caminhos físicos e fornece os namespaces:

| Prefixo | Uso |
|---|---|
| `internal:` | dados privados e graváveis da aplicação |
| `external:` | armazenamento externo associado ao jogo/aplicação, conforme plataforma |
| `user:` | armazenamento de usuário configurado |
| `assets:` | arquivos empacotados, somente leitura |
| `alias:` | mount SAF selecionado pelo usuário, quando disponível |

Caminhos sem prefixo são resolvidos primeiro em relação à raiz do jogo e depois nos armazenamentos configurados. `require`, `dofile`, `loadfile`, `io.open`, `io.lines`, `os.remove` e `os.rename` usam o resolvedor VFS.

No Android, o acesso a pastas externas é concedido pelo seletor SAF. Não passe URIs `content://` diretamente a funções nativas que esperam caminhos comuns.

## Gerador de bindings

Os bindings são gerados a partir dos headers públicos das bibliotecas. O manifesto fica em `app/src/main/cpp/tools/binding_manifest.json`; o gerador e o parser C estão em `app/src/main/cpp/tools/`.

Gerar e validar:

```bash
python3 app/src/main/cpp/tools/generate_lua_bindings.py
```

O gerador atual é a versão **3.0.0** e exige Raylib **5.6 ou superior**. A versão Raylib fixada no estado atual do projeto é **6.5-dev**. A geração inclui Raylib, Raymath, RLGL, RCamera, Box2D, Box3D e Selene Core, com validações de declarações públicas e layouts ABI.

Os diretórios `deps/api/` contêm artefatos gerados. Não edite manualmente esses arquivos como solução permanente: corrija o gerador, o manifesto ou a integração e regenere.

## Contribuir

- Trabalhe na branch `development`.
- Inicialize os submódulos antes de compilar.
- Mantenha código específico de plataforma em `app/src/main/cpp/platform/<plataforma>/`.
- Mantenha políticas comuns no Core.
- Não modifique submódulos de terceiros para implementar comportamento específico da Selene.
- Ao alterar uma API C pública, atualize os headers/manifesto e regenere os bindings.
- Execute os testes do parser e o build da plataforma afetada.
- Documente diferenças de plataforma e limitações que ainda não estejam implementadas.

## Documentação e referências

- **[Guia completo de desenvolvimento de jogos](docs/GUIA_DE_DESENVOLVIMENTO.md)**
- [Raylib cheatsheet](https://www.raylib.com/cheatsheet/cheatsheet.html)
- [Raylib examples](https://www.raylib.com/examples.html)
- [Lua 5.1 Reference Manual](https://www.lua.org/manual/5.1/)
- [LuaJIT](https://luajit.org/)
- [Box2D](https://box2d.org/)

A documentação externa pode corresponder a outra versão. Para assinaturas exatas, use os headers e bindings do commit do Selene que está compilando.

## Licença

Este repositório contém um arquivo [LICENSE](LICENSE). Verifique também as licenças dos submódulos e dependências de terceiros ao redistribuir builds.
