-- TO DO: separate tooltip from Tile class

ToolTip = Class{}

function ToolTip:init(x, y, width, height, message)
    self.message = message
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    
end

function ToolTip:update(dt)
end


function ToolTip:render()
    love.graphics.setColor(.5, .5, .5, 0.5)
    love.graphics.rectangle('fill', self.x, self.y , POPUP_WIDTH, POPUP_HEIGHT)

    --callback arg
    self.message()
end