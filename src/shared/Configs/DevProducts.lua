--!strict
--[[
	DevProducts — Developer product (consumable) definitions.

	Replace `assetId` with the real productId from Creator Hub.
]]

export type DevProductDef = {
	key: string,
	assetId: number,
	displayName: string,
	description: string,
	priceRobux: number,
	-- Server applies one of these on receipt.
	grantCash: number?,
	grantGems: number?,
	grantRebirths: number?,
	grantTimedBoost: { kind: "Income" | "Spawn" | "Luck", multiplier: number, duration: number }?,
}

local DevProducts: { [string]: DevProductDef } = {
	Cash_Small = {
		key = "Cash_Small",
		assetId = 0,
		displayName = "$10K Cash",
		description = "Instantly gives you $10,000.",
		priceRobux = 99,
		grantCash = 10000,
	},
	Cash_Medium = {
		key = "Cash_Medium",
		assetId = 0,
		displayName = "$100K Cash",
		description = "Instantly gives you $100,000.",
		priceRobux = 399,
		grantCash = 100000,
	},
	Cash_Large = {
		key = "Cash_Large",
		assetId = 0,
		displayName = "$1M Cash",
		description = "Instantly gives you $1,000,000.",
		priceRobux = 999,
		grantCash = 1000000,
	},
	Gems_Small = {
		key = "Gems_Small",
		assetId = 0,
		displayName = "100 Gems",
		description = "Premium currency for cosmetics & event banners.",
		priceRobux = 199,
		grantGems = 100,
	},
	Gems_Large = {
		key = "Gems_Large",
		assetId = 0,
		displayName = "1,000 Gems",
		description = "Bulk gems pack.",
		priceRobux = 1499,
		grantGems = 1000,
	},
	Boost_Income_5min = {
		key = "Boost_Income_5min",
		assetId = 0,
		displayName = "x2 Income (5 min)",
		description = "Doubles your income for 5 minutes (server-wide for you).",
		priceRobux = 149,
		grantTimedBoost = { kind = "Income", multiplier = 2, duration = 300 },
	},
	Boost_Spawn_5min = {
		key = "Boost_Spawn_5min",
		assetId = 0,
		displayName = "x2 Spawn (5 min)",
		description = "Bosses spawn twice as fast on your conveyor for 5 minutes.",
		priceRobux = 149,
		grantTimedBoost = { kind = "Spawn", multiplier = 2, duration = 300 },
	},
	Boost_Luck_5min = {
		key = "Boost_Luck_5min",
		assetId = 0,
		displayName = "x3 Luck (5 min)",
		description = "Bias spawns toward rarer bosses for 5 minutes.",
		priceRobux = 199,
		grantTimedBoost = { kind = "Luck", multiplier = 3, duration = 300 },
	},
	Free_Rebirth = {
		key = "Free_Rebirth",
		assetId = 0,
		displayName = "Free Rebirth",
		description = "Grants 1 rebirth without paying the cash cost.",
		priceRobux = 599,
		grantRebirths = 1,
	},
}

local module = {
	DevProducts = DevProducts,
}

function module.get(key: string): DevProductDef?
	return DevProducts[key]
end

function module.byAssetId(id: number): DevProductDef?
	for _, dp in pairs(DevProducts) do
		if dp.assetId == id and id ~= 0 then
			return dp
		end
	end
	return nil
end

return module
