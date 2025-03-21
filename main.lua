--[[
    4X Filter

    Author: Mimilian Long
    mel11691@gmail.com

    A prototype for a love2d game made for my final project for cs50 2024.

]]

require 'src/Dependencies'

function love.load()
    love.window.setTitle('4x Filter')
    WindowWidth = 1280
    WindowHeight = 720
    love.window.setMode(WindowWidth, WindowHeight, {resizable=true})

    -- Seed random number generator
    math.randomseed(os.time())
    
    gStateMachine = StateMachine {
        ['start'] = function() return StartState() end,
        ['play'] = function() return PlayState() end
    }
    gStateMachine:change('start')
end

function love.resize(w, h)
    WindowWidth = w
    WindowHeight = h
    gStateMachine:resize(w, h)
end

function love.update(dt)
    gStateMachine:update(dt)

    love.keyboard.keysPressed = {}
end

-- Forward input to the active state
function love.mousepressed(x, y, button)
    gStateMachine:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
    gStateMachine:mousereleased(x, y, button)
end

function love.textinput(t)
    gStateMachine:textinput(t)
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end

    gStateMachine:keypressed(key)
end

function love.wheelmoved(x, y)
    gStateMachine:wheelmoved(x, y)
end

function love.draw()
    gStateMachine:render()
    displayFPS()
end

function displayFPS()
    love.graphics.setColor(0, 0, 0, 1) -- set color to green
    love.graphics.print("FPS: " .. tostring(love.timer.getFPS()), 10, 10)
end