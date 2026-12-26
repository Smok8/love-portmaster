require("handheld")
ResMgr = require("resmgr")

MusicMgr = require("musicmgr")
Rules = require("rules")
IngameState = require("ingameState")
require("input")
require("util")
require("slam")


--require("OnlineMultiplayer/server")

local Config = require("configuration")
local Rules = require("rules")
local Stack = require("stack")
local MainMenuState = require("mainMenuState")


VERSION = "v1 PortMaster (Smok)"
WIDTH = 700
HEIGHT = 442

local SCALEX = 640/700
local SCALEY = 640/700
local OFFY = (480 - 442*SCALEY)/2
local focus = true

stateStack = {}
config = nil
rules = nil

function love.load()
	-- Setup user data
	if love.filesystem.getInfo("usermaps") == false then
		love.filesystem.createDirectory("usermaps")
	end

	-- Read configuration
	config = Config.create()
	config:load()

	-- Load rules
	rules = Rules.create()
	rules:load()

	-- Setup screen
	setScreenMode()
	love.graphics.setDefaultFilter("nearest", "nearest")
	love.graphics.setLineStyle("rough")
	math.randomseed(os.time())

	-- Preload assets
	ResMgr.loadFonts()
	MusicMgr.loadSongs()

	-- Setup mouse
	love.mouse.setVisible(false)

	-- Setup gamestate stack
	stateStack = Stack.create()
	pushState(MainMenuState.create())
end

function love.update(dt)
	if not focus then return end
	if dt > 1/30 then
		dt = 1/30
	end

	stateStack:peek():baseUpdate(dt)
	
	--checkOrientation()
end

function love.draw()
	love.graphics.clear(0.05, 0.05, 0.12, 1)
	love.graphics.translate(0, OFFY)
	love.graphics.scale(SCALEX, SCALEY)

	local bottom = 1
	while stateStack:peek(bottom):isTransparent() == true do
		bottom = bottom + 1
	end
	for i=bottom, 1, -1 do
		stateStack:peek(i):baseDraw()
	end
	if not focus then
		love.graphics.setColor(0,0,0,128)
		love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
		love.graphics.setColor(255,255,255,255)
	end
	
end

function love.keypressed(k)
	stateStack:peek():keypressed(k)
end

function love.focus(f)
	focus = f
end

function love.textinput(text)
	stateStack:peek():textinput(text)
end
--[[
function love.mousepressed(x, y, button)
	stateStack:peek():mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
	stateStack:peek():mousereleased(x, y, button)
end
--]]
function love.joystickpressed(joystick, button)
	stateStack:peek():joystickpressed(joystick, button)
end

function pushState(state)
	stateStack:push(state)
end

function popState()
	stateStack:pop()
end

function setScreenMode()
	-- Panel fijo 640x480: juego 700x442 encajado entero, letterbox.
	SCALEX = 640/WIDTH
	SCALEY = SCALEX
	OFFY = (480 - HEIGHT*SCALEY)/2
end

function setScissor(x, y, width, height)
	if x then
		love.graphics.setScissor(x*SCALEX, y*SCALEY, width*SCALEX, height*SCALEY)
	else
		love.graphics.setScissor()
	end
end

