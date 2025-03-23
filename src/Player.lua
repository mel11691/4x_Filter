Player = Class{}

function Player:init(x, y, size)
    self.x = x
    self.y = y
    self.size = size
    self.dx = PLAYER_SPEED
    self.dy = PLAYER_SPEED
    self.selected = false
    self.start = false
    self.timer = 0
end

function Player:update(dt)
    if self.start then
        self.history = {}
        if not self.line or not self.line[3] or not self.line[4] then
            self.start = false
            return
        end

        local FinalX = self.line[3]
        local FinalY = self.line[4]

        local dirX = FinalX - self.x
        local dirY = FinalY - self.y

        local distance = math.sqrt(dirX * dirX + dirY * dirY)

        if distance > 0 then
            dirX = dirX / distance
            dirY = dirY / distance

            self.x = self.x + dirX * self.dx * dt
            self.y = self.y + dirY * self.dy * dt
            self.timer = self.timer + dt
            for i = .2, self.timer, .2 do
                table.insert(self.history, {self.x, self.y})
            end
        end

        if self.timer > 1.5 then
            self.start = false
            self.timer = 0
        end
        if distance < 1 then
            self.start = false
            self.timer = 0
        end
    end
end

function Player:mousepressed(x, y, button)
    if button == 1 then
        local dx = x - self.x
        local dy = y - self.y
        local distanceSquared = dx * dx + dy * dy
        if distanceSquared <= self.size * self.size then
            self.selected = true
            return true
        elseif self.selected then
            self.line = {self.x, self.y, x, y}
            self.path = PlayerPath(self.line)
            self.selected = false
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