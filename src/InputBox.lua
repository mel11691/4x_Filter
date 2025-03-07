InputBox = Class{}

function InputBox:init(x, y, width, height, value, onSubmit)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.text = tostring(value)
    self.active = false
    self.offset = 0
    self.onSubmit = onSubmit or function(text) print(text) end
end

function InputBox:mousepressed(x, y, button)
    if button == 1 then
        self.active = x >= self.x and x <= self.x + self.width and y >= self.y and y <= self.y + self.height
    end
end

function InputBox:keypressed(key)
    if self.active then
        if key == "backspace" then
            self.text = self.text:sub(1, -2)
            self:updateOffset()
        elseif key == "return" or key == "enter" then
            if self.text == '' then
                self.text = '0'
            end
            self.onSubmit(self.text)
            self.active = false
        end
    end
end

function InputBox:textinput(t)
    if self.active then
        self.text = self.text .. t
        self:updateOffset()
    end
end

function InputBox:updateOffset()
    local textWidth = love.graphics.getFont():getWidth(self.text)
    if textWidth > self.width - 10 then
        self.offset = textWidth - (self.width - 10)
    else
        self.offset = 0
    end
end

function InputBox:render()
    if self.active then
        love.graphics.setColor(.7, .7, .7, 1)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end
    love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)

    -- Set scissor to restrict drawing to the input box area
    love.graphics.setScissor(self.x, self.y, self.width, self.height)

    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.print(self.text, self.x + 5 - self.offset, self.y + 5)

    -- Reset scissor
    love.graphics.setScissor()
end