Timeline = Class()

function Timeline:init(x, y, width, height)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.slider = Slider(x + 30, y, width * 0.7, height, 0, 100)
    print(self.slider.width)
end

function Timeline:update(dt , mouseX, mouseY)
    self.slider:update(dt, mouseX, mouseY)
end

function Timeline:resize(w, h)
    self.slider.x = self.x + 30
    self.slider.y = self.y
    self.slider.width = self.width * 0.7
    print(self.slider.width)
end

function Timeline:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
end

function Timeline:mousereleased(x, y, button)
    self.slider:mousereleased(x, y, button)
end

function Timeline:keypressed(key)
    self.slider:keypressed(key)
end


function Timeline:render()
    self.slider:render()
end