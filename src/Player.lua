Player = Class{}

function Player:init(x, y, size)
    self.x = x
    self.y = y
    self.size = size
    self.dx = 0
    self.dy = 0
    self.speed = 100
    self.selected = false
end

function Player:mousepressed(x, y, button)
    if button == 1 then
        local dx = x - self.x
        local dy = y - self.y
        local distanceSquared = dx * dx + dy * dy
        if distanceSquared <= self.size * self.size then
            self.selected = true

            print('Player clicked')
            return true
        elseif self.selected then
            local line = {self.x, self.y, x, y}
            self.path = PlayerPath(line)
            self.selected = false
            print('Player deselected')
            return false
        end
    end
    return false
end

function Player:render()
    -- Draw the face
    love.graphics.setColor(1, 1, 0, 1) -- Yellow color
    love.graphics.circle('fill', self.x, self.y, self.size)
    love.graphics.setColor(0, 0, 0, 1) -- Black color
    love.graphics.circle('line', self.x, self.y, self.size)

    -- Draw the eyes
    love.graphics.setColor(0, 0, 0, 1) -- Black color
    local eyeOffsetX = self.size / 2.5
    local eyeOffsetY = self.size / 3
    local eyeSize = self.size / 8
    love.graphics.circle('fill', self.x - eyeOffsetX, self.y - eyeOffsetY, eyeSize) -- Left eye
    love.graphics.circle('fill', self.x + eyeOffsetX, self.y - eyeOffsetY, eyeSize) -- Right eye

    -- Draw the mouth
    local mouthRadius = self.size / 2
    local mouthYOffset = self.size / 4
    love.graphics.arc('line', self.x, self.y + mouthYOffset, mouthRadius, 0, math.pi) -- Smiling mouth
end