Slider = Class{}

function Slider:init(x, y, width, height, minValue, maxValue, sidebar)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.minValue = minValue
    self.maxValue = maxValue
    self.sidebar = sidebar

    self.value1 = minValue
    self.value2 = maxValue
    self.dragging1 = false
    self.dragging2 = false
    self.selected1 = false
    self.selected2 = false
end

function Slider:mousepressed(x, y, button)
    if button == 1 then
        local knobX1 = self.x + (self.value1 - self.minValue) / (self.maxValue - self.minValue) * self.width
        local knobX2 = self.x + (self.value2 - self.minValue) / (self.maxValue - self.minValue) * self.width

        if x >= knobX1 - 5 and x <= knobX1 + 5 and y >= self.y and y <= self.y + self.height then
            self.dragging1 = true
            self.selected1 = true
            self.selected2 = false
        elseif x >= knobX2 - 5 and x <= knobX2 + 5 and y >= self.y and y <= self.y + self.height then
            self.dragging2 = true
            self.selected2 = true
            self.selected1 = false
        else
            self.dragging1 = false
            self.dragging2 = false
            self.selected1 = false
            self.selected2 = false
        end
    end
end


function Slider:mousereleased(x, y, button)
    if button == 1 then
        self.dragging1 = false
        self.dragging2 = false
    end
end

function Slider:keypressed(key)
    if key == "left" then
        if self.selected1 then
            self.value1 = math.max(self.minValue, self.value1 - 1)
            -- upper input effects map, text effects input box
            self.sidebar.lowerInput = self.value1
            self.sidebar.lowerInputBox.text = tostring(self.value1)
        elseif self.selected2 then
            self.value2 = math.max(self.minValue, self.value2 - 1)
            -- upper input effects map, text effects input box
            self.sidebar.upperInput = self.value2
            self.sidebar.upperInputBox.text = tostring(self.value2)
        end
    elseif key == "right" then
        if self.selected1 then
            self.value1 = math.min(self.maxValue, self.value1 + 1)
            -- upper input effects map, text effects input box
            self.sidebar.lowerInput = self.value1
            self.sidebar.lowerInputBox.text = tostring(self.value1)
        elseif self.selected2 then
            self.value2 = math.min(self.maxValue, self.value2 + 1)
            -- upper input effects map, text effects input box
            self.sidebar.upperInput = self.value2
            self.sidebar.upperInputBox.text = tostring(self.value2)
        end
    end
end

function Slider:update(dt, mouseX, mouseY)
    if self.dragging1 then
        self:updateValue(mouseX, 1)
    elseif self.dragging2 then
        self:updateValue(mouseX, 2)
    end
    self.value1 = self.sidebar.lowerInput
    self.value2 = self.sidebar.upperInput
end

function Slider:updateValue(mouseX, knob)
    local relativeX = mouseX - self.x
    local value = self.minValue + (relativeX / self.width) * (self.maxValue - self.minValue)
    value = math.max(self.minValue, math.min(self.maxValue, value))

    if knob == 1 then
        self.value1 = math.min(value, self.value2)
        -- upper input effects map, text effects input box
        self.sidebar.lowerInput = self.value1
        self.sidebar.lowerInputBox.text = tostring(self.value1)
    else
        self.value2 = math.max(value, self.value1)
        -- upper input effects map, text effects input box
        self.sidebar.upperInput = self.value2
        self.sidebar.upperInputBox.text = tostring(self.value2)
    end
end

function Slider:render()
    -- Draw the slider track
    love.graphics.setColor(0.1, 0.1, 1, 1)
    love.graphics.rectangle("fill", self.x, self.y + self.height / 2 - 2, self.width, 4)

    -- Draw the first knob
    local knobX1 = self.x + (self.value1 - self.minValue) / (self.maxValue - self.minValue) * self.width
    if self.selected1 then
        love.graphics.setColor(1, 0, 0, 1)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end
    love.graphics.rectangle("fill", knobX1 - 5, self.y, 10, self.height)

    -- Draw the second knob
    local knobX2 = self.x + (self.value2 - self.minValue) / (self.maxValue - self.minValue) * self.width
    if self.selected2 then
        love.graphics.setColor(1, 0, 0, 1)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end
    love.graphics.rectangle("fill", knobX2 - 5, self.y, 10, self.height)
end