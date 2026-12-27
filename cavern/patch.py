#!/usr/bin/env python3
import pathlib, sys
R = pathlib.Path.home() / "workspace/cavern/port/cavern/gamedata"
def sub(p, pairs):
    f = R / p; s = f.read_text()
    for a, b in pairs:
        if a not in s: print("MISS", p, a[:70]); sys.exit(1)
        s = s.replace(a, b, 1)
    f.write_text(s); print("ok", p)

sub("conf.lua", [
 ('t.identity = "cavern"', 't.identity = "cavern-portmaster"'),
 ('t.version  = "11.4"', 't.version  = "11.5"'),
 ('t.window.width      = 1152', 't.window.width      = 640'),
 ('t.window.height     = 768', 't.window.height     = 480'),
])

sub("source/startup/startup.lua", [(
"""  if love.system.getOS() ~= "Web" then
    local screen_width, screen_height = love.window.getDesktopDimensions()
    local w_scale = screen_width / gameWidth
    local h_scale = screen_height / gameHeight

    -- scale set to be the lesser of w_scale and h_scale
    -- this way, the game window will not ever exceed screen size
    if w_scale < h_scale then
      scale = w_scale
    else
      scale = h_scale
    end

    scale = scale * offset

    love.window.setMode(gameWidth * scale, gameHeight * scale, {fullscreen = false,
      fullscreentype = "desktop", resizable = false, borderless = false,
      vsync = true})
  end""",
"""  -- PortMaster (Smok): ventana fija 640x480 (RG40XX H). El contenido
  -- 1152x768 escala a 640x427; la cámara ve algo más de alto, sin bandas
  -- en partida. La interfaz se centra con bandY en main.lua.
  scale = math.min(640 / gameWidth, 480 / gameHeight)
  bandY = (480 - gameHeight * scale) / 2
  love.window.setMode(640, 480, {fullscreen = false,
    fullscreentype = "desktop", resizable = false, borderless = false,
    vsync = true})"""),
 ('  require("source/startup/main_require")\n  getGlobals()',
  '  require("source/startup/main_require")\n  getGlobals()\n  require("source/handheld")'),
])

sub("main.lua", [
 ("""function love.update(dt)

  if gameState.state == 1 then""",
  """function love.update(dt)

  pad.menuNav()
  pad.updateAim()
  if pad.paused then return end

  if gameState.state == 1 then"""),
 ("""  cam:detach()

  menuDraw()

  textBox:draw()
  intro:drawInterrupt()

  saveUtil:drawMessage()""",
  """  cam:detach()

  love.graphics.push()
  love.graphics.translate(0, bandY or 0)
  menuDraw()

  textBox:draw()
  intro:drawInterrupt()

  saveUtil:drawMessage()
  love.graphics.pop()
  pad.drawPause()"""),
 ("""  if key == "space" then
    player:swapWeapon()
  end""",
  """  if key == "space" then
    player:swapWeapon()
  end
  if key == "escape" and gameState.state == 1 then
    pad.paused = not pad.paused
  end"""),
])

# Player: movimiento twin-stick + disparo + mira
sub("source/player.lua", [
 ("""    if love.keyboard.isDown("down") or love.keyboard.isDown("s") then
      self.physics:applyForce(0, self.moveForce)
    end
    if love.keyboard.isDown("up") or love.keyboard.isDown("w") then
      self.physics:applyForce(0, -1 * self.moveForce)
    end
    if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
      self.physics:applyForce(-1 * self.moveForce, 0)
    end
    if love.keyboard.isDown("right") or love.keyboard.isDown("d") then
      self.physics:applyForce(self.moveForce, 0)
    end""",
  """    local mvx, mvy = pad.moveVec()
    if love.keyboard.isDown("down") or love.keyboard.isDown("s") then mvy = 1 end
    if love.keyboard.isDown("up") or love.keyboard.isDown("w") then mvy = -1 end
    if love.keyboard.isDown("left") or love.keyboard.isDown("a") then mvx = -1 end
    if love.keyboard.isDown("right") or love.keyboard.isDown("d") then mvx = 1 end
    if mvx ~= 0 or mvy ~= 0 then
      local m = math.max(1, math.sqrt(mvx * mvx + mvy * mvy))
      self.physics:applyForce(mvx / m * self.moveForce,
                              mvy / m * self.moveForce)
    end"""),
 ('  if love.mouse.isDown(1) and self.shotCooldown[self.weapon] <= 0 and self.state == 1 then',
  '  if (love.mouse.isDown(1) or pad.fireDown()) and self.shotCooldown[self.weapon] <= 0 and self.state == 1 then'),
])

# Mira: cam:mousePosition -> pad.aimPoint en player/utilities
for p in ["source/player.lua", "source/global/utilities.lua"]:
    f = R / p; s = f.read_text()
    s = s.replace("local mx, my = cam:mousePosition()",
                  "local mx, my = pad.aimPoint(px, py)")
    s = s.replace("mx, my = cam:mousePosition()",
                  "mx, my = pad.aimPoint(px, py)")
    f.write_text(s); print("aim", p)
# utilities toMouseVector(px,py) ya tiene px,py; toPlayerVector sin args también
# player drawHealth tiene px,py; update tiene px,py? facing usa px definido antes sí.
# player:draw usa px,py sí.

# Menú: foco por cruceta + textos ES
sub("source/ui/mainMenu.lua", [
 ('buttons[1] = {376, 380, 360, 72, "New Game"}',
  'buttons[1] = {376, 380, 360, 72, "Nueva partida"}'),
 ('buttons[2] = {376, 476, 360, 72, "Continue"}',
  'buttons[2] = {376, 476, 360, 72, "Continuar"}'),
 ('      if buttons:mouseCheck(b) then -- if the mouse is over the button...',
  '      if buttons:mouseCheck(b) or b == buttons[pad.menuSel] then'),
 ('        if bText == "New Game" then\n          buttons.message = "Start a new game - erases old save file"',
  '        if bText == "Nueva partida" then\n          buttons.message = "Empieza de cero: borra la partida guardada"'),
 ('        elseif bText == "Continue" then\n          buttons.message = "Continue from where you left off"',
  '        elseif bText == "Continuar" then\n          buttons.message = "Sigue donde lo dejaste"'),
 ('          buttons.message = "Turn music and sound effects on or off"',
  '          buttons.message = "Activa o silencia música y efectos"'),
 ('          buttons.message = "View the code on GitHub"',
  '          buttons.message = "Ver el código en GitHub"'),
 ('  love.graphics.printf(buttons.message, 0, love.graphics.getHeight() - 80, love.graphics.getWidth(), "center")',
  '  love.graphics.printf(buttons.message, 0, gameHeight * scale - 52, gameWidth * scale, "center")'),
])

# scrollText UTF-8 + avance con mando
sub("source/text/scrollText.lua", [
 ('scroll = {}', 'scroll = {}\nlocal utf8 = require("utf8")'),
 ('      if self.charNum < string.len(self.fullMessage) then',
  '      if self.charNum < utf8.len(self.fullMessage) then'),
 ('          self.text = string.sub(self.fullMessage, 1, self.charNum)',
  '          self.text = string.sub(self.fullMessage, 1, utf8.offset(self.fullMessage, self.charNum + 1) - 1)'),
 ("""          local nextLetter = string.sub(self.fullMessage, self.charNum+1, self.charNum+1)
          local curLetter = string.sub(self.fullMessage, self.charNum, self.charNum)""",
  """          local nextLetter = string.sub(self.fullMessage, utf8.offset(self.fullMessage, self.charNum + 1) or #self.fullMessage + 1, (utf8.offset(self.fullMessage, self.charNum + 2) or #self.fullMessage + 1) - 1)
          local curLetter = string.sub(self.fullMessage, utf8.offset(self.fullMessage, self.charNum), utf8.offset(self.fullMessage, self.charNum + 1) - 1)"""),
 ("""            self.fullMessage = string.sub(self.fullMessage, 1, self.charNum) ..
              " " .. string.sub(self.fullMessage, self.charNum+2,
                string.len(self.fullMessage))""",
  """            self.fullMessage = string.sub(self.fullMessage, 1, utf8.offset(self.fullMessage, self.charNum + 1) - 1) ..
              " " .. string.sub(self.fullMessage, utf8.offset(self.fullMessage, self.charNum + 2) or #self.fullMessage + 1)"""),
 ('          if string.byte( string.sub(self.text, self.charNum, self.charNum) ) > 32 then',
  '          if curLetter ~= " " and curLetter ~= "\\n" and curLetter ~= "" then'),
 ('        if love.keyboard.isDown("space","return", \'w\', \'a\', \'s\', \'d\') or love.mouse.isDown(1,2) then',
  '        if pad.advanceDown() or love.mouse.isDown(1,2) then'),
])

# Traducciones
sub("source/text/messages.lua", [
 ('"You got the blaster!"', '"¡Has conseguido el blaster!"'),
 ('"Use the mouse to aim, and\\n<LEFT CLICK> to shoot!"',
  '"Apunta con el stick derecho\\ny dispara con <R2> o <A>."'),
 ('"You got the Rocket Launcher!"', '"¡Has conseguido el lanzacohetes!"'),
 ('"<LEFT CLICK> to launch a missile\\nthat explodes upon impact,\\ndealing massive damage."',
  '"Dispara con <R2> o <A> un misil\\nque explota al impactar y\\ncausa un daño enorme."'),
 ('"Press the <SPACEBAR> or scroll\\nthe mouse wheel to switch\\nyour equipped weapon."',
  '"Cambia de arma con <Y>,\\n<L1> o <R1>."'),
 ('"You got the Spear Gun!"', '"¡Has conseguido el arpón!"'),
 ('"<LEFT CLICK> to shoot a spear,\\neven while underwater."',
  '"Dispara lanzas con <R2> o <A>,\\nincluso bajo el agua."'),
 ('"You got the Aqua Pack!"', '"¡Has conseguido el Aqua Pack!"'),
 ('"Your suit is now capable of\\ngoing underwater."',
  '"Tu traje ya puede\\nsumergirse bajo el agua."'),
 ('"You got a Health Upgrade!"', '"¡Mejora de salud!"'),
 ('"Your health has been restored,\\nand your maximum health has\\nincreased by 5."',
  '"Salud restaurada y\\nsalud máxima +5."'),
 ('"No save file found."', '"No hay partida guardada."'),
 ('"Use <W><A><S><D> to move.\\nUse the mouse to look around."',
  '"Muévete con el stick izquierdo.\\nApunta con el derecho."'),
])
# Intro completa ES (sustituye bloque)
f = R / "source/text/messages.lua"; s = f.read_text()
i, j = s.index("messages.intro = {"), s.index("messages.tutorial")
intro = '''messages.intro = {
  "31-1-2056              \\n"
  .. "San Luis, Misuri, Estados Unidos     @\\n\\n"
  .. "El asteroide \\"433 Eros\\" se ha estrellado contra la Tierra,\\na unos 48 km "
  .. "al suroeste de la ciudad.@El impacto ha destapado la\\nentrada a unas cuevas "
  .. "inexploradas bajo tierra.      @\\n\\n"
  .. "En 2053 se descubrió que Eros albergaba una\\nnueva forma de "
  .. "vida.@Se ha detectado movimiento bajo la\\nsuperficie del impacto: esas formas de vida\\nalienígenas han migrado a las cuevas."
  .. "      @\\n\\n"
  .. "Enviamos a un experto a investigar."

}

'''
f.write_text(s[:i] + intro + s[j:]); print("intro ES")

sub("source/text/tutorial.lua", [
 ('love.graphics.printf("Use the arrow keys\\nor <WASD> to move", x, y, sectionW, "center")',
  'love.graphics.printf("Muévete con el\\nstick izquierdo", x, y, sectionW, "center")'),
 ('love.graphics.printf("Point with the mouse\\nto look around", x, y + 224, sectionW, "center")',
  'love.graphics.printf("Apunta con el\\nstick derecho", x, y + 224, sectionW, "center")'),
])
sub("source/text/credits.lua", [
 ('"Created by Kyle Schaub"', '"Creado por Kyle Schaub"'),
 ('"All code, art, and music is available on GitHub."',
  '"Código, arte y música están en GitHub."'),
 ('"This is an open-source Love2D project."',
  '"Proyecto LÖVE de código abierto."'),
 ('"All of my supportive students on Udemy"',
  '"A mis alumnos de Udemy, por su apoyo"'),
 ('"Everyone who helped with testing and reporting bugs"',
  '"A quienes probaron y reportaron fallos"'),
 ('"Special Thanks to:"', '"Agradecimientos especiales:"'),
 ('"Thank you for playing!"', '"¡Gracias por jugar!"'),
])
sub("source/levels/intro.lua", [
 ('love.graphics.print("Skip?", w - 96 * scale, h - 52 * scale)',
  'love.graphics.print("¿Saltar?", w - 150 * scale, h - 52 * scale)'),
])
sub("source/global/saveUtil.lua", [
 ('saveUtil.message.text = "Saving..."', 'saveUtil.message.text = "Guardando..."'),
])
sub("source/enemies/boss.lua", [
 ('love.graphics.printf("BOSS"', 'love.graphics.printf("JEFE"'),
])
print("TODO OK")
