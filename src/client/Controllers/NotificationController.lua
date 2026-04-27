--!strict
--[[
	NotificationController — Toast notifications + scrolling broadcast feed.

	Two stacks:
		- Top-right toasts (NotifyClient): kind/text/color/duration
		- Top-center broadcast feed (BroadcastFeed): "PlayerA stole X from PlayerB"
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Constants = require(Shared:WaitForChild("Constants"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local NotificationController = {}
NotificationController._toastQueue = {}
NotificationController._feedQueue = {}

local function ensureScreenGui(name: string, displayOrder: number): ScreenGui
	local existing = pg:FindFirstChild(name)
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = name
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = displayOrder
	sg.Parent = pg
	return sg
end

local function showToast(payload: any)
	local sg = ensureScreenGui("Toasts", 50)
	local container = sg:FindFirstChild("Container") :: Frame?
	if not container then
		container = Instance.new("Frame")
		container.Name = "Container"
		container.AnchorPoint = Vector2.new(1, 0)
		container.Position = UDim2.new(1, -16, 0, 90)
		container.Size = UDim2.new(0, 360, 1, -100)
		container.BackgroundTransparency = 1
		container.Parent = sg
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Vertical
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		layout.VerticalAlignment = Enum.VerticalAlignment.Top
		layout.Padding = UDim.new(0, 8)
		layout.Parent = container
	end

	local toast = Instance.new("Frame")
	toast.Size = UDim2.new(1, 0, 0, 56)
	toast.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	toast.BackgroundTransparency = 0.1
	toast.BorderSizePixel = 0
	local stroke = Instance.new("UIStroke")
	stroke.Color = if typeof(payload.color) == "Color3" then payload.color else Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 2
	stroke.Parent = toast
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = toast

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -16, 1, 0)
	label.Position = UDim2.new(0, 8, 0, 0)
	label.Font = Enum.Font.GothamBold
	label.Text = tostring(payload.text or "")
	label.TextColor3 = if typeof(payload.color) == "Color3" then payload.color else Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.4
	label.TextScaled = true
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = toast

	toast.Parent = container
	-- Slide in
	toast.Position = UDim2.new(1, 60, 0, 0) -- handled by layout, but tween a fade
	toast.BackgroundTransparency = 1
	for _, child in ipairs(toast:GetDescendants()) do
		if child:IsA("UIStroke") then
			child.Transparency = 1
		end
	end
	TweenService:Create(toast, TweenInfo.new(Constants.UI.HUD_FADE_TIME), { BackgroundTransparency = 0.1 }):Play()

	local dur = (typeof(payload.duration) == "number") and payload.duration or Constants.UI.NOTIFICATION_DURATION
	task.delay(dur, function()
		if toast.Parent then
			TweenService:Create(toast, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			task.wait(0.32)
			toast:Destroy()
		end
	end)
end

local function showBroadcast(entry: any)
	local sg = ensureScreenGui("Broadcast", 51)
	local container = sg:FindFirstChild("Container") :: Frame?
	if not container then
		container = Instance.new("Frame")
		container.Name = "Container"
		container.AnchorPoint = Vector2.new(0.5, 0)
		container.Position = UDim2.new(0.5, 0, 0, 70)
		container.Size = UDim2.new(0, 700, 0, 36)
		container.BackgroundTransparency = 1
		container.Parent = sg
	end

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
	label.BackgroundTransparency = 0.15
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamBlack
	label.Text = tostring(entry.text or "")
	label.TextColor3 = if entry.kind == "steal" then Color3.fromRGB(255, 100, 100) else Color3.fromRGB(255, 220, 100)
	label.TextScaled = true
	label.TextStrokeTransparency = 0.4
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = label
	label.Parent = container
	-- pop animation
	label.Position = UDim2.new(0, 0, -1.5, 0)
	TweenService:Create(
		label,
		TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = UDim2.new(0, 0, 0, 0) }
	):Play()
	task.delay(4, function()
		TweenService:Create(
			label,
			TweenInfo.new(0.3),
			{ Position = UDim2.new(0, 0, -1.5, 0), TextTransparency = 1, BackgroundTransparency = 1 }
		):Play()
		task.wait(0.32)
		label:Destroy()
	end)
end

function NotificationController:Start()
	Net:OnEvent("NotifyClient", function(payload)
		showToast(payload)
	end)
	Net:OnEvent("BroadcastFeed", function(entry)
		showBroadcast(entry)
	end)
end

return NotificationController
