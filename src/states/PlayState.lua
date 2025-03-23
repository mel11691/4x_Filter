PlayState = Class{__includes = BaseState}

function PlayState:init()
    self.turn = 1

    self.sideBar = SideBar()
    self.map = Map(self.sideBar)

    -- Assign sidebar inputs to map after both exist (Not Needed?)
    --self.map.upperInput = self.sideBar.upperInput
    --self.map.lowerInput = self.sideBar.lowerInput

    -- put camera in center of map
    self.camX = MAP_WIDTH / 2 - WindowWidth / 2
    self.camY = MAP_HEIGHT / 2 - WindowHeight / 2

    self.player = Player(self.camX + WindowWidth / 2, self.camY + WindowHeight / 2, PLAYER_SIZE)
    
    self.startButton = Button(10, WindowHeight - 75, 150, 50, 'Start', function()
        self.player.start = true
        self.turn = self.turn + 1
    end)

    self.timeline = Timeline(WindowWidth * 0.15, WindowHeight - 60, WindowWidth * 0.65, 20)
end


function PlayState:update(dt)

    -- translate mouse position to camera
    local mouseX, mouseY = love.mouse.getPosition()
    -- translate mouse position to camera
    self.mouseX = mouseX + self.camX
    self.mouseY = mouseY + self.camY

    self.map:update(dt, self.mouseX, self.mouseY)
    self.player:update(dt)
    self:updateCamera(dt)

    self.sideBar:update(dt, mouseX, mouseY)
    self.timeline:update(dt, mouseX, mouseY)
    self.startButton:update(dt, mouseX, mouseY)
end

function PlayState:resize(w, h)
    self.sideBar.x = w - 300
    self.sideBar.height = h
    self.sideBar:resize(w, h)

    self.timeline.x = w * 0.15
    self.timeline.y = h - 60
    self.timeline.width = w * 0.65
    self.timeline:resize(w, h)


    self.startButton.x = 10
    self.startButton.y = WindowHeight - 75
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
    self.sideBar:mousepressed(x, y, button)
    self.player:mousepressed(self.mouseX, self.mouseY, button)
    self.startButton:mousepressed(x, y, button)
    self.timeline:mousepressed(x, y, button)
end

function PlayState:mousereleased(x, y, button)
    self.sideBar:mousereleased(x, y, button)
    self.timeline:mousereleased(x, y, button)
end

function PlayState:keypressed(key)
    self.sideBar:keypressed(key)
    self.timeline:keypressed(key)
end

function PlayState:textinput(t)
    self.sideBar:textinput(t)
end

function PlayState:wheelmoved(x, y)
    self.sideBar:wheelmoved(x, y)
end

function PlayState:render()
    --camera
    love.graphics.translate(-math.floor(self.camX), -math.floor(self.camY))

    self.map:render(self.camX, self.camY)

    if self.player.path then
        self.player.path:render()
    end
    self.player:render()

    -- Reset camera
    love.graphics.origin()

    self.sideBar:render()

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", 40, WindowHeight - 150, 65, 50)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("line", 40, WindowHeight - 150, 65, 50)
    love.graphics.setColor(.1, .1, 1, 1)
    love.graphics.setFont(gFonts['large'])
    love.graphics.printf(string.format(self.turn), 40, WindowHeight - 145, 65, 'center')
    self.startButton:render()
    self.timeline:render()
end