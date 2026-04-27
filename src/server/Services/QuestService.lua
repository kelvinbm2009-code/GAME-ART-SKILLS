--!strict
--[[
	QuestService — Quest progression backed by the player profile.

	Players accept quests via the `QuestStartRequest` remote, progress is tracked
	server-side as combat events happen, and rewards are granted when stages complete.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Quests = require(Shared:WaitForChild("Configs"):WaitForChild("Quests"))
local Net = require(Shared:WaitForChild("Net"))

local QuestService = {}
local services: any

local function objectiveKey(objective: any): string
	return `{objective.kind}:{objective.target or "_"}`
end

local function applyProgress(player: Player, kind: string, target: string?, count: number?)
	local profile = services.DataService:GetProfile(player)
	if not profile then
		return
	end
	count = count or 1

	local notify
	for questId, qstate in pairs(profile.quests) do
		local def = Quests[questId]
		if def then
			local stageDef = def.stages[qstate.stage]
			if stageDef then
				for _, objective in ipairs(stageDef.objectives) do
					if objective.kind == kind and (objective.target == nil or objective.target == target) then
						local k = objectiveKey(objective)
						qstate.progress[k] = (qstate.progress[k] or 0) + (count :: number)
					end
				end
				-- Check completion.
				local complete = true
				for _, objective in ipairs(stageDef.objectives) do
					local k = objectiveKey(objective)
					if (qstate.progress[k] or 0) < objective.count then
						complete = false
						break
					end
				end
				if complete then
					qstate.stage += 1
					qstate.progress = {}
					if qstate.stage > #def.stages then
						-- Finished — grant rewards.
						profile.quests[questId] = nil
						local rewards = def.rewards
						if rewards then
							if rewards.beli then
								services.EconomyService:GrantBeli(player, rewards.beli)
							end
							if rewards.xp then
								services.PlayerService:GrantXP(player, rewards.xp)
							end
							if rewards.items then
								for _, item in ipairs(rewards.items) do
									profile.inventory[item.key] = (profile.inventory[item.key] or 0) + (item.count or 1)
								end
							end
						end
						notify = { kind = "success", text = `Quest complete: {def.title}` }
					else
						notify = { kind = "info", text = `Quest stage advanced: {def.title}` }
					end
					Net:FireClient("QuestProgress", player, { questId = questId, state = qstate })
				end
			end
		end
	end

	if notify then
		Net:FireClient("NotifyClient", player, notify)
	end

	services.DataService:Update(player, function(_) end) -- mark dirty
end

function QuestService:StartQuest(player: Player, questId: string): boolean
	local def = Quests[questId]
	if not def then
		return false
	end
	local profile = services.DataService:GetProfile(player)
	if not profile then
		return false
	end
	if profile.level < (def.minLevel or 1) then
		Net:FireClient("NotifyClient", player, { kind = "warn", text = `Required level: {def.minLevel}` })
		return false
	end
	if profile.quests[questId] then
		return false
	end
	profile.quests[questId] = { stage = 1, progress = {} }
	services.DataService:Update(player, function(_) end)
	Net:FireClient("NotifyClient", player, { kind = "info", text = `Quest started: {def.title}` })
	return true
end

function QuestService:RecordKill(player: Player, mobKey: string)
	applyProgress(player, "kill", mobKey, 1)
end

function QuestService:RecordTalk(player: Player, npcKey: string)
	applyProgress(player, "talk", npcKey, 1)
end

function QuestService:RecordDeliver(player: Player, itemKey: string, count: number)
	applyProgress(player, "deliver", itemKey, count)
end

function QuestService:RecordBlackFlash(player: Player)
	applyProgress(player, "blackFlash", nil, 1)
end

function QuestService:Init(deps: any)
	services = deps

	Net:LimitEvent("QuestStartRequest", 4)
	Net:OnEvent("QuestStartRequest", function(player: Player, questId: string)
		if type(questId) == "string" then
			self:StartQuest(player, questId)
		end
	end)
end

return QuestService
