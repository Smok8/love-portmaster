-- PortMaster handheld shim (Smok): una sola fuente, botones crudos H700.
-- Indices LOVE (1-based): B=4, A=5, X=6, Y=7, Select=10, Start=11.
-- Cruceta por hat, stick izquierdo por ejes. Sin API gamepad SDL.
local M = {}
local prev = {}
local prevDir = {}
local logged = false

local function press(key) love.keypressed(key) end
local function release(key) love.keyreleased(key) end

local function edge(name, down, onPress, onRelease)
	if down and not prev[name] then
		print("[handheld] " .. name .. " gamestate=" .. tostring(gamestate))
		if onPress then onPress() end
	elseif not down and prev[name] then
		if onRelease then onRelease() end
	end
	prev[name] = down
end

function M.update()
	local sticks = love.joystick.getJoysticks()
	local joy = sticks[1]
	if not joy then return end
	if not logged then
		logged = true
		print("[handheld] joystick: " .. tostring(joy:getName()) ..
			" buttons=" .. joy:getButtonCount() ..
			" axes=" .. joy:getAxisCount() ..
			" hats=" .. joy:getHatCount())
	end
	local function btn(i) return joy:isDown(i) end

	-- A: saltar en partida (duracion = altura), confirmar en menus
	edge("A", btn(5),
		function() press(gamestate == STATE_INGAME and "space" or "return") end,
		function() release("space") end)
	-- B: volver al checkpoint en partida, atras en menus
	edge("B", btn(4),
		function() press(gamestate == STATE_INGAME and "r" or "escape") end)
	-- X/Y: pausa en partida, atras en menus
	edge("X", btn(6), function() press("escape") end)
	edge("Y", btn(7), function() press("escape") end)
	-- Start: reiniciar nivel en partida, confirmar en menus
	edge("Start", btn(11), function() press("return") end)
	-- Select solo no hace nada: Select+Start sale via gptokeyb

	-- Cruceta (hat) + stick izquierdo (ejes 1/2), bordes con histeresis
	local hx, hy = 0, 0
	if joy:getHatCount() >= 1 then
		local h = joy:getHat(1)
		if h:find("l") then hx = -1 elseif h:find("r") then hx = 1 end
		if h:find("u") then hy = -1 elseif h:find("d") then hy = 1 end
	end
	local ax, ay = 0, 0
	if joy:getAxisCount() >= 2 then ax, ay = joy:getAxis(1), joy:getAxis(2) end
	local dir = {
		left  = hx < 0 or ax < -0.5,
		right = hx > 0 or ax >  0.5,
		up    = hy < 0 or ay < -0.5,
		down  = hy > 0 or ay >  0.5,
	}
	for _, name in ipairs({"left", "right", "up", "down"}) do
		if dir[name] and not prevDir[name] then
			print("[handheld] " .. name .. " gamestate=" .. tostring(gamestate))
			press(name)
		end
		prevDir[name] = dir[name]
	end
end

return M
