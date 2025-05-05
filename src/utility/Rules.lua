

MovementSpeed = {
    double_speed = 2,
    --normal speed not generally used because it's default
    normal_speed = 1,
    half_speed = 0.5,
    no_speed = .1
}

local stopMin = math.random(1, 70)
local slowMax = math.min(math.min(math.random(stopMin + 20, 100), stopMin + 50), 100)

local stopMax = math.floor((slowMax - stopMin) / 2 + stopMin + math.random(-10, 10))
local slowMin = stopMax + 1



local boostMin, boostMax
if stopMin > 40 then
    boostMax = math.random(20,stopMin - 1)
    boostMin = math.random(1, boostMax - 20)
else
    boostMin = math.random(slowMax + 1, 91)
    boostMax = math.random(boostMin + 9, 100)
end

local yinMin = math.random(2, 93)
local yinMax = yinMin + 6

-- Playstate assumes that no_speed comes before half_speed
local rules = {
    YangRanges = {
        {min = stopMin, max = stopMax, speed = MovementSpeed.no_speed},
        {min = slowMin, max = slowMax, speed = MovementSpeed.half_speed},
        {min = boostMin, max = boostMax, speed = MovementSpeed.double_speed}
    },

    YinRanges = {
        {min = yinMin, max = yinMax, speed = MovementSpeed.half_speed}
    }
}

return rules



