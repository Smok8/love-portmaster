local conf = require("conf")
local engine = require("engine")
local handheld = require("handheld")
local util = require("util")

local eng = engine.newEngine()

function love.load()
	eng:load()
	handheld.install(eng)
end

function love.update(dt)
	handheld.update(dt)
	if not handheld.isBlocking() then
		eng:update(dt)
	end
end

function love.keypressed(key)
	if handheld.handleKey(key) then
		return
	end
	eng:keypressed(key)
end

function love.mousemoved(x, y)
	-- Real mouse (desktop fallback) drives the virtual cursor.
	handheld.syncMouse(x, y)
	x, y = util.scaledCoords(x, y, conf.SCALE)
	eng:mousemoved(x, y)
end

function love.mousepressed(x, y, button)
	if handheld.isBlocking() then
		return
	end
	x, y = util.scaledCoords(x, y, conf.SCALE)
	eng:mousepressed(x, y, button)
end

function love.draw()
	-- Letterbox bars above/below the 640x360 game area.
	love.graphics.clear(0, 0, 0, 1)
	love.graphics.translate(0, conf.OFFSET_Y)
	love.graphics.scale(conf.SCALE, conf.SCALE)
	eng:draw()
	handheld.draw()
end
