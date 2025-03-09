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

gFonts = {
    ['small'] = love.graphics.newFont('fonts/font.ttf', 8),
    ['medium'] = love.graphics.newFont('fonts/font.ttf', 16),
    ['large'] = love.graphics.newFont('fonts/font.ttf', 32),
    ['title'] = love.graphics.newFont('fonts/ArcadeAlternate.ttf', 32)
}