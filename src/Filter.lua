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
    self.selected = "yang" -- Default selected value

    self.lowerInputBox = InputBox(x + 20, y + 40, 40, 24, self.lowerInput, self.minValue, self.maxValue, function(text)
        self.lowerInput = tonumber(text)
    end)
    self.upperInputBox = InputBox(x + 70, y + 40, 40, 24, self.upperInput, self.minValue, self.maxValue, function(text)
        self.upperInput = tonumber(text)
    end)

    self.slider = Slider(x + 30, y + 80, 65, 24, self.lowerInput, self.upperInput, true, self, 2)
    
    -- Menu selection of filter target
    self.dropdown = Dropdown(x + 20, y + 10, 90, 24, {"yang", "yin"}, function(selected)
        self.selected = selected
    end)


    -- Toggle Filter
    self.onButton = Button(x + 135, y + 50, 50, 20, 'ON', function()
        self.onButton.selected = true
        self.offButton.selected = false
        self.isActive = true
    end)
    
    self.offButton = Button(x + 135, y + 80, 50, 20, 'OFF', function()
        self.onButton.selected = false
        self.offButton.selected = true
        self.isActive = false
    end)

    self.offButton.selected = true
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
     -- Update positions of components based on the filter's current position
     self.lowerInputBox.x = self.x + 20
     self.lowerInputBox.y = self.y + 40
     self.upperInputBox.x = self.x + 70
     self.upperInputBox.y = self.y + 40
     self.slider.x = self.x + 30
     self.slider.y = self.y + 80
     self.dropdown.x = self.x + 20
     self.dropdown.y = self.y + 10
     self.onButton.x = self.x + 135
     self.onButton.y = self.y + 50
     self.offButton.x = self.x + 135
     self.offButton.y = self.y + 80
     self.rInputBox.x = self.x + 20
     self.rInputBox.y = self.y + 120
     self.gInputBox.x = self.x + 80
     self.gInputBox.y = self.y + 120
     self.bInputBox.x = self.x + 140
     self.bInputBox.y = self.y + 120
     self.removeButton.x = self.x + 160
     self.removeButton.y = self.y + 10


    self.slider:update(dt, mouseX, mouseY)
    self.removeButton:update(dt, mouseX, mouseY)
    self.onButton:update(dt, mouseX, mouseY)
    self.offButton:update(dt, mouseX, mouseY)
end

function Filter:mousepressed(x, y, button)
    self.lowerInputBox:mousepressed(x, y, button)
    self.upperInputBox:mousepressed(x, y, button)
    self.slider:mousepressed(x, y, button)
    self.dropdown:mousepressed(x, y, button)
    self.onButton:mousepressed(x, y, button)
    self.offButton:mousepressed(x, y, button)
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
    love.graphics.setColor(0, .8, 0, 1)
    self.onButton:render()
    love.graphics.setColor(.8, 0, 0, 1)
    self.offButton:render()

    love.graphics.setColor(1, 0, 0, 1)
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