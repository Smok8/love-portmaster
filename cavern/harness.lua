-- Harness Cavern SOLO copia de prueba (no va en el zip).
local padState = { buttons = {}, hat = "c", axes = { 0, 0, 0, 0, 0, 0 } }
local fake = {}
function fake:getID() return 1 end
function fake:getName() return "RG40XX-H (fake)" end
function fake:getGUID() return "19000000010000000100000000010000" end
function fake:getButtonCount() return 17 end
function fake:getAxisCount() return 6 end
function fake:getHatCount() return 1 end
function fake:isDown(...)
  for _, i in ipairs({ ... }) do if padState.buttons[i] then return true end end
  return false
end
function fake:getHat(i) return padState.hat end
function fake:getAxis(i) return padState.axes[i] or 0 end
love.joystick.getJoysticks = function() return { fake } end

local fails, t, idx, cooldown, waitStart = 0, 0, 1, 0, 0
local function log(...) print("[harness]", ...) end
local function check(name, cond, extra)
  if cond then log("PASS", name, extra or "")
  else fails = fails + 1; log("FAIL", name, extra or "") end
end
local function shot(name)
  love.graphics.captureScreenshot(function(img)
    img:encode("png", name); log("shot", name)
  end)
end
local A, B, Y, X, L1, R1, SELECT, START = 4, 5, 6, 7, 8, 9, 10, 11
local function press(i) padState.buttons[i] = true; love.joystickpressed(fake, i) end
local function release(i) padState.buttons[i] = false; love.joystickreleased(fake, i) end
local function tap(i) press(i); release(i) end
local function st() return love.getStateForTest() end
local steps = {}
local function step(when, act) steps[#steps + 1] = { when = when, act = act } end
local function wait(sec) local n = math.ceil(sec / 0.12)
  for _ = 1, n do step(nil, function() end) end end

step(nil, function()
  check("menu inicial", st().room == "rmMainMenu", st().room)
  check("foco nueva partida", st().menuSel == 1, st().menuSel)
  shot("menu.png")
end)
step(nil, function() padState.hat = "d" end)
step(nil, function() padState.hat = "c"
  check("cruceta baja a Continuar", st().menuSel == 2, st().menuSel) end)
step(nil, function() padState.hat = "u" end)
step(nil, function() padState.hat = "c"
  check("cruceta sube a Nueva", st().menuSel == 1, st().menuSel) end)
step(nil, function() tap(A) end) -- Nueva partida
step(function() return st().room == "rmIntro" end, function()
  check("intro arranca", true, st().room) end)
wait(2)
step(nil, function() tap(A); shot("intro.png") end) -- ¿Saltar?
wait(0.5)
step(nil, function() tap(A) end) -- salta intro
step(function() return st().playerState == 1 end, function()
  check("jugador en control tras intro", st().room == "rm1", st().room)
  check("guardado creado", st().saveExists)
  shot("partida.png")
end)
-- Movimiento stick izquierdo a la derecha
local px0
step(nil, function() px0 = st().px; padState.axes[1] = 1 end)
wait(1)
step(nil, function() padState.axes[1] = 0
  check("stick izq mueve", st().px > px0 + 20, px0 .. "->" .. st().px) end)
-- Mira stick derecho a la izquierda
step(nil, function() padState.axes[3] = -1 end)
wait(0.4)
step(nil, function() padState.axes[3] = 0
  check("stick der apunta/facing", st().facing == -1 and st().aimX < -0.9,
    st().facing .. " " .. st().aimX) end)
-- Armas: dar las tres y ciclar
step(nil, function()
  player.weapon = 1
  gameState.pickups.rocket = true; gameState.pickups.harpoon = true
  tap(Y); check("Y cambia arma 1->2", st().weapon == 2, st().weapon)
  tap(L1); check("L1 arma atras 2->1", st().weapon == 1, st().weapon)
  tap(R1); check("R1 arma adelante 1->2", st().weapon == 2, st().weapon)
  player.weapon = 1
end)
-- Disparo con A mantenido
step(nil, function() padState.axes[3] = 1; press(A) end)
wait(0.3)
step(nil, function() release(A); padState.axes[3] = 0
  check("A dispara", #weapons > 0, #weapons) end)
-- Disparo con R2 botón 15 (índice H700 tras L3/R3; la v1 miraba 13)
local w0
step(nil, function() w0 = #weapons; player.shotCooldown[player.weapon] = 0
  padState.axes[3] = 1; press(15) end)
wait(0.3)
step(nil, function() release(15); padState.axes[3] = 0
  check("R2 boton15 dispara", #weapons > w0, w0 .. "->" .. #weapons) end)
-- Disparo con R2 eje analógico 6
step(nil, function() w0 = #weapons; player.shotCooldown[player.weapon] = 0
  padState.axes[3] = 1; padState.axes[6] = 1 end)
wait(0.3)
step(nil, function() padState.axes[6] = 0; padState.axes[3] = 0
  check("R2 eje6 dispara", #weapons > w0, w0 .. "->" .. #weapons) end)
-- Pausa Start / seguir B
step(nil, function() tap(START); check("Start pausa", st().paused) end)
wait(0.3)
step(nil, function() shot("pausa.png"); tap(B)
  check("B quita pausa", not st().paused) end)
-- Caja de texto ES con acentos, avance con A
step(nil, function() textBox:start("blaster")
  check("textbox activa", st().textActive) end)
step(function() return scroll.charNum >= 10 end, function()
  check("texto ES con acentos", scroll.text:find("¡Has") ~= nil, scroll.text)
  shot("texto.png") end)
step(function() return scroll.text == scroll.fullMessage end, function()
  press(A) end)
wait(0.4)
step(nil, function() release(A)
  check("A avanza mensaje", scroll.messageNum == 2, scroll.messageNum) end)
step(function() return scroll.text == scroll.fullMessage end, function()
  press(A) end)
wait(0.4)
step(nil, function() release(A)
  check("textbox cierra", not st().textActive and st().state == 1, st().state) end)
step(nil, function()
  log(fails == 0 and "DONE ALL PASS" or ("DONE FAILS=" .. fails))
  if fails > 0 then love.event.quit(1) end
  -- Salida Select+Start: si funciona, el proceso termina con 0.
  press(SELECT); press(START)
end)

local origUpdate = love.update
love.update = function(dt)
  t = t + dt
  if cooldown > 0 then cooldown = cooldown - dt end
  local s = steps[idx]
  if s and cooldown <= 0 then
    if not s.when or s.when() then
      local ok, err = pcall(s.act)
      if not ok then fails = fails + 1; log("ERROR step", idx, err) end
      idx = idx + 1; cooldown = 0.12; waitStart = t
    elseif t - waitStart > 45 then
      fails = fails + 1; log("TIMEOUT step", idx, st().room, st().playerState)
      log("DONE FAILS=" .. fails); love.event.quit(1)
    end
  end
  if t > 240 then log("DONE TIMEOUT GLOBAL"); love.event.quit(1) end
  origUpdate(dt)
end
log("harness installed, steps", #steps)
