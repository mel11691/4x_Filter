Class = require 'lib/class'


-- utility
require 'src/constants'
require 'src/StateMachine'
require 'src/Noise'
require 'src/CellularAutomata'

-- game states
require 'src/states/BaseState'
require 'src/states/PlayState'
require 'src/states/StartState'

--Objects
require 'src/Button'
require 'src/Map'
require 'src/Tile'
require 'src/ToolTip'
require 'src/InputBox'
require 'src/SideBar'
require 'src/Slider'
require 'src/Filter'
require 'src/Dropdown'
require 'src/ToggleButton'
require 'src/Player'
require 'src/PlayerPath'
require 'src/Timeline'

gFonts = {
    ['small'] = love.graphics.newFont(12),
    ['medium'] = love.graphics.newFont(16),
    ['large'] = love.graphics.newFont(32),
    ['title'] = love.graphics.newFont(32)
}