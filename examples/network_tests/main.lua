-- Selene Networking Test Suite
-- Testes locais de LuaSocket e ENet. Não exige servidor externo.
-- Execute como jogo normal da Selene.

local socket = require("socket")
local mime = require("mime")
local ltn12 = require("ltn12")
local http = require("socket.http")
local url = require("socket.url")
local enet = require("enet")

local results = {}
local summary = { passed = 0, failed = 0 }
local running = true
local font_size = 20

local function record(name, ok, detail)
    results[#results + 1] = {
        name = name,
        ok = not not ok,
        detail = tostring(detail or (ok and "OK" or "Falhou"))
    }
    if ok then
        summary.passed = summary.passed + 1
    else
        summary.failed = summary.failed + 1
    end
end

local function test(name, fn)
    local ok, a, b = pcall(fn)
    if ok and a ~= false then
        record(name, true, b or a or "OK")
    else
        record(name, false, ok and (b or "retornou false") or a)
    end
end

local function close_quietly(obj)
    if obj and type(obj.close) == "function" then
        pcall(obj.close, obj)
    end
end

local function test_luasocket_modules()
    test("LuaSocket: require('socket')", function()
        assert(type(socket) == "table")
        assert(type(socket.tcp) == "function")
        assert(type(socket.udp) == "function")
        assert(type(socket.bind) == "function")
        return true, "módulo e construtores disponíveis"
    end)

    test("LuaSocket: MIME", function()
        assert(type(mime) == "table")
        assert(type(mime.b64) == "function")
        local encoded = mime.b64("Selene")
        assert(type(encoded) == "string" and #encoded > 0)
        return true, "Base64: " .. encoded:gsub("%s+", "")
    end)

    test("LuaSocket: LTN12", function()
        assert(type(ltn12) == "table")
        assert(type(ltn12.source) == "table")
        assert(type(ltn12.sink) == "table")
        return true, "source e sink disponíveis"
    end)

    test("LuaSocket: HTTP/URL", function()
        assert(type(http) == "table" and type(http.request) == "function")
        assert(type(url) == "table" and type(url.parse) == "function")
        local parsed = url.parse("http://localhost:8080/test?q=selene")
        assert(type(parsed) == "table")
        assert(parsed.host == "localhost")
        return true, "socket.http e socket.url carregados"
    end)

    test("LuaSocket: DNS localhost", function()
        local ip, err = socket.dns.toip("localhost")
        assert(ip, err or "não foi possível resolver localhost")
        return true, "localhost -> " .. tostring(ip)
    end)

    test("LuaSocket: versão", function()
        assert(type(socket._VERSION) == "string")
        return true, socket._VERSION
    end)
end

local function test_tcp_loopback()
    local server, client, accepted
    local port
    local payload = "SELENE_TCP_LOOPBACK"

    local ok, err = pcall(function()
        server = assert(socket.bind("127.0.0.1", 0))
        server:settimeout(0)
        local ip
        ip, port = server:getsockname()
        assert(port and port > 0, "porta TCP inválida")

        client = assert(socket.tcp())
        client:settimeout(2)
        assert(client:connect("127.0.0.1", port))

        server:settimeout(2)
        accepted = assert(server:accept())
        accepted:settimeout(2)

        assert(client:send(payload))
        local received = assert(accepted:receive(#payload))
        assert(received == payload, "conteúdo TCP diferente")

        local reply = "SELENE_TCP_REPLY"
        assert(accepted:send(reply))
        local response = assert(client:receive(#reply))
        assert(response == reply, "resposta TCP diferente")
    end)

    close_quietly(accepted)
    close_quietly(client)
    close_quietly(server)
    record("LuaSocket: TCP loopback (cliente/servidor)", ok, ok and ("porta " .. tostring(port) .. ", ida e volta") or err)
end

local function test_udp_loopback()
    local receiver, sender
    local port
    local payload = "SELENE_UDP_DATAGRAM"

    local ok, err = pcall(function()
        receiver = assert(socket.udp())
        assert(receiver:setsockname("127.0.0.1", 0))
        receiver:settimeout(2)
        local ip
        ip, port = receiver:getsockname()
        assert(port and port > 0, "porta UDP inválida")

        sender = assert(socket.udp())
        sender:settimeout(2)
        assert(sender:sendto(payload, "127.0.0.1", port))

        local data, from, from_port = assert(receiver:receivefrom())
        assert(data == payload, "datagrama UDP diferente")
        assert(from == "127.0.0.1" or from == "localhost", "origem UDP inesperada")
        assert(from_port and from_port > 0, "porta de origem UDP inválida")
    end)

    close_quietly(sender)
    close_quietly(receiver)
    record("LuaSocket: UDP loopback", ok, ok and ("porta " .. tostring(port) .. ", datagrama recebido") or err)
end

local function test_socket_select()
    local receiver, sender
    local ok, err = pcall(function()
        receiver = assert(socket.udp())
        assert(receiver:setsockname("127.0.0.1", 0))
        receiver:settimeout(0)
        local _, port = receiver:getsockname()

        sender = assert(socket.udp())
        assert(sender:sendto("SELECT_READY", "127.0.0.1", port))

        local readable = socket.select({ receiver }, nil, 2)
        assert(type(readable) == "table" and readable[1] == receiver, "select não sinalizou leitura")
        local data = assert(receiver:receive())
        assert(data == "SELECT_READY")
    end)
    close_quietly(sender)
    close_quietly(receiver)
    record("LuaSocket: select/readiness", ok, ok and "socket sinalizado como legível" or err)
end

local function test_enet()
    local server, client, server_peer, client_peer
    local port = 27941
    local reliable_message = "SELENE_ENET_RELIABLE"
    local reply_message = "SELENE_ENET_REPLY"

    local ok, err = pcall(function()
        server = assert(enet.host_create("*:" .. tostring(port), 8, 2))
        client = assert(enet.host_create(nil, 1, 2))
        client_peer = assert(client:connect("127.0.0.1:" .. tostring(port), 2))

        local connected = false
        local deadline = socket.gettime() + 5
        while socket.gettime() < deadline and not connected do
            local event = server:service(10)
            while event do
                if event.type == "connect" then
                    server_peer = event.peer
                    connected = true
                end
                event = server:service(0)
            end

            local client_event = client:service(0)
            while client_event do
                if client_event.type == "connect" then
                    connected = true
                end
                client_event = client:service(0)
            end
        end
        assert(connected, "timeout aguardando conexão ENet")

        assert(client_peer:send(reliable_message, 0, "reliable"))
        local received = false
        deadline = socket.gettime() + 5
        while socket.gettime() < deadline and not received do
            local event = server:service(10)
            while event do
                if event.type == "receive" and event.data == reliable_message then
                    server_peer = event.peer
                    received = true
                end
                event = server:service(0)
            end
        end
        assert(received, "servidor não recebeu pacote confiável")

        assert(server_peer:send(reply_message, 0, "reliable"))
        local replied = false
        deadline = socket.gettime() + 5
        while socket.gettime() < deadline and not replied do
            local event = client:service(10)
            while event do
                if event.type == "receive" and event.data == reply_message then
                    replied = true
                end
                event = client:service(0)
            end
        end
        assert(replied, "cliente não recebeu resposta ENet")

        client_peer:disconnect(0)
        client:flush()
    end)

    if client_peer then pcall(function() client_peer:disconnect_now(0) end) end
    close_quietly(client)
    close_quietly(server)
    record("ENet: conexão + envio confiável + resposta", ok, ok and ("porta " .. tostring(port) .. ", ida e volta") or err)
end

local function test_enet_api()
    test("ENet: módulo e construtor", function()
        assert(type(enet) == "table")
        assert(type(enet.host_create) == "function")
        return true, "enet.host_create disponível"
    end)
end

test_luasocket_modules()
test_tcp_loopback()
test_udp_loopback()
test_socket_select()
test_enet_api()
test_enet()

local function draw_text(text, x, y, size, color)
    if type(DrawText) == "function" then
        DrawText(text, x, y, size, color)
    end
end

function update()
    if type(WindowShouldClose) == "function" and WindowShouldClose() then
        running = false
    end
end

function draw()
    if type(ClearBackground) == "function" then
        ClearBackground(type(RAYWHITE) == "number" and RAYWHITE or { r = 245, g = 247, b = 250, a = 255 })
    end

    draw_text("SELENE - TESTES DE REDE", 24, 20, 28, type(DARKGRAY) == "number" and DARKGRAY or { r = 40, g = 45, b = 55, a = 255 })
    draw_text("LuaSocket + ENet | testes locais", 24, 55, 18, type(GRAY) == "number" and GRAY or { r = 110, g = 115, b = 125, a = 255 })

    local y = 100
    for i = 1, #results do
        local item = results[i]
        local status = item.ok and "[OK]" or "[FALHOU]"
        local color = item.ok and (type(DARKGREEN) == "number" and DARKGREEN or { r = 20, g = 130, b = 70, a = 255 })
            or (type(RED) == "number" and RED or { r = 190, g = 45, b = 45, a = 255 })
        draw_text(status .. " " .. item.name, 28, y, 18, color)
        draw_text(item.detail, 52, y + 21, 14, type(GRAY) == "number" and GRAY or { r = 110, g = 115, b = 125, a = 255 })
        y = y + 48
    end

    local total = summary.passed + summary.failed
    draw_text(
        string.format("Resultado: %d/%d aprovados | %d falhas", summary.passed, total, summary.failed),
        24, y + 8, 20,
        summary.failed == 0 and (type(DARKGREEN) == "number" and DARKGREEN or { r = 20, g = 130, b = 70, a = 255 })
            or (type(RED) == "number" and RED or { r = 190, g = 45, b = 45, a = 255 })
    )
    draw_text("Consulte também o console para detalhes de erros.", 24, y + 38, 14, type(GRAY) == "number" and GRAY or { r = 110, g = 115, b = 125, a = 255 })
end

function quit()
    running = false
end

-- Mantém o jogo aberto para leitura do relatório.
-- A Selene chama update/draw no ciclo normal do Launcher.
