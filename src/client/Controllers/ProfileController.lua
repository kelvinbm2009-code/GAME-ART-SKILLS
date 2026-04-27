--!strict
--[[
	ProfileController — Local cache of the player's profile, with diff-merge on updates.

	Other controllers subscribe to `Changed:Connect(profile, partial)` to react.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Signal = require(Shared:WaitForChild("Signal"))

local ProfileController = {}
ProfileController.profile = nil :: any
ProfileController.ratePerSec = 0
ProfileController.Changed = Signal.new()

function ProfileController:SetProfile(p: any)
	self.profile = p
	self.Changed:Fire(p, p)
end

function ProfileController:Get(): any
	return self.profile
end

function ProfileController:GetCash(): number
	return self.profile and self.profile.cash or 0
end

function ProfileController:GetGems(): number
	return self.profile and self.profile.gems or 0
end

function ProfileController:GetRebirths(): number
	return self.profile and self.profile.rebirths or 0
end

function ProfileController:Start()
	Net:OnEvent("ProfileLoaded", function(p: any)
		self:SetProfile(p)
	end)
	Net:OnEvent("ProfileUpdated", function(partial: any)
		if not self.profile then
			self.profile = {}
		end
		for k, v in pairs(partial) do
			if k == "ratePerSec" then
				self.ratePerSec = v
			else
				self.profile[k] = v
			end
		end
		self.Changed:Fire(self.profile, partial)
	end)
end

return ProfileController
