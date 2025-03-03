Tile = Class{}

function Tile:init(x, y)
    self.x = x
    self.y = y
    self.width = TILE_SIZE
    self.height = TILE_SIZE

    self.r = math.random(0,1)
    self.g = math.random(0,1)
    self.b = math.random(0,1)

    self.isHovering = false
    self.hoverTime = 0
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