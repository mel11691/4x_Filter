
MovementSpeed = {
    double_speed = 2,
    normal_speed = 1,
    half_speed = 0.5,
    no_speed = .03
}

local rules = {
    YangRanges = {
        {min = 1, max = 25, speed = MovementSpeed.no_speed},
        {min = 26, max = 50, speed = MovementSpeed.half_speed},
        {min = 51, max = 75, speed = MovementSpeed.normal_speed},
        {min = 76, max = 100, speed = MovementSpeed.double_speed}
    },

    YinRanges = {
        {min = 30, max = 39, speed = MovementSpeed.no_speed}
    }
}

return rules

-- AStar:hueristic might need to be adjusted, it assumes a max speed of 2


