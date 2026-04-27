--!strict
--[[
	Quests — Quest definitions consumed by QuestService.

	Each quest has stages; each stage has objectives. When all objectives in a stage
	are complete the quest moves to the next stage. Final stage completion grants rewards.
]]

local Quests = {
	starterIsland = {
		title = "Starter Island: A First Test",
		giverNpc = "starterTrainer",
		minLevel = 1,
		stages = {
			{
				text = "Defeat 5 Sea Bandits.",
				objectives = {
					{ kind = "kill", target = "bandit", count = 5 },
				},
			},
			{
				text = "Talk to the trainer.",
				objectives = {
					{ kind = "talk", target = "starterTrainer", count = 1 },
				},
			},
		},
		rewards = { xp = 200, beli = 500, items = { { key = "smallPotion", count = 3 } } },
	},
	hollowHunt = {
		title = "Hollow Hunt",
		giverNpc = "soulSocietyEnvoy",
		minLevel = 80,
		stages = {
			{
				text = "Cleanse 12 Hollows haunting the coast.",
				objectives = {
					{ kind = "kill", target = "hollowGrunt", count = 12 },
				},
			},
			{
				text = "Bring 6 Mask Shards to the Envoy.",
				objectives = {
					{ kind = "deliver", target = "hollowMaskShard", count = 6 },
				},
			},
		},
		rewards = { xp = 4500, beli = 6000, items = { { key = "fruitSoulReaper", count = 1 } } },
	},
	cursedTechnique = {
		title = "The Cursed Technique",
		giverNpc = "jujutsuSensei",
		minLevel = 200,
		stages = {
			{
				text = "Slay 8 Cursed Spirits in the haunted forest.",
				objectives = {
					{ kind = "kill", target = "cursedSpirit", count = 8 },
				},
			},
			{
				text = "Land 5 Black Flashes (perfect-timed M1s).",
				objectives = {
					{ kind = "blackFlash", count = 5 },
				},
			},
		},
		rewards = { xp = 30000, beli = 50000, items = { { key = "fruitCursed", count = 1 } } },
	},
	admiralChallenge = {
		title = "Challenge: Admiral Akainu",
		giverNpc = "marinford",
		minLevel = 500,
		stages = {
			{
				text = "Defeat Akainu in the open arena.",
				objectives = {
					{ kind = "kill", target = "akainu", count = 1 },
				},
			},
		},
		rewards = { xp = 150000, beli = 400000, items = { { key = "fruitMera", count = 1 } } },
	},
	sixEyes = {
		title = "Challenge: Six-Eyes Sorcerer",
		giverNpc = "shibuyaShrine",
		minLevel = 900,
		stages = {
			{
				text = "Withstand and defeat the Six-Eyes Sorcerer.",
				objectives = {
					{ kind = "kill", target = "gojo", count = 1 },
				},
			},
		},
		rewards = { xp = 500000, beli = 1500000, items = {} },
	},
}

return Quests
