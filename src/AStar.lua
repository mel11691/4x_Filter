AStar = Class{}

function AStar:init(map)
    self.map = map
end

function AStar:findPath(startX, startY, targetX, targetY, map)
    local openSet = {}
    local closedSet = {}
    local cameFrom = {}

    local gScore = {}
    local fScore = {}

    -- Initialize the start node
    local startNode = {x = startX / TILE_SIZE, y = startY / TILE_SIZE}
    local targetNode = {x = targetX / TILE_SIZE, y = targetY / TILE_SIZE}

    gScore[startNode] = 0
    fScore[startNode] = self:heuristic(startNode, targetNode)

    table.insert(openSet, startNode)

    while #openSet > 0 do
        -- Sort openSet by fScore and get the node with the lowest fScore
        table.sort(openSet, function(a, b)
            return (fScore[a] or math.huge) < (fScore[b] or math.huge)
        end)
        local current = table.remove(openSet, 1)

        -- If we reached the target, reconstruct the path
        if current.x == targetNode.x and current.y == targetNode.y then
            return self:reconstructPath(cameFrom, current)
        end

        table.insert(closedSet, current)

        -- Check neighbors
        for _, neighbor in ipairs(self:getNeighbors(current)) do
            if not self:isInSet(closedSet, neighbor) then
                local tentativeGScore = gScore[current] + self:getCost(current, neighbor, map)

                if not self:isInSet(openSet, neighbor) or tentativeGScore < (gScore[neighbor] or math.huge) then
                    cameFrom[neighbor] = current
                    gScore[neighbor] = tentativeGScore
                    fScore[neighbor] = gScore[neighbor] + self:heuristic(neighbor, targetNode)

                    if not self:isInSet(openSet, neighbor) then
                        table.insert(openSet, neighbor)
                    end
                end
            end
        end
    end

    -- Return nil if no path is found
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
        if neighborX >= 0 and neighborX < MAP_WIDTH / TILE_SIZE and
           neighborY >= 0 and neighborY < MAP_HEIGHT / TILE_SIZE then
            table.insert(neighbors, {x = neighborX, y = neighborY})
        end
    end

    return neighbors
end

function AStar:getCost(current, neighbor, map)
    local tile = map.tiles[neighbor.y][neighbor.x]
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
        table.insert(path, 1, current)
    end
    return path
end