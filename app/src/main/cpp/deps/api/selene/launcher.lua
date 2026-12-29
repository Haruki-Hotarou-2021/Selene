-- launcher.lua (v2)
-- Executa jogos Raylib completos (cada um com InitWindow, loop e CloseWindow)
-- por cima de um main.lua que também é um projeto Raylib.
--
-- Uso básico:
--   local launcher = require("launcher")   -- instala as proteções sozinho
--   InitWindow(1280, 720, "Launcher")
--   ... dentro do loop do main.lua:
--   launcher.run("games/pong/main.lua")    -- bloqueia até o jogo terminar
--   CloseWindow()
--
-- O Launcher protege operações globais/únicas e o ciclo de vida das cenas.
-- InitWindow repetido reutiliza a janela nativa, atualizando dimensões e título.
-- Os jogos filhos compartilham a janela e o contexto gráfico do processo.

-- Navegação (histórico de telas):
--   ESC / botão Voltar          -> abre o diálogo Sair / Voltar ao início / Ficar
--   ESC duplo                   -> fallback quando o jogo consome ESC
--   Shift+ESC (desktop)         -> força o diálogo
--   launcher.back()             -> volta para a tela anterior (para botões na UI)
--   launcher.run(path)          -> empilha uma nova tela
--   launcher.navigate(path)     -> troca a tela atual (sem empilhar)
--   launcher.home()             -> volta direto ao script principal
--   launcher.set_main(path)     -> define qual é o script principal
--
-- Funciona com as sintaxes rl.X(), sel.X(), selene.X() e X() global.

-- Reuso da mesma instância quando o módulo é carregado por require(), dofile()
-- ou por um chunk compilado com load(). Evita instalar wrappers duplicados.
local cached = package and package.loaded
local existing = cached and (cached["selene.launcher"] or cached["launcher"])
if type(existing) == "table" and existing._selene_launcher then
  return existing
end

local launcher = { _selene_launcher = true }

-- Funções nativas do runtime Selene, preservadas antes da instalação dos dispatchers.
local native_loaders = {
  dofile = dofile,
  require = require,
  load = load,
  loadfile = loadfile,
}
local loader_wrappers = {}
local pack = function(...) return { n = select("#", ...), ... } end
local unpack_values = unpack or table.unpack

-- Configurações editáveis ficam em selene/config.lua. Os demais valores
-- continuam com defaults internos e podem ser sobrescritos em runtime.
local file_config = {}
do
  local ok, value = pcall(native_loaders.require, "selene.config")
  if ok and type(value) == "table" then file_config = value end
end

local function configured_boolean(name, default)
  local value = file_config[name]
  if type(value) == "boolean" then return value end
  return default
end

launcher.config = {
  escape          = true, -- habilita o tratamento de ESC/Voltar na cena
  history         = configured_boolean("history", true),
  exit_popup      = configured_boolean("exit_popup", true),
  back_key        = true, -- botão Voltar do Android (KEY_BACK) também volta
  fps             = 60,   -- FPS restaurado se o pai nunca chamou SetTargetFPS
  isolate         = true, -- restaura _G e package.loaded depois de cada jogo
  chdir           = true, -- muda o diretório de trabalho para a pasta do jogo
  track_resources = true, -- descarrega texturas, sons etc. que o filho esquecer
  raw_frame       = false, -- DIAGNÓSTICO: BeginDrawing/EndDrawing vão direto para a Raylib
                           -- (sem medidor e sem ESC por EndDrawing)
  profile         = false, -- medidor de frames: true = avisa quando um frame passa de profile_ms,
                           -- "verbose" = também imprime um resumo por segundo (fps, pior frame)
  gc_step         = false, -- número (KB) = roda um passo do coletor de lixo por frame, no tempo
                           -- ocioso do EndDrawing (ex.: 8). Suaviza engasgos de GC; false = desligado
  profile_ms      = 120,  -- limite, em ms, para considerar um frame "lento"
}

local NAMES = { "rl", "sel", "selene", "raylib" } -- tabelas onde a Raylib pode estar
local KEY_NULL, KEY_BACK, KEY_ESCAPE = 0, 4, 256

-- Flags de janela que podem mudar com a janela aberta
-- (FULLSCREEN, RESIZABLE, UNDECORATED, VSYNC, ALWAYS_RUN, TOPMOST,
--  MOUSE_PASSTHROUGH, BORDERLESS_WINDOWED)
local RUNTIME_FLAGS = { 2, 4, 8, 64, 256, 4096, 16384, 32768 }

-- Sinal usado para desenrolar a pilha do filho (ESC, back, home, navigate)
local EXIT = setmetatable({}, { __tostring = function() return "launcher:exit" end })

-- Operações de bits (LuaJIT: bit; Lua 5.3+: operadores nativos)
local bitlib = rawget(_G, "bit")
local band = bitlib and bitlib.band or load("return function(a, b) return a & b end")()
local bor  = bitlib and bitlib.bor  or load("return function(a, b) return a | b end")()

-- Estado lógico da tela atual (pai ou filho)
local function new_ctx()
  return {
    w = nil, h = nil, title = nil, fps = nil,
    auto_size = false, -- Android surface controls dimensions when InitWindow(0, 0) is used
    exit_key = KEY_ESCAPE,
    window = false, audio = false,
    want_close = false, uses_wsc = false,
    pending_flags = 0,
    cursor_hidden = false, cursor_disabled = false, mouse_cursor = 0,
    orientation = nil, orientation_explicit = false,
  }
end

local state = {
  stack = {},           -- histórico: { path=, cfg=, mark=, main= } da mais antiga à atual
  cur = new_ctx(),      -- contexto da tela em execução (no pai = contexto raiz)
  window = false, audio = false, -- estado REAL da janela e do áudio
  quit = false,         -- o usuário clicou no X da janela
  consumed = nil,       -- tecla de saída já usada (não "vaza" para a tela anterior)
  drawing = false,
  frame = 0,            -- contador de frames (EndDrawing)
  esc_frame = -1,       -- último frame em que o ESC/Voltar foi consultado
  stats = { t = 0, frames = 0, max = 0, dbl_begin = 0, orphan_end = 0 }, -- medidor de frames
  main_path = "main.lua",
  history_enabled = launcher.config.history,
  unwind = nil,         -- quantas telas devem permanecer na pilha (back/home/navigate)
  nav = nil,            -- navegação pendente { level=, path=, opts= }
  open = {},            -- blocos Begin* abertos (indexado pelo End*)
  res = {},             -- recursos carregados pelo filho
}

local real, wrapped, guards, missing = {}, {}, {}, {}

-- Detecta o runtime Android para tratar InitWindow(0, 0).
local function is_mobile_runtime()
  local api = rawget(_G, "selene")
  local android = type(api) == "table" and rawget(api, "android")
  if type(android) ~= "table" or type(android.isAvailable) ~= "function" then return false end
  local ok, available = pcall(android.isAvailable)
  return ok and available == true
end

local function depth() return #state.stack end

local function top_cfg()
  local f = state.stack[#state.stack]
  return f and f.cfg
end

---------------------------------------------------------------------
-- Acesso à Raylib original (sem as proteções)
---------------------------------------------------------------------
local function targets()
  local t, seen = { _G }, { [_G] = true }
  local canonical = rawget(_G, "selene")
  for _, n in ipairs(NAMES) do
    local v = rawget(_G, n)
    if n == "raylib" and type(v) ~= "table" and type(canonical) == "table" then
      v = rawget(canonical, "raylib") or
        (package and package.loaded and package.loaded["raylib"])
    end
    if type(v) == "table" and not seen[v] then
      seen[v] = true
      t[#t + 1] = v
    end
  end
  return t
end

local function raw(name)
  local f = real[name]
  if f then return f end
  if missing[name] then return nil end -- função inexistente: não varre tudo a cada chamada
  for _, t in ipairs(targets()) do
    f = t[name]
    if type(f) == "function" and not wrapped[f] then
      real[name] = f
      return f
    end
  end
  missing[name] = true
end

local function call(name, ...)
  local f = raw(name)
  if f then return f(...) end
end

-- tempo em segundos (Raylib GetTime, ou os.clock se não existir)
local function now()
  local f = raw("GetTime")
  if f then return f() end
  return os.clock()
end

-- leitura segura de campos aninhados (v.a.b) em tabela, userdata ou cdata.
-- Sem criar closures/tabelas: pode ser chamada todo frame sem gerar lixo.
local function index(v, k) return v[k] end
local function get(v, ...)
  local x = v
  for i = 1, select("#", ...) do
    local ok, r = pcall(index, x, (select(i, ...)))
    if not ok or r == nil then return nil end
    x = r
  end
  return x
end

-- aceita Vector2 como tabela/cdata ({x=,y=}) ou como dois valores
local function vec2(a, b)
  if type(a) == "number" then return a, b end
  return get(a, "x"), get(a, "y")
end

---------------------------------------------------------------------
-- Janela
---------------------------------------------------------------------
local function monitor_size()
  local m = call("GetCurrentMonitor") or 0
  local mw, mh = call("GetMonitorWidth", m), call("GetMonitorHeight", m)
  if mw and mh and mw > 0 and mh > 0 then return mw, mh end
end

local function android_runtime()
  local platform = rawget(_G, "__selene_platform")
  return platform == "android" or is_mobile_runtime()
end

local function apply_initwindow_size(w, h)
  local c = state.cur
  local auto = type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0

  if android_runtime() then
    -- A janela nativa já foi criada pelo init.lua. No Android, InitWindow()
    -- dentro de um jogo é somente um wrapper: atualiza as dimensões gráficas
    -- através de SetWindowSize(), sem solicitar ou inferir orientação.
    c.auto_size = auto
    if not auto then
      call("SetWindowSize", w, h)
      c.w, c.h = w, h
    else
      local current_w = call("GetScreenWidth")
      local current_h = call("GetScreenHeight")
      c.w, c.h = current_w or w, current_h or h
    end
    return
  end

  if auto then
    local mw, mh = monitor_size()
    if not mw then
      error("launcher: não foi possível determinar a resolução do monitor para InitWindow(0, 0)", 3)
    end
    w, h = mw, mh
  end

  local current_w = call("GetScreenWidth")
  local current_h = call("GetScreenHeight")
  if current_w ~= w or current_h ~= h then
    call("SetWindowSize", w, h)
  end
  c.w, c.h = w, h
end

local function apply_initwindow_title(title)
  if title == nil then return end
  local c = state.cur
  -- Evita chamadas repetidas à API nativa de título, especialmente no Android.
  if c.title ~= title then
    call("SetWindowTitle", title)
    c.title = title
  end
end

local function apply_flags(flags)
  flags = flags or 0
  for _, b in ipairs(RUNTIME_FLAGS) do
    if band(flags, b) ~= 0 and not call("IsWindowState", b) then
      pcall(call, "SetWindowState", b)
    end
  end
end

local function snapshot_flags()
  local m = 0
  for _, b in ipairs(RUNTIME_FLAGS) do
    if call("IsWindowState", b) then m = bor(m, b) end
  end
  return m
end

local function restore_flags(saved)
  for _, b in ipairs(RUNTIME_FLAGS) do
    local was = band(saved, b) ~= 0
    local now = call("IsWindowState", b) and true or false
    if was and not now then
      pcall(call, "SetWindowState", b)
    elseif now and not was then
      pcall(call, "ClearWindowState", b)
    end
  end
end

-- ESC fica 0 na Raylib real enquanto há filho (o launcher trata a saída)
local function apply_exit_key()
  local cfg = top_cfg()
  if cfg and cfg.escape then
    call("SetExitKey", KEY_NULL)
  else
    call("SetExitKey", state.cur.exit_key)
  end
end

function guards.InitWindow(w, h, title)
  local c = state.cur

  if depth() == 0 and not (state.window or call("IsWindowReady")) then
    -- Primeira e única criação da janela nativa do processo.
    local platform = rawget(_G, "__selene_platform")
    local android_runtime = platform == "android" or is_mobile_runtime()
    if not android_runtime and
       (type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0) then
      local mw, mh = monitor_size()
      if not mw then
        error("launcher: não foi possível determinar a resolução do monitor para InitWindow(0, 0)", 2)
      end
      w, h = mw, mh
    end

    call("InitWindow", w, h, title)
    state.window, c.window = true, true
    c.auto_size = android_runtime and
      (type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0) or false
    c.w = call("GetScreenWidth") or w
    c.h = call("GetScreenHeight") or h
    c.title = title
    -- Mantém a configuração gráfica inicial coerente com SetWindowSize().
    -- A orientação é controlada exclusivamente por selene.android.
    return
  end

  -- A janela já existe. Reproduz os efeitos públicos de InitWindow,
  -- mas preserva a janela/contexto e os dispositivos globais do processo.
  if not c.window then
    c.window = true
    c.want_close = false
  end

  apply_flags(c.pending_flags)
  c.pending_flags = 0
  apply_initwindow_size(w, h)
  apply_initwindow_title(title)
end

function guards.CloseWindow()
  local c = state.cur
  if depth() == 0 then
    if state.window or call("IsWindowReady") then call("CloseWindow") end
    state.window, c.window = false, false
  else
    c.window = false
    c.want_close = true
  end
end

function guards.IsWindowReady()
  if depth() == 0 then return call("IsWindowReady") end
  return state.cur.window and true or false
end

-- tecla de saída pressionada neste frame? (marca a tecla como "consumida")
local function key_hit(k)
  if state.consumed ~= k and call("IsKeyPressed", k) then
    state.consumed = k
    return true
  end
  return false
end

local function exit_pressed(c)
  local cfg = top_cfg()
  if not cfg or not cfg.escape or c.exit_key == KEY_NULL then return false end
  -- o estado das teclas só muda no EndDrawing: uma consulta por frame basta
  if state.esc_frame == state.frame then return false end
  local pressed = key_hit(c.exit_key) or (cfg.back_key and key_hit(KEY_BACK))
  if pressed then return true end
  state.esc_frame = state.frame
  return false
end

function guards.WindowShouldClose()
  local poll = rawget(_G, "poll_events")
  if type(poll) == "function" then pcall(poll) end
  if depth() == 0 then
    local closing = call("WindowShouldClose")
    if closing and not state.close_event_sent then
      state.close_event_sent = true
      local emit = rawget(_G, "emit_event")
      if type(emit) == "function" then pcall(emit, "close") end
    end
    return closing
  end
  local c = state.cur
  c.uses_wsc = true
  if c.want_close then return true end
  if call("WindowShouldClose") then -- botão X da janela: encerra tudo
    if not state.close_event_sent then state.close_event_sent = true; local emit = rawget(_G, "emit_event"); if type(emit) == "function" then pcall(emit, "close") end end
    state.quit, c.want_close = true, true
    state.unwind = 0
    return true
  end
  -- Capture without consuming: the game must still receive its ESC event.
  if not state.escape_requested then
    local cfg = top_cfg()
    local escape = cfg and cfg.escape and c.exit_key ~= KEY_NULL and call("IsKeyPressed", c.exit_key)
    local back = cfg and cfg.escape and cfg.back_key and call("IsKeyPressed", KEY_BACK)
    if escape or back then state.escape_requested = true end
  end
  return false
end

function guards.SetExitKey(key)
  state.cur.exit_key = key or KEY_NULL
  apply_exit_key()
end

-- SetConfigFlags só vale antes do InitWindow real. No filho: guarda as
-- flags e aplica (as que podem mudar em tempo de execução) no InitWindow.
function guards.SetConfigFlags(flags)
  local c = state.cur
  if depth() == 0 and not (state.window or call("IsWindowReady")) then
    return call("SetConfigFlags", flags)
  end
  -- SetConfigFlags só pode ser aplicado antes do InitWindow real.
  -- Depois disso, guardamos e aplicamos apenas as flags mutáveis.
  if c.window or depth() == 0 then
    apply_flags(flags)
  else
    c.pending_flags = flags or 0
  end
end

function guards.SetTargetFPS(fps)
  local c = state.cur
  if c.fps == fps then return end
  c.fps = fps
  call("SetTargetFPS", fps)
end

---------------------------------------------------------------------
-- Teclas: a tecla que acabou de fechar o filho não vaza para a tela anterior
---------------------------------------------------------------------
guards.GetKeyPressed = function(...)
  local key = call("GetKeyPressed", ...)
  if depth() > 0 and key == KEY_ESCAPE then state.game_escape_seen = true end
  return key
end

for _, name in ipairs({ "IsKeyPressed", "IsKeyPressedRepeat", "IsKeyReleased", "IsKeyDown" }) do
  guards[name] = function(key, ...)
    if state.consumed ~= nil and key == state.consumed then return false end
    local result = call(name, key, ...)
    if depth() > 0 and result and (key == KEY_ESCAPE or key == KEY_BACK)
      and (name == "IsKeyPressed" or name == "IsKeyPressedRepeat" or name == "IsKeyDown") then
      state.game_escape_seen = true
    end
    return result
  end
end

---------------------------------------------------------------------
-- Cursor
---------------------------------------------------------------------
function guards.ShowCursor()    state.cur.cursor_hidden = false;   call("ShowCursor") end
function guards.HideCursor()    state.cur.cursor_hidden = true;    call("HideCursor") end
function guards.EnableCursor()  state.cur.cursor_disabled = false; call("EnableCursor") end
function guards.DisableCursor() state.cur.cursor_disabled = true;  call("DisableCursor") end
function guards.SetMouseCursor(k) state.cur.mouse_cursor = k or 0; call("SetMouseCursor", k) end

---------------------------------------------------------------------
-- Áudio
---------------------------------------------------------------------
-- CloseAudioDevice no filho: silencia o que ele tocou (o descarregamento
-- continua com o filho ou com o launcher, sem liberar nada duas vezes)
local function silence_child_audio()
  local f = state.stack[#state.stack]
  for i = #state.res, (f and f.mark or 0) + 1, -1 do
    local r = state.res[i]
    if r.unload == "UnloadSound" or r.unload == "UnloadSoundAlias" then
      pcall(call, "StopSound", r.value)
    elseif r.unload == "UnloadMusicStream" then
      pcall(call, "StopMusicStream", r.value)
    end
  end
end

function guards.InitAudioDevice()
  local c = state.cur
  -- O dispositivo de áudio também é global ao processo: nunca inicializar
  -- novamente enquanto a instância real já estiver pronta.
  if not call("IsAudioDeviceReady") then call("InitAudioDevice") end
  state.audio, c.audio = true, true
end

function guards.CloseAudioDevice()
  local c = state.cur
  if depth() == 0 then
    if call("IsAudioDeviceReady") then call("CloseAudioDevice") end
    state.audio, c.audio = false, false
  else
    c.audio = false
    silence_child_audio()
  end
end

function guards.IsAudioDeviceReady()
  if depth() == 0 then return call("IsAudioDeviceReady") end
  return (state.cur.audio and call("IsAudioDeviceReady")) and true or false
end

---------------------------------------------------------------------
-- Desenho e blocos Begin*/End*
---------------------------------------------------------------------
-- Medidor de frame lento: se um frame passa de config.profile_ms, imprime
-- quanto tempo foi gasto em cada fase (lógica, desenho e EndDrawing)
-- e o uso de memória Lua. Mostra se o travamento vem do jogo, da GPU/swap
-- ou do coletor de lixo. Desligue com launcher.config.profile = false.
local function profile_frame(t1, t2)
  local t3 = now()
  local t0, prev = state.t0, state.prev_end
  state.prev_end = t3
  if not (t0 and prev) then return end
  local total = (t3 - prev) * 1000

  -- resumo por segundo (profile = "verbose")
  local st = state.stats
  st.frames = st.frames + 1
  if total > st.max then st.max = total end
  if launcher.config.profile == "verbose" and t3 - st.t >= 1 then
    print(("[launcher] %d frames/s | pior frame %.0f ms | Begin sem End: %d, End sem Begin: %d | Lua %.1f MB"):format(
      st.frames, st.max, st.dbl_begin, st.orphan_end, collectgarbage("count") / 1024))
    st.t, st.frames, st.max = t3, 0, 0
  end

  if total < launcher.config.profile_ms or t3 - (state.last_log or -10) < 1 then return end
  state.last_log = t3
  print(("[launcher] frame lento %.0f ms | lógica %.0f, desenho %.0f, EndDrawing %.0f | Lua %.1f MB, recursos %d"):format(
    total, (t0 - prev) * 1000, (t1 - t0) * 1000, (t3 - t2) * 1000,
    collectgarbage("count") / 1024, #state.res))
end

local function end_frame()
  local prof = launcher.config.profile
  local t1, t2
  -- O EndDrawing espera o fim do frame (SetTargetFPS): o tempo ocioso dele é
  -- o melhor momento para um pedacinho do coletor de lixo (config.gc_step).
  local gc = launcher.config.gc_step
  if gc then collectgarbage("step", gc) end
  if prof then t1 = now() end
  state.drawing = false
  call("EndDrawing")
  if prof then t2 = now() end
  state.consumed = nil -- novo poll de eventos: a tecla consumida já passou
  state.frame = state.frame + 1
  if prof then profile_frame(t1, t2) end
end

function guards.BeginDrawing()
  if launcher.config.raw_frame then
    state.drawing = true
    return call("BeginDrawing")
  end
  if state.drawing then
    -- frame anterior nunca terminou: a imagem desse frame se perde na tela
    local st = state.stats
    st.dbl_begin = st.dbl_begin + 1
    if st.dbl_begin == 1 then
      print("[launcher] aviso: BeginDrawing chamado sem EndDrawing no frame anterior (frames perdidos)")
    end
  end
  state.drawing = true
  if launcher.config.profile then state.t0 = now() end
  call("BeginDrawing")
end

-- Finish the Android Activity through its Java lifecycle bridge. Closing
-- Raylib's native window directly while NativeActivity owns the render thread
-- can strand the process on a black surface. Desktop keeps normal window exit.
local function request_application_exit()
  local api = rawget(_G, "selene")
  local android = type(api) == "table" and rawget(api, "android")
  if rawget(_G, "__selene_platform") == "android" then
    if type(android) == "table" and type(android.exitApplication) == "function" then
      local ok, result = pcall(android.exitApplication, false)
      if ok and result then return true end
    end
    -- Never destroy NativeActivity's Raylib window as a fallback.
    return false
  end
  pcall(call, "SetWindowShouldClose", true)
  return true
end

-- Filho com loop próprio que nunca chama WindowShouldClose também
-- precisa obedecer ao ESC: encerra desenrolando a pilha dele.
local function show_exit_dialog()
  local white = {r=245,g=248,b=255,a=255}
  local last_touch_x, last_touch_y = -1, -1
  local background_texture = nil
  local image_ok, image = pcall(call, "LoadImageFromScreen")
  if image_ok and image then
    local texture_ok, texture = pcall(call, "LoadTextureFromImage", image)
    pcall(call, "UnloadImage", image)
    if texture_ok then background_texture = texture end
  end
  local function finish(action)
    if background_texture then pcall(call, "UnloadTexture", background_texture) end
    return action
  end
  local function inside(x, y, r)
    return x >= r.x and y >= r.y and x <= r.x + r.w and y <= r.y + r.h
  end
  local function draw_button(r, label, color)
    call("DrawRectangle", r.x, r.y, r.w, r.h, color)
    local tw = call("MeasureText", label, 22) or (#label * 12)
    call("DrawText", label, math.floor(r.x + (r.w - tw) / 2),
      math.floor(r.y + (r.h - 22) / 2), 22, white)
  end

  local touch_was_down = false
  while true do
    local pump = rawget(_G, "__selene_core_pump")
    if type(pump) == "function" then pcall(pump) end
    local w, h = call("GetScreenWidth") or 800, call("GetScreenHeight") or 600
    local scale = math.max(0.75, math.min(1.25, math.min(w / 420, h / 720)))
    local bw = math.min(w - 40, 420 * scale)
    local bh, gap = math.max(48, 54 * scale), math.max(10, 14 * scale)
    local total = bh * 3 + gap * 2
    local x, y = (w - bw) / 2, (h - total) / 2 + 28 * scale
    local buttons = {
      { x=x, y=y, w=bw, h=bh, action="quit", label="Sair", color={r=180,g=62,b=68,a=255} },
      { x=x, y=y+bh+gap, w=bw, h=bh, action="home", label="Voltar ao início", color={r=58,g=104,b=166,a=255} },
      { x=x, y=y+(bh+gap)*2, w=bw, h=bh, action="stay", label="Ficar", color={r=65,g=76,b=96,a=255} },
    }
    call("BeginDrawing")
    local black = {r=0,g=0,b=0,a=255}
    if background_texture then
      call("DrawTexture", background_texture, 0, 0, white)
    else
      call("ClearBackground", black)
    end
    call("DrawRectangle", 0, 0, w, h, {r=0,g=0,b=0,a=190})
    local card_w, card_h = bw + 28 * scale, total + 112 * scale
    local cx, cy = (w-card_w)/2, (h-card_h)/2
    call("DrawRectangle", cx, cy, card_w, card_h, {r=26,g=34,b=54,a=255})
    local title = "Deseja sair do jogo?"
    local tw = call("MeasureText", title, 24) or 240
    call("DrawText", title, math.floor((w-tw)/2), math.floor(cy+24*scale), 24, white)
    for i=1,#buttons do draw_button(buttons[i], buttons[i].label, buttons[i].color) end
    call("EndDrawing")

    local mx, my = call("GetMouseX") or -1, call("GetMouseY") or -1
    local click = call("IsMouseButtonReleased", 0) == true
    local touch_count = call("GetTouchPointCount") or 0
    local touch_down = touch_count > 0
    if touch_down then
      local p, py_value = call("GetTouchPosition", 0)
      local px, py = vec2(p, py_value)
      if px and py then
        mx, my = px, py
        last_touch_x, last_touch_y = px, py
      end
    elseif touch_was_down then
      mx, my = last_touch_x, last_touch_y
    end
    if touch_was_down and not touch_down then click = true end
    touch_was_down = touch_down
    if click then
      for i=1,#buttons do
        if inside(mx, my, buttons[i]) then return finish(buttons[i].action) end
      end
    end
    if call("IsKeyPressed", KEY_ESCAPE) or call("IsKeyPressed", KEY_BACK) then return finish("stay") end
    if call("WindowShouldClose") then return finish("quit") end
  end
end

function guards.EndDrawing()
  if launcher.config.raw_frame then
    state.drawing = false
    return call("EndDrawing")
  end
  if not state.drawing then
    local st = state.stats
    st.orphan_end = st.orphan_end + 1
    if st.orphan_end == 1 then
      print("[launcher] aviso: EndDrawing chamado sem BeginDrawing (desenho fora do frame)")
    end
  end
  if depth() == 0 then end_frame(); return end
  local c = state.cur
  if c.want_close then end_frame(); return end

  local cfg = top_cfg()
  local requested = state.escape_requested
  if not requested and not c.uses_wsc then requested = exit_pressed(c) end
  local game_used = state.game_escape_seen == true
  local shift = call("IsKeyDown", 340) or call("IsKeyDown", 344)
  local forced = shift and call("IsKeyPressed", KEY_ESCAPE) or false

  end_frame()
  state.escape_requested = false
  state.game_escape_seen = false

  if requested and cfg and cfg.escape then
    local t = now()
    if not game_used or forced or (state.last_game_escape and t - state.last_game_escape <= 1.2) then
      state.last_game_escape = nil

      -- Com histórico ativo, ESC apenas desenrola uma tela por vez.
      -- O diálogo só aparece quando não existe mais uma tela anterior
      -- (normalmente, quando main_path é a única entrada restante).
      if launcher.is_history_enabled() then
        local current = state.stack[#state.stack]
        if depth() > 1 or not (current and current.main) then
          c.want_close = true
          error(EXIT, 0)
        end
      end

      if launcher.config.exit_popup then
        local choice = show_exit_dialog()
        if choice == "home" then
          state.unwind = 0
          c.want_close = true
          error(EXIT, 0)
        elseif choice == "quit" then
          state.quit = true
          state.unwind = 0
          request_application_exit()
          c.want_close = true
          error(EXIT, 0)
        else
          -- "Ficar" não pode deixar um unwind pendente, especialmente
          -- quando o histórico está desativado.
          state.unwind = nil
        end
      else
        state.quit = true
        state.unwind = 0
        request_application_exit()
        c.want_close = true
        error(EXIT, 0)
      end
    else
      state.last_game_escape = t
    end
  end
end

-- ordem de fechamento dos blocos que o filho deixar abertos
local BLOCKS = {
  { "BeginScissorMode", "EndScissorMode" },
  { "BeginBlendMode", "EndBlendMode" },
  { "BeginShaderMode", "EndShaderMode" },
  { "BeginMode3D", "EndMode3D" },
  { "BeginMode2D", "EndMode2D" },
  { "BeginTextureMode", "EndTextureMode" },
}

for _, pair in ipairs(BLOCKS) do
  local b, e = pair[1], pair[2]
  guards[b] = function(...)
    state.open[e] = (state.open[e] or 0) + 1
    return call(b, ...)
  end
  guards[e] = function(...)
    state.open[e] = math.max(0, (state.open[e] or 0) - 1)
    return call(e, ...)
  end
end

---------------------------------------------------------------------
-- Rastreamento de recursos (o que o filho não descarregar é
-- descarregado pelo launcher quando o jogo terminar)
---------------------------------------------------------------------
local LOADERS = {
  UnloadTexture       = { "LoadTexture", "LoadTextureFromImage", "LoadTextureCubemap" },
  UnloadRenderTexture = { "LoadRenderTexture" },
  UnloadFont          = { "LoadFont", "LoadFontEx", "LoadFontFromImage", "LoadFontFromMemory" },
  UnloadSound         = { "LoadSound", "LoadSoundFromWave" },
  UnloadSoundAlias    = { "LoadSoundAlias" },
  UnloadMusicStream   = { "LoadMusicStream", "LoadMusicStreamFromMemory" },
  UnloadWave          = { "LoadWave", "LoadWaveFromMemory" },
  UnloadImage         = { "LoadImage", "LoadImageFromTexture" },
  UnloadModel         = { "LoadModel", "LoadModelFromMesh" },
  UnloadShader        = { "LoadShader", "LoadShaderFromMemory" },
}

-- identificador estável de um recurso (nil = não dá para rastrear com segurança)
local function key_of(v)
  local t = type(v)
  if t ~= "table" and t ~= "userdata" and t ~= "cdata" then return nil end
  local id = get(v, "id")
  if id ~= nil and id ~= 0 then return "id:" .. tostring(id) end
  local tid = get(v, "texture", "id")
  if tid ~= nil and tid ~= 0 then return "tid:" .. tostring(tid) end
  local sb = get(v, "stream", "buffer")
  if sb ~= nil then return "sb:" .. tostring(sb) end
  local m = get(v, "meshes")
  if m ~= nil then return "mesh:" .. tostring(m) end
  local d = get(v, "data")
  if d ~= nil then return "data:" .. tostring(d) end
  if t ~= "cdata" then return "obj:" .. tostring(v) end
end

local function track(unload, value)
  local k = key_of(value)
  if k then
    state.res[#state.res + 1] = { unload = unload, key = unload .. "|" .. k, value = value }
  end
end

local function untrack(unload, value)
  local k = key_of(value)
  if not k then return end
  k = unload .. "|" .. k
  for i = #state.res, 1, -1 do
    if state.res[i].key == k then table.remove(state.res, i); return end
  end
end

for unload, loaders in pairs(LOADERS) do
  for _, name in ipairs(loaders) do
    guards[name] = function(...)
      local r = call(name, ...)
      if depth() > 0 and launcher.config.track_resources then track(unload, r) end
      return r
    end
  end
  guards[unload] = function(v, ...)
    if depth() > 0 then untrack(unload, v) end
    return call(unload, v, ...)
  end
end

for _, g in pairs(guards) do wrapped[g] = true end

---------------------------------------------------------------------
-- Instalação das proteções em _G, rl, sel e selene (idempotente)
---------------------------------------------------------------------
function launcher.install()
  for k in pairs(missing) do missing[k] = nil end
  for name, guard in pairs(guards) do
    for _, t in ipairs(targets()) do
      local f = t[name]
      if type(f) == "function" and not wrapped[f] then
        real[name] = real[name] or f
        -- raylib é um módulo read-only por metatable; rawset é necessário
        -- para que raylib.InitWindow também passe pelo gerenciador.
        if t == rawget(_G, "raylib")
          or (type(rawget(_G, "selene")) == "table" and t == rawget(rawget(_G, "selene"), "raylib"))
          or (package and package.loaded and t == package.loaded["raylib"]) then
          rawset(t, name, guard)
        else
          pcall(function() t[name] = guard end)
        end
      end
    end
  end

  -- Cada contexto (main.lua e cada jogo) mantém sua própria orientação.
  -- O hook fica dentro da API Android, assim também captura aliases como
  -- portrait(), sensorOrientation(), set_orientation() e unlockOrientation().
  local api = rawget(_G, "selene")
  local android = type(api) == "table" and rawget(api, "android")
  if type(android) == "table" then
    -- Capture the Activity orientation inherited from AndroidManifest before
    -- any child scene can override it. The physical display rotation is not
    -- interchangeable with SCREEN_ORIENTATION.
    if depth() == 0 and state.cur.orientation == nil
      and type(android.getRequestedOrientation) == "function" then
      local ok, value = pcall(android.getRequestedOrientation)
      if ok and type(value) == "number" and value >= 0 and value <= 15 then
        state.cur.orientation = value
      end
    end

    android._onOrientationChanged = function(value)
      state.cur.orientation = value
      if not state.setting_initwindow_orientation then
        state.cur.orientation_explicit = true
      end
    end
    android._onDefaultOrientationChanged = function(value)
      state.cur.default_orientation = value
      state.cur.orientation_explicit = true
    end
    android._onGetDefaultOrientation = function()
      return state.cur.default_orientation
    end
  end

  -- Integra os carregadores Lua ao Launcher sem exigir require("launcher")
  -- nos projetos. O main.lua raiz é o único dofile executado diretamente
  -- pelo bootstrap; os demais scripts entram no histórico automaticamente.
  if not loader_wrappers.dofile then
    loader_wrappers.dofile = function(filename, opts)
      if depth() == 0 and filename == state.main_path then
        return native_loaders.dofile(filename)
      end
      if depth() > 0 then
        return native_loaders.dofile(filename)
      end

      local ok, err, result = launcher.run(filename, opts or {})
      if not ok then error(err, 2) end
      if result then return unpack_values(result, 1, result.n) end
    end

    loader_wrappers.require = function(name)
      -- Dependências de um jogo são carregadas normalmente dentro da cena.
      if depth() > 0 then return native_loaders.require(name) end

      local result
      local ok, err = launcher.run(function()
        result = native_loaders.require(name)
      end, { isolate = false, chdir = false, name = name })
      if not ok then error(err, 2) end
      return result
    end

    local function wrap_chunk(chunk, opts)
      if type(chunk) ~= "function" then return chunk end
      return function(...)
        if depth() > 0 then return chunk(...) end
        local args = { n = select("#", ...), ... }
        local result
        local ok, err = launcher.run(function()
          result = pack(chunk(unpack_values(args, 1, args.n)))
        end, opts or { isolate = false, chdir = false })
        if not ok then error(err, 2) end
        if result then return unpack_values(result, 1, result.n) end
      end
    end

    loader_wrappers.load = function(...)
      local chunk, err = native_loaders.load(...)
      if not chunk then return nil, err end
      local chunk_name = select(2, ...)
      return wrap_chunk(chunk, { name = chunk_name or "<chunk>", isolate = false, chdir = false })
    end

    loader_wrappers.loadfile = function(...)
      local filename = select(1, ...)
      local chunk, err = native_loaders.loadfile(...)
      if not chunk then return nil, err end
      return wrap_chunk(chunk, { name = filename, source_path = filename, isolate = false })
    end
  end

  _G.dofile = loader_wrappers.dofile
  _G.require = loader_wrappers.require
  _G.load = loader_wrappers.load
  _G.loadfile = loader_wrappers.loadfile
end

---------------------------------------------------------------------
-- Internos de run()
---------------------------------------------------------------------
local function shallow_copy(t)
  local c = {}
  for k, v in pairs(t) do c[k] = v end
  return c
end

local function restore(target, snapshot, keep)
  local keys = {}
  for k in pairs(target) do keys[#keys + 1] = k end
  for _, k in ipairs(keys) do
    if snapshot[k] == nil and not (keep and keep[k]) then target[k] = nil end
  end
  for k, v in pairs(snapshot) do
    if target[k] ~= v then target[k] = v end
  end
end

-- Fecha tudo que o filho deixou aberto e devolve a Raylib ao estado da
-- tela anterior (`saved` = contexto dela; state.cur já aponta para ele)
local function cleanup_child(mark, open0, saved, snap, cfg)
  -- 1. blocos Begin* que ficaram abertos
  for _, pair in ipairs(BLOCKS) do
    local e = pair[2]
    while (state.open[e] or 0) > (open0[e] or 0) do
      state.open[e] = state.open[e] - 1
      pcall(call, e)
    end
  end
  -- 2. frame que ficou aberto
  if state.drawing then pcall(end_frame); state.drawing = false end

  -- 3. recursos que o filho não descarregou (do mais novo para o mais antigo)
  for i = #state.res, mark + 1, -1 do
    local r = state.res[i]
    state.res[i] = nil
    pcall(call, r.unload, r.value)
  end

  -- 4. Restaura o estado visual pertencente à cena anterior. InitWindow
  -- do filho pode ter alterado dimensões/orientação e título.
  restore_flags(snap.flags)
  if android_runtime() then
    -- Restaura exatamente o modo Android anterior (portrait, sensor,
    -- full_sensor etc.). Inferir apenas pela proporção perde essas opções.
    local api = rawget(_G, "selene")
    local android = type(api) == "table" and rawget(api, "android")
    if type(android) == "table" and type(android.setOrientation) == "function" then
      -- nil significa que o contexto pai não definiu orientação própria:
      -- restaura UNSPECIFIED (padrão do Android), nunca herda a do jogo filho.
      pcall(android.setOrientation, saved.orientation or 8)
    end

    -- O contexto pai usa a superfície Android como resolução lógica.
    -- Não restaure saved.w/saved.h: eles podem pertencer à orientação
    -- anterior. Releia a superfície NESTE momento e sincronize a Raylib.
    -- Isso também cobre o caso em que a orientação solicitada não gera um
    -- novo callback de resize (por exemplo, quando a rotação final coincide
    -- com a orientação física atual).
    if saved.auto_size then
      local surface_w = call("GetMonitorWidth", 0)
      local surface_h = call("GetMonitorHeight", 0)
      if type(surface_w) == "number" and surface_w > 0
        and type(surface_h) == "number" and surface_h > 0 then
        call("SetWindowSize", surface_w, surface_h)
        saved.w, saved.h = surface_w, surface_h
      end
    elseif saved.w and saved.h and saved.w > 0 and saved.h > 0 then
      pcall(apply_initwindow_size, saved.w, saved.h)
    end
  elseif saved.w and saved.h and saved.w > 0 and saved.h > 0 then
    pcall(apply_initwindow_size, saved.w, saved.h)
  end
  if saved.title ~= nil then pcall(apply_initwindow_title, saved.title) end
  call("SetTargetFPS", saved.fps or launcher.config.fps)
  apply_exit_key()

  if saved.cursor_disabled then call("DisableCursor") else call("EnableCursor") end
  if saved.cursor_hidden then call("HideCursor") else call("ShowCursor") end
  call("SetMouseCursor", saved.mouse_cursor or 0)

  if snap.volume then pcall(call, "SetMasterVolume", snap.volume) end

end

-- Para filhos que retornam { load, update, draw, unload } em vez de ter loop próprio
local function run_module(m)
  local c = state.cur
  c.window, c.uses_wsc = true, true
  if m.load then m.load() end
  local ok, e = pcall(function()
    while not guards.WindowShouldClose() do
      if m.update then m.update(call("GetFrameTime")) end
      guards.BeginDrawing()
      if m.draw then m.draw() end
      end_frame()
    end
  end)
  if m.unload then m.unload() end -- roda mesmo com back()/home()/erro
  if not ok then error(e, 0) end
end

-- Executa UMA tela. Retorna ok, err.
local function normalize_scene_path(path)
  if type(path) ~= "string" then return nil end

  -- Normalize separators and harmless current-directory segments, but do
  -- not compare by suffix: a game's own "main.lua" is not the launcher main.
  path = path:gsub("\\", "/")
  local prefix = path:sub(1, 1) == "/" and "/" or ""
  local drive = path:match("^([A-Za-z]:)/")
  if drive then
    prefix = drive .. "/"
    path = path:sub(#drive + 2)
  else
    path = path:gsub("^/+", "")
  end

  local parts = {}
  for part in path:gmatch("[^/]+") do
    if part == "." or part == "" then
      -- Ignore redundant path components.
    else
      parts[#parts + 1] = part
    end
  end

  return prefix .. table.concat(parts, "/")
end

local function is_main_scene(path)
  local candidate = normalize_scene_path(path)
  local main = normalize_scene_path(state.main_path or "main.lua")
  return candidate ~= nil and main ~= nil and candidate == main
end

local function reset_exit_state()
  state.escape_requested = false
  state.game_escape_seen = false
  state.last_game_escape = nil
  state.consumed = nil
  state.esc_frame = -1
end

local function run_once(path, opts)
  local cfg = setmetatable(shallow_copy(opts or {}), { __index = launcher.config })
  local scene_name = type(path) == "string" and path or
    ((opts and opts.name) or (type(path) == "function" and "<chunk>" or "<scene>"))

  -- frame do pai aberto: fecha agora e reabre no fim
  local parent_was_drawing = state.drawing
  if parent_was_drawing then end_frame() end

  -- pai que abriu janela/áudio antes do install: captura o estado atual
  if not state.window and call("IsWindowReady") then state.window = true end
  if not state.audio and call("IsAudioDeviceReady") then state.audio = true end

  -- contexto da tela anterior (pai ou filho que está chamando run)
  local saved = state.cur
  if depth() == 0 then
    saved.window = state.window
    saved.audio = state.audio
  end

  -- O bootstrap pode ter criado a janela antes de o Launcher registrar
  -- as dimensões no contexto raiz. Captura o tamanho lógico real uma vez,
  -- para que a restauração após um jogo filho tenha valores confiáveis.
  if (type(saved.w) ~= "number" or saved.w <= 0 or type(saved.h) ~= "number" or saved.h <= 0)
    and call("IsWindowReady") then
    local current_w = call("GetScreenWidth")
    local current_h = call("GetScreenHeight")
    if type(current_w) == "number" and current_w > 0
      and type(current_h) == "number" and current_h > 0 then
      saved.w, saved.h = current_w, current_h
    end
  end
  state.prev_end, state.t0 = nil, nil -- a troca de tela não conta como frame lento
  reset_exit_state()

  -- foto do estado real
  local g_snap = cfg.isolate and shallow_copy(_G)
  local p_snap = cfg.isolate and shallow_copy(package.loaded)
  local old_cwd = call("GetWorkingDirectory")
  local mark = #state.res
  local open0 = shallow_copy(state.open)
  local snap = { flags = snapshot_flags() }

  -- A orientação solicitada pertence à Activity. O getter público atual
  -- retorna a rotação física do display (0..3), não o SCREEN_ORIENTATION
  -- solicitado; por isso o Launcher mantém o valor exato interceptando
  -- setOrientation() e salva o contexto pai aqui.
  saved.orientation = saved.orientation

  if call("IsAudioDeviceReady") then snap.volume = call("GetMasterVolume") end

  -- contexto lógico novo para o filho
  local c = new_ctx()
  c.fps = saved.fps
  state.cur = c
  state.stack[#state.stack + 1] = {
    path = scene_name, cfg = cfg, mark = mark,
    main = is_main_scene(path),
  }

  local file = path
  local source_path = type(path) == "string" and path or cfg.source_path

  -- PhysicsFS ChangeDirectory não representa o diretório de trabalho
  -- de uma árvore SAF. Ao mudar para "games" e reduzir o nome para
  -- "test.lua", o resolver SAF procura na raiz do jogo e perde "games/".
  -- Em SAF, preserve o caminho completo e deixe o VFS resolver a árvore.
  local api = rawget(_G, "selene")
  local android = type(api) == "table" and api.android or nil
  local saf_count = 0
  if type(android) == "table" and type(android.getSafMountCount) == "function" then
    local ok, count = pcall(android.getSafMountCount)
    if ok and type(count) == "number" then saf_count = count end
  end
  local use_chdir = cfg.chdir and saf_count == 0

  if type(source_path) == "string" and use_chdir then
    local dir, name = source_path:match("^(.*)[/\\]([^/\\]+)$")
    if dir and call("ChangeDirectory", dir) and type(path) == "string" then file = name end
  end
  apply_exit_key() -- com cfg.escape o ESC real fica desligado

  local scene_result
  local ok, err = xpcall(function()
    local values
    if type(path) == "function" then
      -- chunk retornado por load()/loadfile(), executado dentro do contexto da cena
      values = pack(path())
    elseif type(path) == "table" then
      -- cena declarativa: { load, update, draw, unload }
      values = pack(path)
    elseif type(path) == "string" then
      local loader = cfg.loader or "dofile"
      if loader == "require" then
        values = pack(require(path))
      elseif loader == "load" then
        local chunk, load_err = loadfile(file)
        if not chunk then error(load_err, 0) end
        values = pack(chunk())
      elseif loader == "dofile" then
        values = pack(dofile(file))
      else
        error("launcher.run: loader deve ser 'dofile', 'require' ou 'load'", 0)
      end
    else
      error("launcher.run: esperado caminho, função/chunk ou tabela de cena", 0)
    end
    scene_result = values
    local result = values[1]
    if type(result) == "table" and (result.update or result.draw or result.load or result.unload) then
      run_module(result)
    end
  end, debug.traceback)
  if not ok and err == EXIT then ok, err = true, nil end

  -- volta para a tela anterior
  table.remove(state.stack)
  state.cur = saved
  if cfg.chdir and old_cwd then call("ChangeDirectory", old_cwd) end
  cleanup_child(mark, open0, saved, snap, cfg)

  if cfg.isolate then
    restore(_G, g_snap, { launcher = true, dofile = true, require = true, load = true, loadfile = true })
    restore(package.loaded, p_snap)
    launcher.install() -- _G foi restaurado: garante as proteções
  end

  state.prev_end, state.t0 = nil, nil
  if parent_was_drawing then guards.BeginDrawing() end

  if not ok then
    launcher.last_error = tostring(err)
    print(("[launcher] erro em %s:\n%s"):format(tostring(scene_name), launcher.last_error))
    return false, err
  end
  launcher.last_error = nil
  return true, nil, scene_result
end

---------------------------------------------------------------------
-- API pública
---------------------------------------------------------------------

-- Estado de prontidão do bootstrap. A janela real é criada pelo init.lua
-- através de launcher.init(); main.lua só é liberado depois deste ponto.
function launcher.is_ready()
  return state.bootstrap_ready and not not call("IsWindowReady")
end

-- Inicializa a única janela nativa do processo. Chamadas posteriores a
-- InitWindow no main.lua raiz são tratadas como compatibilidade/no-op.
function launcher.init(w, h, title, flags)
  launcher.install()
  if flags and flags ~= 0 then call("SetConfigFlags", flags) end
  if not (state.window or call("IsWindowReady")) then
    guards.InitWindow(w, h, title)
  else
    state.window, state.cur.window = true, true
  end
  guards.SetTargetFPS(launcher.config.fps)
  state.bootstrap_ready = not not call("IsWindowReady")
  return state.bootstrap_ready
end

-- Executa uma tela/jogo completo e empilha no histórico. ESC (ou
-- launcher.back()) volta para quem chamou. Retorna true, ou false + erro.
-- Chame fora do BeginDrawing/EndDrawing do pai (se estiver dentro, o
-- launcher fecha o frame do pai e reabre depois).
function launcher.run(path, opts)
  assert(type(path) == "string" or type(path) == "function" or type(path) == "table",
    "launcher.run: esperado caminho, função/chunk ou tabela de cena")
  launcher.install()
  local level = #state.stack + 1
  local ok, err, result
  while true do
    ok, err, result = run_once(path, opts)
    -- Erros de cenas filhas não são resultados normais de navegação:
    -- propaga-os até StartSelene(), que abre a tela global de erros.
    if not ok then error(err or "launcher: erro desconhecido ao executar a cena", 0) end

    -- back/home/navigate/X pediram para voltar mais de uma tela:
    -- fecha também a tela que chamou run() e deixa o próximo run() continuar
    local keep = state.unwind
    if keep ~= nil and #state.stack > keep then
      state.cur.want_close = true
      error(EXIT, 0)
    end
    state.unwind = nil

    -- navigate(): troca a tela no mesmo nível, sem crescer o histórico
    local nav = state.nav
    state.nav = nil
    if nav and nav.level == level then
      path, opts = nav.path, nav.opts
    else
      break
    end
  end
  return ok, err, result
end

-- Define o script principal (padrão: "main.lua"). launcher.home() volta a ele.
-- Se o script principal for o que está chamando launcher.run (o pai), home()
-- volta para o pai.
function launcher.set_main(path)
  assert(type(path) == "string", "launcher.set_main: caminho deve ser string")
  state.main_path = path
end

function launcher.get_main() return state.main_path end

-- Executa o script principal como uma tela (útil se o pai for só um boot)
function launcher.run_main(opts) return launcher.run(state.main_path, opts) end

-- Volta para a tela anterior (igual ao ESC). Use em botões "Voltar".
function launcher.back()
  if depth() == 0 then return false end
  state.cur.want_close = true
  -- Sem histórico, ESC/Voltar encerra a navegação inteira e retorna ao host.
  if not launcher.is_history_enabled() then state.unwind = 0 end
  error(EXIT, 0)
end

-- Ativa/desativa o histórico. A pilha de execução continua existindo para
-- restaurar corretamente o contexto Lua, mas deixa de ser navegável quando
-- history=false.
function launcher.set_history_enabled(enabled)
  assert(type(enabled) == "boolean", "set_history_enabled: esperado boolean")
  local previous = launcher.is_history_enabled()
  state.history_enabled = enabled
  launcher.config.history = enabled
  return previous
end

function launcher.is_history_enabled()
  if launcher.config.history ~= state.history_enabled then
    state.history_enabled = launcher.config.history and true or false
  end
  return state.history_enabled
end

launcher.enable_history = function() return launcher.set_history_enabled(true) end
launcher.disable_history = function() return launcher.set_history_enabled(false) end

-- Volta direto ao script principal, descartando as telas do meio
function launcher.home()
  if depth() == 0 then return false end
  local keep = 0
  for i, f in ipairs(state.stack) do
    if f.main then keep = i; break end
  end
  if #state.stack <= keep then return false end -- já está na principal
  state.unwind = keep
  state.cur.want_close = true
  error(EXIT, 0)
end

-- Troca a tela atual por outra (sem empilhar). Fora de um filho, é um run().
function launcher.navigate(path, opts)
  if depth() == 0 then return launcher.run(path, opts) end
  state.nav = { level = #state.stack, path = path, opts = opts }
  state.unwind = #state.stack - 1
  state.cur.want_close = true
  error(EXIT, 0)
end

-- Cópia do histórico (da mais antiga para a atual), ex.: { "menu.lua", "games/a.lua" }
function launcher.history()
  local h = {}
  if not launcher.is_history_enabled() then return h end
  for i, f in ipairs(state.stack) do h[i] = f.path end
  return h
end

function launcher.current() local f = state.stack[#state.stack]; return f and f.path end
function launcher.depth() return depth() end

-- Limpa teclas/gestos residuais antes de iniciar um jogo por outro fluxo
-- (por exemplo, NoGame > Tentar novamente em vez do seletor SAF).
function launcher.reset_exit_state()
  reset_exit_state()
  return true
end

-- true se o usuário fechou a janela de verdade (botão X) durante um filho
function launcher.should_quit() return state.quit end

-- true enquanto um jogo filho está rodando
function launcher.is_running() return depth() > 0 end

-- Opcional: o CloseWindow normal do pai também serve
function launcher.shutdown()
  if state.audio then call("CloseAudioDevice"); state.audio = false end
  if state.window then call("CloseWindow"); state.window = false end
end

-- O módulo é idempotente quando carregado pelos loaders nativos do Lua:
-- require() reutiliza package.loaded; dofile()/load()/loadfile() também
-- recebem a mesma instância porque ela é registrada abaixo.
-- Compatibilidade com require("launcher"), require("selene.launcher"),
-- dofile() e chunks produzidos por load().
if package and package.loaded then
  package.loaded["selene.launcher"] = launcher
  package.loaded["launcher"] = launcher
end

launcher.install() -- instala as proteções assim que a biblioteca é carregada
return launcher