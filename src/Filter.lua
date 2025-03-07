Filter = Class{}

function Filter:init(x, y, width, height, sideBar)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.sideBar = sideBar

    self.lowerInput = 0
    self.upperInput = 100
    self.lowerInputBox = InputBox(x + 20, y + 40, 40, 24, self.lowerInput, function(text)
        self.lowerInput = tonumber(text)
    end)
    self.upperInputBox = InputBox(x + 70, y + 40, 40, 24, self.upperInput, function(text)
        self.upperInput = tonumber(text)
    end)

    self.slider = Slider(x + 30, y + 80, 65, 24, self.lowerInput, self.upperInput, self)
    
    self.dropdown = Dropdown(x + 20, y + 10, 90, 24, {"yin", "yang"}, function(selected)
        self.selected = selected
        print("Selected:", selected)
    end)

    self.toggleButton = ToggleButton(x + 120, y + 10, 20, 24, function(isActive)
        self.isActive = isActive
        print("Filter is " .. (isActive and "active" or "inactive"))
    end)
    self.isActive = false
end

function Filter:update(dt, mouseX, mouseY)
    self.slider:update(dt, mouseX, mouseY)
end

function Filter:mousepressed(x, y, button)
    self.lowerInputBox:mousepressed(x, y, button)
    self.upperInputBox:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
    self.dropdown:mousepressed(x, y, button)
    self.toggleButton:mousepressed(x, y, button)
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
    self.dropdown:render()
    self.toggleButton:render()
end