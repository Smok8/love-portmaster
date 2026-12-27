-- Cavern para PortMaster (Smok): capa de mando H700.
-- Índices raw probados en RG40XX H (misma tabla que Damas/Ajedrez HeyPuter):
-- A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11. L2/R2 NO son 12/13 en la RG40XX H (probado v1: R2 no
-- disparaba): tras Start van L3/R3 y luego L2/R2, índices 14/15;
-- se aceptan también 12/13 y el eje analógico 6 por si otro firmware
-- los expone así.
-- Una sola fuente de botones: índices raw, sin API gamepad de SDL.
pad = {}
pad.BTN = { A = 4, B = 5, Y = 6, X = 7, L1 = 8, R1 = 9,
            SELECT = 10, START = 11, L3 = 12, R3 = 13, L2 = 14, R2 = 15 }
pad.aimX, pad.aimY = 1, 0      -- vector de apuntado (stick derecho)
pad.aimActive = false
pad.menuSel = 1                -- botón enfocado en el menú principal
pad.paused = false
pad.selectHeld = false
pad.advanceHeld = false        -- A/B mantenidos para avanzar texto
local hatPrev = "c"
local axisPrev = { 0, 0 }

local function joy()
  local js = love.joystick.getJoysticks()
  return js and js[1] or nil
end

local function dead(v) if math.abs(v) < 0.25 then return 0 end return v end

-- Ejes: 1/2 stick izquierdo, 3/4 stick derecho (tabla H700 habitual).
function pad.moveVec()
  local j = joy(); if not j then return 0, 0 end
  local x = dead(j:getAxis(1) or 0)
  local y = dead(j:getAxis(2) or 0)
  -- Cruceta también mueve (hat).
  local h = j:getHat(1)
  if h == "l" or h == "lu" or h == "ld" then x = -1 end
  if h == "r" or h == "ru" or h == "rd" then x = 1 end
  if h == "u" or h == "lu" or h == "ru" then y = -1 end
  if h == "d" or h == "ld" or h == "rd" then y = 1 end
  return x, y
end

function pad.updateAim()
  local j = joy(); if not j then return end
  local x = dead(j:getAxis(3) or 0)
  local y = dead(j:getAxis(4) or 0)
  if x ~= 0 or y ~= 0 then
    local m = math.sqrt(x * x + y * y)
    pad.aimX, pad.aimY = x / m, y / m
    pad.aimActive = true
  end
end

-- Punto de mira en coordenadas de mundo: sustituye al ratón.
function pad.aimPoint(px, py)
  if pad.aimActive then
    return px + pad.aimX * 600, py + pad.aimY * 600
  end
  return cam:mousePosition()
end

function pad.isDown(...)
  local j = joy(); if not j then return false end
  for _, b in ipairs({ ... }) do if j:isDown(b) then return true end end
  return false
end

-- Disparo: R2 (botón 15 en H700; 13 en firmwares sin L3/R3; o eje
-- analógico 6) o A. La v1 solo miraba 13/eje 6 y en la RG40XX H de
-- Gabriel R2 no disparaba: el índice real va tras L3/R3.
function pad.fireDown()
  if pad.isDown(pad.BTN.R2, 13, pad.BTN.A) then return true end
  local j = joy()
  if j and (j:getAxisCount() or 0) >= 6 then
    return (j:getAxis(6) or 0) > 0.3
  end
  return false
end

function pad.advanceDown()
  return pad.advanceHeld or love.keyboard.isDown("space", "return")
end

-- Navegación de menú con cruceta/stick izquierdo (flanco).
function pad.menuNav()
  if gameState.room ~= "rmMainMenu" then return end
  local j = joy(); if not j then return end
  local h = j:getHat(1)
  local ay = dead(j:getAxis(2) or 0)
  local ax = dead(j:getAxis(1) or 0)
  local dir = 0
  if (h == "d" or h == "ld" or h == "rd") and hatPrev == "c" then dir = 1 end
  if (h == "u" or h == "lu" or h == "ru") and hatPrev == "c" then dir = -1 end
  if ay > 0.6 and axisPrev[2] <= 0.6 then dir = 1 end
  if ay < -0.6 and axisPrev[2] >= -0.6 then dir = -1 end
  -- Izquierda/derecha saltan a sonido/GitHub y vuelven.
  if ((h == "l" and hatPrev == "c") or (ax < -0.6 and axisPrev[1] >= -0.6)) then
    pad.menuSel = 3
  elseif ((h == "r" and hatPrev == "c") or (ax > 0.6 and axisPrev[1] <= 0.6)) then
    pad.menuSel = 4
  elseif dir ~= 0 then
    if pad.menuSel >= 3 then pad.menuSel = 1
    else pad.menuSel = math.max(1, math.min(2, pad.menuSel + dir)) end
    soundManager:play("click")
  end
  hatPrev = h
  axisPrev[1], axisPrev[2] = ax, ay
end

function pad.activateMenu()
  -- Reutiliza la lógica de clic original forzando el botón enfocado.
  local orig = buttons.mouseCheck
  buttons.mouseCheck = function(self, b) return b == buttons[pad.menuSel] end
  buttons:click()
  buttons.mouseCheck = orig
end

local loggedJoy = false
function love.joystickpressed(j, button)
  if not loggedJoy then
    loggedJoy = true
    print("[handheld] joystick:", j:getName(), "buttons=" .. j:getButtonCount(),
      "axes=" .. j:getAxisCount(), "hats=" .. j:getHatCount())
  end
  print("[handheld] button pressed:", button)
  if button == pad.BTN.SELECT then pad.selectHeld = true end
  if button == pad.BTN.START and pad.selectHeld then
    love.event.quit(); return
  end
  if button == pad.BTN.A or button == pad.BTN.B then
    pad.advanceHeld = true
    intro:interrupt()
  end
  if gameState.room == "rmMainMenu" then
    if button == pad.BTN.A then pad.activateMenu() end
    return
  end
  if pad.paused then
    if button == pad.BTN.START or button == pad.BTN.B then
      pad.paused = false
    end
    return
  end
  if button == pad.BTN.START and gameState.state == 1 then
    pad.paused = true
  elseif button == pad.BTN.Y or button == pad.BTN.R1 then
    player:swapWeapon()
  elseif button == pad.BTN.L1 then
    player:swapWeapon(true)
  end
end

function love.joystickreleased(j, button)
  if button == pad.BTN.SELECT then pad.selectHeld = false end
  if button == pad.BTN.A or button == pad.BTN.B then
    if not pad.isDown(pad.BTN.A, pad.BTN.B) then pad.advanceHeld = false end
  end
end

function pad.drawPause()
  if not pad.paused then return end
  love.graphics.setColor(0, 0, 0, 0.65)
  love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(),
    love.graphics.getHeight())
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.setFont(fonts.menu.button)
  love.graphics.printf("PAUSA", 0, 190, love.graphics.getWidth(), "center")
  love.graphics.setFont(fonts.menu.message)
  love.graphics.printf("Start o B: seguir  ·  Select+Start: salir",
    0, 260, love.graphics.getWidth(), "center")
end

-- Estado para el harness de pruebas (no afecta al juego).
function love.getStateForTest()
  local px, py = player.physics:getPosition()
  return {
    room = gameState.room, state = gameState.state,
    menuSel = pad.menuSel, paused = pad.paused,
    weapon = player.weapon, playerState = player.state,
    px = px, py = py, facing = player.facing,
    aimX = pad.aimX, aimY = pad.aimY,
    textActive = textBox.active,
    scrollDone = scroll.messageObj == nil,
    soundOn = soundOn,
    saveExists = love.filesystem.getInfo("savefile.txt") ~= nil,
  }
end
