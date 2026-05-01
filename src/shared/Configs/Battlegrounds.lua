--!strict
--[[
	Battlegrounds — Metadata for compact PvP arenas.

	Each entry describes a small fixed-layout battleground that BattlegroundService
	procedurally constructs under `Workspace.Battlegrounds.<id>`. These maps are
	tuned for fast 4–8 player PvP matches; they intentionally avoid mazes, deep
	verticality, and asymmetric pockets to keep visibility high and rounds short.

	Field reference:
		displayName    Human-readable name shown on signage / UI.
		theme          Visual theme tag consumed by the builder (e.g. "konoha").
		minPlayers     Soft floor for matchmaking — informational.
		maxPlayers     Hard ceiling and the number of spawn points generated.
		size           Square play-area side length, in studs.
		origin         CFrame of the arena center (the ground sits at origin.Y).
		ambient        Skybox / lighting tint hints used by BattlegroundService.
]]

export type MobSpawn = {
	mob: string,
	count: number,
	radius: number,
	respawn: number,
}

export type Ambient = {
	skyColor: Color3,
	music: string?,
}

export type BattlegroundDef = {
	displayName: string,
	theme: string,
	minPlayers: number,
	maxPlayers: number,
	size: number,
	origin: CFrame,
	ambient: Ambient,
}

local Battlegrounds: { [string]: BattlegroundDef } = {
	konohaTrainingGrounds = {
		displayName = "Konoha Training Grounds",
		theme = "konoha",
		minPlayers = 4,
		maxPlayers = 8,
		size = 256,
		-- Kept far from the main island grid in WorldService so it never overlaps.
		origin = CFrame.new(4000, 200, 4000),
		ambient = {
			skyColor = Color3.fromRGB(195, 225, 255),
			music = "rbxassetid://1837463437",
		},
	},
	-- Themed for the Ryu Ishigori moveset: a ruined Culling Game colony block,
	-- scarred by a Granite Blast crater at center, with broken concrete towers
	-- on the diagonals and rusted shipping containers as low cover. Sky is a
	-- bruised cursed-energy red so the JJK output VFX read against it.
	culledColonyArena = {
		displayName = "Culled Colony Arena",
		theme = "culledColony",
		minPlayers = 4,
		maxPlayers = 8,
		size = 280,
		-- Offset from Konoha so both arenas can coexist without overlap.
		origin = CFrame.new(-4000, 200, 4000),
		ambient = {
			skyColor = Color3.fromRGB(120, 60, 70),
			music = "rbxassetid://1839685753",
		},
	},
}

return Battlegrounds
