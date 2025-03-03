Tile = Class{}

function Tile:init(x, y, yang, yin)
    self.x = x
    self.y = y
    self.width = TILE_SIZE
    self.height = TILE_SIZE

    self.r = 1
    self.g = 1
    self.b = 1

    self.yang = yang
    self.yin = yin

    self.isHovering = false
    self.hoverTime = 0

    self.tooltip = ToolTip(x + TILE_SIZE, y - POPUP_HEIGHT + TILE_SIZE, POPUP_WIDTH, POPUP_HEIGHT, function()
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.setFont(gFonts['small'])
        love.graphics.printf('Yang: ' .. self.yang, self.tooltip.x, self.tooltip.y + 2, self.tooltip.width - 4, 'left')
        love.graphics.printf('Yin: ' .. self.yin, self.tooltip.x , self.tooltip.y  + 2 + 20, self.tooltip.width - 4, 'left')
    end)
end

function Tile:update(dt, mouseX, mouseY)
    self.isHovering = mouseX >= self.x and mouseX <= self.x + self.width and mouseY >= self.y and mouseY <= self.y + self.height

    if self.isHovering then
        self.hoverTime = self.hoverTime + dt
    else
        self.hoverTime = 0
    end
end

function Tile:render()
    if self.isHovering and self.hoverTime > 0.5 then
        self.tooltip:render()
        love.graphics.setColor(self.r - 0.5, self.g - 0.5, self.b - 0.5, 1)
    else
        love.graphics.setColor(self.r, self.g, self.b, 1)
    end

    -- Draw filled rectangle
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)

    -- Draw black outline
    love.graphics.setColor(0, 0, 0, .1)
    love.graphics.rectangle('line', self.x, self.y, self.width, self.height)
end