--[[
  selene/hot_reload.lua

  Hot reload de arquivos .lua carregados pelo jogo.

  O C registra cada arquivo .lua carregado com sucesso (armazenamento,
  alias SAF e caminho relativo) e verifica o "stamp" (mtime + tamanho)
  aproximadamente uma vez por segundo.

  Quando algo muda:
    * WindowShouldClose() passa a retornar true, encerrando o loop do
      jogo sem fechar a janela;
    * CloseWindow() vira no-op enquanto a recarga está pendente;
    * o main() em C recria o estado Lua.  Como o InitWindow() da raylib
      inicializa a plataforma de verdade (não há mais o sistema "safe
      once"), no Android o aplicativo é reiniciado pelo AlarmManager
      quando já existe uma janela; sem janela, o estado é recriado no
      mesmo processo.

  Uso normal: nada a fazer.  O bootstrap instala os wrappers em
  `raylib` e `selene` antes de expor os globais.

  API extra (opcional):

      local hot = require("selene.hot_reload")
      hot.set_enabled(false)   -- desliga a verificação
      hot.reload()             -- força uma recarga no próximo frame
      hot.files()              -- lista de arquivos monitorados
]]

local M = {}

local native = nil

local ok_native, mod = pcall(require, "selene_hot_reload")
if ok_native and type(mod) == "table" then
    native = mod
end

M.native = native

--[[
  Registro global (por estado Lua) que mapeia wrapper -> original.
  Mantém a instalação idempotente e permite recuperar a função real
  caso o módulo seja recarregado.
]]
local registry = rawget(_G, "__selene_hot_reload_originals")

if type(registry) ~= "table" then
    registry = {}
    rawset(_G, "__selene_hot_reload_originals", registry)
end

local installed = {}

local function poll()
    if native == nil or type(native.poll) ~= "function" then
        return false
    end

    local ok, value = pcall(native.poll)
    return ok and value == true
end

local function pending()
    if native == nil or type(native.pending) ~= "function" then
        return false
    end

    local ok, value = pcall(native.pending)
    return ok and value == true
end

local function bind(target)
    if type(target) ~= "table" or installed[target] then
        return
    end

    installed[target] = true

    ------------------------------------------------------------------
    -- WindowShouldClose
    ------------------------------------------------------------------

    local original_close = rawget(target, "WindowShouldClose")

    if type(original_close) == "function" then
        local wrapper = function(...)
            local ok, closing = pcall(original_close, ...)

            if ok and closing then
                return true
            end

            return poll()
        end

        registry[wrapper] = original_close
        rawset(target, "WindowShouldClose", wrapper)
    end

    ------------------------------------------------------------------
    -- CloseWindow
    ------------------------------------------------------------------

    local original_close_window = rawget(target, "CloseWindow")

    if type(original_close_window) == "function" then
        local wrapper = function(...)
            if pending() then
                -- A janela precisa sobreviver à recarga.
                return false
            end

            return original_close_window(...)
        end

        registry[wrapper] = original_close_window
        rawset(target, "CloseWindow", wrapper)
    end
end

--- Instala os wrappers em uma tabela de módulo (raylib / selene).
function M.install(target)
    bind(target)
    return M
end

--- Liga/desliga a verificação de mudanças.
function M.set_enabled(value)
    if native ~= nil and type(native.set_enabled) == "function" then
        local ok = pcall(native.set_enabled, value and true or false)
        return ok
    end

    return false
end

function M.enabled()
    if native ~= nil and type(native.enabled) == "function" then
        local ok, value = pcall(native.enabled)
        return ok and value == true
    end

    return false
end

--- Força uma recarga no próximo frame.
function M.reload()
    if native ~= nil and type(native.reload) == "function" then
        local ok = pcall(native.reload)
        return ok
    end

    return false
end

--- Lista os arquivos monitorados: { { path = "...", backend = 1|2 }, ... }
function M.files()
    if native ~= nil and type(native.files) == "function" then
        local ok, value = pcall(native.files)

        if ok and type(value) == "table" then
            return value
        end
    end

    return {}
end

return M
