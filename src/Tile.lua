Tile = Class{}

function Tile:init(x, y, yang, yin)
    self.x = x
    self.y = y
    self.width = TILE_SIZE
    self.height = TILE_SIZE

    self.yang = yang
    self.yin = yin

    self.isHovering = false
    self.hoverTime = 0

    self.tooltipX = self.x + TILE_SIZE
    self.tooltipY = self.y - POPUP_HEIGHT

    self.tooltip = ToolTip(self.tooltipX, self.tooltipY, POPUP_WIDTH, POPUP_HEIGHT, function()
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

function Tile:render(r, g, b)

    if self.isHovering and self.hoverTime > 0.5 then
        love.graphics.setColor(r / 2, g / 2, b / 2, 1)
    else
        love.graphics.setColor(r, g, b, 1)
    end

    -- Draw filled rectangle
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)

    -- Draw black outline
    love.graphics.setColor(0, 0, 0, .1)
    --love.graphics.rectangle('line', self.x, self.y, self.width, self.height)

    if self.isHovering and self.hoverTime > 0.5 then
        self.tooltip:render()
    end


end