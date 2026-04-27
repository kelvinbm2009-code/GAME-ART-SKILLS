--!strict
--[[
	NotificationController — Toast notifications with queue and stacking.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))

local NotificationController = {}

local KIND_COLORS = {
	info = Color3.fromRGB(80, 160, 220),
	warn = Color3.fromRGB(220, 160, 50),
	error = Color3.fromRGB(220, 60, 60),
	success = Color3.fromRGB(80, 200, 120),
}

local screenGui: ScreenGui?
local container: Frame?

local function ensureUI()
	if screenGui then
		return
	end
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	screenGui = Instance.new("ScreenGui")
	;(screenGui :: ScreenGui).Name = "Notifications"
	;(screenGui :: ScreenGui).ResetOnSpawn = false
	;(screenGui :: ScreenGui).IgnoreGuiInset = true
	;(screenGui :: ScreenGui).DisplayOrder = 50
	;(screenGui :: ScreenGui).Parent = pg

	container = Instance.new("Frame")
	;(container :: Frame).BackgroundTransparency = 1
	;(container :: Frame).AnchorPoint = Vector2.new(1, 0)
	;(container :: Frame).Position = UDim2.new(1, -20, 0, 60)
	;(container :: Frame).Size = UDim2.new(0, 360, 1, -120)
	;(container :: Frame).Parent = screenGui

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = container
end

local function makeToast(payload: any): Frame
	local kind = (payload and payload.kind) or "info"
	local color = KIND_COLORS[kind] or KIND_COLORS.info
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
	frame.BorderSizePixel = 0
	frame.Size = UDim2.new(1, 0, 0, 60)
	frame.BackgroundTransparency = 0.05

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame

	local stripe = Instance.new("Frame")
	stripe.BackgroundColor3 = color
	stripe.BorderSizePixel = 0
	stripe.Size = UDim2.new(0, 4, 1, 0)
	stripe.Position = UDim2.fromOffset(0, 0)
	stripe.Parent = frame
	local stripeC = Instance.new("UICorner")
	stripeC.CornerRadius = UDim.new(0, 4)
	stripeC.Parent = stripe

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.new(0, 14, 0, 6)
	title.Size = UDim2.new(1, -20, 0, 18)
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = color
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = string.upper(kind)
	title.Parent = frame

	local body = Instance.new("TextLabel")
	body.BackgroundTransparency = 1
	body.Position = UDim2.new(0, 14, 0, 24)
	body.Size = UDim2.new(1, -20, 1, -28)
	body.Font = Enum.Font.Gotham
	body.TextColor3 = Color3.fromRGB(230, 230, 235)
	body.TextSize = 14
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Text = (payload and payload.text) or ""
	body.Parent = frame

	return frame
end

function NotificationController:Push(payload: any)
	ensureUI()
	if not container then
		return
	end
	local toast = makeToast(payload)
	toast.Position = UDim2.new(1, 380, 0, 0)
	toast.Parent = container

	local easeIn = TweenService:Create(toast, TweenInfo.new(Constants.UI.TWEEN_FAST, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 0, 0, 0),
	})
	easeIn:Play()
	local life = (payload and payload.duration) or Constants.UI.NOTIFICATION_DURATION
	task.delay(life, function()
		local easeOut = TweenService:Create(toast, TweenInfo.new(Constants.UI.TWEEN_MED, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Position = UDim2.new(1, 380, 0, 0),
			BackgroundTransparency = 1,
		})
		easeOut:Play()
		easeOut.Completed:Wait()
		toast:Destroy()
	end)
end

function NotificationController:Init()
	Net:OnEvent("NotifyClient", function(payload)
		self:Push(payload)
	end)
end

return NotificationController
