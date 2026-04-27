--!strict
--[[
	Gamepasses — Game pass definitions.

	`assetId` is the actual Roblox gamepass ID. The placeholders are 0; replace
	with real IDs once you create the gamepasses on Roblox via Creator Hub.
	GamepassService applies `effects` server-side based on what the player owns.
]]

export type GamepassEffect = {
	-- Multiplies all income by this factor.
	incomeMultiplier: number?,
	-- Adds slots to the player's plot podium.
	extraPodiumSlots: number?,
	-- Multiplies how often bosses spawn on your conveyor.
	spawnRateBonus: number?,
	-- Increases base movement speed.
	walkSpeedBonus: number?,
	-- Reduces steal hold time when you steal others.
	stealSpeedBonus: number?,
	-- Lowers steal-cooldown after a successful steal.
	stealCooldownReduction: number?,
	-- Bias rare bosses upward in the spawner roll.
	luckMultiplier: number?,
}

export type GamepassDef = {
	key: string,
	assetId: number, -- replace with real Roblox asset ID
	displayName: string,
	description: string,
	priceRobux: number, -- for UI display only
	effects: GamepassEffect,
}

local Gamepasses: { [string]: GamepassDef } = {
	VIP = {
		key = "VIP",
		assetId = 0, -- TODO: replace with real ID
		displayName = "VIP",
		description = "+25% income, golden chat tag, sparkle trail.",
		priceRobux = 199,
		effects = { incomeMultiplier = 1.25 },
	},
	DoubleCash = {
		key = "DoubleCash",
		assetId = 0,
		displayName = "x2 Cash",
		description = "Doubles all $/sec from your bosses. Stacks with VIP.",
		priceRobux = 499,
		effects = { incomeMultiplier = 2 },
	},
	TripleCash = {
		key = "TripleCash",
		assetId = 0,
		displayName = "x3 Cash",
		description = "Triples income. Stacks with x2 (= x6 total).",
		priceRobux = 999,
		effects = { incomeMultiplier = 3 },
	},
	FastSpawn = {
		key = "FastSpawn",
		assetId = 0,
		displayName = "Fast Spawn",
		description = "Bosses appear on your conveyor twice as fast.",
		priceRobux = 299,
		effects = { spawnRateBonus = 2 },
	},
	BiggerPlot = {
		key = "BiggerPlot",
		assetId = 0,
		displayName = "Bigger Plot",
		description = "+8 podium slots so you can stack more bosses at once.",
		priceRobux = 399,
		effects = { extraPodiumSlots = 8 },
	},
	SpeedyThief = {
		key = "SpeedyThief",
		assetId = 0,
		displayName = "Speedy Thief",
		description = "Steal 50% faster, +20% walk speed.",
		priceRobux = 349,
		effects = { stealSpeedBonus = 0.5, walkSpeedBonus = 4, stealCooldownReduction = 0.4 },
	},
	LuckyRoll = {
		key = "LuckyRoll",
		assetId = 0,
		displayName = "Lucky Roll",
		description = "x3 luck — biases your conveyor spawns toward rarer tiers.",
		priceRobux = 599,
		effects = { luckMultiplier = 3 },
	},
}

local Order = { "VIP", "DoubleCash", "TripleCash", "FastSpawn", "BiggerPlot", "SpeedyThief", "LuckyRoll" }

local module = {
	Gamepasses = Gamepasses,
	Order = Order,
}

function module.get(key: string): GamepassDef?
	return Gamepasses[key]
end

function module.byAssetId(id: number): GamepassDef?
	for _, gp in pairs(Gamepasses) do
		if gp.assetId == id and id ~= 0 then
			return gp
		end
	end
	return nil
end

return module
