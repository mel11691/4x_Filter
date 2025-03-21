Timeline = Class()

function Timeline:init(x, y, width, height)
    self.slider = Slider(x + 30, y, width * 0.65, height, 0, 100)
end

function Timeline:update(dt , mouseX, mouseY)
    self.slider:update(dt, mouseX, mouseY)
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