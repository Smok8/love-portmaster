-- Vector Pinball recreado en LÖVE para PortMaster (Smok).
-- Mesas y datos: Vector Pinball de dozingcat, GPL-3.0 (ver tables.lua).
-- Motor nuevo: la lógica de delegados original no se reproduce; se recrean
-- física, capas, bumpers, dianas, rollovers, spinners, barrera de lanzamiento
-- y salvabolas a partir de los datos de cada mesa.
local TABLES = require("tables")
local W, H = 640, 480
local screen = "menu" -- menu | game | pause | over
local sel = 1
local fonts = {}
local G = nil
local highs = {}
local muted = false
local beeps = {}

local function num(v, d) return tonumber(v) or d or 0 end
local function col(c, a)
  if not c then return 0.8, 0.85, 1, a or 1 end
  return (c[1] or 255)/255, (c[2] or 255)/255, (c[3] or 255)/255, (c[4] or 255)/255 * (a or 1)
end

-- Entrada: botones crudos H700, una sola fuente (tabla probada en consola).
-- A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11 (corrección Mus v2).
local prevBtn, held = {}, {}
local function pollInput()
  local now = {a=false,b=false,x=false,y=false,l1=false,r1=false,select=false,start=false,
               left=false,right=false,up=false,down=false}
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if j:isDown(4) then now.a=true end
    if j:isDown(5) then now.b=true end
    if j:isDown(6) then now.y=true end
    if j:isDown(7) then now.x=true end
    if j:isDown(8) then now.l1=true end
    if j:isDown(9) then now.r1=true end
    if j:isDown(10) then now.select=true end
    if j:isDown(11) then now.start=true end
    local hat = (j:getHatCount()>=1 and j:getHat(1)) or "c"
    local lx = (j:getAxisCount()>=1 and j:getAxis(1)) or 0
    local ly = (j:getAxisCount()>=2 and j:getAxis(2)) or 0
    if hat=="l" or hat=="lu" or hat=="ld" or lx<-0.45 then now.left=true end
    if hat=="r" or hat=="ru" or hat=="rd" or lx>0.45 then now.right=true end
    if hat=="u" or hat=="lu" or hat=="ru" or ly<-0.45 then now.up=true end
    if hat=="d" or hat=="ld" or hat=="rd" or ly>0.45 then now.down=true end
  end
  local kb = love.keyboard.isDown
  if kb("return") or kb("space") then now.a=true end
  if kb("escape") or kb("backspace") then now.b=true end
  if kb("z") or kb("lshift") then now.l1=true end
  if kb("x") or kb("rshift") then now.r1=true end
  if kb("c") then now.x=true end
  if kb("v") then now.y=true end
  if kb("left") then now.left=true end
  if kb("right") then now.right=true end
  if kb("up") then now.up=true end
  if kb("down") then now.down=true end
  local pressed, released = {}, {}
  for k,v in pairs(now) do pressed[k]=v and not prevBtn[k]; released[k]=prevBtn[k] and not v end
  prevBtn, held = now, now
  return pressed, released
end

local function beep(freq, dur, vol)
  if muted or not love.audio then return end
  local key = freq.."_"..dur
  if not beeps[key] then
    local rate = 22050
    local sd = love.sound.newSoundData(math.floor(rate*dur), rate, 16, 1)
    for i=0, sd:getSampleCount()-1 do
      local t = i/rate
      sd:setSample(i, math.sin(2*math.pi*freq*t) * (1 - t/dur) * 0.5)
    end
    beeps[key] = love.audio.newSource(sd, "static")
  end
  local s = beeps[key]:clone(); s:setVolume(vol or 0.25); s:play()
end

local function loadHighs()
  local data = love.filesystem.read("vectorpinball-highs.txt")
  if data then for i,v in data:gmatch("(%d+)=(%d+)") do highs[tonumber(i)] = tonumber(v) end end
end
local function saveHighs()
  local parts = {}
  for i=1,#TABLES do if highs[i] then parts[#parts+1] = i.."="..highs[i] end end
  love.filesystem.write("vectorpinball-highs.txt", table.concat(parts, "\n"))
end

-- Construcción de mesa -------------------------------------------------------
local function layerBit(layer)
  if layer == nil or layer < 0 then return 1 end -- común a todas las capas
  return layer + 2 -- categoría: común=1, capa 0 -> 2, 1 -> 3, ...
end

local function buildTable(idx)
  local def = TABLES[idx]
  local th = num(def.height, 30)
  love.physics.setMeter(16)
  local world = love.physics.newWorld(0, num(def.gravity, 4), true)
  local g = {def=def, idx=idx, world=world, th=th, tw=num(def.width,20),
             score=0, balls=num(def.numballs,3), ballNo=1, state="ready",
             charge=0, msg="", msgT=0, flippers={}, drawables={}, sensors={},
             targets={}, rollovers={}, spinners={}, barriers={}, savers={},
             ballLayer=0, time=0, nudgeCd=0, tilt=0, keep={}, pending={}}
  local function Y(y) return th - y end
  g.Y = Y
  local function addFixture(body, shape, data, layer, sensor)
    local f = love.physics.newFixture(body, shape, 1)
    g.keep[#g.keep+1] = body; g.keep[#g.keep+1] = f; g.keep[#g.keep+1] = shape
    f:setUserData(data)
    f:setCategory(layerBit(layer))
    f:setMask(1,2,3,4,5,6,7,8,9,10,11,12,13,14,15) -- solo choca con la bola (cat. 16)
    f:setSensor(sensor or false)
    f:setFriction(0.01); f:setRestitution(0.05)
    return f
  end
  local function segBody(x1,y1,x2,y2,data,layer,sensor)
    local b = love.physics.newBody(world, 0, 0, "static")
    local f = addFixture(b, love.physics.newEdgeShape(x1,Y(y1),x2,Y(y2)), data, layer, sensor)
    return b, f
  end
  local function arcPoints(e)
    local cx, cy = num(e.center[1]), num(e.center[2])
    local xr, yr = num(e.xradius or e.radius), num(e.yradius or e.radius)
    local a1, a2 = math.rad(num(e.minangle)), math.rad(num(e.maxangle))
    local n = math.max(4, math.floor(num(e.segments, 16)))
    local pts = {}
    for i=0,n do
      local a = a1 + (a2-a1)*i/n
      pts[#pts+1] = {cx + xr*math.cos(a), cy + yr*math.sin(a)}
    end
    return pts
  end
  g.arcPoints = arcPoints

  for _, e in ipairs(def.elements) do
    local cls = e.class
    if cls == "WallElement" then
      local p = e.position
      local d = {kind="wall", e=e, kick=num(e.kick), score=num(e.score),
                 kill=e.kill, retract=e.retractWhenHit, id=e.id,
                 x1=num(p[1]),y1=num(p[2]),x2=num(p[3]),y2=num(p[4])}
      if not e.ignoreBall then
        d.body, d.fixture = segBody(d.x1,d.y1,d.x2,d.y2,d,e.layer)
        if e.disabled then d.fixture:setSensor(true); d.disabled=true end
      end
      g.drawables[#g.drawables+1] = d
      if e.id and (e.id:find("Barrier") or e.id:find("Gate")) and e.disabled then
        g.barriers[e.id] = d
      end
      if e.retractWhenHit then g.savers[#g.savers+1] = d end
    elseif cls == "WallArcElement" or cls == "WallPathElement" then
      local pts = cls=="WallArcElement" and arcPoints(e) or e.positions
      local d = {kind="path", e=e, pts={}}
      for i,pt in ipairs(pts) do d.pts[i] = {num(pt[1]), num(pt[2])} end
      if not e.ignoreBall and #d.pts >= 2 then
        local coords = {}
        for _,pt in ipairs(d.pts) do
          local n=#coords
          if n==0 or (pt[1]-coords[n-1])^2 + (Y(pt[2])-coords[n])^2 > 0.02 then
            coords[#coords+1]=pt[1]; coords[#coords+1]=Y(pt[2])
          end
        end
        if #coords >= 4 then
          local b = love.physics.newBody(world, 0, 0, "static")
          addFixture(b, love.physics.newChainShape(false, coords), {kind="wall",e=e}, e.layer)
        end
      end
      g.drawables[#g.drawables+1] = d
    elseif cls == "BumperElement" then
      local x,y = num(e.position[1]), num(e.position[2])
      local d = {kind="bumper", e=e, x=x, y=y, r=num(e.radius,0.85),
                 outer=num(e.outerRadius,1.3), kick=num(e.kick,3), score=num(e.score,500), flash=0}
      local b = love.physics.newBody(world, x, Y(y), "static")
      d.fixture = addFixture(b, love.physics.newCircleShape(d.r), d, e.layer)
      d.fixture:setRestitution(0.6)
      g.drawables[#g.drawables+1] = d
    elseif cls == "DropTargetGroupElement" then
      local grp = {e=e, targets={}, reset=num(e.reset,0), timer=0}
      for _, p in ipairs(e.positions or {}) do
        local d = {kind="target", e=e, grp=grp, score=num(e.score,500), down=false,
                   x1=num(p[1]),y1=num(p[2]),x2=num(p[3]),y2=num(p[4])}
        d.body, d.fixture = segBody(d.x1,d.y1,d.x2,d.y2,d,e.layer)
        grp.targets[#grp.targets+1] = d
        g.drawables[#g.drawables+1] = d
      end
      g.targets[#g.targets+1] = grp
    elseif cls == "RolloverGroupElement" then
      local grp = {e=e, reset=num(e.reset,0), timer=0, items={}}
      for _, r in ipairs(e.rollovers or {}) do
        local d = {kind="rollover", e=e, grp=grp, x=num(r.position[1]), y=num(r.position[2]),
                   r=num(e.radius,0.5), score=num(r.score, num(e.score,500)),
                   color=r.color or e.color, lit=false}
        local b = love.physics.newBody(world, d.x, Y(d.y), "static")
        addFixture(b, love.physics.newCircleShape(d.r), d, e.layer, true)
        grp.items[#grp.items+1] = d
        g.drawables[#g.drawables+1] = d
      end
      g.rollovers[#g.rollovers+1] = grp
    elseif cls == "SpinnerElement" then
      local d = {kind="spinner", e=e, x=num(e.position[1]), y=num(e.position[2]),
                 r=num(e.radius,0.7), score=num(e.score,500), cd=0, spin=0}
      local b = love.physics.newBody(world, d.x, Y(d.y), "static")
      addFixture(b, love.physics.newCircleShape(d.r), d, e.layer, true)
      g.spinners[#g.spinners+1] = d
      g.drawables[#g.drawables+1] = d
    elseif cls == "SensorElement" then
      local r = e.rect
      local x1,y1,x2,y2 = num(r[1]),num(r[2]),num(r[3]),num(r[4])
      local d = {kind="sensor", e=e, id=e.id, ballLayer=e.ballLayer, ballLayerFrom=e.ballLayerFrom}
      local b = love.physics.newBody(world, (x1+x2)/2, Y((y1+y2)/2), "static")
      addFixture(b, love.physics.newRectangleShape(math.abs(x2-x1), math.abs(y2-y1)), d, nil, true)
      g.sensors[#g.sensors+1] = d
    elseif cls == "FlipperElement" then
      local len = num(e.length, 2.5)
      local side = len >= 0 and "left" or "right"
      local px, py = num(e.position[1]), num(e.position[2])
      -- Ángulos en coordenadas de mesa (y arriba); al pasar a pantalla (y abajo)
      -- el ángulo cambia de signo. El flipper izquierdo apunta a la derecha:
      -- screen = -a (min -20 -> +20, punta derecha-abajo en reposo;
      -- max +20 -> -20, punta derecha-arriba levantado).
      -- El derecho (len<0) es el espejo horizontal del izquierdo, NO una
      -- rotación de 180 grados: screen = a - pi, es decir -(pi - a)
      -- (min -20 -> -200, equiv. 160, punta izquierda-abajo en reposo;
      --  max +20 -> -160, punta izquierda-arriba levantado).
      -- La v1 usaba -(a + pi) para len<0, que cruza reposo y levantado:
      -- la pala derecha empezaba levantada y bajaba al pulsar R1.
      -- Especiales comprobados con esta fórmula (la punta sube respecto al
      -- reposo aunque no cruce el pivote): izquierdos con min/max negativos
      -- (Ringmaster -69.4/-25, Compound -68/-18, Pool -60/-20: reposo
      -- +69.4/+68/+60 punta abajo, levantado +25/+18/+20) y el derecho de
      -- Royal Flush (min -65 -> -245, equiv. 115, punta izquierda-abajo,
      -- max -10 -> -190, equiv. 170,
      -- punta izquierda casi horizontal). En todos max > min, así que la
      -- punta levantada queda siempre por encima de la de reposo.
      local function screenAngle(deg)
        local a = math.rad(deg)
        if len < 0 then return a - math.pi end
        return -a
      end
      local rest = screenAngle(num(e.minangle, -20))
      local up = screenAngle(num(e.maxangle, 20))
      local body = love.physics.newBody(world, px, Y(py), "kinematic")
      body:setAngle(rest)
      local shape = love.physics.newRectangleShape(math.abs(len)/2, 0, math.abs(len), 0.42)
      local d = {kind="flipper", e=e, body=body, side=side, len=math.abs(len),
                 rest=rest, up=up, angle=rest, px=px, py=py,
                 upspeed=num(e.upspeed,7), downspeed=num(e.downspeed,3), layer=e.layer}
      d.fixture = addFixture(body, shape, d, e.layer)
      d.fixture:setFriction(0.1); d.fixture:setRestitution(0.1)
      g.flippers[#g.flippers+1] = d
    end
  end

  -- Bola
  local lx, ly = num(def.launchPosition[1]), num(def.launchPosition[2])
  g.launch = {x=lx, y=ly, vx=num(def.launchVelocity[1]), vy=num(def.launchVelocity[2])}
  local ball = love.physics.newBody(world, lx, Y(ly), "dynamic")
  ball:setBullet(true); ball:setSleepingAllowed(false); ball:setLinearDamping(0.02); ball:setAngularDamping(0.1)
  local bf = love.physics.newFixture(ball, love.physics.newCircleShape(num(def.ballradius,0.5)*0.84), 1)
  bf:setCategory(16); bf:setFriction(0.01); bf:setRestitution(0.1)
  bf:setUserData({kind="ball"})
  g.ball, g.ballFixture = ball, bf
  g.ball:setActive(false)

  local function setBallLayer(layer)
    g.ballLayer = layer
    -- La bola choca con elementos comunes (cat. 1) y de su capa.
    -- En LÖVE setMask lista las categorías con las que NO se choca.
    local ignore = {}
    for l=0,6 do if l ~= layer then ignore[#ignore+1] = layerBit(l) end end
    bf:setMask(unpack(ignore))
  end
  g.setBallLayer = setBallLayer
  setBallLayer(0)

  local function addScore(n, why)
    g.score = g.score + n
    if why then g.msg = why.." +"..n; g.msgT = 1.6 end
  end
  g.addScore = addScore

  world:setCallbacks(function(a, b, contact)
    local da, db = a:getUserData(), b:getUserData()
    local d = da and da.kind ~= "ball" and da or db
    if not d or d.kind == "ball" then return end
    local bx, by = ball:getPosition()
    if d.kind == "bumper" then
      local dx, dy = bx - d.x, by - g.Y(d.y)
      local m = math.sqrt(dx*dx+dy*dy) or 1
      if m < 0.01 then dx, dy, m = 0, -1, 1 end
      local vx, vy = ball:getLinearVelocity()
      ball:setLinearVelocity(vx + dx/m*d.kick*1.6, vy + dy/m*d.kick*1.6)
      d.flash = 0.15; addScore(d.score); beep(880, 0.08, 0.2)
    elseif d.kind == "wall" then
      if d.kill then g.drained = true; return end
      if d.score and d.score > 0 then addScore(d.score) end
      if d.kick and d.kick > 0 then
        -- Normal del segmento hacia la bola (coords pantalla)
        local x1,y1,x2,y2 = d.x1, g.Y(d.y1), d.x2, g.Y(d.y2)
        local ex, ey = x2-x1, y2-y1
        local m = math.sqrt(ex*ex+ey*ey) or 1
        local nx, ny = -ey/m, ex/m
        if (bx-x1)*nx + (by-y1)*ny < 0 then nx, ny = -nx, -ny end
        local vx, vy = ball:getLinearVelocity()
        ball:setLinearVelocity(vx + nx*d.kick*1.4, vy + ny*d.kick*1.4)
        beep(520, 0.06, 0.15)
      end
      if d.retract and d.fixture and not d.disabled then
        d.disabled = true; d.retractT = 25
        g.pending[#g.pending+1] = function() d.fixture:setSensor(true) end
        g.msg = "¡Salvada!"; g.msgT = 1.6
      end
    elseif d.kind == "target" and not d.down then
      d.down = true
      g.pending[#g.pending+1] = function() d.fixture:setSensor(true) end
      addScore(d.score); beep(660, 0.07, 0.2)
      local all = true
      for _, t in ipairs(d.grp.targets) do if not t.down then all=false end end
      if all then
        addScore(5000, "¡Dianas completas!")
        d.grp.timer = math.max(1, d.grp.reset)
      end
    elseif d.kind == "rollover" and not d.lit then
      d.lit = true; addScore(d.score); beep(990, 0.06, 0.15)
      local all = true
      for _, r in ipairs(d.grp.items) do if not r.lit then all=false end end
      if all then addScore(10000, "¡Rollovers!"); d.grp.timer = math.max(2, d.grp.reset) end
    elseif d.kind == "spinner" and d.cd <= 0 then
      d.cd = 0.25; d.spin = d.spin + 6; addScore(d.score); beep(1320, 0.04, 0.1)
    elseif d.kind == "sensor" then
      if d.ballLayer ~= nil and (d.ballLayerFrom == nil or d.ballLayerFrom == g.ballLayer) then
        setBallLayer(d.ballLayer)
      end
      if d.id then
        if d.id:find("BarrierSensor") or d.id:find("GateSensor") then
          for id, bar in pairs(g.barriers) do
            if bar.disabled then bar.disabled=false; local b=bar; g.pending[#g.pending+1]=function() b.fixture:setSensor(false) end end
          end
        elseif d.id:find("Retract") then
          for id, bar in pairs(g.barriers) do
            if not bar.disabled then bar.disabled=true; local b=bar; g.pending[#g.pending+1]=function() b.fixture:setSensor(true) end end
          end
        end
      end
    end
  end)
  return g
end

local function newBall()
  local g = G
  g.ballLayer = 0; g.setBallLayer(0)
  g.ball:setPosition(g.launch.x, g.Y(g.launch.y))
  g.ball:setLinearVelocity(0,0); g.ball:setAngularVelocity(0)
  g.ball:setActive(true)
  g.state = "ready"; g.charge = 0; g.drained = false
  for id, bar in pairs(g.barriers) do
    if not bar.disabled then bar.fixture:setSensor(true); bar.disabled=true end
  end
  g.msg = "Bola "..g.ballNo.." de "..g.balls.." — mantén A y suelta"
  g.msgT = 2.5
end

local function startGame(idx)
  local old = G
  G = buildTable(idx)
  if old and old.world and not old.world:isDestroyed() then old.world:destroy() end
  screen = "game"
  newBall()
  print("[vector] mesa", G.def.name, "elementos", #G.def.elements, "flippers", #G.flippers)
end

local function launch(power)
  local g = G
  g.ball:setAwake(true); g.ball:setLinearVelocity(g.launch.vx-0.6, -g.launch.vy * power * 1.35)
  g.state = "play"
  beep(440, 0.12, 0.2)
end

local function drainBall()
  local g = G
  beep(220, 0.3, 0.25)
  if g.ballNo >= g.balls then
    g.state = "over"; screen = "over"
    if not highs[g.idx] or g.score > highs[g.idx] then
      highs[g.idx] = g.score; saveHighs(); g.newHigh = true
    end
  else
    g.ballNo = g.ballNo + 1
    newBall()
  end
end

function love.load()
  fonts.small = love.graphics.newFont(14)
  fonts.mid = love.graphics.newFont(18)
  fonts.big = love.graphics.newFont(30)
  fonts.title = love.graphics.newFont(44)
  loadHighs()
  for _, j in ipairs(love.joystick.getJoysticks()) do
    print("[vector] joystick:", j:getName(), "buttons="..j:getButtonCount())
  end
  print("[vector] Vector Pinball LÖVE, 9 mesas, 640x480")
end

function love.update(dt)
  dt = math.min(dt, 1/30)
  local pr, rel = pollInput()
  if held.select and held.start then love.event.quit() end
  if pr.select and screen == "game" then muted = not muted end

  if screen == "menu" then
    if pr.up or pr.left then sel = (sel-2) % #TABLES + 1; beep(700,0.04,0.1) end
    if pr.down or pr.right then sel = sel % #TABLES + 1; beep(700,0.04,0.1) end
    if pr.a or pr.start then startGame(sel) end
    return
  end
  if screen == "over" then
    if pr.a then startGame(G.idx) elseif pr.b then screen="menu" end
    return
  end
  if screen == "pause" then
    if pr.a or pr.start then screen="game"
    elseif pr.b then screen="menu" end
    return
  end
  -- game
  local g = G
  if pr.start or pr.b then screen="pause"; return end
  g.time = g.time + dt
  if g.msgT > 0 then g.msgT = g.msgT - dt end
  if g.nudgeCd > 0 then g.nudgeCd = g.nudgeCd - dt end

  if g.state == "ready" then
    if pr.a then g.charging = true end
    if held.a and g.charging then g.charge = math.min(1, g.charge + dt*1.4) end
    if rel.a and g.charging then g.charging=false; launch(0.72 + 0.38*g.charge) end
    -- En el harness / teclado, un toque rápido también lanza (charge pequeña)
  end
  if g.state == "play" then
    if pr.x and g.nudgeCd <= 0 then
      local vx,vy = g.ball:getLinearVelocity(); g.ball:setLinearVelocity(vx-1.6, vy-0.4)
      g.nudgeCd=0.6; g.tilt=g.tilt+1
    end
    if pr.y and g.nudgeCd <= 0 then
      local vx,vy = g.ball:getLinearVelocity(); g.ball:setLinearVelocity(vx+1.6, vy-0.4)
      g.nudgeCd=0.6; g.tilt=g.tilt+1
    end
    if g.tilt >= 6 then g.msg="¡TILT!"; g.msgT=2; g.tilt=0; drainBall(); return end
  end

  -- Flippers: velocidad angular hacia objetivo, con clamp
  local ratio = num(g.def.targetTimeRatio, 2.25)
  local step = dt * ratio
  for _, f in ipairs(g.flippers) do
    local active = (f.side=="left" and held.l1) or (f.side=="right" and held.r1)
    local target = active and f.up or f.rest
    local diff = target - f.angle
    -- camino corto
    while diff > math.pi do diff = diff - 2*math.pi end
    while diff < -math.pi do diff = diff + 2*math.pi end
    local speed = active and f.upspeed or f.downspeed
    local move = math.max(-speed*step, math.min(speed*step, diff))
    f.angle = f.angle + move
    f.body:setAngle(f.angle)
    f.body:setAngularVelocity(step > 0 and move/step or 0)
  end

  -- Temporizadores
  for _, grp in ipairs(g.targets) do
    if grp.timer > 0 then grp.timer = grp.timer - dt
      if grp.timer <= 0 then for _,t in ipairs(grp.targets) do t.down=false; t.fixture:setSensor(false) end end
    end
  end
  for _, grp in ipairs(g.rollovers) do
    if grp.timer > 0 then grp.timer = grp.timer - dt
      if grp.timer <= 0 then for _,r in ipairs(grp.items) do r.lit=false end end
    end
  end
  for _, s in ipairs(g.spinners) do if s.cd>0 then s.cd=s.cd-dt end; s.spin=s.spin*0.92 end
  for _, d in ipairs(g.drawables) do
    if d.flash and d.flash>0 then d.flash=d.flash-dt end
    if d.retractT then d.retractT=d.retractT-dt
      if d.retractT<=0 and d.fixture then d.fixture:setSensor(false); d.disabled=false; d.retractT=nil end
    end
  end

  -- Física en subpasos para que la bola rápida no atraviese paredes
  local sub = 4
  for i=1,sub do g.world:update(step/sub) end
  for _, fn in ipairs(g.pending) do fn() end
  g.pending = {}
  for _, f in ipairs(g.flippers) do f.body:setAngularVelocity(0) end

  if g.state == "play" then
    local bx, by = g.ball:getPosition()
    if g.drained or by > g.th + 1 then drainBall() end
    -- Bola parada en el lanzador sin llegar arriba: vuelve a ready
    local vx, vy = g.ball:getLinearVelocity()
    if by > g.Y(6) and math.abs(vx) < 0.4 and math.abs(vy) < 0.4 and bx > g.tw - 2.2 then
      g.state="ready"; g.charge=0; g.msg="Mantén A y suelta para lanzar"; g.msgT=2
    end
  end
end

-- Dibujo ---------------------------------------------------------------------
local function setColor(r,g,b,a) love.graphics.setColor(r,g,b,a or 1) end
local function text(s,x,y,font,align,w)
  love.graphics.setFont(font or fonts.mid)
  if align then love.graphics.printf(s,x,y,w or W,align) else love.graphics.print(s,x,y) end
end

local function drawSeg(x1,y1,x2,y2,w)
  local dx,dy=x2-x1,y2-y1; local m=math.sqrt(dx*dx+dy*dy)
  if m<0.01 then love.graphics.circle("fill",x1,y1,w/2); return end
  local nx,ny=-dy/m*w/2,dx/m*w/2
  love.graphics.polygon("fill",x1+nx,y1+ny,x2+nx,y2+ny,x2-nx,y2-ny,x1-nx,y1-ny)
end

local function drawTable(g, ox, oy, scale, preview)
  local function X(x) return ox + x*scale end
  local function Y(y) return oy + (g.th - y)*scale end
  love.graphics.setLineWidth(math.max(1, scale*0.14))
  for _, d in ipairs(g.drawables) do
    local e = d.e
    local dim = 1
    if e.layer ~= nil and e.layer >= 0 and g.ballLayer ~= e.layer then dim = 0.35 end
    if d.kind == "wall" then
      if d.kill then setColor(0.2,0.2,0.25,1)
      elseif d.disabled then setColor(0.4,0.4,0.45,0.35)
      else setColor(col(e.color, dim)) end
      drawSeg(X(d.x1),Y(d.y1),X(d.x2),Y(d.y2),math.max(1.5,scale*0.14))
    elseif d.kind == "path" then
      setColor(col(e.color, dim))
      for i=1,#d.pts-1 do
        drawSeg(X(d.pts[i][1]),Y(d.pts[i][2]),X(d.pts[i+1][1]),Y(d.pts[i+1][2]),math.max(1.5,scale*0.14))
      end
    elseif d.kind == "bumper" then
      local flash = d.flash and d.flash>0
      setColor(col(e.outerColor or e.color, dim))
      love.graphics.circle("line", X(d.x), Y(d.y), d.outer*scale)
      setColor(col(e.color, dim))
      love.graphics.circle(flash and "fill" or "line", X(d.x), Y(d.y), d.r*scale)
      setColor(1,1,1,dim); love.graphics.circle("fill", X(d.x), Y(d.y), scale*0.18)
    elseif d.kind == "target" then
      if d.down then setColor(0.35,0.35,0.4,0.5) else setColor(col(e.color, dim)) end
      love.graphics.setLineWidth(math.max(2, scale*0.3))
      drawSeg(X(d.x1),Y(d.y1),X(d.x2),Y(d.y2),math.max(1.5,scale*0.14))
      love.graphics.setLineWidth(math.max(1, scale*0.14))
    elseif d.kind == "rollover" then
      if d.lit then setColor(col(d.color,1)); love.graphics.circle("fill",X(d.x),Y(d.y),d.r*scale)
      else setColor(col(d.color,0.8)); love.graphics.circle("line",X(d.x),Y(d.y),d.r*scale) end
    elseif d.kind == "spinner" then
      setColor(col(e.color,1))
      local a = d.spin or 0
      drawSeg(X(d.x)-math.cos(a)*d.r*scale, Y(d.y)-math.sin(a)*d.r*scale,
                         X(d.x)+math.cos(a)*d.r*scale, Y(d.y)+math.sin(a)*d.r*scale, 2)
      love.graphics.circle("line", X(d.x), Y(d.y), d.r*scale)
    end
  end
  -- Flippers
  for _, f in ipairs(g.flippers) do
    local bx, by = f.px, g.th - f.py
    local tipx = bx + math.cos(f.angle)*f.len
    local tipy = by + math.sin(f.angle)*f.len
    setColor(1,0.85,0.2,1)
    love.graphics.setLineWidth(math.max(3, scale*0.42))
    drawSeg(ox+bx*scale, oy+by*scale, ox+tipx*scale, oy+tipy*scale, math.max(4,scale*0.42))
    setColor(1,1,1,1); love.graphics.circle("fill", ox+bx*scale, oy+by*scale, scale*0.22)
  end
  love.graphics.setLineWidth(1)
  if not preview and g.ball:isActive() then
    local bx, by = g.ball:getPosition()
    local c = g.def.ballcolor
    setColor(col(c,1)); love.graphics.circle("fill", ox+bx*scale, oy+by*scale, num(g.def.ballradius,0.5)*0.84*scale)
    setColor(1,1,1,0.9); love.graphics.circle("fill", ox+bx*scale-scale*0.15, oy+by*scale-scale*0.15, scale*0.13)
  end
end

local previewCache = {}
local function preview(idx)
  if not previewCache[idx] then previewCache[idx] = buildTable(idx); previewCache[idx].world:destroy() end
  return previewCache[idx]
end

function love.draw()
  setColor(0.02,0.02,0.08,1); love.graphics.rectangle("fill",0,0,W,H)
  if screen == "menu" then
    setColor(0.2,0.9,1,1); text("VECTOR PINBALL", 24, 18, fonts.title)
    setColor(0.7,0.75,0.9,1); text("9 mesas neón · GPL-3.0", 26, 68, fonts.small)
    for i, t in ipairs(TABLES) do
      local y = 104 + (i-1)*36
      if i == sel then
        setColor(0.1,0.25,0.45,1); love.graphics.rectangle("fill",20,y-4,300,32)
        setColor(1,0.9,0.3,1)
      else setColor(0.85,0.88,1,1) end
      text(i..". "..t.name, 32, y, fonts.mid)
      if highs[i] then setColor(0.6,0.65,0.8,1); text(tostring(highs[i]), 240, y, fonts.small) end
    end
    local g = preview(sel)
    drawTable(g, 355, 30, 13, true)
    setColor(0.7,0.75,0.9,1)
    text("Cruceta elige mesa · A juega", 24, 440, fonts.small)
    text("L1/R1 flippers · A lanza · X/Y empuja", 24, 458, fonts.small)
    return
  end
  local g = G
  local scale = 16
  local ox = (W - g.tw*scale)/2
  drawTable(g, ox, 0, scale, false)
  -- HUD lateral
  setColor(0.2,0.9,1,1); text(g.def.name, 14, 16, fonts.mid)
  setColor(1,1,1,1); text(tostring(g.score), 14, 46, fonts.big)
  setColor(0.7,0.75,0.9,1)
  text("Bola "..math.min(g.ballNo,g.balls).."/"..g.balls, 14, 88, fonts.small)
  if highs[g.idx] then text("Récord "..highs[g.idx], 14, 108, fonts.small) end
  if muted then text("Silencio", 14, 128, fonts.small) end
  text("L1/R1 flippers", 500, 16, fonts.small)
  text("A lanza", 500, 36, fonts.small)
  text("X/Y empuja", 500, 56, fonts.small)
  text("Start pausa", 500, 76, fonts.small)
  if g.state == "ready" and screen == "game" then
    setColor(1,0.9,0.3,1); text("Mantén A y suelta", 500, 420, fonts.small)
    setColor(0.25,0.25,0.35,1); love.graphics.rectangle("fill",500,444,120,14)
    setColor(1,0.5,0.15,1); love.graphics.rectangle("fill",500,444,120*g.charge,14)
  end
  if g.msgT > 0 and g.msg ~= "" then
    setColor(1,0.95,0.6,1); text(g.msg, 0, 448, fonts.mid, "center", W)
  end
  if screen == "pause" then
    setColor(0,0,0,0.65); love.graphics.rectangle("fill",0,0,W,H)
    setColor(1,1,1,1); text("PAUSA", 0, 180, fonts.title, "center", W)
    setColor(0.85,0.88,1,1)
    text("A / Start: seguir", 0, 250, fonts.mid, "center", W)
    text("B: volver a mesas", 0, 282, fonts.mid, "center", W)
    text("Select: sonido sí/no · Select+Start: salir", 0, 314, fonts.small, "center", W)
  elseif screen == "over" then
    setColor(0,0,0,0.65); love.graphics.rectangle("fill",0,0,W,H)
    setColor(1,0.9,0.3,1); text("FIN DE PARTIDA", 0, 150, fonts.title, "center", W)
    setColor(1,1,1,1); text(g.def.name.." · "..g.score, 0, 220, fonts.big, "center", W)
    if g.newHigh then setColor(0.4,1,0.6,1); text("¡Nuevo récord!", 0, 262, fonts.mid, "center", W) end
    setColor(0.85,0.88,1,1)
    text("A: otra partida · B: mesas", 0, 310, fonts.mid, "center", W)
  end
end

-- Acceso para harness Oracle (no afecta al juego)
VECTOR = {
  getState = function() return screen, sel, G end,
  startGame = startGame,
  launch = function(p) if G and G.state=="ready" then launch(p or 1) end end,
  tables = TABLES,
}
