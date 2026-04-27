--!strict
--[[
	Islands — Metadata that drives WorldService.

	The actual 3D models are expected to live under `Workspace.Islands.<id>`.
	If a model is missing, WorldService logs a warning and uses a placeholder cylinder.
]]

local Islands = {
	starter = {
		displayName = "Dawn Cove",
		minLevel = 1,
		recommendedLevel = 5,
		spawnCFrame = CFrame.new(0, 18, 0),
		dock = CFrame.new(0, 12, 80),
		ambient = { music = "rbxassetid://1837463437", skyColor = Color3.fromRGB(180, 220, 255) },
		mobSpawns = {
			{ mob = "bandit", count = 12, radius = 240, respawn = 30 },
		},
		quests = { "starterIsland" },
	},
	marineBase = {
		displayName = "Marine Base 47",
		minLevel = 20,
		recommendedLevel = 35,
		spawnCFrame = CFrame.new(800, 18, 200),
		dock = CFrame.new(720, 12, 200),
		ambient = { music = "rbxassetid://1838423650", skyColor = Color3.fromRGB(220, 220, 220) },
		mobSpawns = {
			{ mob = "marine", count = 18, radius = 260, respawn = 25 },
		},
		quests = {},
	},
	roninCoast = {
		displayName = "Ronin Coast",
		minLevel = 55,
		recommendedLevel = 70,
		spawnCFrame = CFrame.new(-900, 22, 600),
		dock = CFrame.new(-820, 12, 600),
		ambient = { music = "rbxassetid://1845756489", skyColor = Color3.fromRGB(255, 200, 160) },
		mobSpawns = {
			{ mob = "ronin", count = 14, radius = 220, respawn = 30 },
		},
		quests = {},
	},
	hollowShore = {
		displayName = "Hollow Shore",
		minLevel = 100,
		recommendedLevel = 140,
		spawnCFrame = CFrame.new(1600, 25, -400),
		dock = CFrame.new(1520, 12, -400),
		ambient = { music = "rbxassetid://1839685753", skyColor = Color3.fromRGB(120, 80, 140) },
		mobSpawns = {
			{ mob = "hollowGrunt", count = 14, radius = 280, respawn = 25 },
		},
		quests = { "hollowHunt" },
	},
	cursedForest = {
		displayName = "Cursed Forest",
		minLevel = 200,
		recommendedLevel = 260,
		spawnCFrame = CFrame.new(-1800, 30, 1100),
		dock = CFrame.new(-1720, 12, 1100),
		ambient = { music = "rbxassetid://1842406810", skyColor = Color3.fromRGB(60, 60, 90) },
		mobSpawns = {
			{ mob = "cursedSpirit", count = 10, radius = 260, respawn = 35 },
		},
		quests = { "cursedTechnique" },
	},
	marineford = {
		displayName = "Marineford Arena",
		minLevel = 500,
		recommendedLevel = 600,
		spawnCFrame = CFrame.new(2400, 30, 2400),
		dock = CFrame.new(2320, 12, 2400),
		isArena = true,
		ambient = { music = "rbxassetid://1842406810", skyColor = Color3.fromRGB(255, 100, 60) },
		mobSpawns = {},
		quests = { "admiralChallenge" },
	},
	shibuya = {
		displayName = "Shibuya Shrine",
		minLevel = 900,
		recommendedLevel = 1000,
		spawnCFrame = CFrame.new(-2800, 30, -1800),
		dock = CFrame.new(-2720, 12, -1800),
		isArena = true,
		ambient = { music = "rbxassetid://1837463437", skyColor = Color3.fromRGB(140, 70, 200) },
		mobSpawns = {},
		quests = { "sixEyes" },
	},
}

return Islands
