--!strict
--[[
	EventController — Renders a banner at the top of the screen when an event is active.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Util = require(Shared:WaitForChild("Util"))

local UIKit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("UIKit"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local EventController = {}
EventController._endsAt = 0
EventController._active = nil

local function ensureRoot(): ScreenGui
	local existing = pg:FindFirstChild("EventBannerUI")
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "EventBannerUI"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 25
	sg.Parent = pg
	return sg
end

local function show(payload: any)
	local sg = ensureRoot()
	local existing = sg:FindFirstChild("Banner")
	if existing then
		existing:Destroy()
	end
	local banner = Instance.new("Frame")
	banner.Name = "Banner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 110)
	banner.Size = UDim2.fromOffset(560, 56)
	banner.BackgroundColor3 = if typeof(payload.color) == "Color3" then payload.color else Color3.fromRGB(255, 200, 60)
	banner.BackgroundTransparency = 0.15
	UIKit.corner(banner, 12)
	UIKit.stroke(banner, Color3.fromRGB(255, 255, 255), 2)
	banner.Parent = sg

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -120, 1, 0)
	title.Position = UDim2.new(0, 16, 0, 0)
	title.Font = Enum.Font.GothamBlack
	title.TextColor3 = Color3.fromRGB(20, 20, 30)
	title.TextSize = 22
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = string.format("%s — %s", payload.displayName or "Event", payload.description or "")
	title.TextWrapped = true
	title.Parent = banner

	local timer = Instance.new("TextLabel")
	timer.BackgroundTransparency = 1
	timer.AnchorPoint = Vector2.new(1, 0.5)
	timer.Size = UDim2.fromOffset(110, 32)
	timer.Position = UDim2.new(1, -12, 0.5, 0)
	timer.Font = Enum.Font.GothamBlack
	timer.TextColor3 = Color3.fromRGB(20, 20, 30)
	timer.TextSize = 22
	timer.Name = "Timer"
	timer.Parent = banner

	EventController._endsAt = os.clock() + (payload.secsRemaining or 0)
	EventController._active = banner

	task.spawn(function()
		while banner.Parent and EventController._active == banner do
			local left = math.max(EventController._endsAt - os.clock(), 0)
			timer.Text = Util.formatTime(left)
			if left <= 0 then
				break
			end
			task.wait(1)
		end
		if banner.Parent then
			TweenService:Create(banner, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			task.wait(0.32)
			banner:Destroy()
		end
	end)
end

function EventController:Start()
	Net:OnEvent("EventStarted", show)
	Net:OnEvent("EventState", show)
	Net:OnEvent("EventEnded", function()
		EventController._active = nil
	end)
end

return EventController
