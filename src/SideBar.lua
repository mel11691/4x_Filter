SideBar = Class{}

function SideBar:init()
    self.x = WindowWidth - 300
    self.y = 0
    self.width = 300
    self.height = WindowHeight

    self.filters = {}
    self.scrollOffset = 0
    self.maxScrollOffset = 0

    self.filters[1] = Filter(WindowWidth - 280, WindowHeight * 0.1, 260, 140, self)
    self.selectedFilter = self.filters[1]
    self:updateScrollLimits()
    
    self.addButton = Button(WindowWidth - 280, WindowHeight - 50, 260, 40, "Add Filter", function()
        local newFilter = Filter(WindowWidth - 280, WindowHeight * 0.1 + (#self.filters * 175), 260, 140, self)
        table.insert(self.filters, newFilter)
        self:updateScrollLimits()
    end)

    self.instructions = Button(WindowWidth - 120, 10, 100, 40, "Instructions", function()
        self.closeButton = Button(WindowWidth - 80, 60, 20, 20, 'X', function()
            self.closeButton = nil
            self.viewInstructions = false
        end)
        self.viewInstructions = true
    end)
end

function SideBar:updateScrollLimits()
    self.maxScrollOffset = math.max(0, (#self.filters - 2) * 175)
end

function SideBar:moveFiltersUp()
    for i, filter in ipairs(self.filters) do
        filter.y = WindowHeight * 0.1 + (i - 1) * 175 - self.scrollOffset
        filter.x = WindowWidth - 280
    end
end

function SideBar:removeFilter(filter)
    for i, f in ipairs(self.filters) do
        if f == filter then
            table.remove(self.filters, i)
            break
        end
    end
    self:updateScrollLimits()
    self:moveFiltersUp()
end

function SideBar:update(dt, mouseX, mouseY)
    self.mouseX = mouseX
    self.mouseY = mouseY
    self.addButton:update(dt, mouseX, mouseY)
    for _, filter in ipairs(self.filters) do
        filter:update(dt, mouseX, mouseY)
    end
    self.instructions:update(dt, mouseX, mouseY)
    if self.viewInstructions and self.closeButton then
        self.closeButton:update(dt, mouseX, mouseY)
    end
end

function SideBar:resize(w, h)
    self.x = w - 300
    self.y = 0
    self.width = 300
    self.height = h
    self:moveFiltersUp()

    --FILTERS ALREADY CHANGE POSITION ON RESIZE

    self.addButton.x = w - 280
    self.addButton.y = h - 50
    self.instructions.x = w - 120
    self.instructions.y = 10
end

function SideBar:mousepressed(x, y, button)
    if not self.addButton:mousepressed(x, y, button) then
        for _, filter in ipairs(self.filters) do
            filter:mousepressed(x, y, button)
        end
    end
    self.instructions:mousepressed(x, y, button)
    if self.viewInstructions and self.closeButton then
        self.closeButton:mousepressed(x, y, button)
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

function SideBar:wheelmoved(x, y)
if self.mouseX >= self.x and self.mouseX <= self.x + self.width and self.mouseY >= self.y and self.mouseY <= self.y + self.height then
    self.scrollOffset = math.max(0, math.min(self.maxScrollOffset, self.scrollOffset - y * 20))
    self:moveFiltersUp()
end
end

function SideBar:render()
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
    for _, filter in ipairs(self.filters) do
        filter:render()
    end

    -- Render scroll bar
    if #self.filters > 2 then
        local scrollBarHeight = self.height * (self.height / (self.height + self.maxScrollOffset))
        local scrollBarY = self.y + (self.scrollOffset / self.maxScrollOffset) * (self.height - scrollBarHeight)
        love.graphics.setColor(0.7, 0.7, 0.7, 1)
        love.graphics.rectangle('fill', self.x + self.width - 10, scrollBarY, 10, scrollBarHeight)
    end

    love.graphics.setColor(1, 1, 1, 1)
    self.addButton:render()
    love.graphics.setColor(1, 1, 1, 1)
    self.instructions:render()
    
    --If you change here, change in StartState.lua too 
end