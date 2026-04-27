--!strict
--[[
	Rarities — Tier definitions used by the spawner to roll bosses.

	Higher rarities have lower spawn weights and higher income multipliers.
	Income for a boss = baseIncome * rarity.incomeMultiplier * mutation.incomeMultiplier.
]]

export type RarityKey = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Godly" | "Secret"

export type Rarity = {
	key: RarityKey,
	displayName: string,
	color: Color3,
	glow: Color3,
	weight: number, -- relative weight in spawner
	incomeMultiplier: number,
	priceMultiplier: number,
	chime: number, -- sound id (placeholder)
}

local Rarities: { [RarityKey]: Rarity } = {
	Common = {
		key = "Common",
		displayName = "Common",
		color = Color3.fromRGB(180, 180, 180),
		glow = Color3.fromRGB(220, 220, 220),
		weight = 1000,
		incomeMultiplier = 1,
		priceMultiplier = 1,
		chime = 9120049641,
	},
	Uncommon = {
		key = "Uncommon",
		displayName = "Uncommon",
		color = Color3.fromRGB(108, 219, 122),
		glow = Color3.fromRGB(140, 255, 150),
		weight = 500,
		incomeMultiplier = 1.6,
		priceMultiplier = 1.5,
		chime = 9120049641,
	},
	Rare = {
		key = "Rare",
		displayName = "Rare",
		color = Color3.fromRGB(94, 162, 255),
		glow = Color3.fromRGB(140, 200, 255),
		weight = 200,
		incomeMultiplier = 2.6,
		priceMultiplier = 2.4,
		chime = 9120049641,
	},
	Epic = {
		key = "Epic",
		displayName = "Epic",
		color = Color3.fromRGB(178, 102, 255),
		glow = Color3.fromRGB(210, 150, 255),
		weight = 80,
		incomeMultiplier = 4.5,
		priceMultiplier = 4.0,
		chime = 9120049641,
	},
	Legendary = {
		key = "Legendary",
		displayName = "Legendary",
		color = Color3.fromRGB(255, 184, 41),
		glow = Color3.fromRGB(255, 215, 100),
		weight = 30,
		incomeMultiplier = 8.0,
		priceMultiplier = 7.0,
		chime = 9120049641,
	},
	Mythic = {
		key = "Mythic",
		displayName = "Mythic",
		color = Color3.fromRGB(255, 80, 145),
		glow = Color3.fromRGB(255, 130, 180),
		weight = 8,
		incomeMultiplier = 16.0,
		priceMultiplier = 13.0,
		chime = 9120049641,
	},
	Godly = {
		key = "Godly",
		displayName = "GODLY",
		color = Color3.fromRGB(255, 60, 60),
		glow = Color3.fromRGB(255, 120, 120),
		weight = 2,
		incomeMultiplier = 35.0,
		priceMultiplier = 28.0,
		chime = 9120049641,
	},
	Secret = {
		key = "Secret",
		displayName = "??? SECRET ???",
		color = Color3.fromRGB(0, 255, 200),
		glow = Color3.fromRGB(120, 255, 230),
		weight = 0.25,
		incomeMultiplier = 100.0,
		priceMultiplier = 75.0,
		chime = 9120049641,
	},
}

local Order: { RarityKey } = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Godly",
	"Secret",
}

local module = {
	Tiers = Rarities,
	Order = Order,
}

function module.get(key: RarityKey): Rarity
	return Rarities[key] or Rarities.Common
end

function module.weightedList(): { { value: RarityKey, weight: number } }
	local out = {}
	for _, k in ipairs(Order) do
		table.insert(out, { value = k, weight = Rarities[k].weight })
	end
	return out
end

table.freeze(Rarities)
table.freeze(Order)

return module
