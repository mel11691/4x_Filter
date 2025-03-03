Map = Class{}

function Map:init()
    self.tiles = {}
    self.width = MAP_WIDTH
    self.height = MAP_HEIGHT
    self:createTiles()
end

function Map:createTiles()
    for y = 0, (MAP_HEIGHT / TILE_SIZE) - 1 do
        for x = 0, (MAP_WIDTH / TILE_SIZE) - 1 do
            local tile = Tile(x * TILE_SIZE, y * TILE_SIZE)
            table.insert(self.tiles, tile)
        end
    end
end

function Map:update(dt)
    local mouseX, mouseY = love.mouse.getPosition()
    for _, tile in pairs(self.tiles) do
        tile:update(dt, mouseX, mouseY)
    end
end

function Map:render()
    for _, tile in pairs(self.tiles) do
        tile:render()
    end
end