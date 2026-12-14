--[[
  selene/no_game.lua

  Tela "No Game" no estilo LÖVE, totalmente responsiva.

  Mostrada quando main.lua realmente não existe em nenhum
  armazenamento (internal, external, user, assets) nem nos mounts SAF.

  Oferece:
    * "Selecionar pasta do jogo" -> abre o seletor SAF e tenta carregar
    * "Tentar novamente"         -> procura main.lua de novo sem picker
    * "Sair"                     -> fecha o aplicativo

  Uso:

      local no_game = require("selene.no_game")

      local started = no_game.show(function(alias)
          -- deve retornar ok, err
          return pcall(dofile, "main.lua")
      end)

  Sem o parâmetro `load`, a própria tela executa dofile("main.lua").

  Retorna true quando um jogo foi iniciado.
]]

local M = {}

local function try_require(name)
    local ok, mod = pcall(require, name)
    if ok and type(mod) == "table" then
        return mod
    end
    return nil
end

local rl = try_require("raylib")
local vfs = try_require("selene.vfs")
local ui = try_require("selene.ui")

--- Log tolerante a falhas.
local function log(message)
    local text = "[Selene] " .. tostring(message) .. "\n"

    local ok = pcall(function()
        if io ~= nil and io.stderr ~= nil then
            io.stderr:write(text)
        end
    end)

    if not ok then
        pcall(print, text)
    end
end

if rl == nil or ui == nil then
    error(
        "NoGame screen initialization failed: "
            .. (rl == nil and "raylib binding unavailable" or "Selene UI module unavailable"),
        0
    )
end

-- Reutiliza a janela existente, se houver.
local C = ui.colors

-----------------------------------------------------------------------
-- Estado
-----------------------------------------------------------------------

local TAP_SLOP = 14

local state = {
    status = nil,
    detail = nil,
    busy = false,
    buttons = {},
    press_active = false,
    press_x = 0,
    press_y = 0,
    press_moved = false,
    hover_x = 0,
    hover_y = 0,
    started = false,
}

-----------------------------------------------------------------------
-- Detecção de main.lua ausente
-----------------------------------------------------------------------

--- Detecta a tag privada usada pelo dofile() do C para "arquivo ausente".
local NOT_FOUND_TAG = "[selene:not_found]"

local function is_missing_main(err)
    local msg = tostring(err or "")

    -- Lua may prefix errors raised through nested pcall/dofile frames
    -- with a source location. Search for the private marker instead of
    -- assuming it is byte 1, then parse only the filename after it.
    local marker_start = msg:find(NOT_FOUND_TAG, 1, true)
    if marker_start == nil then
        return false
    end

    local name = msg:sub(marker_start + #NOT_FOUND_TAG):match("^%s*(%S+)")

    return name == "main.lua"
end

local function describe_failure(alias, err)
    if is_missing_main(err) then
        state.status = "main.lua não encontrado em \"" .. tostring(alias) .. "\"."
    else
        state.status = "Erro ao carregar main.lua em \"" .. tostring(alias) .. "\"."
    end

    state.detail = tostring(err or "")
end

-----------------------------------------------------------------------
-- Ações
-----------------------------------------------------------------------

local function quit()
    -- Let the normal raylib loop observe WindowShouldClose(). Calling
    -- os.exit() from Lua terminates the Android native activity abruptly.
    pcall(rl.CloseWindow)
end

local function pick_folder(_load)
    if vfs == nil or type(vfs.OpenFolder) ~= "function"
        or type(vfs.PollOpenFolder) ~= "function"
        or type(vfs.IsOpenFolderPending) ~= "function" then
        state.status = "Seletor de pastas indisponível neste dispositivo."
        state.detail = "O módulo Selene VFS não disponibilizou a API assíncrona do seletor."
        return false
    end

    local ok, opened = pcall(vfs.OpenFolder)
    if not ok or not opened then
        state.status = "Não foi possível abrir o seletor de pastas."
        if rawget(_G, "__selene_platform") == "linux" then
            state.detail = ok
                and "Instale Zenity, KDialog, YAD, Qarma ou Python 3 com Tkinter."
                or tostring(opened)
        else
            state.detail = tostring(opened or "A plataforma recusou a solicitação.")
        end
        return false
    end

    state.busy = true
    state.picker_pending = true
    state.status = "Aguardando a seleção da pasta..."
    state.detail = nil
    return false
end

local function finish_picked_folder(load, alias)
    _G.SAF_ALIAS = alias
    state.status = "Procurando main.lua em \"" .. alias .. "\"..."

    local loaded, err = load(alias)
    if loaded then
        state.started = true
        state.busy = false
        state.picker_pending = false
        return true
    end

    state.busy = false
    state.picker_pending = false
    describe_failure(alias, err)
    return false
end

local function process_picker(load)
    if not state.picker_pending then return false end

    local ok, alias = pcall(vfs.PollOpenFolder)
    if not ok then
        state.busy = false
        state.picker_pending = false
        state.status = "Erro ao consultar o seletor de pastas."
        state.detail = tostring(alias)
        return false
    end

    if type(alias) == "string" and alias ~= "" then
        return finish_picked_folder(load, alias)
    end

    local pending_ok, pending = pcall(vfs.IsOpenFolderPending)
    if pending_ok and not pending then
        local cancelled_ok, cancelled = pcall(vfs.WasOpenFolderCancelled)
        state.busy = false
        state.picker_pending = false
        if cancelled_ok and cancelled then
            state.status = "Seleção cancelada."
            state.detail = "Toque em \"Selecionar pasta do jogo\" para tentar novamente."
        else
            state.status = "Nenhuma pasta selecionada."
            state.detail = "O seletor foi encerrado sem retornar uma pasta."
        end
    end
    return false
end

local function retry(load)
    state.status = "Procurando main.lua..."
    state.detail = nil

    local loaded, err = load(nil)

    if loaded then
        state.started = true
        return true
    end

    if is_missing_main(err) then
        state.status = "main.lua não foi encontrado."
    else
        state.status = "Erro ao carregar main.lua."
    end

    state.detail = tostring(err or "")

    return false
end

-----------------------------------------------------------------------
-- Layout
-----------------------------------------------------------------------

local function button_layout(w, h)
    local L = ui.layout(w, h)
    local s = L.s

    local button_h = math.max(36, math.floor(58 * s))
    local button_gap = math.max(8, math.floor(16 * s))
    local button_w = math.min(math.floor(520 * s), w - L.pad * 2)
    local button_x = math.floor((w - button_w) * 0.5)
    local top = h - L.pad - (button_h * 3 + button_gap * 2)

    return {
        L = L,
        pick = { x = button_x, y = top, width = button_w, height = button_h },
        retry = {
            x = button_x,
            y = top + button_h + button_gap,
            width = button_w,
            height = button_h,
        },
        quit = {
            x = button_x,
            y = top + (button_h + button_gap) * 2,
            width = button_w,
            height = button_h,
        },
        top = top,
        gap = button_gap,
    }
end

local function header_layout(w, h, layout)
    local L = layout.L
    local s = L.s

    local title_y = L.pad
    local sub_y = title_y + L.title + math.floor(6 * s)
    local hint_y = sub_y + L.subtitle + math.floor(10 * s)
    local hint_width = w - L.pad * 2 - math.floor(8 * s)

    local hint_lines, hint_height = ui.wrap(
        "Coloque main.lua na pasta do jogo e selecione-a abaixo. "
            .. "Você também pode tentar novamente sem abrir o seletor.",
        hint_width,
        L.text,
        math.floor(4 * s)
    )

    return {
        title_y = title_y,
        sub_y = sub_y,
        hint_y = hint_y,
        hint_lines = hint_lines,
        hint_width = hint_width,
        bottom = hint_y + hint_height,
    }
end

-----------------------------------------------------------------------
-- Entrada
-----------------------------------------------------------------------

local function button_at(x, y)
    for i = 1, #state.buttons do
        local b = state.buttons[i]
        if ui.point_in(x, y, b.rec) then
            return b
        end
    end
    return nil
end

local function update_buttons(w, h)
    local layout = button_layout(w, h)
    local busy = state.busy

    state.buttons = {
        {
            rec = layout.pick,
            enabled = not busy,
            action = function() return pick_folder(state.load) end,
        },
        {
            rec = layout.retry,
            enabled = not busy,
            action = function() return retry(state.load) end,
        },
        {
            rec = layout.quit,
            enabled = true,
            action = quit,
        },
    }

    return layout
end

local function handle_input()
    local x, y = ui.pointer()
    state.hover_x = x
    state.hover_y = y

    local pressed = ui.pressed()
    local down = ui.down()

    if pressed and not state.press_active then
        state.press_active = true
        state.press_x = x
        state.press_y = y
        state.press_moved = false
    end

    if state.press_active and down then
        if math.abs(x - state.press_x) > TAP_SLOP
            or math.abs(y - state.press_y) > TAP_SLOP then
            state.press_moved = true
        end
    end

    if state.press_active and not down then
        state.press_active = false

        if not state.press_moved then
            local b = button_at(x, y)

            if b ~= nil and b.enabled then
                return b.action
            end
        end
    end

    return nil
end

-----------------------------------------------------------------------
-- Desenho
-----------------------------------------------------------------------

local function draw_header(w, header)
    local L = ui.layout(w, rl.GetScreenHeight())

    ui.text("Selene", L.pad, header.title_y, L.title, C.title)
    ui.text("Nenhum jogo encontrado", L.pad + math.floor(4 * L.s),
        header.sub_y, L.subtitle, C.accent)

    local y = header.hint_y

    for i = 1, #header.hint_lines do
        local line = header.hint_lines[i]
        ui.text(line.text, L.pad + math.floor(4 * L.s), y, L.text, C.text, false)
        y = y + line.height
    end
end

local function draw_status(w, h, layout)
    local L = layout.L
    local s = L.s

    local x = L.pad
    local y = layout.header.bottom + math.floor(16 * s)
    local width = w - L.pad * 2
    local height = layout.top - layout.gap - y

    -- Never let the status card collide with the buttons.  On very
    -- short screens the card is simply omitted.
    if height < math.floor(48 * s) then
        return
    end

    local max_height = math.floor(220 * s)

    if height > max_height then
        height = max_height
    end

    local rec = { x = x, y = y, width = width, height = height }

    ui.panel(rec, {
        fill = C.panel,
        line = C.panel_line,
        radius = 0.08,
        thickness = L.border,
    })

    -- Accent bar
    rl.DrawRectangle(
        math.floor(x + 1),
        math.floor(y + 10 * s),
        math.max(2, math.floor(4 * s)),
        math.max(8, math.floor(height - 20 * s)),
        state.busy and C.warn or C.accent
    )

    local padding = math.floor(18 * s)
    local text_x = x + padding
    local text_y = y + padding
    local text_w = width - padding * 2 - math.floor(8 * s)
    local bottom = y + height - padding

    -- Status dot
    local pulse = 0

    if state.busy then
        pulse = 0.5 + 0.5 * math.sin(ui.now() * 4.0)
    end

    ui.dot(
        text_x + math.floor(5 * s),
        text_y + math.floor(L.text * 0.55),
        math.max(3, math.floor(5 * s)),
        state.busy and C.warn or (state.status ~= nil and C.accent or C.muted),
        pulse
    )

    local content_x = text_x + math.floor(16 * s)
    local content_w = text_w - math.floor(16 * s)

    if state.status == nil then
        ui.text("Pronto para carregar um jogo.", content_x, text_y,
            L.text, C.muted, false)
        return
    end

    local status_lines, status_height = ui.wrap(
        state.status, content_w, L.text, math.floor(4 * s)
    )

    local cursor_y = text_y

    for i = 1, #status_lines do
        local line = status_lines[i]
        ui.text(line.text, content_x, cursor_y, L.text, C.warn, false)
        cursor_y = cursor_y + line.height
    end

    if state.detail ~= nil and state.detail ~= "" and cursor_y < bottom then
        cursor_y = cursor_y + math.floor(6 * s)

        local detail_lines, detail_height = ui.wrap(
            state.detail, content_w, L.small, math.floor(3 * s)
        )

        local available = bottom - cursor_y
        local used = 0
        local drawn = 0

        for i = 1, #detail_lines do
            local line = detail_lines[i]

            if used + line.height > available then
                break
            end

            ui.text(line.text, content_x, cursor_y, L.small, C.error, false)
            cursor_y = cursor_y + line.height
            used = used + line.height
            drawn = drawn + 1
        end

        if drawn < #detail_lines then
            ui.text("...", content_x, cursor_y, L.small, C.muted, false)
        end
    end
end

local function draw_buttons(layout)
    local mx, my = state.hover_x, state.hover_y
    local L = layout.L
    local busy = state.busy

    local pick_hot = not busy and ui.point_in(mx, my, layout.pick)
    local retry_hot = not busy and ui.point_in(mx, my, layout.retry)
    local quit_hot = ui.point_in(mx, my, layout.quit)

    ui.button(
        layout.pick,
        busy and "Aguardando..." or "Selecionar pasta do jogo",
        { variant = "primary", hot = pick_hot, font = L.button }
    )

    ui.button(
        layout.retry,
        "Tentar novamente",
        { variant = "secondary", hot = retry_hot, font = L.button }
    )

    ui.button(
        layout.quit,
        "Sair",
        { variant = "ghost", hot = quit_hot, font = L.button }
    )
end

-----------------------------------------------------------------------
-- Loop
-----------------------------------------------------------------------

local function open_window()
    -- Reuse an existing window instead of resizing it.  The No Game
    -- screen can be reached after a hot reload, when the window is
    -- still alive.
    if rl.IsWindowReady() then
        return true
    end

    local platform = rawget(_G, "__selene_platform") or ""
    local width, height = 1280, 720

    if platform == "android" or platform == "web" then
        width, height = 0, 0
    end

    local flags = 0
    if platform == "web" and rl.FLAG_FULLSCREEN_MODE then
        flags = flags + rl.FLAG_FULLSCREEN_MODE
    elseif platform ~= "android" and platform ~= "web" and rl.FLAG_WINDOW_RESIZABLE then
        flags = flags + rl.FLAG_WINDOW_RESIZABLE
    end

    if flags ~= 0 then
        rl.SetConfigFlags(flags)
    end

    rl.InitWindow(width, height, "Selene")

    return rl.IsWindowReady()
end

local function default_load()
    return pcall(dofile, "main.lua")
end

local function run_loop(load)
    if not open_window() then
        log("unable to open the No Game window")
        return false
    end

    rl.SetTargetFPS(60)

    state.load = load

    while true do
        -- The No Game screen uses raw Raylib calls (outside Launcher guards),
        -- so explicitly drain queued Android lifecycle events once per frame.
        local core_pump = rawget(_G, "__selene_core_pump")
        if type(core_pump) == "function" then
            local ok, err = pcall(core_pump)
            if not ok then pcall(print, "[Selene core pump] " .. tostring(err)) end
        end
        if rl.WindowShouldClose() then break end

        local w = rl.GetScreenWidth()
        local h = rl.GetScreenHeight()

        local layout = update_buttons(w, h)
        layout.header = header_layout(w, h, layout)

        local action = handle_input()

        if action ~= nil and not state.busy then
            if action() then
                return true
            end
        end

        -- SAF folder selection is asynchronous. Keep the raylib frame loop
        -- alive while Android displays the system document picker.
        if process_picker(load) then
            return true
        end

        rl.BeginDrawing()
        ui.background(w, h)
        draw_header(w, layout.header)
        draw_status(w, h, layout)
        draw_buttons(layout)
        rl.EndDrawing()
    end

    return false
end

-----------------------------------------------------------------------
-- API pública
-----------------------------------------------------------------------

--- Mostra a tela No Game. Retorna true se um jogo foi iniciado.
-- @param load Função opcional: load(alias) -> ok, err
function M.show(load)
    if type(load) ~= "function" then
        load = default_load
    end

    state.status = nil
    state.detail = nil
    state.busy = false
    state.buttons = {}
    state.press_active = false
    state.press_moved = false
    state.started = false
    state.picker_pending = false

    -- Do not swallow Lua failures here.  Let the bootstrap propagate
    -- them to StartSelene(), where the native error-screen handler can
    -- display the actual failure instead of silently returning to C.
    local started = run_loop(load)

    return started == true or state.started
end

return M
