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
                print("End of history reached")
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
    self.lastHistoryTime = love.timer.getTime()
    local currentTime = love.timer.getTime()
    local timer = 0

    local lastX = self.x
    local lastY = self.y

    local yangSpeedMult = 1
    local yinSpeedMult = 1
    local pathIndex = 1

    local pathSegment = AStar:findPath(self.x, self.y, self.player.x, self.player.y, self.map)
    if pathSegment then
        if (#self.history > 0 and (self.player.history[#self.history].x == lastX and self.player.history[#self.history].y == lastY)) or #self.history >= #self.player.history then
            -- end pathfinding
            self.preCalced = true
        else
            --print("timer: " .. timer)
            while timer < TIMER_LENGTH do
                print("lastX: " .. lastX .. " lastY: " .. lastY)
                currentTime = love.timer.getTime()
                for _, tileNode in ipairs(pathSegment) do
                    local tile = self.map.tiles[math.floor(tileNode.y)][math.floor(tileNode.x)]
                    local dirX = tile.x - lastX
                    local dirY = tile.y - lastY
                    print("DirX: " .. dirX .. " DirY: " .. dirY)

                    local distance = math.sqrt(dirX * dirX + dirY * dirY)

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

                    while (currentTime - self.lastHistoryTime) >= HISTORY_INTERVAL do
                        if distance > 1 then
                            print("Distance: " .. distance)
                            -- Normalize direction and move towards the next node
                            dirX = (dirX / distance)
                            dirY = (dirY / distance)

                            lastX = lastX + dirX * PLAYER_SPEED * HISTORY_INTERVAL * yangSpeedMult * yinSpeedMult
                            lastY = lastY + dirY * PLAYER_SPEED * HISTORY_INTERVAL * yangSpeedMult * yinSpeedMult
                        else
                            print("Distance: " .. distance .. " lastX: " .. lastX .. " lastY: " .. lastY)
                            lastX = tile.x
                            lastY = tile.y
                        end

                        table.insert(self.history, {lastX, lastY})
                        self.lastHistoryTime = self.lastHistoryTime + HISTORY_INTERVAL
                        timer = timer + HISTORY_INTERVAL
                    end
                end
                if #self.history <= #self.player.history then
                    print("History Index:" .. #self.history)
                    local playerX = self.player.history[#self.history][1]
                    local playerY = self.player.history[#self.history][2]
                    print("Player X: " .. playerX .. " Player Y: " .. playerY)
                    print("lastX: " .. lastX .. " lastY: " .. lastY)
                    pathSegment = AStar:findPath(lastX, lastY, playerX, playerY, self.map)
                    pathIndex = pathIndex + 1
                    print("Path Index: " .. pathIndex)
                end

                if not pathSegment then
                    print("Break")
                    break -- Exit the loop if no path is found
                end
            end
        end
    end
end