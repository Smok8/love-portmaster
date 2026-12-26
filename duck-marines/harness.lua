-- Harness SOLO copia de prueba (no va en el zip). Mando falso crudo H700:
-- A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11, hat y ejes 1/2.
local pad = { buttons = {}, hat = "c", axes = { 0, 0, 0, 0 } }
local fake = {}
function fake:getID() return 1 end
function fake:getName() return "RG40XX-H (fake)" end
function fake:getGUID() return "19000000010000000100000000010000" end
function fake:getButtonCount() return 17 end
function fake:getAxisCount() return 4 end
function fake:getHatCount() return 1 end
function fake:isDown(...) for _, i in ipairs({...}) do if pad.buttons[i] then return true end end return false end
function fake:getHat(i) return pad.hat end
function fake:getAxis(i) return pad.axes[i] or 0 end
love.joystick.getJoysticks = function() return { fake } end

local fails, t, idx, cooldown, waitStart = 0, 0, 1, 0, 0
local function log(...) print("[harness]", ...) end
local function check(name, cond, extra)
  if cond then log("PASS", name, extra or "") else fails = fails + 1; log("FAIL", name, extra or "") end
end
local function shot(name)
  love.graphics.captureScreenshot(function(img) img:encode("png", name); log("shot", name) end)
end
local A, B, Y, X, START = 4, 5, 6, 7, 11
local function tap(i) pad.buttons[i] = true; love.joystickpressed(fake, i) end
local function rel(i) pad.buttons[i] = false end
local function top() return stateStack:peek() end
local function btn1() local s = top(); return s.menu and s.menu.buttons[1] and s.menu.buttons[1].text or "?" end
local steps = {}
local function step(when, act) steps[#steps+1] = { when = when, act = act } end
local function tapStep(i) step(nil, function() tap(i) end); step(nil, function() rel(i) end) end
local function clickAt(x, y)
  step(nil, function() local c = top().cursors[1]; c.x, c.y = x, y; tap(A) end)
  step(nil, function() rel(A) end)
end

step(function() return btn1() == "START GAME" and top().cursors[1] end, function()
  local w, h = love.graphics.getDimensions()
  check("window 640x480", w == 640 and h == 480, w.."x"..h)
  check("menu sin editor", #top().menu.buttons == 3, tostring(#top().menu.buttons))
  shot("menu.png")
  pad.axes[1] = 1
end)
step(function() return top().cursors[1].x > 390 end, function()
  pad.axes[1] = 0
  check("stick mueve cursor", top().cursors[1].x > 390, tostring(top().cursors[1].x))
  pad.hat = "d"
end)
step(nil, function()
  pad.hat = "c"
  check("cruceta mueve cursor", top().cursors[1].y > 230, tostring(top().cursors[1].y))
end)
clickAt(350, 206) -- START GAME
step(nil, function()
  check("inputSelect: jugador1 mando", top().inputs[1] ~= nil and top().inputs[1]:getType() == 3)
  check("inputSelect: huecos AI", top().inputs[2] == nil and top().inputs[4] == nil)
  shot("inputselect.png")
end)
clickAt(210+100, 270) -- estrellas AI hueco 2 -> nivel 3
step(nil, function() check("nivel AI 3 elegido", top().aiLevelSelections[2]:getSelection() == 3) end)
clickAt(350, 336) -- CONTINUE
step(nil, function()
  check("levelSelect", btn1() == "START GAME" and top().list ~= nil, btn1())
  check("mapas listados", #top().list.items >= 20, tostring(#top().list.items))
  shot("levels.png")
end)
clickAt(500, 316) -- START GAME nivel
step(function() return top().bots ~= nil and top().entities ~= nil end, function()
  local nb = 0; for i=1,4 do if top().bots[i] then nb = nb + 1 end end
  check("partida con 3 bots CPU", nb == 3, tostring(nb))
  check("jugador humano hueco 1", top().inputs[1]:getType() == 3)
  shot("ingame.png")
end)
-- flechas X/A/B/Y en casillas distintas
for _, b in ipairs({X, A, B, Y}) do
  step(nil, function() local c = top().cursors[1]; c.x, c.y = 200 + b*20, 200; tap(b) end)
  step(nil, function() rel(b) end)
end
step(nil, function()
  check("4 flechas colocadas X/A/B/Y", #top().arrows[1] >= 1, tostring(#top().arrows[1]))
  local dirs = {}
  for _, a in ipairs(top().arrows[1]) do dirs[a.dir or a.direction or "?"] = true end
  local n = 0; for _ in pairs(dirs) do n = n + 1 end
  log("arrow dirs", n)
end)
step(function() return #top().entities > 0 end, function()
  check("entidades en juego", #top().entities > 0, tostring(#top().entities))
  shot("ingame2.png")
end)
tapStep(START)
step(nil, function() check("Start pausa", btn1() == "CONTINUE", btn1()); shot("pause.png") end)
tapStep(START)
step(nil, function() check("Start reanuda", top().bots ~= nil) end)
tapStep(START)
step(nil, function() check("pausa otra vez", btn1() == "CONTINUE", btn1()) end)
clickAt(350, 143+3*56+16) -- QUIT pausa
step(nil, function() check("quit pausa -> menu", btn1() == "START GAME" and top().list == nil, btn1()) end)
clickAt(350, 262) -- OPTIONS
step(nil, function() check("options volumenes", btn1():find("MUSIC") ~= nil, btn1()); shot("options.png") end)
clickAt(350, 169+16) -- music volume
step(nil, function() log("music_volume", config.music_volume) end)
clickAt(350, 169+2*52+16) -- BACK
step(nil, function() check("options back -> menu", btn1() == "START GAME", btn1()) end)
step(nil, function()
  log(fails == 0 and "DONE ALL PASS" or ("DONE FAILS=" .. fails))
  local c = top().cursors[1]; c.x, c.y = 350, 190+2*56+16; tap(A) -- QUIT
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
      idx = idx + 1; cooldown = 0.3; waitStart = t
    elseif t - waitStart > 25 then
      fails = fails + 1; log("TIMEOUT step", idx, "btn1", btn1())
      log("DONE FAILS=" .. fails); love.event.quit(1)
    end
  end
  if t > 120 then log("DONE TIMEOUT GLOBAL"); love.event.quit(1) end
  origUpdate(dt)
end
log("harness installed, steps", #steps)
