-- NEON PHASE para PortMaster (Smok): una sola fuente de mando.
-- Botones crudos H700 en indices LOVE (probados en RG40XX H):
--   B=4, A=5, X=6, Y=7, L1=8, R1=9, Select=10, Start=11
-- mas hat (cruceta) y ejes 1/2 (stick izquierdo).
-- Sin API gamepad SDL: el GUID de la RG40XX H no esta en el
-- gamecontrollerdb.txt que trae el juego, y mezclar API+crudos ya
-- cerro Not Tetris 2 v1 al tocar cualquier boton.
-- El shim traduce a las teclas que el juego ya entiende y alimenta
-- isScancodeDown para las acciones continuas (andar, salto mantenido,
-- disparo de Chip). Select+Start sale via gptokeyb (kill switch).
local Gamestate = require 'vendor.hump.gamestate'

local handheld = { down = {}, prev = {} }

-- raw -> tecla del juego
local BUTTON_KEY = {
    [5] = 'space',  -- A: saltar / confirmar / avanzar dialogo
    [4] = 'd',      -- B: disparo de Chip / dialogo rapido / atras en pausa
    [6] = 'e',      -- X: usar / hablar / confirmar dialogo
    [7] = 's',      -- Y: agarrar Chip
    [8] = 's',      -- L1: agarrar Chip (como el leftshoulder original)
    [9] = 'e',      -- R1: usar
    [11] = 'pause', -- Start: pausa / confirmar en titulo
    -- Select (10) solo, sin accion; con Start sale via gptokeyb.
}
local BUTTON_NAME = {
    [4] = 'B', [5] = 'A', [6] = 'X', [7] = 'Y', [8] = 'L1', [9] = 'R1',
    [10] = 'Select', [11] = 'Start',
}

local function joystick()
    local sticks = love.joystick.getJoysticks()
    return sticks and sticks[1] or nil
end

local function dispatch(pressed, key)
    local scene = Gamestate.current()
    if not scene then return end
    if pressed then
        if scene.keypressed then scene:keypressed(key, key, false) end
    else
        if scene.keyreleased then scene:keyreleased(key, key) end
    end
end

function handheld.install()
    local orig_is_scancode_down = love.keyboard.isScancodeDown
    love.keyboard.isScancodeDown = function(...)
        for _, key in ipairs({...}) do
            if handheld.down[key] then return true end
            if orig_is_scancode_down(key) then return true end
        end
        return false
    end
    local orig_is_down = love.keyboard.isDown
    love.keyboard.isDown = function(...)
        for _, key in ipairs({...}) do
            if handheld.down[key] then return true end
            if orig_is_down(key) then return true end
        end
        return false
    end
    local joy = joystick()
    if joy then
        print(("[handheld] joystick: %s guid=%s buttons=%d axes=%d hats=%d")
            :format(joy:getName(), joy:getGUID(), joy:getButtonCount(),
                    joy:getAxisCount(), joy:getHatCount()))
    else
        print("[handheld] sin joystick al arrancar")
    end
end

function handheld.update(dt)
    local joy = joystick()
    local now = {}
    if joy then
        for raw, key in pairs(BUTTON_KEY) do
            if joy:isDown(raw) then now[key] = raw end
        end
        local hat = joy:getHatCount() > 0 and joy:getHat(1) or 'c'
        if hat:find('l') then now.left = 'hat' end
        if hat:find('r') then now.right = 'hat' end
        if hat:find('u') then now.up = 'hat' end
        if hat:find('d') then now.down = 'hat' end
        if joy:getAxisCount() >= 2 then
            local ax, ay = joy:getAxis(1), joy:getAxis(2)
            if ax < -0.5 then now.left = 'axis' end
            if ax > 0.5 then now.right = 'axis' end
            if ay < -0.5 then now.up = 'axis' end
            if ay > 0.5 then now.down = 'axis' end
        end
        -- Log de botones crudos sin accion (Select) para verificar rotulos.
        for raw = 1, joy:getButtonCount() do
            local is_down = joy:isDown(raw)
            if is_down and not handheld.prev[raw] then
                print(("[handheld] raw %d (%s) -> %s"):format(raw,
                    BUTTON_NAME[raw] or '?', BUTTON_KEY[raw] or '(sin accion)'))
            end
            handheld.prev[raw] = is_down
        end
    end
    for key in pairs(now) do
        if not handheld.down[key] then dispatch(true, key) end
    end
    for key in pairs(handheld.down) do
        if not now[key] then dispatch(false, key) end
    end
    handheld.down = now
end

return handheld
