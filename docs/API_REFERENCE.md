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
local scenes = scenes -- global, selene.scenes e sel.scenes apontam para a mesma biblioteca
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
| `scenes.enable_history()` / `scenes.disable_history()` | Atalhos para ativar/desativar o histórico |\n| `scenes.set_orientation_isolation(boolean)` | Ativa/desativa o isolamento da orientação entre cenas |\n| `scenes.is_orientation_isolation_enabled()` | Consulta se o isolamento está ativo |

`scenes.replace(path)` substitui uma cena aberta por `scenes.push`; a cena raiz não é substituível por essa operação. `scenes.home()` encerra as cenas intermediárias e retorna ao contexto raiz do bootstrap.

A configuração inicial fica em `selene/config.lua`:

```lua
return {
    history = true,\n    exit_popup = true,\n    orientation_isolation = true,\n    default_orientation = "unspecified",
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
