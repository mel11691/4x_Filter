Map = Class{}

function Map:init(sideBar)
    self.tiles = {}
    self.width = MAP_WIDTH
    self.height = MAP_HEIGHT
    self.sideBar = sideBar
    self:createTiles()
end

function Map:createTiles()
    local previousYang = math.random(100)
    local previousYin = math.random(100)
    local previousYangRow = previousYang
    local previousYinRow = previousYin

    for y = 0, (MAP_HEIGHT / TILE_SIZE) - 1 do
        for x = 0, (MAP_WIDTH / TILE_SIZE) - 1 do
            if x == 0 then
                -- First tile in the row, use the previous row's values
                previousYang = previousYangRow
                previousYin = previousYinRow
            end
            -- Generate new yang and yin values based on the previous tile's values
            local yang = previousYang + (math.random() - 0.5) * 10
            local yin = previousYin + (math.random() - 0.5) * 10
            -- Clamp the values between 0 and 100
            yang = math.floor(math.max(0, math.min(100, yang)))
            yin = math.floor(math.max(0, math.min(100, yin)))

            local tile = Tile(x * TILE_SIZE, y * TILE_SIZE, yang, yin)
            table.insert(self.tiles, tile)

            -- Update the previous values
            previousYang = yang
            previousYin = yin
            if x == 0 then
                -- Store the first tile's values of the row
                previousYangRow = yang
                previousYinRow = yin
            end
        end
    end
end

function Map:update(dt, mouseX, mouseY)
    for _, tile in pairs(self.tiles) do
        tile:update(dt, mouseX, mouseY)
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
            local tile = self.tiles[index]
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