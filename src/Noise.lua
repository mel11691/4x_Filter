--Made with ChatGPT

-- 0 Indexed


Noise = Class{}

function Noise:generateGrid(width, height, scale)
    local grid = {}
    for y = 0, height do
        grid[y] = {}
        for x = 0, width do
            grid[y][x] = love.math.random()
        end
    end
    return grid
end

function Noise:interpolate(a, b, t)
    return a * (1 - t) + b * t -- Linear interpolation (LERP)
end

function Noise:getValueNoise(grid, x, y, width, height)
    local x0 = math.floor(x)
    local x1 = x0 + 1
    local y0 = math.floor(y)
    local y1 = y0 + 1

    local sx = x - x0
    local sy = y - y0

    local n0 = self:interpolate(grid[y0 % height][x0 % width], grid[y0 % height][x1 % width], sx)
    local n1 = self:interpolate(grid[y1 % height][x0 % width], grid[y1 % height][x1 % width], sx)
    return self:interpolate(n0, n1, sy)
end

function Noise:generateNoiseMap(width, height, scale)
    local grid = self:generateGrid(width, height)
    local noiseMap = {}

    for y = 0, height - 1 do
        noiseMap[y] = {}
        for x = 0, width - 1 do
            noiseMap[y][x] = math.floor(self:getValueNoise(grid, x * scale, y * scale, width, height) * 100)
        end
    end
    return noiseMap
end

return Noise
