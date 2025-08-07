PlayState = Class{__includes = BaseState}

function PlayState:init()
    self.turn = 1

    self.sideBar = SideBar()
    self.map = Map(self.sideBar)

    --set camera bottom left
    self.camX = 0
    self.camY = MAP_HEIGHT - WindowHeight
end

function PlayState:enter(params)
    self.level = params.level

    -- randomizes rules
    package.loaded['src.utility.Rules'] = nil
    self.rules = require 'src.utility.Rules'

    self.aStar = AStar(self.rules)

    self.player = Player(400, MAP_HEIGHT - 400, PLAYER_SIZE, self)

    self.scrolls = {}

    -- collects rules values for scrolls
    local noSpeedMin
    local halfSpeedMin, halfSpeedMax
    local boostMin, boostMax
    local yinMin, yinMax
    for _, range in ipairs(self.rules.YangRanges) do
        if range.speed == MovementSpeed.no_speed then
            noSpeedMin = range.min
        elseif range.speed == MovementSpeed.half_speed then
            halfSpeedMin = range.min
            halfSpeedMax = range.max
        elseif range.speed == MovementSpeed.double_speed then
            boostMin = range.min
            boostMax = range.max
        end
    end

    for _, range in ipairs(self.rules.YinRanges) do
        if range.speed == MovementSpeed.half_speed then
            yinMin = range.min
            yinMax = range.max
        end
    end

    local mireMin = noSpeedMin
    local mireMax = halfSpeedMax

    local scrollsText = {
        'AVOID THE MIRE\n\n\nYang: ' .. mireMin .. ' - ' .. mireMax,

        'AVOID The stones of Yin\n\n\nYin: ' .. yinMin .. ' - ' .. yinMax,

        'Start your HASTE!\n\n\nYang: ' .. boostMin,

        'The precipice of your ALACRITY\n\n\nYang: ' .. boostMax,

        'You may want to venture into the SHALLOWS of the MIRE\n\n\nYang: ' .. halfSpeedMin,
    }


    --intro scroll
    self.scrolls[1] = Button(500, MAP_HEIGHT - 500, 55, 65, 'Scroll', function()
        self.scrolls[1].selected = true
        self.scrolls[1].metaText = scrollsText[1]
        self.closeButton = Button(WindowWidth - 370, 50, 20, 20, 'X', function()
            self.scrolls[1].selected = false
            self.closeButton = nil
        end)
    end)
    self.scrolls[1].activated = false

    --other scrolls
    for i = 2, 5 do
        local x = math.random(1100, MAP_WIDTH - 600)
        local y = math.random(0, MAP_HEIGHT - 100)
        self.scrolls[i] = Button(x, y, 55, 65, 'Scroll', function()
            self.scrolls[i].selected = true
            -- in util/text
            self.scrolls[i].metaText = scrollsText[i]
            self.closeButton = Button(WindowWidth - 370, 50, 20, 20, 'X', function()
                self.scrolls[i].selected = false
                self.closeButton = nil
            end)
        end)
        self.scrolls[i].activated = false
    end

        self.goal = Goal(MAP_WIDTH - 500, 100, 80, 80, self.player)
        --self.goal = Goal(self.player.x + 100, self.player.y + 100, 80, 80, self.player)

    print('Yang ranges:')
    for _, range in ipairs(self.rules.YangRanges) do
    print(string.format('Min: %d, Max: %d, Speed: %.1f', range.min, range.max, range.speed))
    end

    print('Yin ranges:')
    for _, range in ipairs(self.rules.YinRanges) do
        print(string.format('Min: %d, Max: %d, Speed: %.1f', range.min, range.max, range.speed))
    end

    self.enemies = {}

    --self.enemies[1] = Enemy(self.camX + WindowWidth / 2 + 800, self.camY + WindowHeight / 2 - 800, PLAYER_SIZE, self)
    for i = 1, (self.level * 2 + 1) do
        local x = math.random(1200, MAP_WIDTH)
        local y = math.random(0, MAP_HEIGHT)
        self.enemies[i] = Enemy(x, y, PLAYER_SIZE, self)
    end

    self.timeline = Timeline(20, WindowHeight - 60, WindowWidth * 0.75, 20, self)

    self.playerCaught = false

end

function PlayState:update(dt)

    local mouseX, mouseY = love.mouse.getPosition()
    -- translate mouse position to camera
    self.mouseX = mouseX + self.camX
    self.mouseY = mouseY + self.camY

    -- for conflicts in player click and scroll click
    self.mouseOverPlayer = math.sqrt((self.mouseX - self.player.x) ^ 2 + (self.mouseY - self.player.y) ^ 2)

    self.map:update(dt, self.mouseX, self.mouseY, self.camX, self.camY)
    --logToFile('Update: ' .. love.timer.getTime())
    self.player:update(dt)

    if not self.goal.goalReached then
        for _, enemy in ipairs(self.enemies) do
            enemy:update(dt)
        end
    end
    if self.player.path then
        self.player.path:update(dt, self.mouseX, self.mouseY)
    end

    --Copilot came up with this logic to make sure scroll isn't active when mouse is over player
    for _, scroll in ipairs(self.scrolls) do
        scroll:update(dt, self.mouseX, self.mouseY)
        local closestX = math.max(scroll.x, math.min(self.player.x, scroll.x + scroll.width))
        local closestY = math.max(scroll.y, math.min(self.player.y, scroll.y + scroll.height))

        local dx = self.player.x - closestX
        local dy = self.player.y - closestY

        if (dx * dx + dy * dy) < (self.player.size * self.player.size) then
            scroll.activated = true
        end

        if self.mouseOverPlayer <= self.player.size * 2 then
            scroll.isHovering = false
        end
    end

    self.goal:update(dt)

    self:updateCamera(dt)

    
    if self.closeButton then
        self.closeButton:update(dt, mouseX, mouseY)
    end

    self.sideBar:update(dt, mouseX, mouseY)
    self.timeline:update(dt, mouseX, mouseY)

    if self.playerCaught then
        self.restartButton = Button(WindowWidth / 2 - 175, WindowHeight / 2, 200, 50, 'Fall', function()
            gStateMachine:change('play', {
                level = math.max(self.level - 1, 1),
            })
        end)
        self.restartButton:update(dt, mouseX, mouseY)
    end

    if self.goal.goalReached then
        self.nextLevelButton = Button(WindowWidth / 2 - 175, WindowHeight / 2, 200, 50, 'Next Level', function()
            gStateMachine:change('play', {
                level = self.level + 1,
            })
        end)
    end

    if self.nextLevelButton then
        self.nextLevelButton:update(dt, mouseX, mouseY)
    end
end

function PlayState:resize(w, h)
    self.sideBar.x = w - 300
    self.sideBar.height = h
    self.sideBar:resize(w, h)

    self.timeline.x = 20
    self.timeline.y = h - 60
    self.timeline.width = w * 0.75
    self.timeline:resize(w, h)

    if self.closeButton then
        self.closeButton.x = w - 370
        self.closeButton.y = 50
    end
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
    self.timeline:mousepressed(x, y, button)
    if self.player.path then
        self.player.path:mousepressed(self.mouseX, self.mouseY, button)
    end

    for _, scroll in ipairs(self.scrolls) do
        if self.mouseOverPlayer > self.player.size * 2 then
            scroll:mousepressed(self.mouseX, self.mouseY, button)
        end
    end

    if self.closeButton then
        self.closeButton:mousepressed(x, y, button)
    end

    if self.restartButton then
        self.restartButton:mousepressed(x, y, button)
    end

    if self.nextLevelButton then
        self.nextLevelButton:mousepressed(x, y, button)
    end
end

function PlayState:mousereleased(x, y, button)
    self.sideBar:mousereleased(x, y, button)
    self.timeline:mousereleased(x, y, button)
end

function PlayState:keypressed(key)
    self.sideBar:keypressed(key)
    self.timeline:keypressed(key)
    if self.player.path then
        self.player.path:keypressed(key)
    end
    if key == "space" then
        if self.timeline.startButton then
            self.timeline.startButton.callback()
        end
    end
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
    --logToFile('Render: ' .. love.timer.getTime())

    for _, scroll in ipairs(self.scrolls) do
        love.graphics.setColor(0.8, 0.52, 0.25, 1) -- Light brown color
        scroll:render()
    end

    if self.player.path then
        self.player.path:render()
    end
    self.player:render()
    for _, enemy in ipairs(self.enemies) do
        enemy:render()
    end

    self.goal:render()

    -- Reset camera
    love.graphics.origin()



    self.sideBar:render()
    self.timeline:render()

    for _, scroll in ipairs(self.scrolls) do
        if scroll.selected then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.rectangle('fill', 40, 40, WindowWidth - 380, WindowHeight - 120)
            love.graphics.setColor(0, 0, 0, 1)
            love.graphics.rectangle('line', 40, 40, WindowWidth - 380, WindowHeight - 120)
            love.graphics.setFont(gFonts['medium'])
            love.graphics.printf(scroll.metaText, 40, WindowHeight / 2 - 150, WindowWidth - 380, 'center')
        end
    end

    if self.closeButton then
        love.graphics.setColor(1, 0, 0, 1)
        self.closeButton:render()
    end


    if self.nextLevelButton then
        love.graphics.setColor(0, 1, 0, 1)
        self.nextLevelButton:render()
    end

    if self.playerCaught then
        love.graphics.setColor(1, 0, 0, 1)
        self.restartButton:render()
        love.graphics.setFont(gFonts['large'])
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.printf("Enemy caught you! Go back one Plane.", 0, 50, WindowWidth - 75, 'center')
    end

    love.graphics.setFont(gFonts['large'])
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.printf('Level: ' .. self.level, 0, 10, WindowWidth - 75, 'center')

    -- Change instructions in StartState if changed here
    if self.sideBar.viewInstructions then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle('fill', 40, 40, WindowWidth - 80, WindowHeight - 80)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle('line', 40, 40, WindowWidth - 80, WindowHeight - 80)
        love.graphics.setFont(gFonts['medium'])
        love.graphics.printf(
            [[
            If on Mac, go fullscreen with bottom right button, not the Go Fullscreen button.

            Click the PLAYER and then the map to set out a PATH. Click the PLAYER again to reset the PATH.
            
            
            Click on the WAYPOINT on the PATH to add another WAYPOINT. While the WAYPOINT is selected, hit delete to delete it.


            Hit START to start the simulation. The PLAYER will follow the PATH you set out.


            Move the camera with WASD.


            Activate the SCROLLS by having the PLAYER touch them. The SCROLLS will give you knowledge.


            Use your knowledge to filter the world, by YANG, and by YIN.


            Reach your ENLIGHTMENT by going to the top right.

            
            Avoid the little RED men!
            ]],
            0, 200, WindowWidth, 'left')
    end

    if self.sideBar.closeButton then
        love.graphics.setColor(1, 0, 0, 1)
        self.sideBar.closeButton:render()
    end
end