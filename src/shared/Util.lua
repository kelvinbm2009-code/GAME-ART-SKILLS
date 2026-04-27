--!strict
--[[
	Util — Stateless helpers shared across server and client.
]]

local Util = {}

function Util.lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Util.clamp(x: number, min_: number, max_: number): number
	if x < min_ then
		return min_
	elseif x > max_ then
		return max_
	end
	return x
end

function Util.round(x: number, decimals: number?): number
	local mult = 10 ^ (decimals or 0)
	return math.floor(x * mult + 0.5) / mult
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

function Util.formatNumber(n: number): string
	if n < 1000 then
		return tostring(math.floor(n))
	end
	local idx = math.min(math.floor(math.log(n, 1000)), #SUFFIXES - 1)
	local scaled = n / (1000 ^ idx)
	if scaled >= 100 then
		return string.format("%.0f%s", scaled, SUFFIXES[idx + 1])
	elseif scaled >= 10 then
		return string.format("%.1f%s", scaled, SUFFIXES[idx + 1])
	end
	return string.format("%.2f%s", scaled, SUFFIXES[idx + 1])
end

function Util.formatTime(sec: number): string
	if sec >= 3600 then
		local h = math.floor(sec / 3600)
		local m = math.floor((sec % 3600) / 60)
		return string.format("%dh %dm", h, m)
	end
	local m = math.floor(sec / 60)
	local s = math.floor(sec % 60)
	return string.format("%d:%02d", m, s)
end

function Util.shallowCopy<T>(t: T): T
	local out = {}
	for k, v in pairs(t :: any) do
		(out :: any)[k] = v
	end
	return out :: any
end

function Util.deepCopy<T>(t: T): T
	if type(t) ~= "table" then
		return t
	end
	local out = {}
	for k, v in pairs(t :: any) do
		if type(v) == "table" then
			(out :: any)[k] = Util.deepCopy(v)
		else
			(out :: any)[k] = v
		end
	end
	return (out :: any) :: T
end

function Util.merge<T, U>(target: T, source: U): T
	for k, v in pairs(source :: any) do
		(target :: any)[k] = v
	end
	return target
end

function Util.weightedRandom<T>(entries: { { value: T, weight: number } }, rng: Random?): T
	local total = 0
	for _, e in ipairs(entries) do
		total += e.weight
	end
	local pick = if rng then rng:NextNumber() * total else math.random() * total
	local acc = 0
	for _, e in ipairs(entries) do
		acc += e.weight
		if pick <= acc then
			return e.value
		end
	end
	return entries[#entries].value
end

function Util.distance(a: Vector3, b: Vector3): number
	return (a - b).Magnitude
end

function Util.tryDo<T...>(fn: (T...) -> any, ...: T...): (boolean, any)
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[Util.tryDo] " .. tostring(err))
	end
	return ok, err
end

function Util.attempt(times: number, delay: number, fn: () -> any): (boolean, any)
	local err
	for i = 1, times do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		err = result
		if i < times then
			task.wait(delay)
		end
	end
	return false, err
end

function Util.tableSize(t: { [any]: any }): number
	local n = 0
	for _ in pairs(t) do
		n += 1
	end
	return n
end

return Util
