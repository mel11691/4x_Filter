
local MovementSpeed = {
    double_speed = 2,
    half_speed = 0.5,
    normal_speed = 1,
    no_speed = 0
}

local rules = {
    YangRanges = {
        {min = 1, max = 25, speed = MovementSpeed.half_speed},
        {min = 26, max = 50, speed = MovementSpeed.normal_speed},
        {min = 51, max = 75, speed = MovementSpeed.double_speed},
        {min = 76, max = 100, speed = MovementSpeed.no_speed}
    },

    YinRanges = {
        {min = 23, max = 40, speed = MovementSpeed.no_speed}
    }
}

return rules


