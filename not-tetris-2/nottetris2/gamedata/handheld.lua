-- Mando -> acciones del juego (Smok, PortMaster) v2.
-- UNA sola fuente: botones crudos fisicos H700 + hat + ejes.
-- La v1 mezclaba API gamepad SDL (a/b/x/y segun SDL_GAMECONTROLLERCONFIG,
-- donde a=rotulo A) con botones crudos asumiendo lo contrario, y un mismo
-- boton generaba escape+return a la vez: en el titulo eso cerraba el juego.
-- Indices crudos RG40XX H (SDL b3=B,b4=A,b5=X,b6=Y,b9=Select,b10=Start,
-- LÖVE suma 1): B=4 A=5 X=6 Y=7 Select=10 Start=11.
handheld = { held = {}, prev = {} }
local logged = false
local prevraw = {}
local function refresh()
  local now = {}
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if not logged then print("joystick:", j:getName(), j:getGUID(), "gamepad:", j:isGamepad(), "buttons:", j:getButtonCount(), "axes:", j:getAxisCount(), "hats:", j:getHatCount()); logged = true end
    for i = 1, j:getButtonCount() do
      local d = j:isDown(i)
      if d and not prevraw[i] then print("raw button down:", i, "state:", gamestate) end
      prevraw[i] = d
    end
    local lx, ly = 0, 0
    if j:getAxisCount() >= 2 then lx = j:getAxis(1) or 0; ly = j:getAxis(2) or 0 end
    if lx < -0.45 then now.left = true elseif lx > 0.45 then now.right = true end
    if ly < -0.45 then now.up = true elseif ly > 0.45 then now.down = true end
    if j:getHatCount() >= 1 then
      local h = j:getHat(1)
      if h == "l" or h == "lu" or h == "ld" then now.left = true end
      if h == "r" or h == "ru" or h == "rd" then now.right = true end
      if h == "u" or h == "lu" or h == "ru" then now.up = true end
      if h == "d" or h == "ld" or h == "rd" then now.down = true end
    end
    if j:isDown(5) then now.rotateright = true end              -- A
    if j:isDown(6) or j:isDown(7) then now.rotateleft = true end -- X o Y
    if j:isDown(4) then now.escape = true end                    -- B
    if j:isDown(11) then now["return"] = true end                -- Start
  end
  handheld.held = now
  -- Orden determinista; B no cierra en titulo/logo/creditos (salir es
  -- Select+Start via gptokeyb, que sin -c solo actua como kill switch).
  local edges = { {"left","left"}, {"right","right"}, {"up","up"}, {"down","down"},
                  {"rotateright","x"}, {"rotateleft","z"}, {"return","return"}, {"escape","escape"} }
  for _, e in ipairs(edges) do
    local action, key = e[1], e[2]
    local suppress = action == "escape" and (gamestate == nil or gamestate == "title" or gamestate == "logo" or gamestate == "credits")
    if now[action] and not handheld.prev[action] and not suppress and love.keypressed then love.keypressed(key, key) end
    if not now[action] and handheld.prev[action] and love.keyreleased then love.keyreleased(key, key) end
  end
  handheld.prev = now
end
handheld.refresh = refresh
return handheld
