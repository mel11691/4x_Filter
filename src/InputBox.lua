InputBox = Class{}

function InputBox:init(x, y, width, height)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.text = "hi"
    self.active = false
end

function InputBox:mousepressed(x, y, button)
    if self.active and button == 1 then
        self.active = false
    end
    if button == 1 then
        self.active = x >= self.x and x <= self.x + self.width and y >= self.y and y <= self.y + self.height
    end
    print(self.active)
end

function InputBox:keypressed(key)
    if self.active then
        if key == "backspace" then
            self.text = self.text:sub(1, -2)
        end
    end
end

function InputBox:textinput(t)
    if self.active then
        self.text = self.text .. t
    end
end

function InputBox:render()
    if self.active then
        love.graphics.setColor(1, 1, 1, 1)
    else
        love.graphics.setColor(0.5, 0.5, 0.5, 1)
    end
    love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf(self.text, self.x + 5, self.y + 5, self.width - 10)
end