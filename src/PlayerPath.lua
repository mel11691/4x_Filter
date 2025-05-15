PlayerPath = Class{}


function PlayerPath:init(line)
    self.line = {}
    self.line[1] = {x = line[1], y = line[2]}
    self.line[2] = {x = line[3], y = line[4]}

    self.endNode = #self.line
    self.buttonActive = false

    self.waypoint = Button(math.abs(5 - self.line[2].x), math.abs(5 -self.line[2].y), 15, 15, '', function() 
        if self.waypoint.selected then
            self.waypoint.selected = false
        else
            self.waypoint.selected = true
        end
    end)

    -- Enable the button after a delay
    self.enableButtonTimer = .1
end

function PlayerPath:update(dt, mouseX, mouseY)
    -- Handle button activation delay
    if not self.buttonActive and self.enableButtonTimer > 0 then
        self.enableButtonTimer = self.enableButtonTimer - dt
        if self.enableButtonTimer <= 0 then
            self.buttonActive = true
        end
    end

    

    -- Update the button only if it is active
    if self.buttonActive then
        self.waypoint:update(dt, mouseX, mouseY)
    end

end

function PlayerPath:keypressed(key)
    if self.waypoint.selected then
        if key == 'delete' or key == 'backspace' then
            table.remove(self.line, self.endNode)
            self.endNode = #self.line
            if self.endNode > 1 then
                self.waypoint.x = math.abs(5 - self.line[self.endNode].x)
                self.waypoint.y = math.abs(5 - self.line[self.endNode].y)
                self.waypoint.selected = false
            else
                self.buttonActive = false
                self.waypoint = nil
            end
        end
    end
end

function PlayerPath:mousepressed(x, y, button)
    -- Only process mouse presses if the button is active
    if self.buttonActive then
        if button == 1 and self.waypoint.selected and 
           (x < self.waypoint.x or x > self.waypoint.x + self.waypoint.width or 
            y < self.waypoint.y or y > self.waypoint.y + self.waypoint.height) then
            self.line[self.endNode + 1] = {x = x, y = y}
            self.endNode = #self.line
            self.waypoint.x = math.abs(5 - x)
            self.waypoint.y = math.abs(5 - y)
            self.waypoint.selected = false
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
    
    --light yellow
    love.graphics.setColor(1, 1, 0, 1)
    if self.waypoint then
        self.waypoint:render()
    end

end