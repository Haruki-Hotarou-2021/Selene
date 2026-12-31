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
local ffi = try_require("ffi") or require("ffi")
local vfs_native = try_require("selene.core") or {}
local vfs = try_require("selene.vfs")
local ui = try_require("selene.ui")
local launcher = try_require("selene.launcher") or try_require("launcher")
local android = try_require("selene.android")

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

-- The selected SAF game must survive NoGame screen reconstruction. The
-- bootstrap and this screen may re-enter independently after the root scene returns.
local selected_game_alias = nil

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
    selected_alias = nil,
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

-----------------------------------------------------------------------
-- Ações
-----------------------------------------------------------------------

local function quit()
    state.exit_requested = true
    -- Android must finish its Activity, not destroy Raylib's native window
    -- underneath NativeActivity's render thread (that can leave a black,
    -- unresponsive surface). NoGame also clears only the startup selection;
    -- SAF grants and mounts remain intact.
    if rawget(_G, "__selene_platform") == "android" then
        if android and type(android.exitApplication) == "function" then
            local ok, result = pcall(android.exitApplication, true)
            if ok and result then return end
        end
        log("não foi possível solicitar o encerramento da Activity Android")
        return
    end

    pcall(rl.CloseWindow)
end

local function pick_folder(_load)
    if vfs == nil or type(vfs.OpenFolder) ~= "function"
        or type(vfs.PollOpenFolder) ~= "function"
        or type(vfs.IsOpenFolderPending) ~= "function" then
        error("Selene API VFS: o seletor de pastas não disponibilizou OpenFolder/PollOpenFolder.", 0)
    end

    local ok, opened = pcall(vfs.OpenFolder)
    if not ok or not opened then
        error("Selene VFS: não foi possível abrir o seletor de pastas: "
            .. tostring(opened or "a plataforma recusou a solicitação."), 0)
    end

    state.busy = true
    state.picker_pending = true
    state.status = "Aguardando a seleção da pasta..."
    state.detail = nil
    return false
end

local function reset_launcher_input()
    if launcher and type(launcher.reset_exit_state) == "function" then
        pcall(launcher.reset_exit_state)
    end
end

local function finish_picked_folder(load, alias)
    reset_launcher_input()
    selected_game_alias = alias
    _G.SAF_ALIAS = alias
    state.selected_alias = alias
    state.status = "Procurando main.lua em \"" .. alias .. "\"..."

    -- A selected folder is the root of the game, not a filename. Configure
    -- the VFS alias first and load the canonical main.lua so native dofile()
    -- recognizes it as the root script and establishes the game-root context.
    -- Register the selected SAF folder as the actual game root, not only
    -- as the default IO alias. This keeps main.lua and every relative asset
    -- anchored to the folder returned by the picker.
    local configured, config_err = pcall(function()
        vfs_native.SeleneVFSSetDefaultSAFAlias(alias)
        vfs_native.SeleneVFSSetGameRootSAF(alias, "")
    end)
    if not configured then
        state.busy = false
        state.picker_pending = false
        error("Selene VFS: não foi possível configurar a raiz SAF '" ..
            tostring(alias) .. "': " .. tostring(config_err), 0)
    end

    local main_path = tostring(alias) .. ":/main.lua"
    local exists_ok, exists = pcall(function()
        return vfs_native.SeleneVFSFileExists(main_path)
    end)
    if not exists_ok or not exists then
        if android and type(android.setStartupGameAlias) == "function" then
            pcall(android.setStartupGameAlias, "")
        end
        selected_game_alias = nil
        state.selected_alias = nil
        _G.SAF_ALIAS = nil
        state.busy = false
        state.picker_pending = false
        state.status = "main.lua não encontrado em \"" .. tostring(alias) .. "\"."
        state.detail = exists_ok and nil or tostring(exists)
        return false
    end

    -- Persist before entering the blocking game loop: the in-game Sair
    -- action may finish the Activity before this function resumes.
    if android and type(android.setStartupGameAlias) == "function" then
        pcall(android.setStartupGameAlias, alias)
    end

    local loaded, err = load(main_path)
    if loaded then
        state.started = false
        state.busy = false
        state.picker_pending = false
        state.status = "Jogo encerrado. Selecione outra pasta ou abra novamente."
        state.detail = nil
        return false
    end

    -- A failed selection must not become the next startup target or remain
    -- as the implicit VFS root for a later Retry.
    if android and type(android.setStartupGameAlias) == "function" then
        pcall(android.setStartupGameAlias, "")
    end
    selected_game_alias = nil
    state.selected_alias = nil
    _G.SAF_ALIAS = nil
    pcall(function()
        vfs_native.SeleneVFSClearGameRoot()
        vfs_native.SeleneVFSSetDefaultSAFAlias(nil)
    end)
    state.busy = false
    state.picker_pending = false
    if is_missing_main(err) then
        state.status = "main.lua não encontrado em \"" .. tostring(alias) .. "\"."
        state.detail = nil
        return false
    end
    error(err, 0)
end

local function process_picker(load)
    if not state.picker_pending then return false end

    local ok, alias = pcall(vfs.PollOpenFolder)
    if not ok then
        state.busy = false
        state.picker_pending = false
        error("Selene API VFS: falha em PollOpenFolder: " .. tostring(alias), 0)
    end

    if type(alias) == "string" and alias ~= "" then
        return finish_picked_folder(load, alias)
    end

    local pending_ok, pending = pcall(vfs.IsOpenFolderPending)
    if not pending_ok then
        state.busy = false
        state.picker_pending = false
        error("Selene API VFS: falha em IsOpenFolderPending: " .. tostring(pending), 0)
    end
    if not pending then
        if type(vfs.WasOpenFolderCancelled) ~= "function" then
            error("Selene API VFS: WasOpenFolderCancelled indisponível.", 0)
        end
        local cancelled_ok, cancelled = pcall(vfs.WasOpenFolderCancelled)
        if not cancelled_ok then
            error("Selene API VFS: falha em WasOpenFolderCancelled: " .. tostring(cancelled), 0)
        end
        state.busy = false
        state.picker_pending = false
        if cancelled then
            state.status = "Seleção cancelada."
            state.detail = nil
        else
            state.status = "Nenhuma pasta selecionada."
            state.detail = nil
        end
    end
    return false
end

local function retry(load)
    reset_launcher_input()
    state.status = "Procurando main.lua..."
    state.detail = nil

    -- The selected project can outlive this screen instance. Prefer the
    -- current screen state, then the module-level selection, then the public
    -- bootstrap alias. Never silently fall back to a different main.lua when
    -- a selected SAF game is available.
    local alias = state.selected_alias or selected_game_alias
        or rawget(_G, "SAF_ALIAS")
    if type(alias) ~= "string" or alias == "" then alias = nil end

    local retry_path = "main.lua"
    if alias then
        local configured, exists = pcall(function()
            vfs_native.SeleneVFSSetDefaultSAFAlias(alias)
            vfs_native.SeleneVFSSetGameRootSAF(alias, "")
            return vfs_native.SeleneVFSFileExists(alias .. ":/main.lua")
        end)
        if not configured then
            error("Selene VFS: não foi possível restaurar a raiz SAF: " ..
                tostring(exists), 0)
        end
        if not exists then
            state.status = "main.lua não foi encontrado na pasta selecionada."
            state.detail = "Selecione novamente a pasta do jogo."
            selected_game_alias = nil
            state.selected_alias = nil
            _G.SAF_ALIAS = nil
            if android and type(android.setStartupGameAlias) == "function" then
                pcall(android.setStartupGameAlias, "")
            end
            pcall(function()
                vfs_native.SeleneVFSClearGameRoot()
                vfs_native.SeleneVFSSetDefaultSAFAlias(nil)
            end)
            return false
        end
        selected_game_alias = alias
        state.selected_alias = alias
        _G.SAF_ALIAS = alias
        retry_path = alias .. ":/main.lua"
    end

    local loaded, err = load(retry_path)

    if loaded then
        state.started = false
        state.status = "Jogo encerrado. Selecione uma pasta para continuar."
        state.detail = nil
        return false
    end

    if is_missing_main(err) then
        state.status = "main.lua não foi encontrado."
        state.detail = nil
        return false
    end

    error(err, 0)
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

    -- Raylib exposes a dedicated release edge for desktop mouse input.
    -- Use it directly instead of reconstructing a click from separate
    -- pressed/down states; this also avoids losing clicks when the window
    -- receives a short press between rendered frames.
    local mouse_released = false
    if type(rl.IsMouseButtonReleased) == "function" then
        local ok, released = pcall(rl.IsMouseButtonReleased, rl.MOUSE_BUTTON_LEFT or 0)
        mouse_released = ok and released == true
    end

    if mouse_released then
        local b = button_at(x, y)
        if b ~= nil and b.enabled then
            state.press_active = false
            state.press_moved = false
            return b.action
        end
    end

    -- Touch input is tracked as a press/release gesture. Mouse state remains
    -- as a fallback for Raylib backends without IsMouseButtonReleased().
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
    -- Even the standalone NoGame entry point must create a managed child.
    -- Calling dofile("main.lua") at depth zero bypasses the launcher's
    -- context, ESC handling and per-game orientation restoration.
    if launcher and type(launcher.run) == "function" then
        local ok, result, run_err = pcall(launcher.run, "main.lua")
        if not ok then return false, result end
        return result == true, run_err
    end
    return pcall(dofile, "main.lua")
end


-----------------------------------------------------------------------
-- Desktop drag-and-drop
-----------------------------------------------------------------------

local function process_dropped_files(load)
    local platform = rawget(_G, "__selene_platform") or ""
    local set_game_path = rawget(_G, "__selene_set_desktop_game_path")
    if platform ~= "linux" or type(set_game_path) ~= "function"
        or type(rl.IsFileDropped) ~= "function"
        or not rl.IsFileDropped() then
        return false
    end

    local dropped = rl.LoadDroppedFiles()
    local selected = nil
    local count = tonumber(dropped.count) or 0

    for i = 0, count - 1 do
        local raw_path = dropped.paths[i]
        local path = raw_path ~= nil and ffi.string(raw_path) or nil
        if path and path ~= "" then
            -- The native VFS validates whether this is a game directory
            -- or a direct path to main.lua.
            selected = path
            break
        end
    end

    rl.UnloadDroppedFiles(dropped)

    if not selected then
        state.status = "Arquivo inválido"
        state.detail = "Arraste uma pasta com main.lua ou o próprio main.lua."
        return false
    end

    local ok, mounted = pcall(set_game_path, selected)
    if not ok or not mounted then
        state.status = "Não foi possível abrir o jogo"
        state.detail = "Verifique se a pasta contém um main.lua válido."
        return false
    end

    state.busy = true
    reset_launcher_input()
    local loaded, err = load()
    state.busy = false
    if loaded then
        state.started = false
        state.status = "Jogo encerrado. Selecione uma pasta para continuar."
        state.detail = nil
        return false
    end

    state.status = "Falha ao carregar o jogo"
    state.detail = tostring(err or "Erro desconhecido")
    return false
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
            if not ok then error("[Selene core pump] " .. tostring(err), 0) end
        end
        if process_dropped_files(load) then return true end
        if launcher and type(launcher.should_quit) == "function" then
            local ok, quitting = pcall(launcher.should_quit)
            if ok and quitting then break end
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
        if state.exit_requested then break end

        -- SAF folder selection is asynchronous. Keep the raylib frame loop
        -- alive while Android displays the system document picker.
        if process_picker(load) then
            return true
        end

        rl.BeginDrawing()
        ui.background(w, h)
        draw_header(w, layout.header)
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
function M.show(load, selected_alias)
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
    state.exit_requested = false
    local alias = type(selected_alias) == "string" and selected_alias ~= ""
        and selected_alias or selected_game_alias or rawget(_G, "SAF_ALIAS")
    state.selected_alias = type(alias) == "string" and alias ~= "" and alias or nil
    if state.selected_alias then
        selected_game_alias = state.selected_alias
    end
    if state.selected_alias then
        _G.SAF_ALIAS = state.selected_alias
    end

    -- Do not swallow Lua failures here.  Let the bootstrap propagate
    -- them to StartSelene(), where the native error-screen handler can
    -- display the actual failure instead of silently returning to C.
    local started = run_loop(load)

    return started == true or state.started
end

return M
