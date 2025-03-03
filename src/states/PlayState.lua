PlayState = Class{__includes = BaseState}

function PlayState:init()
    self.map = Map()
    self.camX = MAP_WIDTH / 2 - WindowWidth / 2
    self.camY = MAP_HEIGHT / 2 - WindowHeight / 2
    self.lowerInputBox = InputBox(WindowWidth - 250, WindowHeight / 3, 40, 24)
    self.upperInputBox = InputBox(WindowWidth - 150, WindowHeight / 3, 40, 24)
end

function PlayState:update(dt)

    -- translate mouse position to camera
    local mouseX, mouseY = love.mouse.getPosition()
    self.mouseX = mouseX + self.camX
    self.mouseY = mouseY + self.camY

    self.map:update(dt, self.mouseX, self.mouseY)
    self:updateCamera(dt)
end

function PlayState:updateCamera(dt)
    if love.keyboard.isDown('w') then
        self.camY = math.max(0, self.camY - CAMERA_SCROLL_SPEED * dt)
    elseif love.keyboard.isDown('s') then
        self.camY = math.min(MAP_HEIGHT - WindowHeight, self.camY + CAMERA_SCROLL_SPEED * dt)
    end

    if love.keyboard.isDown('a') then
        self.camX = math.max(0, self.camX - CAMERA_SCROLL_SPEED * dt)
    elseif love.keyboard.isDown('d') then
        self.camX = math.min(MAP_WIDTH - WindowWidth, self.camX + CAMERA_SCROLL_SPEED * dt)
    end
end

function PlayState:mousepressed(x, y, button)
    self.lowerInputBox:mousepressed(x, y, button)
    self.upperInputBox:mousepressed(x, y, button)
end

function PlayState:keypressed(key)
    self.lowerInputBox:keypressed(key)
    self.upperInputBox:keypressed(key)
end

function PlayState:textinput(t)
    self.lowerInputBox:textinput(t)
    self.upperInputBox:textinput(t)
end

function PlayState:render()
    --camera
    love.graphics.translate(-self.camX, -self.camY)

    self.map:render()

    -- Reset camera
    love.graphics.origin()

    self.lowerInputBox:render()
    self.upperInputBox:render()

    love.graphics.setColor(.5, .5, .5, .5)
    love.graphics.rectangle('fill', WindowWidth - 300, 0, 300, WindowHeight)
end