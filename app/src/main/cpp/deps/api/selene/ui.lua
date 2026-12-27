--[[
  selene/ui.lua

  Small shared UI toolkit used by the internal Selene screens
  ("No Game" and the terminal error screen).

  The screens are designed on a 960x540 canvas and scale to any
  screen size.  Everything here is pure raylib: no FFI, no external
  assets.

  Public API (all coordinates are already scaled by the caller):

      local ui = require("selene.ui")

      local L = ui.layout(w, h)       -- scale + common metrics
      ui.background(w, h)             -- gradient + decoration
      ui.panel(rec, opts)             -- rounded panel
      ui.button(rec, label, opts)     -- rounded button
      ui.text(text, x, y, size, col)  -- text with soft shadow
      ui.wrap(text, width, size, gap) -- wrapped lines
      ui.point_in(x, y, rec)
      ui.pointer()                    -- x, y
      ui.pressed() / ui.down()
      ui.now()

  Module tables are readonly; this module only returns a table.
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

if rl == nil then
    -- Keep the module safe to require even without a window.
    function M.layout(w, h)
        return {
            w = w or 960, h = h or 540, s = 1,
            pad = 28, gap = 16,
            title = 52, subtitle = 24, text = 19, small = 16,
            button = 20,
        }
    end
    function M.point_in() return false end
    function M.pointer() return 0, 0 end
    function M.pressed() return false end
    function M.down() return false end
    function M.now() return os.clock() end
    function M.wrap(text) return { { text = tostring(text or ""), height = 22 } }, 22 end
    return M
end

-----------------------------------------------------------------------
-- Palette (No Game / terminal style)
-----------------------------------------------------------------------

local C = {
    bg_top      = { r = 30,  g = 44,  b = 74,  a = 255 },
    bg          = { r = 20,  g = 28,  b = 46,  a = 255 },
    bg_deep     = { r = 12,  g = 18,  b = 30,  a = 255 },

    panel       = { r = 26,  g = 34,  b = 54,  a = 255 },
    panel_soft  = { r = 36,  g = 47,  b = 72,  a = 255 },
    panel_line  = { r = 58,  g = 76,  b = 110, a = 255 },
    term_bg     = { r = 14,  g = 20,  b = 33,  a = 255 },
    term_line   = { r = 46,  g = 60,  b = 90,  a = 255 },

    title       = { r = 238, g = 244, b = 255, a = 255 },
    text        = { r = 176, g = 192, b = 218, a = 255 },
    muted       = { r = 128, g = 144, b = 172, a = 255 },
    faint       = { r = 86,  g = 100, b = 128, a = 255 },

    accent      = { r = 96,  g = 168, b = 255, a = 255 },
    accent_hot  = { r = 128, g = 190, b = 255, a = 255 },
    accent_dim  = { r = 58,  g = 104, b = 166, a = 255 },

    ghost       = { r = 42,  g = 56,  b = 86,  a = 255 },
    ghost_hot   = { r = 56,  g = 74,  b = 110, a = 255 },

    warn        = { r = 246, g = 178, b = 92,  a = 255 },
    error       = { r = 240, g = 120, b = 110, a = 255 },
    error_hot   = { r = 255, g = 148, b = 138, a = 255 },
    ok          = { r = 120, g = 220, b = 160, a = 255 },

    shade       = { r = 0,   g = 0,   b = 0,   a = 175 },
    ink         = { r = 12,  g = 20,  b = 34,  a = 255 },
}

M.colors = C

-----------------------------------------------------------------------
-- Math / metrics
-----------------------------------------------------------------------

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

M.clamp = clamp

--- Design scale: the screens are authored for 960x540.
local function scale_for(w, h)
    local sw = (w or 960) / 960.0
    local sh = (h or 540) / 540.0
    return clamp(math.min(sw, sh), 0.45, 2.60)
end

M.scale_for = scale_for

--- Common metrics for a screen.
function M.layout(w, h)
    w = w or rl.GetScreenWidth()
    h = h or rl.GetScreenHeight()

    local s = scale_for(w, h)

    local function px(value, minimum)
        local v = math.floor(value * s + 0.5)
        if minimum ~= nil and v < minimum then
            v = minimum
        end
        return v
    end

    return {
        w = w,
        h = h,
        s = s,
        px = px,

        pad = px(28, 10),
        gap = px(16, 6),

        title = px(52, 22),
        subtitle = px(24, 13),
        text = px(19, 11),
        small = px(16, 10),
        tiny = px(14, 9),
        button = px(20, 11),

        radius = clamp(0.28, 0.10, 0.5),
        border = math.max(1, px(1.5)),
    }
end

function M.point_in(x, y, rec)
    return rec ~= nil
        and x >= rec.x and x <= rec.x + rec.width
        and y >= rec.y and y <= rec.y + rec.height
end

-----------------------------------------------------------------------
-- Time / input
-----------------------------------------------------------------------

function M.now()
    local ok, t = pcall(rl.GetTime)
    if ok and type(t) == "number" then
        return t
    end
    return os.clock()
end

--- First active touch point, otherwise the mouse.
function M.pointer()
    local count = 0

    local ok, value = pcall(rl.GetTouchPointCount)
    if ok and type(value) == "number" then
        count = value
    end

    if count > 0 then
        local pok, p = pcall(rl.GetTouchPosition, 0)
        if pok and p ~= nil then
            local x_ok, x = pcall(function() return p.x end)
            local y_ok, y = pcall(function() return p.y end)
            if x_ok and y_ok and type(x) == "number" and type(y) == "number" then
                return x, y
            end
        end
    end

    -- GetMousePosition() returns a Vector2. Some binding backends expose
    -- that struct differently, so prefer Raylib's scalar accessors on
    -- desktop and retain the Vector2 path as a portable fallback.
    if type(rl.GetMouseX) == "function" and type(rl.GetMouseY) == "function" then
        local x_ok, x = pcall(rl.GetMouseX)
        local y_ok, y = pcall(rl.GetMouseY)
        if x_ok and y_ok and type(x) == "number" and type(y) == "number" then
            return x, y
        end
    end

    local mok, p = pcall(rl.GetMousePosition)
    if mok and p ~= nil then
        local x_ok, x = pcall(function() return p.x end)
        local y_ok, y = pcall(function() return p.y end)
        if x_ok and y_ok and type(x) == "number" and type(y) == "number" then
            return x, y
        end
    end

    return 0, 0
end

function M.pressed()
    local ok, count = pcall(rl.GetTouchPointCount)
    if ok and type(count) == "number" and count > 0 then
        return true
    end

    local mok, down = pcall(rl.IsMouseButtonPressed, rl.MOUSE_BUTTON_LEFT)
    return mok and down or false
end

function M.down()
    local ok, count = pcall(rl.GetTouchPointCount)
    if ok and type(count) == "number" and count > 0 then
        return true
    end

    local mok, down = pcall(rl.IsMouseButtonDown, rl.MOUSE_BUTTON_LEFT)
    return mok and down or false
end

-----------------------------------------------------------------------
-- Text
-----------------------------------------------------------------------

local function measure(text, size)
    local ok, value = pcall(rl.MeasureText, text, size)
    if ok and type(value) == "number" then
        return value
    end
    return #tostring(text) * math.floor(size * 0.5)
end

M.measure = measure

function M.text(text, x, y, size, color, shadow)
    if text == nil or text == "" then
        return
    end

    if shadow ~= false then
        rl.DrawText(text, math.floor(x + 1), math.floor(y + 1), size,
            { r = 0, g = 0, b = 0, a = 150 })
    end

    rl.DrawText(text, math.floor(x), math.floor(y), size, color)
end

function M.text_centered(text, cx, y, size, color, shadow)
    local width = measure(text, size)
    M.text(text, cx - width * 0.5, y, size, color, shadow)
end

--- Wraps text to `width` pixels.  Returns lines, total_height.
-- Each line is { text = string, height = number }.
function M.wrap(text, width, size, gap)
    local lines = {}

    if width <= 0 then
        return lines, 0
    end

    gap = gap or math.max(2, math.floor(size * 0.30))
    local spacing = size + gap

    local function push(line)
        lines[#lines + 1] = { text = line, height = spacing }
    end

    for paragraph in (tostring(text or "") .. "\n"):gmatch("(.-)\n") do
        paragraph = paragraph:gsub("\r", ""):gsub("\t", "    ")

        if paragraph == "" then
            push(" ")
        else
            local line = ""

            for word in paragraph:gmatch("%S+") do
                local candidate = (line == "") and word or (line .. " " .. word)

                if measure(candidate, size) <= width then
                    line = candidate
                else
                    if line ~= "" then
                        push(line)
                        line = ""
                    end

                    -- A single word wider than the panel: split by character.
                    while word ~= "" do
                        local chunk = word

                        while #chunk > 1 and measure(chunk, size) > width do
                            chunk = chunk:sub(1, #chunk - 1)
                        end

                        if #chunk < #word then
                            push(chunk)
                            word = word:sub(#chunk + 1)
                        else
                            line = chunk
                            word = ""
                        end
                    end
                end
            end

            if line ~= "" then
                push(line)
            end
        end
    end

    local total = 0
    for i = 1, #lines do
        total = total + lines[i].height
    end

    return lines, total
end

-----------------------------------------------------------------------
-- Drawing primitives
-----------------------------------------------------------------------

function M.background(w, h, top, bottom)
    rl.DrawRectangleGradientV(
        0, 0, w, h,
        top or C.bg_top,
        bottom or C.bg
    )

    -- Soft decorative circles, scaled with the screen.
    local s = scale_for(w, h)
    rl.DrawCircle(w - math.floor(90 * s), math.floor(80 * s),
        math.floor(130 * s), { r = 40, g = 62, b = 104, a = 80 })
    rl.DrawCircle(math.floor(40 * s), h - math.floor(60 * s),
        math.floor(110 * s), { r = 26, g = 44, b = 76, a = 70 })
end

function M.panel(rec, opts)
    opts = opts or {}

    local fill = opts.fill or C.panel
    local line = opts.line or C.panel_line
    local radius = opts.radius or 0.10
    local thickness = opts.thickness or 1.5

    rl.DrawRectangleRounded(rec, radius, 10, fill)

    if line ~= nil and thickness > 0 then
        rl.DrawRectangleRoundedLinesEx(rec, radius, 10, thickness, line)
    end
end

--- A rounded button.
-- opts.variant: "primary" | "secondary" | "ghost" | "danger" | "term"
-- opts.hot: hover/pressed state
-- opts.font: label size
-- opts.prefix: optional terminal prefix (defaults to "> " for term)
function M.button(rec, label, opts)
    opts = opts or {}

    local variant = opts.variant or "secondary"
    local hot = opts.hot == true
    local radius = opts.radius or 0.28
    local font = opts.font or 20

    local fill, line, text_color, thickness

    if variant == "primary" then
        fill = hot and C.accent_hot or C.accent
        line = nil
        text_color = C.ink
        thickness = 0
    elseif variant == "danger" then
        fill = hot and C.error_hot or C.error
        line = nil
        text_color = C.ink
        thickness = 0
    elseif variant == "ghost" then
        fill = hot and C.ghost_hot or C.ghost
        line = nil
        text_color = C.muted
        thickness = 0
    elseif variant == "term" then
        fill = hot and C.panel_soft or C.term_bg
        line = hot and C.accent or C.term_line
        text_color = hot and C.accent_hot or C.text
        thickness = 1.5
    else -- secondary
        fill = hot and C.ghost_hot or C.ghost
        line = C.accent
        text_color = C.text
        thickness = 1.5
    end

    rl.DrawRectangleRounded(rec, radius, 10, fill)

    if line ~= nil and thickness > 0 then
        rl.DrawRectangleRoundedLinesEx(rec, radius, 10, thickness, line)
    end

    local prefix = opts.prefix
    if variant == "term" and prefix == nil then
        prefix = "> "
    end

    local text = (prefix or "") .. tostring(label or "")

    if opts.align == "left" then
        local padding = opts.padding or math.floor(rec.height * 0.34)
        local y = rec.y + (rec.height - font) * 0.5
        M.text(text, rec.x + padding, y, font, text_color)
    else
        local width = measure(text, font)
        local x = rec.x + (rec.width - width) * 0.5
        local y = rec.y + (rec.height - font) * 0.5
        M.text(text, x, y, font, text_color)
    end
end

--- Small status dot with a soft ring.
function M.dot(x, y, radius, color, pulse)
    local alpha = color.a or 255

    if pulse ~= nil and pulse > 0 then
        local ring = radius + math.floor(radius * 0.55 * pulse)
        rl.DrawCircle(math.floor(x), math.floor(y), ring,
            { r = color.r, g = color.g, b = color.b, a = math.floor(alpha * 0.18) })
    end

    rl.DrawCircle(math.floor(x), math.floor(y), radius, color)
end

--- Draws a scroll bar inside `rec` when `content` exceeds `view`.
function M.scrollbar(rec, scroll, content, view)
    if content <= view or view <= 0 then
        return
    end

    local bar_h = math.max(24, math.floor(view * (view / content)))
    local travel = view - bar_h
    local ratio = clamp(scroll / math.max(1, content - view), 0, 1)
    local y = rec.y + math.floor(travel * ratio)

    rl.DrawRectangle(
        math.floor(rec.x + rec.width - 6),
        y,
        3,
        bar_h,
        C.panel_line
    )
end

return M
