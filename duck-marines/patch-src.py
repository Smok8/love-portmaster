#!/usr/bin/env python3
# Adaptación handheld Duck Marines (Smok): aplica sobre src/ copiado del fork libre.
import re, pathlib
S = pathlib.Path(__file__).parent / "src"
def sub(f, a, b, n=1):
    p = S / f; t = p.read_text()
    assert a in t, (f, a[:60])
    p.write_text(t.replace(a, b, n))

# conf: ventana 640x480
(S/"conf.lua").write_text('''function love.conf(t)
    t.identity = "duckmarines"
    t.version = "11.5"
    t.window.title = "Duck Marines"
    t.window.width = 640
    t.window.height = 480
    t.window.fullscreen = false
    t.window.resizable = false
    t.window.vsync = 1
    t.modules.physics = false
end
''')

# handheld.lua: shim colores 0-255 -> 0-1 (fork mezcla ambos) + log mando
(S/"handheld.lua").write_text('''-- Shim handheld (Smok): el fork mezcla colores 0-255 y 0-1 de LÖVE 11.
-- Si algun componente pasa de 1, se interpreta la llamada como 0-255.
local _setColor = love.graphics.setColor
function love.graphics.setColor(r, g, b, a)
    if type(r) == "table" then r, g, b, a = r[1], r[2], r[3], r[4] end
    if a == nil and ((r or 0) > 1 or (g or 0) > 1 or (b or 0) > 1) then a = 255 end
    r, g, b, a = r or 1, g or 1, b or 1, a or 1
    if r > 1 or g > 1 or b > 1 or a > 1 then
        r, g, b, a = r/255, g/255, b/255, a/255
    end
    return _setColor(r, g, b, a)
end
print("[handheld] Duck Marines PortMaster v1, 640x480 letterbox")
for i, j in ipairs(love.joystick.getJoysticks()) do
    print("[handheld] joystick " .. i .. ": " .. tostring(j:getName())
        .. " buttons=" .. j:getButtonCount() .. " axes=" .. j:getAxisCount()
        .. " hats=" .. j:getHatCount())
end
return {}
''')

# main.lua: sin touch/opus, escala letterbox, sin teclado en menu
sub("main.lua", 'ResMgr = require("resmgr")\nOpusPlayer = require ("OpusPlayer")\n',
    'require("handheld")\nResMgr = require("resmgr")\n')
sub("main.lua", ''' touchControls = require("touchControls")
 touchControls:init()
 
 \t LastOrientation="portrait"
 MobileOrientation="portrait"
''', '')
sub("main.lua", "local SCALEX = 1\nlocal SCALEY = 1",
    "local SCALEX = 640/700\nlocal SCALEY = 640/700\nlocal OFFY = (480 - 442*SCALEY)/2")
sub("main.lua", '''function love.update(dt)
\taudio.update(dt)
\tif gameMusic then gameMusic:update() end
''', "function love.update(dt)\n")
sub("main.lua", '''function love.draw()
\tif MobileOrientation == "portrait" then
\t\tlove.graphics.rotate( 0 )
\t\tlove.graphics.translate(10,0)
\telseif MobileOrientation == "landscape" then
\t\tlove.graphics.rotate( 1.57 )
\t\tlove.graphics.translate(120,-1000)
\tend

\tlove.graphics.scale(SCALEX, SCALEY)
''', '''function love.draw()
\tlove.graphics.clear(0.05, 0.05, 0.12, 1)
\tlove.graphics.translate(0, OFFY)
\tlove.graphics.scale(SCALEX, SCALEY)
''')
sub("main.lua", "\ttouchControls:draw()\n", "")
sub("main.lua", '''function setScreenMode()
\tif config.fullscreen == true then
\t\tlocal swidth, sheight = love.window.getDesktopDimensions()
\t\tSCALEX = swidth/WIDTH
\t\tSCALEY = sheight/HEIGHT
\t\t--love.window.setMode(0, 0, {fullscreen=true, vsync=config.vsync})
\telse
\t\tSCALEX = 2
\t\tSCALEY = 2
\t\t--love.window.setMode(WIDTH, HEIGHT, {fullscreen=false, vsync=config.vsync})
\tend
end''', '''function setScreenMode()
\t-- Panel fijo 640x480: juego 700x442 encajado entero, letterbox.
\tSCALEX = 640/WIDTH
\tSCALEY = SCALEX
\tOFFY = (480 - HEIGHT*SCALEY)/2
end''')
# fuera checkOrientation entero
t = (S/"main.lua").read_text()
t = re.sub(r"\nfunction checkOrientation\(\).*?\nend\n?$", "\n", t, flags=re.S)
(S/"main.lua").write_text(t)
sub("main.lua", 'VERSION = "1.0"', 'VERSION = "v1 PortMaster (Smok)"')

# musicmgr: ogg nativo LÖVE, sin FFI opus
(S/"musicmgr.lua").write_text('''local MusicMgr = {}
MusicMgr.__index = MusicMgr
MusicMgr.STATE_NONE     = 0
MusicMgr.STATE_MENU     = 1
MusicMgr.STATE_INGAME   = 2
MusicMgr.STATE_MINIGAME = 3
MusicMgr.STATE_GAMEOVER = 4

local musicState = MusicMgr.STATE_NONE
local menuSong = "UncleBibby_Bubbling_Pots_and_Troubling_Thoughts.ogg"
local minigameSong = "RoccoW-Break-A-Leg.ogg"
local gameOverSong = "UncleBibby_Human_Crossing.ogg"
local ingameSongs = {}

function MusicMgr.loadSongs()
\tfor i, song in ipairs(love.filesystem.getDirectoryItems("res/music/")) do
\t\tlocal ending = song:sub(-4):lower()
\t\tif ending == ".ogg"
\t\tand song ~= menuSong and song ~= minigameSong and song ~= gameOverSong then
\t\t\ttable.insert(ingameSongs, song)
\t\tend
\tend
end

function MusicMgr.playIngame()
\tif #ingameSongs == 0 then stopMusic() return end
\tif musicState == MusicMgr.STATE_INGAME then return end
\tplayMusic(table.random(ingameSongs))
\tmusicState = MusicMgr.STATE_INGAME
end

function MusicMgr.playMenu()
\tif musicState == MusicMgr.STATE_MENU then return end
\tplayMusic(menuSong)
\tmusicState = MusicMgr.STATE_MENU
end

function MusicMgr.playMinigame()
\tif musicState == MusicMgr.STATE_MINIGAME then return end
\tplayMusic(minigameSong)
\tmusicState = MusicMgr.STATE_MINIGAME
end

function MusicMgr.playGameOver()
\tif musicState == MusicMgr.STATE_GAMEOVER then return end
\tplayMusic(gameOverSong)
\tmusicState = MusicMgr.STATE_GAMEOVER
end

return MusicMgr
''')

# resmgr: volumen seguro si no hay musica
sub("resmgr.lua", '''function updateVolume()
\tcurrentSongSource:setVolume(config.music_volume/5)''',
    '''function updateVolume()
\tif currentSongSource then currentSongSource:setVolume(config.music_volume/5) end''')

# input.lua: mando crudo H700, una sola fuente.
# Indices LOVE: A=4 (este), B=5 (sur), Y=6 (oeste), X=7 (norte),
# L1=8, R1=9, Select=10, Start=11. Flechas por posicion fisica:
# X arriba, A derecha, B abajo, Y izquierda. A tambien confirma/click.
t = (S/"input.lua").read_text()
old_create = re.search(r"\tif joystick:isGamepad\(\).*?\n\tend\n", t, re.S).group(0)
t = t.replace(old_create, '''\tself.leftXAxis = 1
\tself.leftYAxis = 2
\tself.rightXAxis = 3
\tself.rightYAxis = 4
\tself.buttonup = 7    -- X fisico (norte)
\tself.buttonright = 4 -- A fisico (este)
\tself.buttondown = 5  -- B fisico (sur)
\tself.buttonleft = 6  -- Y fisico (oeste)
\tself.buttonstart = 11
''')
t = t.replace('''\tlocal rightx = self.joystick:getAxis(self.rightXAxis)
\tlocal righty = self.joystick:getAxis(self.rightYAxis)

\tif rightx and righty and not self:inDeadZone(rightx, righty) then
\t\tself.action = vecToDir(rightx, righty)
\tend
''', '''\t-- Cruceta (hat) mueve el cursor como el stick izquierdo.
\tlocal hx, hy = 0, 0
\tif self.joystick:getHatCount() >= 1 then
\t\tlocal h = self.joystick:getHat(1)
\t\tif h:find("l") then hx = -1 elseif h:find("r") then hx = 1 end
\t\tif h:find("u") then hy = -1 elseif h:find("d") then hy = 1 end
\tend
\tif (hx ~= 0 or hy ~= 0) and (not self:isDown() or not self.lock) then
\t\tdx = hx * self.SPEED * dt
\t\tdy = hy * self.SPEED * dt
\t\treturn dx, dy, false
\tend
''')
t = t.replace('''\t\tif button == self.buttona then
\t\t\tself.clicked = true
\t\tend''', '''\t\tif button == self.buttonright then
\t\t\tself.clicked = true
\t\tend
\t\tprint("[handheld] button " .. tostring(button))''')
t = t.replace('''\t\tif button == self.buttony then
\t\t\tself.action = 0
\t\telseif button == self.buttonb then
\t\t\tself.action = 1
\t\telseif button == self.buttona then
\t\t\tself.action = 2
\t\telseif button == self.buttonx then
\t\t\tself.action = 3
\t\tend''', '''\t\tif button == self.buttonup then
\t\t\tself.action = 0
\t\telseif button == self.buttonright then
\t\t\tself.action = 1
\t\telseif button == self.buttondown then
\t\t\tself.action = 2
\t\telseif button == self.buttonleft then
\t\t\tself.action = 3
\t\tend''')
t = t.replace("return self.joystick:isDown(self.buttony, self.buttonb, self.buttona, self.buttonx)",
              "return self.joystick:isDown(self.buttonup, self.buttonright, self.buttondown, self.buttonleft)")
(S/"input.lua").write_text(t)

# mainMenu: sin teclado ni editor; creditos musica libres
sub("mainMenuState.lua", "\ttable.insert(self.inputs, KeyboardInput.create())\n", "")
sub("mainMenuState.lua", '\tself.menu:addButton("LEVEL EDITOR", "editor")\n', "")
sub("mainMenuState.lua", '"Menu MUSIC BY UncleBibby"', '"MUSIC: UncleBibby, RoccoW, Rolemusic, Multifaros, congusbongus (CC)"')
sub("mainMenuState.lua", '"OST by UncleBibby, RoccoW, Multifaros & congusbongus"',
    '"Stick/D-pad cursor - A confirm - Start pause - Select+Start exit"')

# inputSelect: jugador 1 entra solo con el mando; texto claro
sub("inputSelectState.lua", '"PRESS ACTION BUTTON TO JOIN"',
    '"YOU + 3 CPU BOTS - A: CONTINUE (click stars = AI level)"')
sub("inputSelectState.lua", "\tself.bg = ResMgr.getImage(\"bg_stars.png\")",
    """\tlocal sticks = love.joystick.getJoysticks()
\tif sticks[1] then self:addInput(JoystickInput.create(sticks[1])) end
\tself.bg = ResMgr.getImage("bg_stars.png")""")
# addInput usa leaveButtons/aiLevelSelections ya creados: ok, pero cursors antes de bg ok

# options: solo volumenes
sub("optionsState.lua", '\tself.fullscreenButton = self.menu:addButton("", "fullscreen")\n\tself.vsyncButton = self.menu:addButton("", "vsync")\n', "")
sub("optionsState.lua", '\tself.fullscreenButton.text = "FULLSCREEN: " .. boolToStr(config.fullscreen)\n\tself.vsyncButton.text = "VSYNC: " .. boolToStr(config.vsync)\n', "")
print("patched")
