ToggleButton = Class{}

function ToggleButton:init(x, y, width, height, callback)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.callback = callback
    self.isActive = false
end

function ToggleButton:mousepressed(x, y, button)
    if button == 1 and x >= self.x and x <= self.x + self.width and y >= self.y and y <= self.y + self.height then
        self.isActive = not self.isActive
        self.callback(self.isActive)
    end
end

function ToggleButton:render()
    love.graphics.setColor(1, 1, 1, 1) -- white background
    love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
    love.graphics.setColor(0, 0, 0, 1) -- black text
    if self.isActive then
        love.graphics.print("X", self.x + self.width / 2 - 6, self.y + self.height / 2 - 8)
    end
    love.graphics.setColor(1, 1, 1, 1) -- reset color to white
end