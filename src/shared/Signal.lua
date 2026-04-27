--!strict
--[[
	Signal — Lightweight typed signal class.

	Why not a BindableEvent? BindableEvents serialize args and have non-trivial overhead.
	This is a pure-Lua signal — same API surface, faster, and lets us preserve table identities.
]]

local Signal = {}
Signal.__index = Signal

export type Connection = {
	Disconnect: (Connection) -> (),
	Connected: boolean,
}

local function freeRunnerThread()
	while true do
		local fn, args = coroutine.yield()
		fn(table.unpack(args, 1, args.n))
	end
end

local runnerThreadPool: { thread } = {}

local function acquireRunner(fn, args)
	local thread
	if #runnerThreadPool > 0 then
		thread = table.remove(runnerThreadPool)
	else
		thread = coroutine.create(freeRunnerThread)
		coroutine.resume(thread :: thread)
	end
	task.spawn(thread :: thread, fn, args)
	if coroutine.status(thread :: thread) == "suspended" then
		table.insert(runnerThreadPool, thread :: thread)
	end
end

function Signal.new()
	local self = setmetatable({
		_handlers = {},
	}, Signal)
	return self
end

function Signal:Connect(handler: (...any) -> ()): Connection
	local connection = {
		Connected = true,
		_handler = handler,
		_signal = self,
	}

	function connection:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		local handlers = self._signal._handlers
		for i, c in ipairs(handlers) do
			if c == self then
				table.remove(handlers, i)
				break
			end
		end
	end

	table.insert(self._handlers, connection)
	return connection :: any
end

function Signal:Once(handler: (...any) -> ()): Connection
	local conn
	conn = self:Connect(function(...)
		conn:Disconnect()
		handler(...)
	end)
	return conn
end

function Signal:Fire(...)
	local args = table.pack(...)
	local snapshot = table.clone(self._handlers)
	for _, conn in ipairs(snapshot) do
		if conn.Connected then
			acquireRunner(conn._handler, args)
		end
	end
end

function Signal:Wait(): ...any
	local thread = coroutine.running()
	local conn
	conn = self:Connect(function(...)
		conn:Disconnect()
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:Destroy()
	for _, conn in ipairs(self._handlers) do
		conn.Connected = false
	end
	table.clear(self._handlers)
end

return Signal
