--[[
  Selene - Test Chamber 01
  ------------------------------------------------------------------
  A small first-person "Portal" style puzzle written in pure Lua on
  top of the raylib bindings exposed by Selene (FFI).

  Puzzle:
    * a chasm splits the chamber in two
    * fire a BLUE and an ORANGE portal on the light wall panels
    * carry the weighted cube through the portal
    * drop the cube on the red button to open the exit door
    * walk through the door to finish the chamber

  Controls (desktop):
    WASD          move
    mouse         look
    left button   fire blue portal
    right button  fire orange portal
    E             pick up / drop cube
    space         jump
    R             restart

  Controls (Android):
    left side     virtual stick
    right side    drag to look
    BLUE / ORNG   fire portals
    CUBE          pick up / drop
    JUMP          jump
]]

local rl = _G.selene or _G.rl or require("selene")

------------------------------------------------------------------
-- Platform detection
------------------------------------------------------------------

local function getenv(name)
    local ok, value = pcall(os.getenv, name)
    if ok then
        return value
    end
    return nil
end

local IS_ANDROID = (getenv("ANDROID_ROOT") ~= nil)
    or (getenv("ANDROID_DATA") ~= nil)

------------------------------------------------------------------
-- Math helpers (plain numbers, no allocations)
------------------------------------------------------------------

local abs, min, max = math.abs, math.min, math.max
local sin, cos = math.sin, math.cos
local atan2, sqrt = math.atan2, math.sqrt
local pi = math.pi
local TWO_PI = pi * 2

local function clamp(v, lo, hi)
    if v < lo then
        return lo
    end
    if v > hi then
        return hi
    end
    return v
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

------------------------------------------------------------------
-- Scratch structs (reused every frame, no GC churn)
------------------------------------------------------------------

local V3_POOL, V3_COUNT, V3_INDEX = {}, 128, 0
for i = 1, V3_COUNT do
    V3_POOL[i] = rl.Vector3(0, 0, 0)
end

local function V(x, y, z)
    V3_INDEX = V3_INDEX % V3_COUNT + 1
    local v = V3_POOL[V3_INDEX]
    v.x, v.y, v.z = x, y, z
    return v
end

local V2_POOL, V2_COUNT, V2_INDEX = {}, 32, 0
for i = 1, V2_COUNT do
    V2_POOL[i] = rl.Vector2(0, 0)
end

local function V2(x, y)
    V2_INDEX = V2_INDEX % V2_COUNT + 1
    local v = V2_POOL[V2_INDEX]
    v.x, v.y = x, y
    return v
end

local R_POOL, R_COUNT, R_INDEX = {}, 24, 0
for i = 1, R_COUNT do
    R_POOL[i] = rl.Rectangle(0, 0, 0, 0)
end

local function R(x, y, w, h)
    R_INDEX = R_INDEX % R_COUNT + 1
    local r = R_POOL[R_INDEX]
    r.x, r.y, r.width, r.height = x, y, w, h
    return r
end

------------------------------------------------------------------
-- Palette
------------------------------------------------------------------

local COL = {}

COL.bg        = rl.Color(10, 13, 18, 255)
COL.wall      = rl.Color(206, 212, 220, 255)
COL.wallSide  = rl.Color(196, 203, 212, 255)
COL.wallFar   = rl.Color(214, 220, 227, 255)
COL.floor     = rl.Color(64, 70, 80, 255)
COL.floorLine = rl.Color(96, 106, 120, 255)
COL.ceiling   = rl.Color(42, 47, 56, 255)
COL.panel     = rl.Color(150, 161, 178, 255)
COL.panelEdge = rl.Color(92, 102, 118, 255)
COL.hazard    = rl.Color(198, 88, 46, 255)
COL.door      = rl.Color(136, 147, 163, 255)
COL.doorEdge  = rl.Color(66, 74, 86, 255)
COL.button    = rl.Color(186, 62, 50, 255)
COL.buttonOn  = rl.Color(72, 214, 138, 255)
COL.buttonBase= rl.Color(58, 64, 74, 255)
COL.cube      = rl.Color(118, 127, 140, 255)
COL.cubeEdge  = rl.Color(56, 62, 72, 255)
COL.cubeCore  = rl.Color(90, 200, 255, 255)
COL.light     = rl.Color(255, 248, 226, 255)
COL.lightDim  = rl.Color(255, 244, 210, 255)
COL.exitGlow  = rl.Color(120, 235, 170, 255)
COL.white     = rl.Color(255, 255, 255, 255)
COL.black     = rl.Color(0, 0, 0, 255)
COL.shadow    = rl.Color(0, 0, 0, 160)
COL.hudBg     = rl.Color(12, 16, 22, 190)
COL.hudBgSoft = rl.Color(12, 16, 22, 120)
COL.hudEdge   = rl.Color(120, 200, 255, 90)
COL.hudText   = rl.Color(228, 236, 246, 255)
COL.hudDim    = rl.Color(150, 163, 180, 255)
COL.hudAccent = rl.Color(255, 160, 60, 255)
COL.hudBtn    = rl.Color(20, 26, 34, 120)
COL.hudBtnOn  = rl.Color(40, 52, 66, 190)
COL.blue      = rl.Color(70, 180, 255, 255)
COL.orange    = rl.Color(255, 146, 44, 255)
COL.blueDark  = rl.Color(6, 24, 58, 255)
COL.orangeDark= rl.Color(56, 18, 0, 255)
COL.blueGlow  = rl.Color(70, 180, 255, 52)
COL.orangeGlow= rl.Color(255, 146, 44, 52)
COL.blueCore  = rl.Color(150, 220, 255, 90)
COL.orangeCore= rl.Color(255, 205, 150, 90)

------------------------------------------------------------------
-- Chamber layout
------------------------------------------------------------------

local SPAWN = { x = 0.0, y = 0.0, z = 4.8 }

local ROOM_X0, ROOM_X1 = -8.0, 8.0
local ROOM_Z0, ROOM_Z1 = -14.0, 6.0
local ROOM_Y1 = 6.0

local CHASM_Z0, CHASM_Z1 = -2.2, 2.2

local solids = {}

local function addSolid(x0, x1, y0, y1, z0, z1, color)
    solids[#solids + 1] = {
        x0 = x0, x1 = x1,
        y0 = y0, y1 = y1,
        z0 = z0, z1 = z1,
        color = color,
    }
    return solids[#solids]
end

-- floor slabs (the gap between them is the chasm)
-- The floor is slightly wider than the walls so the wall side faces
-- never share a plane with the floor side faces.
addSolid(-8.62, 8.62, -0.6, 0.0, CHASM_Z1, 6.62, COL.floor)
addSolid(-8.62, 8.62, -0.6, 0.0, -14.62, CHASM_Z0, COL.floor)

-- side walls (sunk into the floor and ceiling to avoid coplanar faces)
addSolid(-8.62, -8.0, -0.15, 6.12, -14.62, 6.62, COL.wallSide)
addSolid(8.0, 8.62, -0.15, 6.12, -14.62, 6.62, COL.wallSide)

-- near wall (overlaps the side walls so its side faces stay hidden)
addSolid(-8.2, 8.2, -0.15, 6.12, 6.0, 6.62, COL.wall)

-- far wall (with the doorway)
addSolid(-8.2, -1.2, -0.15, 6.12, -14.62, -14.0, COL.wallFar)
addSolid(1.2, 8.2, -0.15, 6.12, -14.62, -14.0, COL.wallFar)
addSolid(-1.2, 1.2, 3.0, 6.12, -14.62, -14.0, COL.wallFar)

-- ceiling (overlaps the top of every wall)
addSolid(-8.62, 8.62, ROOM_Y1, 6.62, -14.62, 6.62, COL.ceiling)

-- exit corridor
-- The corridor floor sits 1 cm below the room floor and slides under
-- it, so the two top faces never overlap.
-- The corridor walls and ceiling stop 2 cm inside the far wall, which
-- hides their end faces instead of leaving them coplanar with it.
addSolid(-1.8, 1.8, -0.6, -0.01, -18.6, -14.55, COL.floor)
addSolid(-2.42, -1.22, -0.1, 3.3, -18.6, -14.02, COL.wallFar)
addSolid(1.22, 2.42, -0.1, 3.3, -18.6, -14.02, COL.wallFar)
addSolid(-2.45, 2.45, 3.2, 3.8, -18.6, -14.02, COL.ceiling)
addSolid(-2.43, 2.43, -0.1, 3.7, -18.6, -18.0, COL.wallFar)

-- sliding exit door (animated)
-- Wider than the opening so its side faces are hidden inside the wall,
-- and 4 cm taller so its top face is hidden too.
local door = addSolid(-1.22, 1.22, 0.0, 3.04, -14.5, -14.1, COL.door)

------------------------------------------------------------------
-- Portalable panels
------------------------------------------------------------------

local panels = {}

local function addPanel(cx, cy, cz, nx, nz, hw, hh)
    panels[#panels + 1] = {
        cx = cx, cy = cy, cz = cz,
        nx = nx, nz = nz,
        -- right = cross(up, normal)
        rx = nz, rz = -nx,
        hw = hw, hh = hh,
    }
end

-- left wall  (normal +x)
addPanel(-8.0, 2.0, 4.2, 1.0, 0.0, 2.2, 2.0)
addPanel(-8.0, 2.0, -5.5, 1.0, 0.0, 2.2, 2.0)

-- right wall (normal -x)
addPanel(8.0, 2.0, 4.2, -1.0, 0.0, 2.2, 2.0)
addPanel(8.0, 2.0, -5.5, -1.0, 0.0, 2.2, 2.0)

-- far wall   (normal +z)
addPanel(-4.6, 2.0, -14.0, 0.0, 1.0, 2.4, 2.0)
addPanel(4.6, 2.0, -14.0, 0.0, 1.0, 2.4, 2.0)

local PANEL_FACE = 0.06
local PORTAL_HW, PORTAL_HH = 0.85, 1.50

------------------------------------------------------------------
-- Game state
------------------------------------------------------------------

local EYE_HEIGHT = 1.65
local PLAYER_H = 1.80
local PLAYER_R = 0.35
local BODY_Y = 0.90

local GRAVITY = 22.0
local WALK_SPEED = 5.2
local JUMP_SPEED = 6.8
local MOUSE_SENS = 0.0022
local TOUCH_SENS = 0.0045

local px, py, pz = SPAWN.x, SPAWN.y, SPAWN.z
local vx, vy, vz = 0.0, 0.0, 0.0
local yaw, pitch = 0.0, 0.0
local onGround = false
local jumpQueued = false

local dirX, dirY, dirZ = 0.0, 0.0, -1.0
local wishX, wishZ = 0.0, 0.0

local portals = { blue = nil, orange = nil }
local teleCooldown = 0.0

local cube = {
    x = -4.0, y = 0.35, z = 4.2,
    vy = 0.0,
    held = false,
    home = { x = -4.0, y = 0.35, z = 4.2 },
}
local CUBE_H = 0.35

local BUTTON = { x = 4.6, z = -7.5, r = 1.0 }
local buttonPressed = false
local buttonAnim = 0.0

local doorT = 0.0
local won = false
local winTime = 0.0
local time = 0.0

local bobPhase = 0.0
local bobOffset = 0.0

local toastText, toastTimer = nil, 0.0

local joy = {
    active = false,
    ox = 0.0, oy = 0.0,
    dx = 0.0, dy = 0.0,
    nx = 0.0, ny = 0.0,
}
local touches = {}
local pendingAction = nil
local touchLayoutKey = nil

------------------------------------------------------------------
-- Window
------------------------------------------------------------------

rl.SetConfigFlags(rl.FLAG_MSAA_4X_HINT)
rl.InitWindow(1280, 720, "Selene - Test Chamber 01")

if not rl.IsWindowReady() then
    error("Selene: unable to create the game window")
end

-- The default clip planes (0.01 / 1000) waste most of the depth buffer
-- precision.  This scene is only ~20 m deep, so 0.1 / 200 removes the
-- remaining Z-fighting on distant coplanar surfaces.
if type(rl.rlSetClipPlanes) == "function" then
    rl.rlSetClipPlanes(0.1, 200.0)
end

rl.SetTargetFPS(60)

if not IS_ANDROID then
    rl.DisableCursor()
end

local camera = rl.Camera3D({
    position = rl.Vector3(0.0, 1.0, 0.0),
    target = rl.Vector3(0.0, 1.0, -1.0),
    up = rl.Vector3(0.0, 1.0, 0.0),
    fovy = 75.0,
    projection = rl.CAMERA_PERSPECTIVE,
})

------------------------------------------------------------------
-- Messages
------------------------------------------------------------------

local function toast(text, duration)
    toastText = text
    toastTimer = duration or 2.0
end

------------------------------------------------------------------
-- Reset
------------------------------------------------------------------

local function resetPlayer()
    px, py, pz = SPAWN.x, SPAWN.y, SPAWN.z
    vx, vy, vz = 0.0, 0.0, 0.0
    yaw, pitch = 0.0, 0.0
    onGround = false
    bobPhase, bobOffset = 0.0, 0.0
end

local function resetCube()
    cube.x, cube.y, cube.z = cube.home.x, cube.home.y, cube.home.z
    cube.vy = 0.0
    cube.held = false
end

local function resetGame()
    resetPlayer()
    resetCube()
    portals.blue = nil
    portals.orange = nil
    teleCooldown = 0.0
    doorT = 0.0
    buttonPressed = false
    buttonAnim = 0.0
    won = false
    toastText, toastTimer = nil, 0.0
    pendingAction = nil
    joy.active = false
    joy.dx, joy.dy = 0.0, 0.0
    joy.nx, joy.ny = 0.0, 0.0
    for id in pairs(touches) do
        touches[id] = nil
    end
end

------------------------------------------------------------------
-- Portal placement
------------------------------------------------------------------

local function placePortal(slot)
    local ox, oy, oz = px, py + EYE_HEIGHT, pz
    local dx, dy, dz = dirX, dirY, dirZ

    local best = nil
    local bestT = 1e9
    local bestLx, bestLy = 0.0, 0.0

    for i = 1, #panels do
        local p = panels[i]
        local denom = dx * p.nx + dz * p.nz

        -- the ray must hit the front face of the panel
        if denom < -0.0001 then
            local fx = p.cx + p.nx * PANEL_FACE
            local fz = p.cz + p.nz * PANEL_FACE
            local t = ((fx - ox) * p.nx + (fz - oz) * p.nz) / denom

            if t > 0.6 and t < 30.0 and t < bestT then
                local hx = ox + dx * t
                local hy = oy + dy * t
                local hz = oz + dz * t

                local lx = (hx - fx) * p.rx + (hz - fz) * p.rz
                local ly = hy - p.cy

                if abs(lx) <= p.hw + 0.25 and abs(ly) <= p.hh + 0.25 then
                    best = p
                    bestT = t
                    bestLx = lx
                    bestLy = ly
                end
            end
        end
    end

    if best == nil then
        toast("No portalable panel in sight", 1.2)
        return false
    end

    local lx = clamp(bestLx, -(best.hw - PORTAL_HW), best.hw - PORTAL_HW)
    local ly = clamp(bestLy, -(best.hh - PORTAL_HH), best.hh - PORTAL_HH)

    local fx = best.cx + best.nx * PANEL_FACE
    local fz = best.cz + best.nz * PANEL_FACE

    portals[slot] = {
        x = fx + best.rx * lx,
        y = best.cy + ly,
        z = fz + best.rz * lx,
        nx = best.nx,
        nz = best.nz,
        rx = best.rx,
        rz = best.rz,
    }

    teleCooldown = 0.25
    return true
end

------------------------------------------------------------------
-- Cube handling
------------------------------------------------------------------

local function toggleCube()
    if cube.held then
        cube.held = false
        cube.vy = -0.5
        return
    end

    local ex = px
    local ey = py + EYE_HEIGHT
    local ez = pz

    local dx = cube.x - ex
    local dy = cube.y - ey
    local dz = cube.z - ez
    local dist = sqrt(dx * dx + dy * dy + dz * dz)

    if dist > 3.0 or dist < 0.001 then
        return
    end

    local dot = (dx * dirX + dy * dirY + dz * dirZ) / dist
    if dot < 0.55 then
        return
    end

    cube.held = true
    cube.vy = 0.0
end

local function groundHeightAt(x, z, maxY)
    local best = nil

    for i = 1, #solids do
        local b = solids[i]
        if x > b.x0 and x < b.x1 and z > b.z0 and z < b.z1 then
            if b.y1 <= maxY + 0.06 then
                if best == nil or b.y1 > best then
                    best = b.y1
                end
            end
        end
    end

    return best
end

------------------------------------------------------------------
-- Teleport through portals
------------------------------------------------------------------

local function teleport(entry, exit)
    local arx, arz = entry.rx, entry.rz
    local anx, anz = entry.nx, entry.nz

    local dx = px - entry.x
    local dz = pz - entry.z

    local lx = dx * arx + dz * arz
    local ly = (py + BODY_Y) - entry.y
    local lz = dx * anx + dz * anz

    -- exit just in front of the destination portal
    local ex = exit.x + exit.rx * lx + exit.nx * 0.55
    local ey = exit.y + ly
    local ez = exit.z + exit.rz * lx + exit.nz * 0.55

    px, pz = ex, ez
    py = ey - BODY_Y

    -- the portal pair mirrors the axis perpendicular to the surface,
    -- so the normal component flips and the player leaves the exit wall
    local va = vx * arx + vz * arz
    local vn = vx * anx + vz * anz
    vx = exit.rx * va - exit.nx * vn
    vz = exit.rz * va - exit.nz * vn

    -- transform view direction the same way
    local da = dirX * arx + dirZ * arz
    local dn = dirX * anx + dirZ * anz
    local ndx = exit.rx * da - exit.nx * dn
    local ndz = exit.rz * da - exit.nz * dn
    local ndy = dirY

    yaw = atan2(ndx, -ndz)
    pitch = atan2(ndy, sqrt(ndx * ndx + ndz * ndz))

    teleCooldown = 0.55
end

local function portalTriggers(entry, exit)
    local dx = px - entry.x
    local dz = pz - entry.z

    local lx = dx * entry.rx + dz * entry.rz
    local ly = (py + BODY_Y) - entry.y
    local lz = dx * entry.nx + dz * entry.nz

    if lz > -0.85 and lz < 0.85 and abs(lx) < 0.95 and abs(ly) < 1.80 then
        -- only when the player is actually walking into the portal
        local wn = wishX * entry.nx + wishZ * entry.nz
        if wn < -0.30 then
            teleport(entry, exit)
            return true
        end
    end

    return false
end

------------------------------------------------------------------
-- Player collision
------------------------------------------------------------------

local function playerOverlaps(b)
    return (px + PLAYER_R > b.x0) and (px - PLAYER_R < b.x1)
        and (pz + PLAYER_R > b.z0) and (pz - PLAYER_R < b.z1)
        and (py + PLAYER_H > b.y0) and (py < b.y1)
end

local function movePlayer(dt)
    -- X axis
    px = px + vx * dt
    for i = 1, #solids do
        local b = solids[i]
        if playerOverlaps(b) then
            if vx > 0.0 then
                px = b.x0 - PLAYER_R
            elseif vx < 0.0 then
                px = b.x1 + PLAYER_R
            end
            vx = 0.0
        end
    end

    -- Z axis
    pz = pz + vz * dt
    for i = 1, #solids do
        local b = solids[i]
        if playerOverlaps(b) then
            if vz > 0.0 then
                pz = b.z0 - PLAYER_R
            elseif vz < 0.0 then
                pz = b.z1 + PLAYER_R
            end
            vz = 0.0
        end
    end

    -- Y axis
    py = py + vy * dt
    onGround = false
    for i = 1, #solids do
        local b = solids[i]
        if playerOverlaps(b) then
            if vy <= 0.0 then
                py = b.y1
                vy = 0.0
                onGround = true
            else
                py = b.y0 - PLAYER_H
                vy = 0.0
            end
        end
    end
end

------------------------------------------------------------------
-- Touch input (Android)
------------------------------------------------------------------

local touchButtons = {}

local function rebuildTouchButtons(w, h, s)
    local key = w .. "x" .. h .. "x" .. string.format("%.2f", s)
    if key == touchLayoutKey then
        return
    end
    touchLayoutKey = key

    touchButtons = {
        { id = "blue", label = "BLUE", x = w - 82 * s, y = h - 84 * s, r = 38 * s },
        { id = "orange", label = "ORNG", x = w - 176 * s, y = h - 84 * s, r = 38 * s },
        { id = "jump", label = "JUMP", x = w - 82 * s, y = h - 178 * s, r = 38 * s },
        { id = "cube", label = "CUBE", x = w - 176 * s, y = h - 178 * s, r = 38 * s },
    }
end

local function fireAction(id)
    if won then
        resetGame()
        return
    end

    if id == "blue" then
        placePortal("blue")
    elseif id == "orange" then
        placePortal("orange")
    elseif id == "jump" then
        jumpQueued = true
    elseif id == "cube" then
        toggleCube()
    end
end

local function updateTouches(w, h, s)
    local count = rl.GetTouchPointCount()
    local seen = {}

    for i = 0, count - 1 do
        local pos = rl.GetTouchPosition(i)
        local id = rl.GetTouchPointId(i)
        local tx, ty = pos.x, pos.y
        seen[id] = true

        local t = touches[id]
        if t == nil then
            t = { x = tx, y = ty, role = nil }
            touches[id] = t

            local hit = nil
            for k = 1, #touchButtons do
                local b = touchButtons[k]
                local dx = tx - b.x
                local dy = ty - b.y
                if dx * dx + dy * dy < (b.r * 1.25) * (b.r * 1.25) then
                    hit = b
                    break
                end
            end

            if hit ~= nil then
                t.role = "button"
                pendingAction = hit.id
            elseif tx < w * 0.45 and ty > h * 0.45 then
                t.role = "move"
                joy.active = true
                joy.ox, joy.oy = tx, ty
                joy.dx, joy.dy = 0.0, 0.0
            else
                t.role = "look"
            end
        else
            if t.role == "look" then
                yaw = yaw + (tx - t.x) * TOUCH_SENS
                pitch = pitch - (ty - t.y) * TOUCH_SENS
            elseif t.role == "move" then
                joy.dx = tx - joy.ox
                joy.dy = ty - joy.oy
            end
            t.x, t.y = tx, ty
        end
    end

    for id, t in pairs(touches) do
        if not seen[id] then
            if t.role == "move" then
                joy.active = false
                joy.dx, joy.dy = 0.0, 0.0
            end
            touches[id] = nil
        end
    end

    local radius = 70 * s
    local jx, jy = joy.dx, joy.dy
    local jl = sqrt(jx * jx + jy * jy)

    if jl > radius then
        jx = jx / jl * radius
        jy = jy / jl * radius
        jl = radius
    end

    if jl > 0.0001 then
        joy.nx = jx / radius
        joy.ny = jy / radius
    else
        joy.nx, joy.ny = 0.0, 0.0
    end
end

------------------------------------------------------------------
-- Update: look and actions
------------------------------------------------------------------

local function updateLook(dt, w, h, s)
    if won then
        if IS_ANDROID and time - winTime > 0.6
            and rl.GetTouchPointCount() > 0 then
            resetGame()
        end
    elseif IS_ANDROID then
        updateTouches(w, h, s)
    else
        local md = rl.GetMouseDelta()
        yaw = yaw + md.x * MOUSE_SENS
        pitch = pitch - md.y * MOUSE_SENS
    end

    if rl.IsKeyPressed(rl.KEY_R) then
        resetGame()
    end

    pitch = clamp(pitch, -1.35, 1.35)
    yaw = yaw % TWO_PI

    local cp = cos(pitch)
    dirX = sin(yaw) * cp
    dirY = sin(pitch)
    dirZ = -cos(yaw) * cp

    if won then
        return
    end

    if IS_ANDROID then
        if pendingAction ~= nil then
            fireAction(pendingAction)
            pendingAction = nil
        end
    else
        if rl.IsMouseButtonPressed(rl.MOUSE_BUTTON_LEFT) then
            placePortal("blue")
        end
        if rl.IsMouseButtonPressed(rl.MOUSE_BUTTON_RIGHT) then
            placePortal("orange")
        end
        if rl.IsKeyPressed(rl.KEY_E) then
            toggleCube()
        end
        if rl.IsKeyPressed(rl.KEY_SPACE) then
            jumpQueued = true
        end
    end
end

------------------------------------------------------------------
-- Update: movement, portals and physics
------------------------------------------------------------------

local function updateMovement(dt)
    local fwd, strafe = 0.0, 0.0

    if not won then
        if IS_ANDROID then
            fwd = -joy.ny
            strafe = joy.nx
        else
            if rl.IsKeyDown(rl.KEY_W) then fwd = fwd + 1.0 end
            if rl.IsKeyDown(rl.KEY_S) then fwd = fwd - 1.0 end
            if rl.IsKeyDown(rl.KEY_D) then strafe = strafe + 1.0 end
            if rl.IsKeyDown(rl.KEY_A) then strafe = strafe - 1.0 end
        end
    end

    local wl = sqrt(fwd * fwd + strafe * strafe)
    if wl > 1.0 then
        fwd, strafe = fwd / wl, strafe / wl
    end

    wishX = sin(yaw) * fwd + cos(yaw) * strafe
    wishZ = -cos(yaw) * fwd + sin(yaw) * strafe

    if not won and teleCooldown <= 0.0
        and portals.blue ~= nil and portals.orange ~= nil then
        if not portalTriggers(portals.blue, portals.orange) then
            portalTriggers(portals.orange, portals.blue)
        end
    end

    if won then
        vx, vz = 0.0, 0.0
        return
    end

    local accel = onGround and 14.0 or 4.5
    local k = 1.0 - math.exp(-accel * dt)

    vx = lerp(vx, wishX * WALK_SPEED, k)
    vz = lerp(vz, wishZ * WALK_SPEED, k)

    if not onGround then
        vy = vy - GRAVITY * dt
    end

    if jumpQueued and onGround then
        vy = JUMP_SPEED
        onGround = false
    end
    jumpQueued = false

    movePlayer(dt)

    if py < -4.0 then
        resetPlayer()
        toast("You fell! Respawning...", 1.6)
    end

    if pz < -14.7 and abs(px) < 1.15 and py < 2.6 then
        won = true
        winTime = time
        cube.held = false
    end

    -- head bob
    local speed2d = sqrt(vx * vx + vz * vz)
    if onGround and speed2d > 0.4 then
        bobPhase = bobPhase + dt * speed2d * 1.7
        bobOffset = sin(bobPhase) * 0.035
    else
        bobOffset = lerp(bobOffset, 0.0, min(1.0, dt * 8.0))
    end
end

------------------------------------------------------------------
-- Update: cube, button and exit door
------------------------------------------------------------------

local function updateCubeAndDoor(dt)
    if cube.held then
        local hx = px + dirX * 1.45 + cos(yaw) * 0.38
        local hy = py + EYE_HEIGHT + dirY * 1.45 - 0.42
        local hz = pz + dirZ * 1.45 + sin(yaw) * 0.38

        cube.x, cube.y, cube.z = hx, hy, hz
        cube.vy = 0.0
    else
        cube.vy = cube.vy - GRAVITY * dt
        cube.y = cube.y + cube.vy * dt

        local ground = groundHeightAt(cube.x, cube.z, cube.y - CUBE_H + 0.05)
        if ground ~= nil and cube.y - CUBE_H <= ground then
            cube.y = ground + CUBE_H
            cube.vy = 0.0
        end

        if cube.x < -7.4 then cube.x = -7.4 end
        if cube.x > 7.4 then cube.x = 7.4 end
        if cube.z < -13.9 then cube.z = -13.9 end
        if cube.z > 5.9 then cube.z = 5.9 end

        if cube.y < -4.0 then
            resetCube()
            toast("The cube fell! It is back at the start.", 1.8)
        end
    end

    local bdx = cube.x - BUTTON.x
    local bdz = cube.z - BUTTON.z
    buttonPressed = (not cube.held)
        and (bdx * bdx + bdz * bdz < 0.95 * 0.95)
        and (cube.y - CUBE_H < 0.22)

    buttonAnim = lerp(buttonAnim, buttonPressed and 1.0 or 0.0,
        min(1.0, dt * 10.0))

    local doorTarget = buttonPressed and 1.0 or 0.0
    if doorT < doorTarget then
        doorT = min(doorTarget, doorT + dt * 1.8)
    elseif doorT > doorTarget then
        doorT = max(doorTarget, doorT - dt * 1.8)
    end

    door.y0 = doorT * 3.0
    door.y1 = door.y0 + 3.04
end

------------------------------------------------------------------
-- Update: camera
------------------------------------------------------------------

local function updateCamera()
    local ex = px
    local ey = py + EYE_HEIGHT + bobOffset
    local ez = pz

    camera.position.x = ex
    camera.position.y = ey
    camera.position.z = ez
    camera.target.x = ex + dirX
    camera.target.y = ey + dirY
    camera.target.z = ez + dirZ
end

------------------------------------------------------------------
-- Update
------------------------------------------------------------------

local function update(dt)
    time = time + dt

    if teleCooldown > 0.0 then
        teleCooldown = teleCooldown - dt
    end

    if toastTimer > 0.0 then
        toastTimer = toastTimer - dt
        if toastTimer <= 0.0 then
            toastText = nil
        end
    end

    local w = rl.GetScreenWidth()
    local h = rl.GetScreenHeight()
    local s = clamp(h / 720.0, 0.75, 2.0)

    if IS_ANDROID then
        rebuildTouchButtons(w, h, s)
    end

    updateLook(dt, w, h, s)
    updateMovement(dt)
    updateCubeAndDoor(dt)
    updateCamera()
end

------------------------------------------------------------------
-- 3D drawing helpers
------------------------------------------------------------------

local function drawBox(b)
    local cx = (b.x0 + b.x1) * 0.5
    local cy = (b.y0 + b.y1) * 0.5
    local cz = (b.z0 + b.z1) * 0.5
    rl.DrawCubeV(
        V(cx, cy, cz),
        V(b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0),
        b.color
    )
end

local function drawGrid(x0, x1, z0, z1, step)
    local y = 0.02

    local x = x0
    while x <= x1 + 0.001 do
        rl.DrawLine3D(V(x, y, z0), V(x, y, z1), COL.floorLine)
        x = x + step
    end

    local z = z0
    while z <= z1 + 0.001 do
        rl.DrawLine3D(V(x0, y, z), V(x1, y, z), COL.floorLine)
        z = z + step
    end
end

local function drawEllipse(cx, cy, cz, rx, rz, nx, nz, scale, color)
    local segs = 22
    local hw = PORTAL_HW * scale
    local hh = PORTAL_HH * scale

    for i = 0, segs - 1 do
        local a1 = (i / segs) * TWO_PI
        local a2 = ((i + 1) / segs) * TWO_PI

        local c1, s1 = cos(a1), sin(a1)
        local c2, s2 = cos(a2), sin(a2)

        rl.DrawTriangle3D(
            V(cx, cy, cz),
            V(cx + rx * hw * c1, cy + hh * s1, cz + rz * hw * c1),
            V(cx + rx * hw * c2, cy + hh * s2, cz + rz * hw * c2),
            color
        )
    end
end

local function drawPortal(p, color, dark, glow, core)
    -- sit a little in front of the wall to avoid z-fighting
    local cx = p.x + p.nx * 0.025
    local cy = p.y
    local cz = p.z + p.nz * 0.025

    -- each layer is pushed slightly further out so the coplanar
    -- discs never fight over the depth buffer
    drawEllipse(cx, cy, cz, p.rx, p.rz, p.nx, p.nz, 1.14, glow)
    drawEllipse(cx + p.nx * 0.012, cy, cz + p.nz * 0.012,
        p.rx, p.rz, p.nx, p.nz, 1.00, color)
    drawEllipse(cx + p.nx * 0.024, cy, cz + p.nz * 0.024,
        p.rx, p.rz, p.nx, p.nz, 0.90, dark)
    drawEllipse(cx + p.nx * 0.036, cy, cz + p.nz * 0.036,
        p.rx, p.rz, p.nx, p.nz, 0.55, core)

    -- rim outline
    -- Drawn slightly in front of the last disc so the line never shares
    -- a depth plane with the glow layer.
    local rim = 0.048
    local rcx = p.x + p.nx * (0.025 + rim)
    local rcz = p.z + p.nz * (0.025 + rim)

    local segs = 30
    for i = 0, segs - 1 do
        local a1 = (i / segs) * TWO_PI
        local a2 = ((i + 1) / segs) * TWO_PI
        rl.DrawLine3D(
            V(rcx + p.rx * PORTAL_HW * cos(a1), cy + PORTAL_HH * sin(a1),
                rcz + p.rz * PORTAL_HW * cos(a1)),
            V(rcx + p.rx * PORTAL_HW * cos(a2), cy + PORTAL_HH * sin(a2),
                rcz + p.rz * PORTAL_HW * cos(a2)),
            color
        )
    end
end

------------------------------------------------------------------
-- 3D scene
------------------------------------------------------------------

local function drawWorld()
    -- solids
    for i = 1, #solids do
        drawBox(solids[i])
    end

    -- floor grids (inset from the walls so the boundary lines are not
    -- embedded in the wall faces)
    drawGrid(-7.96, 7.96, CHASM_Z1, 5.96, 2.0)
    drawGrid(-7.96, 7.96, -13.96, CHASM_Z0, 2.0)

    -- hazard stripes along the chasm (resting on the floor: no gap and
    -- no coplanar top face, since only the bottom touches the floor)
    rl.DrawCubeV(V(0.0, 0.025, CHASM_Z1 + 0.09), V(16.0, 0.05, 0.18), COL.hazard)
    rl.DrawCubeV(V(0.0, 0.025, CHASM_Z0 - 0.09), V(16.0, 0.05, 0.18), COL.hazard)

    -- chasm inner faces (darker so the pit reads well)
    -- Each face is 12 cm thick and overlaps the floor slab by 1 cm, so
    -- the visible face is inset inside the pit and the back face is
    -- buried in the floor: no coplanar surfaces and no gap.
    rl.DrawCubeV(V(0.0, -0.30, CHASM_Z1 - 0.05), V(16.0, 0.60, 0.12), COL.ceiling)
    rl.DrawCubeV(V(0.0, -0.30, CHASM_Z0 + 0.05), V(16.0, 0.60, 0.12), COL.ceiling)

    -- ceiling lights (the top 2 cm are buried in the ceiling)
    local lightZ = { 4.2, -1.0, -6.0, -11.0 }
    for i = 1, #lightZ do
        rl.DrawCubeV(V(0.0, 5.94, lightZ[i]), V(2.6, 0.16, 1.1), COL.light)
    end

    -- portalable panels
    --
    -- The back of every panel is buried 2 cm into the wall and the
    -- front face sits exactly on PANEL_FACE, the plane used by the
    -- portal raycast.  Nothing is coplanar with the wall.
    local panel_thick = PANEL_FACE + 0.02

    for i = 1, #panels do
        local p = panels[i]
        local fx = p.cx + p.nx * (PANEL_FACE - panel_thick * 0.5)
        local fz = p.cz + p.nz * (PANEL_FACE - panel_thick * 0.5)

        local sx, sz
        if abs(p.nx) > 0.5 then
            sx, sz = panel_thick, p.hw * 2.0
        else
            sx, sz = p.hw * 2.0, panel_thick
        end

        rl.DrawCubeV(V(fx, p.cy, fz), V(sx, p.hh * 2.0, sz), COL.panel)
        rl.DrawCubeWiresV(
            V(fx, p.cy, fz),
            V(sx + 0.01, p.hh * 2.0 + 0.01, sz + 0.01),
            COL.panelEdge
        )

        -- inner frame: 5 mm proud of the panel face and 2 cm behind the
        -- portal plane, so it never clips the portal discs
        local inx, inz
        if abs(p.nx) > 0.5 then
            inx, inz = 0.03, p.hw * 1.72
        else
            inx, inz = p.hw * 1.72, 0.03
        end
        rl.DrawCubeWiresV(
            V(fx + p.nx * 0.03, p.cy, fz + p.nz * 0.03),
            V(inx, p.hh * 1.72, inz),
            COL.panelEdge
        )
    end

    -- door frame (the top bar sits 2 cm above the opening so it does
    -- not share a plane with the wall)
    rl.DrawCubeV(V(0.0, 3.10, -14.04), V(2.6, 0.16, 0.12), COL.doorEdge)
    rl.DrawCubeV(V(-1.32, 1.53, -14.05), V(0.16, 3.26, 0.12), COL.doorEdge)
    rl.DrawCubeV(V(1.32, 1.53, -14.05), V(0.16, 3.26, 0.12), COL.doorEdge)

    -- exit status light
    rl.DrawSphere(
        V(0.0, 3.42, -14.02),
        0.11,
        buttonPressed and COL.buttonOn or COL.button
    )

    -- exit glow inside the corridor
    rl.DrawCubeV(V(0.0, 2.9, -16.0), V(1.6, 0.06, 1.6), COL.exitGlow)

    -- button
    rl.DrawCylinder(V(BUTTON.x, 0.0, BUTTON.z), 1.02, 1.06, 0.10, 26, COL.buttonBase)
    local press = buttonAnim * 0.06
    rl.DrawCylinder(
        V(BUTTON.x, 0.10 - press, BUTTON.z),
        0.74, 0.74, 0.06, 26,
        buttonPressed and COL.buttonOn or COL.button
    )

    -- cube
    local ch = CUBE_H * 2.0
    rl.DrawCubeV(V(cube.x, cube.y, cube.z), V(ch, ch, ch), COL.cube)
    rl.DrawCubeWiresV(V(cube.x, cube.y, cube.z), V(ch + 0.01, ch + 0.01, ch + 0.01), COL.cubeEdge)
    rl.DrawSphere(V(cube.x, cube.y, cube.z), 0.16, COL.cubeCore)

    -- portals
    if portals.blue ~= nil then
        drawPortal(portals.blue, COL.blue, COL.blueDark, COL.blueGlow, COL.blueCore)
    end
    if portals.orange ~= nil then
        drawPortal(portals.orange, COL.orange, COL.orangeDark, COL.orangeGlow, COL.orangeCore)
    end
end

------------------------------------------------------------------
-- HUD
------------------------------------------------------------------

local function drawTextShadow(text, x, y, size, color, shadowOffset)
    local o = shadowOffset or 2
    rl.DrawText(text, math.floor(x + o), math.floor(y + o), size, COL.shadow)
    rl.DrawText(text, math.floor(x), math.floor(y), size, color)
end

local function drawCentered(text, y, size, color, w)
    local tw = rl.MeasureText(text, size)
    drawTextShadow(text, (w - tw) * 0.5, y, size, color)
end

local function objectiveText()
    if won then
        return "Chamber complete."
    end

    local hasBlue = portals.blue ~= nil
    local hasOrange = portals.orange ~= nil

    if not hasBlue and not hasOrange then
        return "Aim at a light wall panel and fire BLUE and ORANGE portals."
    elseif not hasBlue then
        return "Fire the BLUE portal."
    elseif not hasOrange then
        return "Fire the ORANGE portal."
    elseif cube.held then
        return "Carry the cube through a portal, then drop it on the red button."
    elseif pz > 0.0 then
        return "Walk into a portal to cross the chasm. The cube is on this side."
    elseif not buttonPressed then
        return "Find the cube and press the red button with it."
    else
        return "The exit is open. Go through the door!"
    end
end

local function drawTouchUI(w, h, s)
    -- joystick
    local radius = 70 * s
    local bx, by

    if joy.active then
        bx, by = joy.ox, joy.oy
    else
        bx, by = 110 * s, h - 110 * s
    end

    rl.DrawCircle(math.floor(bx), math.floor(by), radius, COL.hudBgSoft)
    rl.DrawRing(V2(bx, by), radius - 3 * s, radius, 0, 360, 40, COL.hudEdge)

    local kx = clamp(joy.dx, -radius, radius)
    local ky = clamp(joy.dy, -radius, radius)
    rl.DrawCircle(math.floor(bx + kx), math.floor(by + ky), 26 * s, COL.hudBtnOn)
    rl.DrawRing(
        V2(bx + kx, by + ky),
        25 * s, 27 * s, 0, 360, 32, COL.hudEdge
    )

    -- action buttons
    for i = 1, #touchButtons do
        local b = touchButtons[i]
        rl.DrawCircle(math.floor(b.x), math.floor(b.y), b.r, COL.hudBtn)
        rl.DrawRing(V2(b.x, b.y), b.r - 2 * s, b.r, 0, 360, 36, COL.hudEdge)

        if b.id == "blue" then
            rl.DrawCircle(math.floor(b.x), math.floor(b.y), 7 * s, COL.blue)
        elseif b.id == "orange" then
            rl.DrawCircle(math.floor(b.x), math.floor(b.y), 7 * s, COL.orange)
        end

        local size = math.floor(13 * s)
        local tw = rl.MeasureText(b.label, size)
        rl.DrawText(
            b.label,
            math.floor(b.x - tw * 0.5),
            math.floor(b.y + b.r * 0.45),
            size,
            COL.hudDim
        )
    end
end

local function drawHUD()
    local w = rl.GetScreenWidth()
    local h = rl.GetScreenHeight()
    local s = clamp(h / 720.0, 0.75, 2.0)

    local titleSize = math.floor(20 * s)
    local bodySize = math.floor(15 * s)
    local hintSize = math.floor(17 * s)

    -- crosshair
    local cx = w * 0.5
    local cy = h * 0.5
    rl.DrawRing(V2(cx, cy), 5 * s, 6.5 * s, 0, 360, 32, COL.white)
    rl.DrawCircle(math.floor(cx), math.floor(cy), 1.4 * s, COL.white)

    -- top left panel
    local pw = min(w * 0.52, 520 * s)
    local ph = 82 * s
    rl.DrawRectangleRounded(R(16 * s, 16 * s, pw, ph), 0.22, 8, COL.hudBg)
    rl.DrawRectangleRoundedLines(R(16 * s, 16 * s, pw, ph), 0.22, 8, COL.hudEdge)

    drawTextShadow("TEST CHAMBER 01", 30 * s, 26 * s, titleSize, COL.hudAccent)
    drawTextShadow(
        "Cross the chasm - press the button - reach the exit",
        30 * s, 54 * s, bodySize, COL.hudDim
    )

    -- portal slots
    local sx = 30 * s
    local sy = h - 44 * s
    local slot = 22 * s

    rl.DrawCircle(math.floor(sx), math.floor(sy), slot, COL.hudBg)
    rl.DrawRing(V2(sx, sy), slot - 2 * s, slot, 0, 360, 32,
        portals.blue and COL.blue or COL.hudDim)
    if portals.blue then
        rl.DrawCircle(math.floor(sx), math.floor(sy), slot * 0.45, COL.blue)
    end

    local sx2 = sx + slot * 2.6
    rl.DrawCircle(math.floor(sx2), math.floor(sy), slot, COL.hudBg)
    rl.DrawRing(V2(sx2, sy), slot - 2 * s, slot, 0, 360, 32,
        portals.orange and COL.orange or COL.hudDim)
    if portals.orange then
        rl.DrawCircle(math.floor(sx2), math.floor(sy), slot * 0.45, COL.orange)
    end

    -- objective / hint
    local hint = objectiveText()
    drawCentered(hint, h - 64 * s, hintSize, COL.hudText, w)

    -- transient toast
    if toastText ~= nil and toastTimer > 0.0 then
        local a = clamp(toastTimer, 0.0, 1.0)
        local col = rl.Fade(COL.hudAccent, a)
        drawCentered(toastText, h * 0.30, hintSize, col, w)
    end

    -- desktop key help
    if not IS_ANDROID then
        local help = "WASD move   mouse look   LMB blue   RMB orange   E cube   SPACE jump   R restart"
        local hs = math.floor(13 * s)
        local tw = rl.MeasureText(help, hs)
        rl.DrawText(
            help,
            math.floor((w - tw) * 0.5),
            math.floor(h - 34 * s),
            hs,
            COL.hudDim
        )
    end

    if IS_ANDROID then
        drawTouchUI(w, h, s)
    end

    -- win overlay
    if won then
        rl.DrawRectangle(0, 0, w, h, rl.Fade(COL.black, 0.55))

        local bw = min(w * 0.7, 620 * s)
        local bh = 210 * s
        local bx = (w - bw) * 0.5
        local by = (h - bh) * 0.5

        rl.DrawRectangleRounded(R(bx, by, bw, bh), 0.16, 10, COL.hudBg)
        rl.DrawRectangleRoundedLines(R(bx, by, bw, bh), 0.16, 10, COL.hudAccent)

        local big = math.floor(38 * s)
        local mid = math.floor(18 * s)

        local t1 = "CHAMBER COMPLETE"
        local tw1 = rl.MeasureText(t1, big)
        drawTextShadow(t1, bx + (bw - tw1) * 0.5, by + 46 * s, big, COL.hudAccent)

        local t2 = IS_ANDROID and "Tap to play again" or "Press R to play again"
        local tw2 = rl.MeasureText(t2, mid)
        drawTextShadow(t2, bx + (bw - tw2) * 0.5, by + 122 * s, mid, COL.hudText)

        local t3 = "You solved test chamber 01"
        local small = math.floor(14 * s)
        local tw3 = rl.MeasureText(t3, small)
        rl.DrawText(
            t3,
            math.floor(bx + (bw - tw3) * 0.5),
            math.floor(by + 158 * s),
            small,
            COL.hudDim
        )
    end
end

------------------------------------------------------------------
-- Main loop
------------------------------------------------------------------

while not rl.WindowShouldClose() do
    local dt = rl.GetFrameTime()
    if dt > 0.1 then
        dt = 0.1
    end

    update(dt)

    rl.BeginDrawing()
    rl.ClearBackground(COL.bg)
    rl.BeginMode3D(camera)
    drawWorld()
    rl.EndMode3D()
    drawHUD()
    rl.EndDrawing()
end

rl.CloseWindow()
