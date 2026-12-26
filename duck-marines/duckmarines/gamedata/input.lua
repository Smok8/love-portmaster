--- Input base class
Input = {}
Input.__index = Input

Input.TYPE_NONE 	= 0
Input.TYPE_KEYBOARD = 1
Input.TYPE_MOUSE 	= 2
Input.TYPE_JOYSTICK = 3
Input.TYPE_BOT		= 4

function Input.create()
	local self = setmetatable({}, Input)

	self.action = nil
	self.clicked = false

	return self
end

function Input:getAction()
	return self.action
end

function Input:wasClicked()
	return self.clicked
end

function Input:wasMenuPressed()
	return self.menuPressed
end

function Input:isDown()
	return false
end

function Input:clear()
	self.action = nil
	self.clicked = false
	self.menuPressed = false
end

function Input:keypressed(k) end
function Input:mousepressed(x, y, button) end
function Input:mousereleased(x, y, button) end
function Input:joystickpressed(joystick, button) end

--- NullInput (does nothing)
NullInput = {}
NullInput.__index = NullInput
setmetatable(NullInput, Input)

function NullInput.create()
	local self = setmetatable(Input.create(), NullInput)
	return self
end

function NullInput:getMovement(dt)
	return 0, 0, false
end

function NullInput:getType() return Input.TYPE_NONE end

--- Keyboard input
KeyboardInput = {}
KeyboardInput.__index = KeyboardInput
setmetatable(KeyboardInput, Input)

KeyboardInput.SPEED = 300

function KeyboardInput.create(lock)
	local self = setmetatable(Input.create(), KeyboardInput)

	self.type = Input.TYPE_KEYBOARD
	self.lock = lock or false

	return self
end

function KeyboardInput:getMovement(dt)
	local dx = 0
	local dy = 0

	if not love.keyboard.isDown("space") or self.lock == false then
		if love.keyboard.isDown("left") then
			dx = dx - self.SPEED * dt end
		if love.keyboard.isDown("right") then
			dx = dx + self.SPEED * dt end
		if love.keyboard.isDown("up") then
			dy = dy - self.SPEED * dt end
		if love.keyboard.isDown("down") then
			dy = dy + self.SPEED * dt end
	end

	return dx, dy, false
end

function KeyboardInput:keypressed(k)
	if k == "space" or k == "return" then
		self.clicked = true
		--sendData("Player " .. playerId .. ": pressed space")
	elseif love.keyboard.isDown("space") then
		if k == "up" then
			self.action = 0
		elseif k == "right" then
			self.action = 1
		elseif k == "down" then
			self.action = 2
		elseif k == "left" then
			self.action = 3
		end
	end
end

function KeyboardInput:isDown()
	return love.keyboard.isDown("space")
end

function KeyboardInput:getType() return Input.TYPE_KEYBOARD end

--- Mouse input
MouseInput = {}
MouseInput.__index = MouseInput
setmetatable(MouseInput, Input)

function MouseInput.create(lock)
	local self = setmetatable(Input.create(), MouseInput)

	self.down = false
	self.wait = 0 -- Workaround for stupid bug
	if lock ~= nil then
		self.lock = lock
	else
		self.lock = true
	end

	love.mouse.setPosition(WIDTH/2, HEIGHT/2)

	return self
end

function MouseInput:getMovement(dt)
	if self.lock == false or (self.down == false and self.wait == 0) then
		local mx, my = love.mouse.getPosition()
		love.mouse.setPosition(WIDTH/2, HEIGHT/2)
		return mx-WIDTH/2, my-HEIGHT/2, false
	else
		self.wait = 0
		return 0, 0, false
	end
end

function MouseInput:mousepressed(x, y, button)
	if button == 1 then
		self.down = true
		self.clicked = true
		self.clickx = x
		self.clicky = y
	end
end

function MouseInput:mousereleased(x, y, button)
	if button == 1 then
		if self.down == true then
			local dx = x - self.clickx
			local dy = y - self.clicky
			if dx^2 + dy^2 > 16 then
				self.action = vecToDir(dx, dy)
			end
			self.down = false
			self.wait = 1
			love.mouse.setPosition(WIDTH/2, HEIGHT/2)
		end
	end
end

function MouseInput:isDown()
	return love.mouse.isDown(1)
end

function MouseInput:getType() return Input.TYPE_MOUSE end

--- Joystick Input
JoystickInput = {}
JoystickInput.__index = JoystickInput
setmetatable(JoystickInput, Input)

JoystickInput.SPEED = 300
JoystickInput.DEADZONE = 0.25

function JoystickInput.create(joystick, lock)
	local self = setmetatable(Input.create(), JoystickInput)

	self.joystick = joystick

	self.leftXAxis = 1
	self.leftYAxis = 2
	self.rightXAxis = 3
	self.rightYAxis = 4
	self.buttonup = 7    -- X fisico (norte)
	self.buttonright = 4 -- A fisico (este)
	self.buttondown = 5  -- B fisico (sur)
	self.buttonleft = 6  -- Y fisico (oeste)
	self.buttonstart = 11

	self.down = false
	self.lock = lock or false

	return self
end

function JoystickInput:getMovement(dt)

	local dx = 0
	local dy = 0

	local leftx = self.joystick:getAxis(self.leftXAxis)
	local lefty = self.joystick:getAxis(self.leftYAxis)
	-- Cruceta (hat) mueve el cursor como el stick izquierdo.
	local hx, hy = 0, 0
	if self.joystick:getHatCount() >= 1 then
		local h = self.joystick:getHat(1)
		if h:find("l") then hx = -1 elseif h:find("r") then hx = 1 end
		if h:find("u") then hy = -1 elseif h:find("d") then hy = 1 end
	end
	if (hx ~= 0 or hy ~= 0) and (not self:isDown() or not self.lock) then
		dx = hx * self.SPEED * dt
		dy = hy * self.SPEED * dt
		return dx, dy, false
	end

	if leftx and lefty and not self:inDeadZone(leftx, lefty) then
		if not self:isDown() or not self.lock then
			dx = leftx * self.SPEED * dt
			dy = lefty * self.SPEED * dt
		end
	end

	return dx, dy, false

	
end

function JoystickInput:joystickpressed(joystick, button)
	if joystick:getID() == self.joystick:getID() then
		if button == self.buttonright then
			self.clicked = true
		end
		print("[handheld] button " .. tostring(button))
		if button == self.buttonstart then
			self.menuPressed = true
		end
		if button == self.buttonup then
			self.action = 0
		elseif button == self.buttonright then
			self.action = 1
		elseif button == self.buttondown then
			self.action = 2
		elseif button == self.buttonleft then
			self.action = 3
		end
	end
end

function JoystickInput:isDown()
	return self.joystick:isDown(self.buttonup, self.buttonright, self.buttondown, self.buttonleft)
end

function JoystickInput:inDeadZone(axis1, axis2)
	return math.abs(axis1)^2 + math.abs(axis2)^2 < JoystickInput.DEADZONE^2
end

function JoystickInput:getType() return Input.TYPE_JOYSTICK end
