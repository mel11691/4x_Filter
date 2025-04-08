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

    --for play and pause
    self.isPlaying = false

    self.startButton = Button(x, y - 10, 150, 50, 'Start', function()
        self.player.lastHistoryTime = love.timer.getTime()
        self.start = true
        self.player:preCalcHistory()
        self.player.historyIndex = 1
        self.player.lastHistoryTime = love.timer.getTime()
        self.playState.turn = self.playState.turn + 1

       --  for _, enemy in ipairs(self.enemies) do
          --  enemy.lastHistoryTime = love.timer.getTime()
            --enemy.history = {}
            --enemy.timer = 0
            --print(enemy.path and "Path found!" or "No path found!")
        --end 
    end)

    self.playButton = Button(x + 170, y, 20, 20, '>', function()
        if self.slider.value1 >= 100 then
            self.slider.value1 = 0
        end
        self.isPlaying = true
        --for _, enemy in ipairs(self.enemies) do
            --enemy.start = true
        --end
    end)
    self.pauseButton = Button(x + 200, y, 20, 20, 'II', function() 
        self.isPlaying = false
        --for _, enemy in ipairs(self.enemies) do
            --enemy.start = false
        --end
    end)
    self.slider = Slider(x + 235, y, (WindowWidth > 1220) and (width * 0.7) or (WindowWidth - 575), height, 0, 100)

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
end

function Timeline:mousepressed(x, y, button)
    self.startButton:mousepressed(x, y, button)
    self.playButton:mousepressed(x, y, button)
    self.pauseButton:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
end

function Timeline:mousereleased(x, y, button)
    self.slider:mousereleased(x, y, button)
end

function Timeline:keypressed(key)
    self.slider:keypressed(key)
end


function Timeline:render()
    self.startButton:render()
    self.playButton:render()
    self.pauseButton:render()
    self.slider:render()

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", self.x + 20, self.y - 80, 65, 50)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("line", self.x + 20, self.y - 80, 65, 50)
    love.graphics.setColor(.1, .1, 1, 1)
    love.graphics.setFont(gFonts['large'])
    love.graphics.printf(string.format(self.playState.turn), self.x + 20, self.y - 75, 65, 'center')
end