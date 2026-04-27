--!strict
--[[
	Codes — Redeemable promo codes.

	Each code is single-use per player (CodesService persists used codes in profile).
	Set `expiresAt` to a unix timestamp to auto-disable a code at a certain time
	(or leave nil for evergreen codes).
]]

export type CodeReward = {
	cash: number?,
	gems: number?,
	timedBoost: { kind: "Income" | "Spawn" | "Luck", multiplier: number, duration: number }?,
	rebirths: number?,
	bossId: string?, -- grants a free boss (any rarity)
}

export type CodeDef = {
	code: string,
	reward: CodeReward,
	expiresAt: number?, -- os.time() value; nil = never expires
	disabled: boolean?,
	description: string,
}

local Codes: { [string]: CodeDef } = {
	["RELEASE"] = {
		code = "RELEASE",
		reward = { cash = 5000, gems = 50 },
		description = "Launch day reward",
	},
	["WELCOME"] = {
		code = "WELCOME",
		reward = { cash = 1000 },
		description = "Welcome new player",
	},
	["BOSS"] = {
		code = "BOSS",
		reward = { timedBoost = { kind = "Income", multiplier = 2, duration = 600 } },
		description = "x2 income for 10 minutes",
	},
	["LUCKY"] = {
		code = "LUCKY",
		reward = { timedBoost = { kind = "Luck", multiplier = 3, duration = 600 } },
		description = "x3 luck for 10 minutes",
	},
	["GEMS100"] = {
		code = "GEMS100",
		reward = { gems = 100 },
		description = "Free 100 gems",
	},
	["1KLIKES"] = {
		code = "1KLIKES",
		reward = { cash = 25000, gems = 25 },
		description = "Thanks for 1k likes!",
	},
}

-- normalize keys (case insensitive lookup)
local function normalize(s: string): string
	return string.upper((s:gsub("%s+", "")))
end

local module = {
	Codes = Codes,
}

function module.get(code: string): CodeDef?
	return Codes[normalize(code)]
end

function module.allActive(now: number?): { CodeDef }
	local t = now or os.time()
	local out = {}
	for _, def in pairs(Codes) do
		if not def.disabled and (not def.expiresAt or def.expiresAt > t) then
			table.insert(out, def)
		end
	end
	return out
end

return module
