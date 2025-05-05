Button = Class{}
--Button color is set in render function wherever object is called

function Button:init(x, y, width, height, text, callback)
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.text = text
    self.callback = callback

    self.isHovering = false
    self.selected = false

    self.activated = true
end

function Button:update(dt, mouseX, mouseY)
    if self.activated then
        self.isHovering = mouseX >= self.x and mouseX <= self.x + self.width and mouseY >= self.y and mouseY <= self.y + self.height
    end
end

function Button:mousepressed(x, y, button)
    if self.activated then
        if button == 1 and x >= self.x and x <= self.x + self.width and y >= self.y and y <= self.y + self.height then
            self.callback()
            return true
        end
    end
    return false
end

function Button:render()
    local r, g, b, a = love.graphics.getColor()
    
    if self.isHovering or self.selected then
        -- Dim the color
        love.graphics.setColor(r * 0.5, g * 0.5, b * 0.5, a)
    else
        love.graphics.setColor(r, g, b, a)
    end

    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
    
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle('line', self.x, self.y, self.width, self.height)

    love.graphics.setFont(gFonts['medium'])
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.printf(self.text, self.x, self.y + (self.height / 2) - (gFonts['medium']:getHeight() / 2), self.width, 'center')
end