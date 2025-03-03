PlayState = Class{__includes = BaseState}

function PlayState:init()
    self.map = Map()
    self.camX = MAP_WIDTH / 2 - WindowWidth / 2
    self.camY = MAP_HEIGHT / 2 - WindowHeight / 2
end

function PlayState:update(dt)
    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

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

function PlayState:render()
    --camera
    love.graphics.translate(-self.camX, -self.camY)

    self.map:render()

    -- Reset camera
    love.graphics.origin()

    love.graphics.setColor(1, 0, 1, 1)
    love.graphics.setFont(gFonts['large'])
    love.graphics.printf('Play State', 0, WindowHeight / 2 - 100, WindowWidth, 'center')
end