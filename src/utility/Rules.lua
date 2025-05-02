

MovementSpeed = {
    double_speed = 2,
    normal_speed = 1,
    half_speed = 0.5,
    no_speed = .1
}

local mireMin = math.random(1, 70)
local mireMax = math.min(math.min(math.random(mireMin + 20, 100), mireMin + 50), 100)


local boostMin, boostMax
if mireMin > 40 then
    boostMax = math.random(20, mireMin - 1)
    boostMin = math.random(1, boostMax - 20)
else
    boostMin = math.random(mireMax + 1, 91)
    boostMax = math.random(boostMin + 9, 100)
end

local yinMin = math.random(0, 90)
local yinMax = yinMin + 8

-- Playstate assumes that no_speed comes before half_speed
local rules = {
    YangRanges = {
        {min = mireMin, max = math.floor((mireMax - mireMin) / 2 + mireMin), speed = MovementSpeed.no_speed},
        {min = math.floor((mireMax - mireMin) / 2 + mireMin) + 1, max = mireMax, speed = MovementSpeed.half_speed},
        {min = boostMin, max = boostMax, speed = MovementSpeed.double_speed}
    },

    YinRanges = {
        {min = yinMin, max = yinMax, speed = MovementSpeed.no_speed}
    }
}

print('Yang ranges:')
for _, range in ipairs(rules.YangRanges) do
    print(string.format('Min: %d, Max: %d, Speed: %.1f', range.min, range.max, range.speed))
end

return rules



