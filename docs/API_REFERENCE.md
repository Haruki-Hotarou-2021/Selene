# Referência da API Selene

Esta página é um índice de consulta da API Lua disponibilizada pela Selene. Ela descreve os namespaces e as convenções de uso e aponta para as referências detalhadas das bibliotecas que compõem a API.

A API é carregada automaticamente quando o jogo inicia. Não é necessário importar bindings ou bibliotecas nativas.

```lua
-- As três formas acessam a API unificada:
DrawText("Selene", 20, 20, 24, WHITE)
selene.DrawText("Selene", 20, 20, 24, WHITE)
sel.DrawText("Selene", 20, 20, 24, WHITE)
rl.DrawText("Selene", 20, 20, 24, WHITE)
```

## Visão geral dos namespaces

| Namespace | Conteúdo |
|---|---|
| Globais / `selene` / `sel` / `rl` | API unificada, funções e constantes disponíveis ao jogo |
| `selene.raylib` | Janela, desenho 2D/3D, texturas, modelos, áudio, entrada, arquivos e shaders |
| `selene.raymath` | Vetores, matrizes, quaternions, interpolação e operações matemáticas |
| `selene.rcamera` | Utilitários para câmeras 2D e 3D |
| `selene.rlgl` | Funções gráficas de baixo nível |
| `selene.box2d` | Física 2D |
| `selene.box3d` | Física 3D |
| `selene.android` | Recursos específicos do Android |
| `selene.launcher` / `launcher` | Execução isolada de scripts e contextos |
| `selene.graphics.scenes` / `selene.scenes` | Gerenciamento de cenas e histórico de navegação |

Os nomes globais são publicados sem substituir globais Lua que já existam. Em caso de colisão entre nomes de módulos, use o namespace específico.

## Convenções de tipos

Os tipos gráficos usuais podem ser construídos com as funções correspondentes ou informados como tabelas Lua com os campos esperados.

```lua
local p2 = Vector2(10, 20)
local p3 = Vector3(1, 2, 3)
local color = Color(255, 120, 40, 255)
local rect = Rectangle(10, 10, 100, 50)
local camera = Camera3D(
    Vector3(4, 3, 4),
    Vector3(0, 0, 0),
    Vector3(0, 1, 0),
    45,
    CAMERA_PERSPECTIVE
)
```

Em muitas funções, tabelas com os campos `x`, `y`, `z`, `r`, `g`, `b`, `a`, `width` e `height` são aceitas no lugar dos structs correspondentes. Consulte a assinatura da função para os casos específicos.

## API própria da Selene

### Eventos

| Função | Descrição |
|---|---|
| `selene.on_event(name, callback)` | Registra um ouvinte e retorna seu identificador |
| `selene.once_event(name, callback)` | Registra um ouvinte que será executado uma vez |
| `selene.off_event(name[, callback_or_id])` | Remove um ouvinte ou todos os ouvintes do evento |
| `selene.emit_event(name, ...)` | Dispara o evento e retorna a quantidade de callbacks chamados |
| `selene.poll_events()` | Processa eventos pendentes |

Exemplo:

```lua
local id = selene.on_event("item_collected", function(item)
    print("Coletado:", item)
end)

selene.emit_event("item_collected", "key")
selene.off_event("item_collected", id)
```

Eventos comuns incluem `resize`, `focus`, `blur` e `orientation`. Os nomes não diferenciam maiúsculas de minúsculas.

### Configuração de leitura/escrita dos aliases

| Função | Descrição |
|---|---|
| `selene.set_readonly(boolean)` | Define se `selene`, `sel` e `rl` são somente leitura |
| `selene.set_readonly(options)` | Configura cada alias separadamente |
| `selene.get_readonly()` | Retorna uma cópia da configuração |

```lua
selene.set_readonly(true)
local state = selene.get_readonly()
selene.set_readonly(false)
```

## Cenas e histórico de navegação

O gerenciamento de navegação fica em `selene.graphics.scenes`. A biblioteca mantém um histórico independente dos contextos internos usados pelo Launcher para restaurar recursos, janela, áudio e estado Lua.

```lua
local scenes = selene.scenes -- também disponível como global scenes e sel.scenes
-- Também disponível com: local scenes = require("selene.graphics.scenes")

-- Empilha e executa uma cena. A chamada retorna quando ela termina
-- ou quando o usuário usa Voltar.
scenes.goTo("screens/settings.lua") -- alias de scenes.push()
-- scenes.push("screens/settings.lua") também é válido

-- Em uma cena filha, volta à cena anterior:
scenes.back()

-- Consulta a navegação atual:
print(scenes.current())
print(scenes.depth())

for index, path in ipairs(scenes.history()) do
    print(index, path)
end

if scenes.can_back() then
    print("Existe uma cena anterior")
end
```

O ESC e o botão Voltar do Android usam automaticamente o histórico dessa biblioteca. Cada pressionamento retorna uma cena; o diálogo de saída só aparece quando a pilha chega à raiz. A chamada `scenes.back()` pode ser usada em botões da interface e retorna `false` quando não existe cena anterior.

| Função | Descrição |
|---|---|
| `scenes.push(path[, opts])` / `scenes.goTo(path[, opts])` | Executa uma nova cena e a adiciona ao histórico |
| `scenes.back()` / `scenes.pop()` | Encerra a cena atual e retorna à anterior |
| `scenes.replace(path[, opts])` | Substitui a cena atual sem adicionar um nível ao histórico |
| `scenes.home()` | Retorna à cena raiz, encerrando as cenas intermediárias |
| `scenes.can_back()` | Informa se há uma cena anterior |
| `scenes.current()` | Retorna o caminho/nome da cena atual |
| `scenes.history()` | Retorna uma cópia do histórico, da raiz à cena atual |
| `scenes.depth()` | Retorna a quantidade de entradas do histórico |
| `scenes.set_root(path)` | Define a raiz do histórico |
| `scenes.set_history_enabled(boolean)` | Ativa ou desativa o histórico |
| `scenes.enable_history()` / `scenes.disable_history()` | Atalhos para ativar/desativar o histórico |
| `scenes.set_orientation_isolation(boolean)` | Ativa/desativa o isolamento da orientação entre cenas |\n| `scenes.is_orientation_isolation_enabled()` | Consulta se o isolamento está ativo |

`scenes.replace(path)` substitui uma cena aberta por `scenes.push`; a cena raiz não é substituível por essa operação. `scenes.home()` encerra as cenas intermediárias e retorna ao contexto raiz do bootstrap.

A configuração inicial fica em `selene/config.lua`:

```lua
return {
    history = true,
    exit_popup = true,
    orientation_isolation = true,
    default_orientation = "unspecified",
}
```

Com `history = false`, o ESC pode abrir o diálogo imediatamente. Com o histórico ativo, o diálogo só aparece depois que todas as cenas anteriores forem percorridas. `exit_popup = false` desativa o diálogo e solicita a saída quando o usuário chega à raiz e pressiona Voltar. `orientation_isolation = true` (padrão) faz cada cena usar `default_orientation` ou uma orientação definida pela própria cena com `selene.android.setOrientation()`, restaurando a orientação da cena anterior ao voltar. Use `scenes.set_orientation_isolation(false)` para desativar em runtime. Também é possível sobrescrever por chamada com `scenes.push(path, { orientation_isolation = false })` ou definir `orientation = "portrait"` nas opções da cena.

**Importante:** `launcher.run(path)` continua disponível para executar um script em contexto isolado, mas não registra navegação. Para telas e menus que devem participar do histórico, use `scenes.push(path)`.

## Raylib — API principal

A Raylib fornece a maior parte das funções usadas no desenvolvimento de jogos.

| Área | Principais recursos |
|---|---|
| Janela e monitor | Inicialização, dimensões, título, fullscreen, monitor e flags |
| Desenho 2D | Pixels, linhas, círculos, retângulos, polígonos e texto |
| Câmera 2D | Transformação do mundo, zoom e rotação |
| Imagens e texturas | Carregar, gerar, atualizar, desenhar e liberar |
| Fontes | Carregar fontes, medir e desenhar texto |
| Shapes e colisão | Testes entre pontos, retângulos, círculos, linhas e polígonos |
| Desenho 3D | Primitivas, malhas, materiais, modelos e instâncias |
| Câmera 3D | Câmeras e modos de projeção |
| Modelos e animações | Carregar modelos, materiais e animações esqueléticas |
| Shaders | Carregar shaders e enviar uniforms |
| Áudio | Sons, música, streams, dispositivos e controles |
| Teclado | Estado de teclas e caracteres |
| Mouse | Posição, movimento, roda e botões |
| Toque | Pontos e posições de toque |
| Gamepad | Disponibilidade, botões e eixos |
| Sistema | Tempo, FPS, clipboard, logging e informações da plataforma |
| Arquivos | Arquivos, diretórios, leitura, escrita e listagem |

**Referência detalhada:** [Raylib Cheatsheet](https://www.raylib.com/cheatsheet/cheatsheet.html).

### Funções de uso frequente

| Função | Finalidade |
|---|---|
| `WindowShouldClose()` | Verifica se o loop deve terminar |
| `SetTargetFPS(fps)` | Define limite de FPS |
| `GetFrameTime()` | Obtém delta time em segundos |
| `GetTime()` | Obtém tempo decorrido |
| `GetFPS()` | Obtém FPS atual |
| `GetScreenWidth/Height()` | Obtém dimensões lógicas |
| `BeginDrawing()/EndDrawing()` | Inicia e finaliza um frame |
| `ClearBackground(color)` | Limpa a tela |
| `BeginMode2D(camera)/EndMode2D()` | Ativa/desativa câmera 2D |
| `BeginMode3D(camera)/EndMode3D()` | Ativa/desativa câmera 3D |
| `LoadTexture(path)` / `UnloadTexture(texture)` | Gerencia textura |
| `LoadModel(path)` / `UnloadModel(model)` | Gerencia modelo 3D |
| `LoadSound(path)` / `PlaySound(sound)` | Reproduz efeito sonoro |
| `LoadMusicStream(path)` / `UpdateMusicStream(music)` | Reproduz música em fluxo |
| `IsKeyPressed(key)` / `IsKeyDown(key)` | Consulta teclado |
| `GetMousePosition()` | Consulta posição do mouse |
| `GetTouchPointCount()` / `GetTouchPosition(index)` | Consulta toque |

A lista acima é uma seleção para consulta rápida, não uma lista limitativa. A cheatsheet oficial contém as assinaturas e a descrição das funções Raylib.

## Raymath

O namespace `selene.raymath` contém funções matemáticas para jogos 2D e 3D.

Principais grupos:

- Vetores 2D: criação, soma, subtração, escala, comprimento, distância, normalização, produto escalar, rotação e interpolação.
- Vetores 3D: operações vetoriais, produto vetorial, produto escalar, distância, normalização e transformação.
- Quaternions: criação, normalização, interpolação, composição e conversão.
- Matrizes: identidade, translação, rotação, escala, multiplicação, inversão e transformação.
- Utilitários: clamp, lerp, remapeamento, ângulos e conversões.

**Referência:** [Raylib Cheatsheet — Raymath](https://www.raylib.com/cheatsheet/cheatsheet.html).

## RCamera

O namespace `selene.rcamera` reúne funções auxiliares de câmera. Use-o para atualizar câmeras 2D/3D e realizar operações como cálculo de movimento, rotação, zoom e conversões relacionadas à câmera.

**Referência:** [Raylib Cheatsheet](https://www.raylib.com/cheatsheet/cheatsheet.html).

## RLGL

O namespace `selene.rlgl` oferece acesso às operações gráficas de baixo nível da Raylib. É destinado a casos avançados, como desenho customizado, buffers, matrizes, shaders e gerenciamento de estado gráfico. Para jogos comuns, prefira as funções de alto nível da Raylib.

**Referência:** [Raylib — rlgl](https://github.com/raysan5/raylib).

## Box2D — Física 2D

Namespace: `selene.box2d`.

O Box2D oferece:

- mundos e simulação;
- corpos estáticos, cinemáticos e dinâmicos;
- formas e colisores;
- juntas;
- contatos e sensores;
- ray casts e consultas espaciais;
- callbacks e depuração.

O módulo disponibiliza os símbolos exportados pela versão incorporada do Box2D. As funções usam os nomes C originais, normalmente com prefixo `b2`.

**Referência conceitual e de funções:** [Box2D Documentation](https://box2d.org/documentation/).

## Box3D — Física 3D

Namespace: `selene.box3d`.

O Box3D oferece:

- mundos 3D e simulação;
- corpos e formas;
- malhas, hulls e height fields;
- juntas;
- colisões, contatos e sensores;
- ray casts, shape casts e consultas;
- gravação e reprodução de simulações;
- ferramentas de depuração.

As funções preservam os nomes do módulo Box3D, normalmente com prefixo `b3`. Consulte a documentação da versão correspondente da biblioteca para o significado de cada estrutura e parâmetro.

## Selene Android

Namespace: `selene.android`. As funções Android devem ser chamadas somente quando `selene.android.isAvailable()` retornar verdadeiro.

### Disponibilidade e sensores

| Função/constante | Descrição |
|---|---|
| `isAvailable()` / `isAndroid()` | Informa se os recursos Android estão disponíveis |
| `getSafMountCount()` | Quantidade de pastas SAF montadas |
| `initializeSensors()` | Inicializa acesso aos sensores |
| `enableSensor(sensor)` | Ativa um sensor |
| `disableSensor(sensor)` | Desativa um sensor |
| `isSensorAvailable(sensor)` | Verifica disponibilidade |
| `getAccelerometer()` | Retorna aceleração nos eixos x, y e z |
| `getGyroscope()` | Retorna velocidade angular nos eixos x, y e z |
| `SENSOR_ACCELEROMETER` | Identificador do acelerômetro |
| `SENSOR_GYROSCOPE` | Identificador do giroscópio |

### Orientação

| Função | Descrição |
|---|---|
| `setOrientation(value)` | Define orientação por nome ou constante |
| `getOrientation()` | Retorna orientação atual |
| `unlockOrientation()` | Libera orientação usando todos os sensores |
| `portrait()`, `portraitReversed()` | Define orientação retrato |
| `landscape()`, `landscapeReversed()` | Define orientação paisagem |
| `sensorOrientation()`, `fullSensor()` | Usa orientação determinada por sensores |
| `userOrientation()`, `fullUser()` | Usa orientação preferida pelo usuário |
| `lockOrientation()` | Bloqueia a orientação atual |

Constantes disponíveis: `ORIENTATION_PORTRAIT`, `ORIENTATION_PORTRAIT_REVERSED`, `ORIENTATION_LANDSCAPE`, `ORIENTATION_LANDSCAPE_REVERSED`, `ORIENTATION_SENSOR`, `ORIENTATION_FULL_SENSOR`, `ORIENTATION_USER`, `ORIENTATION_LOCKED`, `ORIENTATION_UNSPECIFIED`, `ORIENTATION_BEHIND`, `ORIENTATION_NOSENSOR`, `ORIENTATION_SENSOR_LANDSCAPE`, `ORIENTATION_SENSOR_PORTRAIT`, `ORIENTATION_USER_LANDSCAPE`, `ORIENTATION_USER_PORTRAIT` e `ORIENTATION_FULL_USER`.

### Teclado virtual

| Função | Descrição |
|---|---|
| `showSoftKeyboard()` | Exibe o teclado virtual |
| `hideSoftKeyboard()` | Oculta o teclado virtual |
| `getLastSoftKeyCode()` | Código da última tecla |
| `getLastSoftKeyLabel()` | Identificador/label da última tecla |
| `getLastSoftKeyUnicode()` | Valor Unicode da última tecla |
| `getLastSoftKeyChar()` | Retorna caractere correspondente quando disponível |
| `clearLastSoftKey()` | Limpa o estado da última tecla |

### Toasts e notificações

| Função | Descrição |
|---|---|
| `toast(text, options)` | Exibe mensagem temporária |
| `notify(options)` | Cria notificação |
| `notifyBigText(options)` | Notificação com texto expandido |
| `notifyBigPicture(options)` | Notificação com imagem expandida |
| `notifyInbox(options)` | Notificação no estilo caixa de entrada |
| `notifyProgress(options)` | Notificação com progresso |
| `cancelNotification(id)` | Cancela uma notificação |
| `cancelAllNotifications()` | Cancela todas as notificações |
| `requestNotificationPermission()` | Solicita permissão de notificação |
| `hasNotificationPermission()` | Verifica permissão |
| `getNotificationReply()` | Consome resposta enviada pela notificação |
| `getNotificationAction()` | Consome ação selecionada na notificação |

As opções de notificação são fornecidas em uma tabela Lua. Os campos aceitos dependem do estilo selecionado e da versão Android.

## Launcher

O namespace `selene.launcher` e a tabela global `launcher` oferecem gerenciamento de cenas e execução. Para a maioria dos jogos, basta manter o loop principal em `main.lua`. O gerenciamento explícito é útil para aplicações que precisam alternar entre cenas isoladas.

A API do Launcher é voltada ao ciclo de vida do jogo; não tente criar uma janela nativa adicional.

## Arquivos e VFS

As funções Lua de arquivos (`io.open`, `loadfile`, `dofile`, `require`) e as funções de filesystem integradas usam os caminhos reconhecidos pela Selene.

Os principais prefixos são `assets:`, `internal:`, `external:` e `user:`. O acesso a pastas escolhidas pelo usuário pode ser feito por mounts SAF no Android.

Funções de filesystem frequentemente usadas incluem `FileExists`, `DirectoryExists`, `MakeDirectory`, `FileRemove`, `FileRename`, `FileCopy`, `FileMove`, `GetFileLength`, `GetFileModTime`, `LoadDirectoryFiles` e `LoadDirectoryFilesEx`.

## Como consultar uma função

Para cada função, consulte:

1. o namespace ao qual pertence;
2. os tipos e a ordem dos argumentos;
3. o tipo de retorno;
4. se o recurso precisa ser liberado;
5. se a função depende de uma plataforma específica.

Exemplo de gerenciamento de recurso:

```lua
local image = LoadImage("assets/images/logo.png")
local texture = LoadTextureFromImage(image)
UnloadImage(image)

-- Use texture durante o jogo.
-- Ao terminar:
UnloadTexture(texture)
```

## Documentação externa complementar

- [Raylib — Cheatsheet e API](https://www.raylib.com/cheatsheet/cheatsheet.html)
- [Raylib — documentação e exemplos](https://www.raylib.com/)
- [Box2D — documentação](https://box2d.org/documentation/)
- [LÖVE — tutoriais e referência](https://love2d.org/wiki/Main_Page)
- [LÖVR — guias e API](https://lovr.org/docs/)


## Índice de funções exportadas

Esta seção lista os nomes de funções declarados nas APIs Lua dos módulos distribuídos. Use a busca do navegador/editor para localizar um símbolo. A assinatura e os tipos detalhados devem ser consultados na documentação do módulo correspondente.

### Raylib (620 funções)

```text
AttachAudioMixedProcessor
AttachAudioStreamProcessor
BeginBlendMode
BeginDrawing
BeginMode2D
BeginMode3D
BeginScissorMode
BeginShaderMode
BeginTextureMode
BeginVrStereoMode
ChangeDirectory
CheckCollisionBoxSphere
CheckCollisionBoxes
CheckCollisionCircleLine
CheckCollisionCircleRec
CheckCollisionCircles
CheckCollisionLines
CheckCollisionPointCircle
CheckCollisionPointLine
CheckCollisionPointPoly
CheckCollisionPointRec
CheckCollisionPointTriangle
CheckCollisionRecs
CheckCollisionSpheres
ClearBackground
ClearWindowState
CloseAudioDevice
CloseWindow
CodepointToUTF8
ColorAlpha
ColorAlphaBlend
ColorBrightness
ColorContrast
ColorFromHSV
ColorFromNormalized
ColorIsEqual
ColorLerp
ColorNormalize
ColorTint
ColorToHSV
ColorToInt
CompressData
ComputeCRC32
ComputeMD5
ComputeSHA1
ComputeSHA256
DecodeDataBase64
DecompressData
DetachAudioMixedProcessor
DetachAudioStreamProcessor
DirectoryExists
DisableCursor
DisableEventWaiting
DrawBillboard
DrawBillboardPro
DrawBillboardRec
DrawBoundingBox
DrawCapsule
DrawCapsuleWires
DrawCircle
DrawCircle3D
DrawCircleGradient
DrawCircleLines
DrawCircleLinesEx
DrawCircleLinesV
DrawCircleSector
DrawCircleSectorLines
DrawCircleSectorLinesEx
DrawCircleV
DrawCube
DrawCubeV
DrawCubeWires
DrawCubeWiresV
DrawCylinder
DrawCylinderEx
DrawCylinderWires
DrawCylinderWiresEx
DrawEllipse
DrawEllipseLines
DrawEllipseLinesEx
DrawEllipseLinesV
DrawEllipseV
DrawFPS
DrawGrid
DrawLine
DrawLine3D
DrawLineBezier
DrawLineDashed
DrawLineEx
DrawLineStrip
DrawLineV
DrawMesh
DrawMeshInstanced
DrawModel
DrawModelEx
DrawModelWires
DrawModelWiresEx
DrawPixel
DrawPixelV
DrawPlane
DrawPoint3D
DrawPoly
DrawPolyLines
DrawPolyLinesEx
DrawRay
DrawRectangle
DrawRectangleGradientEx
DrawRectangleGradientH
DrawRectangleGradientV
DrawRectangleLines
DrawRectangleLinesEx
DrawRectanglePro
DrawRectangleRec
DrawRectangleRounded
DrawRectangleRoundedLines
DrawRectangleRoundedLinesEx
DrawRectangleV
DrawRing
DrawRingLines
DrawRingLinesEx
DrawSphere
DrawSphereEx
DrawSphereWires
DrawSplineBasis
DrawSplineBezierCubic
DrawSplineBezierQuadratic
DrawSplineCatmullRom
DrawSplineLinear
DrawSplineSegmentBasis
DrawSplineSegmentBezierCubic
DrawSplineSegmentBezierQuadratic
DrawSplineSegmentCatmullRom
DrawSplineSegmentLinear
DrawText
DrawTextCodepoint
DrawTextCodepoints
DrawTextEx
DrawTextPro
DrawTexture
DrawTextureEx
DrawTextureNPatch
DrawTexturePro
DrawTextureRec
DrawTextureV
DrawTriangle
DrawTriangle3D
DrawTriangleFan
DrawTriangleGradient
DrawTriangleLines
DrawTriangleLinesEx
DrawTriangleStrip
DrawTriangleStrip3D
EnableCursor
EnableEventWaiting
EncodeDataBase64
EndBlendMode
EndDrawing
EndMode2D
EndMode3D
EndScissorMode
EndShaderMode
EndTextureMode
EndVrStereoMode
ExportAutomationEventList
ExportDataAsCode
ExportFontAsCode
ExportImage
ExportImageAsCode
ExportImageToMemory
ExportMesh
ExportMeshAsCode
ExportWave
ExportWaveAsCode
Fade
FileCopy
FileExists
FileMove
FileRemove
FileRename
FileTextFindIndex
FileTextReplace
GenImageCellular
GenImageChecked
GenImageColor
GenImageFontAtlas
GenImageGradientLinear
GenImageGradientRadial
GenImageGradientSquare
GenImagePerlinNoise
GenImageText
GenImageWhiteNoise
GenMeshCone
GenMeshCube
GenMeshCubicmap
GenMeshCylinder
GenMeshHeightmap
GenMeshHemiSphere
GenMeshKnot
GenMeshPlane
GenMeshPoly
GenMeshSphere
GenMeshTangents
GenMeshTorus
GenTextureMipmaps
GetApplicationDirectory
GetCameraMatrix
GetCameraMatrix2D
GetCharPressed
GetClipboardImage
GetClipboardText
GetCodepoint
GetCodepointCount
GetCodepointNext
GetCodepointPrevious
GetCollisionRec
GetColor
GetCurrentMonitor
GetDirectoryFileCount
GetDirectoryFileCountEx
GetDirectoryPath
GetFPS
GetFileExtension
GetFileLength
GetFileModTime
GetFileName
GetFileNameWithoutExt
GetFontDefault
GetFrameTime
GetGamepadAxisCount
GetGamepadAxisMovement
GetGamepadButtonPressed
GetGamepadName
GetGestureDetected
GetGestureDragAngle
GetGestureDragVector
GetGestureHoldDuration
GetGesturePinchAngle
GetGesturePinchVector
GetGlyphAtlasRec
GetGlyphIndex
GetGlyphInfo
GetImageAlphaBorder
GetImageColor
GetKeyName
GetKeyPressed
GetMasterVolume
GetMeshBoundingBox
GetModelBoundingBox
GetMonitorCount
GetMonitorHeight
GetMonitorName
GetMonitorPhysicalHeight
GetMonitorPhysicalWidth
GetMonitorPosition
GetMonitorRefreshRate
GetMonitorWidth
GetMouseDelta
GetMousePosition
GetMouseWheelMove
GetMouseWheelMoveV
GetMouseX
GetMouseY
GetMusicTimeLength
GetMusicTimePlayed
GetPixelColor
GetPixelDataSize
GetPrevDirectoryPath
GetRandomValue
GetRayCollisionBox
GetRayCollisionMesh
GetRayCollisionQuad
GetRayCollisionSphere
GetRayCollisionTriangle
GetRenderHeight
GetRenderWidth
GetScreenHeight
GetScreenToWorld2D
GetScreenToWorldRay
GetScreenToWorldRayEx
GetScreenWidth
GetShaderLocation
GetShaderLocationAttrib
GetShapesTexture
GetShapesTextureRectangle
GetSplinePointBasis
GetSplinePointBezierCubic
GetSplinePointBezierQuadratic
GetSplinePointCatmullRom
GetSplinePointLinear
GetTextBetween
GetTime
GetTouchPointCount
GetTouchPointId
GetTouchPosition
GetTouchX
GetTouchY
GetWindowHandle
GetWindowPosition
GetWindowScaleDPI
GetWorkingDirectory
GetWorldToScreen
GetWorldToScreen2D
GetWorldToScreenEx
HideCursor
ImageAlphaClear
ImageAlphaCrop
ImageAlphaMask
ImageAlphaPremultiply
ImageBlurGaussian
ImageClearBackground
ImageColorBrightness
ImageColorContrast
ImageColorGrayscale
ImageColorInvert
ImageColorReplace
ImageColorTint
ImageCopy
ImageCrop
ImageDither
ImageDrawCircle
ImageDrawCircleGradient
ImageDrawCircleLines
ImageDrawCircleLinesV
ImageDrawCircleV
ImageDrawImage
ImageDrawImageEx
ImageDrawImagePro
ImageDrawImageRec
ImageDrawLine
ImageDrawLineEx
ImageDrawLineStrip
ImageDrawLineV
ImageDrawPixel
ImageDrawPixelV
ImageDrawRectangle
ImageDrawRectangleGradientEx
ImageDrawRectangleLines
ImageDrawRectangleLinesEx
ImageDrawRectanglePro
ImageDrawRectangleRec
ImageDrawRectangleV
ImageDrawText
ImageDrawTextEx
ImageDrawTextPro
ImageDrawTriangle
ImageDrawTriangleFan
ImageDrawTriangleGradient
ImageDrawTriangleLines
ImageDrawTriangleStrip
ImageFlipHorizontal
ImageFlipVertical
ImageFormat
ImageFromChannel
ImageFromImage
ImageKernelConvolution
ImageMipmaps
ImageResize
ImageResizeCanvas
ImageResizeNN
ImageRotate
ImageRotateCCW
ImageRotateCW
ImageText
ImageTextEx
ImageToPOT
InitAudioDevice
InitWindow
IsAudioDeviceReady
IsAudioStreamPlaying
IsAudioStreamProcessed
IsAudioStreamValid
IsCursorHidden
IsCursorOnScreen
IsFileDropped
IsFileExtension
IsFileHidden
IsFileNameValid
IsFontValid
IsGamepadAvailable
IsGamepadButtonDown
IsGamepadButtonPressed
IsGamepadButtonReleased
IsGamepadButtonUp
IsGestureDetected
IsImageValid
IsKeyDown
IsKeyPressed
IsKeyPressedRepeat
IsKeyReleased
IsKeyUp
IsMaterialValid
IsModelAnimationValid
IsModelValid
IsMouseButtonDown
IsMouseButtonPressed
IsMouseButtonReleased
IsMouseButtonUp
IsMusicStreamPlaying
IsMusicValid
IsPathAbsolute
IsPathDirectory
IsPathFile
IsRenderTextureValid
IsShaderValid
IsSoundPlaying
IsSoundValid
IsTextureValid
IsWaveValid
IsWindowFocused
IsWindowFullscreen
IsWindowHidden
IsWindowMaximized
IsWindowMinimized
IsWindowReady
IsWindowResized
IsWindowState
LoadAudioStream
LoadAutomationEventList
LoadCodepoints
LoadDirectoryFiles
LoadDirectoryFilesEx
LoadDroppedFiles
LoadFileData
LoadFileText
LoadFont
LoadFontData
LoadFontEx
LoadFontFromImage
LoadFontFromMemory
LoadImage
LoadImageAnim
LoadImageAnimFromMemory
LoadImageColors
LoadImageFromMemory
LoadImageFromScreen
LoadImageFromTexture
LoadImagePalette
LoadImageRaw
LoadMaterialDefault
LoadMaterials
LoadModel
LoadModelAnimations
LoadModelFromMesh
LoadMusicStream
LoadMusicStreamFromMemory
LoadRandomSequence
LoadRenderTexture
LoadRenderTextureEx
LoadShader
LoadShaderFromMemory
LoadSound
LoadSoundAlias
LoadSoundFromWave
LoadTextLines
LoadTexture
LoadTextureCubemap
LoadTextureFromImage
LoadUTF8
LoadVrStereoConfig
LoadWave
LoadWaveFromMemory
LoadWaveSamples
MakeDirectory
MaximizeWindow
MeasureText
MeasureTextCodepoints
MeasureTextEx
MemAlloc
MemFree
MemRealloc
MinimizeWindow
OpenURL
PauseAudioStream
PauseMusicStream
PauseSound
PlayAudioStream
PlayAutomationEvent
PlayMusicStream
PlaySound
PollInputEvents
RestoreWindow
ResumeAudioStream
ResumeMusicStream
ResumeSound
SaveFileData
SaveFileText
SeekMusicStream
SetAudioStreamBufferSizeDefault
SetAudioStreamCallback
SetAudioStreamPan
SetAudioStreamPitch
SetAudioStreamVolume
SetAutomationEventBaseFrame
SetAutomationEventList
SetClipboardImage
SetClipboardText
SetConfigFlags
SetExitKey
SetGamepadMappings
SetGamepadVibration
SetGesturesEnabled
SetLoadFileDataCallback
SetLoadFileTextCallback
SetMasterVolume
SetMaterialTexture
SetModelMeshMaterial
SetMouseCursor
SetMouseOffset
SetMousePosition
SetMouseScale
SetMusicPan
SetMusicPitch
SetMusicVolume
SetPixelColor
SetRandomSeed
SetSaveFileDataCallback
SetSaveFileTextCallback
SetShaderValue
SetShaderValueMatrix
SetShaderValueTexture
SetShaderValueV
SetShapesTexture
SetSoundPan
SetSoundPitch
SetSoundVolume
SetTargetFPS
SetTextLineSpacing
SetTextureFilter
SetTextureWrap
SetTraceLogCallback
SetTraceLogLevel
SetWindowFocused
SetWindowIcon
SetWindowIcons
SetWindowMaxSize
SetWindowMinSize
SetWindowMonitor
SetWindowOpacity
SetWindowPosition
SetWindowSize
SetWindowState
SetWindowTitle
ShowCursor
StartAutomationEventRecording
StopAudioStream
StopAutomationEventRecording
StopMusicStream
StopSound
SwapScreenBuffer
TakeScreenshot
TextAppend
TextCopy
TextFindIndex
TextFormat
TextInsert
TextInsertAlloc
TextIsEqual
TextJoin
TextLength
TextRemoveSpaces
TextReplace
TextReplaceAlloc
TextReplaceBetween
TextReplaceBetweenAlloc
TextSplit
TextSubtext
TextToCamel
TextToFloat
TextToInteger
TextToLower
TextToPascal
TextToSnake
TextToUpper
ToggleBorderlessWindowed
ToggleFullscreen
TraceLog
UnloadAudioStream
UnloadAutomationEventList
UnloadCodepoints
UnloadDirectoryFiles
UnloadDroppedFiles
UnloadFileData
UnloadFileText
UnloadFont
UnloadFontData
UnloadImage
UnloadImageColors
UnloadImagePalette
UnloadMaterial
UnloadMesh
UnloadModel
UnloadModelAnimations
UnloadMusicStream
UnloadRandomSequence
UnloadRenderTexture
UnloadShader
UnloadSound
UnloadSoundAlias
UnloadTextLines
UnloadTexture
UnloadUTF8
UnloadVrStereoConfig
UnloadWave
UnloadWaveSamples
UpdateAudioStream
UpdateCamera
UpdateCameraPro
UpdateMeshBuffer
UpdateModelAnimation
UpdateModelAnimationEx
UpdateMusicStream
UpdateSound
UpdateTexture
UpdateTextureRec
UploadMesh
WaitTime
WaveCopy
WaveCrop
WaveFormat
WindowShouldClose
```

### Raymath (146 funções)

```text
Clamp
FloatEquals
Lerp
MatrixAdd
MatrixCompose
MatrixDecompose
MatrixDeterminant
MatrixFrustum
MatrixIdentity
MatrixInvert
MatrixLookAt
MatrixMultiply
MatrixMultiplyValue
MatrixOrtho
MatrixPerspective
MatrixRotate
MatrixRotateX
MatrixRotateXYZ
MatrixRotateY
MatrixRotateZ
MatrixRotateZYX
MatrixScale
MatrixSubtract
MatrixToFloatV
MatrixTrace
MatrixTranslate
MatrixTranspose
Normalize
QuaternionAdd
QuaternionAddValue
QuaternionCubicHermiteSpline
QuaternionDivide
QuaternionEquals
QuaternionFromAxisAngle
QuaternionFromEuler
QuaternionFromMatrix
QuaternionFromVector3ToVector3
QuaternionIdentity
QuaternionInvert
QuaternionLength
QuaternionLerp
QuaternionMultiply
QuaternionNlerp
QuaternionNormalize
QuaternionScale
QuaternionSlerp
QuaternionSubtract
QuaternionSubtractValue
QuaternionToAxisAngle
QuaternionToEuler
QuaternionToMatrix
QuaternionTransform
Remap
Vector2Add
Vector2AddValue
Vector2Angle
Vector2Clamp
Vector2ClampValue
Vector2CrossProduct
Vector2Distance
Vector2DistanceSqr
Vector2Divide
Vector2DotProduct
Vector2Equals
Vector2Invert
Vector2Length
Vector2LengthSqr
Vector2Lerp
Vector2LineAngle
Vector2Max
Vector2Min
Vector2MoveTowards
Vector2Multiply
Vector2Negate
Vector2Normalize
Vector2One
Vector2Reflect
Vector2Refract
Vector2Rotate
Vector2Scale
Vector2Subtract
Vector2SubtractValue
Vector2Transform
Vector2Zero
Vector3Add
Vector3AddValue
Vector3Angle
Vector3Barycenter
Vector3Clamp
Vector3ClampValue
Vector3CrossProduct
Vector3CubicHermite
Vector3Distance
Vector3DistanceSqr
Vector3Divide
Vector3DotProduct
Vector3Equals
Vector3Invert
Vector3Length
Vector3LengthSqr
Vector3Lerp
Vector3Max
Vector3Min
Vector3MoveTowards
Vector3Multiply
Vector3Negate
Vector3Normalize
Vector3One
Vector3OrthoNormalize
Vector3Perpendicular
Vector3Project
Vector3Reflect
Vector3Refract
Vector3Reject
Vector3RotateByAxisAngle
Vector3RotateByQuaternion
Vector3Scale
Vector3Subtract
Vector3SubtractValue
Vector3ToFloatV
Vector3Transform
Vector3Unproject
Vector3Zero
Vector4Add
Vector4AddValue
Vector4Distance
Vector4DistanceSqr
Vector4Divide
Vector4DotProduct
Vector4Equals
Vector4Invert
Vector4Length
Vector4LengthSqr
Vector4Lerp
Vector4Max
Vector4Min
Vector4MoveTowards
Vector4Multiply
Vector4Negate
Vector4Normalize
Vector4One
Vector4Scale
Vector4Subtract
Vector4SubtractValue
Vector4Zero
Wrap
```

### RLGL (164 funções)

```text
rlActiveDrawBuffers
rlActiveTextureSlot
rlBegin
rlBindFramebuffer
rlBindImageTexture
rlBindShaderBuffer
rlBlitFramebuffer
rlCheckErrors
rlCheckRenderBatchLimit
rlClearColor
rlClearScreenBuffers
rlColor3f
rlColor4f
rlColor4ub
rlColorMask
rlComputeShaderDispatch
rlCopyFramebuffer
rlCopyShaderBuffer
rlCubemapParameters
rlDisableBackfaceCulling
rlDisableColorBlend
rlDisableDepthMask
rlDisableDepthTest
rlDisableFramebuffer
rlDisablePointMode
rlDisableScissorTest
rlDisableShader
rlDisableSmoothLines
rlDisableStatePointer
rlDisableStereoRender
rlDisableTexture
rlDisableTextureCubemap
rlDisableVertexArray
rlDisableVertexAttribute
rlDisableVertexBuffer
rlDisableVertexBufferElement
rlDisableWireMode
rlDrawRenderBatch
rlDrawRenderBatchActive
rlDrawVertexArray
rlDrawVertexArrayElements
rlDrawVertexArrayElementsInstanced
rlDrawVertexArrayInstanced
rlEnableBackfaceCulling
rlEnableColorBlend
rlEnableDepthMask
rlEnableDepthTest
rlEnableFramebuffer
rlEnablePointMode
rlEnableScissorTest
rlEnableShader
rlEnableSmoothLines
rlEnableStatePointer
rlEnableStereoRender
rlEnableTexture
rlEnableTextureCubemap
rlEnableVertexArray
rlEnableVertexAttribute
rlEnableVertexBuffer
rlEnableVertexBufferElement
rlEnableWireMode
rlEnd
rlFramebufferAttach
rlFramebufferComplete
rlFrustum
rlGenTextureMipmaps
rlGetActiveFramebuffer
rlGetCullDistanceFar
rlGetCullDistanceNear
rlGetFramebufferHeight
rlGetFramebufferWidth
rlGetGlTextureFormats
rlGetLineWidth
rlGetLocationAttrib
rlGetLocationUniform
rlGetMatrixModelview
rlGetMatrixProjection
rlGetMatrixProjectionStereo
rlGetMatrixTransform
rlGetMatrixViewOffsetStereo
rlGetPixelDataSize
rlGetPixelFormatName
rlGetPointSize
rlGetProcAddress
rlGetShaderBufferSize
rlGetShaderIdDefault
rlGetShaderLocsDefault
rlGetTextureIdDefault
rlGetVersion
rlIsStereoRenderEnabled
rlLoadDrawCube
rlLoadDrawQuad
rlLoadExtensions
rlLoadFramebuffer
rlLoadIdentity
rlLoadRenderBatch
rlLoadShader
rlLoadShaderBuffer
rlLoadShaderProgram
rlLoadShaderProgramCompute
rlLoadShaderProgramEx
rlLoadTexture
rlLoadTextureCubemap
rlLoadTextureDepth
rlLoadVertexArray
rlLoadVertexBuffer
rlLoadVertexBufferElement
rlMatrixMode
rlMultMatrixf
rlNormal3f
rlOrtho
rlPopMatrix
rlPushMatrix
rlReadScreenPixels
rlReadShaderBuffer
rlReadTexturePixels
rlResizeFramebuffer
rlRotatef
rlScalef
rlScissor
rlSetBlendFactors
rlSetBlendFactorsSeparate
rlSetBlendMode
rlSetClipPlanes
rlSetCullFace
rlSetFramebufferHeight
rlSetFramebufferWidth
rlSetLineWidth
rlSetMatrixModelview
rlSetMatrixProjection
rlSetMatrixProjectionStereo
rlSetMatrixViewOffsetStereo
rlSetPointSize
rlSetRenderBatchActive
rlSetShader
rlSetTexture
rlSetUniform
rlSetUniformMatrices
rlSetUniformMatrix
rlSetUniformSampler
rlSetVertexAttribute
rlSetVertexAttributeDefault
rlSetVertexAttributeDivisor
rlTexCoord2f
rlTextureParameters
rlTranslatef
rlUnloadFramebuffer
rlUnloadRenderBatch
rlUnloadShader
rlUnloadShaderBuffer
rlUnloadShaderProgram
rlUnloadTexture
rlUnloadVertexArray
rlUnloadVertexBuffer
rlUpdateShaderBuffer
rlUpdateTexture
rlUpdateVertexBuffer
rlUpdateVertexBufferElements
rlVertex2f
rlVertex2i
rlVertex3f
rlViewport
rlglClose
rlglInit
```

### RCamera (12 funções)

```text
CameraMoveForward
CameraMoveRight
CameraMoveToTarget
CameraMoveUp
CameraPitch
CameraRoll
CameraYaw
GetCameraForward
GetCameraProjectionMatrix
GetCameraRight
GetCameraUp
GetCameraViewMatrix
```

### Box2D (509 funções)

```text
b2Atan2
b2Body_ApplyAngularImpulse
b2Body_ApplyForce
b2Body_ApplyForceToCenter
b2Body_ApplyLinearImpulse
b2Body_ApplyLinearImpulseToCenter
b2Body_ApplyTorque
b2Body_ClearForces
b2Body_ComputeBounds
b2Body_Disable
b2Body_Enable
b2Body_EnableContactEvents
b2Body_EnableContactRecycling
b2Body_EnableHitEvents
b2Body_EnableSleeping
b2Body_GetAngularDamping
b2Body_GetAngularVelocity
b2Body_GetContactCapacity
b2Body_GetContactData
b2Body_GetGravityScale
b2Body_GetJointCount
b2Body_GetJoints
b2Body_GetLinearDamping
b2Body_GetLinearVelocity
b2Body_GetLocalCenter
b2Body_GetLocalPoint
b2Body_GetLocalPointVelocity
b2Body_GetLocalVector
b2Body_GetMass
b2Body_GetMassData
b2Body_GetMaxExtent
b2Body_GetMaxExtentFromOrigin
b2Body_GetMinExtent
b2Body_GetMotionLocks
b2Body_GetName
b2Body_GetPosition
b2Body_GetRotation
b2Body_GetRotationalInertia
b2Body_GetSafetyFactor
b2Body_GetShapeCount
b2Body_GetShapes
b2Body_GetSleepThreshold
b2Body_GetTransform
b2Body_GetType
b2Body_GetUserData
b2Body_GetWorld
b2Body_GetWorldCenter
b2Body_GetWorldPoint
b2Body_GetWorldPointVelocity
b2Body_GetWorldVector
b2Body_IsAwake
b2Body_IsBullet
b2Body_IsContactRecyclingEnabled
b2Body_IsEnabled
b2Body_IsSleepingEnabled
b2Body_IsValid
b2Body_SetAngularDamping
b2Body_SetAngularVelocity
b2Body_SetAwake
b2Body_SetBullet
b2Body_SetGravityScale
b2Body_SetLinearDamping
b2Body_SetLinearVelocity
b2Body_SetMassData
b2Body_SetMotionLocks
b2Body_SetName
b2Body_SetSafetyFactor
b2Body_SetSleepThreshold
b2Body_SetTargetTransform
b2Body_SetTransform
b2Body_SetType
b2Body_SetUserData
b2Body_UpdateMassFromShapes
b2Body_WakeTouching
b2CastRayCapsule
b2CastRayCircle
b2CastRayPolygon
b2CastRaySegment
b2CastShape
b2CastShapeCapsule
b2CastShapeCircle
b2CastShapePolygon
b2CastShapeSegment
b2Chain_GetSegmentCount
b2Chain_GetSegments
b2Chain_GetSurfaceMaterial
b2Chain_GetWorld
b2Chain_IsValid
b2Chain_SetAllSurfaceMaterials
b2Chain_SetSurfaceMaterial
b2ClipVector
b2CollideCapsuleAndCircle
b2CollideCapsules
b2CollideChainSegmentAndCapsule
b2CollideChainSegmentAndCircle
b2CollideChainSegmentAndPolygon
b2CollideCircles
b2CollidePolygonAndCapsule
b2CollidePolygonAndCircle
b2CollidePolygons
b2CollideSegmentAndCapsule
b2CollideSegmentAndCircle
b2CollideSegmentAndPolygon
b2ComputeCapsuleBounds
b2ComputeCapsuleMass
b2ComputeChains
b2ComputeCircleBounds
b2ComputeCircleMass
b2ComputeCosSin
b2ComputeHull
b2ComputePolygonBounds
b2ComputePolygonMass
b2ComputeRotationBetweenUnitVectors
b2ComputeSegmentBounds
b2ComputeSegmentDistance
b2ComputeShapeDistance
b2ComputeTimeOfImpact
b2Contact_GetData
b2Contact_IsValid
b2CreateBody
b2CreateCapsuleShape
b2CreateChain
b2CreateChainSegmentShape
b2CreateCircleShape
b2CreateDistanceJoint
b2CreateDynamicTree
b2CreateFilterJoint
b2CreateMotorJoint
b2CreateMoverJoint
b2CreatePogoJoint
b2CreatePolygonShape
b2CreatePrismaticJoint
b2CreateRecording
b2CreateRecordingFromFile
b2CreateReplay
b2CreateRevoluteJoint
b2CreateSegmentShape
b2CreateTreeProxy
b2CreateWeldJoint
b2CreateWheelJoint
b2CreateWorld
b2CreateWorldFromSnapshot
b2DefaultBodyDef
b2DefaultChainDef
b2DefaultDebugDraw
b2DefaultDistanceJointDef
b2DefaultExplosionDef
b2DefaultFilter
b2DefaultFilterJointDef
b2DefaultMotorJointDef
b2DefaultMoverJointDef
b2DefaultPogoJointDef
b2DefaultPrismaticJointDef
b2DefaultQueryFilter
b2DefaultRevoluteJointDef
b2DefaultShapeDef
b2DefaultSurfaceMaterial
b2DefaultWeldJointDef
b2DefaultWheelJointDef
b2DefaultWorldDef
b2DestroyBody
b2DestroyChain
b2DestroyDynamicTree
b2DestroyJoint
b2DestroyRecording
b2DestroyReplay
b2DestroyShape
b2DestroyTreeProxy
b2DestroyWorld
b2DistanceJoint_EnableLimit
b2DistanceJoint_EnableMotor
b2DistanceJoint_EnableSpring
b2DistanceJoint_GetCurrentLength
b2DistanceJoint_GetCurrentMotorForce
b2DistanceJoint_GetLowerLimit
b2DistanceJoint_GetMaxMotorForce
b2DistanceJoint_GetRestLength
b2DistanceJoint_GetSpringDampingRatio
b2DistanceJoint_GetSpringForce
b2DistanceJoint_GetSpringForceRange
b2DistanceJoint_GetSpringHertz
b2DistanceJoint_GetTargetMotorSpeed
b2DistanceJoint_GetUpperLimit
b2DistanceJoint_IsLimitEnabled
b2DistanceJoint_IsMotorEnabled
b2DistanceJoint_IsSpringEnabled
b2DistanceJoint_SetLimits
b2DistanceJoint_SetMaxMotorForce
b2DistanceJoint_SetRestLength
b2DistanceJoint_SetSpringDampingRatio
b2DistanceJoint_SetSpringForceRange
b2DistanceJoint_SetSpringHertz
b2DistanceJoint_SetTargetMotorSpeed
b2DynamicTree_CastBox
b2DynamicTree_CastRay
b2DynamicTree_GetAreaRatio
b2DynamicTree_GetByteCount
b2DynamicTree_GetCategoryBits
b2DynamicTree_GetHeight
b2DynamicTree_GetProxyBounds
b2DynamicTree_GetProxyCount
b2DynamicTree_GetRootBounds
b2DynamicTree_GetUserData
b2DynamicTree_MoveProxy
b2DynamicTree_OverlapAABB
b2DynamicTree_OverlapAABBAll
b2DynamicTree_SetCategoryBits
b2DynamicTree_Validate
b2FreeChains
b2GetByteCount
b2GetGraphColor
b2GetLengthUnitsPerMeter
b2GetMilliseconds
b2GetMillisecondsAndReset
b2GetSweepTransform
b2GetTicks
b2GetVersion
b2Hash
b2IsAVX2Available
b2IsDoublePrecision
b2IsValidAABB
b2IsValidFloat
b2IsValidPlane
b2IsValidPos
b2IsValidRay
b2IsValidRot
b2IsValidTransform
b2IsValidVec2
b2IsValidWorldTransform
b2Joint_GetAngularSeparation
b2Joint_GetBodyA
b2Joint_GetBodyB
b2Joint_GetCollideConnected
b2Joint_GetConstraintForce
b2Joint_GetConstraintTorque
b2Joint_GetConstraintTuning
b2Joint_GetForceThreshold
b2Joint_GetLinearSeparation
b2Joint_GetLocalFrameA
b2Joint_GetLocalFrameB
b2Joint_GetTorqueThreshold
b2Joint_GetType
b2Joint_GetUserData
b2Joint_GetWorld
b2Joint_IsValid
b2Joint_SetCollideConnected
b2Joint_SetConstraintTuning
b2Joint_SetForceThreshold
b2Joint_SetLocalFrameA
b2Joint_SetLocalFrameB
b2Joint_SetTorqueThreshold
b2Joint_SetUserData
b2Joint_WakeBodies
b2MakeBox
b2MakeOffsetBox
b2MakeOffsetPolygon
b2MakeOffsetProxy
b2MakeOffsetRoundedBox
b2MakeOffsetRoundedPolygon
b2MakePolygon
b2MakeProxy
b2MakeRoundedBox
b2MakeSquare
b2MotorJoint_GetAngularDampingRatio
b2MotorJoint_GetAngularHertz
b2MotorJoint_GetAngularVelocity
b2MotorJoint_GetLinearDampingRatio
b2MotorJoint_GetLinearHertz
b2MotorJoint_GetLinearVelocity
b2MotorJoint_GetMaxSpringForce
b2MotorJoint_GetMaxSpringTorque
b2MotorJoint_GetMaxVelocityForce
b2MotorJoint_GetMaxVelocityTorque
b2MotorJoint_SetAngularDampingRatio
b2MotorJoint_SetAngularHertz
b2MotorJoint_SetAngularVelocity
b2MotorJoint_SetLinearDampingRatio
b2MotorJoint_SetLinearHertz
b2MotorJoint_SetLinearVelocity
b2MotorJoint_SetMaxSpringForce
b2MotorJoint_SetMaxSpringTorque
b2MotorJoint_SetMaxVelocityForce
b2MotorJoint_SetMaxVelocityTorque
b2MoverJoint_GetLinearVelocity
b2MoverJoint_GetMaxVelocityForce
b2MoverJoint_SetLinearVelocity
b2MoverJoint_SetMaxVelocityForce
b2PogoJoint_GetCurrentLength
b2PogoJoint_GetCurrentSpeed
b2PogoJoint_GetImpulse
b2PogoJoint_GetRestLength
b2PogoJoint_GetSpringDampingRatio
b2PogoJoint_GetSpringHertz
b2PogoJoint_SetRestLength
b2PogoJoint_SetSpringDampingRatio
b2PogoJoint_SetSpringHertz
b2PointInCapsule
b2PointInCircle
b2PointInPolygon
b2PrismaticJoint_EnableLimit
b2PrismaticJoint_EnableMotor
b2PrismaticJoint_EnableSpring
b2PrismaticJoint_GetCurrentMotorForce
b2PrismaticJoint_GetCurrentSpeed
b2PrismaticJoint_GetCurrentTranslation
b2PrismaticJoint_GetLowerLimit
b2PrismaticJoint_GetMaxMotorForce
b2PrismaticJoint_GetSpringDampingRatio
b2PrismaticJoint_GetSpringHertz
b2PrismaticJoint_GetTargetMotorSpeed
b2PrismaticJoint_GetTargetTranslation
b2PrismaticJoint_GetUpperLimit
b2PrismaticJoint_IsLimitEnabled
b2PrismaticJoint_IsMotorEnabled
b2PrismaticJoint_IsSpringEnabled
b2PrismaticJoint_SetLimits
b2PrismaticJoint_SetMaxMotorForce
b2PrismaticJoint_SetSpringDampingRatio
b2PrismaticJoint_SetSpringHertz
b2PrismaticJoint_SetTargetMotorSpeed
b2PrismaticJoint_SetTargetTranslation
b2Recording_GetData
b2Recording_GetSize
b2Recording_SaveToFile
b2Replay_DrawFrameQueries
b2Replay_GetBodyCount
b2Replay_GetBodyId
b2Replay_GetDivergeFrame
b2Replay_GetFrame
b2Replay_GetFrameQuery
b2Replay_GetFrameQueryCount
b2Replay_GetFrameQueryHit
b2Replay_GetInfo
b2Replay_GetKeyframeBudget
b2Replay_GetKeyframeBytes
b2Replay_GetKeyframeInterval
b2Replay_GetKeyframeMinInterval
b2Replay_GetWorldId
b2Replay_HasDiverged
b2Replay_IsAtEnd
b2Replay_Restart
b2Replay_SeekFrame
b2Replay_SetKeyframePolicy
b2Replay_StepFrame
b2RevoluteJoint_EnableLimit
b2RevoluteJoint_EnableMotor
b2RevoluteJoint_EnableSpring
b2RevoluteJoint_GetCurrentAngle
b2RevoluteJoint_GetCurrentMotorTorque
b2RevoluteJoint_GetCurrentSpeed
b2RevoluteJoint_GetLowerLimit
b2RevoluteJoint_GetMaxMotorTorque
b2RevoluteJoint_GetSpringDampingRatio
b2RevoluteJoint_GetSpringHertz
b2RevoluteJoint_GetTargetAngle
b2RevoluteJoint_GetTargetMotorSpeed
b2RevoluteJoint_GetUpperLimit
b2RevoluteJoint_IsLimitEnabled
b2RevoluteJoint_IsMotorEnabled
b2RevoluteJoint_IsSpringEnabled
b2RevoluteJoint_SetLimits
b2RevoluteJoint_SetMaxMotorTorque
b2RevoluteJoint_SetSpringDampingRatio
b2RevoluteJoint_SetSpringHertz
b2RevoluteJoint_SetTargetAngle
b2RevoluteJoint_SetTargetMotorSpeed
b2SetAllocator
b2SetAssertCallback
b2SetLengthUnitsPerMeter
b2SetLogCallback
b2Shape_ApplyWind
b2Shape_AreContactEventsEnabled
b2Shape_AreHitEventsEnabled
b2Shape_ArePreSolveEventsEnabled
b2Shape_AreSensorEventsEnabled
b2Shape_CastRay
b2Shape_ComputeMassData
b2Shape_EnableContactEvents
b2Shape_EnableHitEvents
b2Shape_EnablePreSolveEvents
b2Shape_EnableSensorEvents
b2Shape_GetBody
b2Shape_GetBounds
b2Shape_GetCapsule
b2Shape_GetChainSegment
b2Shape_GetCircle
b2Shape_GetClosestPoint
b2Shape_GetContactCapacity
b2Shape_GetContactData
b2Shape_GetDensity
b2Shape_GetFilter
b2Shape_GetFriction
b2Shape_GetParentChain
b2Shape_GetPolygon
b2Shape_GetRestitution
b2Shape_GetSegment
b2Shape_GetSensorCapacity
b2Shape_GetSensorData
b2Shape_GetSurfaceMaterial
b2Shape_GetType
b2Shape_GetUserData
b2Shape_GetUserMaterial
b2Shape_GetWorld
b2Shape_IsSensor
b2Shape_IsValid
b2Shape_SetCapsule
b2Shape_SetChainSegment
b2Shape_SetCircle
b2Shape_SetDensity
b2Shape_SetFilter
b2Shape_SetFriction
b2Shape_SetPolygon
b2Shape_SetRestitution
b2Shape_SetSegment
b2Shape_SetSurfaceMaterial
b2Shape_SetUserData
b2Shape_SetUserMaterial
b2Shape_TestPoint
b2SolvePlanes
b2TransformPolygon
b2ValidateHull
b2ValidateRecording
b2WeldJoint_GetAngularDampingRatio
b2WeldJoint_GetAngularHertz
b2WeldJoint_GetLinearDampingRatio
b2WeldJoint_GetLinearHertz
b2WeldJoint_SetAngularDampingRatio
b2WeldJoint_SetAngularHertz
b2WeldJoint_SetLinearDampingRatio
b2WeldJoint_SetLinearHertz
b2WheelJoint_EnableLimit
b2WheelJoint_EnableMotor
b2WheelJoint_EnableSpring
b2WheelJoint_GetCurrentMotorTorque
b2WheelJoint_GetLowerLimit
b2WheelJoint_GetMaxMotorTorque
b2WheelJoint_GetSpringDampingRatio
b2WheelJoint_GetSpringHertz
b2WheelJoint_GetTargetMotorSpeed
b2WheelJoint_GetUpperLimit
b2WheelJoint_IsLimitEnabled
b2WheelJoint_IsMotorEnabled
b2WheelJoint_IsSpringEnabled
b2WheelJoint_SetLimits
b2WheelJoint_SetMaxMotorTorque
b2WheelJoint_SetSpringDampingRatio
b2WheelJoint_SetSpringHertz
b2WheelJoint_SetTargetMotorSpeed
b2World_BeginStep
b2World_CastMover
b2World_CastRay
b2World_CastRayClosest
b2World_CastShape
b2World_CollideMover
b2World_ContinueStep
b2World_Draw
b2World_DumpMemoryStats
b2World_EnableContinuous
b2World_EnableRestitutionPropagation
b2World_EnableSSE2Fallback
b2World_EnableSleeping
b2World_EnableWarmStarting
b2World_Explode
b2World_GetAwakeBodyCount
b2World_GetBodyEvents
b2World_GetBounds
b2World_GetContactEvents
b2World_GetContactRecycleDistance
b2World_GetContactTuning
b2World_GetCounters
b2World_GetGravity
b2World_GetHitEventThreshold
b2World_GetJointEvents
b2World_GetMaxCapacity
b2World_GetMaxLinearSpeed
b2World_GetProfile
b2World_GetRestitutionIterations
b2World_GetRestitutionThreshold
b2World_GetSensorEvents
b2World_GetSnapshot
b2World_GetStateHash
b2World_GetUserData
b2World_GetWorkerCount
b2World_IsContinuousEnabled
b2World_IsRestitutionPropagationEnabled
b2World_IsSleepingEnabled
b2World_IsValid
b2World_IsWarmStartingEnabled
b2World_OverlapAABB
b2World_OverlapShape
b2World_RebuildStaticTree
b2World_RestoreFromSnapshot
b2World_SetContactRecycleDistance
b2World_SetContactTuning
b2World_SetCustomFilterCallback
b2World_SetFrictionCallback
b2World_SetGravity
b2World_SetHitEventThreshold
b2World_SetMaxLinearSpeed
b2World_SetPreSolveCallback
b2World_SetRestitutionCallback
b2World_SetRestitutionIterations
b2World_SetRestitutionThreshold
b2World_SetUserData
b2World_SetWorkerCount
b2World_StartRecording
b2World_Step
b2World_StopRecording
b2Yield
```

### Box3D (616 funções)

```text
b3Body_AllowFastRotation
b3Body_ApplyAngularImpulse
b3Body_ApplyForce
b3Body_ApplyForceToCenter
b3Body_ApplyLinearImpulse
b3Body_ApplyLinearImpulseToCenter
b3Body_ApplyMassFromShapes
b3Body_ApplyTorque
b3Body_CastRay
b3Body_CastShape
b3Body_CollideMover
b3Body_ComputeAABB
b3Body_Disable
b3Body_Enable
b3Body_EnableContactRecycling
b3Body_EnableHitEvents
b3Body_EnableSleep
b3Body_GetAngularDamping
b3Body_GetAngularVelocity
b3Body_GetClosestPoint
b3Body_GetContactCapacity
b3Body_GetContactData
b3Body_GetGravityScale
b3Body_GetInverseMass
b3Body_GetJointCount
b3Body_GetJoints
b3Body_GetLinearDamping
b3Body_GetLinearVelocity
b3Body_GetLocalCenter
b3Body_GetLocalPoint
b3Body_GetLocalPointVelocity
b3Body_GetLocalRotationalInertia
b3Body_GetLocalVector
b3Body_GetMass
b3Body_GetMassData
b3Body_GetMaxExtent
b3Body_GetMaxExtentOrigin
b3Body_GetMinExtent
b3Body_GetMotionLocks
b3Body_GetName
b3Body_GetPosition
b3Body_GetRotation
b3Body_GetSafetyFactor
b3Body_GetShapeCount
b3Body_GetShapes
b3Body_GetSleepThreshold
b3Body_GetTransform
b3Body_GetType
b3Body_GetUserData
b3Body_GetWorld
b3Body_GetWorldCenter
b3Body_GetWorldInverseRotationalInertia
b3Body_GetWorldPoint
b3Body_GetWorldPointVelocity
b3Body_GetWorldVector
b3Body_IsAwake
b3Body_IsBullet
b3Body_IsContactRecyclingEnabled
b3Body_IsEnabled
b3Body_IsFastRotationAllowed
b3Body_IsSleepEnabled
b3Body_IsValid
b3Body_OverlapShape
b3Body_SetAngularDamping
b3Body_SetAngularVelocity
b3Body_SetAwake
b3Body_SetBullet
b3Body_SetGravityScale
b3Body_SetLinearDamping
b3Body_SetLinearVelocity
b3Body_SetMassData
b3Body_SetMotionLocks
b3Body_SetName
b3Body_SetSafetyFactor
b3Body_SetSleepThreshold
b3Body_SetTargetTransform
b3Body_SetTransform
b3Body_SetType
b3Body_SetUserData
b3Body_TimeOfImpactMover
b3ClipVector
b3CloneAndTransformHull
b3CloneHull
b3CollideCapsuleAndSphere
b3CollideCapsules
b3CollideHullAndCapsule
b3CollideHullAndSphere
b3CollideHulls
b3CollideMeshAndHull
b3CollideMeshAndSphere
b3CollideSpheres
b3CollideTriangleAndCapsule
b3CollideTriangleAndHull
b3CollideTriangleAndSphere
b3ComputeCapsuleAABB
b3ComputeCapsuleMass
b3ComputeCompoundAABB
b3ComputeCosSin
b3ComputeHeightFieldAABB
b3ComputeHullAABB
b3ComputeHullMass
b3ComputeMeshAABB
b3ComputeQuatBetweenUnitVectors
b3ComputeSphereAABB
b3ComputeSphereMass
b3Contact_GetData
b3Contact_IsValid
b3CreateBakedCompoundShape
b3CreateBody
b3CreateBoxMesh
b3CreateCapsuleShape
b3CreateComplexHull
b3CreateCompound
b3CreateCone
b3CreateCylinder
b3CreateDistanceJoint
b3CreateFilterJoint
b3CreateGrid
b3CreateGridMesh
b3CreateHeightField
b3CreateHeightFieldShape
b3CreateHollowBoxMesh
b3CreateHull
b3CreateHullShape
b3CreateMesh
b3CreateMeshShape
b3CreateMotorJoint
b3CreateMoverJoint
b3CreateParallelJoint
b3CreatePlatformMesh
b3CreatePlayer
b3CreatePogoJoint
b3CreatePrismaticJoint
b3CreateRecording
b3CreateRevoluteJoint
b3CreateRock
b3CreateSphereShape
b3CreateSphericalJoint
b3CreateTorusMesh
b3CreateTransformedHullShape
b3CreateWave
b3CreateWaveMesh
b3CreateWeldJoint
b3CreateWheelJoint
b3CreateWorld
b3DefaultBodyDef
b3DefaultDebugDraw
b3DefaultDistanceJointDef
b3DefaultExplosionDef
b3DefaultFilter
b3DefaultFilterJointDef
b3DefaultMotorJointDef
b3DefaultMoverJointDef
b3DefaultParallelJointDef
b3DefaultPogoJointDef
b3DefaultPrismaticJointDef
b3DefaultQueryFilter
b3DefaultRevoluteJointDef
b3DefaultShapeDef
b3DefaultSphericalJointDef
b3DefaultSurfaceMaterial
b3DefaultWeldJointDef
b3DefaultWheelJointDef
b3DefaultWorldDef
b3DestroyBody
b3DestroyCompound
b3DestroyHeightField
b3DestroyHull
b3DestroyJoint
b3DestroyMesh
b3DestroyPlayer
b3DestroyRecording
b3DestroyShape
b3DestroyWorld
b3DistanceJoint_EnableLimit
b3DistanceJoint_EnableMotor
b3DistanceJoint_EnableSpring
b3DistanceJoint_GetCurrentLength
b3DistanceJoint_GetLength
b3DistanceJoint_GetMaxLength
b3DistanceJoint_GetMaxMotorForce
b3DistanceJoint_GetMinLength
b3DistanceJoint_GetMotorForce
b3DistanceJoint_GetMotorSpeed
b3DistanceJoint_GetSpringDampingRatio
b3DistanceJoint_GetSpringForceRange
b3DistanceJoint_GetSpringHertz
b3DistanceJoint_IsLimitEnabled
b3DistanceJoint_IsMotorEnabled
b3DistanceJoint_IsSpringEnabled
b3DistanceJoint_SetLength
b3DistanceJoint_SetLengthRange
b3DistanceJoint_SetMaxMotorForce
b3DistanceJoint_SetMotorSpeed
b3DistanceJoint_SetSpringDampingRatio
b3DistanceJoint_SetSpringForceRange
b3DistanceJoint_SetSpringHertz
b3DumpHeightData
b3DynamicTree_BoxCast
b3DynamicTree_Create
b3DynamicTree_CreateProxy
b3DynamicTree_Destroy
b3DynamicTree_DestroyProxy
b3DynamicTree_EnlargeProxy
b3DynamicTree_GetAreaRatio
b3DynamicTree_GetByteCount
b3DynamicTree_GetCategoryBits
b3DynamicTree_GetHeight
b3DynamicTree_GetProxyCount
b3DynamicTree_GetRootBounds
b3DynamicTree_Load
b3DynamicTree_MoveProxy
b3DynamicTree_Query
b3DynamicTree_QueryClosest
b3DynamicTree_RayCast
b3DynamicTree_Rebuild
b3DynamicTree_Save
b3DynamicTree_SetCategoryBits
b3DynamicTree_Validate
b3DynamicTree_ValidateNoMoved
b3GetByteCount
b3GetCompoundCapsule
b3GetCompoundChild
b3GetCompoundHull
b3GetCompoundMaterials
b3GetCompoundMesh
b3GetCompoundSphere
b3GetGraphColor
b3GetHeight
b3GetLengthUnitsPerMeter
b3GetMaxManifoldPoints
b3GetMaxWorldCount
b3GetSweepTransform
b3GetVersion
b3GetWorldCount
b3Hull2D
b3IsAVX2Available
b3IsBoundedAABB
b3IsDoublePrecision
b3IsSaneAABB
b3IsValidAABB
b3IsValidFloat
b3IsValidMatrix3
b3IsValidPlane
b3IsValidPosition
b3IsValidQuat
b3IsValidRay
b3IsValidTransform
b3IsValidVec3
b3IsValidWorldTransform
b3Joint_GetAngularSeparation
b3Joint_GetBodyA
b3Joint_GetBodyB
b3Joint_GetCollideConnected
b3Joint_GetConstraintForce
b3Joint_GetConstraintTorque
b3Joint_GetConstraintTuning
b3Joint_GetForceThreshold
b3Joint_GetLinearSeparation
b3Joint_GetLocalFrameA
b3Joint_GetLocalFrameB
b3Joint_GetTorqueThreshold
b3Joint_GetType
b3Joint_GetUserData
b3Joint_GetWorld
b3Joint_IsAwake
b3Joint_IsValid
b3Joint_SetCollideConnected
b3Joint_SetConstraintTuning
b3Joint_SetForceThreshold
b3Joint_SetLocalFrameA
b3Joint_SetLocalFrameB
b3Joint_SetTorqueThreshold
b3Joint_SetUserData
b3Joint_WakeBodies
b3LineDistance
b3LoadHeightField
b3LoadRecordingFromFile
b3MakeBoxHull
b3MakeCubeHull
b3MakeOffsetBoxHull
b3MakeQuatFromMatrix
b3MakeScaledBoxHull
b3MakeTransformedBoxHull
b3MotorJoint_GetAngularDampingRatio
b3MotorJoint_GetAngularHertz
b3MotorJoint_GetAngularVelocity
b3MotorJoint_GetLinearDampingRatio
b3MotorJoint_GetLinearHertz
b3MotorJoint_GetLinearVelocity
b3MotorJoint_GetMaxSpringForce
b3MotorJoint_GetMaxSpringTorque
b3MotorJoint_GetMaxVelocityForce
b3MotorJoint_GetMaxVelocityTorque
b3MotorJoint_SetAngularDampingRatio
b3MotorJoint_SetAngularHertz
b3MotorJoint_SetAngularVelocity
b3MotorJoint_SetLinearDampingRatio
b3MotorJoint_SetLinearHertz
b3MotorJoint_SetLinearVelocity
b3MotorJoint_SetMaxSpringForce
b3MotorJoint_SetMaxSpringTorque
b3MotorJoint_SetMaxVelocityForce
b3MotorJoint_SetMaxVelocityTorque
b3MoverJoint_GetLinearVelocity
b3MoverJoint_GetMaxVelocityForce
b3MoverJoint_SetLinearVelocity
b3MoverJoint_SetMaxVelocityForce
b3OverlapCapsule
b3OverlapCompound
b3OverlapHeightField
b3OverlapHull
b3OverlapMesh
b3OverlapSphere
b3ParallelJoint_GetMaxTorque
b3ParallelJoint_GetSpringDampingRatio
b3ParallelJoint_GetSpringHertz
b3ParallelJoint_SetMaxTorque
b3ParallelJoint_SetSpringDampingRatio
b3ParallelJoint_SetSpringHertz
b3PogoJoint_GetCurrentLength
b3PogoJoint_GetCurrentSpeed
b3PogoJoint_GetImpulse
b3PogoJoint_GetMaxCompressionForce
b3PogoJoint_GetMaxTensionForce
b3PogoJoint_GetNormal
b3PogoJoint_GetRestLength
b3PogoJoint_GetSpringDampingRatio
b3PogoJoint_GetSpringHertz
b3PogoJoint_SetMaxCompressionForce
b3PogoJoint_SetMaxTensionForce
b3PogoJoint_SetNormal
b3PogoJoint_SetRestLength
b3PogoJoint_SetSpringDampingRatio
b3PogoJoint_SetSpringHertz
b3PointToSegmentDistance
b3PrismaticJoint_EnableLimit
b3PrismaticJoint_EnableMotor
b3PrismaticJoint_EnableSpring
b3PrismaticJoint_GetLowerLimit
b3PrismaticJoint_GetMaxMotorForce
b3PrismaticJoint_GetMotorForce
b3PrismaticJoint_GetMotorSpeed
b3PrismaticJoint_GetSpeed
b3PrismaticJoint_GetSpringDampingRatio
b3PrismaticJoint_GetSpringHertz
b3PrismaticJoint_GetTargetTranslation
b3PrismaticJoint_GetTranslation
b3PrismaticJoint_GetUpperLimit
b3PrismaticJoint_IsLimitEnabled
b3PrismaticJoint_IsMotorEnabled
b3PrismaticJoint_IsSpringEnabled
b3PrismaticJoint_SetLimits
b3PrismaticJoint_SetMaxMotorForce
b3PrismaticJoint_SetMotorSpeed
b3PrismaticJoint_SetSpringDampingRatio
b3PrismaticJoint_SetSpringHertz
b3PrismaticJoint_SetTargetTranslation
b3QueryCompound
b3QueryHeightField
b3QueryMesh
b3RayCastCapsule
b3RayCastCompound
b3RayCastHeightField
b3RayCastHollowSphere
b3RayCastHull
b3RayCastMesh
b3RayCastSphere
b3RecPlayer_DrawFrameQueries
b3RecPlayer_GetBodyCount
b3RecPlayer_GetBodyId
b3RecPlayer_GetDivergeFrame
b3RecPlayer_GetFrame
b3RecPlayer_GetFrameCount
b3RecPlayer_GetFrameQuery
b3RecPlayer_GetFrameQueryCount
b3RecPlayer_GetFrameQueryHit
b3RecPlayer_GetInfo
b3RecPlayer_GetKeyframeBudget
b3RecPlayer_GetKeyframeBytes
b3RecPlayer_GetKeyframeInterval
b3RecPlayer_GetKeyframeMinInterval
b3RecPlayer_GetWorldId
b3RecPlayer_HasDiverged
b3RecPlayer_IsAtEnd
b3RecPlayer_IsAtPreStep
b3RecPlayer_Restart
b3RecPlayer_SeekFrame
b3RecPlayer_SetDebugShapeCallbacks
b3RecPlayer_SetKeyframePolicy
b3RecPlayer_SetWorkerCount
b3RecPlayer_StepFrame
b3RecPlayer_SubStepFrame
b3Recording_GetData
b3Recording_GetSize
b3RevoluteJoint_EnableLimit
b3RevoluteJoint_EnableMotor
b3RevoluteJoint_EnableSpring
b3RevoluteJoint_GetAngle
b3RevoluteJoint_GetLowerLimit
b3RevoluteJoint_GetMaxMotorTorque
b3RevoluteJoint_GetMotorSpeed
b3RevoluteJoint_GetMotorTorque
b3RevoluteJoint_GetSpringDampingRatio
b3RevoluteJoint_GetSpringHertz
b3RevoluteJoint_GetTargetAngle
b3RevoluteJoint_GetUpperLimit
b3RevoluteJoint_IsLimitEnabled
b3RevoluteJoint_IsMotorEnabled
b3RevoluteJoint_IsSpringEnabled
b3RevoluteJoint_SetLimits
b3RevoluteJoint_SetMaxMotorTorque
b3RevoluteJoint_SetMotorSpeed
b3RevoluteJoint_SetSpringDampingRatio
b3RevoluteJoint_SetSpringHertz
b3RevoluteJoint_SetTargetAngle
b3SaveRecordingToFile
b3ScaleBox
b3SegmentDistance
b3SetAllocator
b3SetAssertFcn
b3SetLengthUnitsPerMeter
b3SetLogFcn
b3ShapeCast
b3ShapeCastCapsule
b3ShapeCastCompound
b3ShapeCastHeightField
b3ShapeCastHull
b3ShapeCastMesh
b3ShapeCastSphere
b3ShapeDistance
b3Shape_ApplyWind
b3Shape_AreContactEventsEnabled
b3Shape_AreHitEventsEnabled
b3Shape_ArePreSolveEventsEnabled
b3Shape_AreSensorEventsEnabled
b3Shape_ComputeMassData
b3Shape_EnableContactEvents
b3Shape_EnableHitEvents
b3Shape_EnablePreSolveEvents
b3Shape_EnableSensorEvents
b3Shape_GetAABB
b3Shape_GetBody
b3Shape_GetCapsule
b3Shape_GetClosestPoint
b3Shape_GetCompound
b3Shape_GetContactCapacity
b3Shape_GetContactData
b3Shape_GetDensity
b3Shape_GetFilter
b3Shape_GetFriction
b3Shape_GetHeightField
b3Shape_GetHull
b3Shape_GetMesh
b3Shape_GetMeshMaterialCount
b3Shape_GetMeshSurfaceMaterial
b3Shape_GetName
b3Shape_GetRestitution
b3Shape_GetSensorCapacity
b3Shape_GetSensorData
b3Shape_GetSphere
b3Shape_GetSurfaceMaterial
b3Shape_GetType
b3Shape_GetUserData
b3Shape_GetWorld
b3Shape_IsSensor
b3Shape_IsValid
b3Shape_RayCast
b3Shape_SetCapsule
b3Shape_SetDensity
b3Shape_SetFilter
b3Shape_SetFriction
b3Shape_SetHull
b3Shape_SetMesh
b3Shape_SetMeshMaterial
b3Shape_SetName
b3Shape_SetRestitution
b3Shape_SetSphere
b3Shape_SetSurfaceMaterial
b3Shape_SetUserData
b3SimplifyHull2D
b3SolvePlanes
b3SphericalJoint_EnableConeLimit
b3SphericalJoint_EnableMotor
b3SphericalJoint_EnableSpring
b3SphericalJoint_EnableTwistLimit
b3SphericalJoint_GetConeAngle
b3SphericalJoint_GetConeLimit
b3SphericalJoint_GetLowerTwistLimit
b3SphericalJoint_GetMaxMotorTorque
b3SphericalJoint_GetMotorTorque
b3SphericalJoint_GetMotorVelocity
b3SphericalJoint_GetSpringDampingRatio
b3SphericalJoint_GetSpringHertz
b3SphericalJoint_GetTargetRotation
b3SphericalJoint_GetTwistAngle
b3SphericalJoint_GetUpperTwistLimit
b3SphericalJoint_IsConeLimitEnabled
b3SphericalJoint_IsMotorEnabled
b3SphericalJoint_IsSpringEnabled
b3SphericalJoint_IsTwistLimitEnabled
b3SphericalJoint_SetConeLimit
b3SphericalJoint_SetMaxMotorTorque
b3SphericalJoint_SetMotorVelocity
b3SphericalJoint_SetSpringDampingRatio
b3SphericalJoint_SetSpringHertz
b3SphericalJoint_SetTargetRotation
b3SphericalJoint_SetTwistLimits
b3Steiner
b3TimeOfImpact
b3ValidateCompound
b3ValidateReplay
b3WeldJoint_GetAngularDampingRatio
b3WeldJoint_GetAngularHertz
b3WeldJoint_GetLinearDampingRatio
b3WeldJoint_GetLinearHertz
b3WeldJoint_SetAngularDampingRatio
b3WeldJoint_SetAngularHertz
b3WeldJoint_SetLinearDampingRatio
b3WeldJoint_SetLinearHertz
b3WheelJoint_EnableSpinMotor
b3WheelJoint_EnableSteering
b3WheelJoint_EnableSteeringLimit
b3WheelJoint_EnableSuspension
b3WheelJoint_EnableSuspensionLimit
b3WheelJoint_GetLowerSteeringLimit
b3WheelJoint_GetLowerSuspensionLimit
b3WheelJoint_GetMaxSpinTorque
b3WheelJoint_GetMaxSteeringTorque
b3WheelJoint_GetSpinMotorSpeed
b3WheelJoint_GetSpinSpeed
b3WheelJoint_GetSpinTorque
b3WheelJoint_GetSteeringAngle
b3WheelJoint_GetSteeringDampingRatio
b3WheelJoint_GetSteeringHertz
b3WheelJoint_GetSteeringTorque
b3WheelJoint_GetSuspensionDampingRatio
b3WheelJoint_GetSuspensionHertz
b3WheelJoint_GetTargetSteeringAngle
b3WheelJoint_GetUpperSteeringLimit
b3WheelJoint_GetUpperSuspensionLimit
b3WheelJoint_IsSpinMotorEnabled
b3WheelJoint_IsSteeringEnabled
b3WheelJoint_IsSteeringLimitEnabled
b3WheelJoint_IsSuspensionEnabled
b3WheelJoint_IsSuspensionLimitEnabled
b3WheelJoint_SetMaxSpinTorque
b3WheelJoint_SetMaxSteeringTorque
b3WheelJoint_SetSpinMotorSpeed
b3WheelJoint_SetSteeringDampingRatio
b3WheelJoint_SetSteeringHertz
b3WheelJoint_SetSteeringLimits
b3WheelJoint_SetSuspensionDampingRatio
b3WheelJoint_SetSuspensionHertz
b3WheelJoint_SetSuspensionLimits
b3WheelJoint_SetTargetSteeringAngle
b3World_CastMover
b3World_CastRay
b3World_CastRayClosest
b3World_CastRay_Static
b3World_CastShape
b3World_CastShape_Static
b3World_CollideMover
b3World_Draw
b3World_DumpMemoryStats
b3World_EnableContinuous
b3World_EnableRestitutionPropagation
b3World_EnableSSE2Fallback
b3World_EnableSleeping
b3World_EnableSpeculative
b3World_EnableWarmStarting
b3World_Explode
b3World_GetAwakeBodyCount
b3World_GetBodyEvents
b3World_GetBounds
b3World_GetContactEvents
b3World_GetContactRecycleDistance
b3World_GetCounters
b3World_GetGravity
b3World_GetHitEventThreshold
b3World_GetIsotropicInertiaTolerance
b3World_GetJointEvents
b3World_GetMaxCapacity
b3World_GetMaximumLinearSpeed
b3World_GetProfile
b3World_GetRestitutionIterations
b3World_GetRestitutionThreshold
b3World_GetSensorEvents
b3World_GetUserData
b3World_GetWorkerCount
b3World_IsContinuousEnabled
b3World_IsRestitutionPropagationEnabled
b3World_IsSleepingEnabled
b3World_IsValid
b3World_IsWarmStartingEnabled
b3World_OverlapAABB
b3World_OverlapAABB_Static
b3World_OverlapShape
b3World_OverlapShape_Static
b3World_SetContactRecycleDistance
b3World_SetContactTuning
b3World_SetCustomFilterCallback
b3World_SetFrictionCallback
b3World_SetGravity
b3World_SetHitEventThreshold
b3World_SetIsotropicInertiaTolerance
b3World_SetMaximumLinearSpeed
b3World_SetPreSolveCallback
b3World_SetRestitutionCallback
b3World_SetRestitutionIterations
b3World_SetRestitutionThreshold
b3World_SetUserData
b3World_SetWorkerCount
b3World_StartRecording
b3World_Step
b3World_StopRecording
```


---

# Referência normativa e contratos completos

Esta seção complementa o índice anterior com os contratos públicos que não estavam detalhados nele. A referência corresponde ao código da branch `development` no momento desta revisão. As assinaturas C abaixo são as declarações consumidas pelos bindings LuaJIT gerados; os nomes são preservados na API Lua, salvo quando uma seção descreve um wrapper Lua explícito.

## 1. Inicialização e namespaces públicos

A Selene inicializa os bindings antes de executar o jogo. Em um script normal, não é necessário chamar `require("ffi")`, carregar bibliotecas dinâmicas nem conhecer JNI, FFI ou os adaptadores nativos.

Os módulos e aliases publicados são:

| Acesso | Descrição |
|---|---|
| `selene` | Tabela canônica da API unificada |
| `sel` | Alias de conveniência para a API unificada |
| `rl` | Alias de conveniência, tradicionalmente usado para Raylib |
| `selene.raylib` / `require("raylib")` | API Raylib e construtores de tipos |
| `selene.raymath` / `require("raymath")` | Operações matemáticas |
| `selene.rcamera` / `require("rcamera")` | Utilitários de câmera |
| `selene.rlgl` / `require("rlgl")` | API gráfica de baixo nível |
| `selene.box2d` / `require("box2d")` | API Box2D |
| `selene.box3d` / `require("box3d")` | API Box3D |
| `selene.android` / `require("selene.android")` | Helpers de plataforma agrupados sob o namespace Android |
| `selene.platform` | Identificação da plataforma e consulta de capacidades |
| `selene.launcher` / `require("selene.launcher")` | Execução de scripts em contextos isolados |
| `selene.scenes` / `selene.graphics.scenes` | Navegação e histórico de cenas |
| `selene.ui` / `require("selene.ui")` | Primitivas Lua de interface usadas pelas telas internas |
| `selene.socket`, `selene.enet`, `selene.mime` | Módulos de rede LuaSocket/ENet/MIME quando registrados no runtime |

As funções e constantes dos módulos nativos são copiadas para a tabela unificada. Em caso de colisão, a primeira definição encontrada na ordem de módulos do bootstrap prevalece. Para eliminar ambiguidades, prefira sempre o namespace específico.

Os nomes globais são publicados somente quando o nome ainda não existe em `_G`; os aliases oficiais `selene`, `sel` e `rl` são então definidos pelo bootstrap.

### 1.1 Imutabilidade dos módulos

As tabelas `raylib`, `raymath`, `rcamera`, `rlgl`, `box2d` e `box3d` são somente leitura. `selene`, `sel` e `rl` são graváveis por padrão.

```lua
selene.set_readonly(true) -- protege os três aliases
selene.set_readonly(false)

selene.set_readonly({
    all = true,
    sel = false,
    rl = true,
})

local state = selene.get_readonly()
-- { selene = boolean, sel = boolean, rl = boolean }
```

`set_readonly` aceita um boolean ou uma tabela. Em uma tabela, `all` define o valor-base e as chaves `selene`, `sel` e `rl` podem sobrescrevê-lo. Chaves desconhecidas e valores não booleanos geram erro. A função retorna a configuração atual; `get_readonly` devolve uma cópia.

**Detalhe Lua 5.1/LuaJIT:** a metatable `__newindex` não intercepta a sobrescrita de chaves que já existem na tabela canônica `selene`. Para proteção de escrita mais estrita, use os aliases `sel` e `rl`, que são proxies.

## 2. Eventos da Selene

Os eventos Lua são independentes dos callbacks C internos. Os nomes são normalizados para minúsculas.

| Assinatura | Retorno e comportamento |
|---|---|
| `selene.on_event(name, callback)` | Retorna um ID numérico; registra callback persistente |
| `selene.once_event(name, callback)` | Retorna um ID; remove o callback antes de executá-lo pela primeira vez |
| `selene.off_event(name)` | Remove todos os callbacks do evento e retorna a quantidade removida |
| `selene.off_event(name, callback)` | Remove os registros associados à função e retorna a quantidade |
| `selene.off_event(name, id)` | Remove o registro com o ID e retorna a quantidade |
| `selene.emit_event(name, ...)` | Executa os callbacks registrados e retorna quantos foram chamados |
| `selene.poll_events()` | Bombeia eventos nativos e verifica eventos de janela/foco no desktop |

Exemplo:

```lua
local listener = selene.on_event("item_collected", function(item)
    print("Coletado:", item)
end)

selene.emit_event("item_collected", "key")
selene.off_event("item_collected", listener)
```

Eventos de janela observados pelo runtime incluem `resize(width, height)`, `focus(focused)`, `blur()` e `orientation(name, width, height)`. O evento `orientation` é emitido quando a proporção da janela muda entre retrato e paisagem. No Android, eventos nativos são entregues pela fila do Core, evitando duplicação por polling de janela desktop.

Erros lançados por callbacks são propagados com o nome do evento no erro. O callback `once` é removido antes de sua execução.

## 3. Plataforma

`selene.platform` permite consultar o adaptador ativo sem depender de símbolos nativos.

| Função | Retorno |
|---|---|
| `selene.platform.getOS()` | Nome da plataforma retornado pelo Core |
| `selene.platform.isAndroid()` | Boolean |
| `selene.platform.isLinux()` | Boolean |
| `selene.platform.isWindows()` | Boolean |
| `selene.platform.has(capability)` | Boolean para a capacidade informada |
| `selene.platform.capabilities()` | Array Lua com as capacidades anunciadas pelo Core |

```lua
print("Plataforma:", selene.platform.getOS())
if selene.platform.has("notifications") then
    print("O adaptador anuncia suporte a notificações")
end
```

Os identificadores de capacidades são fornecidos pelo Core/adaptador da plataforma. Não presuma que uma capacidade existe apenas porque uma função Lua está presente; consulte `has` ou `capabilities`.

## 4. Cenas

Módulo: `selene.graphics.scenes`; alias: `selene.scenes`; também disponível por `require("selene.graphics.scenes")`.

| Função | Contrato |
|---|---|
| `set_root(path)` | Define o caminho/nome da cena raiz |
| `push(path, opts)` | Executa uma cena filha e adiciona uma entrada ao histórico, se habilitado |
| `goTo(path, opts)` | Alias de `push` |
| `back()` / `pop()` | Fecha a cena atual e retorna à anterior; retorna `false` se não houver anterior |
| `replace(path, opts)` | Substitui a cena atual sem acrescentar nível ao histórico; não substitui a raiz |
| `home()` | Encerra as cenas intermediárias e retorna à raiz |
| `can_back()` | Indica se existe uma cena anterior |
| `current()` | Caminho/nome da cena atual ou `nil` |
| `history()` | Cópia do histórico da raiz à cena atual |
| `depth()` | Quantidade de entradas do histórico |
| `owns_current()` | Indica se o contexto de execução atual corresponde à entrada de cena atual |
| `is_history_enabled()` | Consulta o estado do histórico |
| `set_history_enabled(enabled)` | Ativa/desativa; retorna o estado anterior |
| `enable_history()` / `disable_history()` | Atalhos de ativação/desativação |
| `is_orientation_isolation_enabled()` | Consulta o isolamento de orientação |
| `set_orientation_isolation(enabled)` | Define o isolamento; retorna o estado anterior |

`path` pode ser uma string de caminho, uma função/chunk ou uma tabela de cena, conforme aceito por `launcher.run`. `opts` é encaminhado ao Launcher. Campos relevantes usados pela biblioteca incluem `name` (rótulo de histórico para função/tabela) e `orientation_isolation` (sobrescrita por chamada).

A configuração padrão é carregada de `selene/config.lua`:

```lua
return {
    history = true,
    exit_popup = true,
    orientation_isolation = true,
    default_orientation = "unspecified",
}
```

O isolamento de orientação vem ativado por padrão. Com ele, a orientação solicitada por uma cena é restaurada quando o contexto retorna à cena anterior. Pode ser desativado globalmente por `set_orientation_isolation(false)` ou individualmente com `{ orientation_isolation = false }`.

O Launcher mantém a pilha de contextos de execução; a biblioteca de cenas mantém o histórico de navegação. São responsabilidades distintas. Use `scenes.push` para navegação de interface. Use `launcher.run` quando quiser executar um contexto isolado sem registrá-lo no histórico.

## 5. Launcher

Módulo: `selene.launcher`; alias global `launcher`.

| Função | Contrato |
|---|---|
| `is_ready()` | Informa se o bootstrap e a janela nativa estão prontos |
| `init(width, height, title, flags)` | Inicializa/reutiliza a única janela nativa e configura FPS; retorna boolean |
| `run(path, opts)` | Executa string, função/chunk ou tabela em contexto isolado; retorna `true, nil, result` ou lança erro |
| `close_current()` | Solicita o encerramento do contexto atual; retorna `false` se não houver contexto |
| `current_path()` | Caminho do contexto atual ou `nil` |
| `runtime_depth()` | Profundidade da pilha de execução |
| `reset_exit_state()` | Limpa estados residuais de teclas/gestos; retorna `true` |
| `should_quit()` | Indica se o usuário solicitou encerrar a janela/processo |
| `is_running()` | Indica se há contexto filho em execução |
| `shutdown()` | Fecha os recursos de áudio e janela gerenciados pelo Launcher |

`launcher.run(path, opts)` deve ser chamado fora de um bloco `BeginDrawing/EndDrawing` do contexto pai. O Launcher fecha e reabre o frame quando necessário. Não crie uma segunda janela nativa: os contextos compartilham a janela e o contexto gráfico do processo.

O Launcher instala proteções de ciclo de vida para operações globais de janela, áudio e desenho. As chamadas de inicialização/fechamento feitas por jogos filhos são adaptadas para preservar a janela compartilhada.

## 6. Toolkit de interface Selene

Módulo: `selene.ui`. É um conjunto de primitivas Lua usado pelas telas internas; pode ser reutilizado por jogos, mas não constitui um sistema de widgets persistentes.

| Função | Contrato |
|---|---|
| `layout(width, height)` | Retorna dimensões, escala, função `px` e métricas de UI |
| `scale_for(width, height)` | Retorna escala limitada entre 0,45 e 2,60 |
| `clamp(value, min, max)` | Limita um valor |
| `point_in(x, y, rectangle)` | Testa ponto contra retângulo |
| `now()` | Tempo de Raylib, com fallback para `os.clock()` |
| `pointer()` | Retorna `x, y` do primeiro toque ou do mouse |
| `pressed()` | Boolean: toque/mouse pressionado no frame |
| `down()` | Boolean: toque/mouse mantido pressionado |
| `measure(text, size)` | Mede texto em pixels |
| `text(text, x, y, size, color, shadow)` | Desenha texto; sombra ativada por padrão |
| `text_centered(text, center_x, y, size, color, shadow)` | Desenha texto centralizado |
| `wrap(text, width, size, gap)` | Retorna `lines, total_height`; cada linha contém `text` e `height` |
| `background(width, height, top, bottom)` | Desenha fundo gradiente e decoração |
| `panel(rectangle, opts)` | Desenha painel arredondado |
| `button(rectangle, label, opts)` | Desenha botão; não implementa sozinho o estado de clique |
| `dot(x, y, radius, color, pulse)` | Desenha indicador circular |
| `scrollbar(rectangle, scroll, content, view)` | Desenha barra quando o conteúdo excede a área visível |

`layout` retorna `w`, `h`, `s`, `px`, `pad`, `gap`, `title`, `subtitle`, `text`, `small`, `tiny`, `button`, `radius` e `border`. `px(value, minimum)` converte uma métrica de referência em pixels escalados.

Opções de `panel`: `fill`, `line`, `radius`, `thickness`. Opções de `button`: `variant` (`primary`, `secondary`, `ghost`, `danger`, `term`), `hot`, `radius`, `font`, `prefix`, `align` e `padding`.

## 7. API de plataforma em `selene.android`

Apesar do nome histórico do namespace, as funções abaixo são wrappers do Core e só devem ser consideradas disponíveis quando a plataforma oferecer o recurso. `isAvailable()` e `isAndroid()` identificam especificamente Android; não são um teste genérico de suporte a notificações.

### 7.1 Estado do jogo inicial e SAF

| Função | Contrato |
|---|---|
| `isAvailable()` / `isAndroid()` | Boolean: runtime Android |
| `getSafMountCount()` | Quantidade de mounts SAF |
| `setStartupGameAlias(alias)` | Define alias SAF do jogo a abrir no próximo início; aceita string ou `nil`; retorna boolean |
| `getStartupGameAlias()` | Alias configurado ou `nil` |
| `exitApplication(clearStartupGame)` | Solicita encerramento da Activity; limpa alias de inicialização somente quando argumento é `true`; retorna boolean |

Aliases snake_case: `set_startup_game_alias`, `get_startup_game_alias`, `exit_application`.

### 7.2 Sensores

| Função | Contrato |
|---|---|
| `initializeSensors()` | Inicializa a ponte de sensores |
| `enableSensor(sensor)` / `disableSensor(sensor)` | Ativa/desativa o sensor |
| `isSensorAvailable(sensor)` | Boolean |
| `getAccelerometer()` | Tabela `{ x, y, z }` |
| `getGyroscope()` | Tabela `{ x, y, z }` |

Constantes: `SENSOR_ACCELEROMETER = 0`, `SENSOR_GYROSCOPE = 1`. Aliases snake_case correspondentes também estão disponíveis.

### 7.3 Orientação

`setOrientation(value)` aceita um inteiro de 0 a 15 ou um nome textual (maiúsculas/minúsculas, espaços e hífens são normalizados). Nomes reconhecidos: `portrait`, `portrait_reversed`, `landscape`, `landscape_reversed`, `sensor`, `full_sensor`, `user`, `locked`, `unspecified`, `behind`, `nosensor`, `sensor_landscape`, `sensor_portrait`, `user_landscape`, `user_portrait` e `full_user`. Variações `reverse_portrait`, `portrait_reverse`, `reverse_landscape`, `landscape_reverse` e `no_sensor` também são aceitas.

| Função | Contrato |
|---|---|
| `setOrientation(value)` | Solicita orientação à Activity |
| `setDefaultOrientation(value)` | Define orientação solicitada e registra o padrão do contexto atual |
| `getDefaultOrientation()` | Padrão registrado pelo Launcher ou `nil` |
| `getOrientation()` | Orientação reportada pelo Android |
| `getRequestedOrientation()` | Modo solicitado à Activity ou `nil` |
| `unlockOrientation()` | Atalho para `full_sensor` |
| `portrait()`, `portraitReversed()` | Atalhos retrato |
| `landscape()`, `landscapeReversed()` | Atalhos paisagem |
| `sensorOrientation()`, `fullSensor()` | Atalhos de orientação por sensor |
| `userOrientation()`, `fullUser()` | Atalhos de orientação do usuário |
| `lockOrientation()` | Solicita orientação bloqueada |

Constantes: `ORIENTATION_PORTRAIT`, `ORIENTATION_PORTRAIT_REVERSED`, `ORIENTATION_LANDSCAPE`, `ORIENTATION_LANDSCAPE_REVERSED`, `ORIENTATION_SENSOR`, `ORIENTATION_FULL_SENSOR`, `ORIENTATION_USER`, `ORIENTATION_LOCKED`, `ORIENTATION_UNSPECIFIED`, `ORIENTATION_BEHIND`, `ORIENTATION_NOSENSOR`, `ORIENTATION_SENSOR_LANDSCAPE`, `ORIENTATION_SENSOR_PORTRAIT`, `ORIENTATION_USER_LANDSCAPE`, `ORIENTATION_USER_PORTRAIT`, `ORIENTATION_FULL_USER`.

Todos os métodos de orientação possuem aliases snake_case.

### 7.4 Teclado virtual

| Função | Contrato |
|---|---|
| `showSoftKeyboard()` / `hideSoftKeyboard()` | Solicita mostrar/ocultar teclado |
| `getLastSoftKeyCode()` | Código Android da última tecla |
| `getLastSoftKeyLabel()` | Label/código de label da tecla |
| `getLastSoftKeyUnicode()` | Code point Unicode |
| `getLastSoftKeyChar()` | String UTF-8 correspondente; Enter retorna newline, Backspace retorna `\b`; sem caractere válido retorna string vazia |
| `clearLastSoftKey()` | Limpa estado da última tecla |

Aliases snake_case: `show_soft_keyboard`, `hide_soft_keyboard`, `get_last_soft_key_code`, `get_last_soft_key_label`, `get_last_soft_key_unicode`, `get_last_soft_key_char`, `clear_last_soft_key`.

### 7.5 Toasts

```lua
selene.android.toast("Salvo", {
    duration = selene.android.TOAST_SHORT,
    gravity = selene.android.TOAST_BOTTOM,
    background_color = 0xDD222222,
    text_color = 0xFFFFFFFF,
})
```

`toast(text, options)` exige texto string; retorna `true` depois de encaminhar a solicitação. Campos opcionais: `duration`, `gravity`, `background_color`, `text_color`. Constantes: `TOAST_SHORT = 0`, `TOAST_LONG = 1`, `TOAST_BOTTOM = 0`, `TOAST_CENTER = 1`, `TOAST_TOP = 2`.

A aparência e a posição podem ser controladas pelo sistema operacional e pelo adaptador. Não presuma que todos os campos visuais tenham efeito idêntico em todas as plataformas.

### 7.6 Notificações

```lua
local android = selene.android

local id = 42
android.notify({
    id = id,
    title = "Download concluído",
    text = "O arquivo está pronto.",
    content_action = "open_download",
    actions = {
        { id = "open", title = "Abrir" },
        { id = "dismiss", title = "Dispensar" },
    },
})

local action = android.getNotificationAction()
if action == "open" then
    print("Abrir arquivo")
end
```

Funções:

| Função | Contrato |
|---|---|
| `notify(options)` | Envia tabela de opções e retorna `true` após encaminhamento |
| `notifyBigText(options)` | Define estilo `NOTIFICATION_BIG_TEXT` e envia |
| `notifyBigPicture(options)` | Define estilo `NOTIFICATION_BIG_PICTURE` e envia |
| `notifyInbox(options)` | Define estilo `NOTIFICATION_INBOX` e envia |
| `notifyProgress(options)` | Define estilo `NOTIFICATION_PROGRESS` e envia |
| `cancelNotification(id)` | Cancela ID informado; omissão usa ID 1; retorna `true` |
| `cancelAllNotifications()` | Cancela todas; retorna `true` |
| `requestNotificationPermission()` | Solicita permissão quando o adaptador/sistema exige |
| `hasNotificationPermission()` | Consulta permissão quando disponível |
| `getNotificationReply()` | Consome e retorna texto de resposta, ou valor vazio/nulo quando não há resposta |
| `getNotificationAction()` | Consome e retorna chave da ação selecionada, ou valor vazio/nulo quando não há ação |

Aliases snake_case: `notify_big_text`, `notify_big_picture`, `notify_inbox`, `notify_progress`, `cancel_notification`, `cancel_all_notifications`, `request_notification_permission`, `has_notification_permission`, `get_notification_action`, `get_notification_reply`.

Constantes de estilo: `NOTIFICATION_DEFAULT = 0`, `NOTIFICATION_BIG_TEXT = 1`, `NOTIFICATION_PROGRESS = 2`, `NOTIFICATION_INBOX = 3`, `NOTIFICATION_BIG_PICTURE = 4`, `NOTIFICATION_MESSAGING = 5`. Prioridades: `NOTIFICATION_PRIORITY_MIN = -2`, `LOW = -1`, `DEFAULT = 0`, `HIGH = 1`, `MAX = 2`. Importâncias: `NOTIFICATION_IMPORTANCE_NONE = 0`, `MIN = 1`, `LOW = 2`, `DEFAULT = 3`, `HIGH = 4`, `MAX = 5`.

Os campos aceitos por `options` são encaminhados como JSON ao Core. Campos comuns reconhecidos pelos adaptadores desktop/Web incluem `id`, `title`, `text`, `icon`, `timeout`, `priority`, `content_action` e `actions`. O adaptador Web também utiliza opções próprias da API de notificações do navegador, incluindo `image`, `badge`, `lang`, `dir`, `silent`, `renotify`, `requireInteraction`, `vibrate`, `timestamp` e `data`; `service_worker_url` pode substituir o caminho padrão do worker.

As ações são identificadores de string. Leia o resultado por polling de `getNotificationAction()`; a função consome o evento pendente. Em Android, respostas de texto exigem uma ação configurada com RemoteInput no payload de notificação e são consumidas por `getNotificationReply()`.

### 7.7 Diferenças entre plataformas

| Recurso | Android | Linux | Windows | Web |
|---|---|---|---|---|
| Toast | Nativo Android | Notificação do daemon | Balloon da área de notificação | Notificação do navegador |
| Notificação básica | Sim | Sim, com daemon Freedesktop | Sim, via Shell balloon | Sim, com permissão/API do navegador |
| Ação de conteúdo | Sim | Sim | Sim | Sim, com Service Worker |
| Ações adicionais | Botões nativos | Até 8, conforme daemon | Menu nativo de compatibilidade | Até 8, com Service Worker |
| Resposta de texto | RemoteInput | Não há suporte portátil | Não há no balloon legado | Não faz parte da Notifications API padrão |
| Permissão explícita | Conforme versão Android | Não há consulta portátil | Não é solicitada por esta API | Controlada pelo navegador/origem |

Limitações importantes:
- Linux depende de `notify-send` e de um daemon `org.freedesktop.Notifications`; o daemon controla aparência e posicionamento.
- Windows usa atualmente o balloon legado da Shell. Não oferece imagens ricas, resposta inline nem botões modernos de Toast.
- Web exige HTTPS (localhost é exceção) e que `selene-notifications-sw.js` seja publicado na mesma origem para encaminhar ações. Sem worker, o adaptador recorre a notificações comuns.
- A presença de uma função no Lua não garante que a plataforma implemente a capacidade correspondente. Verifique `selene.platform.has` quando aplicável.

## 8. VFS e caminhos

A API de arquivos integrada à Selene opera sobre o Virtual File System (VFS), e não deve ser interpretada como acesso irrestrito ao filesystem nativo. Os prefixos de armazenamento documentados são:

| Prefixo | Finalidade |
|---|---|
| `assets:` | Recursos empacotados, normalmente somente leitura |
| `internal:` | Dados privados da aplicação |
| `external:` | Diretório de jogo selecionado/fornecido |
| `user:` | Dados persistentes do usuário |

As funções Raylib relacionadas a arquivos e diretórios são redirecionadas ao VFS quando o bootstrap está ativo. Entre elas: `FileExists`, `DirectoryExists`, `MakeDirectory`, `FileRemove`, `FileRename`, `FileCopy`, `FileMove`, `GetFileLength`, `GetFileModTime`, `FileTextFindIndex`, `FileTextReplace`, `LoadDirectoryFiles`, `LoadDirectoryFilesEx` e seus aliases de compatibilidade.

A lista retornada por `LoadDirectoryFiles` é uma tabela Lua compatível com os campos `capacity`, `count` e `paths`; os índices de `paths` começam em zero para compatibilidade com `FilePathList`. Não é uma alocação nativa e `UnloadDirectoryFiles` não precisa liberar memória nesse wrapper.

No Android, diretórios SAF são acessados por aliases persistidos; URIs `content://` não são caminhos POSIX. Em Linux e Windows, o VFS usa PhysicsFS. No Web, a persistência durável depende de sincronização de armazenamento do host (IDBFS/OPFS), e o seletor de arquivos do navegador não expõe caminhos locais arbitrários.

## 9. Bibliotecas C: assinaturas públicas completas

As seções abaixo são o inventário de protótipos C efetivamente consumidos pelos bindings Lua. Os tipos de structs, enums, callbacks e aliases são declarados nos módulos gerados correspondentes. Os nomes de funções são os mesmos usados em Lua. Os protótipos servem como referência de parâmetros e retornos; a documentação oficial de cada biblioteca continua sendo a fonte conceitual para semântica detalhada de física, renderização e ciclo de vida.

### 9.1 Raylib

Módulo `raylib`. O inventário abaixo contém 620 funções públicas.

```c
void InitWindow(int width, int height, const char* title);
void CloseWindow(void);
bool WindowShouldClose(void);
bool IsWindowReady(void);
bool IsWindowFullscreen(void);
bool IsWindowHidden(void);
bool IsWindowMinimized(void);
bool IsWindowMaximized(void);
bool IsWindowFocused(void);
bool IsWindowResized(void);
bool IsWindowState(unsigned int flag);
void SetWindowState(unsigned int flags);
void ClearWindowState(unsigned int flags);
void ToggleFullscreen(void);
void ToggleBorderlessWindowed(void);
void MaximizeWindow(void);
void MinimizeWindow(void);
void RestoreWindow(void);
void SetWindowIcon(Image image);
void SetWindowIcons(Image* images, int count);
void SetWindowTitle(const char* title);
void SetWindowPosition(int x, int y);
void SetWindowMonitor(int monitor);
void SetWindowMinSize(int width, int height);
void SetWindowMaxSize(int width, int height);
void SetWindowSize(int width, int height);
void SetWindowOpacity(float opacity);
void SetWindowFocused(void);
void* GetWindowHandle(void);
int GetScreenWidth(void);
int GetScreenHeight(void);
int GetRenderWidth(void);
int GetRenderHeight(void);
int GetMonitorCount(void);
int GetCurrentMonitor(void);
Vector2 GetMonitorPosition(int monitor);
int GetMonitorWidth(int monitor);
int GetMonitorHeight(int monitor);
int GetMonitorPhysicalWidth(int monitor);
int GetMonitorPhysicalHeight(int monitor);
int GetMonitorRefreshRate(int monitor);
Vector2 GetWindowPosition(void);
Vector2 GetWindowScaleDPI(void);
const char* GetMonitorName(int monitor);
void SetClipboardText(const char* text);
const char* GetClipboardText(void);
bool SetClipboardImage(Image image);
Image GetClipboardImage(void);
void EnableEventWaiting(void);
void DisableEventWaiting(void);
void ShowCursor(void);
void HideCursor(void);
bool IsCursorHidden(void);
void EnableCursor(void);
void DisableCursor(void);
bool IsCursorOnScreen(void);
void ClearBackground(Color color);
void BeginDrawing(void);
void EndDrawing(void);
void BeginMode2D(Camera2D camera);
void EndMode2D(void);
void BeginMode3D(Camera3D camera);
void EndMode3D(void);
void BeginTextureMode(RenderTexture target);
void EndTextureMode(void);
void BeginShaderMode(Shader shader);
void EndShaderMode(void);
void BeginBlendMode(int mode);
void EndBlendMode(void);
void BeginScissorMode(int x, int y, int width, int height);
void EndScissorMode(void);
void BeginVrStereoMode(VrStereoConfig config);
void EndVrStereoMode(void);
VrStereoConfig LoadVrStereoConfig(VrDeviceInfo device);
void UnloadVrStereoConfig(VrStereoConfig config);
Shader LoadShader(const char* vsFileName, const char* fsFileName);
Shader LoadShaderFromMemory(const char* vsCode, const char* fsCode);
bool IsShaderValid(Shader shader);
int GetShaderLocation(Shader shader, const char* uniformName);
int GetShaderLocationAttrib(Shader shader, const char* attribName);
void SetShaderValue(Shader shader, int locIndex, const void* value, int uniformType);
void SetShaderValueV(Shader shader, int locIndex, const void* value, int uniformType, int count);
void SetShaderValueMatrix(Shader shader, int locIndex, Matrix mat);
void SetShaderValueTexture(Shader shader, int locIndex, Texture texture);
void UnloadShader(Shader shader);
Ray GetScreenToWorldRay(Vector2 position, Camera3D camera);
Ray GetScreenToWorldRayEx(Vector2 position, Camera3D camera, int width, int height);
Vector2 GetWorldToScreen(Vector3 position, Camera3D camera);
Vector2 GetWorldToScreenEx(Vector3 position, Camera3D camera, int width, int height);
Vector2 GetWorldToScreen2D(Vector2 position, Camera2D camera);
Vector2 GetScreenToWorld2D(Vector2 position, Camera2D camera);
Matrix GetCameraMatrix(Camera3D camera);
Matrix GetCameraMatrix2D(Camera2D camera);
void SetTargetFPS(int fps);
float GetFrameTime(void);
double GetTime(void);
int GetFPS(void);
void SwapScreenBuffer(void);
void PollInputEvents(void);
void WaitTime(double seconds);
void SetRandomSeed(unsigned int seed);
int GetRandomValue(int min, int max);
int* LoadRandomSequence(unsigned int count, int min, int max);
void UnloadRandomSequence(int* sequence);
void TakeScreenshot(const char* fileName);
void SetConfigFlags(unsigned int flags);
void OpenURL(const char* url);
void SetTraceLogLevel(int logLevel);
void TraceLog(int logLevel, const char* text, ...);
void SetTraceLogCallback(TraceLogCallback callback);
void* MemAlloc(unsigned int size);
void* MemRealloc(void* ptr, unsigned int size);
void MemFree(void* ptr);
unsigned char* LoadFileData(const char* fileName, int* dataSize);
void UnloadFileData(unsigned char* data);
bool SaveFileData(const char* fileName, const void* data, int dataSize);
bool ExportDataAsCode(const unsigned char* data, int dataSize, const char* fileName);
char* LoadFileText(const char* fileName);
void UnloadFileText(char* text);
bool SaveFileText(const char* fileName, const char* text);
void SetLoadFileDataCallback(LoadFileDataCallback callback);
void SetSaveFileDataCallback(SaveFileDataCallback callback);
void SetLoadFileTextCallback(LoadFileTextCallback callback);
void SetSaveFileTextCallback(SaveFileTextCallback callback);
int FileRename(const char* fileName, const char* fileRename);
int FileRemove(const char* fileName);
int FileCopy(const char* srcPath, const char* dstPath);
int FileMove(const char* srcPath, const char* dstPath);
int FileTextReplace(const char* fileName, const char* search, const char* replacement);
int FileTextFindIndex(const char* fileName, const char* search);
bool FileExists(const char* fileName);
bool DirectoryExists(const char* dirPath);
bool IsFileExtension(const char* fileName, const char* ext);
bool IsFileHidden(const char* filePath);
int GetFileLength(const char* fileName);
long GetFileModTime(const char* fileName);
const char* GetFileExtension(const char* fileName);
const char* GetFileName(const char* filePath);
const char* GetFileNameWithoutExt(const char* filePath);
const char* GetDirectoryPath(const char* filePath);
const char* GetPrevDirectoryPath(const char* dirPath);
const char* GetWorkingDirectory(void);
const char* GetApplicationDirectory(void);
int MakeDirectory(const char* dirPath);
int ChangeDirectory(const char* dirPath);
bool IsPathFile(const char* path);
bool IsPathDirectory(const char* path);
bool IsPathAbsolute(const char* path);
bool IsFileNameValid(const char* fileName);
FilePathList LoadDirectoryFiles(const char* dirPath);
FilePathList LoadDirectoryFilesEx(const char* basePath, const char* filter, bool scanSubdirs);
void UnloadDirectoryFiles(FilePathList files);
bool IsFileDropped(void);
FilePathList LoadDroppedFiles(void);
void UnloadDroppedFiles(FilePathList files);
unsigned int GetDirectoryFileCount(const char* dirPath);
unsigned int GetDirectoryFileCountEx(const char* basePath, const char* filter, bool scanSubdirs);
unsigned char* CompressData(const unsigned char* data, int dataSize, int* compDataSize);
unsigned char* DecompressData(const unsigned char* compData, int compDataSize, int* dataSize);
char* EncodeDataBase64(const unsigned char* data, int dataSize, int* outputSize);
unsigned char* DecodeDataBase64(const char* text, int* outputSize);
unsigned int ComputeCRC32(const unsigned char* data, int dataSize);
unsigned int* ComputeMD5(const unsigned char* data, int dataSize);
unsigned int* ComputeSHA1(const unsigned char* data, int dataSize);
unsigned int* ComputeSHA256(const unsigned char* data, int dataSize);
AutomationEventList LoadAutomationEventList(const char* fileName);
void UnloadAutomationEventList(AutomationEventList list);
bool ExportAutomationEventList(AutomationEventList list, const char* fileName);
void SetAutomationEventList(AutomationEventList* list);
void SetAutomationEventBaseFrame(int frame);
void StartAutomationEventRecording(void);
void StopAutomationEventRecording(void);
void PlayAutomationEvent(AutomationEvent event);
bool IsKeyPressed(int key);
bool IsKeyPressedRepeat(int key);
bool IsKeyDown(int key);
bool IsKeyReleased(int key);
bool IsKeyUp(int key);
int GetKeyPressed(void);
int GetCharPressed(void);
const char* GetKeyName(int key);
void SetExitKey(int key);
bool IsGamepadAvailable(int gamepad);
const char* GetGamepadName(int gamepad);
bool IsGamepadButtonPressed(int gamepad, int button);
bool IsGamepadButtonDown(int gamepad, int button);
bool IsGamepadButtonReleased(int gamepad, int button);
bool IsGamepadButtonUp(int gamepad, int button);
int GetGamepadButtonPressed(void);
int GetGamepadAxisCount(int gamepad);
float GetGamepadAxisMovement(int gamepad, int axis);
int SetGamepadMappings(const char* mappings);
void SetGamepadVibration(int gamepad, float leftMotor, float rightMotor, float duration);
bool IsMouseButtonPressed(int button);
bool IsMouseButtonDown(int button);
bool IsMouseButtonReleased(int button);
bool IsMouseButtonUp(int button);
int GetMouseX(void);
int GetMouseY(void);
Vector2 GetMousePosition(void);
Vector2 GetMouseDelta(void);
void SetMousePosition(int x, int y);
void SetMouseOffset(int offsetX, int offsetY);
void SetMouseScale(float scaleX, float scaleY);
float GetMouseWheelMove(void);
Vector2 GetMouseWheelMoveV(void);
void SetMouseCursor(int cursor);
int GetTouchX(void);
int GetTouchY(void);
Vector2 GetTouchPosition(int index);
int GetTouchPointId(int index);
int GetTouchPointCount(void);
void SetGesturesEnabled(unsigned int flags);
bool IsGestureDetected(unsigned int gesture);
int GetGestureDetected(void);
float GetGestureHoldDuration(void);
Vector2 GetGestureDragVector(void);
float GetGestureDragAngle(void);
Vector2 GetGesturePinchVector(void);
float GetGesturePinchAngle(void);
void UpdateCamera(Camera3D* camera, int mode);
void UpdateCameraPro(Camera3D* camera, Vector3 movement, Vector3 rotation, float zoom);
void SetShapesTexture(Texture texture, Rectangle rec);
Texture GetShapesTexture(void);
Rectangle GetShapesTextureRectangle(void);
void DrawPixel(int posX, int posY, Color color);
void DrawPixelV(Vector2 position, Color color);
void DrawLine(int startPosX, int startPosY, int endPosX, int endPosY, Color color);
void DrawLineV(Vector2 startPos, Vector2 endPos, Color color);
void DrawLineEx(Vector2 startPos, Vector2 endPos, float thick, Color color);
void DrawLineStrip(const Vector2* points, int pointCount, Color color);
void DrawLineBezier(Vector2 startPos, Vector2 endPos, float thick, Color color);
void DrawLineDashed(Vector2 startPos, Vector2 endPos, int dashSize, int spaceSize, Color color);
void DrawTriangle(Vector2 v1, Vector2 v2, Vector2 v3, Color color);
void DrawTriangleGradient(Vector2 v1, Vector2 v2, Vector2 v3, Color c1, Color c2, Color c3);
void DrawTriangleLines(Vector2 v1, Vector2 v2, Vector2 v3, Color color);
void DrawTriangleLinesEx(Vector2 v1, Vector2 v2, Vector2 v3, float thick, Color color);
void DrawTriangleFan(const Vector2* points, int pointCount, Color color);
void DrawTriangleStrip(const Vector2* points, int pointCount, Color color);
void DrawRectangle(int posX, int posY, int width, int height, Color color);
void DrawRectangleV(Vector2 position, Vector2 size, Color color);
void DrawRectangleRec(Rectangle rec, Color color);
void DrawRectanglePro(Rectangle rec, Vector2 origin, float rotation, Color color);
void DrawRectangleGradientV(int posX, int posY, int width, int height, Color top, Color bottom);
void DrawRectangleGradientH(int posX, int posY, int width, int height, Color left, Color right);
void DrawRectangleGradientEx(Rectangle rec, Color col1, Color col2, Color col3, Color col4);
void DrawRectangleLines(int posX, int posY, int width, int height, Color color);
void DrawRectangleLinesEx(Rectangle rec, float thick, Color color);
void DrawRectangleRounded(Rectangle rec, float roundness, int segments, Color color);
void DrawRectangleRoundedLines(Rectangle rec, float roundness, int segments, Color color);
void DrawRectangleRoundedLinesEx(Rectangle rec, float roundness, int segments, float thick, Color color);
void DrawPoly(Vector2 center, int sides, float radius, float rotation, Color color);
void DrawPolyLines(Vector2 center, int sides, float radius, float rotation, Color color);
void DrawPolyLinesEx(Vector2 center, int sides, float radius, float rotation, float thick, Color color);
void DrawCircle(int centerX, int centerY, float radius, Color color);
void DrawCircleV(Vector2 center, float radius, Color color);
void DrawCircleGradient(Vector2 center, float radius, Color inner, Color outer);
void DrawCircleSector(Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color);
void DrawCircleSectorLines(Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color);
void DrawCircleSectorLinesEx(Vector2 center, float radius, float startAngle, float endAngle, int segments, float thick, Color color);
void DrawCircleLines(int centerX, int centerY, float radius, Color color);
void DrawCircleLinesV(Vector2 center, float radius, Color color);
void DrawCircleLinesEx(Vector2 center, float radius, float thick, Color color);
void DrawEllipse(int centerX, int centerY, float radiusH, float radiusV, Color color);
void DrawEllipseV(Vector2 center, float radiusH, float radiusV, Color color);
void DrawEllipseLines(int centerX, int centerY, float radiusH, float radiusV, Color color);
void DrawEllipseLinesV(Vector2 center, float radiusH, float radiusV, Color color);
void DrawEllipseLinesEx(Vector2 center, float radiusH, float radiusV, float thick, Color color);
void DrawRing(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color);
void DrawRingLines(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color);
void DrawRingLinesEx(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, float thick, Color color);
void DrawSplineLinear(const Vector2* points, int pointCount, float thick, Color color);
void DrawSplineBasis(const Vector2* points, int pointCount, float thick, Color color);
void DrawSplineCatmullRom(const Vector2* points, int pointCount, float thick, Color color);
void DrawSplineBezierQuadratic(const Vector2* points, int pointCount, float thick, Color color);
void DrawSplineBezierCubic(const Vector2* points, int pointCount, float thick, Color color);
void DrawSplineSegmentLinear(Vector2 p1, Vector2 p2, float thick, Color color);
void DrawSplineSegmentBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color);
void DrawSplineSegmentCatmullRom(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color);
void DrawSplineSegmentBezierQuadratic(Vector2 p1, Vector2 c2, Vector2 p3, float thick, Color color);
void DrawSplineSegmentBezierCubic(Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float thick, Color color);
Vector2 GetSplinePointLinear(Vector2 startPos, Vector2 endPos, float t);
Vector2 GetSplinePointBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t);
Vector2 GetSplinePointCatmullRom(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t);
Vector2 GetSplinePointBezierQuadratic(Vector2 p1, Vector2 c2, Vector2 p3, float t);
Vector2 GetSplinePointBezierCubic(Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float t);
bool CheckCollisionRecs(Rectangle rec1, Rectangle rec2);
bool CheckCollisionCircles(Vector2 center1, float radius1, Vector2 center2, float radius2);
bool CheckCollisionCircleRec(Vector2 center, float radius, Rectangle rec);
bool CheckCollisionCircleLine(Vector2 center, float radius, Vector2 p1, Vector2 p2);
bool CheckCollisionPointRec(Vector2 point, Rectangle rec);
bool CheckCollisionPointCircle(Vector2 point, Vector2 center, float radius);
bool CheckCollisionPointTriangle(Vector2 point, Vector2 p1, Vector2 p2, Vector2 p3);
bool CheckCollisionPointLine(Vector2 point, Vector2 p1, Vector2 p2, int threshold);
bool CheckCollisionPointPoly(Vector2 point, const Vector2* points, int pointCount);
bool CheckCollisionLines(Vector2 startPos1, Vector2 endPos1, Vector2 startPos2, Vector2 endPos2, Vector2* collisionPoint);
Rectangle GetCollisionRec(Rectangle rec1, Rectangle rec2);
Image LoadImage(const char* fileName);
Image LoadImageRaw(const char* fileName, int width, int height, int format, int headerSize);
Image LoadImageAnim(const char* fileName, int* frames);
Image LoadImageAnimFromMemory(const char* fileType, const unsigned char* fileData, int dataSize, int* frames);
Image LoadImageFromMemory(const char* fileType, const unsigned char* fileData, int dataSize);
Image LoadImageFromTexture(Texture texture);
Image LoadImageFromScreen(void);
bool IsImageValid(Image image);
void UnloadImage(Image image);
bool ExportImage(Image image, const char* fileName);
unsigned char* ExportImageToMemory(Image image, const char* fileType, int* fileSize);
bool ExportImageAsCode(Image image, const char* fileName);
Image GenImageColor(int width, int height, Color color);
Image GenImageGradientLinear(int width, int height, int direction, Color start, Color end);
Image GenImageGradientRadial(int width, int height, float density, Color inner, Color outer);
Image GenImageGradientSquare(int width, int height, float density, Color inner, Color outer);
Image GenImageChecked(int width, int height, int checksX, int checksY, Color col1, Color col2);
Image GenImageWhiteNoise(int width, int height, float factor);
Image GenImagePerlinNoise(int width, int height, int offsetX, int offsetY, float scale);
Image GenImageCellular(int width, int height, int tileSize);
Image GenImageText(int width, int height, const char* text);
Image ImageCopy(Image image);
Image ImageFromImage(Image image, Rectangle rec);
Image ImageFromChannel(Image image, int selectedChannel);
Image ImageText(const char* text, int fontSize, Color color);
Image ImageTextEx(Font font, const char* text, float fontSize, float spacing, Color tint);
void ImageFormat(Image* image, int newFormat);
void ImageToPOT(Image* image, Color fill);
void ImageCrop(Image* image, Rectangle crop);
void ImageAlphaCrop(Image* image, float threshold);
void ImageAlphaClear(Image* image, Color color, float threshold);
void ImageAlphaMask(Image* image, Image alphaMask);
void ImageAlphaPremultiply(Image* image);
void ImageBlurGaussian(Image* image, int blurSize);
void ImageKernelConvolution(Image* image, const float* kernel, int kernelSize);
void ImageResize(Image* image, int newWidth, int newHeight);
void ImageResizeNN(Image* image, int newWidth, int newHeight);
void ImageResizeCanvas(Image* image, int newWidth, int newHeight, int offsetX, int offsetY, Color fill);
void ImageMipmaps(Image* image);
void ImageDither(Image* image, int rBpp, int gBpp, int bBpp, int aBpp);
void ImageFlipVertical(Image* image);
void ImageFlipHorizontal(Image* image);
void ImageRotate(Image* image, int degrees);
void ImageRotateCW(Image* image);
void ImageRotateCCW(Image* image);
void ImageColorTint(Image* image, Color color);
void ImageColorInvert(Image* image);
void ImageColorGrayscale(Image* image);
void ImageColorContrast(Image* image, int contrast);
void ImageColorBrightness(Image* image, int brightness);
void ImageColorReplace(Image* image, Color color, Color replace);
Color* LoadImageColors(Image image);
Color* LoadImagePalette(Image image, int maxPaletteSize, int* colorCount);
void UnloadImageColors(Color* colors);
void UnloadImagePalette(Color* colors);
Rectangle GetImageAlphaBorder(Image image, float threshold);
Color GetImageColor(Image image, int x, int y);
void ImageClearBackground(Image* dst, Color color);
void ImageDrawPixel(Image* dst, int posX, int posY, Color color);
void ImageDrawPixelV(Image* dst, Vector2 position, Color color);
void ImageDrawLine(Image* dst, int startPosX, int startPosY, int endPosX, int endPosY, Color color);
void ImageDrawLineV(Image* dst, Vector2 start, Vector2 end, Color color);
void ImageDrawLineEx(Image* dst, Vector2 start, Vector2 end, int thick, Color color);
void ImageDrawLineStrip(Image* dst, const Vector2* points, int pointCount, Color color);
void ImageDrawTriangle(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color);
void ImageDrawTriangleGradient(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color c1, Color c2, Color c3);
void ImageDrawTriangleLines(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color);
void ImageDrawTriangleFan(Image* dst, const Vector2* points, int pointCount, Color color);
void ImageDrawTriangleStrip(Image* dst, const Vector2* points, int pointCount, Color color);
void ImageDrawRectangle(Image* dst, int posX, int posY, int width, int height, Color color);
void ImageDrawRectangleV(Image* dst, Vector2 position, Vector2 size, Color color);
void ImageDrawRectangleRec(Image* dst, Rectangle rec, Color color);
void ImageDrawRectanglePro(Image* dst, Rectangle rec, Vector2 origin, float rotation, Color color);
void ImageDrawRectangleLines(Image* dst, int posX, int posY, int width, int height, Color color);
void ImageDrawRectangleLinesEx(Image* dst, Rectangle rec, int thick, Color color);
void ImageDrawRectangleGradientEx(Image* dst, Rectangle rec, Color col1, Color col2, Color col3, Color col4);
void ImageDrawCircle(Image* dst, int centerX, int centerY, int radius, Color color);
void ImageDrawCircleV(Image* dst, Vector2 center, int radius, Color color);
void ImageDrawCircleLines(Image* dst, int centerX, int centerY, int radius, Color color);
void ImageDrawCircleLinesV(Image* dst, Vector2 center, int radius, Color color);
void ImageDrawCircleGradient(Image* dst, Vector2 center, float radius, Color inner, Color outer);
void ImageDrawImage(Image* dst, Image src, int posX, int posY, Color tint);
void ImageDrawImageEx(Image* dst, Image src, Vector2 position, float rotation, float scale, Color tint);
void ImageDrawImageRec(Image* dst, Image src, Rectangle srcRec, Vector2 position, Color tint);
void ImageDrawImagePro(Image* dst, Image src, Rectangle srcRec, Rectangle dstRec, Vector2 origin, float rotation, Color tint);
void ImageDrawText(Image* dst, const char* text, int posX, int posY, int fontSize, Color color);
void ImageDrawTextEx(Image* dst, Font font, const char* text, Vector2 position, float fontSize, float spacing, Color tint);
void ImageDrawTextPro(Image* dst, Font font, const char* text, Vector2 position, Vector2 origin, float rotation, float fontSize, float spacing, Color tint);
Texture LoadTexture(const char* fileName);
Texture LoadTextureFromImage(Image image);
Texture LoadTextureCubemap(Image image, int layout);
RenderTexture LoadRenderTexture(int width, int height);
RenderTexture LoadRenderTextureEx(int width, int height, int format);
bool IsTextureValid(Texture texture);
void UnloadTexture(Texture texture);
bool IsRenderTextureValid(RenderTexture target);
void UnloadRenderTexture(RenderTexture target);
void UpdateTexture(Texture texture, const void* pixels);
void UpdateTextureRec(Texture texture, Rectangle rec, const void* pixels);
void GenTextureMipmaps(Texture* texture);
void SetTextureFilter(Texture texture, int filter);
void SetTextureWrap(Texture texture, int wrap);
void DrawTexture(Texture texture, int posX, int posY, Color tint);
void DrawTextureV(Texture texture, Vector2 position, Color tint);
void DrawTextureEx(Texture texture, Vector2 position, float rotation, float scale, Color tint);
void DrawTextureRec(Texture texture, Rectangle rec, Vector2 position, Color tint);
void DrawTexturePro(Texture texture, Rectangle srcrec, Rectangle dstrec, Vector2 origin, float rotation, Color tint);
void DrawTextureNPatch(Texture texture, NPatchInfo nPatchInfo, Rectangle dstrec, Vector2 origin, float rotation, Color tint);
bool ColorIsEqual(Color col1, Color col2);
Color Fade(Color color, float alpha);
int ColorToInt(Color color);
Vector4 ColorNormalize(Color color);
Color ColorFromNormalized(Vector4 normalized);
Vector3 ColorToHSV(Color color);
Color ColorFromHSV(float hue, float saturation, float value);
Color ColorTint(Color color, Color tint);
Color ColorBrightness(Color color, float factor);
Color ColorContrast(Color color, float contrast);
Color ColorAlpha(Color color, float alpha);
Color ColorAlphaBlend(Color dst, Color src, Color tint);
Color ColorLerp(Color color1, Color color2, float factor);
Color GetColor(unsigned int hexValue);
Color GetPixelColor(const void* srcPtr, int format);
void SetPixelColor(void* dstPtr, Color color, int format);
int GetPixelDataSize(int width, int height, int format);
Font GetFontDefault(void);
Font LoadFont(const char* fileName);
Font LoadFontEx(const char* fileName, int fontSize, const int* codepoints, int codepointCount);
Font LoadFontFromImage(Image image, Color key, int firstChar);
Font LoadFontFromMemory(const char* fileType, const unsigned char* fileData, int dataSize, int fontSize, const int* codepoints, int codepointCount);
bool IsFontValid(Font font);
GlyphInfo* LoadFontData(const unsigned char* fileData, int dataSize, int fontSize, const int* codepoints, int codepointCount, int type, int* glyphCount);
Image GenImageFontAtlas(const GlyphInfo* glyphs, Rectangle** glyphRecs, int glyphCount, int fontSize, int padding, int packMethod);
void UnloadFontData(GlyphInfo* glyphs, int glyphCount);
void UnloadFont(Font font);
bool ExportFontAsCode(Font font, const char* fileName);
void DrawFPS(int posX, int posY);
void DrawText(const char* text, int posX, int posY, int fontSize, Color color);
void DrawTextEx(Font font, const char* text, Vector2 position, float fontSize, float spacing, Color tint);
void DrawTextPro(Font font, const char* text, Vector2 position, Vector2 origin, float rotation, float fontSize, float spacing, Color tint);
void DrawTextCodepoint(Font font, int codepoint, Vector2 position, float fontSize, Color tint);
void DrawTextCodepoints(Font font, const int* codepoints, int codepointCount, Vector2 position, float fontSize, float spacing, Color tint);
void SetTextLineSpacing(int spacing);
int MeasureText(const char* text, int fontSize);
Vector2 MeasureTextEx(Font font, const char* text, float fontSize, float spacing);
Vector2 MeasureTextCodepoints(Font font, const int* codepoints, int length, float fontSize, float spacing);
int GetGlyphIndex(Font font, int codepoint);
GlyphInfo GetGlyphInfo(Font font, int codepoint);
Rectangle GetGlyphAtlasRec(Font font, int codepoint);
char* LoadUTF8(const int* codepoints, int length);
void UnloadUTF8(char* text);
int* LoadCodepoints(const char* text, int* count);
void UnloadCodepoints(int* codepoints);
int GetCodepointCount(const char* text);
int GetCodepoint(const char* text, int* codepointSize);
int GetCodepointNext(const char* text, int* codepointSize);
int GetCodepointPrevious(const char* text, int* codepointSize);
const char* CodepointToUTF8(int codepoint, int* utf8Size);
char** LoadTextLines(const char* text, int* count);
void UnloadTextLines(char** text, int lineCount);
int TextCopy(char* dst, const char* src);
bool TextIsEqual(const char* text1, const char* text2);
unsigned int TextLength(const char* text);
const char* TextFormat(const char* text, ...);
const char* TextSubtext(const char* text, int position, int length);
const char* TextRemoveSpaces(const char* text);
char* GetTextBetween(const char* text, const char* begin, const char* end);
char* TextReplace(const char* text, const char* search, const char* replacement);
char* TextReplaceAlloc(const char* text, const char* search, const char* replacement);
char* TextReplaceBetween(const char* text, const char* begin, const char* end, const char* replacement);
char* TextReplaceBetweenAlloc(const char* text, const char* begin, const char* end, const char* replacement);
char* TextInsert(const char* text, const char* insert, int position);
char* TextInsertAlloc(const char* text, const char* insert, int position);
char* TextJoin(char** textList, int count, const char* delimiter);
char** TextSplit(const char* text, char delimiter, int* count);
void TextAppend(char* text, const char* append, int* position);
int TextFindIndex(const char* text, const char* search);
char* TextToUpper(const char* text);
char* TextToLower(const char* text);
char* TextToPascal(const char* text);
char* TextToSnake(const char* text);
char* TextToCamel(const char* text);
int TextToInteger(const char* text);
float TextToFloat(const char* text);
void DrawLine3D(Vector3 startPos, Vector3 endPos, Color color);
void DrawPoint3D(Vector3 position, Color color);
void DrawCircle3D(Vector3 center, float radius, Vector3 rotationAxis, float rotationAngle, Color color);
void DrawTriangle3D(Vector3 v1, Vector3 v2, Vector3 v3, Color color);
void DrawTriangleStrip3D(const Vector3* points, int pointCount, Color color);
void DrawCube(Vector3 position, float width, float height, float length, Color color);
void DrawCubeV(Vector3 position, Vector3 size, Color color);
void DrawCubeWires(Vector3 position, float width, float height, float length, Color color);
void DrawCubeWiresV(Vector3 position, Vector3 size, Color color);
void DrawSphere(Vector3 centerPos, float radius, Color color);
void DrawSphereEx(Vector3 centerPos, float radius, int rings, int slices, Color color);
void DrawSphereWires(Vector3 centerPos, float radius, int rings, int slices, Color color);
void DrawCylinder(Vector3 position, float radiusTop, float radiusBottom, float height, int sides, Color color);
void DrawCylinderEx(Vector3 startPos, Vector3 endPos, float startRadius, float endRadius, int sides, Color color);
void DrawCylinderWires(Vector3 position, float radiusTop, float radiusBottom, float height, int sides, Color color);
void DrawCylinderWiresEx(Vector3 startPos, Vector3 endPos, float startRadius, float endRadius, int sides, Color color);
void DrawCapsule(Vector3 startPos, Vector3 endPos, float radius, int rings, int slices, Color color);
void DrawCapsuleWires(Vector3 startPos, Vector3 endPos, float radius, int rings, int slices, Color color);
void DrawPlane(Vector3 centerPos, Vector2 size, Color color);
void DrawRay(Ray ray, Color color);
void DrawGrid(int slices, float spacing);
Model LoadModel(const char* fileName);
Model LoadModelFromMesh(Mesh mesh);
bool IsModelValid(Model model);
void UnloadModel(Model model);
BoundingBox GetModelBoundingBox(Model model);
void DrawModel(Model model, Vector3 position, float scale, Color tint);
void DrawModelEx(Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint);
void DrawModelWires(Model model, Vector3 position, float scale, Color tint);
void DrawModelWiresEx(Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint);
void DrawBoundingBox(BoundingBox box, Color color);
void DrawBillboard(Camera3D camera, Texture texture, Vector3 position, float scale, Color tint);
void DrawBillboardRec(Camera3D camera, Texture texture, Rectangle rec, Vector3 position, Vector2 size, Color tint);
void DrawBillboardPro(Camera3D camera, Texture texture, Rectangle rec, Vector3 position, Vector3 up, Vector2 size, Vector2 origin, float rotation, Color tint);
void UploadMesh(Mesh* mesh, bool dynamic);
void UpdateMeshBuffer(Mesh mesh, int index, const void* data, int dataSize, int offset);
void UnloadMesh(Mesh mesh);
void DrawMesh(Mesh mesh, Material material, Matrix transform);
void DrawMeshInstanced(Mesh mesh, Material material, const Matrix* transforms, int instances);
BoundingBox GetMeshBoundingBox(Mesh mesh);
void GenMeshTangents(Mesh* mesh);
bool ExportMesh(Mesh mesh, const char* fileName);
bool ExportMeshAsCode(Mesh mesh, const char* fileName);
Mesh GenMeshPoly(int sides, float radius);
Mesh GenMeshPlane(float width, float length, int resX, int resZ);
Mesh GenMeshCube(float width, float height, float length);
Mesh GenMeshSphere(float radius, int rings, int slices);
Mesh GenMeshHemiSphere(float radius, int rings, int slices);
Mesh GenMeshCylinder(float radius, float height, int slices);
Mesh GenMeshCone(float radius, float height, int slices);
Mesh GenMeshTorus(float radius, float size, int radSeg, int sides);
Mesh GenMeshKnot(float radius, float size, int radSeg, int sides);
Mesh GenMeshHeightmap(Image heightmap, Vector3 size);
Mesh GenMeshCubicmap(Image cubicmap, Vector3 cubeSize);
Material* LoadMaterials(const char* fileName, int* materialCount);
Material LoadMaterialDefault(void);
bool IsMaterialValid(Material material);
void UnloadMaterial(Material material);
void SetMaterialTexture(Material* material, int mapType, Texture texture);
void SetModelMeshMaterial(Model* model, int meshId, int materialId);
ModelAnimation* LoadModelAnimations(const char* fileName, int* animCount);
void UpdateModelAnimation(Model model, ModelAnimation anim, float frame);
void UpdateModelAnimationEx(Model model, ModelAnimation animA, float frameA, ModelAnimation animB, float frameB, float blend);
void UnloadModelAnimations(ModelAnimation* animations, int animCount);
bool IsModelAnimationValid(Model model, ModelAnimation anim);
bool CheckCollisionSpheres(Vector3 center1, float radius1, Vector3 center2, float radius2);
bool CheckCollisionBoxes(BoundingBox box1, BoundingBox box2);
bool CheckCollisionBoxSphere(BoundingBox box, Vector3 center, float radius);
RayCollision GetRayCollisionSphere(Ray ray, Vector3 center, float radius);
RayCollision GetRayCollisionBox(Ray ray, BoundingBox box);
RayCollision GetRayCollisionMesh(Ray ray, Mesh mesh, Matrix transform);
RayCollision GetRayCollisionTriangle(Ray ray, Vector3 p1, Vector3 p2, Vector3 p3);
RayCollision GetRayCollisionQuad(Ray ray, Vector3 p1, Vector3 p2, Vector3 p3, Vector3 p4);
void InitAudioDevice(void);
void CloseAudioDevice(void);
bool IsAudioDeviceReady(void);
void SetMasterVolume(float volume);
float GetMasterVolume(void);
Wave LoadWave(const char* fileName);
Wave LoadWaveFromMemory(const char* fileType, const unsigned char* fileData, int dataSize);
bool IsWaveValid(Wave wave);
Sound LoadSound(const char* fileName);
Sound LoadSoundFromWave(Wave wave);
Sound LoadSoundAlias(Sound source);
bool IsSoundValid(Sound sound);
void UpdateSound(Sound sound, const void* data, int frameCount);
void UnloadWave(Wave wave);
void UnloadSound(Sound sound);
void UnloadSoundAlias(Sound alias);
bool ExportWave(Wave wave, const char* fileName);
bool ExportWaveAsCode(Wave wave, const char* fileName);
void PlaySound(Sound sound);
void StopSound(Sound sound);
void PauseSound(Sound sound);
void ResumeSound(Sound sound);
bool IsSoundPlaying(Sound sound);
void SetSoundVolume(Sound sound, float volume);
void SetSoundPitch(Sound sound, float pitch);
void SetSoundPan(Sound sound, float pan);
Wave WaveCopy(Wave wave);
void WaveCrop(Wave* wave, int initFrame, int finalFrame);
void WaveFormat(Wave* wave, int sampleRate, int sampleSize, int channels);
float* LoadWaveSamples(Wave wave);
void UnloadWaveSamples(float* samples);
Music LoadMusicStream(const char* fileName);
Music LoadMusicStreamFromMemory(const char* fileType, const unsigned char* data, int dataSize);
bool IsMusicValid(Music music);
void UnloadMusicStream(Music music);
void PlayMusicStream(Music music);
bool IsMusicStreamPlaying(Music music);
void UpdateMusicStream(Music music);
void StopMusicStream(Music music);
void PauseMusicStream(Music music);
void ResumeMusicStream(Music music);
void SeekMusicStream(Music music, float position);
void SetMusicVolume(Music music, float volume);
void SetMusicPitch(Music music, float pitch);
void SetMusicPan(Music music, float pan);
float GetMusicTimeLength(Music music);
float GetMusicTimePlayed(Music music);
AudioStream LoadAudioStream(unsigned int sampleRate, unsigned int sampleSize, unsigned int channels);
bool IsAudioStreamValid(AudioStream stream);
void UnloadAudioStream(AudioStream stream);
void UpdateAudioStream(AudioStream stream, const void* data, int frameCount);
bool IsAudioStreamProcessed(AudioStream stream);
void PlayAudioStream(AudioStream stream);
void PauseAudioStream(AudioStream stream);
void ResumeAudioStream(AudioStream stream);
bool IsAudioStreamPlaying(AudioStream stream);
void StopAudioStream(AudioStream stream);
void SetAudioStreamVolume(AudioStream stream, float volume);
void SetAudioStreamPitch(AudioStream stream, float pitch);
void SetAudioStreamPan(AudioStream stream, float pan);
void SetAudioStreamBufferSizeDefault(int size);
void SetAudioStreamCallback(AudioStream stream, AudioCallback callback);
void AttachAudioStreamProcessor(AudioStream stream, AudioCallback processor);
void DetachAudioStreamProcessor(AudioStream stream, AudioCallback processor);
void AttachAudioMixedProcessor(AudioCallback processor);
void DetachAudioMixedProcessor(AudioCallback processor);
```

Enums públicos definidos no binding Raylib:

```c
typedef enum {
    FLAG_VSYNC_HINT = 64, /* Set to try enabling V-Sync on GPU */
    FLAG_FULLSCREEN_MODE = 2, /* Set to run program in fullscreen */
    FLAG_WINDOW_RESIZABLE = 4, /* Set to allow resizable window */
    FLAG_WINDOW_UNDECORATED = 8, /* Set to disable window decoration (frame and buttons) */
    FLAG_WINDOW_HIDDEN = 128, /* Set to hide window */
    FLAG_WINDOW_MINIMIZED = 512, /* Set to minimize window (iconify) */
    FLAG_WINDOW_MAXIMIZED = 1024, /* Set to maximize window (expanded to monitor) */
    FLAG_WINDOW_UNFOCUSED = 2048, /* Set to window non focused */
    FLAG_WINDOW_TOPMOST = 4096, /* Set to window always on top */
    FLAG_WINDOW_ALWAYS_RUN = 256, /* Set to allow windows running while minimized */
    FLAG_WINDOW_TRANSPARENT = 16, /* Set to allow transparent framebuffer */
    FLAG_WINDOW_HIGHDPI = 8192, /* Set to support HighDPI */
    FLAG_WINDOW_MOUSE_PASSTHROUGH = 16384, /* Set to support mouse passthrough, only supported when FLAG_WINDOW_UNDECORATED */
    FLAG_BORDERLESS_WINDOWED_MODE = 32768, /* Set to run program in borderless windowed mode */
    FLAG_MSAA_4X_HINT = 32, /* Set to try enabling MSAA 4X */
    FLAG_INTERLACED_HINT = 65536 /* Set to try enabling interlaced video format (for V3D) */
} ConfigFlags;

typedef enum {
    LOG_ALL = 0, /* Display all logs */
    LOG_TRACE = 1, /* Trace logging, intended for internal use only */
    LOG_DEBUG = 2, /* Debug logging, used for internal debugging, it should be disabled on release builds */
    LOG_INFO = 3, /* Info logging, used for program execution info */
    LOG_WARNING = 4, /* Warning logging, used on recoverable failures */
    LOG_ERROR = 5, /* Error logging, used on unrecoverable failures */
    LOG_FATAL = 6, /* Fatal logging, used to abort program: exit(EXIT_FAILURE) */
    LOG_NONE = 7 /* Disable logging */
} TraceLogLevel;

typedef enum {
    KEY_NULL = 0, /* Key: NULL, used for no key pressed */
    KEY_APOSTROPHE = 39, /* Key: ' */
    KEY_COMMA = 44, /* Key: , */
    KEY_MINUS = 45, /* Key: - */
    KEY_PERIOD = 46, /* Key: . */
    KEY_SLASH = 47, /* Key: / */
    KEY_ZERO = 48, /* Key: 0 */
    KEY_ONE = 49, /* Key: 1 */
    KEY_TWO = 50, /* Key: 2 */
    KEY_THREE = 51, /* Key: 3 */
    KEY_FOUR = 52, /* Key: 4 */
    KEY_FIVE = 53, /* Key: 5 */
    KEY_SIX = 54, /* Key: 6 */
    KEY_SEVEN = 55, /* Key: 7 */
    KEY_EIGHT = 56, /* Key: 8 */
    KEY_NINE = 57, /* Key: 9 */
    KEY_SEMICOLON = 59, /* Key: ; */
    KEY_EQUAL = 61, /* Key: = */
    KEY_A = 65, /* Key: A | a */
    KEY_B = 66, /* Key: B | b */
    KEY_C = 67, /* Key: C | c */
    KEY_D = 68, /* Key: D | d */
    KEY_E = 69, /* Key: E | e */
    KEY_F = 70, /* Key: F | f */
    KEY_G = 71, /* Key: G | g */
    KEY_H = 72, /* Key: H | h */
    KEY_I = 73, /* Key: I | i */
    KEY_J = 74, /* Key: J | j */
    KEY_K = 75, /* Key: K | k */
    KEY_L = 76, /* Key: L | l */
    KEY_M = 77, /* Key: M | m */
    KEY_N = 78, /* Key: N | n */
    KEY_O = 79, /* Key: O | o */
    KEY_P = 80, /* Key: P | p */
    KEY_Q = 81, /* Key: Q | q */
    KEY_R = 82, /* Key: R | r */
    KEY_S = 83, /* Key: S | s */
    KEY_T = 84, /* Key: T | t */
    KEY_U = 85, /* Key: U | u */
    KEY_V = 86, /* Key: V | v */
    KEY_W = 87, /* Key: W | w */
    KEY_X = 88, /* Key: X | x */
    KEY_Y = 89, /* Key: Y | y */
    KEY_Z = 90, /* Key: Z | z */
    KEY_LEFT_BRACKET = 91, /* Key: [ */
    KEY_BACKSLASH = 92, /* Key: '\' */
    KEY_RIGHT_BRACKET = 93, /* Key: ] */
    KEY_GRAVE = 96, /* Key: ` */
    KEY_SPACE = 32, /* Key: Space */
    KEY_ESCAPE = 256, /* Key: Esc */
    KEY_ENTER = 257, /* Key: Enter */
    KEY_TAB = 258, /* Key: Tab */
    KEY_BACKSPACE = 259, /* Key: Backspace */
    KEY_INSERT = 260, /* Key: Ins */
    KEY_DELETE = 261, /* Key: Del */
    KEY_RIGHT = 262, /* Key: Cursor right */
    KEY_LEFT = 263, /* Key: Cursor left */
    KEY_DOWN = 264, /* Key: Cursor down */
    KEY_UP = 265, /* Key: Cursor up */
    KEY_PAGE_UP = 266, /* Key: Page up */
    KEY_PAGE_DOWN = 267, /* Key: Page down */
    KEY_HOME = 268, /* Key: Home */
    KEY_END = 269, /* Key: End */
    KEY_CAPS_LOCK = 280, /* Key: Caps lock */
    KEY_SCROLL_LOCK = 281, /* Key: Scroll down */
    KEY_NUM_LOCK = 282, /* Key: Num lock */
    KEY_PRINT_SCREEN = 283, /* Key: Print screen */
    KEY_PAUSE = 284, /* Key: Pause */
    KEY_F1 = 290, /* Key: F1 */
    KEY_F2 = 291, /* Key: F2 */
    KEY_F3 = 292, /* Key: F3 */
    KEY_F4 = 293, /* Key: F4 */
    KEY_F5 = 294, /* Key: F5 */
    KEY_F6 = 295, /* Key: F6 */
    KEY_F7 = 296, /* Key: F7 */
    KEY_F8 = 297, /* Key: F8 */
    KEY_F9 = 298, /* Key: F9 */
    KEY_F10 = 299, /* Key: F10 */
    KEY_F11 = 300, /* Key: F11 */
    KEY_F12 = 301, /* Key: F12 */
    KEY_LEFT_SHIFT = 340, /* Key: Shift left */
    KEY_LEFT_CONTROL = 341, /* Key: Control left */
    KEY_LEFT_ALT = 342, /* Key: Alt left */
    KEY_LEFT_SUPER = 343, /* Key: Super left */
    KEY_RIGHT_SHIFT = 344, /* Key: Shift right */
    KEY_RIGHT_CONTROL = 345, /* Key: Control right */
    KEY_RIGHT_ALT = 346, /* Key: Alt right */
    KEY_RIGHT_SUPER = 347, /* Key: Super right */
    KEY_KB_MENU = 348, /* Key: KB menu */
    KEY_KP_0 = 320, /* Key: Keypad 0 */
    KEY_KP_1 = 321, /* Key: Keypad 1 */
    KEY_KP_2 = 322, /* Key: Keypad 2 */
    KEY_KP_3 = 323, /* Key: Keypad 3 */
    KEY_KP_4 = 324, /* Key: Keypad 4 */
    KEY_KP_5 = 325, /* Key: Keypad 5 */
    KEY_KP_6 = 326, /* Key: Keypad 6 */
    KEY_KP_7 = 327, /* Key: Keypad 7 */
    KEY_KP_8 = 328, /* Key: Keypad 8 */
    KEY_KP_9 = 329, /* Key: Keypad 9 */
    KEY_KP_DECIMAL = 330, /* Key: Keypad . */
    KEY_KP_DIVIDE = 331, /* Key: Keypad / */
    KEY_KP_MULTIPLY = 332, /* Key: Keypad * */
    KEY_KP_SUBTRACT = 333, /* Key: Keypad - */
    KEY_KP_ADD = 334, /* Key: Keypad + */
    KEY_KP_ENTER = 335, /* Key: Keypad Enter */
    KEY_KP_EQUAL = 336, /* Key: Keypad = */
    KEY_BACK = 4, /* Key: Android back button */
    KEY_MENU = 5, /* Key: Android menu button */
    KEY_VOLUME_UP = 24, /* Key: Android volume up button */
    KEY_VOLUME_DOWN = 25 /* Key: Android volume down button */
} KeyboardKey;

typedef enum {
    MOUSE_BUTTON_LEFT = 0, /* Mouse button left */
    MOUSE_BUTTON_RIGHT = 1, /* Mouse button right */
    MOUSE_BUTTON_MIDDLE = 2, /* Mouse button middle (pressed wheel) */
    MOUSE_BUTTON_SIDE = 3, /* Mouse button side (advanced mouse device) */
    MOUSE_BUTTON_EXTRA = 4, /* Mouse button extra (advanced mouse device) */
    MOUSE_BUTTON_FORWARD = 5, /* Mouse button forward (advanced mouse device) */
    MOUSE_BUTTON_BACK = 6 /* Mouse button back (advanced mouse device) */
} MouseButton;

typedef enum {
    MOUSE_CURSOR_DEFAULT = 0, /* Default pointer shape */
    MOUSE_CURSOR_ARROW = 1, /* Arrow shape */
    MOUSE_CURSOR_IBEAM = 2, /* Text writing cursor shape */
    MOUSE_CURSOR_CROSSHAIR = 3, /* Cross shape */
    MOUSE_CURSOR_POINTING_HAND = 4, /* Pointing hand cursor */
    MOUSE_CURSOR_RESIZE_EW = 5, /* Horizontal resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_NS = 6, /* Vertical resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_NWSE = 7, /* Top-left to bottom-right diagonal resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_NESW = 8, /* The top-right to bottom-left diagonal resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_ALL = 9, /* The omnidirectional resize/move cursor shape */
    MOUSE_CURSOR_NOT_ALLOWED = 10 /* The operation-not-allowed shape */
} MouseCursor;

typedef enum {
    GAMEPAD_BUTTON_UNKNOWN = 0, /* Unknown button, for error checking */
    GAMEPAD_BUTTON_LEFT_FACE_UP = 1, /* Gamepad left DPAD up button */
    GAMEPAD_BUTTON_LEFT_FACE_RIGHT = 2, /* Gamepad left DPAD right button */
    GAMEPAD_BUTTON_LEFT_FACE_DOWN = 3, /* Gamepad left DPAD down button */
    GAMEPAD_BUTTON_LEFT_FACE_LEFT = 4, /* Gamepad left DPAD left button */
    GAMEPAD_BUTTON_RIGHT_FACE_UP = 5, /* Gamepad right button up (i.e. PS3: Triangle, Xbox: Y) */
    GAMEPAD_BUTTON_RIGHT_FACE_RIGHT = 6, /* Gamepad right button right (i.e. PS3: Circle, Xbox: B) */
    GAMEPAD_BUTTON_RIGHT_FACE_DOWN = 7, /* Gamepad right button down (i.e. PS3: Cross, Xbox: A) */
    GAMEPAD_BUTTON_RIGHT_FACE_LEFT = 8, /* Gamepad right button left (i.e. PS3: Square, Xbox: X) */
    GAMEPAD_BUTTON_LEFT_TRIGGER_1 = 9, /* Gamepad top/back trigger left (first), it could be a trailing button */
    GAMEPAD_BUTTON_LEFT_TRIGGER_2 = 10, /* Gamepad top/back trigger left (second), it could be a trailing button */
    GAMEPAD_BUTTON_RIGHT_TRIGGER_1 = 11, /* Gamepad top/back trigger right (first), it could be a trailing button */
    GAMEPAD_BUTTON_RIGHT_TRIGGER_2 = 12, /* Gamepad top/back trigger right (second), it could be a trailing button */
    GAMEPAD_BUTTON_MIDDLE_LEFT = 13, /* Gamepad center buttons, left one (i.e. PS3: Select) */
    GAMEPAD_BUTTON_MIDDLE = 14, /* Gamepad center buttons, middle one (i.e. PS3: PS, Xbox: XBOX) */
    GAMEPAD_BUTTON_MIDDLE_RIGHT = 15, /* Gamepad center buttons, right one (i.e. PS3: Start) */
    GAMEPAD_BUTTON_LEFT_THUMB = 16, /* Gamepad joystick pressed button left */
    GAMEPAD_BUTTON_RIGHT_THUMB = 17 /* Gamepad joystick pressed button right */
} GamepadButton;

typedef enum {
    GAMEPAD_AXIS_LEFT_X = 0, /* Gamepad left stick X axis */
    GAMEPAD_AXIS_LEFT_Y = 1, /* Gamepad left stick Y axis */
    GAMEPAD_AXIS_RIGHT_X = 2, /* Gamepad right stick X axis */
    GAMEPAD_AXIS_RIGHT_Y = 3, /* Gamepad right stick Y axis */
    GAMEPAD_AXIS_LEFT_TRIGGER = 4, /* Gamepad back trigger left, pressure level: [1..-1] */
    GAMEPAD_AXIS_RIGHT_TRIGGER = 5 /* Gamepad back trigger right, pressure level: [1..-1] */
} GamepadAxis;

typedef enum {
    MATERIAL_MAP_ALBEDO = 0, /* Albedo material (same as: MATERIAL_MAP_DIFFUSE) */
    MATERIAL_MAP_METALNESS = 1, /* Metalness material (same as: MATERIAL_MAP_SPECULAR) */
    MATERIAL_MAP_NORMAL = 2, /* Normal material */
    MATERIAL_MAP_ROUGHNESS = 3, /* Roughness material */
    MATERIAL_MAP_OCCLUSION = 4, /* Ambient occlusion material */
    MATERIAL_MAP_EMISSION = 5, /* Emission material */
    MATERIAL_MAP_HEIGHT = 6, /* Heightmap material */
    MATERIAL_MAP_CUBEMAP = 7, /* Cubemap material (NOTE: Uses GL_TEXTURE_CUBE_MAP) */
    MATERIAL_MAP_IRRADIANCE = 8, /* Irradiance material (NOTE: Uses GL_TEXTURE_CUBE_MAP) */
    MATERIAL_MAP_PREFILTER = 9, /* Prefilter material (NOTE: Uses GL_TEXTURE_CUBE_MAP) */
    MATERIAL_MAP_BRDF = 10 /* Brdf material */
} MaterialMapIndex;

typedef enum {
    SHADER_LOC_VERTEX_POSITION = 0, /* Shader location: vertex attribute: position */
    SHADER_LOC_VERTEX_TEXCOORD01 = 1, /* Shader location: vertex attribute: texcoord01 */
    SHADER_LOC_VERTEX_TEXCOORD02 = 2, /* Shader location: vertex attribute: texcoord02 */
    SHADER_LOC_VERTEX_NORMAL = 3, /* Shader location: vertex attribute: normal */
    SHADER_LOC_VERTEX_TANGENT = 4, /* Shader location: vertex attribute: tangent */
    SHADER_LOC_VERTEX_COLOR = 5, /* Shader location: vertex attribute: color */
    SHADER_LOC_MATRIX_MVP = 6, /* Shader location: matrix uniform: model-view-projection */
    SHADER_LOC_MATRIX_VIEW = 7, /* Shader location: matrix uniform: view (camera transform) */
    SHADER_LOC_MATRIX_PROJECTION = 8, /* Shader location: matrix uniform: projection */
    SHADER_LOC_MATRIX_MODEL = 9, /* Shader location: matrix uniform: model (transform) */
    SHADER_LOC_MATRIX_NORMAL = 10, /* Shader location: matrix uniform: normal */
    SHADER_LOC_VECTOR_VIEW = 11, /* Shader location: vector uniform: view */
    SHADER_LOC_COLOR_DIFFUSE = 12, /* Shader location: vector uniform: diffuse color */
    SHADER_LOC_COLOR_SPECULAR = 13, /* Shader location: vector uniform: specular color */
    SHADER_LOC_COLOR_AMBIENT = 14, /* Shader location: vector uniform: ambient color */
    SHADER_LOC_MAP_ALBEDO = 15, /* Shader location: sampler2d texture: albedo (same as: SHADER_LOC_MAP_DIFFUSE) */
    SHADER_LOC_MAP_METALNESS = 16, /* Shader location: sampler2d texture: metalness (same as: SHADER_LOC_MAP_SPECULAR) */
    SHADER_LOC_MAP_NORMAL = 17, /* Shader location: sampler2d texture: normal */
    SHADER_LOC_MAP_ROUGHNESS = 18, /* Shader location: sampler2d texture: roughness */
    SHADER_LOC_MAP_OCCLUSION = 19, /* Shader location: sampler2d texture: occlusion */
    SHADER_LOC_MAP_EMISSION = 20, /* Shader location: sampler2d texture: emission */
    SHADER_LOC_MAP_HEIGHT = 21, /* Shader location: sampler2d texture: heightmap */
    SHADER_LOC_MAP_CUBEMAP = 22, /* Shader location: samplerCube texture: cubemap */
    SHADER_LOC_MAP_IRRADIANCE = 23, /* Shader location: samplerCube texture: irradiance */
    SHADER_LOC_MAP_PREFILTER = 24, /* Shader location: samplerCube texture: prefilter */
    SHADER_LOC_MAP_BRDF = 25, /* Shader location: sampler2d texture: brdf */
    SHADER_LOC_VERTEX_BONEIDS = 26, /* Shader location: vertex attribute: bone indices */
    SHADER_LOC_VERTEX_BONEWEIGHTS = 27, /* Shader location: vertex attribute: bone weights */
    SHADER_LOC_MATRIX_BONETRANSFORMS = 28, /* Shader location: matrix attribute: bone transforms (animation) */
    SHADER_LOC_VERTEX_INSTANCETRANSFORM = 29 /* Shader location: vertex attribute: instance transforms */
} ShaderLocationIndex;

typedef enum {
    SHADER_UNIFORM_FLOAT = 0, /* Shader uniform type: float */
    SHADER_UNIFORM_VEC2 = 1, /* Shader uniform type: vec2 (2 float) */
    SHADER_UNIFORM_VEC3 = 2, /* Shader uniform type: vec3 (3 float) */
    SHADER_UNIFORM_VEC4 = 3, /* Shader uniform type: vec4 (4 float) */
    SHADER_UNIFORM_INT = 4, /* Shader uniform type: int */
    SHADER_UNIFORM_IVEC2 = 5, /* Shader uniform type: ivec2 (2 int) */
    SHADER_UNIFORM_IVEC3 = 6, /* Shader uniform type: ivec3 (3 int) */
    SHADER_UNIFORM_IVEC4 = 7, /* Shader uniform type: ivec4 (4 int) */
    SHADER_UNIFORM_UINT = 8, /* Shader uniform type: unsigned int */
    SHADER_UNIFORM_UIVEC2 = 9, /* Shader uniform type: uivec2 (2 unsigned int) */
    SHADER_UNIFORM_UIVEC3 = 10, /* Shader uniform type: uivec3 (3 unsigned int) */
    SHADER_UNIFORM_UIVEC4 = 11, /* Shader uniform type: uivec4 (4 unsigned int) */
    SHADER_UNIFORM_SAMPLER2D = 12 /* Shader uniform type: sampler2d */
} ShaderUniformDataType;

typedef enum {
    SHADER_ATTRIB_FLOAT = 0, /* Shader attribute type: float */
    SHADER_ATTRIB_VEC2 = 1, /* Shader attribute type: vec2 (2 float) */
    SHADER_ATTRIB_VEC3 = 2, /* Shader attribute type: vec3 (3 float) */
    SHADER_ATTRIB_VEC4 = 3 /* Shader attribute type: vec4 (4 float) */
} ShaderAttributeDataType;

typedef enum {
    PIXELFORMAT_UNCOMPRESSED_GRAYSCALE = 1, /* 8 bit per pixel (no alpha) */
    PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA = 2, /* 8*2 bpp (2 channels) */
    PIXELFORMAT_UNCOMPRESSED_R5G6B5 = 3, /* 16 bpp */
    PIXELFORMAT_UNCOMPRESSED_R8G8B8 = 4, /* 24 bpp */
    PIXELFORMAT_UNCOMPRESSED_R5G5B5A1 = 5, /* 16 bpp (1 bit alpha) */
    PIXELFORMAT_UNCOMPRESSED_R4G4B4A4 = 6, /* 16 bpp (4 bit alpha) */
    PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 = 7, /* 32 bpp */
    PIXELFORMAT_UNCOMPRESSED_R32 = 8, /* 32 bpp (1 channel - float) */
    PIXELFORMAT_UNCOMPRESSED_R32G32B32 = 9, /* 32*3 bpp (3 channels - float) */
    PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 = 10, /* 32*4 bpp (4 channels - float) */
    PIXELFORMAT_UNCOMPRESSED_R16 = 11, /* 16 bpp (1 channel - half float) */
    PIXELFORMAT_UNCOMPRESSED_R16G16B16 = 12, /* 16*3 bpp (3 channels - half float) */
    PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 = 13, /* 16*4 bpp (4 channels - half float) */
    PIXELFORMAT_COMPRESSED_DXT1_RGB = 14, /* 4 bpp (no alpha) */
    PIXELFORMAT_COMPRESSED_DXT1_RGBA = 15, /* 4 bpp (1 bit alpha) */
    PIXELFORMAT_COMPRESSED_DXT3_RGBA = 16, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_DXT5_RGBA = 17, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_ETC1_RGB = 18, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_ETC2_RGB = 19, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA = 20, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_PVRT_RGB = 21, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_PVRT_RGBA = 22, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA = 23, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA = 24 /* 2 bpp */
} PixelFormat;

typedef enum {
    TEXTURE_FILTER_POINT = 0, /* No filter, pixel approximation */
    TEXTURE_FILTER_BILINEAR = 1, /* Linear filtering */
    TEXTURE_FILTER_TRILINEAR = 2, /* Trilinear filtering (linear with mipmaps) */
    TEXTURE_FILTER_ANISOTROPIC_4X = 3, /* Anisotropic filtering 4x */
    TEXTURE_FILTER_ANISOTROPIC_8X = 4, /* Anisotropic filtering 8x */
    TEXTURE_FILTER_ANISOTROPIC_16X = 5 /* Anisotropic filtering 16x */
} TextureFilter;

typedef enum {
    TEXTURE_WRAP_REPEAT = 0, /* Repeats texture in tiled mode */
    TEXTURE_WRAP_CLAMP = 1, /* Clamps texture to edge pixel in tiled mode */
    TEXTURE_WRAP_MIRROR_REPEAT = 2, /* Mirrors and repeats the texture in tiled mode */
    TEXTURE_WRAP_MIRROR_CLAMP = 3 /* Mirrors and clamps to border the texture in tiled mode */
} TextureWrap;

typedef enum {
    CUBEMAP_LAYOUT_AUTO_DETECT = 0, /* Automatically detect layout type */
    CUBEMAP_LAYOUT_LINE_VERTICAL = 1, /* Layout is defined by a vertical line with faces */
    CUBEMAP_LAYOUT_LINE_HORIZONTAL = 2, /* Layout is defined by a horizontal line with faces */
    CUBEMAP_LAYOUT_CROSS_THREE_BY_FOUR = 3, /* Layout is defined by a 3x4 cross with cubemap faces */
    CUBEMAP_LAYOUT_CROSS_FOUR_BY_THREE = 4, /* Layout is defined by a 4x3 cross with cubemap faces */
    CUBEMAP_LAYOUT_PANORAMA = 5 /* Layout is defined by a 2:1 equirectangular panorama image */
} CubemapLayout;

typedef enum {
    FONT_DEFAULT = 0, /* Default font generation, anti-aliased */
    FONT_BITMAP = 1, /* Bitmap font generation, no anti-aliasing */
    FONT_SDF = 2 /* SDF font generation, requires external shader */
} FontType;

typedef enum {
    BLEND_ALPHA = 0, /* Blend textures considering alpha (default) */
    BLEND_ADDITIVE = 1, /* Blend textures adding colors */
    BLEND_MULTIPLIED = 2, /* Blend textures multiplying colors */
    BLEND_ADD_COLORS = 3, /* Blend textures adding colors (alternative) */
    BLEND_SUBTRACT_COLORS = 4, /* Blend textures subtracting colors (alternative) */
    BLEND_ALPHA_PREMULTIPLY = 5, /* Blend premultiplied textures considering alpha */
    BLEND_CUSTOM = 6, /* Blend textures using custom src/dst factors (use rlSetBlendFactors()) */
    BLEND_CUSTOM_SEPARATE = 7 /* Blend textures using custom rgb/alpha separate src/dst factors (use rlSetBlendFactorsSeparate()) */
} BlendMode;

typedef enum {
    GESTURE_NONE = 0, /* No gesture */
    GESTURE_TAP = 1, /* Tap gesture */
    GESTURE_DOUBLETAP = 2, /* Double tap gesture */
    GESTURE_HOLD = 4, /* Hold gesture */
    GESTURE_DRAG = 8, /* Drag gesture */
    GESTURE_SWIPE_RIGHT = 16, /* Swipe right gesture */
    GESTURE_SWIPE_LEFT = 32, /* Swipe left gesture */
    GESTURE_SWIPE_UP = 64, /* Swipe up gesture */
    GESTURE_SWIPE_DOWN = 128, /* Swipe down gesture */
    GESTURE_PINCH_IN = 256, /* Pinch in gesture */
    GESTURE_PINCH_OUT = 512 /* Pinch out gesture */
} Gesture;

typedef enum {
    CAMERA_CUSTOM = 0, /* Camera custom, controlled by user (UpdateCamera() does nothing) */
    CAMERA_FREE = 1, /* Camera free mode */
    CAMERA_ORBITAL = 2, /* Camera orbital, around target, zoom supported */
    CAMERA_FIRST_PERSON = 3, /* Camera first person */
    CAMERA_THIRD_PERSON = 4 /* Camera third person */
} CameraMode;

typedef enum {
    CAMERA_PERSPECTIVE = 0, /* Perspective projection */
    CAMERA_ORTHOGRAPHIC = 1 /* Orthographic projection */
} CameraProjection;

typedef enum {
    NPATCH_NINE_PATCH = 0, /* Npatch layout: 3x3 tiles */
    NPATCH_THREE_PATCH_VERTICAL = 1, /* Npatch layout: 1x3 tiles */
    NPATCH_THREE_PATCH_HORIZONTAL = 2 /* Npatch layout: 3x1 tiles */
} NPatchLayout;
```

### 9.2 Raymath

Módulo `raymath`. O inventário abaixo contém 146 funções públicas.

```c
float Clamp(float value, float min, float max);
float Lerp(float start, float end, float amount);
float Normalize(float value, float start, float end);
float Remap(float value, float inputStart, float inputEnd, float outputStart, float outputEnd);
float Wrap(float value, float min, float max);
int FloatEquals(float x, float y);
Vector2 Vector2Zero(void);
Vector2 Vector2One(void);
Vector2 Vector2Add(Vector2 v1, Vector2 v2);
Vector2 Vector2AddValue(Vector2 v, float add);
Vector2 Vector2Subtract(Vector2 v1, Vector2 v2);
Vector2 Vector2SubtractValue(Vector2 v, float sub);
float Vector2Length(Vector2 v);
float Vector2LengthSqr(Vector2 v);
float Vector2DotProduct(Vector2 v1, Vector2 v2);
float Vector2CrossProduct(Vector2 v1, Vector2 v2);
float Vector2Distance(Vector2 v1, Vector2 v2);
float Vector2DistanceSqr(Vector2 v1, Vector2 v2);
float Vector2Angle(Vector2 v1, Vector2 v2);
float Vector2LineAngle(Vector2 start, Vector2 end);
Vector2 Vector2Scale(Vector2 v, float scale);
Vector2 Vector2Multiply(Vector2 v1, Vector2 v2);
Vector2 Vector2Negate(Vector2 v);
Vector2 Vector2Divide(Vector2 v1, Vector2 v2);
Vector2 Vector2Normalize(Vector2 v);
Vector2 Vector2Transform(Vector2 v, Matrix mat);
Vector2 Vector2Lerp(Vector2 v1, Vector2 v2, float amount);
Vector2 Vector2Reflect(Vector2 v, Vector2 normal);
Vector2 Vector2Min(Vector2 v1, Vector2 v2);
Vector2 Vector2Max(Vector2 v1, Vector2 v2);
Vector2 Vector2Rotate(Vector2 v, float angle);
Vector2 Vector2MoveTowards(Vector2 v, Vector2 target, float maxDistance);
Vector2 Vector2Invert(Vector2 v);
Vector2 Vector2Clamp(Vector2 v, Vector2 min, Vector2 max);
Vector2 Vector2ClampValue(Vector2 v, float min, float max);
int Vector2Equals(Vector2 p, Vector2 q);
Vector2 Vector2Refract(Vector2 v, Vector2 n, float r);
Vector3 Vector3Zero(void);
Vector3 Vector3One(void);
Vector3 Vector3Add(Vector3 v1, Vector3 v2);
Vector3 Vector3AddValue(Vector3 v, float add);
Vector3 Vector3Subtract(Vector3 v1, Vector3 v2);
Vector3 Vector3SubtractValue(Vector3 v, float sub);
Vector3 Vector3Scale(Vector3 v, float scalar);
Vector3 Vector3Multiply(Vector3 v1, Vector3 v2);
Vector3 Vector3CrossProduct(Vector3 v1, Vector3 v2);
Vector3 Vector3Perpendicular(Vector3 v);
float Vector3Length(const Vector3 v);
float Vector3LengthSqr(const Vector3 v);
float Vector3DotProduct(Vector3 v1, Vector3 v2);
float Vector3Distance(Vector3 v1, Vector3 v2);
float Vector3DistanceSqr(Vector3 v1, Vector3 v2);
float Vector3Angle(Vector3 v1, Vector3 v2);
Vector3 Vector3Negate(Vector3 v);
Vector3 Vector3Divide(Vector3 v1, Vector3 v2);
Vector3 Vector3Normalize(Vector3 v);
Vector3 Vector3Project(Vector3 v1, Vector3 v2);
Vector3 Vector3Reject(Vector3 v1, Vector3 v2);
void Vector3OrthoNormalize(Vector3* v1, Vector3* v2);
Vector3 Vector3Transform(Vector3 v, Matrix mat);
Vector3 Vector3RotateByQuaternion(Vector3 v, Vector4 q);
Vector3 Vector3RotateByAxisAngle(Vector3 v, Vector3 axis, float angle);
Vector3 Vector3MoveTowards(Vector3 v, Vector3 target, float maxDistance);
Vector3 Vector3Lerp(Vector3 v1, Vector3 v2, float amount);
Vector3 Vector3CubicHermite(Vector3 v1, Vector3 tangent1, Vector3 v2, Vector3 tangent2, float amount);
Vector3 Vector3Reflect(Vector3 v, Vector3 normal);
Vector3 Vector3Min(Vector3 v1, Vector3 v2);
Vector3 Vector3Max(Vector3 v1, Vector3 v2);
Vector3 Vector3Barycenter(Vector3 p, Vector3 a, Vector3 b, Vector3 c);
Vector3 Vector3Unproject(Vector3 source, Matrix projection, Matrix view);
float3 Vector3ToFloatV(Vector3 v);
Vector3 Vector3Invert(Vector3 v);
Vector3 Vector3Clamp(Vector3 v, Vector3 min, Vector3 max);
Vector3 Vector3ClampValue(Vector3 v, float min, float max);
int Vector3Equals(Vector3 p, Vector3 q);
Vector3 Vector3Refract(Vector3 v, Vector3 n, float r);
Vector4 Vector4Zero(void);
Vector4 Vector4One(void);
Vector4 Vector4Add(Vector4 v1, Vector4 v2);
Vector4 Vector4AddValue(Vector4 v, float add);
Vector4 Vector4Subtract(Vector4 v1, Vector4 v2);
Vector4 Vector4SubtractValue(Vector4 v, float add);
float Vector4Length(Vector4 v);
float Vector4LengthSqr(Vector4 v);
float Vector4DotProduct(Vector4 v1, Vector4 v2);
float Vector4Distance(Vector4 v1, Vector4 v2);
float Vector4DistanceSqr(Vector4 v1, Vector4 v2);
Vector4 Vector4Scale(Vector4 v, float scale);
Vector4 Vector4Multiply(Vector4 v1, Vector4 v2);
Vector4 Vector4Negate(Vector4 v);
Vector4 Vector4Divide(Vector4 v1, Vector4 v2);
Vector4 Vector4Normalize(Vector4 v);
Vector4 Vector4Min(Vector4 v1, Vector4 v2);
Vector4 Vector4Max(Vector4 v1, Vector4 v2);
Vector4 Vector4Lerp(Vector4 v1, Vector4 v2, float amount);
Vector4 Vector4MoveTowards(Vector4 v, Vector4 target, float maxDistance);
Vector4 Vector4Invert(Vector4 v);
int Vector4Equals(Vector4 p, Vector4 q);
float MatrixDeterminant(Matrix mat);
float MatrixTrace(Matrix mat);
Matrix MatrixTranspose(Matrix mat);
Matrix MatrixInvert(Matrix mat);
Matrix MatrixIdentity(void);
Matrix MatrixAdd(Matrix left, Matrix right);
Matrix MatrixSubtract(Matrix left, Matrix right);
Matrix MatrixMultiply(Matrix left, Matrix right);
Matrix MatrixMultiplyValue(Matrix left, float value);
Matrix MatrixTranslate(float x, float y, float z);
Matrix MatrixRotate(Vector3 axis, float angle);
Matrix MatrixRotateX(float angle);
Matrix MatrixRotateY(float angle);
Matrix MatrixRotateZ(float angle);
Matrix MatrixRotateXYZ(Vector3 angle);
Matrix MatrixRotateZYX(Vector3 angle);
Matrix MatrixScale(float x, float y, float z);
Matrix MatrixFrustum(float left, float right, float bottom, float top, float nearPlane, float farPlane);
Matrix MatrixPerspective(float fovY, float aspect, float nearPlane, float farPlane);
Matrix MatrixOrtho(float left, float right, float bottom, float top, float nearPlane, float farPlane);
Matrix MatrixLookAt(Vector3 eye, Vector3 target, Vector3 up);
float16 MatrixToFloatV(Matrix mat);
Vector4 QuaternionAdd(Vector4 q1, Vector4 q2);
Vector4 QuaternionAddValue(Vector4 q, float add);
Vector4 QuaternionSubtract(Vector4 q1, Vector4 q2);
Vector4 QuaternionSubtractValue(Vector4 q, float sub);
Vector4 QuaternionIdentity(void);
float QuaternionLength(Vector4 q);
Vector4 QuaternionNormalize(Vector4 q);
Vector4 QuaternionInvert(Vector4 q);
Vector4 QuaternionMultiply(Vector4 q1, Vector4 q2);
Vector4 QuaternionScale(Vector4 q, float mul);
Vector4 QuaternionDivide(Vector4 q1, Vector4 q2);
Vector4 QuaternionLerp(Vector4 q1, Vector4 q2, float amount);
Vector4 QuaternionNlerp(Vector4 q1, Vector4 q2, float amount);
Vector4 QuaternionSlerp(Vector4 q1, Vector4 q2, float amount);
Vector4 QuaternionCubicHermiteSpline(Vector4 q1, Vector4 outTangent1, Vector4 q2, Vector4 inTangent2, float t);
Vector4 QuaternionFromVector3ToVector3(Vector3 from, Vector3 to);
Vector4 QuaternionFromMatrix(Matrix mat);
Matrix QuaternionToMatrix(Vector4 q);
Vector4 QuaternionFromAxisAngle(Vector3 axis, float angle);
void QuaternionToAxisAngle(Vector4 q, Vector3* outAxis, float* outAngle);
Vector4 QuaternionFromEuler(float pitch, float yaw, float roll);
Vector3 QuaternionToEuler(Vector4 q);
Vector4 QuaternionTransform(Vector4 q, Matrix mat);
int QuaternionEquals(Vector4 p, Vector4 q);
Matrix MatrixCompose(Vector3 translation, Vector4 rotation, Vector3 scale);
void MatrixDecompose(Matrix mat, Vector3* translation, Vector4* rotation, Vector3* scale);
```

### 9.3 RCamera

Módulo `rcamera`. O inventário abaixo contém 12 funções públicas.

```c
Vector3 GetCameraForward(Camera3D* camera);
Vector3 GetCameraUp(Camera3D* camera);
Vector3 GetCameraRight(Camera3D* camera);
void CameraMoveForward(Camera3D* camera, float distance, bool moveInWorldPlane);
void CameraMoveUp(Camera3D* camera, float distance);
void CameraMoveRight(Camera3D* camera, float distance, bool moveInWorldPlane);
void CameraMoveToTarget(Camera3D* camera, float delta);
void CameraYaw(Camera3D* camera, float angle, bool rotateAroundTarget);
void CameraPitch(Camera3D* camera, float angle, bool lockView, bool rotateAroundTarget, bool rotateUp);
void CameraRoll(Camera3D* camera, float angle);
Matrix GetCameraViewMatrix(Camera3D* camera);
Matrix GetCameraProjectionMatrix(Camera3D* camera, float aspect);
```

### 9.4 RLGL

Módulo `rlgl`. O inventário abaixo contém 164 funções públicas. É uma API de baixo nível; chamadas incorretas podem invalidar o estado gráfico e não são necessárias para a maioria dos jogos.

```c
void rlMatrixMode(int mode);
void rlPushMatrix(void);
void rlPopMatrix(void);
void rlLoadIdentity(void);
void rlTranslatef(float x, float y, float z);
void rlRotatef(float angle, float x, float y, float z);
void rlScalef(float x, float y, float z);
void rlMultMatrixf(const float* matf);
void rlFrustum(float left, float right, float bottom, float top, float znear, float zfar);
void rlOrtho(float left, float right, float bottom, float top, float znear, float zfar);
void rlViewport(int x, int y, int width, int height);
void rlSetClipPlanes(float nearPlane, float farPlane);
float rlGetCullDistanceNear(void);
float rlGetCullDistanceFar(void);
void rlBegin(int mode);
void rlEnd(void);
void rlVertex2i(int x, int y);
void rlVertex2f(float x, float y);
void rlVertex3f(float x, float y, float z);
void rlTexCoord2f(float x, float y);
void rlNormal3f(float x, float y, float z);
void rlColor4ub(unsigned char r, unsigned char g, unsigned char b, unsigned char a);
void rlColor3f(float x, float y, float z);
void rlColor4f(float x, float y, float z, float w);
bool rlEnableVertexArray(unsigned int vaoId);
void rlDisableVertexArray(void);
void rlEnableVertexBuffer(unsigned int id);
void rlDisableVertexBuffer(void);
void rlEnableVertexBufferElement(unsigned int id);
void rlDisableVertexBufferElement(void);
void rlEnableVertexAttribute(unsigned int index);
void rlDisableVertexAttribute(unsigned int index);
void rlEnableStatePointer(int vertexAttribType, void* buffer);
void rlDisableStatePointer(int vertexAttribType);
void rlActiveTextureSlot(int slot);
void rlEnableTexture(unsigned int id);
void rlDisableTexture(void);
void rlEnableTextureCubemap(unsigned int id);
void rlDisableTextureCubemap(void);
void rlTextureParameters(unsigned int id, int param, int value);
void rlCubemapParameters(unsigned int id, int param, int value);
void rlEnableShader(unsigned int id);
void rlDisableShader(void);
void rlEnableFramebuffer(unsigned int id);
void rlDisableFramebuffer(void);
unsigned int rlGetActiveFramebuffer(void);
void rlActiveDrawBuffers(int count);
void rlBlitFramebuffer(int srcX, int srcY, int srcWidth, int srcHeight, int dstX, int dstY, int dstWidth, int dstHeight, int bufferMask);
void rlBindFramebuffer(unsigned int target, unsigned int framebuffer);
void rlEnableColorBlend(void);
void rlDisableColorBlend(void);
void rlEnableDepthTest(void);
void rlDisableDepthTest(void);
void rlEnableDepthMask(void);
void rlDisableDepthMask(void);
void rlEnableBackfaceCulling(void);
void rlDisableBackfaceCulling(void);
void rlColorMask(bool r, bool g, bool b, bool a);
void rlSetCullFace(int mode);
void rlEnableScissorTest(void);
void rlDisableScissorTest(void);
void rlScissor(int x, int y, int width, int height);
void rlEnablePointMode(void);
void rlDisablePointMode(void);
void rlSetPointSize(float size);
float rlGetPointSize(void);
void rlEnableWireMode(void);
void rlDisableWireMode(void);
void rlSetLineWidth(float width);
float rlGetLineWidth(void);
void rlEnableSmoothLines(void);
void rlDisableSmoothLines(void);
void rlEnableStereoRender(void);
void rlDisableStereoRender(void);
bool rlIsStereoRenderEnabled(void);
void rlClearColor(unsigned char r, unsigned char g, unsigned char b, unsigned char a);
void rlClearScreenBuffers(void);
void rlCheckErrors(void);
void rlSetBlendMode(int mode);
void rlSetBlendFactors(int glSrcFactor, int glDstFactor, int glEquation);
void rlSetBlendFactorsSeparate(int glSrcRGB, int glDstRGB, int glSrcAlpha, int glDstAlpha, int glEqRGB, int glEqAlpha);
void rlglInit(int width, int height);
void rlglClose(void);
void rlLoadExtensions(void* loader);
void* rlGetProcAddress(const char* procName);
int rlGetVersion(void);
void rlSetFramebufferWidth(int width);
int rlGetFramebufferWidth(void);
void rlSetFramebufferHeight(int height);
int rlGetFramebufferHeight(void);
unsigned int rlGetTextureIdDefault(void);
unsigned int rlGetShaderIdDefault(void);
int* rlGetShaderLocsDefault(void);
rlRenderBatch rlLoadRenderBatch(int numBuffers, int bufferElements);
void rlUnloadRenderBatch(rlRenderBatch batch);
void rlDrawRenderBatch(rlRenderBatch* batch);
void rlSetRenderBatchActive(rlRenderBatch* batch);
void rlDrawRenderBatchActive(void);
bool rlCheckRenderBatchLimit(int vCount);
void rlSetTexture(unsigned int id);
unsigned int rlLoadVertexArray(void);
unsigned int rlLoadVertexBuffer(const void* buffer, int size, bool dynamic);
unsigned int rlLoadVertexBufferElement(const void* buffer, int size, bool dynamic);
void rlUpdateVertexBuffer(unsigned int bufferId, const void* data, int dataSize, int offset);
void rlUpdateVertexBufferElements(unsigned int id, const void* data, int dataSize, int offset);
void rlUnloadVertexArray(unsigned int vaoId);
void rlUnloadVertexBuffer(unsigned int vboId);
void rlSetVertexAttribute(unsigned int index, int compSize, int type, bool normalized, int stride, int offset);
void rlSetVertexAttributeDivisor(unsigned int index, int divisor);
void rlSetVertexAttributeDefault(int locIndex, const void* value, int attribType, int count);
void rlDrawVertexArray(int offset, int count);
void rlDrawVertexArrayElements(int offset, int count, const void* buffer);
void rlDrawVertexArrayInstanced(int offset, int count, int instances);
void rlDrawVertexArrayElementsInstanced(int offset, int count, const void* buffer, int instances);
unsigned int rlLoadTexture(const void* data, int width, int height, int format, int mipmapCount);
unsigned int rlLoadTextureDepth(int width, int height, bool useRenderBuffer);
unsigned int rlLoadTextureCubemap(const void* data, int size, int format, int mipmapCount);
void rlUpdateTexture(unsigned int id, int offsetX, int offsetY, int width, int height, int format, const void* data);
void rlGetGlTextureFormats(int format, unsigned int* glInternalFormat, unsigned int* glFormat, unsigned int* glType);
int rlGetPixelDataSize(int width, int height, int format);
const char* rlGetPixelFormatName(unsigned int format);
void rlUnloadTexture(unsigned int id);
void rlGenTextureMipmaps(unsigned int id, int width, int height, int format, int* mipmaps);
void* rlReadTexturePixels(unsigned int id, int width, int height, int format);
unsigned char* rlReadScreenPixels(int width, int height);
unsigned int rlLoadFramebuffer(void);
void rlFramebufferAttach(unsigned int id, unsigned int texId, int attachType, int texType, int mipLevel);
bool rlFramebufferComplete(unsigned int id);
void rlUnloadFramebuffer(unsigned int id);
void rlCopyFramebuffer(int x, int y, int width, int height, int format, void* pixels);
void rlResizeFramebuffer(int width, int height);
unsigned int rlLoadShader(const char* code, int type);
unsigned int rlLoadShaderProgram(const char* vsCode, const char* fsCode);
unsigned int rlLoadShaderProgramEx(unsigned int vsId, unsigned int fsId);
unsigned int rlLoadShaderProgramCompute(unsigned int csId);
void rlUnloadShader(unsigned int id);
void rlUnloadShaderProgram(unsigned int id);
int rlGetLocationUniform(unsigned int id, const char* uniformName);
int rlGetLocationAttrib(unsigned int id, const char* attribName);
void rlSetUniform(int locIndex, const void* value, int uniformType, int count);
void rlSetUniformMatrix(int locIndex, Matrix mat);
void rlSetUniformMatrices(int locIndex, const Matrix* mat, int count);
void rlSetUniformSampler(int locIndex, unsigned int textureId);
void rlSetShader(unsigned int id, int* locs);
void rlComputeShaderDispatch(unsigned int groupX, unsigned int groupY, unsigned int groupZ);
unsigned int rlLoadShaderBuffer(unsigned int size, const void* data, int usageHint);
void rlUnloadShaderBuffer(unsigned int ssboId);
void rlUpdateShaderBuffer(unsigned int id, const void* data, unsigned int dataSize, unsigned int offset);
void rlBindShaderBuffer(unsigned int id, unsigned int index);
void rlReadShaderBuffer(unsigned int id, void* dest, unsigned int count, unsigned int offset);
void rlCopyShaderBuffer(unsigned int destId, unsigned int srcId, unsigned int destOffset, unsigned int srcOffset, unsigned int count);
unsigned int rlGetShaderBufferSize(unsigned int id);
void rlBindImageTexture(unsigned int id, unsigned int index, int format, bool readonly);
Matrix rlGetMatrixModelview(void);
Matrix rlGetMatrixProjection(void);
Matrix rlGetMatrixTransform(void);
Matrix rlGetMatrixProjectionStereo(int eye);
Matrix rlGetMatrixViewOffsetStereo(int eye);
void rlSetMatrixProjection(Matrix proj);
void rlSetMatrixModelview(Matrix view);
void rlSetMatrixProjectionStereo(Matrix right, Matrix left);
void rlSetMatrixViewOffsetStereo(Matrix right, Matrix left);
void rlLoadDrawCube(void);
void rlLoadDrawQuad(void);
```

Enums públicos definidos no binding RLGL:

```c
typedef enum {
    RL_OPENGL_SOFTWARE = 0, /* Software rendering */
    RL_OPENGL_11 = 1, /* OpenGL 1.1 */
    RL_OPENGL_21 = 2, /* OpenGL 2.1 (GLSL 120) */
    RL_OPENGL_33 = 3, /* OpenGL 3.3 (GLSL 330) */
    RL_OPENGL_43 = 4, /* OpenGL 4.3 (using GLSL 330) */
    RL_OPENGL_ES_20 = 5, /* OpenGL ES 2.0 (GLSL 100) */
    RL_OPENGL_ES_30 = 6 /* OpenGL ES 3.0 (GLSL 300 es) */
} rlGlVersion;

typedef enum {
    RL_LOG_ALL = 0, /* Display all logs */
    RL_LOG_TRACE = 1, /* Trace logging, intended for internal use only */
    RL_LOG_DEBUG = 2, /* Debug logging, used for internal debugging, it should be disabled on release builds */
    RL_LOG_INFO = 3, /* Info logging, used for program execution info */
    RL_LOG_WARNING = 4, /* Warning logging, used on recoverable failures */
    RL_LOG_ERROR = 5, /* Error logging, used on unrecoverable failures */
    RL_LOG_FATAL = 6, /* Fatal logging, used to abort program: exit(EXIT_FAILURE) */
    RL_LOG_NONE = 7 /* Disable logging */
} rlTraceLogLevel;

typedef enum {
    RL_PIXELFORMAT_UNCOMPRESSED_GRAYSCALE = 1, /* 8 bit per pixel (no alpha) */
    RL_PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA = 2, /* 8*2 bpp (2 channels) */
    RL_PIXELFORMAT_UNCOMPRESSED_R5G6B5 = 3, /* 16 bpp */
    RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8 = 4, /* 24 bpp */
    RL_PIXELFORMAT_UNCOMPRESSED_R5G5B5A1 = 5, /* 16 bpp (1 bit alpha) */
    RL_PIXELFORMAT_UNCOMPRESSED_R4G4B4A4 = 6, /* 16 bpp (4 bit alpha) */
    RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 = 7, /* 32 bpp */
    RL_PIXELFORMAT_UNCOMPRESSED_R32 = 8, /* 32 bpp (1 channel - float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32 = 9, /* 32*3 bpp (3 channels - float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 = 10, /* 32*4 bpp (4 channels - float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R16 = 11, /* 16 bpp (1 channel - half float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16 = 12, /* 16*3 bpp (3 channels - half float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 = 13, /* 16*4 bpp (4 channels - half float) */
    RL_PIXELFORMAT_COMPRESSED_DXT1_RGB = 14, /* 4 bpp (no alpha) */
    RL_PIXELFORMAT_COMPRESSED_DXT1_RGBA = 15, /* 4 bpp (1 bit alpha) */
    RL_PIXELFORMAT_COMPRESSED_DXT3_RGBA = 16, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_DXT5_RGBA = 17, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_ETC1_RGB = 18, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_ETC2_RGB = 19, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA = 20, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_PVRT_RGB = 21, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_PVRT_RGBA = 22, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA = 23, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA = 24 /* 2 bpp */
} rlPixelFormat;

typedef enum {
    RL_TEXTURE_FILTER_POINT = 0, /* No filter, pixel approximation */
    RL_TEXTURE_FILTER_BILINEAR = 1, /* Linear filtering */
    RL_TEXTURE_FILTER_TRILINEAR = 2, /* Trilinear filtering (linear with mipmaps) */
    RL_TEXTURE_FILTER_ANISOTROPIC_4X = 3, /* Anisotropic filtering 4x */
    RL_TEXTURE_FILTER_ANISOTROPIC_8X = 4, /* Anisotropic filtering 8x */
    RL_TEXTURE_FILTER_ANISOTROPIC_16X = 5 /* Anisotropic filtering 16x */
} rlTextureFilter;

typedef enum {
    RL_BLEND_ALPHA = 0, /* Blend textures considering alpha (default) */
    RL_BLEND_ADDITIVE = 1, /* Blend textures adding colors */
    RL_BLEND_MULTIPLIED = 2, /* Blend textures multiplying colors */
    RL_BLEND_ADD_COLORS = 3, /* Blend textures adding colors (alternative) */
    RL_BLEND_SUBTRACT_COLORS = 4, /* Blend textures subtracting colors (alternative) */
    RL_BLEND_ALPHA_PREMULTIPLY = 5, /* Blend premultiplied textures considering alpha */
    RL_BLEND_CUSTOM = 6, /* Blend textures using custom src/dst factors (use rlSetBlendFactors()) */
    RL_BLEND_CUSTOM_SEPARATE = 7 /* Blend textures using custom src/dst factors (use rlSetBlendFactorsSeparate()) */
} rlBlendMode;

typedef enum {
    RL_SHADER_LOC_VERTEX_POSITION = 0, /* Shader location: vertex attribute: position */
    RL_SHADER_LOC_VERTEX_TEXCOORD01 = 1, /* Shader location: vertex attribute: texcoord01 */
    RL_SHADER_LOC_VERTEX_TEXCOORD02 = 2, /* Shader location: vertex attribute: texcoord02 */
    RL_SHADER_LOC_VERTEX_NORMAL = 3, /* Shader location: vertex attribute: normal */
    RL_SHADER_LOC_VERTEX_TANGENT = 4, /* Shader location: vertex attribute: tangent */
    RL_SHADER_LOC_VERTEX_COLOR = 5, /* Shader location: vertex attribute: color */
    RL_SHADER_LOC_MATRIX_MVP = 6, /* Shader location: matrix uniform: model-view-projection */
    RL_SHADER_LOC_MATRIX_VIEW = 7, /* Shader location: matrix uniform: view (camera transform) */
    RL_SHADER_LOC_MATRIX_PROJECTION = 8, /* Shader location: matrix uniform: projection */
    RL_SHADER_LOC_MATRIX_MODEL = 9, /* Shader location: matrix uniform: model (transform) */
    RL_SHADER_LOC_MATRIX_NORMAL = 10, /* Shader location: matrix uniform: normal */
    RL_SHADER_LOC_VECTOR_VIEW = 11, /* Shader location: vector uniform: view */
    RL_SHADER_LOC_COLOR_DIFFUSE = 12, /* Shader location: vector uniform: diffuse color */
    RL_SHADER_LOC_COLOR_SPECULAR = 13, /* Shader location: vector uniform: specular color */
    RL_SHADER_LOC_COLOR_AMBIENT = 14, /* Shader location: vector uniform: ambient color */
    RL_SHADER_LOC_MAP_ALBEDO = 15, /* Shader location: sampler2d texture: albedo (same as: RL_SHADER_LOC_MAP_DIFFUSE) */
    RL_SHADER_LOC_MAP_METALNESS = 16, /* Shader location: sampler2d texture: metalness (same as: RL_SHADER_LOC_MAP_SPECULAR) */
    RL_SHADER_LOC_MAP_NORMAL = 17, /* Shader location: sampler2d texture: normal */
    RL_SHADER_LOC_MAP_ROUGHNESS = 18, /* Shader location: sampler2d texture: roughness */
    RL_SHADER_LOC_MAP_OCCLUSION = 19, /* Shader location: sampler2d texture: occlusion */
    RL_SHADER_LOC_MAP_EMISSION = 20, /* Shader location: sampler2d texture: emission */
    RL_SHADER_LOC_MAP_HEIGHT = 21, /* Shader location: sampler2d texture: height */
    RL_SHADER_LOC_MAP_CUBEMAP = 22, /* Shader location: samplerCube texture: cubemap */
    RL_SHADER_LOC_MAP_IRRADIANCE = 23, /* Shader location: samplerCube texture: irradiance */
    RL_SHADER_LOC_MAP_PREFILTER = 24, /* Shader location: samplerCube texture: prefilter */
    RL_SHADER_LOC_MAP_BRDF = 25 /* Shader location: sampler2d texture: brdf */
} rlShaderLocationIndex;

typedef enum {
    RL_SHADER_UNIFORM_FLOAT = 0, /* Shader uniform type: float */
    RL_SHADER_UNIFORM_VEC2 = 1, /* Shader uniform type: vec2 (2 float) */
    RL_SHADER_UNIFORM_VEC3 = 2, /* Shader uniform type: vec3 (3 float) */
    RL_SHADER_UNIFORM_VEC4 = 3, /* Shader uniform type: vec4 (4 float) */
    RL_SHADER_UNIFORM_INT = 4, /* Shader uniform type: int */
    RL_SHADER_UNIFORM_IVEC2 = 5, /* Shader uniform type: ivec2 (2 int) */
    RL_SHADER_UNIFORM_IVEC3 = 6, /* Shader uniform type: ivec3 (3 int) */
    RL_SHADER_UNIFORM_IVEC4 = 7, /* Shader uniform type: ivec4 (4 int) */
    RL_SHADER_UNIFORM_UINT = 8, /* Shader uniform type: unsigned int */
    RL_SHADER_UNIFORM_UIVEC2 = 9, /* Shader uniform type: uivec2 (2 unsigned int) */
    RL_SHADER_UNIFORM_UIVEC3 = 10, /* Shader uniform type: uivec3 (3 unsigned int) */
    RL_SHADER_UNIFORM_UIVEC4 = 11, /* Shader uniform type: uivec4 (4 unsigned int) */
    RL_SHADER_UNIFORM_SAMPLER2D = 12 /* Shader uniform type: sampler2d */
} rlShaderUniformDataType;

typedef enum {
    RL_SHADER_ATTRIB_FLOAT = 0, /* Shader attribute type: float */
    RL_SHADER_ATTRIB_VEC2 = 1, /* Shader attribute type: vec2 (2 float) */
    RL_SHADER_ATTRIB_VEC3 = 2, /* Shader attribute type: vec3 (3 float) */
    RL_SHADER_ATTRIB_VEC4 = 3 /* Shader attribute type: vec4 (4 float) */
} rlShaderAttributeDataType;

typedef enum {
    RL_ATTACHMENT_COLOR_CHANNEL0 = 0, /* Framebuffer attachment type: color 0 */
    RL_ATTACHMENT_COLOR_CHANNEL1 = 1, /* Framebuffer attachment type: color 1 */
    RL_ATTACHMENT_COLOR_CHANNEL2 = 2, /* Framebuffer attachment type: color 2 */
    RL_ATTACHMENT_COLOR_CHANNEL3 = 3, /* Framebuffer attachment type: color 3 */
    RL_ATTACHMENT_COLOR_CHANNEL4 = 4, /* Framebuffer attachment type: color 4 */
    RL_ATTACHMENT_COLOR_CHANNEL5 = 5, /* Framebuffer attachment type: color 5 */
    RL_ATTACHMENT_COLOR_CHANNEL6 = 6, /* Framebuffer attachment type: color 6 */
    RL_ATTACHMENT_COLOR_CHANNEL7 = 7, /* Framebuffer attachment type: color 7 */
    RL_ATTACHMENT_DEPTH = 100, /* Framebuffer attachment type: depth */
    RL_ATTACHMENT_STENCIL = 200 /* Framebuffer attachment type: stencil */
} rlFramebufferAttachType;

typedef enum {
    RL_ATTACHMENT_CUBEMAP_POSITIVE_X = 0, /* Framebuffer texture attachment type: cubemap, +X side */
    RL_ATTACHMENT_CUBEMAP_NEGATIVE_X = 1, /* Framebuffer texture attachment type: cubemap, -X side */
    RL_ATTACHMENT_CUBEMAP_POSITIVE_Y = 2, /* Framebuffer texture attachment type: cubemap, +Y side */
    RL_ATTACHMENT_CUBEMAP_NEGATIVE_Y = 3, /* Framebuffer texture attachment type: cubemap, -Y side */
    RL_ATTACHMENT_CUBEMAP_POSITIVE_Z = 4, /* Framebuffer texture attachment type: cubemap, +Z side */
    RL_ATTACHMENT_CUBEMAP_NEGATIVE_Z = 5, /* Framebuffer texture attachment type: cubemap, -Z side */
    RL_ATTACHMENT_TEXTURE2D = 100, /* Framebuffer texture attachment type: texture2d */
    RL_ATTACHMENT_RENDERBUFFER = 200 /* Framebuffer texture attachment type: renderbuffer */
} rlFramebufferAttachTextureType;

typedef enum {
    RL_CULL_FACE_FRONT = 0,
    RL_CULL_FACE_BACK = 1
} rlCullMode;
```

### 9.5 Box2D

Módulo `box2d`. O inventário abaixo contém 509 funções públicas exportadas pelo binding. Os nomes preservam o prefixo `b2`.

```c
void b2SetAllocator(b2AllocCallbackFcn * allocFcn, b2FreeCallbackFcn * freeFcn);
size_t b2GetByteCount(void);
void b2SetAssertCallback(b2AssertCallbackFcn * assertFcn);
void b2SetLogCallback(b2LogCallbackFcn * logFcn);
b2Version b2GetVersion(void);
bool b2IsDoublePrecision(void);
bool b2IsAVX2Available(void);
uint64_t b2GetTicks(void);
float b2GetMilliseconds(uint64_t ticks);
float b2GetMillisecondsAndReset(uint64_t * ticks);
void b2Yield(void);
uint32_t b2Hash(uint32_t hash, const uint8_t * data, int count);
bool b2IsValidRay(const b2RayCastInput * input);
b2Polygon b2MakePolygon(const b2Hull * hull, float radius);
b2Polygon b2MakeOffsetPolygon(const b2Hull * hull, b2Vec2 position, b2Rot rotation);
b2Polygon b2MakeOffsetRoundedPolygon(const b2Hull * hull, b2Vec2 position, b2Rot rotation, float radius);
b2Polygon b2MakeSquare(float halfWidth);
b2Polygon b2MakeBox(float halfWidth, float halfHeight);
b2Polygon b2MakeRoundedBox(float halfWidth, float halfHeight, float radius);
b2Polygon b2MakeOffsetBox(float halfWidth, float halfHeight, b2Vec2 center, b2Rot rotation);
b2Polygon b2MakeOffsetRoundedBox(float halfWidth, float halfHeight, b2Vec2 center, b2Rot rotation, float radius);
b2Polygon b2TransformPolygon(b2Transform transform, const b2Polygon * polygon);
b2MassData b2ComputeCircleMass(const b2Circle * shape, float density);
b2MassData b2ComputeCapsuleMass(const b2Capsule * shape, float density);
b2MassData b2ComputePolygonMass(const b2Polygon * shape, float density);
b2AABB b2ComputeCircleBounds(const b2Circle * shape, b2WorldTransform transform);
b2AABB b2ComputeCapsuleBounds(const b2Capsule * shape, b2WorldTransform transform);
b2AABB b2ComputePolygonBounds(const b2Polygon * shape, b2WorldTransform transform);
b2AABB b2ComputeSegmentBounds(const b2Segment * shape, b2WorldTransform transform);
bool b2PointInCircle(const b2Circle * shape, b2Vec2 point);
bool b2PointInCapsule(const b2Capsule * shape, b2Vec2 point);
bool b2PointInPolygon(const b2Polygon * shape, b2Vec2 point);
b2CastOutput b2CastRayCircle(const b2Circle * shape, const b2RayCastInput * input);
b2CastOutput b2CastRayCapsule(const b2Capsule * shape, const b2RayCastInput * input);
b2CastOutput b2CastRaySegment(const b2Segment * shape, const b2RayCastInput * input, bool oneSided);
b2CastOutput b2CastRayPolygon(const b2Polygon * shape, const b2RayCastInput * input);
b2CastOutput b2CastShapeCircle(const b2Circle * shape, const b2ShapeCastInput * input);
b2CastOutput b2CastShapeCapsule(const b2Capsule * shape, const b2ShapeCastInput * input);
b2CastOutput b2CastShapeSegment(const b2Segment * shape, const b2ShapeCastInput * input);
b2CastOutput b2CastShapePolygon(const b2Polygon * shape, const b2ShapeCastInput * input);
b2Hull b2ComputeHull(const b2Vec2 * points, int count);
bool b2ValidateHull(const b2Hull * hull);
b2ChainResult b2ComputeChains(const b2Polygon * polygons, int polygonCount, float weldTolerance);
void b2FreeChains(b2ChainResult * result);
b2SegmentDistanceResult b2ComputeSegmentDistance(b2Vec2 p1, b2Vec2 q1, b2Vec2 p2, b2Vec2 q2);
b2DistanceOutput b2ComputeShapeDistance(const b2DistanceInput * input, b2SimplexCache * cache, b2Simplex * simplexes, int simplexCapacity);
b2CastOutput b2CastShape(const b2ShapeCastPairInput * input);
b2ShapeProxy b2MakeProxy(const b2Vec2 * points, int count, float radius);
b2ShapeProxy b2MakeOffsetProxy(const b2Vec2 * points, int count, float radius, b2Vec2 position, b2Rot rotation);
b2Transform b2GetSweepTransform(const b2Sweep * sweep, float time);
b2TOIOutput b2ComputeTimeOfImpact(const b2TOIInput * input);
b2LocalManifold b2CollideCircles(const b2Circle * circleA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideCapsuleAndCircle(const b2Capsule * capsuleA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideSegmentAndCircle(const b2Segment * segmentA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollidePolygonAndCircle(const b2Polygon * polygonA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideCapsules(const b2Capsule * capsuleA, const b2Capsule * capsuleB, b2Transform xf);
b2LocalManifold b2CollideSegmentAndCapsule(const b2Segment * segmentA, const b2Capsule * capsuleB, b2Transform xf);
b2LocalManifold b2CollidePolygonAndCapsule(const b2Polygon * polygonA, const b2Capsule * capsuleB, b2Transform xf);
b2LocalManifold b2CollidePolygons(const b2Polygon * polygonA, const b2Polygon * polygonB, b2Transform xf);
b2LocalManifold b2CollideSegmentAndPolygon(const b2Segment * segmentA, const b2Polygon * polygonB, b2Transform xf);
b2LocalManifold b2CollideChainSegmentAndCircle(const b2ChainSegment * segmentA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideChainSegmentAndCapsule(const b2ChainSegment * segmentA, const b2Capsule * capsuleB, b2Transform xf, b2SimplexCache * cache);
b2LocalManifold b2CollideChainSegmentAndPolygon(const b2ChainSegment * segmentA, const b2Polygon * polygonB, b2Transform xf, b2SimplexCache * cache);
b2DynamicTree * b2CreateDynamicTree(int proxyCapacity);
void b2DestroyDynamicTree(b2DynamicTree * tree);
int b2CreateTreeProxy(b2DynamicTree * tree, b2AABB aabb, uint64_t categoryBits, uint64_t userData);
void b2DestroyTreeProxy(b2DynamicTree * tree, int proxyId);
void b2DynamicTree_MoveProxy(b2DynamicTree * tree, int proxyId, b2AABB aabb);
void b2DynamicTree_SetCategoryBits(b2DynamicTree * tree, int proxyId, uint64_t categoryBits);
uint64_t b2DynamicTree_GetCategoryBits(b2DynamicTree * tree, int proxyId);
b2TreeStats b2DynamicTree_OverlapAABB(const b2DynamicTree * tree, b2AABB aabb, uint64_t maskBits, b2TreeQueryCallbackFcn * callback, void * context);
b2TreeStats b2DynamicTree_OverlapAABBAll(const b2DynamicTree * tree, b2AABB aabb, b2TreeQueryCallbackFcn * callback, void * context);
b2TreeStats b2DynamicTree_CastRay(const b2DynamicTree * tree, const b2RayCastInput * input, uint64_t maskBits, b2TreeRayCastCallbackFcn * callback, void * context);
b2TreeStats b2DynamicTree_CastBox(const b2DynamicTree * tree, const b2BoxCastInput * input, uint64_t maskBits, b2TreeBoxCastCallbackFcn * callback, void * context);
int b2DynamicTree_GetHeight(const b2DynamicTree * tree);
float b2DynamicTree_GetAreaRatio(const b2DynamicTree * tree);
b2AABB b2DynamicTree_GetRootBounds(const b2DynamicTree * tree);
int b2DynamicTree_GetProxyCount(const b2DynamicTree * tree);
size_t b2DynamicTree_GetByteCount(const b2DynamicTree * tree);
uint64_t b2DynamicTree_GetUserData(const b2DynamicTree * tree, int proxyId);
b2AABB b2DynamicTree_GetProxyBounds(const b2DynamicTree * tree, int proxyId);
void b2DynamicTree_Validate(const b2DynamicTree * tree);
b2PlaneSolverResult b2SolvePlanes(b2Vec2 targetDelta, b2CollisionPlane * planes, int count);
b2Vec2 b2ClipVector(b2Vec2 vector, const b2CollisionPlane * planes, int count);
bool b2IsValidFloat(float a);
bool b2IsValidVec2(b2Vec2 v);
bool b2IsValidRot(b2Rot q);
bool b2IsValidTransform(b2Transform t);
bool b2IsValidAABB(b2AABB aabb);
bool b2IsValidPlane(b2Plane a);
bool b2IsValidPos(b2Pos p);
bool b2IsValidWorldTransform(b2WorldTransform t);
float b2Atan2(float y, float x);
b2CosSin b2ComputeCosSin(float radians);
b2Rot b2ComputeRotationBetweenUnitVectors(b2Vec2 v1, b2Vec2 v2);
void b2SetLengthUnitsPerMeter(float lengthUnits);
float b2GetLengthUnitsPerMeter(void);
b2WorldDef b2DefaultWorldDef(void);
b2BodyDef b2DefaultBodyDef(void);
b2Filter b2DefaultFilter(void);
b2QueryFilter b2DefaultQueryFilter(void);
b2SurfaceMaterial b2DefaultSurfaceMaterial(void);
b2ShapeDef b2DefaultShapeDef(void);
b2ChainDef b2DefaultChainDef(void);
b2DistanceJointDef b2DefaultDistanceJointDef(void);
b2FilterJointDef b2DefaultFilterJointDef(void);
b2MotorJointDef b2DefaultMotorJointDef(void);
b2MoverJointDef b2DefaultMoverJointDef(void);
b2PogoJointDef b2DefaultPogoJointDef(void);
b2PrismaticJointDef b2DefaultPrismaticJointDef(void);
b2RevoluteJointDef b2DefaultRevoluteJointDef(void);
b2WeldJointDef b2DefaultWeldJointDef(void);
b2WheelJointDef b2DefaultWheelJointDef(void);
b2ExplosionDef b2DefaultExplosionDef(void);
b2HexColor b2GetGraphColor(int index);
b2DebugDraw b2DefaultDebugDraw(void);
b2WorldId b2CreateWorld(const b2WorldDef * def);
void b2DestroyWorld(b2WorldId worldId);
bool b2World_IsValid(b2WorldId id);
void b2World_Step(b2WorldId worldId, float timeStep, int subStepCount);
b2TaskBatch b2World_BeginStep(b2WorldId worldId, float timeStep, int subStepCount);
b2TaskBatch b2World_ContinueStep(b2WorldId worldId);
void b2World_Draw(b2WorldId worldId, b2DebugDraw * draw);
b2AABB b2World_GetBounds(b2WorldId worldId);
b2BodyEvents b2World_GetBodyEvents(b2WorldId worldId);
b2SensorEvents b2World_GetSensorEvents(b2WorldId worldId);
b2ContactEvents b2World_GetContactEvents(b2WorldId worldId);
b2JointEvents b2World_GetJointEvents(b2WorldId worldId);
b2TreeStats b2World_OverlapAABB(b2WorldId worldId, b2Pos origin, b2AABB aabb, b2QueryFilter filter, b2OverlapResultCallbackFcn * fcn, void * context);
b2TreeStats b2World_OverlapShape(b2WorldId worldId, b2Pos origin, const b2ShapeProxy * proxy, b2QueryFilter filter, b2OverlapResultCallbackFcn * fcn, void * context);
b2TreeStats b2World_CastRay(b2WorldId worldId, b2Pos origin, b2Vec2 translation, b2QueryFilter filter, b2CastResultCallbackFcn * fcn, void * context);
b2RayResult b2World_CastRayClosest(b2WorldId worldId, b2Pos origin, b2Vec2 translation, b2QueryFilter filter);
b2TreeStats b2World_CastShape(b2WorldId worldId, b2Pos origin, const b2ShapeProxy * proxy, b2Vec2 translation, b2QueryFilter filter, b2CastResultCallbackFcn * fcn, void * context);
float b2World_CastMover(b2WorldId worldId, b2Pos origin, const b2Capsule * mover, b2Vec2 translation, b2QueryFilter filter);
void b2World_CollideMover(b2WorldId worldId, b2Pos origin, const b2Capsule * mover, b2QueryFilter filter, b2PlaneResultCallbackFcn * fcn, void * context);
void b2World_EnableSleeping(b2WorldId worldId, bool flag);
bool b2World_IsSleepingEnabled(b2WorldId worldId);
void b2World_EnableContinuous(b2WorldId worldId, bool flag);
bool b2World_IsContinuousEnabled(b2WorldId worldId);
void b2World_SetRestitutionThreshold(b2WorldId worldId, float value);
float b2World_GetRestitutionThreshold(b2WorldId worldId);
void b2World_SetRestitutionIterations(b2WorldId worldId, int iterations);
int b2World_GetRestitutionIterations(b2WorldId worldId);
void b2World_EnableRestitutionPropagation(b2WorldId worldId, bool flag);
bool b2World_IsRestitutionPropagationEnabled(b2WorldId worldId);
void b2World_SetHitEventThreshold(b2WorldId worldId, float value);
float b2World_GetHitEventThreshold(b2WorldId worldId);
void b2World_SetCustomFilterCallback(b2WorldId worldId, b2CustomFilterCallbackFcn * fcn, void * context);
void b2World_SetPreSolveCallback(b2WorldId worldId, b2PreSolveCallbackFcn * preSolveFcn, b2PreContinuousCallbackFcn * preContinuousFcn, void * context);
void b2World_SetGravity(b2WorldId worldId, b2Vec2 gravity);
b2Vec2 b2World_GetGravity(b2WorldId worldId);
void b2World_Explode(b2WorldId worldId, const b2ExplosionDef * explosionDef);
void b2World_SetContactTuning(b2WorldId worldId, float hertz, float dampingRatio, float pushSpeed);
void b2World_GetContactTuning(b2WorldId worldId, float * hertz, float * dampingRatio, float * pushSpeed);
void b2World_SetContactRecycleDistance(b2WorldId worldId, float recycleDistance);
float b2World_GetContactRecycleDistance(b2WorldId worldId);
void b2World_SetMaxLinearSpeed(b2WorldId worldId, float maximumLinearSpeed);
float b2World_GetMaxLinearSpeed(b2WorldId worldId);
void b2World_EnableWarmStarting(b2WorldId worldId, bool flag);
bool b2World_IsWarmStartingEnabled(b2WorldId worldId);
void b2World_EnableSSE2Fallback(b2WorldId worldId, bool flag);
int b2World_GetAwakeBodyCount(b2WorldId worldId);
b2Profile b2World_GetProfile(b2WorldId worldId);
b2Counters b2World_GetCounters(b2WorldId worldId);
b2Capacity b2World_GetMaxCapacity(b2WorldId worldId);
void b2World_SetUserData(b2WorldId worldId, void * userData);
void * b2World_GetUserData(b2WorldId worldId);
void b2World_SetFrictionCallback(b2WorldId worldId, b2FrictionCallbackFcn * callback);
void b2World_SetRestitutionCallback(b2WorldId worldId, b2RestitutionCallbackFcn * callback);
void b2World_SetWorkerCount(b2WorldId worldId, int count);
int b2World_GetWorkerCount(b2WorldId worldId);
void b2World_DumpMemoryStats(b2WorldId worldId);
void b2World_RebuildStaticTree(b2WorldId worldId);
uint64_t b2World_GetStateHash(b2WorldId worldId);
b2Recording * b2CreateRecording(int byteCapacity);
void b2DestroyRecording(b2Recording * recording);
const uint8_t * b2Recording_GetData(const b2Recording * recording);
int b2Recording_GetSize(const b2Recording * recording);
void b2World_StartRecording(b2WorldId worldId, b2Recording * recording);
void b2World_StopRecording(b2WorldId worldId);
bool b2Recording_SaveToFile(const b2Recording * recording, const char * path);
b2Recording * b2CreateRecordingFromFile(const char * path);
int b2World_GetSnapshot(b2WorldId worldId, uint8_t * image, int capacity);
bool b2World_RestoreFromSnapshot(b2WorldId worldId, const uint8_t * image, int size);
b2WorldId b2CreateWorldFromSnapshot(const uint8_t * image, int size, int workerCount);
b2BodyId b2CreateBody(b2WorldId worldId, const b2BodyDef * def);
void b2DestroyBody(b2BodyId bodyId);
bool b2Body_IsValid(b2BodyId id);
b2BodyType b2Body_GetType(b2BodyId bodyId);
void b2Body_SetType(b2BodyId bodyId, b2BodyType type);
void b2Body_SetName(b2BodyId bodyId, const char * name);
const char * b2Body_GetName(b2BodyId bodyId);
void b2Body_SetUserData(b2BodyId bodyId, void * userData);
void * b2Body_GetUserData(b2BodyId bodyId);
b2Pos b2Body_GetPosition(b2BodyId bodyId);
b2Rot b2Body_GetRotation(b2BodyId bodyId);
b2WorldTransform b2Body_GetTransform(b2BodyId bodyId);
void b2Body_SetTransform(b2BodyId bodyId, b2Pos position, b2Rot rotation);
b2Vec2 b2Body_GetLocalPoint(b2BodyId bodyId, b2Pos worldPoint);
b2Pos b2Body_GetWorldPoint(b2BodyId bodyId, b2Vec2 localPoint);
b2Vec2 b2Body_GetLocalVector(b2BodyId bodyId, b2Vec2 worldVector);
b2Vec2 b2Body_GetWorldVector(b2BodyId bodyId, b2Vec2 localVector);
b2Vec2 b2Body_GetLinearVelocity(b2BodyId bodyId);
float b2Body_GetAngularVelocity(b2BodyId bodyId);
void b2Body_SetLinearVelocity(b2BodyId bodyId, b2Vec2 linearVelocity);
void b2Body_SetAngularVelocity(b2BodyId bodyId, float angularVelocity);
void b2Body_SetTargetTransform(b2BodyId bodyId, b2WorldTransform target, float timeStep, bool wake);
b2Vec2 b2Body_GetLocalPointVelocity(b2BodyId bodyId, b2Vec2 localPoint);
b2Vec2 b2Body_GetWorldPointVelocity(b2BodyId bodyId, b2Pos worldPoint);
void b2Body_ApplyForce(b2BodyId bodyId, b2Vec2 force, b2Pos point, bool wake);
void b2Body_ApplyForceToCenter(b2BodyId bodyId, b2Vec2 force, bool wake);
void b2Body_ApplyTorque(b2BodyId bodyId, float torque, bool wake);
void b2Body_ClearForces(b2BodyId bodyId);
void b2Body_ApplyLinearImpulse(b2BodyId bodyId, b2Vec2 impulse, b2Pos point, bool wake);
void b2Body_ApplyLinearImpulseToCenter(b2BodyId bodyId, b2Vec2 impulse, bool wake);
void b2Body_ApplyAngularImpulse(b2BodyId bodyId, float impulse, bool wake);
float b2Body_GetMass(b2BodyId bodyId);
float b2Body_GetRotationalInertia(b2BodyId bodyId);
b2Vec2 b2Body_GetLocalCenter(b2BodyId bodyId);
b2Pos b2Body_GetWorldCenter(b2BodyId bodyId);
void b2Body_SetMassData(b2BodyId bodyId, b2MassData massData);
b2MassData b2Body_GetMassData(b2BodyId bodyId);
void b2Body_UpdateMassFromShapes(b2BodyId bodyId);
void b2Body_SetLinearDamping(b2BodyId bodyId, float linearDamping);
float b2Body_GetLinearDamping(b2BodyId bodyId);
void b2Body_SetAngularDamping(b2BodyId bodyId, float angularDamping);
float b2Body_GetAngularDamping(b2BodyId bodyId);
void b2Body_SetGravityScale(b2BodyId bodyId, float gravityScale);
float b2Body_GetGravityScale(b2BodyId bodyId);
bool b2Body_IsAwake(b2BodyId bodyId);
void b2Body_SetAwake(b2BodyId bodyId, bool awake);
void b2Body_WakeTouching(b2BodyId bodyId);
void b2Body_EnableSleeping(b2BodyId bodyId, bool enableSleep);
bool b2Body_IsSleepingEnabled(b2BodyId bodyId);
void b2Body_SetSleepThreshold(b2BodyId bodyId, float sleepThreshold);
float b2Body_GetSleepThreshold(b2BodyId bodyId);
void b2Body_SetSafetyFactor(b2BodyId bodyId, float safetyFactor);
float b2Body_GetSafetyFactor(b2BodyId bodyId);
bool b2Body_IsEnabled(b2BodyId bodyId);
void b2Body_Disable(b2BodyId bodyId);
void b2Body_Enable(b2BodyId bodyId);
void b2Body_SetMotionLocks(b2BodyId bodyId, b2MotionLocks locks);
b2MotionLocks b2Body_GetMotionLocks(b2BodyId bodyId);
void b2Body_SetBullet(b2BodyId bodyId, bool flag);
bool b2Body_IsBullet(b2BodyId bodyId);
void b2Body_EnableContactRecycling(b2BodyId bodyId, bool flag);
bool b2Body_IsContactRecyclingEnabled(b2BodyId bodyId);
void b2Body_EnableContactEvents(b2BodyId bodyId, bool flag);
void b2Body_EnableHitEvents(b2BodyId bodyId, bool flag);
b2WorldId b2Body_GetWorld(b2BodyId bodyId);
int b2Body_GetShapeCount(b2BodyId bodyId);
int b2Body_GetShapes(b2BodyId bodyId, b2ShapeId * shapeArray, int capacity);
int b2Body_GetJointCount(b2BodyId bodyId);
int b2Body_GetJoints(b2BodyId bodyId, b2JointId * jointArray, int capacity);
int b2Body_GetContactCapacity(b2BodyId bodyId);
int b2Body_GetContactData(b2BodyId bodyId, b2ContactData * contactData, int capacity);
b2AABB b2Body_ComputeBounds(b2BodyId bodyId);
float b2Body_GetMinExtent(b2BodyId bodyId);
float b2Body_GetMaxExtent(b2BodyId bodyId);
float b2Body_GetMaxExtentFromOrigin(b2BodyId bodyId);
b2ShapeId b2CreateCircleShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Circle * circle);
b2ShapeId b2CreateSegmentShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Segment * segment);
b2ShapeId b2CreateChainSegmentShape(b2BodyId bodyId, const b2ShapeDef * def, const b2ChainSegment * chainSegment);
b2ShapeId b2CreateCapsuleShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Capsule * capsule);
b2ShapeId b2CreatePolygonShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Polygon * polygon);
void b2DestroyShape(b2ShapeId shapeId, bool updateBodyMass);
bool b2Shape_IsValid(b2ShapeId id);
b2ShapeType b2Shape_GetType(b2ShapeId shapeId);
b2BodyId b2Shape_GetBody(b2ShapeId shapeId);
b2WorldId b2Shape_GetWorld(b2ShapeId shapeId);
bool b2Shape_IsSensor(b2ShapeId shapeId);
void b2Shape_SetUserData(b2ShapeId shapeId, void * userData);
void * b2Shape_GetUserData(b2ShapeId shapeId);
void b2Shape_SetDensity(b2ShapeId shapeId, float density, bool updateBodyMass);
float b2Shape_GetDensity(b2ShapeId shapeId);
void b2Shape_SetFriction(b2ShapeId shapeId, float friction);
float b2Shape_GetFriction(b2ShapeId shapeId);
void b2Shape_SetRestitution(b2ShapeId shapeId, float restitution);
float b2Shape_GetRestitution(b2ShapeId shapeId);
void b2Shape_SetUserMaterial(b2ShapeId shapeId, uint64_t material);
uint64_t b2Shape_GetUserMaterial(b2ShapeId shapeId);
void b2Shape_SetSurfaceMaterial(b2ShapeId shapeId, const b2SurfaceMaterial * surfaceMaterial);
b2SurfaceMaterial b2Shape_GetSurfaceMaterial(b2ShapeId shapeId);
b2Filter b2Shape_GetFilter(b2ShapeId shapeId);
void b2Shape_SetFilter(b2ShapeId shapeId, b2Filter filter);
void b2Shape_EnableSensorEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_AreSensorEventsEnabled(b2ShapeId shapeId);
void b2Shape_EnableContactEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_AreContactEventsEnabled(b2ShapeId shapeId);
void b2Shape_EnablePreSolveEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_ArePreSolveEventsEnabled(b2ShapeId shapeId);
void b2Shape_EnableHitEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_AreHitEventsEnabled(b2ShapeId shapeId);
bool b2Shape_TestPoint(b2ShapeId shapeId, b2Pos point);
b2WorldCastOutput b2Shape_CastRay(b2ShapeId shapeId, b2Pos origin, b2Vec2 translation);
b2Circle b2Shape_GetCircle(b2ShapeId shapeId);
b2Segment b2Shape_GetSegment(b2ShapeId shapeId);
b2ChainSegment b2Shape_GetChainSegment(b2ShapeId shapeId);
b2Capsule b2Shape_GetCapsule(b2ShapeId shapeId);
b2Polygon b2Shape_GetPolygon(b2ShapeId shapeId);
void b2Shape_SetCircle(b2ShapeId shapeId, const b2Circle * circle);
void b2Shape_SetCapsule(b2ShapeId shapeId, const b2Capsule * capsule);
void b2Shape_SetSegment(b2ShapeId shapeId, const b2Segment * segment);
void b2Shape_SetPolygon(b2ShapeId shapeId, const b2Polygon * polygon);
void b2Shape_SetChainSegment(b2ShapeId shapeId, const b2ChainSegment * chainSegment);
b2ChainId b2Shape_GetParentChain(b2ShapeId shapeId);
int b2Shape_GetContactCapacity(b2ShapeId shapeId);
int b2Shape_GetContactData(b2ShapeId shapeId, b2ContactData * contactData, int capacity);
int b2Shape_GetSensorCapacity(b2ShapeId shapeId);
int b2Shape_GetSensorData(b2ShapeId shapeId, b2ShapeId * visitorIds, int capacity);
b2AABB b2Shape_GetBounds(b2ShapeId shapeId);
b2MassData b2Shape_ComputeMassData(b2ShapeId shapeId);
b2Pos b2Shape_GetClosestPoint(b2ShapeId shapeId, b2Pos target);
void b2Shape_ApplyWind(b2ShapeId shapeId, b2Vec2 wind, float drag, float lift, bool wake);
b2ChainId b2CreateChain(b2BodyId bodyId, const b2ChainDef * def);
void b2DestroyChain(b2ChainId chainId);
b2WorldId b2Chain_GetWorld(b2ChainId chainId);
int b2Chain_GetSegmentCount(b2ChainId chainId);
int b2Chain_GetSegments(b2ChainId chainId, b2ShapeId * segmentArray, int capacity);
void b2Chain_SetAllSurfaceMaterials(b2ChainId chainId, const b2SurfaceMaterial * material);
void b2Chain_SetSurfaceMaterial(b2ChainId chainId, const b2SurfaceMaterial * material, int segmentIndex);
b2SurfaceMaterial b2Chain_GetSurfaceMaterial(b2ChainId chainId, int segmentIndex);
bool b2Chain_IsValid(b2ChainId id);
void b2DestroyJoint(b2JointId jointId);
bool b2Joint_IsValid(b2JointId id);
b2JointType b2Joint_GetType(b2JointId jointId);
b2BodyId b2Joint_GetBodyA(b2JointId jointId);
b2BodyId b2Joint_GetBodyB(b2JointId jointId);
b2WorldId b2Joint_GetWorld(b2JointId jointId);
void b2Joint_SetLocalFrameA(b2JointId jointId, b2Transform localFrame);
b2Transform b2Joint_GetLocalFrameA(b2JointId jointId);
void b2Joint_SetLocalFrameB(b2JointId jointId, b2Transform localFrame);
b2Transform b2Joint_GetLocalFrameB(b2JointId jointId);
void b2Joint_SetCollideConnected(b2JointId jointId, bool shouldCollide);
bool b2Joint_GetCollideConnected(b2JointId jointId);
void b2Joint_SetUserData(b2JointId jointId, void * userData);
void * b2Joint_GetUserData(b2JointId jointId);
void b2Joint_WakeBodies(b2JointId jointId);
b2Vec2 b2Joint_GetConstraintForce(b2JointId jointId);
float b2Joint_GetConstraintTorque(b2JointId jointId);
float b2Joint_GetLinearSeparation(b2JointId jointId);
float b2Joint_GetAngularSeparation(b2JointId jointId);
void b2Joint_SetConstraintTuning(b2JointId jointId, float hertz, float dampingRatio);
void b2Joint_GetConstraintTuning(b2JointId jointId, float * hertz, float * dampingRatio);
void b2Joint_SetForceThreshold(b2JointId jointId, float threshold);
float b2Joint_GetForceThreshold(b2JointId jointId);
void b2Joint_SetTorqueThreshold(b2JointId jointId, float threshold);
float b2Joint_GetTorqueThreshold(b2JointId jointId);
b2JointId b2CreateDistanceJoint(b2WorldId worldId, const b2DistanceJointDef * def);
void b2DistanceJoint_SetRestLength(b2JointId jointId, float length);
float b2DistanceJoint_GetRestLength(b2JointId jointId);
void b2DistanceJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2DistanceJoint_IsSpringEnabled(b2JointId jointId);
void b2DistanceJoint_SetSpringForceRange(b2JointId jointId, float lowerForce, float upperForce);
void b2DistanceJoint_GetSpringForceRange(b2JointId jointId, float * lowerForce, float * upperForce);
void b2DistanceJoint_SetSpringHertz(b2JointId jointId, float hertz);
void b2DistanceJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2DistanceJoint_GetSpringHertz(b2JointId jointId);
float b2DistanceJoint_GetSpringDampingRatio(b2JointId jointId);
float b2DistanceJoint_GetSpringForce(b2JointId jointId);
void b2DistanceJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2DistanceJoint_IsLimitEnabled(b2JointId jointId);
void b2DistanceJoint_SetLimits(b2JointId jointId, float minLength, float maxLength);
float b2DistanceJoint_GetLowerLimit(b2JointId jointId);
float b2DistanceJoint_GetUpperLimit(b2JointId jointId);
float b2DistanceJoint_GetCurrentLength(b2JointId jointId);
void b2DistanceJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2DistanceJoint_IsMotorEnabled(b2JointId jointId);
void b2DistanceJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2DistanceJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2DistanceJoint_SetMaxMotorForce(b2JointId jointId, float force);
float b2DistanceJoint_GetMaxMotorForce(b2JointId jointId);
float b2DistanceJoint_GetCurrentMotorForce(b2JointId jointId);
b2JointId b2CreateFilterJoint(b2WorldId worldId, const b2FilterJointDef * def);
b2JointId b2CreateMotorJoint(b2WorldId worldId, const b2MotorJointDef * def);
void b2MotorJoint_SetLinearVelocity(b2JointId jointId, b2Vec2 velocity);
b2Vec2 b2MotorJoint_GetLinearVelocity(b2JointId jointId);
void b2MotorJoint_SetAngularVelocity(b2JointId jointId, float velocity);
float b2MotorJoint_GetAngularVelocity(b2JointId jointId);
void b2MotorJoint_SetMaxVelocityForce(b2JointId jointId, float maxForce);
float b2MotorJoint_GetMaxVelocityForce(b2JointId jointId);
void b2MotorJoint_SetMaxVelocityTorque(b2JointId jointId, float maxTorque);
float b2MotorJoint_GetMaxVelocityTorque(b2JointId jointId);
void b2MotorJoint_SetLinearHertz(b2JointId jointId, float hertz);
float b2MotorJoint_GetLinearHertz(b2JointId jointId);
void b2MotorJoint_SetLinearDampingRatio(b2JointId jointId, float damping);
float b2MotorJoint_GetLinearDampingRatio(b2JointId jointId);
void b2MotorJoint_SetAngularHertz(b2JointId jointId, float hertz);
float b2MotorJoint_GetAngularHertz(b2JointId jointId);
void b2MotorJoint_SetAngularDampingRatio(b2JointId jointId, float damping);
float b2MotorJoint_GetAngularDampingRatio(b2JointId jointId);
void b2MotorJoint_SetMaxSpringForce(b2JointId jointId, float maxForce);
float b2MotorJoint_GetMaxSpringForce(b2JointId jointId);
void b2MotorJoint_SetMaxSpringTorque(b2JointId jointId, float maxTorque);
float b2MotorJoint_GetMaxSpringTorque(b2JointId jointId);
b2JointId b2CreateMoverJoint(b2WorldId worldId, const b2MoverJointDef * def);
void b2MoverJoint_SetLinearVelocity(b2JointId jointId, b2Vec2 velocity);
b2Vec2 b2MoverJoint_GetLinearVelocity(b2JointId jointId);
void b2MoverJoint_SetMaxVelocityForce(b2JointId jointId, b2Vec2 maxForce);
b2Vec2 b2MoverJoint_GetMaxVelocityForce(b2JointId jointId);
b2JointId b2CreatePogoJoint(b2WorldId worldId, const b2PogoJointDef * def);
void b2PogoJoint_SetRestLength(b2JointId jointId, float length);
float b2PogoJoint_GetRestLength(b2JointId jointId);
void b2PogoJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2PogoJoint_GetSpringHertz(b2JointId jointId);
void b2PogoJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2PogoJoint_GetSpringDampingRatio(b2JointId jointId);
float b2PogoJoint_GetCurrentLength(b2JointId jointId);
float b2PogoJoint_GetCurrentSpeed(b2JointId jointId);
float b2PogoJoint_GetImpulse(b2JointId jointId);
b2JointId b2CreatePrismaticJoint(b2WorldId worldId, const b2PrismaticJointDef * def);
void b2PrismaticJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2PrismaticJoint_IsSpringEnabled(b2JointId jointId);
void b2PrismaticJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2PrismaticJoint_GetSpringHertz(b2JointId jointId);
void b2PrismaticJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2PrismaticJoint_GetSpringDampingRatio(b2JointId jointId);
void b2PrismaticJoint_SetTargetTranslation(b2JointId jointId, float translation);
float b2PrismaticJoint_GetTargetTranslation(b2JointId jointId);
void b2PrismaticJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2PrismaticJoint_IsLimitEnabled(b2JointId jointId);
float b2PrismaticJoint_GetLowerLimit(b2JointId jointId);
float b2PrismaticJoint_GetUpperLimit(b2JointId jointId);
void b2PrismaticJoint_SetLimits(b2JointId jointId, float lower, float upper);
void b2PrismaticJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2PrismaticJoint_IsMotorEnabled(b2JointId jointId);
void b2PrismaticJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2PrismaticJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2PrismaticJoint_SetMaxMotorForce(b2JointId jointId, float force);
float b2PrismaticJoint_GetMaxMotorForce(b2JointId jointId);
float b2PrismaticJoint_GetCurrentTranslation(b2JointId jointId);
float b2PrismaticJoint_GetCurrentSpeed(b2JointId jointId);
float b2PrismaticJoint_GetCurrentMotorForce(b2JointId jointId);
b2JointId b2CreateRevoluteJoint(b2WorldId worldId, const b2RevoluteJointDef * def);
void b2RevoluteJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2RevoluteJoint_IsSpringEnabled(b2JointId jointId);
void b2RevoluteJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2RevoluteJoint_GetSpringHertz(b2JointId jointId);
void b2RevoluteJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2RevoluteJoint_GetSpringDampingRatio(b2JointId jointId);
void b2RevoluteJoint_SetTargetAngle(b2JointId jointId, float angle);
float b2RevoluteJoint_GetTargetAngle(b2JointId jointId);
void b2RevoluteJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2RevoluteJoint_IsLimitEnabled(b2JointId jointId);
float b2RevoluteJoint_GetLowerLimit(b2JointId jointId);
float b2RevoluteJoint_GetUpperLimit(b2JointId jointId);
void b2RevoluteJoint_SetLimits(b2JointId jointId, float lower, float upper);
void b2RevoluteJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2RevoluteJoint_IsMotorEnabled(b2JointId jointId);
void b2RevoluteJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2RevoluteJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2RevoluteJoint_SetMaxMotorTorque(b2JointId jointId, float torque);
float b2RevoluteJoint_GetMaxMotorTorque(b2JointId jointId);
float b2RevoluteJoint_GetCurrentAngle(b2JointId jointId);
float b2RevoluteJoint_GetCurrentSpeed(b2JointId jointId);
float b2RevoluteJoint_GetCurrentMotorTorque(b2JointId jointId);
b2JointId b2CreateWeldJoint(b2WorldId worldId, const b2WeldJointDef * def);
void b2WeldJoint_SetLinearHertz(b2JointId jointId, float hertz);
float b2WeldJoint_GetLinearHertz(b2JointId jointId);
void b2WeldJoint_SetLinearDampingRatio(b2JointId jointId, float dampingRatio);
float b2WeldJoint_GetLinearDampingRatio(b2JointId jointId);
void b2WeldJoint_SetAngularHertz(b2JointId jointId, float hertz);
float b2WeldJoint_GetAngularHertz(b2JointId jointId);
void b2WeldJoint_SetAngularDampingRatio(b2JointId jointId, float dampingRatio);
float b2WeldJoint_GetAngularDampingRatio(b2JointId jointId);
b2JointId b2CreateWheelJoint(b2WorldId worldId, const b2WheelJointDef * def);
void b2WheelJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2WheelJoint_IsSpringEnabled(b2JointId jointId);
void b2WheelJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2WheelJoint_GetSpringHertz(b2JointId jointId);
void b2WheelJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2WheelJoint_GetSpringDampingRatio(b2JointId jointId);
void b2WheelJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2WheelJoint_IsLimitEnabled(b2JointId jointId);
float b2WheelJoint_GetLowerLimit(b2JointId jointId);
float b2WheelJoint_GetUpperLimit(b2JointId jointId);
void b2WheelJoint_SetLimits(b2JointId jointId, float lower, float upper);
void b2WheelJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2WheelJoint_IsMotorEnabled(b2JointId jointId);
void b2WheelJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2WheelJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2WheelJoint_SetMaxMotorTorque(b2JointId jointId, float torque);
float b2WheelJoint_GetMaxMotorTorque(b2JointId jointId);
float b2WheelJoint_GetCurrentMotorTorque(b2JointId jointId);
bool b2Contact_IsValid(b2ContactId id);
b2ContactData b2Contact_GetData(b2ContactId contactId);
bool b2ValidateRecording(const void * data, int size, int workerCount);
b2Replay * b2CreateReplay(const void * data, int size, int workerCount);
void b2DestroyReplay(b2Replay * player);
bool b2Replay_StepFrame(b2Replay * player);
b2WorldId b2Replay_GetWorldId(const b2Replay * player);
void b2Replay_Restart(b2Replay * player);
void b2Replay_SeekFrame(b2Replay * player, int targetFrame);
int b2Replay_GetFrame(const b2Replay * player);
b2ReplayInfo b2Replay_GetInfo(const b2Replay * player);
bool b2Replay_IsAtEnd(const b2Replay * player);
bool b2Replay_HasDiverged(const b2Replay * player);
int b2Replay_GetDivergeFrame(const b2Replay * player);
void b2Replay_SetKeyframePolicy(b2Replay * player, size_t budgetBytes, int minIntervalFrames);
size_t b2Replay_GetKeyframeBudget(const b2Replay * player);
int b2Replay_GetKeyframeMinInterval(const b2Replay * player);
int b2Replay_GetKeyframeInterval(const b2Replay * player);
size_t b2Replay_GetKeyframeBytes(const b2Replay * player);
void b2Replay_DrawFrameQueries(b2Replay * player, b2DebugDraw * draw, int queryIndex);
int b2Replay_GetFrameQueryCount(const b2Replay * player);
b2ReplayQueryInfo b2Replay_GetFrameQuery(const b2Replay * player, int index);
b2ReplayQueryHit b2Replay_GetFrameQueryHit(const b2Replay * player, int queryIndex, int hitIndex);
int b2Replay_GetBodyCount(const b2Replay * player);
b2BodyId b2Replay_GetBodyId(const b2Replay * player, int index);
```

Constantes escalares e nomes de constantes enum publicados pelo módulo:

```text
B2_AABB_MARGIN_FRACTION
B2_CONTACT_RECYCLE_COS_ANGLE
B2_CONTACT_RECYCLE_DISTANCE
B2_DEFAULT_CATEGORY_BITS
B2_DEFAULT_MASK_BITS
B2_GRAPH_COLOR_COUNT
B2_HASH_INIT
B2_HUGE
B2_LINEAR_SLOP
B2_MAX_AABB_MARGIN
B2_MAX_POLYGON_VERTICES
B2_MAX_RESTITUTION_ITERATIONS
B2_MAX_ROTATION
B2_MAX_TASKS
B2_MAX_WORKERS
B2_MAX_WORLDS
B2_NAME_LENGTH
B2_NULL_INDEX
B2_PI
B2_SPECULATIVE_DISTANCE
B2_TIME_TO_SLEEP
B2_VERSION_MAJOR
B2_VERSION_MINOR
B2_VERSION_REVISION
b2_bodyTypeCount
b2_capsuleShape
b2_chainSegmentShape
b2_chainStatusCornerTouch
b2_chainStatusOverlap
b2_chainStatusSuccess
b2_circleShape
b2_colorAliceBlue
b2_colorAntiqueWhite
b2_colorAqua
b2_colorAquamarine
b2_colorAzure
b2_colorBeige
b2_colorBisque
b2_colorBlack
b2_colorBlanchedAlmond
b2_colorBlue
b2_colorBlueViolet
b2_colorBox2DBlue
b2_colorBox2DGreen
b2_colorBox2DRed
b2_colorBox2DYellow
b2_colorBrown
b2_colorBurlywood
b2_colorCadetBlue
b2_colorChartreuse
b2_colorChocolate
b2_colorCoral
b2_colorCornflowerBlue
b2_colorCornsilk
b2_colorCrimson
b2_colorCyan
b2_colorDarkBlue
b2_colorDarkCyan
b2_colorDarkGoldenRod
b2_colorDarkGray
b2_colorDarkGreen
b2_colorDarkKhaki
b2_colorDarkMagenta
b2_colorDarkOliveGreen
b2_colorDarkOrange
b2_colorDarkOrchid
b2_colorDarkRed
b2_colorDarkSalmon
b2_colorDarkSeaGreen
b2_colorDarkSlateBlue
b2_colorDarkSlateGray
b2_colorDarkTurquoise
b2_colorDarkViolet
b2_colorDeepPink
b2_colorDeepSkyBlue
b2_colorDimGray
b2_colorDodgerBlue
b2_colorFireBrick
b2_colorFloralWhite
b2_colorForestGreen
b2_colorFuchsia
b2_colorGainsboro
b2_colorGhostWhite
b2_colorGold
b2_colorGoldenRod
b2_colorGray
b2_colorGreen
b2_colorGreenYellow
b2_colorHoneyDew
b2_colorHotPink
b2_colorIndianRed
b2_colorIndigo
b2_colorIvory
b2_colorKhaki
b2_colorLavender
b2_colorLavenderBlush
b2_colorLawnGreen
b2_colorLemonChiffon
b2_colorLightBlue
b2_colorLightCoral
b2_colorLightCyan
b2_colorLightGoldenRodYellow
b2_colorLightGray
b2_colorLightGreen
b2_colorLightPink
b2_colorLightSalmon
b2_colorLightSeaGreen
b2_colorLightSkyBlue
b2_colorLightSlateGray
b2_colorLightSteelBlue
b2_colorLightYellow
b2_colorLime
b2_colorLimeGreen
b2_colorLinen
b2_colorMagenta
b2_colorMaroon
b2_colorMediumAquaMarine
b2_colorMediumBlue
b2_colorMediumOrchid
b2_colorMediumPurple
b2_colorMediumSeaGreen
b2_colorMediumSlateBlue
b2_colorMediumSpringGreen
b2_colorMediumTurquoise
b2_colorMediumVioletRed
b2_colorMidnightBlue
b2_colorMintCream
b2_colorMistyRose
b2_colorMoccasin
b2_colorNavajoWhite
b2_colorNavy
b2_colorOldLace
b2_colorOlive
b2_colorOliveDrab
b2_colorOrange
b2_colorOrangeRed
b2_colorOrchid
b2_colorPaleGoldenRod
b2_colorPaleGreen
b2_colorPaleTurquoise
b2_colorPaleVioletRed
b2_colorPapayaWhip
b2_colorPeachPuff
b2_colorPeru
b2_colorPink
b2_colorPlum
b2_colorPowderBlue
b2_colorPurple
b2_colorRebeccaPurple
b2_colorRed
b2_colorRosyBrown
b2_colorRoyalBlue
b2_colorSaddleBrown
b2_colorSalmon
b2_colorSandyBrown
b2_colorSeaGreen
b2_colorSeaShell
b2_colorSienna
b2_colorSilver
b2_colorSkyBlue
b2_colorSlateBlue
b2_colorSlateGray
b2_colorSnow
b2_colorSpringGreen
b2_colorSteelBlue
b2_colorTan
b2_colorTeal
b2_colorThistle
b2_colorTomato
b2_colorTurquoise
b2_colorViolet
b2_colorWheat
b2_colorWhite
b2_colorWhiteSmoke
b2_colorYellow
b2_colorYellowGreen
b2_distanceJoint
b2_dynamicBody
b2_filterJoint
b2_kinematicBody
b2_motorJoint
b2_moverJoint
b2_pogoJoint
b2_polygonShape
b2_prismaticJoint
b2_replayQueryCastMover
b2_replayQueryCastRay
b2_replayQueryCastRayClosest
b2_replayQueryCastShape
b2_replayQueryCollideMover
b2_replayQueryOverlapAABB
b2_replayQueryOverlapShape
b2_revoluteJoint
b2_segmentShape
b2_shapeTypeCount
b2_staticBody
b2_taskCollide
b2_taskContinuous
b2_taskFinalize
b2_taskIslandSplit
b2_taskPairs
b2_taskSensors
b2_taskSolver
b2_taskTreeRebuild
b2_taskTypeCount
b2_toiStateFailed
b2_toiStateHit
b2_toiStateOverlapped
b2_toiStateSeparated
b2_toiStateUnknown
b2_weldJoint
b2_wheelJoint
```

O módulo também expõe `box2d.get_constant(name)`, que retorna o valor da constante pelo nome ou `nil` quando não existe. Os identificadores e estruturas seguem a versão de Box2D incorporada ao repositório; não misture estruturas geradas para versões diferentes.

### 9.6 Box3D

Módulo `box3d`. O inventário abaixo contém 616 funções públicas exportadas pelo binding. Os nomes preservam o prefixo `b3`.

```c
void b3SetAllocator(b3AllocFcn * allocFcn, b3FreeFcn * freeFcn);
int64_t b3GetByteCount(void);
void b3SetAssertFcn(b3AssertFcn * assertFcn);
void b3SetLogFcn(b3LogFcn * logFcn);
b3Version b3GetVersion(void);
bool b3IsDoublePrecision(void);
int b3GetMaxManifoldPoints(void);
bool b3IsAVX2Available(void);
b3CosSin b3ComputeCosSin(float radians);
b3Quat b3MakeQuatFromMatrix(const b3Matrix3 * m);
b3Quat b3ComputeQuatBetweenUnitVectors(b3Vec3 v1, b3Vec3 v2);
b3Matrix3 b3Steiner(float mass, b3Vec3 origin);
b3Vec3 b3PointToSegmentDistance(b3Vec3 a, b3Vec3 b, b3Vec3 q);
b3SegmentDistanceResult b3LineDistance(b3Vec3 p1, b3Vec3 d1, b3Vec3 p2, b3Vec3 d2);
b3SegmentDistanceResult b3SegmentDistance(b3Vec3 p1, b3Vec3 q1, b3Vec3 p2, b3Vec3 q2);
bool b3IsValidFloat(float a);
bool b3IsValidVec3(b3Vec3 a);
bool b3IsValidQuat(b3Quat q);
bool b3IsValidTransform(b3Transform a);
bool b3IsValidMatrix3(b3Matrix3 a);
bool b3IsValidAABB(b3AABB a);
bool b3IsBoundedAABB(b3AABB a);
bool b3IsSaneAABB(b3AABB a);
bool b3IsValidPlane(b3Plane a);
bool b3IsValidPosition(b3Pos p);
bool b3IsValidWorldTransform(b3WorldTransform t);
void b3SetLengthUnitsPerMeter(float lengthUnits);
float b3GetLengthUnitsPerMeter(void);
b3WorldDef b3DefaultWorldDef(void);
b3BodyDef b3DefaultBodyDef(void);
b3Filter b3DefaultFilter(void);
b3SurfaceMaterial b3DefaultSurfaceMaterial(void);
b3ShapeDef b3DefaultShapeDef(void);
b3DistanceJointDef b3DefaultDistanceJointDef(void);
b3MotorJointDef b3DefaultMotorJointDef(void);
b3MoverJointDef b3DefaultMoverJointDef(void);
b3PogoJointDef b3DefaultPogoJointDef(void);
b3FilterJointDef b3DefaultFilterJointDef(void);
b3ParallelJointDef b3DefaultParallelJointDef(void);
b3PrismaticJointDef b3DefaultPrismaticJointDef(void);
b3RevoluteJointDef b3DefaultRevoluteJointDef(void);
b3SphericalJointDef b3DefaultSphericalJointDef(void);
b3WeldJointDef b3DefaultWeldJointDef(void);
b3WheelJointDef b3DefaultWheelJointDef(void);
b3ExplosionDef b3DefaultExplosionDef(void);
b3QueryFilter b3DefaultQueryFilter(void);
b3HexColor b3GetGraphColor(int index);
b3DebugDraw b3DefaultDebugDraw(void);
b3DynamicTree b3DynamicTree_Create(int proxyCapacity);
void b3DynamicTree_Destroy(b3DynamicTree * tree);
int b3DynamicTree_CreateProxy(b3DynamicTree * tree, b3AABB aabb, uint64_t categoryBits, uint64_t userData);
void b3DynamicTree_DestroyProxy(b3DynamicTree * tree, int proxyId);
void b3DynamicTree_MoveProxy(b3DynamicTree * tree, int proxyId, b3AABB aabb);
void b3DynamicTree_EnlargeProxy(b3DynamicTree * tree, int proxyId, b3AABB aabb);
void b3DynamicTree_SetCategoryBits(b3DynamicTree * tree, int proxyId, uint64_t categoryBits);
uint64_t b3DynamicTree_GetCategoryBits(b3DynamicTree * tree, int proxyId);
b3TreeStats b3DynamicTree_Query(const b3DynamicTree * tree, b3AABB aabb, uint64_t maskBits, bool requireAllBits, b3TreeQueryCallbackFcn * callback, void * context);
b3TreeStats b3DynamicTree_QueryClosest(const b3DynamicTree * tree, b3Vec3 point, uint64_t maskBits, bool requireAllBits, b3TreeQueryClosestCallbackFcn * callback, void * context, float * minDistanceSqr);
b3TreeStats b3DynamicTree_RayCast(const b3DynamicTree * tree, const b3RayCastInput * input, uint64_t maskBits, bool requireAllBits, b3TreeRayCastCallbackFcn * callback, void * context);
b3TreeStats b3DynamicTree_BoxCast(const b3DynamicTree * tree, const b3BoxCastInput * input, uint64_t maskBits, bool requireAllBits, b3TreeBoxCastCallbackFcn * callback, void * context);
int b3DynamicTree_GetHeight(const b3DynamicTree * tree);
float b3DynamicTree_GetAreaRatio(const b3DynamicTree * tree);
b3AABB b3DynamicTree_GetRootBounds(const b3DynamicTree * tree);
int b3DynamicTree_GetProxyCount(const b3DynamicTree * tree);
int b3DynamicTree_Rebuild(b3DynamicTree * tree, bool fullBuild);
int b3DynamicTree_GetByteCount(const b3DynamicTree * tree);
void b3DynamicTree_Validate(const b3DynamicTree * tree);
void b3DynamicTree_ValidateNoMoved(const b3DynamicTree * tree);
void b3DynamicTree_Save(const b3DynamicTree * tree, const char * fileName);
b3DynamicTree b3DynamicTree_Load(const char * fileName, float scale);
b3HullData * b3CreateCylinder(float height, float radius, float yOffset, int sides);
b3HullData * b3CreateCone(float height, float radius1, float radius2, int slices);
b3HullData * b3CreateRock(float radius);
b3HullData * b3CreateComplexHull(float radius);
b3HullData * b3CreateHull(const b3Vec3 * points, int pointCount, int maxVertexCount);
b3HullData * b3CloneHull(const b3HullData * hull);
b3HullData * b3CloneAndTransformHull(const b3HullData * original, b3Transform transform, b3Vec3 scale);
void b3DestroyHull(b3HullData * hull);
b3BoxHull b3MakeCubeHull(float halfWidth);
b3BoxHull b3MakeBoxHull(float hx, float hy, float hz);
b3BoxHull b3MakeOffsetBoxHull(float hx, float hy, float hz, b3Vec3 offset);
b3BoxHull b3MakeTransformedBoxHull(float hx, float hy, float hz, b3Transform transform);
b3BoxHull b3MakeScaledBoxHull(b3Vec3 halfWidths, b3Transform transform, b3Vec3 postScale);
void b3ScaleBox(b3Vec3 * halfWidths, b3Transform * transform, b3Vec3 postScale, float minHalfWidth);
b3MeshData * b3CreateGridMesh(int xCount, int zCount, float cellWidth, int materialCount, bool identifyEdges);
b3MeshData * b3CreateWaveMesh(int xCount, int zCount, float cellWidth, float amplitude, float rowFrequency, float columnFrequency);
b3MeshData * b3CreateTorusMesh(int radialResolution, int tubularResolution, float radius, float thickness);
b3MeshData * b3CreateBoxMesh(b3Vec3 center, b3Vec3 extent, bool identifyEdges);
b3MeshData * b3CreateHollowBoxMesh(b3Vec3 center, b3Vec3 extent);
b3MeshData * b3CreatePlatformMesh(b3Vec3 center, float height, float topWidth, float bottomWidth);
b3MeshData * b3CreateMesh(const b3MeshDef * def, int * degenerateTriangleIndices, int degenerateCapacity);
void b3DestroyMesh(b3MeshData * mesh);
int b3GetHeight(const b3MeshData * mesh);
b3HeightFieldData * b3CreateHeightField(const b3HeightFieldDef * data);
b3HeightFieldData * b3CreateGrid(int rowCount, int columnCount, b3Vec3 scale, bool makeHoles);
b3HeightFieldData * b3CreateWave(int rowCount, int columnCount, b3Vec3 scale, float rowFrequency, float columnFrequency, bool makeHoles);
void b3DestroyHeightField(b3HeightFieldData * heightField);
void b3DumpHeightData(const b3HeightFieldDef * data, const char * fileName);
b3HeightFieldData * b3LoadHeightField(const char * fileName);
b3ChildShape b3GetCompoundChild(const b3CompoundData * compound, int childIndex);
void b3QueryCompound(const b3CompoundData * compound, b3AABB aabb, b3CompoundQueryFcn * fcn, void * context);
b3CompoundCapsule b3GetCompoundCapsule(const b3CompoundData * compound, int index);
b3CompoundHull b3GetCompoundHull(const b3CompoundData * compound, int index);
b3CompoundMesh b3GetCompoundMesh(const b3CompoundData * compound, int index);
b3CompoundSphere b3GetCompoundSphere(const b3CompoundData * compound, int index);
const b3SurfaceMaterial * b3GetCompoundMaterials(const b3CompoundData * compound);
b3CompoundData * b3CreateCompound(const b3CompoundDef * def);
void b3DestroyCompound(b3CompoundData * compound);
const b3CompoundData * b3ValidateCompound(const uint8_t * bytes, int byteCount);
b3MassData b3ComputeSphereMass(const b3Sphere * shape, float density);
b3MassData b3ComputeCapsuleMass(const b3Capsule * shape, float density);
b3MassData b3ComputeHullMass(const b3HullData * shape, float density);
b3AABB b3ComputeSphereAABB(const b3Sphere * shape, b3Transform transform);
b3AABB b3ComputeCapsuleAABB(const b3Capsule * shape, b3Transform transform);
b3AABB b3ComputeHullAABB(const b3HullData * shape, b3Transform transform);
b3AABB b3ComputeMeshAABB(const b3MeshData * shape, b3Transform transform, b3Vec3 scale);
b3AABB b3ComputeHeightFieldAABB(const b3HeightFieldData * shape, b3Transform transform);
b3AABB b3ComputeCompoundAABB(const b3CompoundData * shape, b3Transform transform);
bool b3IsValidRay(const b3RayCastInput * input);
bool b3OverlapCapsule(const b3Capsule * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapCompound(const b3CompoundData * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapHeightField(const b3HeightFieldData * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapHull(const b3HullData * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapMesh(const b3Mesh * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapSphere(const b3Sphere * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
b3CastOutput b3RayCastSphere(const b3Sphere * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastHollowSphere(const b3Sphere * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastCapsule(const b3Capsule * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastCompound(const b3CompoundData * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastHull(const b3HullData * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastMesh(const b3Mesh * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastHeightField(const b3HeightFieldData * shape, const b3RayCastInput * input);
b3CastOutput b3ShapeCastSphere(const b3Sphere * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastCapsule(const b3Capsule * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastCompound(const b3CompoundData * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastHull(const b3HullData * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastMesh(const b3Mesh * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastHeightField(const b3HeightFieldData * shape, const b3ShapeCastInput * input);
void b3QueryMesh(const b3Mesh * mesh, const b3AABB bounds, b3MeshQueryFcn * fcn, void * context);
void b3QueryHeightField(const b3HeightFieldData * heightField, b3AABB bounds, b3MeshQueryFcn * fcn, void * context);
b3DistanceOutput b3ShapeDistance(const b3DistanceInput * input, b3SimplexCache * cache, b3Simplex * simplexes, int simplexCapacity);
b3CastOutput b3ShapeCast(const b3ShapeCastPairInput * input);
b3Transform b3GetSweepTransform(const b3Sweep * sweep, float time);
b3TOIOutput b3TimeOfImpact(const b3TOIInput * input);
void b3CollideSpheres(b3LocalManifold * manifold, int capacity, const b3Sphere * sphereA, const b3Sphere * sphereB, b3Transform transformBtoA);
void b3CollideCapsuleAndSphere(b3LocalManifold * manifold, int capacity, const b3Capsule * capsuleA, const b3Sphere * sphereB, b3Transform transformBtoA);
void b3CollideHullAndSphere(b3LocalManifold * manifold, int capacity, const b3HullData * hullA, const b3Sphere * sphereB, b3Transform transformBtoA, b3SimplexCache * cache);
void b3CollideCapsules(b3LocalManifold * manifold, int capacity, const b3Capsule * capsuleA, const b3Capsule * capsuleB, b3Transform transformBtoA);
void b3CollideHullAndCapsule(b3LocalManifold * manifold, int capacity, const b3HullData * hullA, const b3Capsule * capsuleB, b3Transform transformBtoA, b3SimplexCache * cache);
void b3CollideHulls(b3LocalManifold * manifold, int capacity, const b3HullData * hullA, const b3HullData * hullB, b3Transform transformBtoA, b3SATCache * cache);
void b3CollideTriangleAndCapsule(b3LocalManifold * manifold, int capacity, const b3Vec3 * triangleA, const b3Capsule * capsuleB, b3SimplexCache * cache);
void b3CollideTriangleAndHull(b3LocalManifold * manifold, int capacity, b3Vec3 v1, b3Vec3 v2, b3Vec3 v3, const b3HullData * hullB, b3SATCache * cache, bool enableSpeculative);
void b3CollideTriangleAndSphere(b3LocalManifold * manifold, int capacity, const b3Vec3 * triangleA, const b3Sphere * sphereB);
int b3CollideMeshAndHull(b3Manifold * manifolds, int capacity, const b3Mesh * mesh, const b3HullData * hull, b3Transform transformBtoA, bool enableSpeculative, bool handleGhosts);
int b3CollideMeshAndSphere(b3Manifold * manifolds, int capacity, const b3Mesh * mesh, const b3Sphere * sphere, b3Transform transformBtoA, bool enableSpeculative, bool handleGhosts);
int b3Hull2D(b3Point2D * pts, int count, b3Point2D * hull, int flags);
int b3SimplifyHull2D(b3Point2D * hull, int count, int target);
b3PlaneSolverResult b3SolvePlanes(b3Vec3 targetDelta, b3CollisionPlane * planes, int count);
b3Vec3 b3ClipVector(b3Vec3 vector, const b3CollisionPlane * planes, int count);
b3WorldId b3CreateWorld(const b3WorldDef * def);
void b3DestroyWorld(b3WorldId worldId);
int b3GetWorldCount(void);
int b3GetMaxWorldCount(void);
bool b3World_IsValid(b3WorldId id);
void b3World_Step(b3WorldId worldId, float timeStep, int subStepCount);
void b3World_Draw(b3WorldId worldId, b3DebugDraw * draw, uint64_t maskBits);
b3AABB b3World_GetBounds(b3WorldId worldId);
b3BodyEvents b3World_GetBodyEvents(b3WorldId worldId);
b3SensorEvents b3World_GetSensorEvents(b3WorldId worldId);
b3ContactEvents b3World_GetContactEvents(b3WorldId worldId);
b3JointEvents b3World_GetJointEvents(b3WorldId worldId);
b3TreeStats b3World_OverlapAABB(b3WorldId worldId, b3AABB aabb, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_OverlapShape(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_CastRay(b3WorldId worldId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
b3RayResult b3World_CastRayClosest(b3WorldId worldId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter);
b3TreeStats b3World_CastShape(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
b3TreeStats b3World_OverlapAABB_Static(b3WorldId worldId, b3AABB aabb, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_OverlapShape_Static(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_CastRay_Static(b3WorldId worldId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
b3TreeStats b3World_CastShape_Static(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
float b3World_CastMover(b3WorldId worldId, b3Pos origin, const b3Capsule * mover, b3Vec3 translation, b3QueryFilter filter, b3MoverFilterFcn * fcn, void * context);
void b3World_CollideMover(b3WorldId worldId, b3Pos origin, const b3Capsule * mover, b3QueryFilter filter, b3PlaneResultFcn * fcn, void * context);
void b3World_EnableSleeping(b3WorldId worldId, bool flag);
bool b3World_IsSleepingEnabled(b3WorldId worldId);
void b3World_EnableContinuous(b3WorldId worldId, bool flag);
bool b3World_IsContinuousEnabled(b3WorldId worldId);
void b3World_SetRestitutionThreshold(b3WorldId worldId, float value);
float b3World_GetRestitutionThreshold(b3WorldId worldId);
void b3World_SetRestitutionIterations(b3WorldId worldId, int iterations);
int b3World_GetRestitutionIterations(b3WorldId worldId);
void b3World_EnableRestitutionPropagation(b3WorldId worldId, bool flag);
bool b3World_IsRestitutionPropagationEnabled(b3WorldId worldId);
void b3World_SetHitEventThreshold(b3WorldId worldId, float value);
float b3World_GetHitEventThreshold(b3WorldId worldId);
void b3World_SetCustomFilterCallback(b3WorldId worldId, b3CustomFilterFcn * fcn, void * context);
void b3World_SetPreSolveCallback(b3WorldId worldId, b3PreSolveFcn * fcn, void * context);
void b3World_SetGravity(b3WorldId worldId, b3Vec3 gravity);
b3Vec3 b3World_GetGravity(b3WorldId worldId);
void b3World_Explode(b3WorldId worldId, const b3ExplosionDef * explosionDef);
void b3World_SetContactTuning(b3WorldId worldId, float hertz, float dampingRatio, float contactSpeed);
void b3World_SetContactRecycleDistance(b3WorldId worldId, float recycleDistance);
float b3World_GetContactRecycleDistance(b3WorldId worldId);
void b3World_SetMaximumLinearSpeed(b3WorldId worldId, float maximumLinearSpeed);
float b3World_GetMaximumLinearSpeed(b3WorldId worldId);
void b3World_SetIsotropicInertiaTolerance(b3WorldId worldId, float tolerance);
float b3World_GetIsotropicInertiaTolerance(b3WorldId worldId);
void b3World_EnableWarmStarting(b3WorldId worldId, bool flag);
bool b3World_IsWarmStartingEnabled(b3WorldId worldId);
void b3World_EnableSSE2Fallback(b3WorldId worldId, bool flag);
int b3World_GetAwakeBodyCount(b3WorldId worldId);
b3Profile b3World_GetProfile(b3WorldId worldId);
b3Counters b3World_GetCounters(b3WorldId worldId);
b3Capacity b3World_GetMaxCapacity(b3WorldId worldId);
void b3World_SetUserData(b3WorldId worldId, void * userData);
void * b3World_GetUserData(b3WorldId worldId);
void b3World_SetFrictionCallback(b3WorldId worldId, b3FrictionCallback * callback);
void b3World_SetRestitutionCallback(b3WorldId worldId, b3RestitutionCallback * callback);
void b3World_SetWorkerCount(b3WorldId worldId, int count);
int b3World_GetWorkerCount(b3WorldId worldId);
void b3World_DumpMemoryStats(b3WorldId worldId);
void b3World_EnableSpeculative(b3WorldId worldId, bool flag);
b3Recording * b3CreateRecording(int byteCapacity);
void b3DestroyRecording(b3Recording * recording);
const uint8_t * b3Recording_GetData(const b3Recording * recording);
int b3Recording_GetSize(const b3Recording * recording);
void b3World_StartRecording(b3WorldId worldId, b3Recording * recording);
void b3World_StopRecording(b3WorldId worldId);
bool b3SaveRecordingToFile(const b3Recording * recording, const char * path);
b3Recording * b3LoadRecordingFromFile(const char * path);
bool b3ValidateReplay(const void * data, int size, int workerCount);
b3RecPlayer * b3CreatePlayer(const void * data, int size, int workerCount);
void b3DestroyPlayer(b3RecPlayer * player);
bool b3RecPlayer_StepFrame(b3RecPlayer * player);
void b3RecPlayer_SubStepFrame(b3RecPlayer * player);
void b3RecPlayer_Restart(b3RecPlayer * player);
void b3RecPlayer_SeekFrame(b3RecPlayer * player, int targetFrame);
b3WorldId b3RecPlayer_GetWorldId(const b3RecPlayer * player);
int b3RecPlayer_GetFrame(const b3RecPlayer * player);
int b3RecPlayer_GetFrameCount(const b3RecPlayer * player);
bool b3RecPlayer_IsAtEnd(const b3RecPlayer * player);
bool b3RecPlayer_IsAtPreStep(const b3RecPlayer * player);
bool b3RecPlayer_HasDiverged(const b3RecPlayer * player);
b3RecPlayerInfo b3RecPlayer_GetInfo(const b3RecPlayer * player);
int b3RecPlayer_GetDivergeFrame(const b3RecPlayer * player);
void b3RecPlayer_SetWorkerCount(b3RecPlayer * player, int count);
void b3RecPlayer_SetKeyframePolicy(b3RecPlayer * player, size_t budgetBytes, int minIntervalFrames);
size_t b3RecPlayer_GetKeyframeBudget(const b3RecPlayer * player);
int b3RecPlayer_GetKeyframeMinInterval(const b3RecPlayer * player);
int b3RecPlayer_GetKeyframeInterval(const b3RecPlayer * player);
size_t b3RecPlayer_GetKeyframeBytes(const b3RecPlayer * player);
int b3RecPlayer_GetBodyCount(const b3RecPlayer * player);
b3BodyId b3RecPlayer_GetBodyId(const b3RecPlayer * player, int index);
void b3RecPlayer_SetDebugShapeCallbacks(b3RecPlayer * player, b3CreateDebugShapeCallback * createDebugShape, b3DestroyDebugShapeCallback * destroyDebugShape, void * context);
void b3RecPlayer_DrawFrameQueries(b3RecPlayer * player, b3DebugDraw * draw, int queryIndex, int selectedIndex);
int b3RecPlayer_GetFrameQueryCount(const b3RecPlayer * player);
b3RecQueryInfo b3RecPlayer_GetFrameQuery(const b3RecPlayer * player, int index);
b3RecQueryHit b3RecPlayer_GetFrameQueryHit(const b3RecPlayer * player, int queryIndex, int hitIndex);
b3BodyId b3CreateBody(b3WorldId worldId, const b3BodyDef * def);
void b3DestroyBody(b3BodyId bodyId);
bool b3Body_IsValid(b3BodyId id);
b3BodyType b3Body_GetType(b3BodyId bodyId);
void b3Body_SetType(b3BodyId bodyId, b3BodyType type);
void b3Body_SetName(b3BodyId bodyId, const char * name);
const char * b3Body_GetName(b3BodyId bodyId);
void b3Body_SetUserData(b3BodyId bodyId, void * userData);
void * b3Body_GetUserData(b3BodyId bodyId);
b3Pos b3Body_GetPosition(b3BodyId bodyId);
b3Quat b3Body_GetRotation(b3BodyId bodyId);
b3WorldTransform b3Body_GetTransform(b3BodyId bodyId);
void b3Body_SetTransform(b3BodyId bodyId, b3Pos position, b3Quat rotation);
b3Vec3 b3Body_GetLocalPoint(b3BodyId bodyId, b3Pos worldPoint);
b3Pos b3Body_GetWorldPoint(b3BodyId bodyId, b3Vec3 localPoint);
b3Vec3 b3Body_GetLocalVector(b3BodyId bodyId, b3Vec3 worldVector);
b3Vec3 b3Body_GetWorldVector(b3BodyId bodyId, b3Vec3 localVector);
b3Vec3 b3Body_GetLinearVelocity(b3BodyId bodyId);
b3Vec3 b3Body_GetAngularVelocity(b3BodyId bodyId);
void b3Body_SetLinearVelocity(b3BodyId bodyId, b3Vec3 linearVelocity);
void b3Body_SetAngularVelocity(b3BodyId bodyId, b3Vec3 angularVelocity);
void b3Body_SetTargetTransform(b3BodyId bodyId, b3WorldTransform target, float timeStep, bool wake);
b3Vec3 b3Body_GetLocalPointVelocity(b3BodyId bodyId, b3Vec3 localPoint);
b3Vec3 b3Body_GetWorldPointVelocity(b3BodyId bodyId, b3Pos worldPoint);
void b3Body_ApplyForce(b3BodyId bodyId, b3Vec3 force, b3Pos point, bool wake);
void b3Body_ApplyForceToCenter(b3BodyId bodyId, b3Vec3 force, bool wake);
void b3Body_ApplyTorque(b3BodyId bodyId, b3Vec3 torque, bool wake);
void b3Body_ApplyLinearImpulse(b3BodyId bodyId, b3Vec3 impulse, b3Pos point, bool wake);
void b3Body_ApplyLinearImpulseToCenter(b3BodyId bodyId, b3Vec3 impulse, bool wake);
void b3Body_ApplyAngularImpulse(b3BodyId bodyId, b3Vec3 impulse, bool wake);
float b3Body_GetMass(b3BodyId bodyId);
b3Matrix3 b3Body_GetLocalRotationalInertia(b3BodyId bodyId);
float b3Body_GetInverseMass(b3BodyId bodyId);
b3Matrix3 b3Body_GetWorldInverseRotationalInertia(b3BodyId bodyId);
b3Vec3 b3Body_GetLocalCenter(b3BodyId bodyId);
b3Pos b3Body_GetWorldCenter(b3BodyId bodyId);
void b3Body_SetMassData(b3BodyId bodyId, b3MassData massData);
b3MassData b3Body_GetMassData(b3BodyId bodyId);
void b3Body_ApplyMassFromShapes(b3BodyId bodyId);
void b3Body_SetLinearDamping(b3BodyId bodyId, float linearDamping);
float b3Body_GetLinearDamping(b3BodyId bodyId);
void b3Body_SetAngularDamping(b3BodyId bodyId, float angularDamping);
float b3Body_GetAngularDamping(b3BodyId bodyId);
void b3Body_SetGravityScale(b3BodyId bodyId, float gravityScale);
float b3Body_GetGravityScale(b3BodyId bodyId);
bool b3Body_IsAwake(b3BodyId bodyId);
void b3Body_SetAwake(b3BodyId bodyId, bool awake);
void b3Body_EnableSleep(b3BodyId bodyId, bool enableSleep);
bool b3Body_IsSleepEnabled(b3BodyId bodyId);
void b3Body_SetSleepThreshold(b3BodyId bodyId, float sleepThreshold);
float b3Body_GetSleepThreshold(b3BodyId bodyId);
void b3Body_SetSafetyFactor(b3BodyId bodyId, float safetyFactor);
float b3Body_GetSafetyFactor(b3BodyId bodyId);
bool b3Body_IsEnabled(b3BodyId bodyId);
void b3Body_Disable(b3BodyId bodyId);
void b3Body_Enable(b3BodyId bodyId);
void b3Body_SetMotionLocks(b3BodyId bodyId, b3MotionLocks locks);
b3MotionLocks b3Body_GetMotionLocks(b3BodyId bodyId);
void b3Body_SetBullet(b3BodyId bodyId, bool flag);
bool b3Body_IsBullet(b3BodyId bodyId);
void b3Body_AllowFastRotation(b3BodyId bodyId, bool flag);
bool b3Body_IsFastRotationAllowed(b3BodyId bodyId);
void b3Body_EnableContactRecycling(b3BodyId bodyId, bool flag);
bool b3Body_IsContactRecyclingEnabled(b3BodyId bodyId);
void b3Body_EnableHitEvents(b3BodyId bodyId, bool flag);
b3WorldId b3Body_GetWorld(b3BodyId bodyId);
int b3Body_GetShapeCount(b3BodyId bodyId);
int b3Body_GetShapes(b3BodyId bodyId, b3ShapeId * shapeArray, int capacity);
int b3Body_GetJointCount(b3BodyId bodyId);
int b3Body_GetJoints(b3BodyId bodyId, b3JointId * jointArray, int capacity);
int b3Body_GetContactCapacity(b3BodyId bodyId);
int b3Body_GetContactData(b3BodyId bodyId, b3ContactData * contactData, int capacity);
b3AABB b3Body_ComputeAABB(b3BodyId bodyId);
float b3Body_GetMinExtent(b3BodyId bodyId);
b3Vec3 b3Body_GetMaxExtent(b3BodyId bodyId);
b3Vec3 b3Body_GetMaxExtentOrigin(b3BodyId bodyId);
float b3Body_GetClosestPoint(b3BodyId bodyId, b3Vec3 * result, b3Vec3 target);
b3BodyCastResult b3Body_CastRay(b3BodyId bodyId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter, float maxFraction, b3WorldTransform bodyTransform);
b3BodyCastResult b3Body_CastShape(b3BodyId bodyId, b3Pos origin, const b3ShapeProxy * proxy, b3Vec3 translation, b3QueryFilter filter, float maxFraction, bool canEncroach, b3WorldTransform bodyTransform);
bool b3Body_OverlapShape(b3BodyId bodyId, b3Pos origin, const b3ShapeProxy * proxy, b3QueryFilter filter, b3WorldTransform bodyTransform);
int b3Body_CollideMover(b3BodyId bodyId, b3BodyPlaneResult * bodyPlanes, int planeCapacity, b3Pos origin, const b3Capsule * mover, b3QueryFilter filter, b3WorldTransform bodyTransform);
b3BodyTOIResult b3Body_TimeOfImpactMover(b3BodyId bodyId, b3Pos origin, const b3Capsule * mover, b3Vec3 moverTranslation, b3QueryFilter filter, b3WorldTransform bodyTransform1, b3WorldTransform bodyTransform2);
b3ShapeId b3CreateSphereShape(b3BodyId bodyId, const b3ShapeDef * def, const b3Sphere * sphere);
b3ShapeId b3CreateCapsuleShape(b3BodyId bodyId, const b3ShapeDef * def, const b3Capsule * capsule);
b3ShapeId b3CreateHullShape(b3BodyId bodyId, const b3ShapeDef * def, const b3HullData * hull);
b3ShapeId b3CreateTransformedHullShape(b3BodyId bodyId, const b3ShapeDef * def, const b3HullData * hull, b3Transform transform, b3Vec3 scale);
b3ShapeId b3CreateMeshShape(b3BodyId bodyId, const b3ShapeDef * def, const b3MeshData * mesh, b3Vec3 scale);
b3ShapeId b3CreateHeightFieldShape(b3BodyId bodyId, const b3ShapeDef * def, const b3HeightFieldData * heightField);
b3ShapeId b3CreateBakedCompoundShape(b3BodyId bodyId, b3ShapeDef * def, const b3CompoundData * compound);
void b3DestroyShape(b3ShapeId shapeId, bool updateBodyMass);
bool b3Shape_IsValid(b3ShapeId id);
b3ShapeType b3Shape_GetType(b3ShapeId shapeId);
b3BodyId b3Shape_GetBody(b3ShapeId shapeId);
b3WorldId b3Shape_GetWorld(b3ShapeId shapeId);
bool b3Shape_IsSensor(b3ShapeId shapeId);
void b3Shape_SetName(b3ShapeId shapeId, const char * name);
const char * b3Shape_GetName(b3ShapeId shapeId);
void b3Shape_SetUserData(b3ShapeId shapeId, void * userData);
void * b3Shape_GetUserData(b3ShapeId shapeId);
void b3Shape_SetDensity(b3ShapeId shapeId, float density, bool updateBodyMass);
float b3Shape_GetDensity(b3ShapeId shapeId);
void b3Shape_SetFriction(b3ShapeId shapeId, float friction);
float b3Shape_GetFriction(b3ShapeId shapeId);
void b3Shape_SetRestitution(b3ShapeId shapeId, float restitution);
float b3Shape_GetRestitution(b3ShapeId shapeId);
void b3Shape_SetSurfaceMaterial(b3ShapeId shapeId, b3SurfaceMaterial surfaceMaterial);
b3SurfaceMaterial b3Shape_GetSurfaceMaterial(b3ShapeId shapeId);
int b3Shape_GetMeshMaterialCount(b3ShapeId shapeId);
void b3Shape_SetMeshMaterial(b3ShapeId shapeId, b3SurfaceMaterial surfaceMaterial, int index);
b3SurfaceMaterial b3Shape_GetMeshSurfaceMaterial(b3ShapeId shapeId, int index);
b3Filter b3Shape_GetFilter(b3ShapeId shapeId);
void b3Shape_SetFilter(b3ShapeId shapeId, b3Filter filter, bool invokeContacts);
void b3Shape_EnableSensorEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_AreSensorEventsEnabled(b3ShapeId shapeId);
void b3Shape_EnableContactEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_AreContactEventsEnabled(b3ShapeId shapeId);
void b3Shape_EnablePreSolveEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_ArePreSolveEventsEnabled(b3ShapeId shapeId);
void b3Shape_EnableHitEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_AreHitEventsEnabled(b3ShapeId shapeId);
b3WorldCastOutput b3Shape_RayCast(b3ShapeId shapeId, b3Pos origin, b3Vec3 translation);
b3Sphere b3Shape_GetSphere(b3ShapeId shapeId);
b3Capsule b3Shape_GetCapsule(b3ShapeId shapeId);
const b3HullData * b3Shape_GetHull(b3ShapeId shapeId);
b3Mesh b3Shape_GetMesh(b3ShapeId shapeId);
const b3HeightFieldData * b3Shape_GetHeightField(b3ShapeId shapeId);
const b3CompoundData * b3Shape_GetCompound(b3ShapeId shapeId);
void b3Shape_SetSphere(b3ShapeId shapeId, const b3Sphere * sphere);
void b3Shape_SetCapsule(b3ShapeId shapeId, const b3Capsule * capsule);
void b3Shape_SetHull(b3ShapeId shapeId, const b3HullData * hull);
void b3Shape_SetMesh(b3ShapeId shapeId, const b3MeshData * meshData, b3Vec3 scale);
int b3Shape_GetContactCapacity(b3ShapeId shapeId);
int b3Shape_GetContactData(b3ShapeId shapeId, b3ContactData * contactData, int capacity);
int b3Shape_GetSensorCapacity(b3ShapeId shapeId);
int b3Shape_GetSensorData(b3ShapeId shapeId, b3ShapeId * visitorIds, int capacity);
b3AABB b3Shape_GetAABB(b3ShapeId shapeId);
b3MassData b3Shape_ComputeMassData(b3ShapeId shapeId);
b3Vec3 b3Shape_GetClosestPoint(b3ShapeId shapeId, b3Vec3 target);
void b3Shape_ApplyWind(b3ShapeId shapeId, b3Vec3 wind, float drag, float lift, float maxSpeed, bool wake);
void b3DestroyJoint(b3JointId jointId, bool wakeAttached);
bool b3Joint_IsValid(b3JointId id);
b3JointType b3Joint_GetType(b3JointId jointId);
b3BodyId b3Joint_GetBodyA(b3JointId jointId);
b3BodyId b3Joint_GetBodyB(b3JointId jointId);
b3WorldId b3Joint_GetWorld(b3JointId jointId);
void b3Joint_SetLocalFrameA(b3JointId jointId, b3Transform localFrame);
b3Transform b3Joint_GetLocalFrameA(b3JointId jointId);
void b3Joint_SetLocalFrameB(b3JointId jointId, b3Transform localFrame);
b3Transform b3Joint_GetLocalFrameB(b3JointId jointId);
void b3Joint_SetCollideConnected(b3JointId jointId, bool shouldCollide);
bool b3Joint_GetCollideConnected(b3JointId jointId);
void b3Joint_SetUserData(b3JointId jointId, void * userData);
void * b3Joint_GetUserData(b3JointId jointId);
void b3Joint_WakeBodies(b3JointId jointId);
bool b3Joint_IsAwake(b3JointId jointId);
b3Vec3 b3Joint_GetConstraintForce(b3JointId jointId);
b3Vec3 b3Joint_GetConstraintTorque(b3JointId jointId);
float b3Joint_GetLinearSeparation(b3JointId jointId);
float b3Joint_GetAngularSeparation(b3JointId jointId);
void b3Joint_SetConstraintTuning(b3JointId jointId, float hertz, float dampingRatio);
void b3Joint_GetConstraintTuning(b3JointId jointId, float * hertz, float * dampingRatio);
void b3Joint_SetForceThreshold(b3JointId jointId, float threshold);
float b3Joint_GetForceThreshold(b3JointId jointId);
void b3Joint_SetTorqueThreshold(b3JointId jointId, float threshold);
float b3Joint_GetTorqueThreshold(b3JointId jointId);
b3JointId b3CreateParallelJoint(b3WorldId worldId, const b3ParallelJointDef * def);
void b3ParallelJoint_SetSpringHertz(b3JointId jointId, float hertz);
void b3ParallelJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3ParallelJoint_GetSpringHertz(b3JointId jointId);
float b3ParallelJoint_GetSpringDampingRatio(b3JointId jointId);
void b3ParallelJoint_SetMaxTorque(b3JointId jointId, float force);
float b3ParallelJoint_GetMaxTorque(b3JointId jointId);
b3JointId b3CreateDistanceJoint(b3WorldId worldId, const b3DistanceJointDef * def);
void b3DistanceJoint_SetLength(b3JointId jointId, float length);
float b3DistanceJoint_GetLength(b3JointId jointId);
void b3DistanceJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3DistanceJoint_IsSpringEnabled(b3JointId jointId);
void b3DistanceJoint_SetSpringForceRange(b3JointId jointId, float lowerForce, float upperForce);
void b3DistanceJoint_GetSpringForceRange(b3JointId jointId, float * lowerForce, float * upperForce);
void b3DistanceJoint_SetSpringHertz(b3JointId jointId, float hertz);
void b3DistanceJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3DistanceJoint_GetSpringHertz(b3JointId jointId);
float b3DistanceJoint_GetSpringDampingRatio(b3JointId jointId);
void b3DistanceJoint_EnableLimit(b3JointId jointId, bool enableLimit);
bool b3DistanceJoint_IsLimitEnabled(b3JointId jointId);
void b3DistanceJoint_SetLengthRange(b3JointId jointId, float minLength, float maxLength);
float b3DistanceJoint_GetMinLength(b3JointId jointId);
float b3DistanceJoint_GetMaxLength(b3JointId jointId);
float b3DistanceJoint_GetCurrentLength(b3JointId jointId);
void b3DistanceJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3DistanceJoint_IsMotorEnabled(b3JointId jointId);
void b3DistanceJoint_SetMotorSpeed(b3JointId jointId, float motorSpeed);
float b3DistanceJoint_GetMotorSpeed(b3JointId jointId);
void b3DistanceJoint_SetMaxMotorForce(b3JointId jointId, float force);
float b3DistanceJoint_GetMaxMotorForce(b3JointId jointId);
float b3DistanceJoint_GetMotorForce(b3JointId jointId);
b3JointId b3CreateMotorJoint(b3WorldId worldId, const b3MotorJointDef * def);
void b3MotorJoint_SetLinearVelocity(b3JointId jointId, b3Vec3 velocity);
b3Vec3 b3MotorJoint_GetLinearVelocity(b3JointId jointId);
void b3MotorJoint_SetAngularVelocity(b3JointId jointId, b3Vec3 velocity);
b3Vec3 b3MotorJoint_GetAngularVelocity(b3JointId jointId);
void b3MotorJoint_SetMaxVelocityForce(b3JointId jointId, float maxForce);
float b3MotorJoint_GetMaxVelocityForce(b3JointId jointId);
void b3MotorJoint_SetMaxVelocityTorque(b3JointId jointId, float maxTorque);
float b3MotorJoint_GetMaxVelocityTorque(b3JointId jointId);
void b3MotorJoint_SetLinearHertz(b3JointId jointId, float hertz);
float b3MotorJoint_GetLinearHertz(b3JointId jointId);
void b3MotorJoint_SetLinearDampingRatio(b3JointId jointId, float damping);
float b3MotorJoint_GetLinearDampingRatio(b3JointId jointId);
void b3MotorJoint_SetAngularHertz(b3JointId jointId, float hertz);
float b3MotorJoint_GetAngularHertz(b3JointId jointId);
void b3MotorJoint_SetAngularDampingRatio(b3JointId jointId, float damping);
float b3MotorJoint_GetAngularDampingRatio(b3JointId jointId);
void b3MotorJoint_SetMaxSpringForce(b3JointId jointId, float maxForce);
float b3MotorJoint_GetMaxSpringForce(b3JointId jointId);
void b3MotorJoint_SetMaxSpringTorque(b3JointId jointId, float maxTorque);
float b3MotorJoint_GetMaxSpringTorque(b3JointId jointId);
b3JointId b3CreateMoverJoint(b3WorldId worldId, const b3MoverJointDef * def);
void b3MoverJoint_SetLinearVelocity(b3JointId jointId, b3Vec3 velocity);
b3Vec3 b3MoverJoint_GetLinearVelocity(b3JointId jointId);
void b3MoverJoint_SetMaxVelocityForce(b3JointId jointId, float maxForce);
float b3MoverJoint_GetMaxVelocityForce(b3JointId jointId);
b3JointId b3CreatePogoJoint(b3WorldId worldId, const b3PogoJointDef * def);
void b3PogoJoint_SetRestLength(b3JointId jointId, float length);
float b3PogoJoint_GetRestLength(b3JointId jointId);
void b3PogoJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3PogoJoint_GetSpringHertz(b3JointId jointId);
void b3PogoJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3PogoJoint_GetSpringDampingRatio(b3JointId jointId);
void b3PogoJoint_SetMaxTensionForce(b3JointId jointId, float force);
float b3PogoJoint_GetMaxTensionForce(b3JointId jointId);
void b3PogoJoint_SetMaxCompressionForce(b3JointId jointId, float force);
float b3PogoJoint_GetMaxCompressionForce(b3JointId jointId);
void b3PogoJoint_SetNormal(b3JointId jointId, b3Vec3 normal);
b3Vec3 b3PogoJoint_GetNormal(b3JointId jointId);
float b3PogoJoint_GetCurrentLength(b3JointId jointId);
float b3PogoJoint_GetCurrentSpeed(b3JointId jointId);
float b3PogoJoint_GetImpulse(b3JointId jointId);
b3JointId b3CreateFilterJoint(b3WorldId worldId, const b3FilterJointDef * def);
b3JointId b3CreatePrismaticJoint(b3WorldId worldId, const b3PrismaticJointDef * def);
void b3PrismaticJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3PrismaticJoint_IsSpringEnabled(b3JointId jointId);
void b3PrismaticJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3PrismaticJoint_GetSpringHertz(b3JointId jointId);
void b3PrismaticJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3PrismaticJoint_GetSpringDampingRatio(b3JointId jointId);
void b3PrismaticJoint_SetTargetTranslation(b3JointId jointId, float targetTranslation);
float b3PrismaticJoint_GetTargetTranslation(b3JointId jointId);
void b3PrismaticJoint_EnableLimit(b3JointId jointId, bool enableLimit);
bool b3PrismaticJoint_IsLimitEnabled(b3JointId jointId);
float b3PrismaticJoint_GetLowerLimit(b3JointId jointId);
float b3PrismaticJoint_GetUpperLimit(b3JointId jointId);
void b3PrismaticJoint_SetLimits(b3JointId jointId, float lower, float upper);
void b3PrismaticJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3PrismaticJoint_IsMotorEnabled(b3JointId jointId);
void b3PrismaticJoint_SetMotorSpeed(b3JointId jointId, float motorSpeed);
float b3PrismaticJoint_GetMotorSpeed(b3JointId jointId);
void b3PrismaticJoint_SetMaxMotorForce(b3JointId jointId, float force);
float b3PrismaticJoint_GetMaxMotorForce(b3JointId jointId);
float b3PrismaticJoint_GetMotorForce(b3JointId jointId);
float b3PrismaticJoint_GetTranslation(b3JointId jointId);
float b3PrismaticJoint_GetSpeed(b3JointId jointId);
b3JointId b3CreateRevoluteJoint(b3WorldId worldId, const b3RevoluteJointDef * def);
void b3RevoluteJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3RevoluteJoint_IsSpringEnabled(b3JointId jointId);
void b3RevoluteJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3RevoluteJoint_GetSpringHertz(b3JointId jointId);
void b3RevoluteJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3RevoluteJoint_GetSpringDampingRatio(b3JointId jointId);
void b3RevoluteJoint_SetTargetAngle(b3JointId jointId, float targetRadians);
float b3RevoluteJoint_GetTargetAngle(b3JointId jointId);
float b3RevoluteJoint_GetAngle(b3JointId jointId);
void b3RevoluteJoint_EnableLimit(b3JointId jointId, bool enableLimit);
bool b3RevoluteJoint_IsLimitEnabled(b3JointId jointId);
float b3RevoluteJoint_GetLowerLimit(b3JointId jointId);
float b3RevoluteJoint_GetUpperLimit(b3JointId jointId);
void b3RevoluteJoint_SetLimits(b3JointId jointId, float lowerLimitRadians, float upperLimitRadians);
void b3RevoluteJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3RevoluteJoint_IsMotorEnabled(b3JointId jointId);
void b3RevoluteJoint_SetMotorSpeed(b3JointId jointId, float motorSpeed);
float b3RevoluteJoint_GetMotorSpeed(b3JointId jointId);
float b3RevoluteJoint_GetMotorTorque(b3JointId jointId);
void b3RevoluteJoint_SetMaxMotorTorque(b3JointId jointId, float torque);
float b3RevoluteJoint_GetMaxMotorTorque(b3JointId jointId);
b3JointId b3CreateSphericalJoint(b3WorldId worldId, const b3SphericalJointDef * def);
void b3SphericalJoint_EnableConeLimit(b3JointId jointId, bool enableLimit);
bool b3SphericalJoint_IsConeLimitEnabled(b3JointId jointId);
float b3SphericalJoint_GetConeLimit(b3JointId jointId);
void b3SphericalJoint_SetConeLimit(b3JointId jointId, float angleRadians);
float b3SphericalJoint_GetConeAngle(b3JointId jointId);
void b3SphericalJoint_EnableTwistLimit(b3JointId jointId, bool enableLimit);
bool b3SphericalJoint_IsTwistLimitEnabled(b3JointId jointId);
float b3SphericalJoint_GetLowerTwistLimit(b3JointId jointId);
float b3SphericalJoint_GetUpperTwistLimit(b3JointId jointId);
void b3SphericalJoint_SetTwistLimits(b3JointId jointId, float lowerLimitRadians, float upperLimitRadians);
float b3SphericalJoint_GetTwistAngle(b3JointId jointId);
void b3SphericalJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3SphericalJoint_IsSpringEnabled(b3JointId jointId);
void b3SphericalJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3SphericalJoint_GetSpringHertz(b3JointId jointId);
void b3SphericalJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3SphericalJoint_GetSpringDampingRatio(b3JointId jointId);
void b3SphericalJoint_SetTargetRotation(b3JointId jointId, b3Quat targetRotation);
b3Quat b3SphericalJoint_GetTargetRotation(b3JointId jointId);
void b3SphericalJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3SphericalJoint_IsMotorEnabled(b3JointId jointId);
void b3SphericalJoint_SetMotorVelocity(b3JointId jointId, b3Vec3 motorVelocity);
b3Vec3 b3SphericalJoint_GetMotorVelocity(b3JointId jointId);
b3Vec3 b3SphericalJoint_GetMotorTorque(b3JointId jointId);
void b3SphericalJoint_SetMaxMotorTorque(b3JointId jointId, float torque);
float b3SphericalJoint_GetMaxMotorTorque(b3JointId jointId);
b3JointId b3CreateWeldJoint(b3WorldId worldId, const b3WeldJointDef * def);
void b3WeldJoint_SetLinearHertz(b3JointId jointId, float hertz);
float b3WeldJoint_GetLinearHertz(b3JointId jointId);
void b3WeldJoint_SetLinearDampingRatio(b3JointId jointId, float dampingRatio);
float b3WeldJoint_GetLinearDampingRatio(b3JointId jointId);
void b3WeldJoint_SetAngularHertz(b3JointId jointId, float hertz);
float b3WeldJoint_GetAngularHertz(b3JointId jointId);
void b3WeldJoint_SetAngularDampingRatio(b3JointId jointId, float dampingRatio);
float b3WeldJoint_GetAngularDampingRatio(b3JointId jointId);
b3JointId b3CreateWheelJoint(b3WorldId worldId, const b3WheelJointDef * def);
void b3WheelJoint_EnableSuspension(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSuspensionEnabled(b3JointId jointId);
void b3WheelJoint_SetSuspensionHertz(b3JointId jointId, float hertz);
float b3WheelJoint_GetSuspensionHertz(b3JointId jointId);
void b3WheelJoint_SetSuspensionDampingRatio(b3JointId jointId, float dampingRatio);
float b3WheelJoint_GetSuspensionDampingRatio(b3JointId jointId);
void b3WheelJoint_EnableSuspensionLimit(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSuspensionLimitEnabled(b3JointId jointId);
float b3WheelJoint_GetLowerSuspensionLimit(b3JointId jointId);
float b3WheelJoint_GetUpperSuspensionLimit(b3JointId jointId);
void b3WheelJoint_SetSuspensionLimits(b3JointId jointId, float lower, float upper);
void b3WheelJoint_EnableSpinMotor(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSpinMotorEnabled(b3JointId jointId);
void b3WheelJoint_SetSpinMotorSpeed(b3JointId jointId, float speed);
float b3WheelJoint_GetSpinMotorSpeed(b3JointId jointId);
void b3WheelJoint_SetMaxSpinTorque(b3JointId jointId, float torque);
float b3WheelJoint_GetMaxSpinTorque(b3JointId jointId);
float b3WheelJoint_GetSpinSpeed(b3JointId jointId);
float b3WheelJoint_GetSpinTorque(b3JointId jointId);
void b3WheelJoint_EnableSteering(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSteeringEnabled(b3JointId jointId);
void b3WheelJoint_SetSteeringHertz(b3JointId jointId, float hertz);
float b3WheelJoint_GetSteeringHertz(b3JointId jointId);
void b3WheelJoint_SetSteeringDampingRatio(b3JointId jointId, float dampingRatio);
float b3WheelJoint_GetSteeringDampingRatio(b3JointId jointId);
void b3WheelJoint_SetMaxSteeringTorque(b3JointId jointId, float torque);
float b3WheelJoint_GetMaxSteeringTorque(b3JointId jointId);
void b3WheelJoint_EnableSteeringLimit(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSteeringLimitEnabled(b3JointId jointId);
float b3WheelJoint_GetLowerSteeringLimit(b3JointId jointId);
float b3WheelJoint_GetUpperSteeringLimit(b3JointId jointId);
void b3WheelJoint_SetSteeringLimits(b3JointId jointId, float lowerRadians, float upperRadians);
void b3WheelJoint_SetTargetSteeringAngle(b3JointId jointId, float radians);
float b3WheelJoint_GetTargetSteeringAngle(b3JointId jointId);
float b3WheelJoint_GetSteeringAngle(b3JointId jointId);
float b3WheelJoint_GetSteeringTorque(b3JointId jointId);
bool b3Contact_IsValid(b3ContactId id);
b3ContactData b3Contact_GetData(b3ContactId contactId);
```

Constantes escalares e nomes de constantes enum publicados pelo módulo:

```text
B3_AABB_MARGIN_FRACTION
B3_BOUNDARY_EDGE_ANGLE
B3_CHILD_POWER
B3_COMPOUND_VERSION
B3_CONTACT_MANIFOLD_COUNT_BUCKETS
B3_CONTACT_RECYCLE_ANGULAR_DISTANCE
B3_CONTACT_RECYCLE_DISTANCE
B3_DEFAULT_CATEGORY_BITS
B3_DEFAULT_MASK_BITS
B3_DEG_TO_RAD
B3_DYNAMIC_TREE_VERSION
B3_GRAPH_COLOR_COUNT
B3_GYROSCOPIC_ITERATIONS
B3_HEIGHT_FIELD_HOLE
B3_HEIGHT_FIELD_VERSION
B3_HUGE
B3_HULL_VERSION
B3_LINEAR_SLOP
B3_MAX_AABB_MARGIN
B3_MAX_CHILD_SHAPES
B3_MAX_HULL_EDGES
B3_MAX_HULL_FACES
B3_MAX_HULL_VERTICES
B3_MAX_MANIFOLD_POINTS
B3_MAX_RESTITUTION_ITERATIONS
B3_MAX_ROTATION
B3_MAX_SHAPES
B3_MAX_SHAPE_CAST_POINTS
B3_MAX_TASKS
B3_MAX_WORKERS
B3_MAX_WORLDS
B3_MESH_REST_OFFSET
B3_MESH_VERSION
B3_MIN_CAPSULE_LENGTH
B3_MIN_FRICTION_WEIGHT
B3_MIN_SCALE
B3_NULL_INDEX
B3_OVERLAP_SLOP
B3_PARALLEL_EDGE_TOL
B3_PI
B3_RAD_TO_DEG
B3_SHAPE_POWER
B3_SPECULATIVE_DISTANCE
B3_TIME_TO_SLEEP
b3_allConcaveEdges
b3_allFlatEdges
b3_backsideAxis
b3_bodyTypeCount
b3_capsuleShape
b3_closestPointsAxis
b3_colorAliceBlue
b3_colorAntiqueWhite
b3_colorAqua
b3_colorAquamarine
b3_colorAzure
b3_colorBeige
b3_colorBisque
b3_colorBlack
b3_colorBlanchedAlmond
b3_colorBlue
b3_colorBlueViolet
b3_colorBox2DBlue
b3_colorBox2DGreen
b3_colorBox2DRed
b3_colorBox2DYellow
b3_colorBrown
b3_colorBurlywood
b3_colorCadetBlue
b3_colorChartreuse
b3_colorChocolate
b3_colorCoral
b3_colorCornflowerBlue
b3_colorCornsilk
b3_colorCrimson
b3_colorCyan
b3_colorDarkBlue
b3_colorDarkCyan
b3_colorDarkGoldenRod
b3_colorDarkGray
b3_colorDarkGreen
b3_colorDarkKhaki
b3_colorDarkMagenta
b3_colorDarkOliveGreen
b3_colorDarkOrange
b3_colorDarkOrchid
b3_colorDarkRed
b3_colorDarkSalmon
b3_colorDarkSeaGreen
b3_colorDarkSlateBlue
b3_colorDarkSlateGray
b3_colorDarkTurquoise
b3_colorDarkViolet
b3_colorDeepPink
b3_colorDeepSkyBlue
b3_colorDimGray
b3_colorDodgerBlue
b3_colorFireBrick
b3_colorFloralWhite
b3_colorForestGreen
b3_colorFuchsia
b3_colorGainsboro
b3_colorGhostWhite
b3_colorGold
b3_colorGoldenRod
b3_colorGray
b3_colorGreen
b3_colorGreenYellow
b3_colorHoneyDew
b3_colorHotPink
b3_colorIndianRed
b3_colorIndigo
b3_colorIvory
b3_colorKhaki
b3_colorLavender
b3_colorLavenderBlush
b3_colorLawnGreen
b3_colorLemonChiffon
b3_colorLightBlue
b3_colorLightCoral
b3_colorLightCyan
b3_colorLightGoldenRodYellow
b3_colorLightGray
b3_colorLightGreen
b3_colorLightPink
b3_colorLightSalmon
b3_colorLightSeaGreen
b3_colorLightSkyBlue
b3_colorLightSlateGray
b3_colorLightSteelBlue
b3_colorLightYellow
b3_colorLime
b3_colorLimeGreen
b3_colorLinen
b3_colorMagenta
b3_colorMaroon
b3_colorMediumAquaMarine
b3_colorMediumBlue
b3_colorMediumOrchid
b3_colorMediumPurple
b3_colorMediumSeaGreen
b3_colorMediumSlateBlue
b3_colorMediumSpringGreen
b3_colorMediumTurquoise
b3_colorMediumVioletRed
b3_colorMidnightBlue
b3_colorMintCream
b3_colorMistyRose
b3_colorMoccasin
b3_colorNavajoWhite
b3_colorNavy
b3_colorOldLace
b3_colorOlive
b3_colorOliveDrab
b3_colorOrange
b3_colorOrangeRed
b3_colorOrchid
b3_colorPaleGoldenRod
b3_colorPaleGreen
b3_colorPaleTurquoise
b3_colorPaleVioletRed
b3_colorPapayaWhip
b3_colorPeachPuff
b3_colorPeru
b3_colorPink
b3_colorPlum
b3_colorPowderBlue
b3_colorPurple
b3_colorRebeccaPurple
b3_colorRed
b3_colorRosyBrown
b3_colorRoyalBlue
b3_colorSaddleBrown
b3_colorSalmon
b3_colorSandyBrown
b3_colorSeaGreen
b3_colorSeaShell
b3_colorSienna
b3_colorSilver
b3_colorSkyBlue
b3_colorSlateBlue
b3_colorSlateGray
b3_colorSnow
b3_colorSpringGreen
b3_colorSteelBlue
b3_colorTan
b3_colorTeal
b3_colorThistle
b3_colorTomato
b3_colorTurquoise
b3_colorViolet
b3_colorWheat
b3_colorWhite
b3_colorWhiteSmoke
b3_colorYellow
b3_colorYellowGreen
b3_compoundShape
b3_concaveEdge1
b3_concaveEdge2
b3_concaveEdge3
b3_concaveVertex
b3_debugMaterialDead
b3_debugMaterialDefault
b3_debugMaterialGlossy
b3_debugMaterialMatte
b3_debugMaterialMetallic
b3_debugMaterialSoft
b3_distanceJoint
b3_dynamicBody
b3_edgePairAxis
b3_faceAxisA
b3_faceAxisB
b3_featureEdge1
b3_featureEdge2
b3_featureEdge3
b3_featureHullFace
b3_featureNone
b3_featureTriangleFace
b3_featureVertex1
b3_featureVertex2
b3_featureVertex3
b3_filterJoint
b3_flatEdge1
b3_flatEdge2
b3_flatEdge3
b3_flatVertex
b3_heightShape
b3_hull2DExactMerge
b3_hull2DIndexOrder
b3_hull2DKeepCollinear
b3_hullShape
b3_invalidAxis
b3_inverseConcaveEdge1
b3_inverseConcaveEdge2
b3_inverseConcaveEdge3
b3_kinematicBody
b3_manualEdgePairAxis
b3_manualFaceAxisA
b3_manualFaceAxisB
b3_meshContactDeep
b3_meshContactHullFace
b3_meshContactSnapped
b3_meshShape
b3_motorJoint
b3_moverJoint
b3_parallelJoint
b3_pogoJoint
b3_prismaticJoint
b3_recQueryCastMover
b3_recQueryCastRay
b3_recQueryCastRayClosest
b3_recQueryCastShape
b3_recQueryCollideMover
b3_recQueryOverlapAABB
b3_recQueryOverlapShape
b3_revoluteJoint
b3_shapeTypeCount
b3_sphereShape
b3_sphericalJoint
b3_staticBody
b3_toiStateFailed
b3_toiStateHit
b3_toiStateOverlapped
b3_toiStateSeparated
b3_toiStateUnknown
b3_weldJoint
b3_wheelJoint
```

O módulo também expõe `box3d.get_constant(name)`, que retorna o valor da constante pelo nome ou `nil` quando não existe. Os tipos de identificadores, corpos, formas, juntas, contatos e eventos pertencem à versão Box3D incorporada.

## 10. Tipos, tabelas Lua e structs C

Os bindings aceitam os tipos C declarados pelas bibliotecas. Os tipos Raylib mais usados incluem `Vector2`, `Vector3`, `Vector4`, `Quaternion` (alias de `Vector4`), `Matrix`, `Color`, `Rectangle`, `Image`, `Texture2D`, `RenderTexture2D`, `Font`, `Camera2D`, `Camera3D`, `Ray`, `RayCollision`, `BoundingBox`, `Mesh`, `Material`, `Model`, `ModelAnimation`, `Shader`, `Sound`, `Music` e `AudioStream`.

Exemplos:

```lua
local position = Vector3(1, 2, 3)
local color = Color(240, 180, 60, 255)
local bounds = Rectangle(10, 20, 300, 120)

-- Tabelas Lua simples também são aceitas em muitos parâmetros struct:
DrawRectangleRec(bounds, color)
DrawCircleV({ x = 100, y = 80 }, 24, color)
```

O wrapper converte tabelas Lua para structs nos pontos em que a função espera um tipo compatível. Isso não significa que todos os parâmetros pointer/array/callback aceitem tabelas: siga a assinatura e os exemplos da biblioteca correspondente. Para structs retornadas por funções, os campos podem ser lidos diretamente.

## 11. Ciclo de vida e ownership de recursos

Recursos criados por funções `Load*` geralmente precisam de uma função `Unload*` correspondente. Exemplos:

| Recurso | Liberação típica |
|---|---|
| `Image` | `UnloadImage` |
| `Texture2D` | `UnloadTexture` |
| `RenderTexture2D` | `UnloadRenderTexture` |
| `Font` | `UnloadFont` |
| `Wave` | `UnloadWave` |
| `Sound` | `UnloadSound` |
| `Music` | `UnloadMusicStream` |
| `Shader` | `UnloadShader` |
| `Mesh` | `UnloadMesh` |
| `Model` | `UnloadModel` |
| `ModelAnimation` | `UnloadModelAnimations` |

Não libere o mesmo recurso duas vezes. Não use um recurso após sua liberação. Recursos gráficos devem ser criados/liberados enquanto o contexto gráfico correspondente estiver válido. Recursos de áudio dependem do dispositivo de áudio estar inicializado. Consulte a documentação Raylib para regras específicas de ownership de cada struct.

## 12. Como esta referência é mantida

O arquivo `app/src/main/cpp/tools/binding_manifest.json` define os headers públicos de Raylib, Box2D e Box3D que alimentam o gerador. `generate_lua_bindings.py` é o gerador oficial dos bindings. As declarações acima foram extraídas dos módulos gerados presentes na branch documentada.

Ao alterar a API:
1. atualize a declaração pública no header correspondente ou o wrapper Lua da Selene;
2. atualize o manifesto quando a superfície pública de uma biblioteca mudar;
3. execute o gerador e os testes do parser/binding;
4. atualize esta referência com as novas assinaturas, constantes, opções e diferenças de plataforma;
5. não documente símbolos internos de adaptadores como se fossem API Lua pública.

A camada Lua dos jogos usa os bindings públicos; FFI, JNI e detalhes dos adaptadores permanecem responsabilidade do Core.

