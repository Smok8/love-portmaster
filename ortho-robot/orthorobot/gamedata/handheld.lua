-- Mando -> Ortho Robot (Smok, PortMaster). Una sola fuente: botones
-- crudos H700 (B=4 A=5 X=6 Y=7 Select=10 Start=11) + hat + ejes.
-- Menus: cursor con stick izquierdo, A clic. Partida: cruceta mueve,
-- stick izquierdo gira la vista (arrastre), Start/B pausa, A clic en pausa.
handheld = { cx = 512, cy = 300, prev = {}, dragging = false }
local logged = false
local function readpad()
  local now = {}
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if not logged then print("joystick:", j:getName(), j:getGUID(), "buttons:", j:getButtonCount(), "axes:", j:getAxisCount(), "hats:", j:getHatCount()); logged = true end
    if j:isDown(4) then now.b = true end
    if j:isDown(5) then now.a = true end
    if j:isDown(6) then now.x = true end
    if j:isDown(7) then now.y = true end
    if j:isDown(10) then now.select = true end
    if j:isDown(11) then now.start = true end
    if j:getHatCount() >= 1 then
      local h = j:getHat(1)
      if h == "l" or h == "lu" or h == "ld" then now.left = true end
      if h == "r" or h == "ru" or h == "rd" then now.right = true end
      if h == "u" or h == "lu" or h == "ru" then now.up = true end
      if h == "d" or h == "ld" or h == "rd" then now.down = true end
    end
    if j:getAxisCount() >= 2 then now.lx, now.ly = j:getAxis(1) or 0, j:getAxis(2) or 0 end
    if j:getAxisCount() >= 4 then now.rx, now.ry = j:getAxis(3) or 0, j:getAxis(4) or 0 end
  end
  now.lx, now.ly, now.rx, now.ry = now.lx or 0, now.ly or 0, now.rx or 0, now.ry or 0
  return now
end
local function edge(now, name) return now[name] and not handheld.prev[name] end
function handheld.refresh(dt)
  local now = readpad()
  local ax, ay = now.lx, now.ly
  if math.abs(now.rx) > math.abs(ax) then ax = now.rx end
  if math.abs(now.ry) > math.abs(ay) then ay = now.ry end
  if gamestate == "game" and not gamepaused then
    -- girar vista con stick: arrastre sintetico sobre el centro
    local mag = math.max(math.abs(ax), math.abs(ay))
    if mag > 0.25 then
      if not handheld.dragging then
        handheld.dragging = true
        love.mouse.setPosition(320, 240)
        love.mousepressed(320, 240, 1)
      end
      local mx, my = love.mouse.getPosition()
      love.mouse.setPosition(mx + ax * 420 * dt, my + ay * 420 * dt)
    elseif handheld.dragging then
      handheld.dragging = false
      local mx, my = love.mouse.getPosition()
      love.mousereleased(mx, my, 1)
    end
  else
    if handheld.dragging then handheld.dragging = false end
    handheld.cx = math.max(0, math.min(1024, handheld.cx + ax * 700 * dt))
    handheld.cy = math.max(0, math.min(768, handheld.cy + ay * 700 * dt))
    if edge(now, "a") then love.mousepressed(handheld.cx * scale, handheld.cy * scale, 1) end
    if handheld.prev.a and not now.a then love.mousereleased(handheld.cx * scale, handheld.cy * scale, 1) end
  end
  for _, d in ipairs({"left","right","up","down"}) do
    if edge(now, d) then print("pad", d, gamestate); love.keypressed(d, d) end
  end
  if edge(now, "a") then print("pad a", gamestate) end
  if edge(now, "b") then print("pad b", gamestate); love.keypressed("escape", "escape") end
  if edge(now, "start") then print("pad start", gamestate); love.keypressed("escape", "escape") end
  if edge(now, "x") then print("pad x", gamestate); love.keypressed("return", "return") end
  handheld.prev = now
  handheld.now = now
end
function handheld.draw()
  if gamestate == "game" and not gamepaused then return end
  local x, y = handheld.cx, handheld.cy
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.polygon("fill", x, y, x + 18, y + 18, x + 7, y + 18, x + 11, y + 30, x + 5, y + 32, x, y + 20)
  love.graphics.setColor(0, 0, 0, 1)
  love.graphics.polygon("line", x, y, x + 18, y + 18, x + 7, y + 18, x + 11, y + 30, x + 5, y + 32, x, y + 20)
end
return handheld
