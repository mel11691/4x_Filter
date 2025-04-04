AStar = Class{}

function AStar:findPath(startX, startY, targetX, targetY, map)
    local openSet = {}
    local closedSet = {}
    local cameFrom = {}

    local gScore = {}
    local fScore = {}

    local startNode = {}
    local targetNode = {}
    startNode.x, startNode.y = self:pixelToNode(startX, startY)
    targetNode.x, targetNode.y = self:pixelToNode(targetX, targetY)
    print("Start Node:", startNode.x, startNode.y)
    print("Target Node:", targetNode.x, targetNode.y)

    gScore[startNode] = 0
    fScore[startNode] = self:heuristic(startNode, targetNode)

    table.insert(openSet, startNode)

    while #openSet > 0 do
        table.sort(openSet, function(a, b)
            return (fScore[a] or math.huge) < (fScore[b] or math.huge)
        end)
        local current = table.remove(openSet, 1)

        logToFile("Current Node: X " .. current.x .. " Y " .. current.y)

        if current.x == targetNode.x and current.y == targetNode.y then
            print("Path found2!")
            return self:reconstructPath(cameFrom, current)
        end

        table.insert(closedSet, current)

        for _, neighbor in ipairs(self:getNeighbors(current)) do
            if not self:isInSet(closedSet, neighbor) then
                local tentativeGScore = gScore[current] + self:getCost(current, neighbor, map)
                logToFile("Neighbor: X " .. neighbor.x .. ' Y '.. neighbor.y .. " Tentative GScore: " .. tentativeGScore)

                if not self:isInSet(openSet, neighbor) or tentativeGScore < (gScore[neighbor] or math.huge) then
                    cameFrom[neighbor] = current
                    gScore[neighbor] = tentativeGScore
                    fScore[neighbor] = gScore[neighbor] + self:heuristic(neighbor, targetNode)

                    if not self:isInSet(openSet, neighbor) then
                        logToFile("Adding to openSet: X " .. neighbor.x .. " Y " .. neighbor.y)
                        table.insert(openSet, neighbor)
                    end
                end
            end
        end
    end

    print("No path found2.")
    return nil
end

function AStar:heuristic(node, target)
    -- Use Manhattan distance as the heuristic
    local distance = math.abs(node.x - target.x) + math.abs(node.y - target.y)
    return distance / 1.5 -- Adjust the heuristic to account for movement speed (1.5 is a scaling factor)
end

function AStar:getNeighbors(node)
    local neighbors = {}
    local directions = {
        {x = 0, y = -1}, -- Up
        {x = 0, y = 1},  -- Down
        {x = -1, y = 0}, -- Left
        {x = 1, y = 0}   -- Right
    }

    for _, dir in ipairs(directions) do
        local neighborX = node.x + dir.x
        local neighborY = node.y + dir.y

        -- Ensure the neighbor is within bounds
        local tileX, tileY = self:nodeToTile(neighborX, neighborY)
        if tileX >= 0 and tileX < MAP_WIDTH / TILE_SIZE and
           tileY >= 0 and tileY < MAP_HEIGHT / TILE_SIZE then
            table.insert(neighbors, {x = neighborX, y = neighborY})
        end
    end

    return neighbors
end

function AStar:getCost(current, neighbor, map)
    local tileX, tileY = self:nodeToTile(neighbor.x, neighbor.y)
    local tile = map.tiles[tileY][tileX]
    if not tile then
        return math.huge -- Impassable tile
    end

    -- Determine movement speed based on Rules
    local speed = 1
    for _, rule in ipairs(Rules.YangRanges) do
        if tile.yang and tile.yang >= rule.min and tile.yang <= rule.max then
            speed = rule.speed
            break
        end
    end

    for _, rule in ipairs(Rules.YinRanges) do
        if tile.yin and tile.yin >= rule.min and tile.yin <= rule.max then
            speed = rule.speed * speed -- Combine speeds if both Yang and Yin rules apply
            break
        end
    end

    return 1 / speed -- Lower speed means higher cost
end

function AStar:isInSet(set, node)
    for _, n in ipairs(set) do
        if n.x == node.x and n.y == node.y then
            return true
        end
    end
    return false
end

function AStar:reconstructPath(cameFrom, current)
    local path = {current}
    while cameFrom[current] do
        current = cameFrom[current]
        local tile = {x = current.x * NODE_SIZE, y = current.y * NODE_SIZE}
        table.insert(path, 1, tile)
    end
    return path
end

function AStar:pixelToNode(x, y)
    return math.floor(x / TILE_SIZE / 2), math.floor(y / TILE_SIZE / 2)
end

function AStar:nodeToTile(nx, ny)
    return nx * 2, ny * 2
end

function AStar:isCloseEnough(node, targetX, targetY)
    local tileX, tileY = self:nodeToTile(node.x, node.y)
    return targetX >= tileX and targetX < tileX + 2 and
           targetY >= tileY and targetY < tileY + 2
end


--[[function AStar:drawPath(path, tileSize)
    for _, node in ipairs(path) do
        love.graphics.rectangle('fill', node.x * tileSize, node.y * tileSize, tileSize, tileSize)
    end
end]]