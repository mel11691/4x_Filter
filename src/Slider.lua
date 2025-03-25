Slider = Class{}

function Slider:init(x, y, width, height, minValue, maxValue, integer, filter, amountOfKnobs)
    -- amountOfKnobs = 2 for double slider, 1 for single slider (default)
    self.amountOfKnobs = amountOfKnobs or 1
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.minValue = minValue
    self.maxValue = maxValue
    self.filter = filter or nil
    self.integer = integer or false -- if true, values will be rounded to integers

    self.value1 = minValue
    self.value2 = (self.amountOfKnobs == 2) and maxValue or nil
    self.dragging1 = false
    self.dragging2 = false
    self.selected1 = false
    self.selected2 = false

    self.actionable = true
end

function Slider:mousepressed(x, y, button)
    if not self.actionable then return end

    if button == 1 then
        local knobX1 = self.x + (self.value1 - self.minValue) / (self.maxValue - self.minValue) * self.width
        local knobX2 = self.amountOfKnobs == 2 and self.x + (self.value2 - self.minValue) / (self.maxValue - self.minValue) * self.width or nil

        if x >= knobX1 - 5 and x <= knobX1 + 5 and y >= self.y and y <= self.y + self.height then
            self.dragging1 = true
            self.selected1 = true
            self.selected2 = false
        elseif self.amountOfKnobs == 2 and x >= knobX2 - 5 and x <= knobX2 + 5 and y >= self.y and y <= self.y + self.height then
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
    if not self.actionable then return end

    if button == 1 then
        self.dragging1 = false
        self.dragging2 = false
    end
end

function Slider:keypressed(key)
    if not self.actionable then return end

    if key == "left" then
        if self.selected1 then
            self.value1 = math.max(self.minValue, self.value1 - 1)
            if self.filter then
                -- upper input effects map, text effects input box
                self.filter.lowerInput = self.value1
                self.filter.lowerInputBox.text = tostring(self.value1)
            end
        elseif self.amountOfKnobs == 2 and self.selected2 then
            self.value2 = math.max(self.minValue, self.value2 - 1)
            if self.filter then
                -- upper input effects map, text effects input box
                self.filter.upperInput = self.value2
                self.filter.upperInputBox.text = tostring(self.value2)
            end
        end
    elseif key == "right" then
        if self.selected1 then
            self.value1 = math.min(self.maxValue, self.value1 + 1)
            if self.filter then
                -- upper input effects map, text effects input box
                self.filter.lowerInput = self.value1
                self.filter.lowerInputBox.text = tostring(self.value1)
            end
        elseif self.amountOfKnobs == 2 and self.selected2 then
            self.value2 = math.min(self.maxValue, self.value2 + 1)
            if self.filter then
                -- upper input effects map, text effects input box
                self.filter.upperInput = self.value2
                self.filter.upperInputBox.text = tostring(self.value2)
            end
        end
    end
end

function Slider:update(dt, mouseX, mouseY)
    if not self.actionable then
        self.dragging1 = false
        self.dragging2 = false
        self.selected1 = false
        self.selected2 = false
        return 

    end

    if self.dragging1 then
        self:updateValue(mouseX, 1)
    elseif self.amountOfKnobs == 2 and self.dragging2 then
        self:updateValue(mouseX, 2)
    end
    if self.filter then
        self.value1 = self.filter.lowerInput
        if self.amountOfKnobs == 2 then
            self.value2 = self.filter.upperInput
        end
    end
end

function Slider:updateValue(mouseX, knob)
    local relativeX = mouseX - self.x
    local value = self.minValue + (relativeX / self.width) * (self.maxValue - self.minValue)
    if self.integer then
        value = math.floor(math.max(self.minValue, math.min(self.maxValue, value)))
    else
        value = math.max(self.minValue, math.min(self.maxValue, value))
    end

    if knob == 1 then
        self.value1 = self.amountOfKnobs == 2 and math.min(value, self.value2) or value
        if self.filter then
            -- upper input effects map, text effects input box
            self.filter.lowerInput = self.value1
            self.filter.lowerInputBox.text = tostring(self.value1)
        end
    elseif self.amountOfKnobs == 2 then
        self.value2 = math.max(value, self.value1)
        if self.filter then
            -- upper input effects map, text effects input box
            self.filter.upperInput = self.value2
            self.filter.upperInputBox.text = tostring(self.value2)
        end
    end
end

function Slider:render()
    -- Draw the slider track
    love.graphics.setColor(0.1, 0.1, 1, 1)
    love.graphics.rectangle("fill", self.x, self.y + self.height / 2 - 2, self.width, 4)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("line", self.x, self.y + self.height / 2 - 2, self.width, 4)

    -- Draw the first knob
    local knobX1 = self.x + (self.value1 - self.minValue) / (self.maxValue - self.minValue) * self.width
    if self.selected1 then
        love.graphics.setColor(1, 0, 0, 1)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end
    love.graphics.rectangle("fill", knobX1 - 5, self.y, 10, self.height)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("line", knobX1 - 5, self.y, 10, self.height)

    -- Draw the second knob if applicable
    if self.amountOfKnobs == 2 then
        local knobX2 = self.x + (self.value2 - self.minValue) / (self.maxValue - self.minValue) * self.width
        if self.selected2 then
            love.graphics.setColor(1, 0, 0, 1)
        else
            love.graphics.setColor(1, 1, 1, 1)
        end
        love.graphics.rectangle("fill", knobX2 - 5, self.y, 10, self.height)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("line", knobX2 - 5, self.y, 10, self.height)
    end
end