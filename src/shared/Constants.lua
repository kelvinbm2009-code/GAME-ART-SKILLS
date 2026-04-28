--!strict
--[[
	Constants — Game-wide tunables.

	All numeric "magic" values live here so designers can tune without hunting through services.
]]

local Constants = {}

-- ───── Combat ─────────────────────────────────────────────────────────────────
Constants.Combat = {
	M1_BASE_DAMAGE = 8,
	M1_COMBO_LENGTH = 4,
	M1_COMBO_RESET_TIME = 1.4,
	M1_HITBOX_SIZE = Vector3.new(6, 6, 8),
	M1_COOLDOWN = 0.45,
	M1_FINAL_HIT_KNOCKBACK = 60,
	M1_KNOCKBACK = 18,

	BLOCK_DAMAGE_REDUCTION = 0.6,
	BLOCK_STAMINA_DRAIN = 12,
	PERFECT_BLOCK_WINDOW = 0.18,

	CRIT_CHANCE = 0.08,
	CRIT_MULTIPLIER = 1.85,

	I_FRAME_AFTER_HIT = 0.25,
	RAGDOLL_THRESHOLD = 75,
	RAGDOLL_DURATION = 1.3,
}

-- ───── Stats / Progression ────────────────────────────────────────────────────
Constants.Progression = {
	MAX_LEVEL = 1500,
	XP_BASE = 100,
	XP_GROWTH = 1.075,
	HEALTH_PER_LEVEL = 8,
	ENERGY_PER_LEVEL = 4,
	DAMAGE_PER_LEVEL = 0.6,

	MASTERY_MAX = 1000,
	MASTERY_PER_HIT = 1.2,
	MASTERY_PER_KILL = 12,
}

-- ───── Economy ────────────────────────────────────────────────────────────────
Constants.Economy = {
	STARTING_BELI = 250,
	BELI_PER_KILL_BASE = 25,
	SHOP_BUYBACK_RATIO = 0.4,
	DEATH_DROP_RATIO = 0.05,
}

-- ───── DataStore ──────────────────────────────────────────────────────────────
Constants.Data = {
	PROFILE_STORE = "PlayerProfileV1",
	AUTOSAVE_INTERVAL = 60,
	SAVE_RETRY_ATTEMPTS = 5,
	SAVE_RETRY_DELAY = 4,
	SESSION_LOCK_DURATION = 300,
}

-- ───── Spawning ───────────────────────────────────────────────────────────────
Constants.Spawn = {
	DEFAULT_SPAWN = CFrame.new(0, 12, 0),
	RESPAWN_DELAY = 5,
	SAFE_RESPAWN_RADIUS = 32,
}

-- ───── World / Mobs ───────────────────────────────────────────────────────────
Constants.World = {
	MOB_DESPAWN_DISTANCE = 1024,
	MOB_RESPAWN_TIME = 30,
	MOB_LEASH_DISTANCE = 80,
	ISLAND_STREAM_RADIUS = 1024,
}

-- ───── Anti-Exploit ───────────────────────────────────────────────────────────
Constants.AntiExploit = {
	MAX_WALK_SPEED = 80,
	MAX_JUMP_POWER = 200,
	REMOTE_RATE_PER_SEC = 30,
	TELEPORT_TOLERANCE = 90, -- studs over a single physics step
}

-- ───── UI ─────────────────────────────────────────────────────────────────────
Constants.UI = {
	NOTIFICATION_DURATION = 3.5,
	DAMAGE_NUMBER_LIFETIME = 1.0,
	HUD_FADE_TIME = 0.35,
	TWEEN_FAST = 0.18,
	TWEEN_MED = 0.32,
	TWEEN_SLOW = 0.55,
}

-- ───── Default keybinds ───────────────────────────────────────────────────────
Constants.Keybinds = {
	skill1 = Enum.KeyCode.Q,
	skill2 = Enum.KeyCode.E,
	skill3 = Enum.KeyCode.R,
	skill4 = Enum.KeyCode.F,
	skill5 = Enum.KeyCode.T,
	skill6 = Enum.KeyCode.Z,
	block = Enum.KeyCode.LeftControl,
	dash = Enum.KeyCode.LeftShift,
	inventory = Enum.KeyCode.B,
	settings = Enum.KeyCode.Escape,
	chat = Enum.KeyCode.Slash,
	swapFruit = Enum.KeyCode.N,
	menu = Enum.KeyCode.M,
}

-- ───── Elements (drives VFX preset selection) ─────────────────────────────────
Constants.Elements = {
	Fire = "Fire",
	Ice = "Ice",
	Lightning = "Lightning",
	Wind = "Wind",
	Earth = "Earth",
	Water = "Water",
	Shadow = "Shadow",
	Light = "Light",
	Energy = "Energy",
	Curse = "Curse",
	Spirit = "Spirit",
	Rubber = "Rubber",
}

table.freeze(Constants.Combat)
table.freeze(Constants.Progression)
table.freeze(Constants.Economy)
table.freeze(Constants.Data)
table.freeze(Constants.Spawn)
table.freeze(Constants.World)
table.freeze(Constants.AntiExploit)
table.freeze(Constants.UI)
table.freeze(Constants.Keybinds)
table.freeze(Constants.Elements)
table.freeze(Constants)

return Constants
