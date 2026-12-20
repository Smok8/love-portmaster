-- Gamepad -> keyboard edges for the original keyboard-only game.
-- Una sola fuente: botones crudos H700 (como Not Tetris 2 v2).
-- B=4, A=5, X=6, Y=7, Select=10, Start=11; cruceta por hat, stick por ejes.
-- No mezclar la API gamepad SDL (a/b/x/y): esa mezcla creó el bug anterior.
local prev = { left = false, right = false, up = false, down = false, start = false, back = false }
local held = { left = false, right = false, up = false, down = false }

local realIsDown = love.keyboard.isDown
function love.keyboard.isDown(...)
    for i = 1, select("#", ...) do
        local k = select(i, ...)
        if held[k] or realIsDown(k) then return true end
    end
    return false
end

local function refresh()
    local now = { left = false, right = false, up = false, down = false, start = false, back = false }
    for _, j in ipairs(love.joystick.getJoysticks()) do
        local lx = (j:getAxisCount() >= 1 and j:getAxis(1)) or 0
        local ly = (j:getAxisCount() >= 2 and j:getAxis(2)) or 0
        local hat = (j:getHatCount() >= 1 and j:getHat(1)) or "c"
        if hat == "l" or hat == "lu" or hat == "ld" or lx < -0.45 then now.left = true end
        if hat == "r" or hat == "ru" or hat == "rd" or lx > 0.45 then now.right = true end
        if hat == "u" or hat == "lu" or hat == "ru" or ly < -0.45 then now.up = true end
        if hat == "d" or hat == "ld" or hat == "rd" or ly > 0.45 then now.down = true end
        -- A (5) o Start (11): aceptar; B (4) o Select (10): atrás/récords.
        -- Select+Start salir lo hace gptokeyb como kill switch.
        if j:isDown(5) or j:isDown(11) then now.start = true end
        if j:isDown(4) or j:isDown(10) then now.back = true end
    end
    held.left, held.right, held.up, held.down = now.left, now.right, now.up, now.down
    if love.keyboard.keyPressed then
        local function edge(name, key)
            if now[name] and not prev[name] then
                love.keyboard.keyPressed[key] = true
            end
        end
        edge("left", "left")
        edge("right", "right")
        edge("up", "up")
        edge("down", "down")
        edge("start", "return")
        edge("back", "space")
    end
    prev = now
end

return { refresh = refresh }
