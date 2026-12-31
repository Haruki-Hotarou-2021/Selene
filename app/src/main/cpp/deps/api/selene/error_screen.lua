--[[
  selene/error_screen.lua

  Mini terminal de erro em Lua puro (substitui a antiga tela em C).

  Chamada pelo C através de selene.error_screen.show(phase, message).

  Comportamento:
    * terminal rolável com o erro detalhado (arraste / roda do mouse);
    * comandos na base:
        > copiar erro   -> copia o erro completo para o clipboard
        > reiniciar     -> reinicia o aplicativo
    * layout responsivo (qualquer tamanho de tela);
    * nunca usa FFI: tudo passa pelos bindings normais.

  O módulo é tolerante a falhas: se o raylib não estiver disponível,
  apenas registra o erro no log e retorna.
]]

local M = {}

-----------------------------------------------------------------------
-- Bindings
-----------------------------------------------------------------------

local function try_require(name)
    local ok, mod = pcall(require, name)
    if ok and type(mod) == "table" then
        return mod
    end
    return nil
end

local rl = try_require("raylib")
local ui = try_require("selene.ui")

--- Log tolerante a falhas (a tela de erro roda quando algo já quebrou).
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
    -- Sem raylib (ou sem a UI compartilhada) não há como desenhar nada.
    function M.show(phase, message)
        log("error screen unavailable: " .. tostring(phase))
        log(message)
    end
    return M
end

local C = ui.colors

-----------------------------------------------------------------------
-- Estado
-----------------------------------------------------------------------

local TAP_SLOP = 14

local state = {
    visible = false,
    phase = "",
    message = "",
    full_text = "",

    display = {},
    content_height = 0,
    scroll = 0,

    layout = nil,
    last_w = 0,
    last_h = 0,

    press_active = false,
    press_x = 0,
    press_y = 0,
    press_scroll = 0,
    press_moved = false,
    press_in_log = false,

    clipboard_done = false,
    clipboard_time = 0,
    restart_requested = false,

    copy_rec = nil,
    restart_rec = nil,
}

-----------------------------------------------------------------------
-- Layout / conteúdo
-----------------------------------------------------------------------

local function classify(text)
    local lower = text:lower()

    if lower:find("stack traceback", 1, true)
        or lower:find("traceback", 1, true)
        or text:match("^%s+")
        or text:match("^%[") then
        return C.muted
    end

    if lower:find("erro", 1, true)
        or lower:find("error", 1, true)
        or lower:find("failed", 1, true)
        or lower:find("attempt to", 1, true) then
        return C.error
    end

    if lower:find("warning", 1, true) or lower:find("aviso", 1, true) then
        return C.warn
    end

    return C.text
end

local function add_wrapped(display, text, color, width, font, gap)
    local lines = ui.wrap(text, width, font, gap)

    if #lines == 0 then
        display[#display + 1] = {
            text = "",
            color = color,
            height = font + gap,
            blank = true,
        }
        return
    end

    for i = 1, #lines do
        local line = lines[i]
        display[#display + 1] = {
            text = line.text,
            color = color,
            height = line.height,
            blank = (line.text == " "),
        }
    end
end

local function rebuild_content()
    local layout = state.layout

    if layout == nil then
        return
    end

    local font = layout.font
    local gap = layout.line_gap
    local gutter = layout.gutter
    local width = layout.log.width - layout.log_pad * 2 - gutter

    local display = {}

    add_wrapped(display, "selene@device:~$ ./main.lua", C.muted, width, font, gap)
    add_wrapped(display, "> fase: " .. tostring(state.phase), C.accent, width, font, gap)
    add_wrapped(display, "", C.text, width, font, gap)

    for line in (tostring(state.message) .. "\n"):gmatch("(.-)\n") do
        add_wrapped(display, line:gsub("\r", ""), classify(line), width, font, gap)
    end

    add_wrapped(display, "", C.text, width, font, gap)
    add_wrapped(display, "> erro capturado pelo runtime", C.muted, width, font, gap)

    local total = 0
    for i = 1, #display do
        total = total + display[i].height
    end

    state.display = display
    state.content_height = total
    state.scroll = ui.clamp(
        state.scroll,
        0,
        math.max(0, total - layout.log.height)
    )
end

local function rebuild_layout()
    local w = rl.GetScreenWidth()
    local h = rl.GetScreenHeight()

    local L = ui.layout(w, h)
    local s = L.s

    local margin = math.max(6, math.floor(14 * s))
    local panel = {
        x = margin,
        y = margin,
        width = w - margin * 2,
        height = h - margin * 2,
    }

    local bar_h = math.max(26, math.floor(36 * s))
    local body_pad = math.max(6, math.floor(12 * s))
    local log_pad = math.max(6, math.floor(12 * s))
    local font = math.max(10, math.floor(18 * s))
    local line_gap = math.max(2, math.floor(5 * s))
    local prompt_h = math.max(20, math.floor(26 * s))

    local cmd_pad = math.max(6, math.floor(12 * s))
    local btn_h = math.max(32, math.floor(48 * s))
    local btn_gap = math.max(6, math.floor(10 * s))
    local side_by_side = panel.width >= math.floor(560 * s)

    local cmd_h
    local copy_rec
    local restart_rec

    if side_by_side then
        cmd_h = cmd_pad * 2 + btn_h
        local btn_w = math.floor((panel.width - cmd_pad * 2 - btn_gap) * 0.5)
        local btn_y = panel.y + panel.height - cmd_pad - btn_h

        copy_rec = {
            x = panel.x + cmd_pad,
            y = btn_y,
            width = btn_w,
            height = btn_h,
        }

        restart_rec = {
            x = copy_rec.x + btn_w + btn_gap,
            y = btn_y,
            width = btn_w,
            height = btn_h,
        }
    else
        cmd_h = cmd_pad * 2 + btn_h * 2 + btn_gap
        local btn_w = panel.width - cmd_pad * 2
        local btn_y = panel.y + panel.height - cmd_pad - btn_h * 2 - btn_gap

        copy_rec = {
            x = panel.x + cmd_pad,
            y = btn_y,
            width = btn_w,
            height = btn_h,
        }

        restart_rec = {
            x = copy_rec.x,
            y = btn_y + btn_h + btn_gap,
            width = btn_w,
            height = btn_h,
        }
    end

    local log_y = panel.y + bar_h + body_pad
    local log_h = panel.height - bar_h - cmd_h - body_pad * 2 - prompt_h

    if log_h < math.floor(48 * s) then
        log_h = math.floor(48 * s)
    end

    local log = {
        x = panel.x + body_pad,
        y = log_y,
        width = panel.width - body_pad * 2,
        height = log_h,
    }

    local gutter_w = ui.measure("00 ", font)

    state.layout = {
        w = w,
        h = h,
        s = s,
        L = L,
        panel = panel,
        bar_h = bar_h,
        body_pad = body_pad,
        log = log,
        log_pad = log_pad,
        font = font,
        line_gap = line_gap,
        gutter = gutter_w,
        prompt_y = log.y + log.height + math.floor(4 * s),
        prompt_h = prompt_h,
        copy_rec = copy_rec,
        restart_rec = restart_rec,
    }

    state.copy_rec = copy_rec
    state.restart_rec = restart_rec
    state.last_w = w
    state.last_h = h

    rebuild_content()
end

local function max_scroll()
    local layout = state.layout

    if layout == nil then
        return 0
    end

    return math.max(0, state.content_height - layout.log.height)
end

-----------------------------------------------------------------------
-- Ações
-----------------------------------------------------------------------

local function copy_error()
    -- Keep clipboard handling on Raylib, consistently across platforms.
    local ok = pcall(rl.SetClipboardText, state.full_text)

    state.clipboard_done = ok
    state.clipboard_time = ui.now()

    if not ok then
        log("clipboard unavailable")
    end

    return ok
end

local function restart_app()
    local retry = rawget(_G, "__selene_retry_game")
    if type(retry) ~= "function" then
        log("game retry is unavailable")
        return false
    end

    local ok, loaded, err = pcall(retry)
    if not ok then
        state.message = tostring(loaded)
        state.full_text = state.phase .. "\n\n" .. state.message
        state.clipboard_done = false
        state.clipboard_time = 0
        rebuild_content()
        return false
    end

    if loaded ~= true then
        state.message = tostring(err or "Não foi possível executar o jogo novamente.")
        state.full_text = state.phase .. "\n\n" .. state.message
        state.clipboard_done = false
        state.clipboard_time = 0
        rebuild_content()
        return false
    end

    state.restart_requested = true
    return true
end

-----------------------------------------------------------------------
-- Entrada
-----------------------------------------------------------------------

local function handle_input()
    local layout = state.layout

    if layout == nil then
        return
    end

    local x, y = ui.pointer()
    local pressed = ui.pressed()
    local down = ui.down()

    if pressed and not state.press_active then
        state.press_active = true
        state.press_x = x
        state.press_y = y
        state.press_scroll = state.scroll
        state.press_moved = false
        state.press_in_log = ui.point_in(x, y, layout.log)
    end

    if state.press_active and down then
        local dx = math.abs(x - state.press_x)
        local dy = math.abs(y - state.press_y)

        if dx > TAP_SLOP or dy > TAP_SLOP then
            state.press_moved = true
        end

        if state.press_moved and state.press_in_log then
            state.scroll = ui.clamp(
                state.press_scroll - (y - state.press_y),
                0,
                max_scroll()
            )
        end
    end

    if state.press_active and not down then
        local was_tap = not state.press_moved
        local tx, ty = x, y

        state.press_active = false
        state.press_in_log = false

        if was_tap then
            if ui.point_in(tx, ty, layout.copy_rec) then
                copy_error()
            elseif ui.point_in(tx, ty, layout.restart_rec) then
                restart_app()
            end
        end
    end

    -- Roda do mouse (desktop / emulador).
    local wheel = 0

    local ok, value = pcall(rl.GetMouseWheelMove)
    if ok and type(value) == "number" then
        wheel = value
    end

    if wheel ~= 0 then
        state.scroll = ui.clamp(state.scroll - wheel * 48, 0, max_scroll())
    end

    -- Atalhos de teclado (desktop).
    if type(rl.IsKeyPressed) == "function" then
        if rl.KEY_C ~= nil and rl.IsKeyPressed(rl.KEY_C) then
            copy_error()
        end

        if rl.KEY_R ~= nil and rl.IsKeyPressed(rl.KEY_R) then
            restart_app()
        end
    end
end

-----------------------------------------------------------------------
-- Desenho
-----------------------------------------------------------------------

local function draw_title_bar(layout)
    local panel = layout.panel
    local s = layout.s
    local bar_h = layout.bar_h

    -- Window dots, TIC-80 style.
    local dot_r = math.max(3, math.floor(4 * s))
    local dot_y = panel.y + bar_h * 0.5
    local dot_x = panel.x + math.floor(18 * s)

    ui.dot(dot_x, dot_y, dot_r, C.error, nil)
    ui.dot(dot_x + math.floor(14 * s), dot_y, dot_r, C.warn, nil)
    ui.dot(dot_x + math.floor(28 * s), dot_y, dot_r, C.ok, nil)

    local title_x = dot_x + math.floor(44 * s)
    local title_size = math.max(11, math.floor(17 * s))

    ui.text("selene", title_x, panel.y + (bar_h - title_size) * 0.5,
        title_size, C.accent, false)
    ui.text("://error", title_x + ui.measure("selene", title_size),
        panel.y + (bar_h - title_size) * 0.5, title_size, C.muted, false)

    local right = "runtime"
    local rw = ui.measure(right, title_size)

    if panel.width > math.floor(360 * s) then
        ui.text(right, panel.x + panel.width - math.floor(18 * s) - rw,
            panel.y + (bar_h - title_size) * 0.5, title_size, C.faint, false)
    end

    rl.DrawLine(
        math.floor(panel.x + 1),
        math.floor(panel.y + bar_h),
        math.floor(panel.x + panel.width - 1),
        math.floor(panel.y + bar_h),
        C.panel_line
    )
end

local function draw_log(layout)
    local log = layout.log
    local font = layout.font
    local gutter = layout.gutter

    rl.DrawRectangleRounded(log, 0.04, 6, C.term_bg)
    rl.DrawRectangleRoundedLinesEx(log, 0.04, 6, 1, C.term_line)

    rl.BeginScissorMode(
        math.floor(log.x + 1),
        math.floor(log.y + 1),
        math.floor(log.width - 2),
        math.floor(log.height - 2)
    )

    local y = log.y + layout.log_pad - state.scroll
    local number = 0

    for i = 1, #state.display do
        local line = state.display[i]

        if y + line.height >= log.y and y <= log.y + log.height then
            if not line.blank then
                number = number + 1

                local label = string.format("%02d", number)

                ui.text(
                    label,
                    log.x + layout.log_pad,
                    y,
                    font,
                    C.faint,
                    false
                )
            end

            if line.text ~= "" and line.text ~= " " then
                ui.text(
                    line.text,
                    log.x + layout.log_pad + gutter,
                    y,
                    font,
                    line.color,
                    false
                )
            end
        end

        y = y + line.height
    end

    rl.EndScissorMode()

    ui.scrollbar(log, state.scroll, state.content_height, log.height)
end

local function draw_prompt(layout)
    local font = layout.font
    local y = layout.prompt_y
    local x = layout.log.x + layout.log_pad

    ui.text(">", x, y, font, C.accent, false)

    local cursor_x = x + ui.measure("> ", font)
    local blink = math.floor(ui.now() * 2.0) % 2 == 0

    if blink then
        rl.DrawRectangle(
            math.floor(cursor_x),
            math.floor(y + 1),
            math.max(6, math.floor(font * 0.55)),
            font,
            C.accent
        )
    end

    if layout.panel.width > math.floor(430 * layout.s) then
        local hint = "arraste para rolar"
        local hw = ui.measure(hint, layout.L.small)

        ui.text(
            hint,
            layout.log.x + layout.log.width - hw,
            y + math.floor((font - layout.L.small) * 0.5),
            layout.L.small,
            C.faint,
            false
        )
    end
end

local function draw_commands(layout)
    local x, y = ui.pointer()

    local copy_hot = ui.point_in(x, y, layout.copy_rec)
    local restart_hot = ui.point_in(x, y, layout.restart_rec)

    local copy_label = state.clipboard_done and "erro copiado!" or "copiar erro"

    ui.button(layout.copy_rec, copy_label, {
        variant = "term",
        hot = copy_hot or state.clipboard_done,
        font = layout.L.button,
        align = "left",
        padding = math.floor(layout.copy_rec.height * 0.34),
        prefix = "> ",
    })

    ui.button(layout.restart_rec, "reiniciar", {
        variant = "term",
        hot = restart_hot,
        font = layout.L.button,
        align = "left",
        padding = math.floor(layout.restart_rec.height * 0.34),
        prefix = "> ",
    })
end

local function draw_frame()
    local layout = state.layout

    if layout == nil then
        return
    end

    local w = layout.w
    local h = layout.h

    rl.BeginDrawing()
    ui.background(w, h, C.bg_top, C.bg_deep)

    ui.panel(layout.panel, {
        fill = C.panel,
        line = C.panel_line,
        radius = 0.06,
        thickness = layout.L.border,
    })

    draw_title_bar(layout)
    draw_log(layout)
    draw_prompt(layout)
    draw_commands(layout)

    rl.EndDrawing()
end

-----------------------------------------------------------------------
-- Loop principal
-----------------------------------------------------------------------

local function open_window()
    -- Never resize or recreate a window that already exists: the error
    -- screen is often drawn over a running (or hot-reloading) game.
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

    rl.InitWindow(width, height, "Selene - Erro")

    return rl.IsWindowReady()
end

-----------------------------------------------------------------------
-- Estado de renderização
-----------------------------------------------------------------------

local render_prepared = false

--[[
  O jogo pode ter falhado no meio de um BeginTextureMode(), BeginMode3D(),
  BeginScissorMode() ou BeginBlendMode().  Desfazemos esses estados para
  garantir que a tela de erro apareça em 2D sobre a janela.
]]
local function prepare_render_state()
    if render_prepared then
        return
    end

    render_prepared = true

    pcall(rl.EndTextureMode)
    pcall(rl.EndMode3D)
    pcall(rl.EndScissorMode)
    pcall(rl.EndBlendMode)

    local rlgl = try_require("rlgl")

    if rlgl ~= nil and type(rlgl.rlDisableDepthTest) == "function" then
        pcall(rlgl.rlDisableDepthTest)
    end
end

local function run_loop()
    if not open_window() then
        log("unable to open the error window")
        return false
    end

    rl.SetTargetFPS(60)
    prepare_render_state()
    rebuild_layout()

    while not rl.WindowShouldClose() and not state.restart_requested do
        local w = rl.GetScreenWidth()
        local h = rl.GetScreenHeight()

        if w ~= state.last_w or h ~= state.last_h then
            rebuild_layout()
        end

        if state.clipboard_done and ui.now() - state.clipboard_time > 3.0 then
            state.clipboard_done = false
        end

        handle_input()
        draw_frame()
    end

    return true
end

-----------------------------------------------------------------------
-- API pública
-----------------------------------------------------------------------

local function set_error(phase, message)
    state.phase = tostring(phase or "Erro")
    state.message = tostring(message or "Erro desconhecido.")
    state.full_text = state.phase .. "\n\n" .. state.message
    state.scroll = 0
    state.clipboard_done = false
    state.clipboard_time = 0
    state.restart_requested = false
    state.press_active = false
    state.press_moved = false
    state.press_in_log = false
    render_prepared = false

    if state.layout ~= nil then
        rebuild_content()
    end
end

--- Mostra a tela de erro. Bloqueia até o usuário reiniciar/fechar.
-- @param phase   Etapa em que o erro ocorreu.
-- @param message Mensagem detalhada.
function M.show(phase, message)
    set_error(phase, message)

    state.visible = true

    local ok, result = pcall(run_loop)

    state.visible = false

    if not ok then
        log("error screen failure: " .. tostring(result))
        return false
    end

    return result, state.restart_requested
end

--- Versão não bloqueante: processa entrada e desenha um único quadro.
function M.draw_once()
    if not rl.IsWindowReady() then
        return false
    end

    prepare_render_state()

    local w = rl.GetScreenWidth()
    local h = rl.GetScreenHeight()

    if state.layout == nil or w ~= state.last_w or h ~= state.last_h then
        rebuild_layout()
    end

    if state.clipboard_done and ui.now() - state.clipboard_time > 3.0 then
        state.clipboard_done = false
    end

    handle_input()
    draw_frame()

    return true
end

--- Define o erro sem entrar no loop (uso avançado).
function M.set(phase, message)
    set_error(phase, message)
end

M.copy_error = copy_error
M.restart_app = restart_app

return M
