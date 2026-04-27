--!strict
--[[
	Mobs — NPC enemy templates.

	Used by `MobService` to spawn instances. Loot table entries reference Items.lua keys.
]]

local Mobs = {
	bandit = {
		displayName = "Sea Bandit",
		level = 5,
		health = 80,
		damage = 6,
		walkSpeed = 12,
		attackRange = 5,
		aggroRange = 30,
		xpReward = 14,
		beliReward = 30,
		modelTemplate = "Workspace.MobTemplates.Bandit", -- optional override
		loot = {
			{ key = "smallPotion", chance = 0.4, min = 1, max = 2 },
			{ key = "tatteredCloth", chance = 0.7, min = 1, max = 3 },
		},
	},
	marine = {
		displayName = "Marine Officer",
		level = 25,
		health = 220,
		damage = 18,
		walkSpeed = 14,
		attackRange = 6,
		aggroRange = 40,
		xpReward = 60,
		beliReward = 120,
		loot = {
			{ key = "marineCoat", chance = 0.15, min = 1, max = 1 },
			{ key = "mediumPotion", chance = 0.5, min = 1, max = 2 },
		},
	},
	ronin = {
		displayName = "Wandering Ronin",
		level = 60,
		health = 540,
		damage = 38,
		walkSpeed = 16,
		attackRange = 7,
		aggroRange = 45,
		xpReward = 180,
		beliReward = 300,
		loot = {
			{ key = "katana", chance = 0.08, min = 1, max = 1 },
			{ key = "mediumPotion", chance = 0.6, min = 1, max = 3 },
			{ key = "spiritShard", chance = 0.25, min = 1, max = 2 },
		},
	},
	hollowGrunt = {
		displayName = "Hollow Grunt",
		level = 110,
		health = 1200,
		damage = 70,
		walkSpeed = 14,
		attackRange = 6,
		aggroRange = 55,
		xpReward = 420,
		beliReward = 700,
		loot = {
			{ key = "hollowMaskShard", chance = 0.4, min = 1, max = 2 },
			{ key = "largePotion", chance = 0.5, min = 1, max = 1 },
		},
	},
	cursedSpirit = {
		displayName = "Cursed Spirit",
		level = 220,
		health = 3800,
		damage = 160,
		walkSpeed = 18,
		attackRange = 8,
		aggroRange = 60,
		xpReward = 1400,
		beliReward = 2200,
		loot = {
			{ key = "cursedRelic", chance = 0.2, min = 1, max = 1 },
			{ key = "spiritShard", chance = 0.7, min = 2, max = 5 },
		},
	},
	-- Bosses (spawned by QuestService rather than open-world)
	akainu = {
		displayName = "Admiral Akainu",
		level = 800,
		health = 250000,
		damage = 1100,
		walkSpeed = 16,
		attackRange = 12,
		aggroRange = 100,
		xpReward = 80000,
		beliReward = 350000,
		isBoss = true,
		loot = {
			{ key = "magmaCore", chance = 1.0, min = 1, max = 1 },
			{ key = "fruitMera", chance = 0.05, min = 1, max = 1 },
		},
	},
	gojo = {
		displayName = "Six-Eyes Sorcerer",
		level = 1100,
		health = 600000,
		damage = 2200,
		walkSpeed = 22,
		attackRange = 14,
		aggroRange = 120,
		xpReward = 220000,
		beliReward = 800000,
		isBoss = true,
		loot = {
			{ key = "infinityShard", chance = 1.0, min = 1, max = 1 },
			{ key = "fruitCursed", chance = 0.025, min = 1, max = 1 },
		},
	},
}

return Mobs
