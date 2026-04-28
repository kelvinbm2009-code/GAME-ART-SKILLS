--!strict
--[[
	PlayerService — Character spawn handling, leaderstats, profile-driven stats.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Util = require(Shared:WaitForChild("Util"))

local PlayerService = {}
PlayerService.__index = PlayerService

local services: any

local function applyStatsToCharacter(_player: Player, character: Model, profile: any)
	local hum = character:WaitForChild("Humanoid", 5) :: Humanoid?
	if not hum then
		return
	end
	local lvl = profile.level or 1
	local maxHealth = 100 + (lvl - 1) * Constants.Progression.HEALTH_PER_LEVEL
	hum.MaxHealth = maxHealth
	hum.Health = maxHealth

	-- Attribute bag for clients to read.
	character:SetAttribute("Level", lvl)
	character:SetAttribute("MaxEnergy", 100 + (lvl - 1) * Constants.Progression.ENERGY_PER_LEVEL)
	character:SetAttribute("Energy", character:GetAttribute("MaxEnergy"))
	character:SetAttribute("DamageMult", 1 + (lvl - 1) * Constants.Progression.DAMAGE_PER_LEVEL * 0.01)
	character:SetAttribute("CurrentAnime", profile.currentAnime or "")

	-- Combat state attributes (consumed by CombatService / FruitService / clients).
	local maxStamina = Constants.Combat.STAMINA_MAX_BASE + (lvl - 1) * Constants.Combat.STAMINA_PER_LEVEL
	character:SetAttribute("MaxStamina", maxStamina)
	character:SetAttribute("Stamina", maxStamina)
	character:SetAttribute("LastStaminaSpend", 0)
	character:SetAttribute("Blocking", false)
	character:SetAttribute("BlockStartedAt", 0)
	character:SetAttribute("Dashing", false)
	character:SetAttribute("DashIFrameUntil", 0)
	character:SetAttribute("StunnedUntil", 0)
	character:SetAttribute("RecoveryUntil", 0)
	character:SetAttribute("LastDashAt", 0)
end

local function setupLeaderstats(player: Player, profile: any)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	folder.Parent = player

	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Value = profile.level or 1
	level.Parent = folder

	local beli = Instance.new("IntValue")
	beli.Name = "Beli"
	beli.Value = profile.beli or 0
	beli.Parent = folder

	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = profile.stats and profile.stats.kills or 0
	kills.Parent = folder
end

function PlayerService:Init(deps: any)
	services = deps

	services.DataService.ProfileLoaded:Connect(function(player: Player, profile: any)
		setupLeaderstats(player, profile)
	end)

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			-- Wait for the profile to be loaded — DataService loads on PlayerAdded.
			task.wait(0.1)
			local profile = services.DataService:GetProfile(player)
			if profile then
				applyStatsToCharacter(player, character, profile)
			end
		end)
	end)

	-- Stamina regen tick — paused briefly after spends and entirely while blocking.
	task.spawn(function()
		local tick = Constants.Combat.STAMINA_TICK
		local regenPerTick = Constants.Combat.STAMINA_REGEN_PER_SEC * tick
		while true do
			task.wait(tick)
			local now = os.clock()
			for _, plr in ipairs(Players:GetPlayers()) do
				local char = plr.Character
				if char then
					local cur = (char :: any):GetAttribute("Stamina") or 0
					local maxS = (char :: any):GetAttribute("MaxStamina") or 100
					if cur < maxS then
						local lastSpend = (char :: any):GetAttribute("LastStaminaSpend") or 0
						local blocking = (char :: any):GetAttribute("Blocking") or false
						if not blocking and now - lastSpend >= Constants.Combat.STAMINA_REGEN_DELAY then
							(char :: any):SetAttribute("Stamina", math.min(maxS, cur + regenPerTick))
						end
					end
				end
			end
		end
	end)
end

function PlayerService:GrantXP(player: Player, amount: number)
	services.DataService:Update(player, function(profile)
		profile.xp = (profile.xp or 0) + amount
		while profile.level < Constants.Progression.MAX_LEVEL do
			local needed = Util.xpForLevel(profile.level, Constants.Progression.XP_BASE, Constants.Progression.XP_GROWTH)
			if profile.xp < needed then
				break
			end
			profile.xp -= needed
			profile.level += 1
			local lvlValue = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Level")
			if lvlValue then
				(lvlValue :: any).Value = profile.level
			end
		end
	end)
end

function PlayerService:RecordKill(player: Player, _victimKey: string, isBoss: boolean?)
	services.DataService:Update(player, function(profile)
		profile.stats.kills += 1
		if isBoss then
			profile.stats.bossKills += 1
		end
		local kills = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Kills")
		if kills then
			(kills :: any).Value = profile.stats.kills
		end
	end)
end

return PlayerService
