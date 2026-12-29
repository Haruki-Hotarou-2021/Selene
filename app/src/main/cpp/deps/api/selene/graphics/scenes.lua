-- selene.graphics.scenes
-- Gerenciamento de cenas e histórico de navegação da Selene.
--
-- Uso:
--   local scenes = require("selene.graphics.scenes")
--   scenes.push("screens/settings.lua") -- executa até a cena terminar/voltar
--   scenes.back()                       -- fecha a cena atual e volta à anterior
--   scenes.current()
--   scenes.history()
--
-- A pilha de histórico é independente da pilha interna de contextos do
-- Launcher. O Launcher apenas executa/encerra contextos; esta biblioteca
-- decide quais deles representam navegação do usuário.

local cached = package and package.loaded
local existing = cached and cached["selene.graphics.scenes"]
if type(existing) == "table" and existing._selene_scenes then
    return existing
end

local launcher = require("selene.launcher")
local file_config = {}
do
    local ok, value = pcall(require, "selene.config")
    if ok and type(value) == "table" then file_config = value end
end

local scenes = { _selene_scenes = true }
local entries = {}
local history_enabled = file_config.history ~= false
local orientation_isolation_enabled = file_config.orientation_isolation ~= false
local next_token = 0
local pending_replace = nil
local home_requested = false

local function label(path, opts)
    if type(path) == "string" then return path end
    if type(opts) == "table" and type(opts.name) == "string" then
        return opts.name
    end
    return "<scene>"
end

local function ensure_root()
    if #entries == 0 then
        local path = launcher.current_path()
        if path then
            entries[1] = { path = path, root = true, runtime_depth = launcher.runtime_depth() }
        end
    end
end

function scenes.set_root(path)
    assert(type(path) == "string" and path ~= "",
        "scenes.set_root: caminho da cena raiz inválido")
    entries = { { path = path, root = true, runtime_depth = launcher.runtime_depth() + 1 } }
    pending_replace = nil
    home_requested = false
    return true
end

function scenes.push(path, opts)
    assert(type(path) == "string" or type(path) == "function"
        or type(path) == "table",
        "scenes.push: esperado caminho, função/chunk ou tabela de cena")

    ensure_root()
    next_token = next_token + 1
    local entry = {
        path = label(path, opts),
        token = next_token,
        root = false,
        runtime_depth = launcher.runtime_depth() + 1,
    }

    if history_enabled then
        entries[#entries + 1] = entry
    end

    -- A configuração global pode ser sobrescrita para uma chamada específica.
    -- A opção é encaminhada ao Launcher, que aplica/restaura a orientação.
    local run_opts = {}
    if type(opts) == "table" then
        for key, value in pairs(opts) do run_opts[key] = value end
    end
    if run_opts.orientation_isolation == nil then
        run_opts.orientation_isolation = orientation_isolation_enabled
    end

    while true do
        local ok, run_ok, run_err, result = pcall(launcher.run, path, run_opts)

        if not ok then
            if history_enabled and entries[#entries] == entry then
                table.remove(entries)
            end
            error(run_ok, 0)
        end

        -- home() fecha as cenas filhas em cascata. Cada scenes.push()
        -- encerra também o contexto pai até a raiz ser devolvida ao bootstrap.
        if home_requested then
            if launcher.runtime_depth() == 1 then
                home_requested = false
            end
            return launcher.close_current()
        end

        -- replace() reaproveita a mesma posição do histórico e executa a
        -- nova cena no mesmo nível, sem deixar a cena substituída suspensa.
        if pending_replace and pending_replace.token == entry.token then
            path, opts = pending_replace.path, pending_replace.opts
            run_opts = {}
            if type(opts) == "table" then
                for key, value in pairs(opts) do run_opts[key] = value end
            end
            if run_opts.orientation_isolation == nil then
                run_opts.orientation_isolation = orientation_isolation_enabled
            end
            pending_replace = nil
            entry.path = label(path, opts)
            entry.runtime_depth = launcher.runtime_depth() + 1
        else
            if history_enabled and entries[#entries] == entry then
                table.remove(entries)
            end
            if not run_ok then return false, run_err end
            return true, result
        end
    end
end

function scenes.can_back()
    return history_enabled and #entries > 1
end

function scenes.back()
    if not scenes.can_back() then return false end
    table.remove(entries)
    return launcher.close_current()
end

function scenes.pop()
    return scenes.back()
end

function scenes.replace(path, opts)
    assert(type(path) == "string" or type(path) == "function"
        or type(path) == "table",
        "scenes.replace: esperado caminho, função/chunk ou tabela de cena")
    local current = entries[#entries]
    if not history_enabled or not current or current.root or not current.token then
        return false
    end
    pending_replace = {
        token = current.token,
        path = path,
        opts = opts,
    }
    return launcher.close_current()
end

function scenes.home()
    if not history_enabled or #entries <= 1 then return false end
    local root = entries[1]
    entries = root and { root } or {}
    pending_replace = nil
    home_requested = true
    return launcher.close_current()
end

-- Chamado pelo tratamento global de ESC/Voltar no Launcher.
-- Não envolve a pilha de execução: apenas decide se há uma cena anterior.
function scenes._handle_back()
    if not scenes.can_back() then return false end
    table.remove(entries)
    return true
end

function scenes.current()
    ensure_root()
    local entry = entries[#entries]
    return entry and entry.path or nil
end

function scenes.history()
    ensure_root()
    local result = {}
    for i = 1, #entries do
        result[i] = entries[i].path
    end
    return result
end

function scenes.depth()
    ensure_root()
    return #entries
end

function scenes.owns_current()
    local entry = entries[#entries]
    return entry ~= nil and entry.runtime_depth == launcher.runtime_depth()
end

function scenes.is_history_enabled()
    return history_enabled
end

function scenes.set_history_enabled(enabled)
    assert(type(enabled) == "boolean",
        "scenes.set_history_enabled: esperado boolean")
    local previous = history_enabled
    history_enabled = enabled
    if not enabled and #entries > 1 then
        local root = entries[1]
        entries = root and { root } or {}
        pending_replace = nil
        home_requested = false
    end
    return previous
end

function scenes.enable_history()
    return scenes.set_history_enabled(true)
end

function scenes.disable_history()
    return scenes.set_history_enabled(false)
end

-- Isola a orientação Android de cada contexto de cena. Quando desativado,
-- a orientação solicitada por uma cena permanece ativa ao retornar.
function scenes.is_orientation_isolation_enabled()
    return orientation_isolation_enabled
end

function scenes.set_orientation_isolation(enabled)
    assert(type(enabled) == "boolean",
        "scenes.set_orientation_isolation: esperado boolean")
    local previous = orientation_isolation_enabled
    orientation_isolation_enabled = enabled
    return previous
end

-- Alias de navegação para manter uma nomenclatura mais natural em projetos.
scenes.goTo = scenes.push

if package and package.loaded then
    package.loaded["selene.graphics.scenes"] = scenes
    package.loaded["graphics.scenes"] = scenes
end

return scenes
