--!strict
--[[
	Bosses — Catalog of all bosses that can spawn on the conveyor belt.

	Each boss has:
		- id: stable string id (used as data key — never rename)
		- displayName: shown in UI
		- rarity: drives spawn weight + income/price multipliers (see Rarities.lua)
		- baseIncome: dollars per second BEFORE rarity/mutation/rebirth multipliers
		- description: flavor text
		- color: torso/primary color for the placeholder model
		- accent: secondary color for trim/eyes
		- size: Vector3 size of the placeholder model torso (height = scale visual)
		- iconAssetId: rbxasset image id for UI (placeholder)
		- modelAssetId: optional — if set, server tries to clone this model from ReplicatedStorage.Models.Bosses
		- aura: optional aura/preset key

	The "modelAssetId" is forward-compatible: drop your real models inside
	ReplicatedStorage.Models.Bosses with the matching name and the spawner uses them.
	If absent, the spawner builds a procedural placeholder so the game runs out of the box.
]]

local Rarities = require(script.Parent.Rarities)

export type BossDef = {
	id: string,
	displayName: string,
	rarity: Rarities.RarityKey,
	baseIncome: number, -- $/sec
	description: string,
	color: Color3,
	accent: Color3,
	size: Vector3,
	iconAssetId: string,
	modelAssetId: string?,
	aura: string?,
}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local Bosses: { [string]: BossDef } = {
	-- ───────────── Common ─────────────
	slime_king = {
		id = "slime_king",
		displayName = "Slime King",
		rarity = "Common",
		baseIncome = 2,
		description = "A gooey ruler. Soft, but he's got vibes.",
		color = rgb(120, 220, 100),
		accent = rgb(60, 160, 60),
		size = Vector3.new(4, 5, 4),
		iconAssetId = "rbxasset://textures/face.png",
	},
	skelly_grunt = {
		id = "skelly_grunt",
		displayName = "Skelly Grunt",
		rarity = "Common",
		baseIncome = 3,
		description = "A bone-headed minion. Generates rent like dust.",
		color = rgb(220, 220, 200),
		accent = rgb(60, 60, 60),
		size = Vector3.new(3, 6, 3),
		iconAssetId = "rbxasset://textures/face.png",
	},
	mushroom_lord = {
		id = "mushroom_lord",
		displayName = "Mushroom Lord",
		rarity = "Common",
		baseIncome = 4,
		description = "Spore-powered economy. Don't eat him.",
		color = rgb(200, 80, 80),
		accent = rgb(255, 240, 220),
		size = Vector3.new(4, 5, 4),
		iconAssetId = "rbxasset://textures/face.png",
	},

	-- ───────────── Uncommon ─────────────
	goblin_chief = {
		id = "goblin_chief",
		displayName = "Goblin Chief",
		rarity = "Uncommon",
		baseIncome = 8,
		description = "Trades grunts for gold. Mostly gold.",
		color = rgb(80, 160, 70),
		accent = rgb(180, 120, 60),
		size = Vector3.new(4, 5, 4),
		iconAssetId = "rbxasset://textures/face.png",
	},
	bandit_alpha = {
		id = "bandit_alpha",
		displayName = "Bandit Alpha",
		rarity = "Uncommon",
		baseIncome = 10,
		description = "Steals to survive — also steals to thrive.",
		color = rgb(120, 80, 60),
		accent = rgb(40, 40, 40),
		size = Vector3.new(4, 6, 4),
		iconAssetId = "rbxasset://textures/face.png",
	},
	stone_golem = {
		id = "stone_golem",
		displayName = "Stone Golem",
		rarity = "Uncommon",
		baseIncome = 12,
		description = "Slow walker, fast earner.",
		color = rgb(120, 120, 110),
		accent = rgb(70, 70, 60),
		size = Vector3.new(5, 7, 5),
		iconAssetId = "rbxasset://textures/face.png",
	},

	-- ───────────── Rare ─────────────
	frost_titan = {
		id = "frost_titan",
		displayName = "Frost Titan",
		rarity = "Rare",
		baseIncome = 30,
		description = "Cold-blooded capitalism.",
		color = rgb(180, 220, 255),
		accent = rgb(80, 130, 200),
		size = Vector3.new(6, 8, 6),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Frost",
	},
	flame_warlord = {
		id = "flame_warlord",
		displayName = "Flame Warlord",
		rarity = "Rare",
		baseIncome = 35,
		description = "Burns through inflation single-handedly.",
		color = rgb(220, 90, 40),
		accent = rgb(255, 200, 60),
		size = Vector3.new(5, 7, 5),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Flame",
	},
	thunder_oni = {
		id = "thunder_oni",
		displayName = "Thunder Oni",
		rarity = "Rare",
		baseIncome = 40,
		description = "Strikes twice. Pays thrice.",
		color = rgb(80, 60, 150),
		accent = rgb(255, 240, 80),
		size = Vector3.new(5, 7, 5),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Thunder",
	},
	shadow_assassin = {
		id = "shadow_assassin",
		displayName = "Shadow Assassin",
		rarity = "Rare",
		baseIncome = 33,
		description = "Robs your wallet from the future.",
		color = rgb(40, 40, 60),
		accent = rgb(180, 60, 220),
		size = Vector3.new(4, 6, 4),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Shadow",
	},

	-- ───────────── Epic ─────────────
	dragon_emperor = {
		id = "dragon_emperor",
		displayName = "Dragon Emperor",
		rarity = "Epic",
		baseIncome = 95,
		description = "His treasure pile literally pays interest.",
		color = rgb(220, 50, 50),
		accent = rgb(255, 200, 60),
		size = Vector3.new(7, 9, 7),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Flame",
	},
	kraken_lord = {
		id = "kraken_lord",
		displayName = "Kraken Lord",
		rarity = "Epic",
		baseIncome = 110,
		description = "Multi-armed market maker.",
		color = rgb(80, 30, 120),
		accent = rgb(40, 200, 230),
		size = Vector3.new(8, 8, 8),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Aqua",
	},
	demon_king_baal = {
		id = "demon_king_baal",
		displayName = "Demon King Baal",
		rarity = "Epic",
		baseIncome = 130,
		description = "Negotiates in souls and dollars.",
		color = rgb(120, 0, 0),
		accent = rgb(255, 60, 60),
		size = Vector3.new(7, 10, 7),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Hellfire",
	},

	-- ───────────── Legendary ─────────────
	celestial_hero = {
		id = "celestial_hero",
		displayName = "Celestial Hero",
		rarity = "Legendary",
		baseIncome = 320,
		description = "Saved a galaxy. Now charges rent.",
		color = rgb(255, 240, 200),
		accent = rgb(120, 200, 255),
		size = Vector3.new(6, 9, 6),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Holy",
	},
	world_serpent = {
		id = "world_serpent",
		displayName = "World Serpent",
		rarity = "Legendary",
		baseIncome = 380,
		description = "Wraps the planet. Bills are global.",
		color = rgb(40, 100, 80),
		accent = rgb(180, 220, 60),
		size = Vector3.new(9, 6, 9),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Nature",
	},
	hollow_reaper = {
		id = "hollow_reaper",
		displayName = "Hollow Reaper",
		rarity = "Legendary",
		baseIncome = 420,
		description = "Reaps souls. Reaps gains.",
		color = rgb(20, 20, 30),
		accent = rgb(0, 255, 180),
		size = Vector3.new(6, 10, 6),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Spectral",
	},

	-- ───────────── Mythic ─────────────
	primordial_titan = {
		id = "primordial_titan",
		displayName = "Primordial Titan",
		rarity = "Mythic",
		baseIncome = 1100,
		description = "Older than money. Charges in eras.",
		color = rgb(60, 60, 80),
		accent = rgb(255, 200, 80),
		size = Vector3.new(10, 14, 10),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Primal",
	},
	abyss_overlord = {
		id = "abyss_overlord",
		displayName = "Abyss Overlord",
		rarity = "Mythic",
		baseIncome = 1300,
		description = "Comes from a place rent doesn't reach.",
		color = rgb(20, 0, 60),
		accent = rgb(150, 0, 200),
		size = Vector3.new(9, 12, 9),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Void",
	},

	-- ───────────── Godly ─────────────
	cosmic_devourer = {
		id = "cosmic_devourer",
		displayName = "Cosmic Devourer",
		rarity = "Godly",
		baseIncome = 4500,
		description = "Eats stars. Drops dividends.",
		color = rgb(0, 0, 0),
		accent = rgb(180, 0, 255),
		size = Vector3.new(12, 16, 12),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Cosmos",
	},
	creator_god = {
		id = "creator_god",
		displayName = "Creator God",
		rarity = "Godly",
		baseIncome = 5200,
		description = "Made the world. Now pays its bills.",
		color = rgb(255, 255, 255),
		accent = rgb(255, 220, 80),
		size = Vector3.new(11, 15, 11),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Divine",
	},

	-- ───────────── Secret ─────────────
	the_dev = {
		id = "the_dev",
		displayName = "??? The Developer ???",
		rarity = "Secret",
		baseIncome = 25000,
		description = "He saw the code. He IS the code.",
		color = rgb(0, 255, 200),
		accent = rgb(255, 255, 255),
		size = Vector3.new(8, 9, 8),
		iconAssetId = "rbxasset://textures/face.png",
		aura = "Reality",
	},
}

local module = {
	Bosses = Bosses,
}

function module.get(id: string): BossDef?
	return Bosses[id]
end

function module.allByRarity(rarity: Rarities.RarityKey): { BossDef }
	local out = {}
	for _, def in pairs(Bosses) do
		if def.rarity == rarity then
			table.insert(out, def)
		end
	end
	return out
end

return module
