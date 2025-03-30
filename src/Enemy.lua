Enemy = Class()

function Enemy:init(x, y, size, playState)
    self.x = x
    self.y = y
    self.size = size
    self.dx = PLAYER_SPEED
    self.dy = PLAYER_SPEED

    self.playState = playState
    self.map = playState.map
    self.player = playState.player

    self.timer = 0
    self.pathfindingCooldown = 0
    self.lastHistoryTime = love.timer.getTime()
    self.history = {}
    self.path = {}

end

function Enemy:update(dt)
    local playerDistance = math.sqrt((self.x - self.player.x) ^ 2 + (self.y - self.player.y) ^ 2)
    if self.playState.timeline.start and playerDistance <= 720 then

        self.pathfindingCooldown = self.pathfindingCooldown - dt
        if self.pathfindingCooldown <= 0 then
            self.path = AStar:findPath(self.x, self.y, self.player.x, self.player.y, self.map)
            self.pathfindingCooldown = TIMER_LENGTH
        end

        -- aditional path find right at end
        --if self.timer >= TIMER_LENGTH * .8 then
            --self.path = AStar:findPath(self.x, self.y, self.player.x, self.player.y, self.map)
        --end

        if #self.path > 0 then 
            local nextNode = self.path[1] -- Get the next node in the path

            -- Calculate direction to the next node
            local dirX = (nextNode.x * TILE_SIZE) - self.x
            local dirY = (nextNode.y * TILE_SIZE) - self.y

            local distance = math.sqrt(dirX * dirX + dirY * dirY)

            -- Move towards the next node if within range
            if distance < 1 then
                self.x = nextNode.x * TILE_SIZE
                self.y = nextNode.y * TILE_SIZE
                table.remove(self.path, 1) -- Remove the reached node from the path
            else
                local yangSpeedMult = 1
                local yinSpeedMult = 1

                local tile = self.map.tiles[math.floor(self.y / TILE_SIZE)][math.floor(self.x / TILE_SIZE)]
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

                -- Normalize direction and move towards the next node
                dirX = (dirX / distance) 
                dirY = (dirY / distance) 

                self.x = self.x + dirX * self.dx * dt * yangSpeedMult * yinSpeedMult
                self.y = self.y + dirY * self.dy * dt * yangSpeedMult * yinSpeedMult
            end
        end
        self.timer = self.timer + dt
        if self.timer > TIMER_LENGTH then
            self.timer = 0
        end

        local currentTime = love.timer.getTime()
        while (currentTime - self.lastHistoryTime) >= HISTORY_INTERVAL do
            table.insert(self.history, {self.x, self.y})
            self.lastHistoryTime = self.lastHistoryTime + HISTORY_INTERVAL
        end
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

function Enemy:render()
    love.graphics.setColor(1, 0, 0) -- Red color for the enemy
    love.graphics.circle("fill", self.x, self.y, self.size) -- Draw the enemy as a filled circle
end