Filter = Class{}

function Filter:init(x, y, width, height, sideBar)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.sideBar = sideBar

    self.lowerInput = 0
    self.upperInput = 100
    self.lowerInputBox = InputBox(x + 20, y + 20, 40, 24, self.lowerInput, function(text)
        self.lowerInput = tonumber(text)
    end)
    self.upperInputBox = InputBox(x + 70, y + 20, 40, 24, self.upperInput, function(text)
        self.upperInput = tonumber(text)
    end)

    self.slider = Slider(x + 30, y + 60, 65, 24, self.lowerInput, self.upperInput, self)
end

function Filter:update(dt, mouseX, mouseY)
    self.slider:update(dt, mouseX, mouseY)
end

function Filter:mousepressed(x, y, button)
    self.lowerInputBox:mousepressed(x, y, button)
    self.upperInputBox:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
end

function Filter:mousereleased(x, y, button)
    self.slider:mousereleased(x, y, button)
end

function Filter:keypressed(key)
    self.lowerInputBox:keypressed(key)
    self.upperInputBox:keypressed(key)
    self.slider:keypressed(key)
end

function Filter:textinput(t)
    self.lowerInputBox:textinput(t)
    self.upperInputBox:textinput(t)
end

function Filter:render()
    self.lowerInputBox:render()
    self.upperInputBox:render()
    self.slider:render()
end