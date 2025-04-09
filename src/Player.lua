Player = Class{}

function Player:init(x, y, size, playState)
    self.x = x
    self.y = y
    self.size = size
    self.dx = PLAYER_SPEED
    self.dy = PLAYER_SPEED

    self.selected = false
    self.selectable = true

    self.historyIndex = 1
    self.lastHistoryTime = love.timer.getTime()
    self.history = {}
    self.preCalced = false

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
    --print("Start: ".. tostring(self.playState.timeline.start), "Path: " .. tostring(self.path), "PreCalced: " .. tostring(self.preCalced))
    if self.playState.timeline.start and self.path and self.preCalced then
        if self.history and #self.history > 0 then
            -- Calculate the time elapsed since the last history update
            local elapsedTime = love.timer.getTime() - self.lastHistoryTime
            -- Calculate how many history intervals have passed
            local intervalsPassed = math.floor(elapsedTime / HISTORY_INTERVAL)
            
            -- Update the player's position based on the history
            self.historyIndex = math.min(intervalsPassed + 1, #self.history)
            --print("History Index:", self.historyIndex, "History size:", #self.history)
            self.x = self.history[self.historyIndex][1]
            self.y = self.history[self.historyIndex][2]
            if self.historyIndex >= #self.history then
                print("End of history reached")
                self.playState.timeline.start = false
                self.preCalced = false
            end
        end

    --Update the player position based on the slider value
    elseif not self.playState.timeline.start then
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
            --print("Index:", index, "History size:", #self.history)
            --print("X: " .. self.history[index][1], "Y: " .. self.history[index][2])
            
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

function Player:preCalcHistory()
    -- Pre-calculate the history for the player
    self.history = {}
    local currentTime = love.timer.getTime()
    self.lastHistoryTime = currentTime
    self.historyIndex = 1

    local playerX = self.x
    local playerY = self.y

    local yangSpeedMult = 1
    local yinSpeedMult = 1

    local endNodeX = self.path.line[2].x
    local endNodeY = self.path.line[2].y

    local index = 2
    local timer = 0



    while timer < TIMER_LENGTH do
        currentTime = love.timer.getTime()

        local tile = self.playState.map.tiles[math.floor(playerY / TILE_SIZE)][math.floor(playerX / TILE_SIZE)]
        for _, rule in ipairs(Rules.YangRanges) do
            if tile and tile.yang >= rule.min and tile.yang <= rule.max then
                yangSpeedMult = rule.speed
            end
        end
        for _, rule in ipairs(Rules.YinRanges) do
            if tile and tile.yin >= rule.min and tile.yin <= rule.max then
                yinSpeedMult = rule.speed
            else
                yinSpeedMult = 1
            end
        end

        local dirX = endNodeX - playerX
        local dirY = endNodeY - playerY

        local distance = math.sqrt(dirX * dirX + dirY * dirY)

        while (currentTime - self.lastHistoryTime) >= HISTORY_INTERVAL do 
            if distance > 2.5 then
                -- Normalize the direction vector
                dirX = dirX / distance
                dirY = dirY / distance
    
                -- Move towards the next node based on speed multipliers
                playerX = playerX + (dirX * self.dx * HISTORY_INTERVAL * yangSpeedMult * yinSpeedMult)
                playerY = playerY + (dirY * self.dy * HISTORY_INTERVAL * yangSpeedMult * yinSpeedMult)
            else
                -- If close enough to the node, snap to it and remove it from the path
                playerX = endNodeX
                playerY = endNodeY
                index = index + 1
            end

            -- Record the player's position in history at regular intervals
            table.insert(self.history, {playerX, playerY})
            --print(#self.history, "X :" .. self.history[#self.history][1], "Y :" .. self.history[#self.history][2])
            self.lastHistoryTime = self.lastHistoryTime + HISTORY_INTERVAL
            timer = timer + HISTORY_INTERVAL

            if index <= #self.path.line then
                endNodeX = self.path.line[index].x
                endNodeY = self.path.line[index].y
            else
                break -- Exit the loop if there are no more nodes in the path
            end
        end
        --self.preCalced = true
    end
end