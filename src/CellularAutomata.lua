-- 1 Indexed

CellularAutomata = Class{}

-- Initialize a grid with random values (0-100)
function CellularAutomata:initialize(width, height)
    self.width = width
    self.height = height
    self.grid = {}

    for y = 1, height do
        self.grid[y] = {}
        for x = 1, width do
            -- Assign a random value between 0 and 100
            self.grid[y][x] = math.random(100)
        end
    end
end

-- Count neighboring tiles that are above a certain threshold
function CellularAutomata:countNeighbors(x, y, threshold)
    local count = 0
    for dy = -1, 1 do
        for dx = -1, 1 do
            if not (dx == 0 and dy == 0) then -- Ignore self
                local nx, ny = x + dx, y + dy
                if nx > 0 and nx <= self.width and ny > 0 and ny <= self.height then
                    if self.grid[ny][nx] >= threshold then
                        count = count + 1
                    end
                end
            end
        end
    end
    return count
end

-- Adjust the tile value based on neighbors, with random flipping
function CellularAutomata:adjustTileValue(x, y, thresholds)
    local value = self.grid[y][x]

    -- Count the neighbors above each threshold
    local counts = {}
    for _, threshold in ipairs(thresholds) do
        table.insert(counts, self:countNeighbors(x, y, threshold))
    end

    -- Randomly flip the tile by 25, 50, or 75 if any threshold is met
    local flip = false
    for _, count in ipairs(counts) do
        if count >= 4 then
            flip = true
            break
        end
    end

    if flip then
        local flipValue = math.random(1, 3) * 25  -- Flip by 25, 50, or 75
        local sign = math.random(2) == 1 and 1 or -1  -- Randomly choose 1 or -1
        value = math.min(100, math.max(0, value + flipValue * sign))
    else
        -- Gradually decrease value if fewer neighbors meet any threshold
        value = math.max(0, value - 10)
    end

    -- Small random adjustment to let the value veer a bit
    value = math.min(100, math.max(0, value + (math.random() - 0.5) * 5))
    
    return value
end

-- Apply Cellular Automata rules to the grid
function CellularAutomata:applyRules(iterations, thresholds)
    for _ = 1, iterations do
        local newGrid = {}
        for y = 1, self.height do
            newGrid[y] = {}
            for x = 1, self.width do
                -- Adjust the value of each tile based on neighbors and thresholds
                newGrid[y][x] = self:adjustTileValue(x, y, thresholds)
            end
        end
        self.grid = newGrid
    end
end

-- Generate terrain
function CellularAutomata:generate(width, height, iterations, thresholds)
    self:initialize(width, height)
    self:applyRules(iterations, thresholds)
    return self.grid
end

return CellularAutomata
