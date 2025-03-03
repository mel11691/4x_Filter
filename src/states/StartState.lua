StartState = Class{__includes = BaseState}

function StartState:init()
    self.button = Button(WindowWidth / 2 - 100, WindowHeight / 2 + 50, 200, 50, 'Play', function()
        gStateMachine:change('play')
    end)
end

function StartState:update(dt)
    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    local mouseX, mouseY = love.mouse.getPosition()
    self.button:update(dt, mouseX, mouseY)

    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gStateMachine:change('play')
    end
end

function StartState:render()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(gFonts['large'])
    love.graphics.printf('4X Filter', 0, WindowHeight / 2 - 100, WindowWidth, 'center')
    self.button:render()
end
