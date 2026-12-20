-- PortMaster handheld shim (Smok): una sola fuente, botones crudos H700.
-- Indices LOVE (1-based): B=4, A=5, X=6, Y=7, Select=10, Start=11.
-- Rotulos fisicos RG40XX H: B al sur, A al este, X/Y intercambiados
-- respecto a Xbox. Se mapea por rotulo (A confirma, B atras/ping),
-- como en el resto de ports del taller. Cruceta por hat, stick
-- izquierdo por ejes 1/2. Sin API gamepad SDL y sin el mapeo nativo
-- del juego (botones 1/2/3): mezclar fuentes ya cerro otros ports.
local GameState = require("gamestate")

local M = {}
local prev = {}
local prevDir = {}
local dirTime = {}
local logged = false
local continueHeld = false

local function press(key)
  love.keypressed(key)
end

local function edge(name, down, onPress)
  if down and not prev[name] then
    print(
      "[handheld] "
        .. name
        .. " state="
        .. tostring(GameState.current)
        .. " paused="
        .. tostring(GameState.is_paused)
    )
    if onPress then
      onPress()
    end
  end
  prev[name] = down
end

function M.continue_held()
  return continueHeld
end

function M.update(dt)
  local sticks = love.joystick.getJoysticks()
  local joy = sticks[1]
  if not joy then
    continueHeld = false
    return
  end
  if not logged then
    logged = true
    print(
      "[handheld] joystick: "
        .. tostring(joy:getName())
        .. " buttons="
        .. joy:getButtonCount()
        .. " axes="
        .. joy:getAxisCount()
        .. " hats="
        .. joy:getHatCount()
    )
  end
  local function btn(i)
    return joy:isDown(i)
  end

  continueHeld = btn(5) or btn(11)

  local state = GameState.current
  local paused = GameState.is_paused
  local playing = state == "playing" and not paused

  -- A: blip en partida, confirmar en menus/niveles/opciones
  edge("A", btn(5), function()
    press("return")
  end)
  -- B: ping en partida; atras en submenus/niveles; reanudar en pausa;
  -- en el menu principal no hace nada (no salir por accidente)
  edge("B", btn(4), function()
    if playing then
      press("c")
    elseif paused or state ~= "attract" then
      press("escape")
    end
  end)
  -- X: ping en partida, izquierda en opciones/records
  edge("X", btn(6), function()
    if playing then
      press("c")
    else
      press("left")
    end
  end)
  -- Y: reiniciar en partida, derecha en opciones/records
  edge("Y", btn(7), function()
    if playing then
      press("r")
    else
      press("right")
    end
  end)
  -- Start: pausa/reanudar en partida, confirmar en menu/niveles,
  -- atras en submenus. Select solo no hace nada: Select+Start sale
  -- via gptokeyb del runtime.
  edge("Start", btn(11), function()
    if playing or paused then
      press("escape")
    elseif state == "attract" or state == "levels" then
      press("return")
    else
      press("escape")
    end
  end)
  edge("Select", btn(10), nil)

  -- Cruceta (hat) + stick izquierdo (ejes 1/2), con repeticion
  -- para menus, scroll de ayuda y selector de niveles.
  local hx, hy = 0, 0
  if joy:getHatCount() >= 1 then
    local h = joy:getHat(1)
    if h:find("l") then
      hx = -1
    elseif h:find("r") then
      hx = 1
    end
    if h:find("u") then
      hy = -1
    elseif h:find("d") then
      hy = 1
    end
  end
  local ax, ay = 0, 0
  if joy:getAxisCount() >= 2 then
    ax, ay = joy:getAxis(1), joy:getAxis(2)
  end
  local dir = {
    left = hx < 0 or ax < -0.5,
    right = hx > 0 or ax > 0.5,
    up = hy < 0 or ay < -0.5,
    down = hy > 0 or ay > 0.5,
  }
  for _, name in ipairs({ "left", "right", "up", "down" }) do
    if dir[name] then
      dirTime[name] = (dirTime[name] or 0) + dt
      if not prevDir[name] then
        print("[handheld] " .. name .. " state=" .. tostring(state))
        press(name)
        dirTime[name] = -0.35 -- retardo inicial antes de repetir
      elseif dirTime[name] >= 0.12 then
        press(name)
        dirTime[name] = 0
      end
    else
      dirTime[name] = 0
    end
    prevDir[name] = dir[name]
  end
end

return M
