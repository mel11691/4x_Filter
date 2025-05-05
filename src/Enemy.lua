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
    self.rules = playState.rules
    self.aStar = playState.aStar

    self.timer = 0
    self.lastHistoryTime = love.timer.getTime()
    self.history = {}
    self.path = {}
    self.playerDistance = math.sqrt((self.x - self.player.x) ^ 2 + (self.y - self.player.y) ^ 2)
    self.historyIndex = 1

    --self.willCatch = false
    self.playState = playState

end

function Enemy:update(dt)
    self.playerDistance = math.sqrt((self.x - self.player.x) ^ 2 + (self.y - self.player.y) ^ 2)
    if self.playState.timeline.start and self.playState.timeline.preCalced then
        if self.history and #self.history > 0 then
            -- Calculate the time elapsed since the last history update
            local elapsedTime = love.timer.getTime() - self.lastHistoryTime
            -- Calculate how many history intervals have passed
            local intervalsPassed = math.floor(elapsedTime / HISTORY_INTERVAL)
            
            -- Update the player's position based on the history
            self.historyIndex = math.min(intervalsPassed + 1, #self.history)
            self.x = self.history[self.historyIndex][1]
            self.y = self.history[self.historyIndex][2]
            
            --Alternate Precalced history catching logic
            --if self.historyIndex >= #self.history and self.willCatch then
                --self.caught = true
                --self.playState.timeline.start = false
            --end

            --Realtime collision detection
            if self.playerDistance + 2 <= self.size + self.player.size then
                self.playState.playerCaught = true
                self.playState.timeline.start = false
            end
        end


    -- Update Enemy based on timeline slider
    elseif not self.playState.timeline.start then
        if self.history and #self.history > 0 then
            -- Calc how much of the timer length has been used, more important for player code, but still useful
            local usedTime = #self.history * HISTORY_INTERVAL
            local maxSliderValue = (usedTime / TIMER_LENGTH) * 100
        
            local sliderValue = math.min(self.playState.timeline.slider.value1, maxSliderValue)
            
            local timeAtSlider = (sliderValue / 100) * TIMER_LENGTH
        
            -- Calc history based off time on slider
            local index = math.floor(timeAtSlider / HISTORY_INTERVAL) + 1
            index = math.min(index, #self.history)
            
            self.x = self.history[index][1]
            self.y = self.history[index][2]
        end
    end
end

function Enemy:render()
    love.graphics.setColor(1, 0, 0)
    love.graphics.circle("fill", self.x, self.y, self.size)
end

--Modfied Player:preCalc and used CoPilot extensively, but needed major tinkering to even get working at all.
function Enemy:preCalcHistory()
    self.history = {}
    local timer = 0

    local lastX = self.x
    local lastY = self.y

    local yangSpeedMult = 1
    local yinSpeedMult = 1

    -- returns partial path
    local pathSegment = self.aStar:findPath(self.x, self.y, self.player.x, self.player.y, self.map, true)



    local currentTime = love.timer.getTime()
    self.lastHistoryTime = currentTime
    
    if pathSegment then    
        while timer < TIMER_LENGTH do
            --needed for precalc catch if used in future
            --local playerDistance = math.sqrt((self.player.history[#self.player.history][1] - lastX) ^ 2 + (self.player.history[#self.player.history][2] - lastY) ^ 2)

            if #self.history >= #self.player.history then
                -- end pathfinding
                timer = TIMER_LENGTH
            --[[
                THIS WHOLE LINE IF NEEDED, WILL NEED SOME WORK

                elseif playerDistance <= TILE_SIZE * 2 then
                -- If close enough to the player, snap to player's position
                lastX = self.player.history[#self.history][1]
                lastY = self.player.history[#self.history][2]
                table.insert(self.history, {lastX, lastY})
                self.willCatch = true
                print("Enemy will catch the player!")
                timer = TIMER_LENGTH 
                ]]
            else

                -- default to noraml speed
                yangSpeedMult = 1
                yinSpeedMult = 1

                local currentTileX = pathSegment[1].x
                local currentTileY = pathSegment[1].y
                local tile = self.map.tiles[math.floor(currentTileY)][math.floor(currentTileX)]
                
                -- Get speed multipliers from current tile
                for _, rule in ipairs(self.rules.YangRanges) do
                    if tile and tile.yang >= rule.min and tile.yang <= rule.max then
                        yangSpeedMult = rule.speed
                        break
                    end
                end
        
                for _, rule in ipairs(self.rules.YinRanges) do
                    if tile and tile.yin >= rule.min and tile.yin <= rule.max then
                        yinSpeedMult = rule.speed
                        break
                    end
                end

                -- Calculate direction to next node
                local dirX = tile.x - lastX
                local dirY = tile.y - lastY
                local distance = math.sqrt(dirX * dirX + dirY * dirY)

                if distance >= 2 then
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

                -- Recalcs path at the end of every pathSegement
                if  #pathSegment == 0 then
                    if #self.history <= #self.player.history then
                        local playerX = self.player.history[#self.history][1]
                        local playerY = self.player.history[#self.history][2]
                        
                        pathSegment = self.aStar:findPath(lastX, lastY, playerX, playerY, self.map, true)
                    
                    --Calculate remaining path if player doesn't use the whole Timer
                    else
                        local playerX = self.player.history[#self.player.history][1]
                        local playerY = self.player.history[#self.player.history][2]

                        pathSegment = self.aStar:findPath(lastX, lastY, playerX, playerY, self.map, false)
                    end
                end
            end
        end
    end
end