-- Selene Networking Lab
-- Três demonstrações reais de comunicação entre instâncias:
-- 1) Arena 2D multiplayer (ENet/UDP)
-- 2) Arena 3D multiplayer (ENet/UDP)
-- 3) Chat TCP (LuaSocket)
--
-- Execute esta pasta em duas instâncias/dispositivos na mesma LAN.
-- Em uma instância escolha HOST; na outra escolha JOIN e informe o IP do host.
-- ENet usa a porta 27880. O chat TCP usa a porta 27881.

-- Consome os módulos e bindings globais publicados pelo bootstrap da Selene.
assert(type(rl) == "table", "Binding Raylib global 'rl' indisponível.")
assert(type(socket) == "table", "LuaSocket não foi exposto globalmente.")
assert(type(enet) == "table", "lua-enet não foi exposto globalmente.")
assert(sel.socket == socket and selene.socket == socket and rl.socket == socket,
    "LuaSocket não está consistente nas tabelas sel, selene e rl.")
assert(sel.enet == enet and selene.enet == enet and rl.enet == enet,
    "ENet não está consistente nas tabelas sel, selene e rl.")

local W, H = 960, 600
local PORT_GAME, PORT_CHAT = 27880, 27881
local scene = { mode = "menu", title = "Selene Networking Lab" }
local address = ""
local player_name = "Jogador"
local status = "Selecione uma demonstração e escolha HOST ou JOIN."
local selection = "2d"
local input_mode = nil
local input_text = ""
local pointer_click = nil
local touch_was_down = false
local network = nil
local last_send = 0
local players = {}
local my_id = 1
local my_x, my_y = 0, 0
local chat_lines = {}
local chat_input = ""
local chat_input_focused = false
local soft_keyboard_open = false
local chat_sockets = {}
local chat_server = nil
local chat_client = nil
local chat_connecting = nil
local chat_connect_started_at = 0
local chat_send_queue = {}
local chat_buffer = {}


local function android_api()
    local api = rawget(_G, "selene")
    return type(api) == "table" and type(api.android) == "table" and api.android or nil
end

local function begin_text_input(mode, initial)
    input_mode = mode
    input_text = initial or ""
    local api = android_api()
    if api and type(api.isAvailable) == "function" then
        local ok, available = pcall(api.isAvailable)
        if ok and available then
            pcall(api.showSoftKeyboard)
            soft_keyboard_open = true
        end
    end
end

local function end_text_input()
    local api = android_api()
    if soft_keyboard_open and api then pcall(api.hideSoftKeyboard) end
    soft_keyboard_open = false
    input_mode = nil
end

local function read_soft_key(max_length, current)
    local api = android_api()
    if not api or type(api.isAvailable) ~= "function" then return current, false end
    local ok, available = pcall(api.isAvailable)
    if not ok or not available then return current, false end
    local read_ok, char = pcall(api.getLastSoftKeyChar)
    if not read_ok or type(char) ~= "string" or char == "" then return current, false end
    pcall(api.clearLastSoftKey)
    if char == "\n" or char == "\r" then return current, true end
    if char == "\b" then return current:sub(1, -2), false end
    if #current + #char <= max_length and char:match("^[%w%p ]$") or (#char > 1 and #current + #char <= max_length) then current = current .. char end
    return current, false
end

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
    if chat_connecting then close_quietly(chat_connecting); chat_connecting = nil end
    for i = 1, #chat_sockets do close_quietly(chat_sockets[i]) end
    chat_sockets = {}
    chat_buffer = {}
    chat_send_queue = {}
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
        network.started_at = now()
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

local function touch_movement()
    local count = rl.GetTouchPointCount()
    if not count or count <= 0 then return 0, 0 end
    local ok, p = pcall(rl.GetTouchPosition, 0)
    if not ok or not p then return 0, 0 end
    local x, y
    pcall(function() x, y = p.x, p.y end)
    if type(x) ~= "number" or type(y) ~= "number" then return 0, 0 end
    local pad_x, pad_y = 82, H - 92
    local dx, dy = x - pad_x, y - pad_y
    if math.abs(dx) > 78 or math.abs(dy) > 78 then return 0, 0 end
    local mx, my = 0, 0
    if math.abs(dx) > 20 then mx = dx > 0 and 1 or -1 end
    if math.abs(dy) > 20 then my = dy > 0 and 1 or -1 end
    return mx, my
end

local function draw_touch_pad()
    local x, y = 82, H - 92
    rl.DrawCircleV({ x = x, y = y }, 76, { r = 70, g = 90, b = 115, a = 120 })
    rl.DrawCircleV({ x = x, y = y }, 24, { r = 150, g = 175, b = 200, a = 180 })
    draw("TOQUE PARA MOVER", 16, H - 178, 12, rl.LIGHTGRAY)
end

local function update_enet(dt)
    if not network then return end
    if network.role == "client" and not network.connected
        and network.started_at and now() - network.started_at > 10 then
        reset_network()
        scene.mode = "menu"
        status = "Tempo esgotado ao conectar. Confira IP, Wi-Fi e firewall."
        return
    end
    local host = network.host
    local event = host:service(0)
    local processed_events = 0
    while event and processed_events < 64 do
        processed_events = processed_events + 1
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
    local touch_x, touch_y = touch_movement()
    local move_x = touch_x
    local move_y = touch_y
    if rl.IsKeyDown(rl.KEY_RIGHT) or rl.IsKeyDown(rl.KEY_D) then move_x = move_x + 1 end
    if rl.IsKeyDown(rl.KEY_LEFT) or rl.IsKeyDown(rl.KEY_A) then move_x = move_x - 1 end
    if rl.IsKeyDown(rl.KEY_DOWN) or rl.IsKeyDown(rl.KEY_S) then move_y = move_y + 1 end
    if rl.IsKeyDown(rl.KEY_UP) or rl.IsKeyDown(rl.KEY_W) then move_y = move_y - 1 end
    if move_x ~= 0 or move_y ~= 0 then
        local length = math.sqrt(move_x * move_x + move_y * move_y)
        my_x = my_x + (move_x / length) * speed
        my_y = my_y + (move_y / length) * speed
    end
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
    draw_touch_pad()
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
    draw("Toque no direcional para mover | ESC para voltar", 24, H - 32, 16, rl.LIGHTGRAY)
    draw_touch_pad()
end

local function start_chat(kind)
    reset_network()
    chat_lines = {}
    if kind == "host" then
        local server, err = socket.bind("*", PORT_CHAT)
        assert(server, err or "não foi possível abrir a porta TCP")
        chat_server = server
        chat_server:settimeout(0)
        status = "Servidor de chat ativo na porta " .. PORT_CHAT
    else
        assert(address ~= "", "Informe o IP LAN do computador HOST.")
        local client, err = socket.tcp()
        assert(client, err or "não foi possível criar socket TCP")
        client:settimeout(0)
        local connected, connect_err = client:connect(address, PORT_CHAT)
        if connected then
            chat_client = client
            chat_send_queue.client = {}
            status = "Conectado ao chat em " .. address
            chat_send_queue.client[1] = { data = player_name .. " entrou na conversa\n", first = 1 }
        elseif connect_err == "timeout" then
            chat_connecting = client
            chat_connect_started_at = now()
            status = "Conectando ao chat em " .. address .. "..."
        else
            close_quietly(client)
            error("TCP: " .. tostring(connect_err))
        end
    end
end

local function queue_tcp(sock, key, data)
    local queue = chat_send_queue[key]
    if not queue then queue = {}; chat_send_queue[key] = queue end
    queue[#queue + 1] = { data = data, first = 1 }
end

local function flush_tcp(sock, key)
    local queue = chat_send_queue[key]
    if not queue then return true end
    while #queue > 0 do
        local item = queue[1]
        local sent, err, last = sock:send(item.data, item.first)
        if sent then
            table.remove(queue, 1)
        elseif err == "timeout" then
            item.first = (last or (item.first - 1)) + 1
            return true
        else
            return false, err
        end
    end
    return true
end

local function broadcast_chat(line, except)
    add_chat(line)
    for i = #chat_sockets, 1, -1 do
        local client = chat_sockets[i]
        if client ~= except then queue_tcp(client, client, line .. "\n") end
    end
end

local function poll_tcp_lines(sock, buffer_key, on_line)
    local chunk, err, partial = sock:receive(4096)
    local bytes = chunk or partial
    if bytes and #bytes > 0 then
        chat_buffer[buffer_key] = (chat_buffer[buffer_key] or "") .. bytes
    end

    local buffer = chat_buffer[buffer_key] or ""
    if #buffer > 8192 then
        chat_buffer[buffer_key] = ""
        return "overflow"
    end
    while true do
        local newline = buffer:find("\n", 1, true)
        if not newline then break end
        local line = buffer:sub(1, newline - 1):gsub("\r$", "")
        buffer = buffer:sub(newline + 1)
        if line ~= "" then on_line(line) end
    end
    chat_buffer[buffer_key] = buffer
    return err
end

local function update_chat()
    if chat_server then
        -- Limite por frame: evita starvation da renderização sob muitas conexões.
        for _ = 1, 8 do
            local client = chat_server:accept()
            if not client then break end
            client:settimeout(0)
            if #chat_sockets >= 16 then
                close_quietly(client)
            else
                chat_sockets[#chat_sockets + 1] = client
                chat_buffer[client] = ""
                broadcast_chat("Sistema: novo participante conectado", client)
            end
        end
        for i = #chat_sockets, 1, -1 do
            local client = chat_sockets[i]
            local err = poll_tcp_lines(client, client, function(line)
                broadcast_chat(line, client)
            end)
            local send_ok = flush_tcp(client, client)
            if err == "closed" or err == "overflow" or not send_ok then
                close_quietly(client)
                table.remove(chat_sockets, i)
                chat_buffer[client] = nil
                chat_send_queue[client] = nil
            end
        end
    elseif chat_connecting then
        if now() - chat_connect_started_at > 10 then
            close_quietly(chat_connecting)
            chat_connecting = nil
            status = "Tempo esgotado no chat TCP. Confira IP e firewall."
        else
            local select_ok, _, writable = pcall(socket.select, {}, { chat_connecting }, 0)
            if select_ok and writable and #writable > 0 then
            local peer_ip = chat_connecting:getpeername()
            if peer_ip then
                chat_client = chat_connecting
                chat_connecting = nil
                chat_send_queue.client = {}
                queue_tcp(chat_client, "client", player_name .. " entrou na conversa\n")
                status = "Conectado ao chat em " .. address
            else
                close_quietly(chat_connecting)
                chat_connecting = nil
                status = "Falha TCP: conexão recusada ou host inacessível."
            end
            end
        end
    elseif chat_client then
        local err = poll_tcp_lines(chat_client, "client", add_chat)
        local send_ok = flush_tcp(chat_client, "client")
        if err == "closed" or not send_ok then
            status = "Conexão encerrada pelo servidor."
            close_quietly(chat_client)
            chat_client = nil
            chat_buffer.client = nil
            chat_send_queue.client = nil
        end
    end

    local submitted
    if chat_input_focused then
        chat_input, submitted = read_soft_key(120, chat_input)
    end
    if pointer_click then
        local w, h = rl.GetScreenWidth(), rl.GetScreenHeight()
        if pointer_click.x >= 12 and pointer_click.x <= w - 12
            and pointer_click.y >= h - 76 and pointer_click.y <= h - 18 then
            chat_input_focused = true
            local api = android_api()
            if api and type(api.isAvailable) == "function" then
                local ok, available = pcall(api.isAvailable)
                if ok and available then pcall(api.showSoftKeyboard); soft_keyboard_open = true end
            end
        end
    end
    if submitted or key(rl.KEY_ENTER) then
        if chat_input ~= "" then
            local message = player_name .. ": " .. chat_input
            if chat_client then
                queue_tcp(chat_client, "client", message .. "\n")
                add_chat(message)
            elseif chat_server then
                broadcast_chat(message)
            end
        end
        chat_input = ""
    end
    if key(rl.KEY_BACKSPACE) and #chat_input > 0 then chat_input = chat_input:sub(1, -2) end
    if not chat_input_focused then
        local ch = rl.GetCharPressed()
        while ch and ch > 0 do
            if ch >= 32 and ch <= 126 and #chat_input < 120 then chat_input = chat_input .. string.char(ch) end
            ch = rl.GetCharPressed()
        end
    end
end

local function draw_chat()
    local w, h = rl.GetScreenWidth(), rl.GetScreenHeight()
    local margin = math.max(12, math.floor(w * 0.04))
    local title_size = math.max(20, math.min(30, math.floor(w * 0.055)))
    local body_size = math.max(13, math.min(18, math.floor(w * 0.034)))
    rl.ClearBackground({ r = 20, g = 28, b = 40, a = 255 })
    draw("CHAT TCP", margin, 14, title_size, rl.RAYWHITE)
    draw(status, margin, 18 + title_size, body_size, rl.SKYBLUE)
    local input_h = 58
    local input_y = h - input_h - 12
    rl.DrawRectangle(margin, 72, w - margin * 2, math.max(80, input_y - 86), { r = 30, g = 42, b = 58, a = 255 })
    local visible = math.max(1, math.floor((input_y - 100) / (body_size + 10)))
    local first = math.max(1, #chat_lines - visible + 1)
    local y = 88
    for i = first, #chat_lines do
        draw(chat_lines[i], margin + 12, y, body_size, rl.RAYWHITE)
        y = y + body_size + 10
    end
    rl.DrawRectangle(margin, input_y, w - margin * 2, input_h, { r = 42, g = 58, b = 76, a = 255 })
    draw(chat_input .. (chat_input_focused and "" or "Toque para digitar..."), margin + 12, input_y + 18, body_size, rl.LIME)
end

local function start_demo(mode, role)
    reset_network()
    my_x, my_y = 0, 0
    local ok, err = pcall(function()
        if mode == "chat" then start_chat(role) else start_enet(role) end
    end)
    if not ok then
        reset_network()
        scene.mode = "menu"
        status = "Falha ao iniciar: " .. tostring(err)
        return false
    end
    scene.mode = mode
    return true
end

local function point_in_rect(px, py, x, y, w, h)
    return px >= x and px <= x + w and py >= y and py <= y + h
end

local function update_pointer()
    pointer_click = nil
    if rl.IsMouseButtonPressed(rl.MOUSE_BUTTON_LEFT or 0) then
        pointer_click = { x = rl.GetMouseX(), y = rl.GetMouseY() }
    end

    local touch_count = rl.GetTouchPointCount()
    local touching = touch_count and touch_count > 0
    if touching and not touch_was_down then
        local ok, p = pcall(rl.GetTouchPosition, 0)
        if ok and p then
            local x, y
            pcall(function() x, y = p.x, p.y end)
            if type(x) == "number" and type(y) == "number" then
                pointer_click = { x = x, y = y }
            end
        end
    end
    touch_was_down = not not touching
end

local function screen_size()
    local w, h = rl.GetScreenWidth(), rl.GetScreenHeight()
    if type(w) ~= "number" or w < 1 then w = W end
    if type(h) ~= "number" or h < 1 then h = H end
    return w, h
end

local function menu_update()
    local w, h = screen_size()
    local margin = math.max(12, math.floor(w * 0.04))
    local gap = 10
    local top = math.max(84, math.floor(h * 0.16))
    local row_h = math.max(104, math.min(142, math.floor(h * 0.19)))
    local card_w = w - margin * 2

    if input_mode == "address" then
        local submitted
        input_text, submitted = read_soft_key(48, input_text)
        if key(rl.KEY_BACKSPACE) and #input_text > 0 then input_text = input_text:sub(1, -2) end
        local ch = rl.GetCharPressed()
        while ch and ch > 0 do
            if ((ch >= 48 and ch <= 57) or ch == 46) and #input_text < 48 then input_text = input_text .. string.char(ch) end
            ch = rl.GetCharPressed()
        end
        if submitted or key(rl.KEY_ENTER) then
            if input_text ~= "" then address = input_text end
            end_text_input()
            status = "Servidor definido: " .. address
        end
    end

    if pointer_click then
        local px, py = pointer_click.x, pointer_click.y
        if input_mode == "address" then
            if point_in_rect(px, py, margin, top + 68, card_w, 52) then
                if input_text ~= "" then address = input_text end
                end_text_input()
                status = "Servidor definido: " .. address
            elseif point_in_rect(px, py, margin, top + 128, card_w, 48) then
                end_text_input()
            elseif point_in_rect(px, py, margin, top, card_w, 56) then
                begin_text_input("address", input_text)
            end
        else
        for i, item in ipairs({
            { id = "2d", y = top },
            { id = "3d", y = top + row_h + gap },
            { id = "chat", y = top + (row_h + gap) * 2 }
        }) do
            local y = item.y
            local button_y = y + row_h - 43
            local button_gap = 8
            local button_w = (card_w - button_gap) / 2
            if point_in_rect(px, py, margin, button_y, button_w, 38) then
                selection = item.id
                start_demo(item.id, "host")
                return
            elseif point_in_rect(px, py, margin + button_w + button_gap, button_y, button_w, 38) then
                selection = item.id
                if address == "" then
                    begin_text_input("address", address)
                    status = "Informe o IP LAN do computador HOST."
                else
                    start_demo(item.id, "join")
                end
                return
            elseif point_in_rect(px, py, margin, y, card_w, row_h - 48) then
                selection = item.id
                status = item.id == "2d" and "Arena 2D selecionada."
                    or item.id == "3d" and "Arena 3D selecionada."
                    or "Chat selecionado."
            end
        end

        local address_y = top + (row_h + gap) * 3 + 4
        if point_in_rect(px, py, margin, address_y, card_w, 42) then
            begin_text_input("address", address)
            status = "Digite o IP do host e confirme."
        end
        end
    end

    if key(rl.KEY_ONE) then selection = "2d" end
    if key(rl.KEY_TWO) then selection = "3d" end
    if key(rl.KEY_THREE) then selection = "chat" end
    if key(rl.KEY_A) and input_mode ~= "address" then
        input_mode = "address"
        input_text = address
    end
    if key(rl.KEY_H) then start_demo(selection, "host")
    elseif key(rl.KEY_J) and input_mode ~= "address" then start_demo(selection, "join") end
end

local function menu_draw()
    local w, h = screen_size()
    local margin = math.max(12, math.floor(w * 0.04))
    local gap = 10
    local top = math.max(84, math.floor(h * 0.16))
    local row_h = math.max(104, math.min(142, math.floor(h * 0.19)))
    local card_w = w - margin * 2
    local title_size = math.max(20, math.min(32, math.floor(w * 0.055)))
    local text_size = math.max(13, math.min(18, math.floor(w * 0.032)))

    rl.ClearBackground({ r = 15, g = 22, b = 35, a = 255 })
    draw("SELENE NETWORKING LAB", margin, 16, title_size, rl.RAYWHITE)
    draw("Demonstrações multiplayer", margin, 16 + title_size + 6, text_size, rl.SKYBLUE)

    if input_mode == "address" then
        rl.DrawRectangle(margin, top, card_w, 56, { r = 42, g = 58, b = 76, a = 255 })
        draw("IP DO HOST", margin + 12, top + 5, math.max(11, text_size - 3), rl.SKYBLUE)
        draw(input_text .. (soft_keyboard_open and "" or "_"), margin + 12, top + 27, text_size + 2, rl.RAYWHITE)
        rl.DrawRectangle(margin, top + 68, card_w, 52, { r = 38, g = 112, b = 76, a = 255 })
        draw("SALVAR ENDEREÇO", margin + 12, top + 83, text_size, rl.RAYWHITE)
        rl.DrawRectangle(margin, top + 128, card_w, 48, { r = 54, g = 70, b = 88, a = 255 })
        draw("CANCELAR", margin + 12, top + 141, text_size, rl.RAYWHITE)
        draw("Digite o IPv4 usando o teclado do Android.", margin, top + 190, text_size, rl.LIGHTGRAY)
        return
    end

    local items = {
        { id = "2d", title = "Arena 2D multiplayer", detail = "ENet / UDP - sincronização de movimento" },
        { id = "3d", title = "Arena 3D multiplayer", detail = "ENet / UDP - mundo 3D compartilhado" },
        { id = "chat", title = "Chat em tempo real", detail = "LuaSocket / TCP - mensagens entre clientes" }
    }
    for i, item in ipairs(items) do
        local y = top + (i - 1) * (row_h + gap)
        rl.DrawRectangle(margin, y, card_w, row_h, { r = 30, g = 42, b = 58, a = 255 })
        local selected = selection == item.id
        if selected then
            rl.DrawRectangleLines(margin, y, card_w, row_h, rl.LIME)
        end
        draw(item.title, margin + 12, y + 8, text_size + 2, rl.RAYWHITE)
        draw(item.detail, margin + 12, y + 32, math.max(11, text_size - 2), rl.LIGHTGRAY)

        local button_y = y + row_h - 43
        local button_gap = 8
        local button_w = (card_w - button_gap) / 2
        rl.DrawRectangle(margin, button_y, button_w, 38, { r = 38, g = 112, b = 76, a = 255 })
        rl.DrawRectangle(margin + button_w + button_gap, button_y, button_w, 38, { r = 42, g = 92, b = 145, a = 255 })
        draw("HOST", margin + 12, button_y + 10, text_size, rl.RAYWHITE)
        draw("JOIN", margin + button_w + button_gap + 12, button_y + 10, text_size, rl.RAYWHITE)
    end

    local address_y = top + (row_h + gap) * 3 + 4
    rl.DrawRectangle(margin, address_y, card_w, 42, { r = 42, g = 58, b = 76, a = 255 })
    draw("IP do host: " .. (input_mode == "address" and input_text .. "_" or address),
        margin + 10, address_y + 11, text_size, rl.RAYWHITE)

    if input_mode == "address" then
        local key_y = address_y + 52
        local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", "⌫" }
        local cols = 4
        local kw = (card_w - gap * (cols - 1)) / cols
        local kh = 34
        for i, value in ipairs(keys) do
            local col = (i - 1) % cols
            local row = math.floor((i - 1) / cols)
            local x = margin + col * (kw + gap)
            local y = key_y + row * (kh + gap)
            rl.DrawRectangle(x, y, kw, kh, { r = 54, g = 70, b = 88, a = 255 })
            draw(value, x + kw / 2 - 5, y + 8, text_size, rl.RAYWHITE)
        end
        local done_y = key_y + 3 * (kh + gap)
        rl.DrawRectangle(margin, done_y, card_w, 38, { r = 38, g = 112, b = 76, a = 255 })
        draw("CONFIRMAR IP", margin + 12, done_y + 10, text_size, rl.RAYWHITE)
    else
        draw("Toque em HOST ou JOIN. No desktop, H/J também funcionam.",
            margin, math.min(h - 38, address_y + 54), math.max(11, text_size - 2), rl.LIGHTGRAY)
    end

    draw(status, margin, h - 22, math.max(10, text_size - 3), rl.SKYBLUE)
end

scene.update = function(dt)
    local back_pressed = key(rl.KEY_ESCAPE) or key(rl.KEY_BACK or 4)
    if back_pressed then
        if soft_keyboard_open then
            end_text_input()
            chat_input_focused = false
        elseif scene.mode ~= "menu" then
            reset_network()
            scene.mode = "menu"
            status = "Demonstração encerrada."
        else
            return
        end
    end

    update_pointer()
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
    end_text_input()
end

-- main.lua é executado pelo dofile do bootstrap. A janela já pertence à
-- Selene; este loop usa a janela existente e não cria outra cena no Launcher.
rl.SetTargetFPS(60)
while not rl.WindowShouldClose() do
    local current_w, current_h = rl.GetScreenWidth(), rl.GetScreenHeight()
    if type(current_w) == "number" and current_w > 0 then W = current_w end
    if type(current_h) == "number" and current_h > 0 then H = current_h end
    scene.update(rl.GetFrameTime())
    rl.BeginDrawing()
    scene.draw()
    rl.EndDrawing()
end
reset_network()
end_text_input()
