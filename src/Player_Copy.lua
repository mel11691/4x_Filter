Player = Class{}

function Player:init(x, y, size, playState)
    self.x = x
    self.y = y
    self.size = size
    self.dx = PLAYER_SPEED
    self.dy = PLAYER_SPEED

    self.selected = false
    self.selectable = true

    self.timer = 0
    self.lastHistoryTime = love.timer.getTime()
    self.history = {}

    self.playState = playState
    self:spawnCheck() -- Check if player is on no move speed

end

function Player:spawnCheck()
    -- Check if player is on no move speed
    local tile = self.playState.map.tiles[math.floor(self.y / TILE_SIZE)][math.floor(self.x / TILE_SIZE)]
    if tile then
        for _, rule in ipairs(Rules.YangRanges) do
            if tile.yang and tile.yang >= rule.min and tile.yang <= rule.max and rule.speed == MovementSpeed.no_speed then
                self.x = self.x - TILE_SIZE
                self.y = self.y - TILE_SIZE
                self:spawnCheck()
            end
        end
        for _, rule in ipairs(Rules.YinRanges) do
            if tile.yin and tile.yin >= rule.min and tile.yin <= rule.max and rule.speed == MovementSpeed.no_speed then
                self.x = self.x - TILE_SIZE
                self.y = self.y - TILE_SIZE
                self:spawnCheck()
            end
        end
    end
end

function Player:update(dt)
    
end

function Player:mousepressed(x, y, button)
    if button == 1 and self.selectable then
        local dx = x - self.x
        local dy = y - self.y
        local distanceSquared = dx * dx + dy * dy
        if distanceSquared <= self.size * self.size then
            self.selected = true
            -- reset player to end of history if selected
            self.playState.timeline.slider.value1 = 100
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