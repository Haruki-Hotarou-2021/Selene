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
| `selene.launcher` / `launcher` | Execução e gerenciamento de cenas do jogo |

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
