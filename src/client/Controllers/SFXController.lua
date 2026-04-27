--!strict
--[[
	SFXController — Sound pool with spatial sounds and music ducking.
]]

local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local SFXController = {}

local musicSound: Sound?
local masterVolume = 0.7
local musicVolume = 0.6
local sfxVolume = 0.9

function SFXController:Play(assetId: string, volume: number?)
	local s = Instance.new("Sound")
	s.SoundId = assetId
	s.Volume = (volume or 1) * sfxVolume * masterVolume
	s.Parent = SoundService
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
	task.delay(8, function()
		if s.Parent then
			s:Destroy()
		end
	end)
end

function SFXController:PlayAt(assetId: string, position: Vector3, volume: number?)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.5, 0.5, 0.5)
	anchor.Position = position
	anchor.Parent = Workspace
	local s = Instance.new("Sound")
	s.SoundId = assetId
	s.Volume = (volume or 1) * sfxVolume * masterVolume
	s.RollOffMaxDistance = 250
	s.RollOffMinDistance = 10
	s.Parent = anchor
	s:Play()
	s.Ended:Once(function()
		anchor:Destroy()
	end)
	task.delay(8, function()
		if anchor.Parent then
			anchor:Destroy()
		end
	end)
end

function SFXController:PlayMusic(assetId: string)
	if musicSound then
		musicSound:Destroy()
	end
	local s = Instance.new("Sound")
	s.SoundId = assetId
	s.Looped = true
	s.Volume = musicVolume * masterVolume
	s.Parent = SoundService
	s:Play()
	musicSound = s
end

function SFXController:SetVolumes(master: number, music: number, sfx: number)
	masterVolume = master
	musicVolume = music
	sfxVolume = sfx
	if musicSound then
		local s = musicSound
		s.Volume = musicVolume * masterVolume
	end
end

function SFXController:Init()
	Net:OnEvent("PlayMusic", function(assetId)
		if type(assetId) == "string" then
			self:PlayMusic(assetId)
		end
	end)
end

return SFXController
