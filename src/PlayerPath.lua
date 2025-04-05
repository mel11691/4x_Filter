PlayerPath = Class{}

function PlayerPath:init(line)
    self.line = {}
    self.line[1] = {x = line[1], y = line[2]}
    self.line[2] = {x = line[3], y = line[4]}

    self.endnode = #self.line
    self.selected = false
    self.buttonActive = false -- Add a flag to control button activation

    self.waypoint = Button(self.line[2].x, self.line[2].y, 10, 10, '', function() 
        if self.selected then
            self.selected = false
        else
            self.selected = true
        end
    end)

    -- Enable the button after a delay (e.g., 1 second)
    self.enableButtonTimer = 1 -- Delay in seconds
end

function PlayerPath:update(dt, mouseX, mouseY)
    -- Handle button activation delay
    if not self.buttonActive and self.enableButtonTimer > 0 then
        self.enableButtonTimer = self.enableButtonTimer - dt
        if self.enableButtonTimer <= 0 then
            self.buttonActive = true
        end
    end

    self.endNode = #self.line

    -- Update the button only if it is active
    if self.buttonActive then
        self.waypoint.x = self.line[self.endNode].x
        self.waypoint.y = self.line[self.endNode].y
        self.waypoint:update(dt, mouseX, mouseY)
    end

    print("Path selected: ", self.selected)
end

function PlayerPath:keypressed(key)
    if self.selected and self.endNode > 2 then
        if key == 'delete' or key == 'backspace' then
            table.remove(self.line, self.endNode)
            self.selected = false
        end
    end
end

function PlayerPath:mousepressed(x, y, button)
    -- Only process mouse presses if the button is active
    if self.buttonActive then
        -- If you change waypoint size, change this
        if button == 1 and self.selected and 
           (x < self.line[self.endNode].x or x > self.line[self.endNode].x + 10 or 
            y < self.line[self.endNode].y or y > self.line[self.endNode].y + 10) then
            self.line[self.endNode + 1] = {x = x, y = y}
            self.selected = false
            return true
        end

        self.waypoint:mousepressed(x, y, button)
    end
    return false
end

function PlayerPath:render()
    love.graphics.setColor(0, 0, 0, 1)
    for i = 1, #self.line - 1 do
        love.graphics.line(self.line[i].x, self.line[i].y, self.line[i + 1].x, self.line[i + 1].y)
    end
    self.waypoint:render()

end