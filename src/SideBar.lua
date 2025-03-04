SideBar = Class{}

function SideBar:init()
    self.x = WindowWidth - 300
    self.y = 0
    self.width = 300
    self.height = WindowHeight

    self.lowerInput = 0
    self.upperInput = 0
    self.lowerInputBox = InputBox(WindowWidth - 250, WindowHeight / 3, 40, 24, function(text)
        self.lowerInput = tonumber(text)
    end)
    self.upperInputBox = InputBox(WindowWidth - 250, WindowHeight / 3 + 50, 40, 24, function(text)
        self.upperInput = tonumber(text)
    end)
end

function SideBar:mousepressed(x, y, button)
    self.lowerInputBox:mousepressed(x, y, button)
    self.upperInputBox:mousepressed(x, y, button)
end

function SideBar:keypressed(key)
    self.lowerInputBox:keypressed(key)
    self.upperInputBox:keypressed(key)
end

function SideBar:textinput(t)
    self.lowerInputBox:textinput(t)
    self.upperInputBox:textinput(t)
end

function SideBar:render()
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.rectangle('fill', self.x, self.y , self.width, self.height)

    self.lowerInputBox:render()
    self.upperInputBox:render()
end