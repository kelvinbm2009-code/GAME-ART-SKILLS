--!strict
--[[
	Mutations — Cosmetic + multiplier modifiers rolled on top of a boss.

	"None" is the default (most common). Other mutations are rare and stack the boss's
	income/price multipliers significantly. They also drive a glow color and a particle
	effect on the boss model.
]]

export type MutationKey = "None" | "Shiny" | "Gold" | "Rainbow" | "Void" | "Cursed" | "Ascended"

export type Mutation = {
	key: MutationKey,
	displayName: string,
	weight: number,
	incomeMultiplier: number,
	priceMultiplier: number,
	color: Color3,
	particleColor: ColorSequence?,
	prefix: string?, -- shown before the boss name in UI ("Gold Goku")
}

local Mutations: { [MutationKey]: Mutation } = {
	None = {
		key = "None",
		displayName = "Normal",
		weight = 10000,
		incomeMultiplier = 1,
		priceMultiplier = 1,
		color = Color3.fromRGB(255, 255, 255),
		prefix = nil,
	},
	Shiny = {
		key = "Shiny",
		displayName = "Shiny",
		weight = 250,
		incomeMultiplier = 1.5,
		priceMultiplier = 1.5,
		color = Color3.fromRGB(180, 230, 255),
		particleColor = ColorSequence.new(Color3.fromRGB(200, 240, 255)),
		prefix = "Shiny",
	},
	Gold = {
		key = "Gold",
		displayName = "Gold",
		weight = 60,
		incomeMultiplier = 3,
		priceMultiplier = 3,
		color = Color3.fromRGB(255, 200, 50),
		particleColor = ColorSequence.new(Color3.fromRGB(255, 220, 80)),
		prefix = "Gold",
	},
	Rainbow = {
		key = "Rainbow",
		displayName = "Rainbow",
		weight = 8,
		incomeMultiplier = 8,
		priceMultiplier = 7,
		color = Color3.fromRGB(255, 80, 200),
		particleColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 165, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 100, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(150, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 200)),
		}),
		prefix = "Rainbow",
	},
	Void = {
		key = "Void",
		displayName = "Void",
		weight = 4,
		incomeMultiplier = 14,
		priceMultiplier = 12,
		color = Color3.fromRGB(60, 0, 100),
		particleColor = ColorSequence.new(Color3.fromRGB(100, 0, 160)),
		prefix = "Void",
	},
	Cursed = {
		key = "Cursed",
		displayName = "Cursed",
		weight = 6,
		incomeMultiplier = 10,
		priceMultiplier = 9,
		color = Color3.fromRGB(120, 0, 0),
		particleColor = ColorSequence.new(Color3.fromRGB(180, 30, 30)),
		prefix = "Cursed",
	},
	Ascended = {
		key = "Ascended",
		displayName = "Ascended",
		weight = 1,
		incomeMultiplier = 30,
		priceMultiplier = 25,
		color = Color3.fromRGB(255, 255, 255),
		particleColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 240, 180)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		}),
		prefix = "Ascended",
	},
}

local Order: { MutationKey } = {
	"None",
	"Shiny",
	"Gold",
	"Cursed",
	"Rainbow",
	"Void",
	"Ascended",
}

local module = {
	Mutations = Mutations,
	Order = Order,
}

function module.get(key: MutationKey): Mutation
	return Mutations[key] or Mutations.None
end

function module.weightedList(): { { value: MutationKey, weight: number } }
	local out = {}
	for _, k in ipairs(Order) do
		table.insert(out, { value = k, weight = Mutations[k].weight })
	end
	return out
end

return module
