SideBar = Class{}

function SideBar:init()
    self.x = WindowWidth - 300
    self.y = 0
    self.width = 300
    self.height = WindowHeight

    self.filters = {}

    self.addButton = Button(WindowWidth - 280, WindowHeight - 50, 260, 40, "Add Filter", function()
        local newFilter = Filter(WindowWidth - 280, WindowHeight / 6 + (#self.filters * 175), 260, 140, self)
        table.insert(self.filters, newFilter)
    end)

    self.filters[1] = Filter(WindowWidth - 280, WindowHeight / 6, 260, 140, self)
    self.selectedFilter = self.filters[1]
end

function SideBar:moveFiltersUp()
    for i, filter in ipairs(self.filters) do
        filter.y = WindowHeight / 6 + (i - 1) * 150
    end
end

function SideBar:removeFilter(filter)
    for i, f in ipairs(self.filters) do
        if f == filter then
            table.remove(self.filters, i)
            break
        end
    end
    self:moveFiltersUp()
end

function SideBar:update(dt, mouseX, mouseY)
    self.addButton:update(dt, mouseX, mouseY)
    for _, filter in ipairs(self.filters) do
        filter:update(dt, mouseX, mouseY)
    end
end

function SideBar:mousepressed(x, y, button)
    self.addButton:mousepressed(x, y, button)
    for _, filter in ipairs(self.filters) do
        filter:mousepressed(x, y, button)
    end
end

function SideBar:mousereleased(x, y, button)
    for _, filter in ipairs(self.filters) do
        filter:mousereleased(x, y, button)
    end
end

function SideBar:keypressed(key)
    for _, filter in ipairs(self.filters) do
        filter:keypressed(key)
    end
end

function SideBar:textinput(t)
    for _, filter in ipairs(self.filters) do
        filter:textinput(t)
    end
end

function SideBar:render()
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)

    self.addButton:render()
    for _, filter in ipairs(self.filters) do
        filter:render()
    end
end