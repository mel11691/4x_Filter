Timeline = Class()

function Timeline:init(x, y, width, height)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.playButton = Button(x, y, 20, 20, '>', function() 

    end)
    self.pauseButton = Button(x + 30, y, 20, 20, 'II', function() 

    end)
    self.slider = Slider(x + 75, y, width * 0.7, height, 0, 100)
    print(self.slider.width)
end

function Timeline:update(dt , mouseX, mouseY)
    self.slider:update(dt, mouseX, mouseY)
    self.playButton:update(dt, mouseX, mouseY)
    self.pauseButton:update(dt, mouseX, mouseY)
end

function Timeline:resize(w, h)
    self.playButton.x = self.x
    self.playButton.y = self.y
    self.pauseButton.x = self.x + 30
    self.pauseButton.y = self.y
    self.slider.x = self.x + 75
    self.slider.y = self.y
    self.slider.width = self.width * 0.7
    print(self.slider.width)
end

function Timeline:mousepressed(x, y, button)
    self.playButton:mousepressed(x, y, button)
    self.pauseButton:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
end

function Timeline:mousereleased(x, y, button)
    self.slider:mousereleased(x, y, button)
end

function Timeline:keypressed(key)
    self.slider:keypressed(key)
end


function Timeline:render()
    self.playButton:render()
    self.pauseButton:render()
    self.slider:render()
end