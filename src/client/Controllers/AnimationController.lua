--!strict
--[[
	AnimationController — Plays animation tracks with crossfading.

	You can pass a logical action name ("m1_1") which maps to placeholder IDs,
	or a full asset ID via PlayActionId. Replace the table below with your
	custom-uploaded animations once you have them.
]]

local Players = game:GetService("Players")

local AnimationController = {}

local localPlayer = Players.LocalPlayer
local activeTracks: { [string]: AnimationTrack } = {}

-- Placeholder action → animation IDs (uploaded to Roblox public library).
-- Replace with your own once you have custom animations.
local ACTION_TO_ID: { [string]: string } = {
	m1_1 = "rbxassetid://7095012408",
	m1_2 = "rbxassetid://7095020310",
	m1_3 = "rbxassetid://7095007441",
	m1_4 = "rbxassetid://7095004849",
	idle = "rbxassetid://507766388",
	dash = "rbxassetid://7099235381",
	block = "rbxassetid://7095000937",
}

local function loadTrack(animator: Animator, animId: string): AnimationTrack
	local cached = activeTracks[animId]
	if cached then
		return cached
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = animId
	local track = animator:LoadAnimation(anim)
	activeTracks[animId] = track
	return track
end

local function getAnimator(): Animator?
	local char = localPlayer.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return nil
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	return animator
end

function AnimationController:PlayActionId(animId: string, fadeTime: number?)
	local animator = getAnimator()
	if not animator then
		return
	end
	local track = loadTrack(animator, animId)
	track:Play(fadeTime or 0.15)
end

function AnimationController:PlayAction(action: string, fadeTime: number?)
	local id = ACTION_TO_ID[action]
	if not id then
		return
	end
	self:PlayActionId(id, fadeTime)
end

function AnimationController:Init()
	-- Reset cache on respawn.
	localPlayer.CharacterAdded:Connect(function()
		activeTracks = {}
	end)
end

return AnimationController
