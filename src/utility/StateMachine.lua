--[[
	Copied from CS50g Mario
]]

StateMachine = Class{}

function StateMachine:init(states)
	self.empty = {
		render = function() end,
		update = function() end,
		enter = function() end,
		exit = function() end
	}
	self.states = states or {} -- [name] -> [function that returns states]
	self.current = self.empty
end

function StateMachine:change(stateName, enterParams)
	assert(self.states[stateName]) -- state must exist!
	self.current:exit()
	self.current = self.states[stateName]()
	self.current:enter(enterParams)
end

function StateMachine:update(dt)
	self.current:update(dt)
end

function StateMachine:render()
	self.current:render()
end

function StateMachine:resize(w, h)
	if self.current and self.current.resize then
		self.current:resize(w, h)
	end
end

-- Forward input functions
function StateMachine:mousepressed(x, y, button)
    if self.current and self.current.mousepressed then
        self.current:mousepressed(x, y, button)
    end
end

function StateMachine:mousereleased(x, y, button)
	if self.current and self.current.mousereleased then
		self.current:mousereleased(x, y, button)
	end
end

function StateMachine:textinput(t)
    if self.current and self.current.textinput then
        self.current:textinput(t)
    end
end

function StateMachine:keypressed(key)
    if self.current and self.current.keypressed then
        self.current:keypressed(key)
    end
end

function StateMachine:wheelmoved(x, y)
	if self.current and self.current.wheelmoved then
		self.current:wheelmoved(x, y)
	end
end