# Selene

**Selene** é um runtime para criação e execução de jogos 2D e 3D com **Lua**. Ele oferece uma API unificada para gráficos, áudio, entrada, física, arquivos e recursos de plataforma, permitindo que você concentre o desenvolvimento na lógica e nos assets do seu jogo.

A Selene é distribuída como aplicativo pronto para uso. **Você não precisa clonar repositórios, instalar toolchains ou compilar o framework para criar jogos.**

## Baixar a Selene

<badge color="success">Versão mais recente</badge>

Acesse a [página oficial de Releases](https://github.com/Haruki-Hotarou-2021/Selene/releases/latest) e baixe o pacote compatível com seu dispositivo:

- **Desktop:** escolha o pacote publicado para seu sistema operacional.
- **Mobile:** baixe e instale o pacote destinado ao seu dispositivo, como o APK para Android quando disponível.

A disponibilidade de plataformas e formatos depende dos arquivos publicados em cada release.

## Criar seu primeiro jogo

1. Instale e abra a Selene.
2. Crie uma pasta chamada `MeuJogo`.
3. Dentro dela, crie um arquivo chamado `main.lua`.
4. Cole o exemplo abaixo e salve.
5. No Launcher da Selene, abra/selecione a pasta `MeuJogo`.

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

No Android, o acesso à pasta é concedido pelo seletor de diretórios do sistema. Selecione a pasta que contém o `main.lua` e conceda a permissão solicitada.

## Organizar seu projeto

Uma estrutura simples para começar:

```text
MeuJogo/
├── main.lua
├── scripts/
│   ├── player.lua
│   └── enemies.lua
├── scenes/
│   ├── menu.lua
│   └── level.lua
└── assets/
    ├── textures/
    ├── models/
    ├── sounds/
    └── fonts/
```

A Selene executa `main.lua` como ponto de entrada. Os demais scripts podem ser organizados em módulos e carregados com `require`, `dofile` ou `loadfile`. Os caminhos de arquivos passam pelo VFS da Selene.

## O que a Selene oferece

- **LuaJIT:** lógica do jogo em Lua.
- **Gráficos 2D e 3D:** sprites, formas, câmeras, modelos e texturas.
- **Áudio:** reprodução de sons e música.
- **Entrada:** teclado, mouse, touchscreen e controles, conforme a plataforma.
- **Física:** APIs para Box2D e Box3D.
- **VFS:** caminhos unificados para scripts, assets e dados salvos.
- **Launcher:** seleção e execução de jogos.
- **Android:** integração com recursos móveis, incluindo seleção de pastas por SAF.

## Documentação

Consulte o **[Guia completo de desenvolvimento de jogos](docs/GUIA_DE_DESENVOLVIMENTO.md)**. Ele ensina a criar jogos 2D e 3D, trabalhar com entrada, áudio, arquivos, modelos e física. Consulte também a [Referência completa da API](docs/API_REFERENCE.md), organizada por módulos.

## Para desenvolvedores do runtime

Este repositório contém o código-fonte privado do runtime e seus componentes de implementação. As instruções internas de build, parser, bindings e integração de plataforma não fazem parte do fluxo de criação de jogos e não são necessárias para usuários da Selene.
