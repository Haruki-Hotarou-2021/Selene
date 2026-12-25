# Guia completo de desenvolvimento de jogos com Selene

> Guia de aprendizado para criar jogos 2D e 3D em Lua com o runtime Selene.
>
> Este guia é voltado a quem utiliza a Selene para criar jogos. A Selene é distribuída como um runtime pronto para uso: você não precisa acessar o código-fonte, clonar repositórios ou compilar o framework.

## Índice

1. [O que é a Selene](#1-o-que-é-a-selene)
2. [Preparar o ambiente](#2-preparar-o-ambiente)
3. [Como um jogo é iniciado](#3-como-um-jogo-é-iniciado)
4. [Seu primeiro jogo](#4-seu-primeiro-jogo)
5. [Estrutura recomendada de um projeto](#5-estrutura-recomendada-de-um-projeto)
6. [Lua e API unificada](#6-lua-e-api-unificada)
7. [Ciclo de jogo e desenho](#7-ciclo-de-jogo-e-desenho)
8. [Entrada: teclado, mouse, toque e controle](#8-entrada-teclado-mouse-toque-e-controle)
9. [Criar interfaces](#9-criar-interfaces)
10. [Áudio](#10-áudio)
11. [Arquivos, assets e VFS](#11-arquivos-assets-e-vfs)
12. [Imagens, fontes e texturas](#12-imagens-fontes-e-texturas)
13. [Jogos 3D e modelos](#13-jogos-3d-e-modelos)
14. [Física: Box2D e Box3D](#14-física-box2d-e-box3d)
15. [Cenas e navegação com Launcher](#15-cenas-e-navegação-com-launcher)
16. [Eventos, foco e redimensionamento](#16-eventos-foco-e-redimensionamento)
17. [Recursos específicos do Android](#17-recursos-específicos-do-android)
18. [Depuração e erros comuns](#18-depuração-e-erros-comuns)
19. [Boas práticas e desempenho](#19-boas-práticas-e-desempenho)
20. [Baixar e instalar a Selene](#20-baixar-e-instalar-a-selene)
21. [Consultar a API e continuar aprendendo](#21-consultar-a-api-e-continuar-aprendendo)
22. [Glossário](#22-glossário)

---

## 1. O que é a Selene

Selene é um runtime multiplataforma para aplicações e jogos escritos em LuaJIT. O núcleo é implementado em C. A renderização, entrada, áudio, janela, matemática gráfica e carregamento de recursos são fornecidos principalmente pela [Raylib](https://www.raylib.com/).

Componentes principais:

| Componente | Responsabilidade |
|---|---|
| Selene Core | Inicialização, eventos e serviços independentes de plataforma |
| LuaJIT | Executar os scripts Lua |
| Raylib | Gráficos 2D/3D, janela, teclado, mouse, toque, gamepad e áudio |
| Raymath | Vetores, matrizes, quaternions e operações matemáticas |
| RLGL | Camada gráfica de baixo nível |
| RCamera | Utilitários de câmera |
| Box2D | Física 2D |
| Box3D | Física 3D |
| VFS | Resolver arquivos em armazenamentos locais, assets e pastas SAF |
| Launcher | Executar jogos/cenas independentes na janela gerenciada pelo runtime |
| Adaptadores de plataforma | Ligar o Core aos recursos Android, Linux, Windows e demais alvos |

A Selene não exige que o jogo use FFI. Os bindings convertem os valores Lua para os tipos C esperados. O código de jogo deve usar a API pública Lua, sem chamar diretamente ponteiros C ou importar bibliotecas nativas.

### Plataformas

A Selene é distribuída em versões para desktop e dispositivos móveis. A disponibilidade de cada sistema operacional e arquitetura depende dos pacotes publicados na página de Releases. Baixe sempre a versão estável mais recente compatível com seu dispositivo.

## 2. Preparar o ambiente

Para criar jogos com a Selene, você precisa apenas do runtime e de um editor de código.

1. Abra a página oficial de [Releases da Selene](https://github.com/Haruki-Hotarou-2021/Selene/releases/latest).
2. Baixe o pacote mais recente correspondente à sua plataforma:
   - **Desktop:** escolha o instalador ou pacote para o seu sistema operacional, conforme os arquivos publicados na release.
   - **Mobile:** baixe e instale o pacote destinado ao seu dispositivo. No Android, normalmente será um APK.
3. Instale ou extraia o aplicativo conforme o formato do pacote.
4. Instale um editor de texto ou editor Lua para escrever os scripts do jogo.
5. Crie uma pasta para o seu projeto e adicione nela o arquivo `main.lua`.

Não é necessário clonar o projeto da Selene, instalar compiladores, configurar CMake ou compilar bibliotecas. Essas tarefas pertencem ao desenvolvimento do próprio runtime, não à criação de jogos.

### Atualizar a Selene

Quando quiser atualizar o runtime, volte à página de Releases, baixe a versão mais recente para sua plataforma e siga as instruções de instalação incluídas no pacote. Mantenha uma cópia dos arquivos do seu jogo separada da pasta de instalação do runtime.

## 3. Como um jogo é iniciado

O bootstrap interno `deps/api/selene/init.lua` é executado pelo runtime. Ele:

1. carrega os bindings das bibliotecas;
2. monta a tabela unificada `selene`;
3. publica os aliases `sel` e `rl` e os nomes globais;
4. instala o Launcher;
5. inicializa a janela principal;
6. procura e executa `main.lua` pelo VFS;
7. exibe a tela **No Game** somente quando o arquivo principal realmente não existe.

O jogo é carregado em uma janela que pertence ao bootstrap. Por isso, no script do jogo, chamadas a `InitWindow`, `CloseWindow`, `SetWindowSize` e funções relacionadas passam pelas proteções do Launcher. O jogo pode continuar usando o padrão Raylib, mas não deve tentar criar uma segunda janela nativa.

**Para um jogo executado pelo Launcher, não é necessário chamar `require("raylib")` nem `require("selene")`.** A API é publicada como globais. Os aliases também existem:

```lua
-- Formas equivalentes:
DrawText("Olá", 10, 10, 20, WHITE)
rl.DrawText("Olá", 10, 10, 20, WHITE)
sel.DrawText("Olá", 10, 10, 20, WHITE)
selene.DrawText("Olá", 10, 10, 20, WHITE)
```

O bootstrap interno usa `require` para carregar seus próprios módulos. Isso não significa que o jogo precise fazê-lo.

## 4. Seu primeiro jogo

Crie um arquivo `main.lua`:

```lua
-- Primeiro jogo Selene: movimento horizontal e coleta de moedas.

local player = { x = 100, y = 220, speed = 240 }
local coin = { x = 420, y = 220, radius = 13 }
local score = 0
local screenW, screenH = GetScreenWidth(), GetScreenHeight()

SetWindowTitle("Meu primeiro jogo")
SetTargetFPS(60)

local function circle_hit(ax, ay, ar, bx, by, br)
    local dx, dy = ax - bx, ay - by
    local rr = ar + br
    return dx*dx + dy*dy <= rr*rr
end

while not WindowShouldClose() do
    local dt = GetFrameTime()

    if IsKeyDown(KEY_A) or IsKeyDown(KEY_LEFT) then
        player.x = player.x - player.speed * dt
    end
    if IsKeyDown(KEY_D) or IsKeyDown(KEY_RIGHT) then
        player.x = player.x + player.speed * dt
    end
    if IsKeyDown(KEY_W) or IsKeyDown(KEY_UP) then
        player.y = player.y - player.speed * dt
    end
    if IsKeyDown(KEY_S) or IsKeyDown(KEY_DOWN) then
        player.y = player.y + player.speed * dt
    end

    player.x = math.max(16, math.min(screenW - 16, player.x))
    player.y = math.max(16, math.min(screenH - 16, player.y))

    if circle_hit(player.x, player.y, 16, coin.x, coin.y, coin.radius) then
        score = score + 1
        coin.x = math.random(40, math.max(40, screenW - 40))
        coin.y = math.random(90, math.max(90, screenH - 40))
    end

    BeginDrawing()
        ClearBackground(Color(18, 22, 32, 255))
        DrawText("MEU PRIMEIRO JOGO", 20, 18, 24, RAYWHITE)
        DrawText("Pontos: " .. score, 20, 52, 18, GOLD)
        DrawCircleV(Vector2(coin.x, coin.y), coin.radius, GOLD)
        DrawRectangle(
            math.floor(player.x - 16),
            math.floor(player.y - 16),
            32, 32, SKYBLUE
        )
        DrawText("WASD / setas para mover", 20, screenH - 30, 16, LIGHTGRAY)
    EndDrawing()
end
```

O Launcher administra a janela externa. O jogo controla seu próprio loop de frames. `GetFrameTime()` retorna o tempo do frame anterior em segundos; multiplique velocidades por `dt` para que o movimento não dependa do FPS.

> Observação: esse exemplo é um ponto de partida para desktop e teclado. Para Android, adicione controles de toque na seção [Entrada](#8-entrada-teclado-mouse-toque-e-controle).

## 5. Estrutura recomendada de um projeto

Organize os recursos dentro da pasta do jogo:

```text
MeuJogo/
├── main.lua
├── scenes/
│   ├── menu.lua
│   ├── level_01.lua
│   └── game_over.lua
├── scripts/
│   ├── player.lua
│   └── enemies.lua
├── assets/
│   ├── textures/
│   ├── models/
│   ├── sounds/
│   ├── music/
│   └── fonts/
└── data/
    └── save.json
```

O caminho `main.lua` é o ponto de entrada. Os outros arquivos podem ser carregados com `require`, `dofile` ou `loadfile`; todos usam o resolvedor do VFS.

Exemplo de módulo:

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
    DrawCircle(math.floor(player.x), math.floor(player.y), 12, SKYBLUE)
end

return Player
```

No `main.lua`:

```lua
local Player = require("scripts.player")
local player = Player.new(100, 100)
```

Use nomes de módulo sem extensão em `require("scripts.player")`. Para caminhos com protocolo, use o caminho explícito, por exemplo `require("internal:scripts.player")`.

## 6. Lua e API unificada

### Globais e aliases

A Selene expõe os símbolos públicos dos módulos na tabela global sem sobrescrever globais Lua que já existam. Também fornece:

- `selene`: tabela canônica;
- `sel`: alias curto;
- `rl`: alias histórico/compatibilidade;
- `selene.raylib`, `selene.raymath`, `selene.rlgl`, `selene.rcamera`;
- `selene.box2d` e `selene.box3d`;
- `selene.android` e `selene.vfs`, quando o módulo correspondente está disponível.

Quando nomes colidem, a precedência de unificação é Raylib, Raymath, RLGL, RCamera, Box2D, Box3D, Android, VFS e Core. Use o namespace do módulo para desambiguar.

### Sem FFI no código de jogo

Não use `require("ffi")`, `ffi.cdef` ou `ffi.C` em jogos. Os bindings são a fronteira Lua/C. A conversão de tipos aceita, entre outros:

| Valor Lua | Tipo C esperado |
|---|---|
| `{x=1, y=2}` | `Vector2` |
| `{x=1, y=2, z=3}` | `Vector3` |
| `{r=255, g=0, b=0, a=255}` | `Color` |
| lista de tabelas | arrays de structs compatíveis |
| tabela simples | ponteiros de saída suportados pelo binding |
| string | parâmetros C de texto/dados suportados |
| função Lua | callbacks C para APIs que aceitam callbacks |

Exemplos:

```lua
local direction = Vector3Normalize({ x = 1, y = 2, z = 3 })
local color = Color(240, 80, 60, 255)
local camera = Camera3D(
    Vector3(4, 3, 4),
    Vector3(0, 0, 0),
    Vector3(0, 1, 0),
    45,
    CAMERA_PERSPECTIVE
)
```

Alguns retornos de structs permanecem como objetos cdata do LuaJIT, mas seus campos podem ser acessados por `.x`, `.y`, etc. O binding também converte retornos de strings e listas conforme o tipo declarado. Consulte a assinatura da função e os exemplos do módulo para casos de ponteiros e callbacks.

### Proteção contra escrita

As tabelas de módulo geradas (por exemplo `raylib`, `raymath`, `rlgl` e `rcamera`) são somente leitura. As tabelas `selene`, `sel` e `rl` são graváveis por padrão.

```lua
selene.set_readonly(true) -- protege os três nomes
selene.set_readonly(false)

selene.set_readonly({ all = true, sel = false })
local config = selene.get_readonly()
```

Em LuaJIT/Lua 5.1, `pairs(sel)` e `pairs(rl)` não enumeram os campos do proxy; use `pairs(selene)`.

## 7. Ciclo de jogo e desenho

Um loop típico segue quatro fases:

1. medir o tempo do frame;
2. ler entrada e atualizar estado;
3. desenhar;
4. finalizar o frame.

```lua
while not WindowShouldClose() do
    local dt = GetFrameTime()

    -- Atualização
    update_game(dt)

    -- Renderização
    BeginDrawing()
        ClearBackground(RAYWHITE)
        draw_game()
    EndDrawing()
end
```

### Funções de janela mais usadas

- `GetScreenWidth()`, `GetScreenHeight()`: dimensões lógicas atuais.
- `GetRenderWidth()`, `GetRenderHeight()`: dimensões do framebuffer.
- `SetWindowTitle(text)`: título.
- `SetWindowSize(width, height)`: solicita alteração de dimensão; no Android a superfície é controlada pelo sistema e o backend atualiza o framebuffer em resposta às mudanças de superfície/orientação.
- `SetTargetFPS(fps)`: limite de FPS.
- `GetFPS()`, `GetFrameTime()`, `GetTime()`: temporização.
- `WindowShouldClose()`: verifica pedido de encerramento e também permite ao runtime processar eventos pendentes.

A janela física pertence ao runtime. Evite criar/fechar janelas extras ou chamar funções de janela de forma concorrente.

### Desenho 2D

As funções comuns incluem `DrawPixel`, `DrawLine`, `DrawCircle`, `DrawRectangle`, `DrawTriangle`, `DrawText`, `DrawTexture` e variantes. Use `BeginMode2D(camera2D)` e `EndMode2D()` para câmera 2D.

```lua
local camera = Camera2D(
    Vector2(0, 0),       -- offset na tela
    Vector2(200, 120),   -- alvo no mundo
    0,                   -- rotação
    1                    -- zoom
)

BeginDrawing()
    ClearBackground(RAYWHITE)
    BeginMode2D(camera)
        DrawGrid(20, 32)
        DrawCircle(200, 120, 24, RED)
    EndMode2D()
EndDrawing()
```

### Desenho 3D

Use `BeginMode3D(camera)` e `EndMode3D()` dentro de um frame:

```lua
local camera = Camera3D(
    Vector3(5, 4, 5),
    Vector3(0, 1, 0),
    Vector3(0, 1, 0),
    45,
    CAMERA_PERSPECTIVE
)

BeginDrawing()
    ClearBackground(RAYWHITE)
    BeginMode3D(camera)
        DrawGrid(20, 1)
        DrawCube(Vector3(0, 1, 0), 1, 1, 1, RED)
        DrawCubeWires(Vector3(0, 1, 0), 1, 1, 1, DARKGRAY)
    EndMode3D()
EndDrawing()
```

Sempre feche os blocos iniciados: `BeginDrawing/EndDrawing`, `BeginMode2D/EndMode2D`, `BeginMode3D/EndMode3D`, `BeginTextureMode/EndTextureMode`, `BeginShaderMode/EndShaderMode` e `BeginScissorMode/EndScissorMode`. O Launcher tenta fechar blocos esquecidos ao encerrar uma cena, mas isso é uma proteção de recuperação, não um padrão de programação.

## 8. Entrada: teclado, mouse, toque e controle

### Teclado

- `IsKeyPressed(KEY_...)`: verdadeiro no frame em que a tecla é pressionada.
- `IsKeyDown(KEY_...)`: enquanto estiver pressionada.
- `IsKeyReleased(KEY_...)`: no frame da liberação.
- `IsKeyUp(KEY_...)`: enquanto estiver solta.

Exemplo:

```lua
if IsKeyPressed(KEY_SPACE) then
    player.jump_requested = true
end
```

### Mouse

Use `GetMousePosition()`, `GetMouseDelta()`, `IsMouseButtonPressed()`, `IsMouseButtonDown()` e `IsMouseButtonReleased()`. As coordenadas retornadas pelo Launcher são mapeadas para a área lógica do jogo quando aplicável.

### Toque

A Raylib fornece `GetTouchPointCount()`, `GetTouchPosition(index)`, `GetTouchPointId(index)` e funções relacionadas. Os índices dos pontos são zero-based: comece em `0`.

```lua
local count = GetTouchPointCount()
if count > 0 then
    local p = GetTouchPosition(0)
    -- p.x e p.y representam o primeiro toque.
end
```

Uma técnica simples para botões touch é testar se o ponto está dentro de um retângulo:

```lua
local function inside(p, x, y, w, h)
    return p.x >= x and p.x <= x + w
       and p.y >= y and p.y <= y + h
end

if GetTouchPointCount() > 0 then
    local p = GetTouchPosition(0)
    if inside(p, 20, GetScreenHeight() - 100, 90, 80) then
        player.moving_left = true
    end
end
```

Para controles contínuos, atualize o estado enquanto o toque estiver dentro da área; não dependa apenas do frame de toque inicial. Considere que a orientação pode mudar e recalcule os retângulos usando `GetScreenWidth/Height`.

### Gamepad

A Raylib também expõe funções de gamepad, como `IsGamepadAvailable`, `GetGamepadAxisMovement`, `IsGamepadButtonPressed` e `IsGamepadButtonDown`. Verifique disponibilidade antes de ler eixos ou botões.

## 9. Criar interfaces

A API Raylib é suficiente para desenhar menus, HUDs, botões e inventários. A Selene também possui um módulo interno `selene.ui`, usado pelas telas do runtime. Esse módulo é um kit de UI interno; não confunda-o com uma biblioteca de widgets de jogo com contrato público estável. Para jogos, é possível implementar componentes próprios com retângulos, texto, mouse e toque.

Uma estrutura básica de botão:

```lua
local button = { x = 20, y = 20, w = 180, h = 48 }

local function point_in_rect(px, py, r)
    return px >= r.x and px <= r.x + r.w
       and py >= r.y and py <= r.y + r.h
end

local function button_pressed(r)
    if IsMouseButtonPressed(MOUSE_BUTTON_LEFT) then
        local p = GetMousePosition()
        if point_in_rect(p.x, p.y, r) then return true end
    end

    if GetTouchPointCount() > 0 then
        local p = GetTouchPosition(0)
        if point_in_rect(p.x, p.y, r) then return true end
    end

    return false
end

-- Durante o loop:
-- if button_pressed(button) then ... end
-- DrawRectangle(button.x, button.y, button.w, button.h, DARKBLUE)
-- DrawText("JOGAR", button.x + 55, button.y + 14, 20, WHITE)
```

Para interfaces responsivas, calcule posições e tamanhos a partir de `GetScreenWidth()` e `GetScreenHeight()`. Evite fixar coordenadas absolutas para todos os dispositivos.

## 10. Áudio

A Raylib fornece áudio de efeitos e música. O padrão de uso é carregar, reproduzir e liberar:

```lua
InitAudioDevice()

local sound = LoadSound("assets/sounds/jump.wav")
local music = LoadMusicStream("assets/music/theme.ogg")

PlayMusicStream(music)

while not WindowShouldClose() do
    UpdateMusicStream(music)

    if IsKeyPressed(KEY_SPACE) then
        PlaySound(sound)
    end

    BeginDrawing()
        ClearBackground(BLACK)
        DrawText("Áudio ativo", 20, 20, 20, RAYWHITE)
    EndDrawing()
end

StopMusicStream(music)
UnloadMusicStream(music)
UnloadSound(sound)
CloseAudioDevice()
```

O Launcher protege a inicialização e o fechamento do dispositivo de áudio em cenas aninhadas. Ainda assim, cada recurso carregado pelo jogo deve ser liberado explicitamente. Verifique formatos suportados pela versão Raylib incorporada e pela plataforma.

## 11. Arquivos, assets e VFS

O VFS permite que o mesmo caminho lógico funcione em armazenamentos diferentes, sem depender diretamente de caminhos absolutos do sistema operacional.

### Armazenamentos

A ordem de busca de caminhos sem protocolo é:

1. raiz do jogo (pasta que contém o `main.lua`);
2. `internal:` — armazenamento privado da aplicação, gravável;
3. `external:` — armazenamento externo associado ao aplicativo/seleção, conforme plataforma;
4. `user:` — armazenamento de usuário configurado;
5. `assets:` — arquivos empacotados, somente leitura;
6. mounts SAF persistidos e selecionados pelo usuário.

A configuração efetiva de cada armazenamento varia por plataforma. Não presuma que o caminho físico do Android seja igual ao do desktop.

### Caminhos explícitos

```lua
local config = io.open("data/config.txt", "r")
local save = io.open("internal:saves/slot1.dat", "wb")
local bundled = io.open("assets:levels/level1.lua", "r")

local script = loadfile("scripts/enemy.lua")
if script then script() end

local module = require("scripts.player")
```

Com protocolo explícito, o resolvedor usa o armazenamento indicado. Sem protocolo, a raiz do jogo tem prioridade.

As operações de arquivo Lua integradas ao runtime — incluindo `require`, `dofile`, `loadfile`, `io.open`, `io.lines`, `os.remove` e `os.rename` — passam pelo resolvedor VFS.

### Criar e gravar arquivos

```lua
local dir = "internal:saves"
MakeDirectory(dir)

local file = io.open(dir .. "/progress.txt", "w")
if file then
    file:write("level=2\nscore=1500\n")
    file:close()
end
```

Escritas sem protocolo usam a raiz do jogo; se ela for somente leitura (por exemplo, assets empacotados), o runtime redireciona as escritas para armazenamento gravável interno.

### Funções de arquivo expostas pela API Raylib

O bootstrap substitui diversas funções de filesystem da Raylib por implementações VFS, entre elas:

- `FileExists`, `DirectoryExists`, `IsPathFile`;
- `MakeDirectory`, `FileRemove`, `FileRename`, `FileCopy`, `FileMove`;
- `GetFileLength`, `GetFileModTime`;
- `LoadDirectoryFiles`, `LoadDirectoryFilesEx`, `UnloadDirectoryFiles`;
- `GetDirectoryFiles`, `GetDirectoryFilesEx`, `GetDirectoryFileCount`.

As listas de diretório retornadas por esses wrappers são tabelas Lua com `capacity`, `count` e `paths`. O campo `paths` usa índices começando em zero para manter compatibilidade com `FilePathList` da Raylib:

```lua
local list = LoadDirectoryFiles("assets")
for i = 0, list.count - 1 do
    print(list.paths[i])
end
UnloadDirectoryFiles(list)
```

O `UnloadDirectoryFiles` é no-op para essas listas Lua.

**Importante sobre carregadores de recursos:** nem toda função de carregamento de recurso da Raylib é necessariamente um wrapper VFS. Antes de usar um caminho em `LoadTexture`, `LoadModel`, `LoadSound`, `LoadFont` ou função semelhante, confirme que o caminho é acessível pelo backend da plataforma e teste com `FileExists(path)`. Para conteúdo escolhido via SAF, use o caminho/alias montado pelo VFS; não passe uma URI `content://` diretamente à Raylib ou a APIs POSIX. Se o backend do carregador não aceitar o caminho virtual, será necessário materializar/copiar o arquivo para um caminho local suportado antes de carregá-lo. Essa distinção é especialmente importante para modelos GLB com texturas externas.

### Isolamento

Scripts de jogo não podem ler os arquivos internos da API. Caminhos que começam com `api/`, `deps/api/`, `selene/` ou `selene.` são recusados. Isso evita que um jogo dependa de arquivos internos e acesse o código privado do runtime.

## 12. Imagens, fontes e texturas

A Raylib possui APIs para imagens em CPU e texturas na GPU.

Fluxo típico:

1. carregar a imagem;
2. criar uma textura;
3. desenhar a textura;
4. descarregar a textura e a imagem quando não forem mais necessárias.

```lua
local image = LoadImage("assets/textures/tiles.png")
local texture = LoadTextureFromImage(image)
UnloadImage(image)

while not WindowShouldClose() do
    BeginDrawing()
        ClearBackground(RAYWHITE)
        DrawTexture(texture, 100, 100, WHITE)
    EndDrawing()
end

UnloadTexture(texture)
```

Use `LoadTexture` para o caminho direto quando o backend de arquivos aceitar o caminho. `LoadTextureFromImage` separa leitura da imagem e upload para GPU. Texturas ocupam memória de vídeo: descarregue recursos de fases que não estão mais ativas.

Fontes personalizadas usam `LoadFont`/ `LoadFontEx` e devem ser liberadas com `UnloadFont`. Para fontes grandes ou muitos tamanhos, considere atlas e tamanhos apropriados.

## 13. Jogos 3D e modelos

A API Raylib oferece câmera 3D, malhas, materiais, modelos, texturas, animação esquelética e utilitários de geometria.

### Modelo GLB/GLTF

O caminho comum é `LoadModel`:

```lua
local modelPath = "assets/models/character.glb"

if not FileExists(modelPath) then
    error("Modelo não encontrado no VFS: " .. modelPath)
end

local model = LoadModel(modelPath)
if not IsModelValid(model) then
    error("A Raylib não conseguiu carregar o modelo: " .. modelPath)
end

local bounds = GetModelBoundingBox(model)

local camera = Camera3D(
    Vector3(4, 3, 4),
    Vector3(0, 0, 0),
    Vector3(0, 1, 0),
    45,
    CAMERA_PERSPECTIVE
)

while not WindowShouldClose() do
    BeginDrawing()
        ClearBackground({ r=24, g=26, b=34, a=255 })
        BeginMode3D(camera)
            DrawGrid(20, 1)
            DrawModel(model, Vector3(0, 0, 0), 1, WHITE)
            DrawBoundingBox(bounds, YELLOW)
        EndMode3D()
    EndDrawing()
end

UnloadModel(model)
```

`IsModelValid` verifica se o modelo carregado é válido. Em caso de falha, não use o objeto nem acesse `meshCount` antes de verificar sua validade.

### Centralizar e enquadrar

```lua
local bounds = GetModelBoundingBox(model)
local center = Vector3(
    (bounds.min.x + bounds.max.x) * 0.5,
    (bounds.min.y + bounds.max.y) * 0.5,
    (bounds.min.z + bounds.max.z) * 0.5
)
local sizeX = bounds.max.x - bounds.min.x
local sizeY = bounds.max.y - bounds.min.y
local sizeZ = bounds.max.z - bounds.min.z
local maxSize = math.max(sizeX, sizeY, sizeZ)

model.transform = MatrixTranslate(-center.x, -center.y, -center.z)
local distance = math.max(maxSize * 2.8, 1)
```

A distância da câmera também depende do campo de visão e da proporção da tela. Recalcule o enquadramento após trocar de modelo ou alterar o FOV.

### Orientação e escala

Um modelo pode parecer deitado por diferenças entre os eixos usados pelo software de modelagem e a convenção da cena. Não aplique rotações aleatórias: confira o eixo vertical/exportação do modelo e aplique uma transformação explícita ao modelo ou à entidade. A transformação de centralização não corrige orientação.

### Animações

A Raylib oferece funções como `LoadModelAnimations`, `UpdateModelAnimation`, `UpdateModelAnimationBones`, `IsModelAnimationValid`, `UnloadModelAnimation` e `UnloadModelAnimations`. Consulte a assinatura e o exemplo da versão Raylib incluída antes de montar o ciclo de animação.

### Recursos e memória

- `LoadModel` deve ser acompanhado de `UnloadModel`.
- Texturas e materiais podem possuir recursos GPU próprios.
- Não descarregue uma textura ainda referenciada por um material ativo.
- Teste GLB com texturas embutidas e externas, materiais, malhas múltiplas e animações.
- `FileExists` confirma a existência no VFS; não garante que o carregador consiga interpretar o formato ou resolver dependências externas.

## 14. Física: Box2D e Box3D

A Selene gera bindings para as APIs públicas de Box2D e Box3D. Elas estão disponíveis em `selene.box2d` e `selene.box3d`, e seus símbolos também participam da tabela unificada quando não existe colisão de nomes.

Essas bibliotecas são APIs C com estruturas, identificadores e funções próprias. Não confunda os identificadores de corpo/shape com tabelas de entidade do seu jogo. Mantenha uma camada Lua que associe cada ID físico ao objeto de gameplay correspondente.

Estratégia recomendada:

1. criar o mundo de física uma vez;
2. definir gravidade e parâmetros de simulação;
3. criar corpos e formas para entidades;
4. avançar a simulação com passo fixo;
5. copiar as transformações físicas para o estado visual;
6. destruir shapes/corpos e o mundo ao descarregar a cena.

Use o namespace para deixar a origem das funções clara:

```lua
local b2 = selene.box2d
local b3 = selene.box3d

-- Consulte os headers públicos de cada submódulo para os nomes,
-- parâmetros, estruturas e regras de ownership da versão incorporada.
```

Não invente IDs nem assuma que a API Box2D e Box3D têm a mesma assinatura. A referência autoritativa é o header público da versão fixada em `app/src/main/cpp/deps/box2d/include` e `.../box3d/include`, junto dos exemplos oficiais dessas bibliotecas. Os bindings são gerados a partir desses headers.

## 15. Cenas e navegação com Launcher

O Launcher permite que um script execute outro jogo/cena sem criar uma segunda janela nativa. O filho pode ter seu próprio `InitWindow`, loop e `CloseWindow`; essas operações são interceptadas e aplicadas à janela compartilhada.

A API pública principal fica em `launcher` e também é exposta por `selene.launcher`:

- `launcher.run(path, opts)`: empilha e executa uma cena; retorna `ok, err, result`;
- `launcher.navigate(path, opts)`: troca a cena atual sem aumentar o histórico;
- `launcher.back()`: retorna à cena anterior;
- `launcher.home()`: retorna ao script principal;
- `launcher.set_main(path)`: define o script principal;
- `launcher.run_main(opts)`: executa o script principal;
- `launcher.get_main()`: consulta o caminho principal.

Exemplo de menu:

```lua
local function draw_menu()
    BeginDrawing()
        ClearBackground(BLACK)
        DrawText("MEU JOGO", 40, 40, 32, RAYWHITE)
        DrawText("ENTER para jogar", 40, 100, 20, LIGHTGRAY)
    EndDrawing()
end

while not WindowShouldClose() do
    draw_menu()

    if IsKeyPressed(KEY_ENTER) then
        local ok, err = launcher.run("scenes/level_01.lua")
        if not ok then print("Falha ao abrir fase: " .. tostring(err)) end
    end
end
```

O arquivo da cena pode ser um jogo Raylib completo:

```lua
-- scenes/level_01.lua
InitWindow(960, 540, "Fase 1")
SetTargetFPS(60)

while not WindowShouldClose() do
    BeginDrawing()
        ClearBackground(DARKBLUE)
        DrawText("Fase 1 - ESC para voltar", 30, 30, 24, WHITE)
    EndDrawing()
end

CloseWindow()
```

O Launcher intercepta o fechamento do filho. No desktop, ESC é a tecla de saída padrão da cena, salvo configuração diferente. Em Android, o botão Voltar é integrado ao fluxo do Launcher. Para navegação por botões, chame `launcher.back()`.

Chame `launcher.run` fora de um bloco `BeginDrawing/EndDrawing` do pai. A função é bloqueante: o script chamador fica suspenso até a cena terminar.

## 16. Eventos, foco e redimensionamento

O bootstrap instala um gerenciador de eventos Lua:

```lua
local resize_id = selene.on_event("resize", function(width, height)
    print("Nova resolução:", width, height)
end)

selene.on_event("orientation", function(orientation, width, height)
    print("Orientação:", orientation, width, height)
end)

selene.on_event("focus", function(focused)
    if focused then
        print("Aplicação em foco")
    else
        print("Aplicação perdeu o foco")
    end
end)

selene.once_event("close", function()
    print("Cena encerrando")
end)

-- Remove um listener pelo ID retornado:
selene.off_event("resize", resize_id)
```

Eventos também podem ser emitidos por código Lua com `selene.emit_event(nome, ...)`. Os callbacks são protegidos por `pcall`; um erro em um listener é registrado e não deve interromper os demais listeners.

O runtime também chama funções globais opcionais `resize(width, height)` e `focus(focused)` quando presentes. Evite duplicar a mesma lógica em callbacks globais e no Event Manager sem necessidade.

No Android, notificações nativas são enfileiradas e entregues no ponto seguro de processamento do Core. Não execute operações gráficas ou Lua diretamente de callbacks JNI/threads de plataforma.

## 17. Recursos específicos do Android

Os recursos Android ficam no namespace `selene.android` e também podem ser acessados por `selene.android`/globais quando exportados pelo bootstrap.

### Orientação

```lua
selene.android.setOrientation("landscape")
-- valores aceitos incluem portrait, landscape, sensor, full_sensor e locked
selene.android.unlockOrientation()
```

A mudança de orientação altera as dimensões da superfície. Recalcule layouts e viewports usando `GetScreenWidth()` e `GetScreenHeight()`; não mantenha dimensões antigas em cache.

### Sensores

```lua
local android = selene.android
android.initializeSensors()

if android.isSensorAvailable(android.SENSOR_ACCELEROMETER) then
    android.enableSensor(android.SENSOR_ACCELEROMETER)
    local acceleration = android.getAccelerometer()
    print(acceleration.x, acceleration.y, acceleration.z)
end
```

Desative sensores quando não forem mais necessários. Disponibilidade e frequência de atualização dependem do dispositivo.

### Teclado virtual

```lua
selene.android.showSoftKeyboard()
-- Consulte getLastSoftKeyChar()/getLastSoftKeyUnicode() durante a entrada.
selene.android.hideSoftKeyboard()
```

### Toast e notificações

```lua
selene.android.toast("Jogo salvo")

selene.android.requestNotificationPermission()
if selene.android.hasNotificationPermission() then
    selene.android.notify({
        id = 100,
        title = "Selene",
        text = "Objetivo concluído"
    })
end
```

A API Android não existe em todas as plataformas. Verifique `selene.android.isAvailable()` antes de chamá-la em um jogo multiplataforma. Não use métodos Android como requisito para a lógica principal do jogo.

### Pastas SAF

O seletor de pasta é operado pelo runtime e pelo VFS. Depois de selecionar uma pasta, seus arquivos ficam disponíveis através do alias/mount virtual fornecido pelo VFS. Não trate uma URI `content://` como caminho de arquivo normal.

## 18. Depuração e erros comuns

### Tela No Game

Significa que o runtime não encontrou `main.lua` nos armazenamentos pesquisados. Confira o nome exato do arquivo e selecione a pasta que contém o jogo, não apenas a pasta pai errada.

### Tela de erro Lua

Indica erro de sintaxe, módulo ausente, acesso negado ou erro em tempo de execução. A tela No Game não é usada para esconder erros reais.

### Arquivo ou modelo não encontrado

1. imprima o caminho exato usado;
2. verifique `FileExists(path)`;
3. confira maiúsculas/minúsculas e extensão;
4. confirme que o arquivo está dentro da raiz selecionada ou em um armazenamento montado;
5. se for um modelo com arquivos auxiliares, confira texturas e demais dependências;
6. não passe URI SAF diretamente a carregadores nativos.

### Função nil

Confirme se o símbolo existe no módulo esperado e se pertence à versão das bibliotecas incorporadas. Use `selene.raylib`, `selene.box2d` ou `selene.box3d` para evitar colisões de nomes.

### Modelo inválido

Verifique `IsModelValid(model)` antes de consultar os campos do modelo. A existência do arquivo não garante que o formato esteja íntegro ou seja suportado.

### Tela preta ou proporção errada

- confirme que todo `BeginDrawing` tem `EndDrawing`;
- confirme que os blocos 2D/3D são fechados;
- recalcule layout após resize/orientation;
- consulte dimensões atuais, não valores fixos antigos;
- verifique câmera, near/far plane e posição do objeto.

### Crash após carregar recursos

Libere recursos apenas uma vez e na ordem adequada. Não use handles depois de `Unload*`. Evite manter recursos GPU entre contextos gráficos destruídos/recriados sem uma estratégia de recarga.

### Logs

Use `print()` para mensagens de desenvolvimento. O runtime encaminha os logs para os mecanismos de log da plataforma. No Android, use Logcat para mensagens nativas e Lua.

## 19. Boas práticas e desempenho

- Use `GetFrameTime()` para movimento e animação independentes de FPS.
- Para física, prefira passo fixo e acumulação de tempo.
- Carregue texturas, modelos, sons e fontes ao entrar na cena; não carregue em todo frame.
- Libere recursos ao sair da cena.
- Evite criar tabelas e strings temporárias em loops muito quentes.
- Agrupe chamadas de desenho quando isso reduzir mudanças de estado.
- Use resolução e qualidade de textura apropriadas para dispositivos móveis.
- Recalcule UI quando a dimensão ou orientação mudar.
- Separe dados, lógica, entrada e renderização.
- Prefira caminhos relativos à raiz do jogo.
- Salve progresso em `internal:` ou `user:`, não em `assets:`.
- Não acesse FFI no código de jogo.
- Não altere arquivos internos de `deps/api` para resolver um problema de jogo.
- Faça testes em cada plataforma alvo; o mesmo formato de arquivo pode depender de codecs, drivers ou capacidades diferentes.

## 20. Baixar e instalar a Selene

A Selene é distribuída como aplicativo pronto para uso. O desenvolvedor de jogos não precisa compilar o runtime.

### Baixar a versão mais recente

Acesse a [página oficial de Releases](https://github.com/Haruki-Hotarou-2021/Selene/releases/latest) e escolha o arquivo correspondente ao dispositivo:

- **Desktop:** selecione o pacote para o sistema operacional indicado na release. Se houver mais de um formato, escolha o apropriado para sua instalação.
- **Android/mobile:** selecione o pacote mobile disponibilizado, instale-o e conceda as permissões solicitadas durante o uso.
- **Outras plataformas:** utilize somente pacotes identificados como disponíveis na release. Não presuma que um alvo experimental tenha uma versão pronta para uso.

Se a página não apresentar um pacote para seu dispositivo, significa que não há um artefato publicado para essa combinação naquela versão.

### Criar a pasta do jogo

Crie uma pasta independente para cada jogo. Por exemplo:

```text
MeuJogo/
├── main.lua
├── scripts/
├── scenes/
└── assets/
    ├── textures/
    ├── models/
    ├── sounds/
    └── fonts/
```

O arquivo `main.lua` é o ponto de entrada. Comece com o exemplo do capítulo 4 e salve-o nesse arquivo.

### Abrir e executar o projeto

1. Inicie o aplicativo Selene.
2. Quando o Launcher solicitar um jogo ou uma pasta, escolha a pasta `MeuJogo` que contém o `main.lua`.
3. O runtime encontrará o ponto de entrada e executará o script.
4. Para alterar o jogo, edite os arquivos Lua no seu editor, salve as mudanças e reinicie/recarregue o jogo pelo fluxo disponível no Launcher.

No Android, a seleção de pasta utiliza o seletor de documentos do sistema (SAF). Escolha a pasta do projeto e conceda acesso quando o Android solicitar. Mantenha os assets dentro dessa pasta ou em um armazenamento que o jogo tenha permissão para acessar.

### Distribuir seu jogo

Mantenha os scripts e assets do jogo organizados na pasta do projeto. Para compartilhar o projeto, distribua essa pasta ou um arquivo compactado com a mesma estrutura. Quem for executar o jogo deverá ter a Selene instalada na plataforma compatível e abrir a pasta do jogo pelo Launcher.

## 21. Consultar a API e continuar aprendendo

A Selene disponibiliza a API de gráficos, áudio, entrada, matemática, câmera e física através de funções globais e dos namespaces `selene`, `sel` e `rl`. Consulte os capítulos deste guia para exemplos por funcionalidade.

Para detalhes das funções herdadas de bibliotecas conhecidas, estas referências públicas são úteis:

- [Raylib cheatsheet](https://www.raylib.com/cheatsheet/cheatsheet.html) — funções de janela, desenho 2D/3D, entrada, áudio e recursos.
- [Exemplos Raylib](https://www.raylib.com/examples.html) — exemplos práticos de gráficos, modelos, shaders e áudio.
- [Manual Lua 5.1](https://www.lua.org/manual/5.1/) — linguagem Lua compatível com o ambiente LuaJIT.
- [LuaJIT](https://luajit.org/) — informações sobre o runtime LuaJIT.
- [Box2D](https://box2d.org/) — conceitos e documentação da biblioteca de física 2D.

A API disponível pode variar conforme a versão instalada da Selene. Quando uma função ou constante não estiver presente, confira se ela pertence à versão da biblioteca usada pelo runtime e se está exposta pela API Lua da Selene. Não é necessário acessar arquivos internos do aplicativo para criar jogos.

## 22. Glossário

- **Binding:** camada que disponibiliza uma função C para Lua.
- **Bootstrap:** código interno que prepara a API e inicia o jogo.
- **Core:** serviços comuns do framework, independentes de plataforma.
- **Cena:** script Lua executado pelo Launcher como uma tela/jogo.
- **SAF:** Storage Access Framework do Android, usado para conceder acesso a pastas.
- **VFS:** Virtual File System; sistema de caminhos virtuais e múltiplos armazenamentos.
- **ABI:** interface binária entre código compilado e biblioteca.
- **Handle:** identificador/estrutura de um recurso carregado, como textura, som ou modelo.

---

## Próximo passo recomendado

Comece pelo exemplo do capítulo 4, depois transforme-o em um projeto com módulos e assets. Em seguida, adicione entrada touch, cenas com Launcher e recursos 2D/3D. Assim você aprende a API em camadas, sem precisar começar pelos detalhes internos do C ou do FFI.
