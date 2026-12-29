# Desenvolvendo jogos com Selene

Este manual ensina a criar jogos 2D e 3D em Lua usando a Selene. Ele foi organizado para servir tanto como tutorial progressivo quanto como referência de consulta.

A Selene disponibiliza uma API Lua unificada. Os exemplos usam as funções diretamente, sem importar bibliotecas nativas.

- [Começar a criar jogos](#1-primeiros-passos)
- [Entender o ciclo do jogo](#2-o-ciclo-do-jogo)
- [Desenvolvimento 2D](#3-jogos-2d)
- [Desenvolvimento 3D](#4-jogos-3d)
- [Entrada](#5-entrada)
- [Áudio](#6-áudio)
- [Arquivos e recursos](#7-arquivos-e-recursos)
- [Física](#8-física)
- [Cenas e organização](#9-organização-e-cenas)
- [Eventos](#10-eventos)
- [Recursos Android](#11-recursos-android)
- [Boas práticas](#12-boas-práticas)
- [Referência completa da API](API_REFERENCE.md)

---

## 1. Primeiros passos

### Criar um projeto

Um projeto Selene é uma pasta que contém o arquivo principal `main.lua` e os recursos do jogo.

```text
MeuJogo/
├── main.lua
├── scripts/
├── scenes/
└── assets/
    ├── images/
    ├── fonts/
    ├── models/
    ├── sounds/
    └── music/
```

Crie a pasta, adicione `main.lua` e abra a pasta pelo Launcher da Selene. O arquivo `main.lua` é o ponto de entrada do jogo.

### Seu primeiro jogo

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
        ClearBackground(Color(24, 28, 40, 255))
        DrawText("Olá, Selene!", 24, 24, 28, RAYWHITE)
        DrawCircle(math.floor(x), math.floor(y), 20, SKYBLUE)
    EndDrawing()
end
```

Esse exemplo apresenta os elementos fundamentais: estado do jogo, atualização por frame, leitura de entrada e renderização.

### A API disponível no jogo

A API é disponibilizada automaticamente. Você pode chamar funções diretamente:

```lua
DrawText("Olá", 20, 20, 24, WHITE)
```

Também pode usar os namespaces:

```lua
selene.DrawText("Olá", 20, 20, 24, WHITE)
sel.DrawText("Olá", 20, 20, 24, WHITE)
rl.DrawText("Olá", 20, 20, 24, WHITE)
```

Use `selene` para acessar a API unificada e os módulos pelo nome. Os aliases `sel` e `rl` oferecem acesso equivalente. Quando houver nomes iguais em módulos diferentes, acesse a função pelo namespace específico, como `selene.raymath` ou `selene.box2d`.

---

## 2. O ciclo do jogo

A Selene usa um loop explícito. Em cada iteração, leia a entrada, atualize o estado e desenhe o frame.

```lua
while not WindowShouldClose() do
    local dt = GetFrameTime()

    update(dt)

    BeginDrawing()
        ClearBackground(BLACK)
        draw()
    EndDrawing()
end
```

- `GetFrameTime()` retorna a duração do frame anterior em segundos.
- `GetTime()` retorna o tempo desde o início da aplicação.
- `GetFPS()` retorna a taxa de frames atual.
- `SetTargetFPS(fps)` define o limite desejado de FPS.
- `WindowShouldClose()` verifica se o jogo deve encerrar.

Multiplique velocidades por `dt` para que o movimento seja independente da taxa de frames.

### Funções de tela

Use `GetScreenWidth()` e `GetScreenHeight()` para obter as dimensões lógicas disponíveis ao jogo. `GetRenderWidth()` e `GetRenderHeight()` informam as dimensões do framebuffer.

`SetWindowTitle(text)` altera o título da janela. `SetWindowSize(width, height)` solicita uma nova dimensão lógica; em dispositivos móveis, a área de exibição também depende da orientação e do tamanho da superfície do sistema.

O jogo deve desenhar entre `BeginDrawing()` e `EndDrawing()`. Não crie uma segunda janela para o jogo.

---

## 3. Jogos 2D

A Selene oferece desenho de formas, texto, imagens, texturas, fontes, sprites, câmeras 2D, shaders e render textures.

### Formas e texto

```lua
BeginDrawing()
    ClearBackground(RAYWHITE)

    DrawPixel(10, 10, BLACK)
    DrawLine(20, 40, 220, 40, RED)
    DrawCircle(100, 120, 30, BLUE)
    DrawRectangle(160, 90, 120, 60, GREEN)
    DrawTriangle(
        Vector2(330, 80),
        Vector2(290, 150),
        Vector2(370, 150),
        ORANGE
    )

    DrawText("Pontuação: 100", 20, 200, 24, DARKGRAY)
EndDrawing()
```

As funções de desenho aceitam cores como constantes (`WHITE`, `BLACK`, `RED`) ou como valores criados com `Color(r, g, b, a)`.

### Imagens e texturas

Carregue recursos uma vez e reutilize-os durante os frames:

```lua
local texture = LoadTexture("assets/images/player.png")

while not WindowShouldClose() do
    BeginDrawing()
        ClearBackground(RAYWHITE)
        DrawTexture(texture, 100, 100, WHITE)
    EndDrawing()
end

UnloadTexture(texture)
```

Para desenhar com escala, rotação e origem, use `DrawTextureEx`, `DrawTexturePro` ou as variantes disponíveis na referência da Raylib.

### Câmera 2D

```lua
local camera = Camera2D(
    Vector2(640, 360), -- offset na tela
    Vector2(0, 0),    -- alvo no mundo
    0,                -- rotação
    1                 -- zoom
)

while not WindowShouldClose() do
    BeginDrawing()
        ClearBackground(RAYWHITE)

        BeginMode2D(camera)
            DrawGrid(20, 32)
            DrawCircle(0, 0, 40, RED)
            DrawRectangle(100, 50, 120, 80, BLUE)
        EndMode2D()

        DrawText("HUD fora da câmera", 20, 20, 20, DARKGRAY)
    EndDrawing()
end
```

Desenhe elementos do mundo entre `BeginMode2D` e `EndMode2D`. Desenhe HUD e menus fora desse bloco para mantê-los fixos na tela.

### Render textures

Render textures permitem desenhar uma cena em uma textura, útil para minimapas, efeitos, resolução virtual e pós-processamento.

```lua
local target = LoadRenderTexture(320, 180)

while not WindowShouldClose() do
    BeginTextureMode(target)
        ClearBackground(BLACK)
        DrawCircle(160, 90, 35, GOLD)
    EndTextureMode()

    BeginDrawing()
        ClearBackground(DARKGRAY)
        DrawTextureRec(
            target.texture,
            Rectangle(0, 0, 320, -180),
            Vector2(0, 0),
            WHITE
        )
    EndDrawing()
end

UnloadRenderTexture(target)
```

Libere texturas, fontes, shaders e render textures quando não forem mais necessárias.

---

## 4. Jogos 3D

O fluxo 3D usa uma câmera e um bloco de desenho delimitado por `BeginMode3D` e `EndMode3D`.

### Cena 3D básica

```lua
local camera = Camera3D(
    Vector3(5, 4, 5),  -- posição
    Vector3(0, 1, 0),  -- alvo
    Vector3(0, 1, 0),  -- vetor para cima
    45,                -- campo de visão
    CAMERA_PERSPECTIVE
)

while not WindowShouldClose() do
    BeginDrawing()
        ClearBackground(RAYWHITE)

        BeginMode3D(camera)
            DrawGrid(20, 1)
            DrawCube(Vector3(0, 1, 0), 1, 1, 1, RED)
            DrawCubeWires(Vector3(0, 1, 0), 1, 1, 1, DARKGRAY)
            DrawSphere(Vector3(2, 1, 0), 0.5, BLUE)
        EndMode3D()

        DrawFPS(10, 10)
    EndDrawing()
end
```

### Modelos 3D

Modelos podem ser carregados de arquivos compatíveis, incluindo GLB/glTF conforme os recursos suportados pela versão do runtime.

```lua
local model = LoadModel("assets/models/character.glb")

if IsModelValid(model) then
    local position = Vector3(0, 0, 0)

    while not WindowShouldClose() do
        BeginDrawing()
            ClearBackground(RAYWHITE)
            BeginMode3D(camera)
                DrawModel(model, position, 1, WHITE)
                DrawGrid(20, 1)
            EndMode3D()
        EndDrawing()
    end

    UnloadModel(model)
end
```

Carregue modelos, materiais, texturas e animações fora do loop sempre que possível. Consulte [Model Loading](https://www.raylib.com/cheatsheet/cheatsheet.html) e a referência da API para as variantes de desenho e animação.

### Câmeras 3D

A estrutura `Camera3D` contém posição, alvo, vetor para cima, campo de visão e tipo de projeção. A Selene também expõe utilitários de câmera pelo namespace `selene.rcamera`.

Para jogos em primeira ou terceira pessoa, atualize posição e alvo da câmera durante a atualização do jogo e use a câmera resultante durante o desenho.

### Coordenadas e vetores

Use `Vector2`, `Vector3`, `Vector4`, `Quaternion` e `Matrix` para trabalhar com geometria. As funções matemáticas ficam disponíveis em `selene.raymath` e incluem operações de normalização, distância, interpolação, transformação e rotação.

---

## 5. Entrada

### Teclado

- `IsKeyPressed(key)`: pressionada neste frame.
- `IsKeyDown(key)`: permanece pressionada.
- `IsKeyReleased(key)`: liberada neste frame.
- `IsKeyUp(key)`: está solta.

```lua
if IsKeyPressed(KEY_SPACE) then
    player.jump = true
end
```

### Mouse

Use `GetMousePosition()`, `GetMouseDelta()`, `GetMouseWheelMove()` e `IsMouseButtonPressed/Down/Released()`.

### Toque

```lua
local count = GetTouchPointCount()
if count > 0 then
    local position = GetTouchPosition(0)
    -- position.x e position.y são as coordenadas do toque.
end
```

Os índices dos pontos de toque começam em zero. Para controles virtuais, verifique se o ponto está dentro da área do botão e considere que as dimensões podem mudar com a orientação da tela.

### Gamepad

Verifique `IsGamepadAvailable(gamepad)` antes de consultar botões e eixos. Use `IsGamepadButtonPressed`, `IsGamepadButtonDown` e `GetGamepadAxisMovement` para controles digitais e analógicos.

---

## 6. Áudio

A API de áudio permite carregar efeitos sonoros e música. Sons curtos normalmente são carregados como `Sound`; músicas longas podem ser reproduzidas como fluxo com `Music`.

```lua
InitAudioDevice()

local jump = LoadSound("assets/sounds/jump.wav")
local music = LoadMusicStream("assets/music/theme.ogg")

PlayMusicStream(music)

while not WindowShouldClose() do
    UpdateMusicStream(music)

    if IsKeyPressed(KEY_SPACE) then
        PlaySound(jump)
    end

    BeginDrawing()
        ClearBackground(BLACK)
        DrawText("Pressione espaço", 20, 20, 20, WHITE)
    EndDrawing()
end

StopMusicStream(music)
UnloadMusicStream(music)
UnloadSound(jump)
CloseAudioDevice()
```

Ajuste volume com as funções de áudio correspondentes e sempre libere os recursos carregados.

---

## 7. Arquivos e recursos

Use caminhos relativos à pasta do jogo para acessar os arquivos distribuídos junto com ele:

```lua
local file = io.open("assets/data/config.txt", "r")
if file then
    local content = file:read("*a")
    file:close()
end
```

A Selene oferece caminhos virtuais para separar recursos empacotados e dados graváveis:

| Prefixo | Uso |
|---|---|
| `assets:` | Recursos distribuídos com o aplicativo; leitura |
| `internal:` | Dados privados e graváveis do aplicativo |
| `external:` | Armazenamento externo disponível para o aplicativo |
| `user:` | Armazenamento de usuário configurado |
| `saf:` / alias SAF | Pastas selecionadas pelo usuário no Android |

Exemplo para salvar progresso:

```lua
MakeDirectory("internal:saves")

local file = io.open("internal:saves/progress.txt", "w")
if file then
    file:write("level=2\nscore=1500\n")
    file:close()
end
```

As funções Lua de arquivo, como `io.open`, `loadfile`, `dofile` e `require`, utilizam os caminhos reconhecidos pela Selene. Para listar diretórios, use `LoadDirectoryFiles`, `LoadDirectoryFilesEx` ou as funções VFS disponíveis na API unificada.

---

## 8. Física

A Selene disponibiliza módulos de física 2D e 3D.

### Box2D

O namespace `selene.box2d` reúne as funções do Box2D. O fluxo de uso típico é criar um mundo, definir corpos e formas, avançar a simulação em intervalos fixos e destruir os objetos ao final.

Consulte a documentação oficial do [Box2D](https://box2d.org/documentation/) para os conceitos de mundo, corpo, forma, fixture, joint, contato e consultas. As funções C exportadas pelo módulo mantêm os nomes do Box2D e podem ser consultadas no índice da [referência da API](API_REFERENCE.md#box2d).

### Box3D

O namespace `selene.box3d` oferece física 3D: mundos, corpos, formas, juntas, colisões, consultas espaciais e ferramentas de depuração.

O fluxo geral é criar a definição do mundo, criar corpos e formas, chamar a etapa de simulação com o delta de tempo e consultar as transformações para atualizar a representação visual.

Consulte o índice de [Box3D](API_REFERENCE.md#box3d) para localizar as funções disponíveis.

---

## 9. Organização e cenas

Separe o jogo em módulos Lua para manter a lógica organizada.

```lua
-- scripts/player.lua
local Player = {}

function Player.new(x, y)
    return { x = x or 0, y = y or 0, speed = 180 }
end

function Player.update(player, dt)
    if IsKeyDown(KEY_LEFT) then player.x = player.x - player.speed * dt end
    if IsKeyDown(KEY_RIGHT) then player.x = player.x + player.speed * dt end
end

function Player.draw(player)
    DrawCircle(math.floor(player.x), math.floor(player.y), 14, SKYBLUE)
end

return Player
```

No arquivo principal:

```lua
local Player = require("scripts.player")
local player = Player.new(100, 100)

while not WindowShouldClose() do
    local dt = GetFrameTime()
    Player.update(player, dt)

    BeginDrawing()
        ClearBackground(RAYWHITE)
        Player.draw(player)
    EndDrawing()
end
```

Uma cena pode ser representada por uma tabela com funções `load`, `update`, `draw` e `unload`. Para organizar telas, menus e submenus, use a biblioteca `selene.graphics.scenes`. Ela mantém o histórico de navegação separado dos contextos internos do Launcher.

```lua
local scenes = selene.scenes -- também disponível como global scenes e sel.scenes

-- Abre uma tela e aguarda até ela terminar ou o usuário voltar.
scenes.goTo("screens/options.lua") -- alias de scenes.push()
-- scenes.push("screens/options.lua") continua disponível

-- Dentro de uma tela filha, um botão pode chamar:
scenes.back()

-- Substitui a tela atual sem adicionar outro nível ao histórico:
scenes.replace("screens/profile.lua")

-- Retorna diretamente à raiz:
scenes.home()

-- Consulte a navegação:
local current = scenes.current()
local history = scenes.history()
local can_return = scenes.can_back()
```

O ESC e o botão Voltar percorrem automaticamente esse histórico, uma tela por vez. O popup de saída só aparece quando a cena raiz é alcançada. Use `scenes.set_history_enabled(false)` para desativar o histórico; nesse modo, o popup pode aparecer diretamente. A configuração inicial fica em `selene/config.lua` (`history`, `exit_popup`, `orientation_isolation` e `default_orientation`). Com `orientation_isolation = true` (padrão), cada cena começa na orientação padrão configurada ou pode definir a própria orientação com `selene.android.setOrientation("portrait")` / `landscape()`. Ao voltar, a orientação da cena anterior é restaurada. É possível desativar globalmente com `scenes.set_orientation_isolation(false)` ou por chamada com `scenes.push(path, { orientation_isolation = false })`. Para definir uma orientação específica ao abrir uma cena, use `scenes.push(path, { orientation = "portrait" })`.

Use `launcher.run(path)` apenas quando precisar executar um script isolado sem registrá-lo como uma etapa de navegação. Para cenas de interface, prefira `scenes.push(path)`.

---

## 10. Eventos

Além do loop de jogo, a Selene oferece um sistema simples de eventos. Registre callbacks com `selene.on_event`, registre eventos de execução única com `selene.once_event`, dispare com `selene.emit_event` e remova ouvintes com `selene.off_event`.

```lua
local listener = selene.on_event("score_changed", function(value)
    print("Nova pontuação:", value)
end)

selene.emit_event("score_changed", 250)

selene.off_event("score_changed", listener)
```

Os nomes dos eventos não diferenciam maiúsculas de minúsculas. `off_event(nome)` remove todos os ouvintes daquele evento; passando o identificador retornado pelo registro, remove apenas aquele ouvinte.

### Redimensionamento e foco

Defina as funções globais abaixo quando precisar reagir a mudanças da janela:

```lua
function resize(width, height)
    -- Recalcule layout, HUD e áreas de toque.
end

function focus(isFocused)
    -- Pause ou retome a lógica conforme a necessidade do jogo.
end
```

Os eventos também podem ser recebidos por `selene.on_event("resize", callback)`, `selene.on_event("focus", callback)`, `selene.on_event("blur", callback)` e `selene.on_event("orientation", callback)`.

---

## 11. Recursos Android

Os recursos específicos do Android ficam no namespace `selene.android`. Verifique a disponibilidade antes de chamar funções exclusivas da plataforma.

### Orientação da tela

```lua
if selene.android.isAvailable() then
    selene.android.setOrientation("landscape")
end
```

Também existem atalhos como `portrait()`, `landscape()`, `fullSensor()` e `unlockOrientation()`.

### Sensores

```lua
local android = selene.android

if android.isAvailable() then
    android.initializeSensors()
    android.enableSensor(android.SENSOR_ACCELEROMETER)

    local acceleration = android.getAccelerometer()
    print(acceleration.x, acceleration.y, acceleration.z)
end
```

Consulte [Android na referência da API](API_REFERENCE.md#seleneandroid) para sensores, teclado virtual, notificações, permissões e orientação.

---

## 12. Boas práticas

- Carregue imagens, modelos, fontes, sons e shaders antes do loop principal.
- Libere recursos quando deixar de usá-los.
- Use `GetFrameTime()` para movimento e animações baseadas em tempo.
- Para física, prefira passo fixo de simulação.
- Separe lógica, entrada, atualização e desenho em funções.
- Recalcule o layout em `resize` e após mudanças de orientação.
- Ofereça controles por toque quando o jogo for executado em dispositivos móveis.
- Use caminhos relativos ou prefixos VFS em vez de caminhos absolutos do sistema.
- Evite alocar tabelas e recursos gráficos desnecessariamente a cada frame.
- Consulte a referência da API para confirmar assinaturas, constantes e tipos.

## Referência da API

A [Referência da API da Selene](API_REFERENCE.md) organiza os módulos disponíveis, explica como acessar cada namespace e fornece índices para localizar funções e constantes. Para funções herdadas da Raylib, Raymath, RLGL e RCamera, consulte também a [referência oficial da Raylib](https://www.raylib.com/cheatsheet/cheatsheet.html). Para física, consulte a documentação oficial do [Box2D](https://box2d.org/documentation/).
