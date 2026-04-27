--!strict
--[[
	Client bootstrap for "Steal a Boss".

	Wires up all controllers, then asks the server for the initial profile.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local player = Players.LocalPlayer
assert(player, "LocalPlayer missing")

-- Pre-load Remotes (so subsequent FireServer calls don't yield)
require(Shared:WaitForChild("Remotes"))

local Controllers = script:WaitForChild("Controllers")
local controllerOrder = {
	"ProfileController",
	"NotificationController",
	"HudController",
	"InteractController",
	"InventoryController",
	"ShopController",
	"RebirthController",
	"CodesController",
	"LeaderboardController",
	"EventController",
	"StealVisualController",
	"InputController",
}

local started = {}

local function safeStart(name: string)
	local mod = Controllers:FindFirstChild(name)
	if not mod then
		warn(`[Client] Missing controller: {name}`)
		return
	end
	local ok, ctl = pcall(require, mod)
	if not ok then
		warn(`[Client] require({name}) failed: {tostring(ctl)}`)
		return
	end
	if type(ctl) == "table" and type(ctl.Start) == "function" then
		local ok2, err = pcall(function()
			ctl:Start()
		end)
		if not ok2 then
			warn(`[Client] {name}:Start failed: {tostring(err)}`)
		end
	end
	started[name] = ctl
end

print("[StealABoss] Client boot…")
for _, name in ipairs(controllerOrder) do
	safeStart(name)
end

-- Pull profile from server
task.spawn(function()
	local ok, profile = pcall(function()
		return Net:Invoke("GetProfile")
	end)
	if ok and profile and started.ProfileController then
		(started.ProfileController :: any):SetProfile(profile)
	end
end)

print("[StealABoss] Client boot complete.")
