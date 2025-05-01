Goal = Class{}

function Goal:init(x, y, width, height, playstate)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.player = playstate.player
    self.level = playstate.level
end

function Goal:update(dt)
    -- Check for player collision with the goal area
    local closestX = math.max(self.x, math.min(self.player.x, self.x + self.width))
    local closestY = math.max(self.y, math.min(self.player.y, self.y + self.height))

    local dx = self.player.x - closestX
    local dy = self.player.y - closestY

    -- Check if the distance from the player to the rectangle is less than the player's radius
    if (dx * dx + dy * dy) < (self.player.size * self.player.size) then
        gStateMachine:change('play', {
            level = self.level + 1,
        })
    end
end

function Goal:render()
    -- Draw the goal area as a rectangle
    love.graphics.setColor(0, 1, 0, 0.5) -- Semi-transparent green
    love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
    
    -- Optionally draw the outline of the goal area
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("line", self.x, self.y, self.width, self.height)

    love.graphics.setFont(gFonts["medium"])
    love.graphics.printf("Goaaall!!!!!", self.x + 5, self.y + self.height / 2 - gFonts["medium"]:getHeight() / 2, self.width - 10, "center")
end