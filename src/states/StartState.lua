StartState = Class{__includes = BaseState}

function StartState:init()
    self.button = Button(WindowWidth / 2 - 100, WindowHeight / 2 + 50, 200, 50, 'Play', function()
        gStateMachine:change('play', {
            level = 1,
        })
    end)
end

function StartState:update(dt)
    local mouseX, mouseY = love.mouse.getPosition()
    self.button:update(dt, mouseX, mouseY)
end

function StartState:resize(w, h)
    self.button.x = WindowWidth / 2 - 100
    self.button.y = WindowHeight / 2 + 50
end

function StartState:mousepressed(x, y, button)
    self.button:mousepressed(x, y, button)
end

function StartState:keypressed(key)
    if key == 'enter' or key == 'return' then
        gStateMachine:change('play', {
            level = 1,
        })
    end
end

function StartState:render()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(gFonts['large'])
    love.graphics.printf('4X Filter', 0, WindowHeight / 2 - 100, WindowWidth, 'center')
    self.button:render()
end
