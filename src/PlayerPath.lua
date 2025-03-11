PlayerPath = Class{}

function PlayerPath:init(line)
    self.line = line
end

function PlayerPath:update(dt)
end

function PlayerPath:render()
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.line(self.line)
end