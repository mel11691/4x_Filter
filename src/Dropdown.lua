Dropdown = Class{}

function Dropdown:init(x, y, width, height, options, callback)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.options = options
    self.callback = callback
    self.selected = options[1]
    self.isOpen = false
end

function Dropdown:mousepressed(x, y, button)
    if button == 1 and x >= self.x and x <= self.x + self.width and y >= self.y and y <= self.y + self.height then
        self.isOpen = not self.isOpen
    elseif self.isOpen then
        for i, option in ipairs(self.options) do
            if x >= self.x and x <= self.x + self.width and y >= self.y + i * self.height and y <= self.y + (i + 1) * self.height then
                self.selected = option
                self.callback(option)
                self.isOpen = false
                break
            end
        end
    end
end

function Dropdown:render()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print(self.selected, self.x + 5, self.y + 5)
    if self.isOpen then
        for i, option in ipairs(self.options) do
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.rectangle("fill", self.x, self.y + i * self.height, self.width, self.height)
            love.graphics.setColor(0, 0, 0, 1)
            love.graphics.print(option, self.x + 5, self.y + i * self.height + 5)
        end
    end
end