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
    
    gStateMachine = StateMachine {
        ['start'] = function() return StartState() end,
        ['play'] = function() return PlayState() end
    }
    gStateMachine:change('start')

    love.keyboard.keysPressed = {}
end

function love.resize(w, h)
    WindowWidth = w
    WindowHeight = h
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end

    love.keyboard.keysPressed[key] = true
end

function love.keyboard.wasPressed(key)
    return love.keyboard.keysPressed[key]
end

function love.update(dt)
    --Global for mouse position
    MouseX, MouseY = love.mouse.getPosition()

    gStateMachine:update(dt)

    love.keyboard.keysPressed = {}
end

function love.draw()
    gStateMachine:render()
    --local x, y = love.mouse.getPosition()
end