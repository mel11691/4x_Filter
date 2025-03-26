Map = Class{}

function Map:init(sideBar)
    self.tiles = {}
    self.width = MAP_WIDTH
    self.height = MAP_HEIGHT
    self.sideBar = sideBar
    self:createTiles()
end

function Map:createTiles()
    local noise = Noise()
    local noiseMapYang = noise:generateNoiseMap(MAP_WIDTH / TILE_SIZE, MAP_HEIGHT / TILE_SIZE, 0.1)

    local cellularAutomata = CellularAutomata()
    local yinGrid = cellularAutomata:generate(MAP_WIDTH / TILE_SIZE, MAP_HEIGHT / TILE_SIZE, 20, 40)

    for y = 0, (MAP_HEIGHT / TILE_SIZE) - 1 do
        self.tiles[y] = self.tiles[y] or {}
        for x = 0, (MAP_WIDTH / TILE_SIZE) - 1 do
            local yang = noiseMapYang[y][x]
            local yin = yinGrid[y + 1][x + 1] -- Adjust for 1-based indexing in CellularAutomata

            local tile = Tile(x * TILE_SIZE, y * TILE_SIZE, yang, yin)
            self.tiles[y][x] = tile
        end
    end
end

function Map:update(dt, mouseX, mouseY, camX, camY)
    local padding = TILE_SIZE * 2

    local startX = math.max(0, math.floor((camX - padding) / TILE_SIZE))
    local endX = math.min(self.width / TILE_SIZE, math.ceil((camX + WindowWidth + padding) / TILE_SIZE))

    local startY = math.max(0, math.floor((camY - padding) / TILE_SIZE))
    local endY = math.min(self.height / TILE_SIZE, math.ceil((camY + WindowHeight + padding) / TILE_SIZE))

    for y = startY, endY - 1 do
        for x = startX, endX - 1 do
            local index = y * (self.width / TILE_SIZE) + x + 1
            local tile = self.tiles[y][x] 
            if tile then
                -- Update only the tiles that are within the camera view
                tile:update(dt, mouseX, mouseY)
            end
        end
    end
end

function Map:render(camX, camY)
    -- Render only the tiles within the camera view
    -- Calculate the visible range of tiles based on camera position and window size
    local padding = TILE_SIZE * 2

    local startX = math.max(0, math.floor((camX - padding) / TILE_SIZE))
    local endX = math.min(self.width / TILE_SIZE, math.ceil((camX + WindowWidth + padding) / TILE_SIZE))

    local startY = math.max(0, math.floor((camY - padding) / TILE_SIZE))
    local endY = math.min(self.height / TILE_SIZE, math.ceil((camY + WindowHeight + padding) / TILE_SIZE))

    for y = startY, endY - 1 do
        for x = startX, endX - 1 do
            local index = y * (self.width / TILE_SIZE) + x + 1
            local tile = self.tiles[y][x] 
            if tile then
                -- Initialize RGB values
                local r, g, b = 0, 0, 0
                local activeFilters = 0

                -- Blend colors based on active filters
                for _, filter in pairs(self.sideBar.filters) do
                    local selected = filter.selected
                    if filter.isActive then
                        local lowerInput = filter.lowerInput
                        local upperInput = filter.upperInput
                        if tile[selected] >= lowerInput and tile[selected] <= upperInput then
                            r = r + filter.rInput / 100
                            g = g + filter.gInput / 100
                            b = b + filter.bInput / 100
                            activeFilters = activeFilters + 1
                        end
                    end
                end

                -- Average the colors if there are active filters
                if activeFilters > 0 then
                    r = r / activeFilters
                    g = g / activeFilters
                    b = b / activeFilters
                else
                    r, g, b = 1, 1, 1 -- Default color if no filters are active
                end

                tile:render(r, g, b)
            end
        end
    end
end