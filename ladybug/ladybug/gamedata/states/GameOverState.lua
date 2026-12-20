GameOverState = Class{__includes = BaseState}

local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

function GameOverState:init()
    self.name = ''
    self.char = 'A'
    self.index = 1
end

function GameOverState:bump(delta)
    self.index = ((self.index - 1 + delta) % #alphabet) + 1
    self.char = alphabet:sub(self.index, self.index)
end

function GameOverState:textinput(text)
    if #self.name < 3 and text:match("%w") then
        self.name = self.name .. text:sub(1, 1):upper()
    end
end

function GameOverState:update(dt)
    if love.keyboard.keyPressed['up'] then self:bump(1)
    elseif love.keyboard.keyPressed['down'] then self:bump(-1)
    elseif love.keyboard.keyPressed['right'] then
        if #self.name < 3 then self.name = self.name .. self.char end
    elseif love.keyboard.keyPressed['left'] or love.keyboard.keyPressed['backspace'] then
        if #self.name ~= 0 then self.name = string.sub(self.name, 1, #self.name - 1) end
    elseif love.keyboard.keyPressed['return'] then
        if #self.name == 0 then self.name = "BUG" end
        gStateMachine:change('highscore', {
            new = {['score'] = self.score, ['name'] = self.name}
        })
    end
end

function GameOverState:draw()
    local w, h = VIRTUAL_WIDTH, VIRTUAL_HEIGHT
    love.graphics.setFont(largeFont)
    love.graphics.printf({{1, 0, 0}, "New high score!"}, 0, h / 3, w, "center")
    love.graphics.printf({{1, 1, 1}, "Your Score: ", {0, 1, 0}, self.score}, 0, h - h / 4 - 50, w, "center")
    love.graphics.printf({{1, 1, 0}, "D-pad letter, right, Start"}, 0, h - h / 4, w, "center")
    love.graphics.printf(self.name .. self.char, 0, h - (h / 4) + 16, w, "center")
end

function GameOverState:enter(params)
    self.score = params.score
end

function GameOverState:exit()
end
