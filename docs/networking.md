# Networking

Selene bundles LuaSocket and lua-enet for Android and desktop builds.

## LuaSocket

LuaSocket provides TCP, UDP, DNS and the higher-level HTTP/FTP/SMTP helpers.

```lua
local socket = require("socket")
local tcp = assert(socket.tcp())
tcp:settimeout(5)
assert(tcp:connect("example.com", 80))
tcp:send("GET / HTTP/1.1\\r\\nHost: example.com\\r\\nConnection: close\\r\\n\\r\\n")
local response = tcp:receive("*a")
tcp:close()
```

The HTTP helper is available as `require("socket.http")` and uses the bundled
`ltn12`, `socket.url`, and `socket.headers` modules.

## ENet

ENet is intended for game multiplayer over UDP, with optional reliable,
ordered packet delivery.

```lua
local enet = require("enet")

-- Server
local host = assert(enet.host_create("*:6789"))

-- In the update loop:
local event = host:service(0)
while event do
    if event.type == "receive" then
        print("Received:", event.data)
        event.peer:send("pong")
    elseif event.type == "connect" then
        print("Peer connected:", event.peer)
    elseif event.type == "disconnect" then
        print("Peer disconnected:", event.peer)
    end
    event = host:service()
end
```

On Android, the application manifest grants the normal INTERNET permission.
The application must still have network connectivity, and public servers may
require additional configuration such as TLS, authentication, or firewall rules.
