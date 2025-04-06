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
    if self.playState.timeline.start then
        -- stop player movement if line is not defined
        if not self.line or not self.line[3] or not self.line[4] then
            self.playState.timeline.start = false
            return
        end
        self.selectable = false

        -- Calculate direction and move player towards the end point of the line
        local FinalX = self.line[3]
        local FinalY = self.line[4]

        local dirX = FinalX - self.x
        local dirY = FinalY - self.y

        local distance = math.sqrt(dirX * dirX + dirY * dirY)


        -- Speed based off Yang/Yin Values
        local yangSpeedMult = 1
        local yinSpeedMult = 1

        local tile = self.playState.map.tiles[math.floor(self.y / TILE_SIZE)][math.floor(self.x / TILE_SIZE)]
        for _, rule in ipairs(Rules.YangRanges) do
            if tile and tile.yang >= rule.min and tile.yang <= rule.max then
                yangSpeedMult = rule.speed
            end
        end

        for _, rule in ipairs(Rules.YinRanges) do
            if tile and tile.yin >= rule.min and tile.yin <= rule.max then
                yangSpeedMult = rule.speed
            end
        end

        if distance > 2.5 then
            dirX = dirX / distance
            dirY = dirY / distance
        
            self.x = self.x + dirX * self.dx * dt * yangSpeedMult * yinSpeedMult
            self.y = self.y + dirY * self.dy * dt * yangSpeedMult * yinSpeedMult
        end

        self.timer = self.timer + dt

        local currentTime = love.timer.getTime()
        -- lassHistoryTime is reset in timeline
        while (currentTime - self.lastHistoryTime) >= HISTORY_INTERVAL do
            -- Record the player's position in history at regular intervals
            table.insert(self.history, {self.x, self.y})
            self.lastHistoryTime = self.lastHistoryTime + HISTORY_INTERVAL
        end

        -- Check if player reached the end point or if timer exceeded
        if self.timer > TIMER_LENGTH then
            self.playState.timeline.start = false
            self.selectable = true
            self.timer = 0
            print("Player History:" .. #self.history)
            print("Enemy History:")
            for _, enemy in ipairs(self.playState.enemies) do
                print(#enemy.history)
                --for _, pos in ipairs(enemy.history) do
                    --print(string.format("(%d, %d)", pos[1], pos[2]))
                --end
            end
        end

    -- Update Player position based on timeline slider value
    else
        if self.history and #self.history > 0 then
            -- Calculate how much of the timer length has been used based on recorded history
            local usedTime = #self.history * HISTORY_INTERVAL
            -- Maximum slider value (0-100) corresponding to the used time
            local maxSliderValue = (usedTime / TIMER_LENGTH) * 100
        
            -- Clamp the current slider value so it doesn't exceed the used portion of the timer length
            local sliderValue = math.min(self.playState.timeline.slider.value1, maxSliderValue)
            
            -- Convert the slider value back into an absolute time value within TIMER_LENGTH
            local timeAtSlider = (sliderValue / 100) * TIMER_LENGTH
        
            -- Calculate the corresponding index in the history based on the time
            local index = math.floor(timeAtSlider / HISTORY_INTERVAL) + 1
            index = math.min(index, #self.history)
            
            self.x = self.history[index][1]
            self.y = self.history[index][2]
        end
    end
end

function Player:mousepressed(x, y, button)
    if button == 1 and self.selectable then
        local dx = x - self.x
        local dy = y - self.y
        local distanceSquared = dx * dx + dy * dy
        if distanceSquared <= self.size * self.size then
            self.selected = true
            if self.path then
                self.path.selected = false
            end
            -- reset player to end of history if selected
            self.playState.timeline.slider.value1 = 100
            return true
        elseif self.selected then
            self.line = {self.x, self.y, x, y}
            self.path = PlayerPath(self.line)
            self.selected = false
            return true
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