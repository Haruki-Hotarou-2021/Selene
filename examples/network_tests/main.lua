-- Selene Networking Lab
-- Três demonstrações reais de comunicação entre instâncias:
-- 1) Arena 2D multiplayer (ENet/UDP)
-- 2) Arena 3D multiplayer (ENet/UDP)
-- 3) Chat TCP (LuaSocket)
--
-- Execute esta pasta em duas instâncias/dispositivos na mesma LAN.
-- Em uma instância escolha HOST; na outra escolha JOIN e informe o IP do host.
-- ENet usa a porta 27880. O chat TCP usa a porta 27881.

local rl = require("raylib")
local enet = require("enet")
local socket = require("socket")

local W, H = 960, 600
local PORT_GAME, PORT_CHAT = 27880, 27881
local scene = { mode = "menu", title = "Selene Networking Lab" }
local address = "127.0.0.1"
local player_name = "Jogador"
local status = "Selecione uma demonstração e escolha HOST ou JOIN."
local selection = "2d"
local input_mode = nil
local input_text = ""
local network = nil
local last_send = 0
local players = {}
local my_id = 1
local my_x, my_y = 0, 0
local chat_lines = {}
local chat_input = ""
local chat_sockets = {}
local chat_server = nil
local chat_client = nil
local chat_buffer = {}

local function now()
    return socket.gettime()
end

local function close_quietly(value)
    if not value then return end
    if type(value.close) == "function" then
        pcall(value.close, value)
    elseif type(value.destroy) == "function" then
        pcall(value.destroy, value)
    end
end

local function draw(text, x, y, size, color)
    rl.DrawText(tostring(text), x, y, size, color)
end

local function key(code)
    return rl.IsKeyPressed(code)
end

local function add_chat(message)
    chat_lines[#chat_lines + 1] = tostring(message)
    while #chat_lines > 16 do table.remove(chat_lines, 1) end
end

local function reset_network()
    if network then
        close_quietly(network.host)
        network = nil
    end
    if chat_server then close_quietly(chat_server); chat_server = nil end
    if chat_client then close_quietly(chat_client); chat_client = nil end
    for i = 1, #chat_sockets do close_quietly(chat_sockets[i]) end
    chat_sockets = {}
    chat_buffer = {}
    players = {}
end

local function start_enet(kind)
    reset_network()
    local host
    if kind == "host" then
        host = assert(enet.host_create("*:" .. PORT_GAME, 16, 2))
        my_id = 1
        players[my_id] = { x = 0, y = 0, name = player_name }
        network = { host = host, role = "server" }
        status = "Servidor ENet ativo na porta " .. PORT_GAME
    else
        host = assert(enet.host_create(nil, 1, 2))
        local peer = assert(host:connect(address .. ":" .. PORT_GAME, 2))
        network = { host = host, role = "client", peer = peer, connected = false }
        status = "Conectando a " .. address .. ":" .. PORT_GAME .. "..."
    end
    last_send = 0
end

local function parse_game_packet(packet, peer)
    local kind, payload = packet:match("^([A-Z])|(.+)$")
    if kind == "W" then
        my_id = tonumber(payload) or my_id
        network.connected = true
        status = "Conectado. Jogador " .. my_id
    elseif kind == "P" and network.role == "server" then
        local x, y = payload:match("^([^|]+)|([^|]+)$")
        x, y = tonumber(x), tonumber(y)
        if x and y then
            local id = network.peer_ids[peer]
            if id then players[id] = { x = x, y = y, name = "Jogador " .. id } end
        end
    elseif kind == "S" then
        for item in payload:gmatch("[^;]+") do
            local id, x, y = item:match("^([^|]+)|([^|]+)|([^|]+)$")
            id, x, y = tonumber(id), tonumber(x), tonumber(y)
            if id and x and y then
                players[id] = { x = x, y = y, name = id == my_id and player_name or ("Jogador " .. id) }
            end
        end
    elseif kind == "D" then
        local id = tonumber(payload)
        if id then players[id] = nil end
    end
end

local function update_enet(dt)
    if not network then return end
    local host = network.host
    local event = host:service(0)
    while event do
        if event.type == "connect" and network.role == "server" then
            network.next_id = (network.next_id or 1) + 1
            local id = network.next_id
            network.peer_ids = network.peer_ids or {}
            network.peer_ids[event.peer] = id
            event.peer:send("W|" .. id, 0, "reliable")
            players[id] = { x = 0, y = 0, name = "Jogador " .. id }
            status = "Novo jogador conectado: " .. id
        elseif event.type == "receive" then
            parse_game_packet(event.data or "", event.peer)
        elseif event.type == "disconnect" and network.role == "server" then
            local id = network.peer_ids and network.peer_ids[event.peer]
            if id then
                players[id] = nil
                network.peer_ids[event.peer] = nil
            end
        end
        event = host:service(0)
    end

    local speed = 190 * dt
    if rl.IsKeyDown(rl.KEY_RIGHT) or rl.IsKeyDown(rl.KEY_D) then my_x = my_x + speed end
    if rl.IsKeyDown(rl.KEY_LEFT) or rl.IsKeyDown(rl.KEY_A) then my_x = my_x - speed end
    if rl.IsKeyDown(rl.KEY_DOWN) or rl.IsKeyDown(rl.KEY_S) then my_y = my_y + speed end
    if rl.IsKeyDown(rl.KEY_UP) or rl.IsKeyDown(rl.KEY_W) then my_y = my_y - speed end
    my_x = math.max(-420, math.min(420, my_x))
    my_y = math.max(-240, math.min(240, my_y))

    last_send = last_send + dt
    if last_send >= 0.05 then
        last_send = 0
        if network.role == "client" and network.connected then
            network.peer:send(string.format("P|%.1f|%.1f", my_x, my_y), 0, "unreliable")
        elseif network.role == "server" then
            players[my_id] = { x = my_x, y = my_y, name = player_name }
            local packet = "S|" .. my_id .. "|" .. my_x .. "|" .. my_y
            for id, player in pairs(players) do
                if id ~= my_id then
                    packet = packet .. ";" .. id .. "|" .. player.x .. "|" .. player.y
                end
            end
            for peer in pairs(network.peer_ids or {}) do
                peer:send(packet, 0, "unreliable")
            end
        end
    end
end

local function draw_2d()
    rl.ClearBackground({ r = 18, g = 24, b = 38, a = 255 })
    draw("ARENA 2D / ENet", 24, 18, 28, rl.RAYWHITE)
    draw(status, 24, 54, 16, rl.SKYBLUE)
    draw("WASD / setas para mover | ESC para voltar", 24, H - 32, 16, rl.LIGHTGRAY)
    rl.DrawRectangle(24, 92, W - 48, H - 150, { r = 28, g = 38, b = 55, a = 255 })
    for id, p in pairs(players) do
        local x, y = W / 2 + p.x, H / 2 + p.y
        local color = id == my_id and rl.LIME or rl.ORANGE
        rl.DrawCircleV({ x = x, y = y }, 18, color)
        draw(p.name or ("Jogador " .. id), x - 42, y + 24, 14, rl.RAYWHITE)
    end
    if network and network.role == "client" then
        rl.DrawCircleV({ x = W / 2 + my_x, y = H / 2 + my_y }, 18, rl.LIME)
    end
end

local function draw_3d()
    rl.ClearBackground({ r = 16, g = 22, b = 34, a = 255 })
    local camera = {
        position = { x = 12, y = 12, z = 12 },
        target = { x = 0, y = 0, z = 0 },
        up = { x = 0, y = 1, z = 0 },
        fovy = 45,
        projection = rl.CAMERA_PERSPECTIVE or 0
    }
    rl.BeginMode3D(camera)
    rl.DrawGrid(20, 1)
    for id, p in pairs(players) do
        local color = id == my_id and rl.LIME or rl.ORANGE
        rl.DrawCube({ x = p.x / 45, y = 1, z = p.y / 45 }, 1, 2, 1, color)
        rl.DrawCubeWires({ x = p.x / 45, y = 1, z = p.y / 45 }, 1, 2, 1, rl.RAYWHITE)
    end
    if network and network.role == "client" then
        rl.DrawCube({ x = my_x / 45, y = 1, z = my_y / 45 }, 1, 2, 1, rl.LIME)
    end
    rl.EndMode3D()
    draw("ARENA 3D / ENet", 24, 18, 28, rl.RAYWHITE)
    draw(status, 24, 54, 16, rl.SKYBLUE)
    draw("WASD / setas para mover | ESC para voltar", 24, H - 32, 16, rl.LIGHTGRAY)
end

local function start_chat(kind)
    reset_network()
    chat_lines = {}
    if kind == "host" then
        chat_server = assert(socket.bind("*", PORT_CHAT))
        chat_server:settimeout(0)
        status = "Servidor de chat ativo na porta " .. PORT_CHAT
    else
        chat_client = assert(socket.tcp())
        chat_client:settimeout(2)
        assert(chat_client:connect(address, PORT_CHAT))
        chat_client:settimeout(0)
        status = "Conectado ao chat em " .. address
        chat_client:send(player_name .. " entrou na conversa\n")
    end
end

local function broadcast_chat(line, except)
    add_chat(line)
    for i = #chat_sockets, 1, -1 do
        local client = chat_sockets[i]
        if client ~= except then
            local sent = client:send(line .. "\n")
            if not sent then
                close_quietly(client)
                table.remove(chat_sockets, i)
                chat_buffer[client] = nil
            end
        end
    end
end

local function poll_tcp_lines(sock, buffer_key, on_line)
    local chunk, err, partial = sock:receive(4096)
    local bytes = chunk or partial
    if bytes and #bytes > 0 then
        chat_buffer[buffer_key] = (chat_buffer[buffer_key] or "") .. bytes
    end

    local buffer = chat_buffer[buffer_key] or ""
    while true do
        local newline = buffer:find("\\n", 1, true)
        if not newline then break end
        local line = buffer:sub(1, newline - 1):gsub("\\r$", "")
        buffer = buffer:sub(newline + 1)
        if line ~= "" then on_line(line) end
    end
    chat_buffer[buffer_key] = buffer
    return err
end

local function update_chat()
    if chat_server then
        while true do
            local client = chat_server:accept()
            if not client then break end
            client:settimeout(0)
            chat_sockets[#chat_sockets + 1] = client
            chat_buffer[client] = ""
            broadcast_chat("Sistema: novo participante conectado", client)
        end
        for i = #chat_sockets, 1, -1 do
            local client = chat_sockets[i]
            local err = poll_tcp_lines(client, client, function(line)
                broadcast_chat(line, client)
            end)
            if err == "closed" then
                close_quietly(client)
                table.remove(chat_sockets, i)
                chat_buffer[client] = nil
            end
        end
    elseif chat_client then
        local err = poll_tcp_lines(chat_client, "client", add_chat)
        if err == "closed" then
            status = "Conexão encerrada pelo servidor."
            close_quietly(chat_client)
            chat_client = nil
            chat_buffer.client = nil
        end
    end

    if key(rl.KEY_ENTER) and chat_input ~= "" then
        local message = player_name .. ": " .. chat_input
        if chat_client then
            chat_client:send(message .. "\\n")
            add_chat(message)
        elseif chat_server then
            broadcast_chat(message)
        end
        chat_input = ""
    end
    if key(rl.KEY_BACKSPACE) and #chat_input > 0 then
        chat_input = chat_input:sub(1, -2)
    end
    local ch = rl.GetCharPressed()
    while ch and ch > 0 do
        if ch >= 32 and ch <= 126 and #chat_input < 120 then
            chat_input = chat_input .. string.char(ch)
        end
        ch = rl.GetCharPressed()
    end
end

local function draw_chat()
    rl.ClearBackground({ r = 20, g = 28, b = 40, a = 255 })
    draw("CHAT TCP / LuaSocket", 24, 18, 28, rl.RAYWHITE)
    draw(status, 24, 54, 16, rl.SKYBLUE)
    rl.DrawRectangle(24, 92, W - 48, H - 170, { r = 30, g = 42, b = 58, a = 255 })
    local first = math.max(1, #chat_lines - 13)
    local y = 108
    for i = first, #chat_lines do
        draw(chat_lines[i], 42, y, 17, rl.RAYWHITE)
        y = y + 30
    end
    rl.DrawRectangle(24, H - 66, W - 48, 42, { r = 42, g = 58, b = 76, a = 255 })
    draw("> " .. chat_input .. "_", 38, H - 56, 18, rl.LIME)
    draw("ENTER enviar | BACKSPACE apagar | ESC voltar", 24, H - 18, 13, rl.LIGHTGRAY)
end

local function start_demo(mode, role)
    scene.mode = mode
    my_x, my_y = 0, 0
    if mode == "chat" then
        start_chat(role)
    else
        start_enet(role)
    end
end

local function menu_update()
    if key(rl.KEY_ONE) then selection = "2d"; status = "Arena 2D selecionada." end
    if key(rl.KEY_TWO) then selection = "3d"; status = "Arena 3D selecionada." end
    if key(rl.KEY_THREE) then selection = "chat"; status = "Chat selecionado." end

    if key(rl.KEY_A) and not input_mode then
        input_mode = "address"
        input_text = address
        status = "Digite o IP do host e pressione ENTER."
    elseif input_mode == "address" then
        if key(rl.KEY_BACKSPACE) and #input_text > 0 then
            input_text = input_text:sub(1, -2)
        end
        local ch = rl.GetCharPressed()
        while ch and ch > 0 do
            if ch >= 32 and ch <= 126 and #input_text < 48 then
                input_text = input_text .. string.char(ch)
            end
            ch = rl.GetCharPressed()
        end
        if key(rl.KEY_ENTER) then
            if input_text ~= "" then address = input_text end
            input_mode = nil
            status = "Servidor definido: " .. address
        end
    end

    if key(rl.KEY_H) then
        start_demo(selection, "host")
    elseif key(rl.KEY_J) and not input_mode then
        start_demo(selection, "join")
    end
end

local function menu_draw()
    rl.ClearBackground({ r = 15, g = 22, b = 35, a = 255 })
    draw("SELENE NETWORKING LAB", 32, 28, 34, rl.RAYWHITE)
    draw("Demonstrações multiplayer entre duas instâncias", 34, 72, 18, rl.SKYBLUE)
    draw("1  Arena 2D multiplayer  - ENet / UDP", 48, 142, 22, rl.LIME)
    draw("2  Arena 3D multiplayer  - ENet / UDP", 48, 190, 22, rl.LIME)
    draw("3  Chat em tempo real    - LuaSocket / TCP", 48, 238, 22, rl.LIME)
    draw("Selecionada: " .. selection:upper(), 48, 310, 18, rl.LIME)
    draw("H  Iniciar como HOST     J  Entrar como JOIN", 48, 350, 17, rl.RAYWHITE)
    draw("A  Definir IP do servidor: " .. (input_mode and input_text .. "_" or address), 48, 384, 17, rl.RAYWHITE)
    draw("Use 1 / 2 / 3 para selecionar a demonstração.", 48, 430, 15, rl.LIGHTGRAY)
    draw("Portas: ENet " .. PORT_GAME .. " / TCP " .. PORT_CHAT, 48, 474, 15, rl.GRAY)
    draw(status, 48, 530, 16, rl.SKYBLUE)
end

scene.update = function(dt)
    if key(rl.KEY_ESCAPE) then
        if scene.mode ~= "menu" then
            reset_network()
            scene.mode = "menu"
            status = "Demonstração encerrada."
        else
            return
        end
    end

    if scene.mode == "menu" then
        menu_update()
    elseif scene.mode == "2d" or scene.mode == "3d" then
        update_enet(dt)
    elseif scene.mode == "chat" then
        update_chat()
    end
end

scene.draw = function()
    if scene.mode == "menu" then
        menu_draw()
    elseif scene.mode == "2d" then
        draw_2d()
    elseif scene.mode == "3d" then
        draw_3d()
    elseif scene.mode == "chat" then
        draw_chat()
    end
end

scene.unload = function()
    reset_network()
end

rl.InitWindow(W, H, "Selene Networking Lab")
rl.SetTargetFPS(60)
assert(type(launcher) == "table" and type(launcher.run) == "function",
    "Selene Launcher indisponível")
launcher.run(scene)
