-- Made with GitHub Copilot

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

-- Calculate the largest difference between a cell and its neighbors
function CellularAutomata:maxNeighborDifference(x, y)
    local value = self.grid[y][x]
    local maxDiff = 0

    for dy = -1, 1 do
        for dx = -1, 1 do
            if not (dx == 0 and dy == 0) then -- Ignore self
                local nx, ny = x + dx, y + dy
                if nx > 0 and nx <= self.width and ny > 0 and ny <= self.height then
                    local neighborValue = self.grid[ny][nx]
                    local diff = math.abs(value - neighborValue)
                    if diff > maxDiff then
                        maxDiff = diff
                    end
                end
            end
        end
    end

    return maxDiff
end

-- Adjust the tile value based on the difference from neighbors
function CellularAutomata:adjustTileValue(x, y, threshold)
    local value = self.grid[y][x]
    local maxDiff = self:maxNeighborDifference(x, y)

    -- If the difference exceeds the threshold, apply a random flip
    if maxDiff >= threshold then
        local flipAmount = (math.random(0, 1) == 0) and 25 or 60  -- Randomly pick 25 or 60 flip amount
        value = value + ((math.random(0, 1) == 0) and -flipAmount or flipAmount)
    else
        -- If no threshold is exceeded, apply slight smoothing
        value = value + math.floor((math.random() - 0.5) * 5)
    end

    -- Ensure value remains in the range of 0 to 100
    return math.max(0, math.min(100, value))
end

-- Apply Cellular Automata rules to the grid
function CellularAutomata:applyRules(iterations, threshold)
    for _ = 1, iterations do
        local newGrid = {}
        for y = 1, self.height do
            newGrid[y] = {}
            for x = 1, self.width do
                -- Adjust each tile's value based on neighbor differences
                newGrid[y][x] = self:adjustTileValue(x, y, threshold)
            end
        end
        self.grid = newGrid
    end
end

-- Generate terrain
function CellularAutomata:generate(width, height, iterations, threshold)
    self:initialize(width, height)
    self:applyRules(iterations, threshold)
    return self.grid
end
