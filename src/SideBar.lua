SideBar = Class{}

function SideBar:init()
    self.x = WindowWidth - 300
    self.y = 0
    self.width = 300
    self.height = WindowHeight

    self.yangFilter = Filter(WindowWidth - 280, WindowHeight / 3, 260, 100, self)
end

function SideBar:update(dt, mouseX, mouseY)
    self.yangFilter:update(dt, mouseX, mouseY)
end

function SideBar:mousepressed(x, y, button)
    self.yangFilter:mousepressed(x, y, button)
end

function SideBar:mousereleased(x, y, button)
    self.yangFilter:mousereleased(x, y, button)
end

function SideBar:keypressed(key)
    self.yangFilter:keypressed(key)
end

function SideBar:textinput(t)
    self.yangFilter:textinput(t)
end

function SideBar:render()
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)

    self.yangFilter:render()
end