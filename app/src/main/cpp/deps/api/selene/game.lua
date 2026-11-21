-- Jogo 3D em Terceira Pessoa com Motor de Física Rígida 3D - Raylib Lua (rl)
-- Agora com suporte a GamePad (Teclado/Mouse continuam funcionando normalmente)
-- 1. CONFIGURAÇÕES DE RESOLUÇÃO (Filtro Pixelado)----------------------------------------------------------------------------------
local screenWidth = 1200
local screenHeight = 640
local virtualScreenWidth = 1200 --320
local virtualScreenHeight = 640 --180

local bit = require("bit")

local CYAN = rl.Color(0, 255, 255, 255)
rl.SetConfigFlags(bit.bor(rl.FLAG_WINDOW_RESIZABLE, rl.FLAG_WINDOW_HIGHDPI));
rl.InitWindow(screenWidth, screenHeight, "Física Rígida 3D Retro - Raylib Lua")
local target = rl.LoadRenderTexture(virtualScreenWidth, virtualScreenHeight)
local pixelFilterEnabled = true
rl.SetTextureFilter(target.texture, rl.TEXTURE_FILTER_POINT)
local sourceRec = {
    x = 0.0, 
    y = 0.0, 
    width = virtualScreenWidth, 
    height = -virtualScreenHeight 
}

local destRec = { 
    x = 0.0, 
    y = 0.0, 
    width = screenWidth, 
    height = screenHeight 
}

local origin2D = { 
    x = 0.0, 
    y = 0.0 
}

-- 2. CONFIGURAÇÕES DO PERSONAGEM (Cápsula Física Ciano)----------------------------------------------------------------------------------
local playerPos = {
    x = 0.0,
    y = 1.0, 
    z = 0.0 
}

local playerRadius = 0.4
local playerHeight = 1.8
local playerSpeed = 7.5
local playerVelocityY = 0.0
local isGrounded = false
local GRAVITY = 22.0
local JUMP_FORCE = 8.5

-- Mecânica de Carregar Objetos (Mouse)
local carriedObject = nil
local carryDistance = 2.5

-- 2.1 CONFIGURAÇÕES DO GAMEPAD -------------------------------------------------------------------------------------------------
local GAMEPAD_ID = 0            -- Primeiro controle conectado
local GAMEPAD_DEADZONE = 0.15   -- Ignora drift dos analógicos
local gamepadLookSensitivity = 3.0 -- Sensibilidade da câmera no analógico direito

-- 3. CONFIGURAÇÃO DA CÂMERA 3D (Terceira Pessoa)----------------------------------------------------------------------------------
local camera = {}
camera.position = { 
    x = 0.0,
    y = 5.0, 
    z = 10.0 
}

camera.target = { 
    x = 0.0, 
    y = 1.0, 
    z = 0.0 
}

camera.up = {
    x = 0.0, 
    y = 1.0, 
    z = 0.0 
}

camera.fovy = 60.0
camera.projection = rl.CAMERA_PERSPECTIVE
local cameraAngleH = 0.0
local cameraAngleV = 0.4
local cameraDistance = 6.0
local mouseSensitivity = 0.003

-- 4. CORPOS RÍGIDOS DO MUNDO (Entidades com propriedades físicas)------------------------------------------------------------------------------------ type: 1 = Estático (Verde), 2 = Dinâmico/Físico (Vermelho), 3 = Pegável (Cinza)
local entities = {
    -- PLATAFORMAS VERDES (Estáticas / Massa Infinita)
    { 
        type = 1, 
        shape = "cube", 
        pos = { 
            x = -4.0, 
            y = 0.5, 
            z = -4.0 
        }, 
        size = { 
            x = 3.0, 
            y = 1.0, 
            z = 3.0 
        }, 
        color = rl.GREEN, 
        velocity = {
            x=0, 
            y=0, 
            z=0
        } 
    },
    { 
        type = 1, 
        shape = "cube", 
        pos = { 
            x = -4.0, 
            y = 1.5, 
            z = -1.0 
        }, 
        size = { 
            x = 2.0, 
            y = 1.0, 
            z = 2.0 
        }, 
        color = rl.GREEN, 
        velocity = {
            x=0, 
            y=0, 
            z=0
        } 
    },
    
    -- OBJETOS VERMELHOS (Dinâmicos / Corpo Rígido com Peso e Inércia)
    { 
        type = 2, 
        shape = "cube", 
        pos = { 
            x = 3.0, 
            y = 3.0, 
            z = 3.0 
        }, 
        size = { 
            x = 1.0, 
            y = 1.0, 
            z = 1.0 
        }, 
        color = rl.RED, 
        velocity = {
            x=0,
            y=0, 
            z=0
        }, 
        mass = 1.0 
    },
    { 
        type = 2, 
        shape = "sphere", 
        pos = { 
            x = 5.0, 
            y = 4.0, 
            z = 0.0 
        }, 
        radius = 0.5, 
        color = rl.RED, 
        velocity = {
            x=0, 
            y=0, 
            z=0
        }, 
        mass = 0.8 
    },
    { 
        type = 2, 
        shape = "cube", 
        pos = { 
            x = 3.0, 
            y = 5.0, 
            z = 3.0 
        }, 
        size = { 
            x = 0.8, 
            y = 0.8, 
            z = 0.8 
        }, 
        color = rl.RED, 
        velocity = {
            x=0, 
            y=0, 
            z=0
        }, 
        mass = 0.5 
    }, -- Pilha de caixas!

    -- OBJETOS CINZA (Pegáveis / Carregáveis)
    { 
        type = 3, 
        shape = "cube", 
        pos = { 
            x = 0.0, 
            y = 0.4, 
            z = 4.0 
        }, 
        size = { 
            x = 0.8, 
            y = 0.8, 
            z = 0.8 
        }, 
        color = rl.GRAY, 
        velocity = {
            x=0, 
            y=0, 
            z=0
        } 
    },
    { 
        type = 3, 
        shape = "sphere", 
        pos = { 
            x = -2.0, 
            y = 0.5, 
            z = 3.0 
        }, 
        radius = 0.5, 
        color = rl.GRAY, 
        velocity = {
            x=0, 
            y=0, 
            z=0
        } 
    }
}

-- 5. MATEMÁTICA E CÁLCULOS DE COLISÃO DO MOTOR FÍSICO----------------------------------------------------------------------------------
local function dist3D(p1, p2)
    return math.sqrt((p1.x - p2.x)^2 + (p1.y - p2.y)^2 + (p1.z - p2.z)^2)
end

local function getEntityBounds(ent)
    if ent.shape == "cube" then
        return {
            minX = ent.pos.x - ent.size.x/2, 
            maxX = ent.pos.x + ent.size.x/2,
            minY = ent.pos.y - ent.size.y/2, 
            maxY = ent.pos.y + ent.size.y/2,
            minZ = ent.pos.z - ent.size.z/2, 
            maxZ = ent.pos.z + ent.size.z/2
        }
    elseif ent.shape == "sphere" or ent.shape == "cylinder" then
        local r = ent.radius or 0.5
        local h = ent.height or (r * 2)
        return {
            minX = ent.pos.x - r, 
            maxX = ent.pos.x + r,
            minY = ent.pos.y - h/2, 
            maxY = ent.pos.y + h/2,
            minZ = ent.pos.z - r, 
            maxZ = ent.pos.z + r
        }
    end
end

rl.DisableCursor()
rl.SetTargetFPS(60)

-- LOOP PRINCIPAL DO JOGO----------------------------------------------------------------------------------
while not rl.WindowShouldClose() do
    local dt = rl.GetFrameTime()
    local gamepadPresent = rl.IsGamepadAvailable(GAMEPAD_ID)

    -- Input do Mouse para Câmera Orbital
    local mouseDelta = rl.GetMouseDelta()
    cameraAngleH = cameraAngleH - (mouseDelta.x * mouseSensitivity)
    cameraAngleV = cameraAngleV - (mouseDelta.y * mouseSensitivity)

    -- Input do Analógico Direito do GamePad para Câmera Orbital
    if gamepadPresent then
        local gpLookX = rl.GetGamepadAxisMovement(GAMEPAD_ID, rl.GAMEPAD_AXIS_RIGHT_X)
        local gpLookY = rl.GetGamepadAxisMovement(GAMEPAD_ID, rl.GAMEPAD_AXIS_RIGHT_Y)
        if math.abs(gpLookX) > GAMEPAD_DEADZONE then
            cameraAngleH = cameraAngleH - (gpLookX * gamepadLookSensitivity * dt)
        end
        if math.abs(gpLookY) > GAMEPAD_DEADZONE then
            cameraAngleV = cameraAngleV - (gpLookY * gamepadLookSensitivity * dt)
        end
    end

    if cameraAngleV > 1.4 then cameraAngleV = 1.4 end
    if cameraAngleV < 0.1 then cameraAngleV = 0.1 end

    local forwardX = math.sin(cameraAngleH)
    local forwardZ = math.cos(cameraAngleH)
    local rightX = math.cos(cameraAngleH)
    local rightZ = -math.sin(cameraAngleH)
    -- Entrada do Teclado (WASD + Setas)
    local moveX = 0.0
    local moveZ = 0.0
    if rl.IsKeyDown(rl.KEY_W) or rl.IsKeyDown(rl.KEY_UP)    then moveX = moveX + forwardX; moveZ = moveZ + forwardZ end
    if rl.IsKeyDown(rl.KEY_S) or rl.IsKeyDown(rl.KEY_DOWN)  then moveX = moveX - forwardX; moveZ = moveZ - forwardZ end
    if rl.IsKeyDown(rl.KEY_A) or rl.IsKeyDown(rl.KEY_LEFT) then moveX = moveX + rightX;   moveZ = moveZ + rightZ   end
    if rl.IsKeyDown(rl.KEY_D) or rl.IsKeyDown(rl.KEY_RIGHT)  then moveX = moveX - rightX;   moveZ = moveZ - rightZ   end

    -- Entrada do Analógico Esquerdo do GamePad (Movimento)
    if gamepadPresent then
        local gpMoveX = rl.GetGamepadAxisMovement(GAMEPAD_ID, rl.GAMEPAD_AXIS_LEFT_X)
        local gpMoveY = rl.GetGamepadAxisMovement(GAMEPAD_ID, rl.GAMEPAD_AXIS_LEFT_Y)
        if math.abs(gpMoveX) < GAMEPAD_DEADZONE then gpMoveX = 0.0 end
        if math.abs(gpMoveY) < GAMEPAD_DEADZONE then gpMoveY = 0.0 end
        -- Eixo Y do analógico é invertido: empurrar para cima retorna valor negativo
        moveX = moveX + (forwardX * -gpMoveY) + (rightX * -gpMoveX)
        moveZ = moveZ + (forwardZ * -gpMoveY) + (rightZ * -gpMoveX)
    end

    -- Botões digitais (D-Pad) do GamePad como alternativa ao WASD
    if gamepadPresent then
        if rl.IsGamepadButtonDown(GAMEPAD_ID, rl.GAMEPAD_BUTTON_LEFT_FACE_UP) then moveX = moveX + forwardX; moveZ = moveZ + forwardZ end
        if rl.IsGamepadButtonDown(GAMEPAD_ID, rl.GAMEPAD_BUTTON_LEFT_FACE_DOWN) then moveX = moveX - forwardX; moveZ = moveZ - forwardZ end
        if rl.IsGamepadButtonDown(GAMEPAD_ID, rl.GAMEPAD_BUTTON_LEFT_FACE_LEFT) then moveX = moveX + rightX; moveZ = moveZ + rightZ end
        if rl.IsGamepadButtonDown(GAMEPAD_ID, rl.GAMEPAD_BUTTON_LEFT_FACE_RIGHT) then moveX = moveX - rightX; moveZ = moveZ - rightZ end
    end

    if rl.IsKeyDown(rl.KEY_ONE) then 
        virtualScreenWidth = virtualScreenWidth - 10
        virtualScreenHeight = virtualScreenHeight - 10
    end
    if rl.IsKeyDown(rl.KEY_THREE) then 
        virtualScreenWidth = virtualScreenWidth + 10
        virtualScreenHeight = virtualScreenHeight + 10
    end
    if rl.IsKeyDown(rl.KEY_FOUR) then 
        virtualScreenWidth = 320
        virtualScreenHeight = 180
    end
    if rl.IsKeyDown(rl.KEY_SIX) then 
        virtualScreenWidth = 1200
        virtualScreenHeight = 640
    end

    -- Alterna o Filtro Pixelado (Tecla P ou Botão de Face Superior do GamePad - Y / Triangle)
    local toggleFilterPressed = rl.IsKeyPressed(rl.KEY_P)
    if gamepadPresent and rl.IsGamepadButtonPressed(GAMEPAD_ID, rl.GAMEPAD_BUTTON_RIGHT_FACE_UP) then
        toggleFilterPressed = true
    end
    if toggleFilterPressed then
        pixelFilterEnabled = not pixelFilterEnabled
        if pixelFilterEnabled then
            rl.SetTextureFilter(target.texture, rl.TEXTURE_FILTER_POINT)
        else
            rl.SetTextureFilter(target.texture, rl.TEXTURE_FILTER_BILINEAR)
        end
    end

    -- Calcula próxima posição horizontal do Jogador
    local nextX = playerPos.x
    local nextZ = playerPos.z
    local moveLen = math.sqrt(moveX * moveX + moveZ * moveZ)
    if moveLen > 0 then
        nextX = playerPos.x + (moveX / moveLen) * playerSpeed * dt
        nextZ = playerPos.z + (moveZ / moveLen) * playerSpeed * dt
    end

    -- Aplica Gravidade no Jogador
    playerVelocityY = playerVelocityY - (GRAVITY * dt)
    local nextY = playerPos.y + (playerVelocityY * dt)

    local groundLevel = 0.0
    isGrounded = false

     -- Caixa de colisão (AABB) do jogador para o teste físico
    local pB = {
        minX = nextX - playerRadius, 
        maxX = nextX + playerRadius,
        minY = nextY - 0.0,
        maxY = nextY + playerHeight - 0.0,
        minZ = nextZ - playerRadius, 
        maxZ = nextZ + playerRadius
    }
    
    -- 6. ATUALIZAÇÃO DO MOTOR DE FÍSICA RÍGIDA
    ----------------------------------------------------------------------------------
    -- Etapa A: Aplicar gravidade e fricção nos objetos vermelhos dinâmicos
    for _, ent in ipairs(entities) do
        if ent.type == 2 and ent ~= carriedObject then
        
            -- Gravidade do objeto
            ent.velocity.y = ent.velocity.y - (GRAVITY * dt)
            
            -- Fricção/Arrasto (faz os objetos pararem de deslizar suavemente)
            ent.velocity.x = ent.velocity.x * (1 - 2.0 * dt)
            ent.velocity.z = ent.velocity.z * (1 - 2.0 * dt)

            -- Atualiza posições físicas temporárias
            ent.pos.x = ent.pos.x + ent.velocity.x * dt
            ent.pos.y = ent.pos.y + ent.velocity.y * dt
            ent.pos.z = ent.pos.z + ent.velocity.z * dt

            -- Colisão dos objetos com o chão firme do mapa
            local halfHeight = (ent.shape == "cube") and (ent.size.y / 2) or ent.radius
            if ent.pos.y - halfHeight <= 0.0 then
                ent.pos.y = halfHeight
                ent.velocity.y = 0
            end
        end
    end

    -- Etapa B: Resolver colisões entre o Jogador e todas as entidades do mundo
    for _, ent in ipairs(entities) do
        if ent ~= carriedObject then
            local eB = getEntityBounds(ent)

            -- Checa interseção AABB
            if pB.maxX > eB.minX and pB.minX < eB.maxX and
               pB.maxY > eB.minY and pB.minY < eB.maxY and
               pB.maxZ > eB.minZ and pB.minZ < eB.maxZ then
                
                -- Caso 1: Jogador pisou no topo do objeto (Subir em Plataformas ou Caixas)
                if playerPos.y >= eB.maxY - 0.2 then
                    if playerVelocityY <= 0 then
                        groundLevel = eB.maxY + 1.0
                        playerVelocityY = 0
                        isGrounded = true
                    end
                -- Caso 2: Colisão Lateral (Empurrar ou Bloquear)
                else
                    if ent.type == 2 then
                        -- Força de Empurrão Físico: transfere a velocidade do player para o objeto vermelho
                        local forceX = (ent.pos.x - playerPos.x)
                        local forceZ = (ent.pos.z - playerPos.z)
                        local fLen = math.sqrt(forceX^2 + forceZ^2)
                        if fLen > 0 then
                            -- Formula de momento físico aproximado baseado na massa
                            local pushFactor = (1.0 / ent.mass) * 4.0
                            ent.velocity.x = (forceX / fLen) * playerSpeed * pushFactor
                            ent.velocity.z = (forceZ / fLen) * playerSpeed * pushFactor
                        end
                    else
                        -- Se for verde estável ou cinza no chão, impede a passagem do jogador
                        nextX = playerPos.x
                        nextZ = playerPos.z
                    end
                end
            end
        end
    end

    -- Etapa C: Resolver colisão cruzada entre os próprios objetos vermelhos (Empilhar caixas)
    for i = 1, #entities do
        for j = i + 1, #entities do
            local e1 = entities[i]
            local e2 = entities[j]
            if e1 ~= carriedObject and e2 ~= carriedObject and (e1.type == 2 or e2.type == 2) then
                local b1 = getEntityBounds(e1)
                local b2 = getEntityBounds(e2)

                if b1.maxX > b2.minX and b1.minX < b2.maxX and
                   b1.maxY > b2.minY and b1.minY < b2.maxY and
                   b1.maxZ > b2.minZ and b1.minZ < b2.maxZ then
                    
                    -- Se um objeto estiver caindo em cima do outro, faz o empilhamento físico
                    if e1.type == 2 and e1.pos.y > e2.pos.y then
                        e1.velocity.y = 0
                        local h2 = (e2.shape == "cube") and (e2.size.y / 2) or e2.radius
                        local h1 = (e1.shape == "cube") and (e1.size.y / 2) or e1.radius
                        e1.pos.y = e2.pos.y + h2 + h1
                    elseif e2.type == 2 and e2.pos.y > e1.pos.y then
                        e2.velocity.y = 0
                        local h1 = (e1.shape == "cube") and (e1.size.y / 2) or e1.radius
                        local h2 = (e2.shape == "cube") and (e2.size.y / 2) or e2.radius
                        e2.pos.y = e1.pos.y + h1 + h2
                    end
                end
            end
        end
    end
    
    -- Confirma os novos vetores de posição validados do jogador
    playerPos.x = nextX
    playerPos.z = nextZ
    playerPos.y = nextY
    if playerPos.y <= groundLevel then
        playerPos.y = groundLevel
        playerVelocityY = 0
        isGrounded = true
    end
    
    -- Pulo ativado por Espaço ou botão de face inferior do GamePad (A / Cross)
    local jumpPressed = rl.IsKeyPressed(rl.KEY_SPACE)
    if gamepadPresent and rl.IsGamepadButtonPressed(GAMEPAD_ID, rl.GAMEPAD_BUTTON_RIGHT_FACE_DOWN) then
        jumpPressed = true
    end
    if jumpPressed and isGrounded then
        playerVelocityY = JUMP_FORCE
        isGrounded = false
    end
    
    -- Vincula o alvo da câmera ao peito do personagem
    camera.target.x = playerPos.x
    camera.target.y = playerPos.y + 0.4
    camera.target.z = playerPos.z
    camera.position.x = camera.target.x - (cameraDistance * math.sin(cameraAngleH) * math.cos(cameraAngleV))
    camera.position.y = camera.target.y + (cameraDistance * math.sin(cameraAngleV))
    camera.position.z = camera.target.z - (cameraDistance * math.cos(cameraAngleH) * math.cos(cameraAngleV))
    
    -- 7. IÇAR E CARREGAR OBJETOS CINZAS (Botão Esquerdo do Mouse ou Gatilho Direito do GamePad - R2 / RT)
    ----------------------------------------------------------------------------------
    local lookDirX = math.sin(cameraAngleH)
    local lookDirZ = math.cos(cameraAngleH)
    local handPos = {
        x = playerPos.x + lookDirX * carryDistance,
        y = playerPos.y + 0.3,
        z = playerPos.z + lookDirZ * carryDistance
    }
    
    local grabPressed = rl.IsMouseButtonPressed(rl.MOUSE_BUTTON_LEFT)
    if gamepadPresent and rl.IsGamepadButtonPressed(GAMEPAD_ID, rl.GAMEPAD_BUTTON_RIGHT_TRIGGER_2) then
        grabPressed = true
    end

    if grabPressed then
        if carriedObject == nil then
            local closestDist = 2.0
            for _, ent in ipairs(entities) do
                if ent.type == 3 then
                    local d = dist3D(playerPos, ent.pos)
                    if d < closestDist then
                        carriedObject = ent
                        closestDist = d
                    end
                end
            end
        else
        
            -- Solta o objeto cinza aplicando física básica
            carriedObject.pos.y = 0.5
            carriedObject = nil
        end
    end
    
    if carriedObject ~= nil then
        carriedObject.pos.x = handPos.x
        carriedObject.pos.y = handPos.y
        carriedObject.pos.z = handPos.z
            
        if carriedObject.velocity then
            carriedObject.velocity.x = 0
            carriedObject.velocity.y = 0
            carriedObject.velocity.z = 0
        end
    end

    -- 8. RENDERIZAÇÃO GRÁFICA MULTI-CAMADAS
    ----------------------------------------------------------------------------------
    -- PASSO A: Desenhar o cenário 3D na textura pixelada
    rl.BeginTextureMode(target)
        rl.ClearBackground(rl.RAYWHITE)
        rl.BeginMode3D(camera)
        --rl.DrawGrid(20, 1.0) -- Chão padrão do mundo
            
            -- Desenha as Formas Geométricas do Cenário Físico
            for _, ent in ipairs(entities) do
                if ent.shape == "cube" then
                    rl.DrawCube(ent.pos, ent.size.x, ent.size.y, ent.size.z, ent.color)
                    rl.DrawCubeWires(ent.pos, ent.size.x, ent.size.y, ent.size.z, rl.BLACK)
                elseif ent.shape == "sphere" then
                    rl.DrawSphere(ent.pos, ent.radius, ent.color)
                    rl.DrawSphereWires(ent.pos, ent.radius, 12, 12, rl.BLACK)
                end
            end

            -- AJUSTE VISUAL DA CÁPSULA (Toca o chão Y=0 perfeitamente)
            local startPos = { 
                x = playerPos.x, 
                y = playerPos.y + playerRadius, 
                z = playerPos.z 
            }
            
            local endPos   = { 
                x = playerPos.x, 
                y = playerPos.y + playerHeight - playerRadius, 
                z = playerPos.z 
            }
            
            local slices = 16
            local rings = 16

            -- Desenha o corpo sólido da cápsula
            rl.DrawCapsule(startPos, endPos, playerRadius, slices, rings, rl.SKYBLUE)

            -- Desenha as linhas de contorno da cápsula
            rl.DrawCapsuleWires(startPos, endPos, playerRadius, slices, rings, rl.BLACK)

            -- Renderiza um cubo achatado gigante pintado de roxo (PURPLE)
            -- A face superior fica exatamente alinhada em Y = 0.0
            rl.DrawCube({x = 0.0, y = -0.05, z = 0.0}, 40.0, 0.1, 40.0, rl.PURPLE)

        rl.EndMode3D()
    rl.EndTextureMode()
    
    -- PASSO B: Upscale Point-Filtering para Esticar a Tela + Desenhar Interface (HUD)
    rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)
        rl.DrawTexturePro(target.texture, sourceRec, destRec, origin2D, 0.0, rl.WHITE)
        
        --[[
        -- Interface Textual Nítida (UI)
        rl.DrawRectangle(10, 10, 370, 125, rl.Fade(rl.BLACK, 0.5))
        rl.DrawText("MOTOR DE FÍSICA RÍGIDA ATIVO", 20, 20, 16, CYAN)
        rl.DrawText("- [VERDE]: Plataformas estáveis (Suba nelas)", 20, 45, 13, rl.GREEN)
        rl.DrawText("- [VERMELHO]: Corpos Rígidos (Empurre, caem e empilham)", 20, 65, 13, rl.RED)
        rl.DrawText("- [CINZA]: Botão Esquerdo do Mouse para carregar", 20, 85, 13, rl.LIGHTGRAY)
        rl.DrawText("- Personagem: Cápsula Ciano | WASD + SPACE | GamePad: Analógicos + Botões de Face", 20, 105, 13, rl.WHITE)
        ]]
        
        if gamepadPresent then
            rl.DrawText("GamePad conectado", 20, screenHeight - 30, 14, rl.LIME)
        end

        local filterLabel = pixelFilterEnabled and "Filtro Pixelado: ON (P / Y)" or "Filtro Pixelado: OFF (P / Y)"
        rl.DrawText(filterLabel, 20, screenHeight - 50, 14, rl.WHITE)

        rl.DrawFPS(screenWidth - 80, 10)
    rl.EndDrawing()
end

rl.UnloadRenderTexture(target)
rl.CloseWindow()
