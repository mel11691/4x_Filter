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
    self.lastHistoryTime = love.timer.getTime()
    self.history = {}
    self.path = {}
    self.playerDistance = math.sqrt((self.x - self.player.x) ^ 2 + (self.y - self.player.y) ^ 2)
    self.preCalced = false
    self.historyIndex = 1

end

function Enemy:update(dt)
    self.playerDistance = math.sqrt((self.x - self.player.x) ^ 2 + (self.y - self.player.y) ^ 2)
    if self.playState.timeline.start and self.preCalced then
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
                --print("End of history reached")
                self.playState.timeline.start = false
                self.preCalced = false
            end
        end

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
            
            self.x = self.history[index][1]
            self.y = self.history[index][2]
        end
    end
end

function Enemy:render()
    love.graphics.setColor(1, 0, 0) -- Red color for the enemy
    love.graphics.circle("fill", self.x, self.y, self.size) -- Draw the enemy as a filled circle
end

function Enemy:preCalcHistory()
    self.history = {}
    local timer = 0

    local lastX = self.x
    local lastY = self.y

    local yangSpeedMult = 1
    local yinSpeedMult = 1
    local pathIndex = 1

    local pathSegment = AStar:findPath(self.x, self.y, self.player.x, self.player.y, self.map)
    print("lastX: " .. lastX / TILE_SIZE .. " lastY: " .. lastY / TILE_SIZE)
    print("Player X: " .. self.player.x / TILE_SIZE .. " Player Y: " .. self.player.y / TILE_SIZE)
    print("Path Segment Length: " .. #pathSegment)
    for i, segment in ipairs(pathSegment) do
        print("Path Segment[" .. i .. "] X: " .. segment.x .. " Y: " .. segment.y)
    end


    local currentTime = love.timer.getTime()
    self.lastHistoryTime = currentTime
    
    if pathSegment then
        if (#self.history > 0 and (self.player.history[#self.history].x == lastX and self.player.history[#self.history].y == lastY)) or #self.history >= #self.player.history then
            -- end pathfinding
            self.preCalced = true
        else
            while timer < TIMER_LENGTH do

                local currentTileX = pathSegment[1].x
                local currentTileY = pathSegment[1].y
                local tile = self.map.tiles[math.floor(currentTileY)][math.floor(currentTileX)]
                
                -- Get speed multipliers from current tile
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

                -- Calculate direction to next node
                local dirX = tile.x - lastX
                local dirY = tile.y - lastY
                local distance = math.sqrt(dirX * dirX + dirY * dirY)

                if distance > 2.5 then
                    -- Normalize the direction vector
                    dirX = dirX / distance
                    dirY = dirY / distance

                    -- Move towards the next node based on speed multipliers
                    lastX = lastX + (dirX * PLAYER_SPEED * HISTORY_INTERVAL * yangSpeedMult * yinSpeedMult)
                    lastY = lastY + (dirY * PLAYER_SPEED * HISTORY_INTERVAL * yangSpeedMult * yinSpeedMult)
                else
                    -- If close enough to the node, snap to it
                    lastX = tile.x
                    lastY = tile.y
                    table.remove(pathSegment, 1)
                end

                -- Record position and increment timer
                table.insert(self.history, {lastX, lastY})
                timer = timer + HISTORY_INTERVAL
                if  #pathSegment == 0 then
                    if #self.history <= #self.player.history then
                        --print("History Index:" .. #self.history)
                        local playerX = self.player.history[#self.history][1]
                        local playerY = self.player.history[#self.history][2]
                        --print("Player X: " .. playerX .. " Player Y: " .. playerY)
                        --print("lastX: " .. lastX .. " lastY: " .. lastY)
                        
                        pathSegment = AStar:findPath(lastX, lastY, playerX, playerY, self.map)
                        print("lastX: " .. lastX / TILE_SIZE .. " lastY: " .. lastY / TILE_SIZE)
                        print("Player X: " .. playerX / TILE_SIZE .. " Player Y: " .. playerY / TILE_SIZE)
                        print("Path Segment Length: " .. #pathSegment)
                        for i, segment in ipairs(pathSegment) do
                            print("Path Segment[" .. i .. "] X: " .. segment.x .. " Y: " .. segment.y)
                        end
                        pathIndex = pathIndex + 1
                        --print("Path Index: " .. pathIndex)
                    else
                        print("End of path segment")
                        self.preCalced = true
                        break
                    end
                end
            end
        end
    end
end