

MovementSpeed = {
    double_speed = 2,
    normal_speed = 1,
    half_speed = 0.5,
    no_speed = .1
}

local mireMin = math.random(1, 70)
local mireMax = math.min(math.max(math.random(mireMin + 20, 100), mireMin + 50), 100)


local boostMin, boostMax
if mireMin > 50 then
    boostMin = math.random(1, mireMin - 20)
    boostMax = math.random(boostMin + 20, mireMin - 1)
else
    boostMin = math.random(51, 80)
    boostMax = math.random(boostMin + 20, 100)
end


local rules = {
    YangRanges = {
        {min = mireMin, max = (mireMax - mireMin) / 2 + mireMin, speed = MovementSpeed.no_speed},
        {min = (mireMax - mireMin) / 2 + mireMin + 1, max = mireMax, speed = MovementSpeed.half_speed},
        {min = boostMin, max = boostMax, speed = MovementSpeed.double_speed}
    },

    YinRanges = {
        {min = 30, max = 39, speed = MovementSpeed.no_speed}
    }
}

print('Yang ranges:')
for _, range in ipairs(rules.YangRanges) do
    print(string.format('Min: %d, Max: %d, Speed: %.1f', range.min, range.max, range.speed))
end

return rules



