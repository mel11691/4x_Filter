StartState = Class{__includes = BaseState}

function StartState:init()
    self.button = Button(WindowWidth / 2 - 100, WindowHeight / 2 + 50, 200, 50, 'Play', function()
        gStateMachine:change('play', {
            level = 1,
        })
    end)

    self.instructions = Button(WindowWidth / 2 - 100, WindowHeight / 2 + 120, 200, 50, 'Instructions', function()
        self.closeButton = Button(WindowWidth - 80, 60, 20, 20, 'X', function()
            self.closeButton = nil
            self.viewInstructions = false
        end)
        self.viewInstructions = true
    end)
    self.viewInstructions = false
end

function StartState:update(dt)
    local mouseX, mouseY = love.mouse.getPosition()
    self.button:update(dt, mouseX, mouseY)
    self.instructions:update(dt, mouseX, mouseY)
    if self.closeButton then
        self.closeButton:update(dt, mouseX, mouseY)
    end
end

function StartState:resize(w, h)
    self.button.x = WindowWidth / 2 - 100
    self.button.y = WindowHeight / 2 + 50
    self.instructions.x = WindowWidth / 2 - 100
    self.instructions.y = WindowHeight / 2 + 120
    if self.closeButton then
        self.closeButton.x = WindowWidth - 80
        self.closeButton.y = 60
    end
end

function StartState:mousepressed(x, y, button)
    if not self.viewInstructions then
        self.button:mousepressed(x, y, button)
        self.instructions:mousepressed(x, y, button)
    else
        if self.closeButton then
            self.closeButton:mousepressed(x, y, button)
        end
    end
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
    love.graphics.printf('FILTER GARDEN', 0, WindowHeight / 2 - 100, WindowWidth, 'center')
    
    love.graphics.setColor(1, 1, 1, 1)
    self.button:render()
    love.graphics.setColor(1, 1, 1, 1)
    self.instructions:render()
    

    --If you change here, change in PlayState too
    if self.viewInstructions then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle('fill', 40, 40, WindowWidth - 80, WindowHeight - 80)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle('line', 40, 40, WindowWidth - 80, WindowHeight - 80)
        love.graphics.setFont(gFonts['medium'])
        love.graphics.printf(
            [[
            If on Mac, go fullscreen with bottom right button, not the Go Fullscreen button.

            Click the PLAYER and then the map to set out a PATH. Click the PLAYER again to reset the PATH.
            
            
            Click on the WAYPOINT on the PATH to add another WAYPOINT. While the WAYPOINT is selected, hit delete to delete it.


            Hit START to start the simulation. The PLAYER will follow the PATH you set out.


            Move the camera with WASD.


            Activate the SCROLLS by having the PLAYER touch them. The SCROLLS will give you knowledge.


            Use your knowledge to filter the world, by YANG, and by YIN.


            Reach your ENLIGHTMENT by going to the top right.

            
            Avoid the little RED men!
            ]],
            0, 200, WindowWidth, 'left')
    end

    if self.closeButton then
        love.graphics.setColor(1, 0, 0, 1)
        self.closeButton:render()
    end
end
