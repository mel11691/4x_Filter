Button = Class{}

function Button:init(x, y, width, height, text, onClick)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.text = text
    self.onClick = onClick

    self.isHovering = false
end

function Button:update(dt, mouseX, mouseY)
    self.isHovering = mouseX >= self.x and mouseX <= self.x + self.width and mouseY >= self.y and mouseY <= self.y + self.height
end

function Button:mousepressed(x, y, button)
    if self.isHovering and button == 1 then
        self.onClick()
    end
end

function Button:render()
    if self.isHovering then
        love.graphics.setColor(0.5, 0.5, 0.5, 1)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end

    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)

    love.graphics.setFont(gFonts['medium'])
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.printf(self.text, self.x, self.y + (self.height / 2) - (gFonts['medium']:getHeight() / 2), self.width, 'center')
end