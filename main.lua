--[[
    4X Filter

    Author: Mimilian Long
    mel11691@gmail.com

    A prototype for a love2d game made for my final project for cs50 2024.

]]

function love.conf(t)
    t.console = false
end

if os.getenv("LOCAL_LUA_DEBUGGER_VSCODE") == "1" then
    require("lldebugger").start()
  end

require 'src/utility/Dependencies'

-- FPS limit
local FPS_CAP = 300
local min_dt = 1 / FPS_CAP
local accumulator = 0

function love.load()
    resetLogFile()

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
    local minWidth, minHeight = 600, 600

    if w < minWidth or h < minHeight then
        -- If resized below the minimum, reset to minimum size
        love.window.setMode(math.max(w,minWidth), math.max(h,minHeight), {resizable = true})
    else
        -- Otherwise, allow resizing larger
        WindowWidth = w
        WindowHeight = h
    end

    gStateMachine:resize(WindowWidth, WindowHeight)
    print('Window resized to: ' .. WindowWidth .. 'x' .. WindowHeight)
end


function love.update(dt)

    -- Frame cap
    accumulator = accumulator + dt
    if accumulator < min_dt then
        love.timer.sleep(min_dt - accumulator)
    end
    accumulator = accumulator - min_dt  -- Subtract min_dt, not reset to zero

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

function resetLogFile()
    local file = io.open("debug_log.txt", "w") -- "w" mode overwrites the file
    if file then
        file:write("Debug Log Started\n")
        file:close()
    end
end

function logToFile(text)
    local file = io.open("debug_log.txt", "a") -- "a" mode appends to the file
    if file then
        file:write(text .. "\n")
        file:close()
    end
end
