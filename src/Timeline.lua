Timeline = Class()

function Timeline:init(x, y, width, height, playState)
    self.x = x
    self.y = y
    self.width = width
    self.height = height

    self.playState = playState
    self.player = playState.player
    self.enemies = playState.enemies

    self.start = false
    self.preCalced = false

    --for play and pause
    self.isPlaying = false

    self.startButton = Button(x, y - 10, 150, 50, 'Start', function()
        if self.start == false then
            if self.player.path and #self.player.path.line > 1 then
                self.player.lastHistoryTime = love.timer.getTime()
                if #self.player.history > 1 then
                    self.player.x = self.player.history[#self.player.history][1]
                    self.player.y = self.player.history[#self.player.history][2]
                end
                self.start = true
                self.player:preCalcHistory()
                self.playState.turn = self.playState.turn + 1

                for _, enemy in ipairs(self.enemies) do
                    if enemy.playerDistance < PLAYER_RANGE then
                        enemy.lastHistoryTime = love.timer.getTime()
                        enemy.history = {}
                        enemy.timer = 0
                        enemy:preCalcHistory()
                    end
                end
                self.preCalced = true
            end
        end
    end)

    self.playButton = Button(x + 170, y, 20, 20, '>', function()
        if self.slider.value1 >= 100 then
            self.slider.value1 = 0
        end
        self.isPlaying = true
    end)
    self.pauseButton = Button(x + 200, y, 20, 20, 'II', function() 
        self.isPlaying = false
    end)
    self.slider = Slider(x + 235, y, (WindowWidth > 1220) and (width * 0.7) or (WindowWidth - 575), height, 0, 100)

    self.centerButton = Button(self.x + 20, self.y - 150, 65, 50, ':)', function()
        self.playState.camX = math.min(math.max((self.player.x - WindowWidth / 2 + self.player.size), 0), MAP_WIDTH - WindowWidth)
        self.playState.camY = math.min(math.max((self.player.y - WindowHeight / 2 + self.player.size), 0), MAP_HEIGHT - WindowHeight)
    end)

end

function Timeline:update(dt , mouseX, mouseY)
    self.startButton:update(dt, mouseX, mouseY)

    self.slider:update(dt, mouseX, mouseY)
    

    --update slider value based on player timer
    if self.start then
        self.slider.actionable = false
        self.slider.value1 = self.player.historyIndex / #self.player.history * 100

    else
        self.slider.actionable = true
    end


    self.playButton:update(dt, mouseX, mouseY)
    self.pauseButton:update(dt, mouseX, mouseY)

    -- playButton update
    if self.isPlaying and self.slider.value1 < 100 then
        if self.isPlaying and self.slider.value1 < 100 then
            local remainingTime = TIMER_LENGTH * (1 - self.slider.value1 / 100)
            self.slider.value1 = self.slider.value1 + (dt / remainingTime) * (100 - self.slider.value1)
        end
        
    end
    if self.slider.value1 >= 100 then
        self.isPlaying = false
    end

    self.centerButton:update(dt, mouseX, mouseY)

end

function Timeline:resize(w, h)
    self.startButton.x = self.x
    self.startButton.y = self.y - 10
    self.playButton.x = self.x + 170
    self.playButton.y = self.y
    self.pauseButton.x = self.x + 200
    self.pauseButton.y = self.y
    self.slider.x = self.x + 235
    self.slider.y = self.y
    self.slider.width = (WindowWidth > 1220) and (self.width * 0.7) or (WindowWidth - 575)
    self.centerButton.x = self.x + 20
    self.centerButton.y = self.y - 150
end

function Timeline:mousepressed(x, y, button)
    self.startButton:mousepressed(x, y, button)
    self.playButton:mousepressed(x, y, button)
    self.pauseButton:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
    self.centerButton:mousepressed(x, y, button)
end

function Timeline:mousereleased(x, y, button)
    self.slider:mousereleased(x, y, button)
end

function Timeline:keypressed(key)
    self.slider:keypressed(key)
end


function Timeline:render()
    love.graphics.setColor(0, 0, .8, .7)
    self.startButton:render()
    love.graphics.setColor(0, 0, .8, .7)
    self.playButton:render()
    love.graphics.setColor(0, 0, .8, .7)
    self.pauseButton:render()
    self.slider:render()

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", self.x + 20, self.y - 80, 65, 50)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("line", self.x + 20, self.y - 80, 65, 50)
    love.graphics.setColor(.1, .1, 1, 1)
    love.graphics.setFont(gFonts['large'])
    love.graphics.printf(string.format(self.playState.turn), self.x + 20, self.y - 75, 65, 'center')
    love.graphics.setColor(1, 1, 0, 1)
    self.centerButton:render()
end