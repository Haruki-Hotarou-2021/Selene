# Networking

Selene bundles LuaSocket and lua-enet for Android and desktop builds.

## LuaSocket

LuaSocket provides TCP, UDP, DNS and the higher-level HTTP/FTP/SMTP helpers.

```lua
local socket = socket -- global Selene (também disponível em sel.socket, selene.socket e rl.socket)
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
local enet = enet -- global Selene (também disponível em sel.enet, selene.enet e rl.enet)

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


## Demonstrações multiplayer

A pasta `examples/network_tests` contém o **Selene Networking Lab**, um único jogo com três demonstrações:

- **Arena 2D:** movimentação e sincronização de jogadores usando ENet/UDP.
- **Arena 3D:** movimentação e sincronização em uma cena 3D usando ENet/UDP.
- **Chat:** troca de mensagens em tempo real usando LuaSocket/TCP.

Execute a pasta em duas instâncias da Selene, preferencialmente em dois dispositivos conectados à mesma rede local. Na primeira instância, selecione a demonstração e pressione `H` para hospedar. Na segunda, selecione a mesma demonstração, pressione `A` para informar o endereço IP do host e `J` para entrar.

Controles do laboratório:

| Tecla | Ação |
| --- | --- |
| `1`, `2`, `3` | Selecionar Arena 2D, Arena 3D ou Chat |
| `H` | Hospedar a demonstração selecionada |
| `A` | Definir o IP do servidor |
| `J` | Entrar na demonstração selecionada |
| `WASD` / setas | Mover o jogador nas arenas (desktop) |
| Toque no direcional | Mover o jogador nas arenas (mobile) |
| `Enter` | Enviar mensagem no chat |
| `Esc` | Voltar ao menu |

Portas utilizadas: **27880/UDP** para as arenas ENet e **27881/TCP** para o chat. Libere essas portas no firewall do dispositivo que hospeda a demonstração. Para conexões pela internet, será necessário configurar roteamento/port forwarding ou um servidor acessível publicamente.


### Interface do laboratório

O menu apresenta as três demonstrações em uma lista vertical. Cada item possui ações **HOST** e **JOIN**, acionáveis por toque no Android e por clique do mouse no desktop. Ao escolher JOIN, use o campo de endereço para informar o IP do host; no Android, o campo abre o softkeyboard nativo por meio de `selene.android.showSoftKeyboard()`. O chat também usa o teclado virtual e aceita texto Unicode. As arenas oferecem controle de movimento por toque. No desktop, também é possível usar o teclado: `1/2/3` selecionam a demonstração, `H` hospeda, `J` entra e `A` edita o endereço.
