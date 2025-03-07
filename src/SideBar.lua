SideBar = Class{}

function SideBar:init()
    self.x = WindowWidth - 300
    self.y = 0
    self.width = 300
    self.height = WindowHeight

    self.filter1 = Filter(WindowWidth - 280, WindowHeight / 3, 260, 120, self)

    self.filters = {
        self.filter1,
    }
    self.selectedFilter = self.filter1
end

function SideBar:update(dt, mouseX, mouseY)
    self.filter1:update(dt, mouseX, mouseY)
end

function SideBar:mousepressed(x, y, button)
    self.filter1:mousepressed(x, y, button)
end

function SideBar:mousereleased(x, y, button)
    self.filter1:mousereleased(x, y, button)
end

function SideBar:keypressed(key)
    self.filter1:keypressed(key)
end

function SideBar:textinput(t)
    self.filter1:textinput(t)
end

function SideBar:render()
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)

    self.filter1:render()
end