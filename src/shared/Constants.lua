--!strict
--[[
	Constants — Game-wide tunables for "Steal a Boss".

	All numeric "magic" values live here so designers can tune without hunting through services.
]]

local Constants = {}

-- ───── Game meta ─────────────────────────────────────────────────────────────
Constants.Game = {
	NAME = "Steal a Boss",
	VERSION = "0.1.0",
}

-- ───── Plot layout ───────────────────────────────────────────────────────────
-- The world is a flat baseplate where N plots are placed in a row.
-- Each plot has: a floor, a fence, a "BossPodium" array (slots for owned bosses),
-- a conveyor that spawns new bosses to claim, and a sign with the owner's name.
Constants.Plot = {
	MAX_PLOTS = 8, -- max players per server / plots laid out
	WIDTH = 64, -- studs (X axis) per plot
	DEPTH = 96, -- studs (Z axis) per plot
	GAP = 16, -- gap between plots
	FENCE_HEIGHT = 6,
	PODIUM_SLOTS = 12, -- max bosses you can place on your plot at once
	PODIUM_SPACING = 10,
	CONVEYOR_LENGTH = 48,
	CONVEYOR_SPEED = 6, -- studs/sec
	CLAIM_BOSS_RANGE = 14,
	STEAL_BOSS_RANGE = 8,
}

-- ───── Economy ───────────────────────────────────────────────────────────────
Constants.Economy = {
	STARTING_CASH = 0,
	STARTING_GEMS = 0,
	CASH_TICK_INTERVAL = 1, -- seconds between income ticks
	OFFLINE_INCOME_RATIO = 0.25, -- 25% of normal rate while offline (capped)
	OFFLINE_INCOME_MAX_HOURS = 8,
	BOSS_BASE_PRICE_FACTOR = 60, -- base sell price = $/sec * this factor
	REBIRTH_REQUIREMENT_BASE = 10000, -- $ needed for first rebirth
	REBIRTH_REQUIREMENT_GROWTH = 4.2, -- multiplier per rebirth
	REBIRTH_INCOME_BONUS = 0.15, -- +15% income per rebirth
	REBIRTH_GEMS = 5, -- gems awarded per rebirth
}

-- ───── Conveyor / Spawning ───────────────────────────────────────────────────
Constants.Conveyor = {
	SPAWN_INTERVAL_BASE = 6, -- seconds between boss spawns on a plot's conveyor
	SPAWN_INTERVAL_MIN = 2, -- gamepass / rebirth can speed it up
	BOSS_LIFETIME_ON_BELT = 35, -- seconds before unclaimed boss falls off
	MAX_BOSSES_ON_BELT = 4,
}

-- ───── Steal mechanic ────────────────────────────────────────────────────────
Constants.Steal = {
	HOLD_TIME = 3.0, -- seconds the thief must hold E to steal
	COOLDOWN_AFTER_STEAL = 8.0, -- per thief
	COOLDOWN_AFTER_VICTIM = 5.0, -- per victim (grace period)
	WALK_SPEED_WHILE_CARRYING = 12, -- carrying a boss slows you down
	CARRY_PROMPT_DROP_RANGE = 6, -- if thief is too far from a placed boss they can't grab it
	NOTIFY_VICTIM = true,
	NOTIFY_ALL = true, -- show "PlayerA stole [Boss] from PlayerB!" to everyone
	STEAL_GRACE_AFTER_PLACEMENT = 4, -- newly placed boss can't be stolen for X seconds
}

-- ───── DataStore ─────────────────────────────────────────────────────────────
Constants.Data = {
	PROFILE_STORE = "StealABossProfileV1",
	LEADERBOARD_STORE = "StealABossLeaderboardV1",
	AUTOSAVE_INTERVAL = 60,
	SAVE_RETRY_ATTEMPTS = 5,
	SAVE_RETRY_DELAY = 4,
	SESSION_LOCK_DURATION = 300,
}

-- ───── Anti-Exploit ──────────────────────────────────────────────────────────
Constants.AntiExploit = {
	MAX_WALK_SPEED = 28, -- normal max; gamepass speed pad allows higher when active
	MAX_JUMP_POWER = 80,
	REMOTE_RATE_PER_SEC = 30,
	TELEPORT_TOLERANCE = 90, -- studs over a single physics step
}

-- ───── UI ────────────────────────────────────────────────────────────────────
Constants.UI = {
	NOTIFICATION_DURATION = 4.5,
	HUD_FADE_TIME = 0.35,
	TWEEN_FAST = 0.18,
	TWEEN_MED = 0.32,
	TWEEN_SLOW = 0.55,
	STEAL_PROMPT_DURATION = 3.0,
}

-- ───── Default keybinds ──────────────────────────────────────────────────────
Constants.Keybinds = {
	interact = Enum.KeyCode.E, -- claim boss / steal hold / sell
	inventory = Enum.KeyCode.B,
	shop = Enum.KeyCode.P,
	rebirth = Enum.KeyCode.R,
	codes = Enum.KeyCode.C,
	leaderboard = Enum.KeyCode.L,
	settings = Enum.KeyCode.Escape,
}

-- ───── Leaderboard ───────────────────────────────────────────────────────────
Constants.Leaderboard = {
	UPDATE_INTERVAL = 30, -- server pushes top players every X sec
	TOP_N = 50,
	CATEGORIES = { "NetWorth", "Rebirths", "BossesOwned" },
}

table.freeze(Constants.Game)
table.freeze(Constants.Plot)
table.freeze(Constants.Economy)
table.freeze(Constants.Conveyor)
table.freeze(Constants.Steal)
table.freeze(Constants.Data)
table.freeze(Constants.AntiExploit)
table.freeze(Constants.UI)
table.freeze(Constants.Keybinds)
table.freeze(Constants.Leaderboard)
table.freeze(Constants)

return Constants
