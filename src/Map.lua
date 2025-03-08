Map = Class{}

function Map:init(sideBar)
    self.tiles = {}
    self.width = MAP_WIDTH
    self.height = MAP_HEIGHT
    self.sideBar = sideBar
    self:createTiles()
end

function Map:createTiles()
    local previousYang = math.random()
    local previousYin = math.random()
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
            local yang = previousYang + (math.random() - 0.5) * 0.1
            local yin = previousYin + (math.random() - 0.5) * 0.1
            -- Clamp the values between 0 and 1
            yang = math.max(0, math.min(1, yang))
            yin = math.max(0, math.min(1, yin))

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
                local r, g, b = 1, 1, 1

                -- Blend colors based on active filters
                for _, filter in pairs(self.sideBar.filters) do
                    local selected = filter.selected
                    if filter.isActive then
                        local lowerInput = filter.lowerInput / 100
                        local upperInput = filter.upperInput / 100
                        if tile[selected] >= lowerInput and tile[selected] <= upperInput then
                            r = filter.rInput / 100
                            g = filter.gInput / 100
                            b = filter.bInput / 100
                        end
                    end
                end

                tile:render(r, g, b)
            end
        end
    end
end