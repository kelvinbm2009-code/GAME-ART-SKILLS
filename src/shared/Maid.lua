--!strict
--[[
	Maid — Cleanup helper.

	Tracks anything cleanup-able (RBXScriptConnections, instances, threads, callbacks)
	and tears them down in :Destroy(). Any task added with maid:Give can be removed
	or destroyed individually with maid:Remove(key).
]]

local Maid = {}
Maid.__index = Maid

export type Task =
	RBXScriptConnection
	| Instance
	| { Destroy: (any) -> () }
	| { Disconnect: (any) -> () }
	| thread
	| () -> ()

function Maid.new()
	return setmetatable({
		_tasks = {},
		_keyed = {},
	}, Maid)
end

local function cleanupTask(task_: any)
	if typeof(task_) == "RBXScriptConnection" then
		task_:Disconnect()
	elseif typeof(task_) == "Instance" then
		task_:Destroy()
	elseif type(task_) == "function" then
		task_()
	elseif type(task_) == "thread" then
		pcall(task.cancel, task_)
	elseif type(task_) == "table" then
		if typeof(task_.Destroy) == "function" then
			task_:Destroy()
		elseif typeof(task_.Disconnect) == "function" then
			task_:Disconnect()
		end
	end
end

function Maid:Give(taskItem: Task): Task
	table.insert(self._tasks, taskItem)
	return taskItem
end

function Maid:GiveKeyed(key: string, taskItem: Task): Task
	if self._keyed[key] then
		cleanupTask(self._keyed[key])
	end
	self._keyed[key] = taskItem
	return taskItem
end

function Maid:Remove(key: string)
	local taskItem = self._keyed[key]
	if taskItem then
		cleanupTask(taskItem)
		self._keyed[key] = nil
	end
end

function Maid:Destroy()
	for _, taskItem in ipairs(self._tasks) do
		cleanupTask(taskItem)
	end
	for _, taskItem in pairs(self._keyed) do
		cleanupTask(taskItem)
	end
	table.clear(self._tasks)
	table.clear(self._keyed)
end

return Maid
