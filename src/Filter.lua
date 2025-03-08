Filter = Class{}

function Filter:init(x, y, width, height, sideBar)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.sideBar = sideBar

    self.lowerInput = 0
    self.upperInput = 100
    self.minValue = 0
    self.maxValue = 100

    -- Filter target
    self.selected = "yin" -- Default selected value

    self.lowerInputBox = InputBox(x + 20, y + 40, 40, 24, self.lowerInput, self.minValue, self.maxValue, function(text)
        self.lowerInput = tonumber(text)
    end)
    self.upperInputBox = InputBox(x + 70, y + 40, 40, 24, self.upperInput, self.minValue, self.maxValue, function(text)
        self.upperInput = tonumber(text)
    end)

    self.slider = Slider(x + 30, y + 80, 65, 24, self.lowerInput, self.upperInput, self)
    
    -- Menu selection of filter target
    self.dropdown = Dropdown(x + 20, y + 10, 90, 24, {"yin", "yang"}, function(selected)
        self.selected = selected
        print("Selected:", selected)
    end)


    -- Toggle Filter
    self.toggleButton = ToggleButton(x + 135, y + 50, 20, 24, function(isActive)
        self.isActive = isActive
        print("Filter is " .. (isActive and "active" or "inactive"))
    end)
    self.isActive = false

    -- RGB Input Boxes
    self.rInput = math.random(0, 100)
    self.gInput = math.random(0, 100)
    self.bInput = math.random(0, 100)

    self.rInputBox = InputBox(x + 20, y + 120, 40, 24, self.rInput, self.minValue, self.maxValue, function(text)
        self.rInput = tonumber(text)
    end)
    self.gInputBox = InputBox(x + 80, y + 120, 40, 24, self.gInput, self.minValue, self.maxValue, function(text)
        self.gInput = tonumber(text)
    end)
    self.bInputBox = InputBox(x + 140, y + 120, 40, 24, self.bInput, self.minValue, self.maxValue, function(text)
        self.bInput = tonumber(text)
    end)

    -- Remove Filter Button
    self.removeButton = Button(x + 160, y + 10, 20, 24, "X", function()
        self.sideBar:removeFilter(self)
    end)
end

function Filter:update(dt, mouseX, mouseY)
    self.slider:update(dt, mouseX, mouseY)
    self.removeButton:update(dt, mouseX, mouseY)
end

function Filter:mousepressed(x, y, button)
    self.lowerInputBox:mousepressed(x, y, button)
    self.upperInputBox:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
    self.dropdown:mousepressed(x, y, button)
    self.toggleButton:mousepressed(x, y, button)
    self.rInputBox:mousepressed(x, y, button)
    self.gInputBox:mousepressed(x, y, button)
    self.bInputBox:mousepressed(x, y, button)
    self.removeButton:mousepressed(x, y, button)
end

function Filter:mousereleased(x, y, button)
    self.slider:mousereleased(x, y, button)
end

function Filter:keypressed(key)
    self.lowerInputBox:keypressed(key)
    self.upperInputBox:keypressed(key)
    self.slider:keypressed(key)
    self.rInputBox:keypressed(key)
    self.gInputBox:keypressed(key)
    self.bInputBox:keypressed(key)
end

function Filter:textinput(t)
    self.lowerInputBox:textinput(t)
    self.upperInputBox:textinput(t)
    self.rInputBox:textinput(t)
    self.gInputBox:textinput(t)
    self.bInputBox:textinput(t)
end

function Filter:render()
    self.lowerInputBox:render()
    self.upperInputBox:render()
    self.slider:render()
    self.dropdown:render()
    self.toggleButton:render()


    self.removeButton:render()

    -- Render RGB Input Boxes and Labels
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print("R:", self.x + 5, self.y + 125)
    self.rInputBox:render()
    love.graphics.print("G:", self.x + 65, self.y + 125)
    self.gInputBox:render()
    love.graphics.print("B:", self.x + 125, self.y + 125)
    self.bInputBox:render()
end