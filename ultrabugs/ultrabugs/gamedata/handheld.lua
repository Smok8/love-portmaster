-- UltraBugs para PortMaster (Smok v1): una sola fuente de mando.
-- Botones crudos H700 en indices LOVE (probados en RG40XX H):
--   B=4, A=5, X=6, Y=7, L1=8, R1=9, Select=10, Start=11
-- mas hat (cruceta) y ejes 1/2 (stick izquierdo).
-- Sin API gamepad SDL: mezclar API+crudos ya cerro Not Tetris 2 v1
-- al tocar cualquier boton. Select+Start sale via gptokeyb.
--
-- El juego original es de raton+teclado: este shim mantiene un cursor
-- virtual en coordenadas de juego (320x180), lo expone como posicion
-- del raton (love.mouse.getPosition) para que el hover del HUD/tablero
-- funcione, y traduce los botones a los clics/teclas que el juego ya
-- entiende (clic izquierdo, space, 1/2/3, escape).
local conf = require("conf")
local util = require("util")

local handheld = {
	cursorX = conf.SCREEN_WIDTH / 2,
	cursorY = conf.SCREEN_HEIGHT / 2,
	overlay = nil, -- nil | "pause" | "help"
	prev = {},
	hatPrev = "c",
	hatTimer = 0,
	wasInGame = false,
}

-- AJUSTABLE: velocidad del cursor con el stick, en pixeles de juego
-- por segundo a fondo de stick. Subir = cursor mas rapido.
-- Archivo: ultrabugs/gamedata/handheld.lua, variable CURSOR_SPEED.
local CURSOR_SPEED = 150
local DEADZONE = 0.25
-- Paso de la cruceta: una casilla del tablero (16 px de juego).
local DPAD_STEP = conf.SPRITE_SIZE
local DPAD_DELAY = 0.35 -- espera antes de repetir al mantener
local DPAD_REPEAT = 0.16 -- ritmo de repeticion

local BUTTON_NAME = {
	[4] = "B", [5] = "A", [6] = "X", [7] = "Y", [8] = "L1", [9] = "R1",
	[10] = "Select", [11] = "Start",
}

local engine = nil

local function joystick()
	local sticks = love.joystick.getJoysticks()
	return sticks and sticks[1] or nil
end

--- Juego en curso si la pantalla superior es la de partida, o nil.
function handheld.getGame()
	if not engine then
		return nil
	end
	local screen = engine:peek()
	return screen and screen.game or nil
end

function handheld.inGame()
	return handheld.getGame() ~= nil
end

function handheld.isBlocking()
	return handheld.overlay ~= nil
end

local function clampCursor()
	handheld.cursorX = math.max(0, math.min(conf.SCREEN_WIDTH - 1, handheld.cursorX))
	handheld.cursorY = math.max(0, math.min(conf.SCREEN_HEIGHT - 1, handheld.cursorY))
end

--- Posicion del cursor en pixeles de ventana (para clics y hover).
local function cursorScreen()
	return handheld.cursorX * conf.SCALE,
		handheld.cursorY * conf.SCALE + conf.OFFSET_Y
end

--- Sincroniza el cursor virtual con un raton real (fallback escritorio).
function handheld.syncMouse(x, y)
	handheld.cursorX, handheld.cursorY = util.scaledCoords(x, y, conf.SCALE)
	clampCursor()
end

local function click(button)
	local x, y = cursorScreen()
	love.mousepressed(x, y, button)
end

local function key(k)
	love.keypressed(k)
end

--- Centro en pantalla de la casilla (gx, gy) del tablero.
--- El panel del tablero esta en (80, 10) en screens.lua.
local function tileCenter(gx, gy)
	return 80 + gx * conf.SPRITE_SIZE + conf.SPRITE_SIZE / 2,
		10 + gy * conf.SPRITE_SIZE + conf.SPRITE_SIZE / 2
end

local function snapToUnit(unit)
	handheld.cursorX, handheld.cursorY = tileCenter(unit.x, unit.y)
	clampCursor()
end

--- L1/R1: selecciona el marine anterior/siguiente vivo, llevando el
--- cursor a su casilla y haciendo clic sobre el (modo movimiento).
local function cycleMarine(dir)
	local game = handheld.getGame()
	if not game or game.state ~= "player_turn" then
		return
	end
	local alive = {}
	for _, unit in ipairs(game.playerUnits) do
		if unit:isAlive() then
			table.insert(alive, unit)
		end
	end
	if #alive == 0 then
		return
	end
	local idx = 0
	for i, unit in ipairs(alive) do
		if unit == game.selectedUnit then
			idx = i
			break
		end
	end
	local nextUnit = alive[((idx - 1 + dir) % #alive) + 1]
	snapToUnit(nextUnit)
	click(1)
	print(("[handheld] marine -> %s (%d,%d)"):format(
		nextUnit.kind.name, nextUnit.x, nextUnit.y))
end

--- X: cicla el modo de accion mover -> disparar -> melee -> mover.
local function cycleAction()
	local game = handheld.getGame()
	if not game or not game.selectedUnit then
		return
	end
	if game.action == "move" then
		key("2")
	elseif game.action == "shoot" then
		key("3")
	else
		key("1")
	end
	print("[handheld] modo -> " .. tostring(game.action))
end

local function press(raw)
	local name = BUTTON_NAME[raw] or "?"
	print(("[handheld] raw %d (%s) overlay=%s inGame=%s cursor=%d,%d"):format(
		raw, name, tostring(handheld.overlay), tostring(handheld.inGame()),
		math.floor(handheld.cursorX), math.floor(handheld.cursorY)))

	if raw == 10 then -- Select: ayuda (con Start sale via gptokeyb)
		handheld.overlay = handheld.overlay == "help" and nil or "help"
		return
	end

	if handheld.overlay then
		-- Pausa/ayuda: A, B o Start reanudan; el resto no llega al juego.
		if raw == 5 or raw == 4 or raw == 11 then
			handheld.overlay = nil
		end
		return
	end

	if not handheld.inGame() then
		-- Titulo/mision/game over/victoria: A o Start confirman (space).
		-- B no hace nada aqui: no cierra ni avanza.
		if raw == 5 or raw == 11 then
			key("space")
		end
		return
	end

	if raw == 5 then -- A: clic / confirmar en el tablero o HUD
		click(1)
	elseif raw == 4 then -- B: deseleccionar / atras
		key("escape")
		local game = handheld.getGame()
		if game then
			game.action = "move"
		end
	elseif raw == 6 then -- X: ciclar modo mover/disparar/melee
		cycleAction()
	elseif raw == 7 then -- Y: fin de turno
		key("space")
	elseif raw == 8 then -- L1: marine anterior
		cycleMarine(-1)
	elseif raw == 9 then -- R1: marine siguiente
		cycleMarine(1)
	elseif raw == 11 then -- Start: pausa
		handheld.overlay = "pause"
	end
end

--- Teclas reales cuando hay overlay: space/escape reanudan y el resto
--- queda bloqueado. Devuelve true si la tecla ha sido consumida.
function handheld.handleKey(k)
	if not handheld.overlay then
		return false
	end
	if k == "space" or k == "escape" or k == "return" then
		handheld.overlay = nil
	end
	return true
end

function handheld.install(eng)
	engine = eng
	-- El hover del juego lee love.mouse.getPosition(): se le da el
	-- cursor virtual en pixeles de ventana.
	love.mouse.getPosition = function()
		return cursorScreen()
	end
	love.mouse.setVisible(false)
	local joy = joystick()
	if joy then
		print(("[handheld] joystick: %s guid=%s buttons=%d axes=%d hats=%d")
			:format(joy:getName(), joy:getGUID(), joy:getButtonCount(),
				joy:getAxisCount(), joy:getHatCount()))
	else
		print("[handheld] sin joystick al arrancar")
	end
end

local function hatStep(hat)
	local dx, dy = 0, 0
	if hat:find("l") then dx = -1 end
	if hat:find("r") then dx = 1 end
	if hat:find("u") then dy = -1 end
	if hat:find("d") then dy = 1 end
	handheld.cursorX = handheld.cursorX + dx * DPAD_STEP
	handheld.cursorY = handheld.cursorY + dy * DPAD_STEP
	clampCursor()
end

function handheld.update(dt)
	-- Al entrar en partida, cursor sobre el primer marine vivo.
	local inGame = handheld.inGame()
	if inGame and not handheld.wasInGame then
		local game = handheld.getGame()
		for _, unit in ipairs(game.playerUnits) do
			if unit:isAlive() then
				snapToUnit(unit)
				break
			end
		end
	end
	handheld.wasInGame = inGame

	local joy = joystick()
	if not joy then
		return
	end

	for raw in pairs(BUTTON_NAME) do
		local isDown = joy:isDown(raw)
		if isDown and not handheld.prev[raw] then
			press(raw)
		end
		handheld.prev[raw] = isDown
	end

	if handheld.overlay then
		return
	end

	-- Stick izquierdo: cursor analogico con zona muerta.
	if joy:getAxisCount() >= 2 then
		local ax, ay = joy:getAxis(1), joy:getAxis(2)
		if math.abs(ax) < DEADZONE then ax = 0 end
		if math.abs(ay) < DEADZONE then ay = 0 end
		if ax ~= 0 or ay ~= 0 then
			handheld.cursorX = handheld.cursorX + ax * CURSOR_SPEED * dt
			handheld.cursorY = handheld.cursorY + ay * CURSOR_SPEED * dt
			clampCursor()
		end
	end

	-- Cruceta: paso de una casilla, con repeticion al mantener.
	local hat = joy:getHatCount() > 0 and joy:getHat(1) or "c"
	if hat ~= handheld.hatPrev then
		handheld.hatPrev = hat
		handheld.hatTimer = DPAD_DELAY
		if hat ~= "c" then
			hatStep(hat)
		end
	elseif hat ~= "c" then
		handheld.hatTimer = handheld.hatTimer - dt
		if handheld.hatTimer <= 0 then
			handheld.hatTimer = DPAD_REPEAT
			hatStep(hat)
		end
	end
end

local HELP_LINES = {
	"ULTRABUGS - HELP",
	"",
	"Stick / D-pad: cursor",
	"A: select / move / attack",
	"B: deselect / back",
	"X: cycle move-shoot-melee",
	"Y: end turn",
	"L1 / R1: prev / next marine",
	"Start: pause    Select: help",
	"Select+Start: exit",
	"",
	"Each marine can move once and",
	"shoot or melee once per turn.",
	"Defeat the queen at level 7!",
	"",
	"< A / B / Start: close >",
}

--- Cursor y overlays, en coordenadas de juego (dentro de la escala).
function handheld.draw()
	if handheld.overlay then
		util.drawRectangle("fill", 0, 0, conf.SCREEN_WIDTH,
			conf.SCREEN_HEIGHT, conf.BLACK, 0.92)
		local cx = conf.SCREEN_WIDTH / 2
		if handheld.overlay == "pause" then
			util.drawText("PAUSED", engine.bold, conf.WHITE, cx, 70,
				util.ALING.CENTER)
			util.drawText("< A / B / Start: resume >",
				engine.bold, conf.GREY, cx, 95, util.ALING.CENTER)
			util.drawText("Select: help", engine.regular, conf.GREY,
				cx, 115, util.ALING.CENTER)
		else
			local y = 18
			for _, line in ipairs(HELP_LINES) do
				local font = engine.regular
				local color = conf.WHITE
				if line:find("ULTRABUGS") then
					font = engine.bold
					color = conf.YELLOW
				end
				util.drawText(line, font, color, cx, y,
					util.ALING.CENTER)
				y = y + 9
			end
		end
		return
	end

	if not handheld.inGame() then
		return
	end
	-- Cursor: esquinas + punto central, visible sobre cualquier casilla.
	local x, y = math.floor(handheld.cursorX), math.floor(handheld.cursorY)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setLineWidth(1)
	local r, l = 7, 4 -- radio y largo de cada esquina
	love.graphics.line(x - r, y - r + l, x - r, y - r, x - r + l, y - r)
	love.graphics.line(x + r - l, y - r, x + r, y - r, x + r, y - r + l)
	love.graphics.line(x + r, y + r - l, x + r, y + r, x + r - l, y + r)
	love.graphics.line(x - r + l, y + r, x - r, y + r, x - r, y + r - l)
	love.graphics.rectangle("fill", x, y, 1, 1)
end

return handheld
