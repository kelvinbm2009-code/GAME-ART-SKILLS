--!strict
--[[
	Events — Limited time events configuration.

	The EventService rotates through these on a schedule. Each event applies a
	server-wide effect (income/luck/spawn) and may also unlock a special boss
	in the spawner pool while active.
]]

export type EventDef = {
	key: string,
	displayName: string,
	description: string,
	durationSec: number,
	cooldownSec: number, -- after end before next eligible event
	-- Server-wide effects while active:
	incomeMultiplier: number?,
	luckMultiplier: number?,
	spawnRateBonus: number?,
	-- Optional boss that can ONLY drop while this event is active:
	exclusiveBossId: string?,
	color: Color3,
}

local Events: { [string]: EventDef } = {
	BloodMoon = {
		key = "BloodMoon",
		displayName = "Blood Moon",
		description = "x2 Income, x2 Luck. Cursed bosses appear more often.",
		durationSec = 600,
		cooldownSec = 1800,
		incomeMultiplier = 2,
		luckMultiplier = 2,
		color = Color3.fromRGB(180, 0, 0),
	},
	GoldenHour = {
		key = "GoldenHour",
		displayName = "Golden Hour",
		description = "x3 Income across the server. Spend wisely.",
		durationSec = 480,
		cooldownSec = 2400,
		incomeMultiplier = 3,
		color = Color3.fromRGB(255, 200, 60),
	},
	BossRush = {
		key = "BossRush",
		displayName = "Boss Rush",
		description = "Bosses spawn 3x faster on every conveyor. Place fast!",
		durationSec = 360,
		cooldownSec = 1500,
		spawnRateBonus = 3,
		color = Color3.fromRGB(120, 80, 255),
	},
	VoidIncursion = {
		key = "VoidIncursion",
		displayName = "Void Incursion",
		description = "Void mutations are common, x2 Luck.",
		durationSec = 420,
		cooldownSec = 2100,
		luckMultiplier = 2,
		color = Color3.fromRGB(80, 0, 130),
	},
}

local Rotation: { string } = { "BloodMoon", "GoldenHour", "BossRush", "VoidIncursion" }

local module = {
	Events = Events,
	Rotation = Rotation,
}

function module.get(key: string): EventDef?
	return Events[key]
end

return module
