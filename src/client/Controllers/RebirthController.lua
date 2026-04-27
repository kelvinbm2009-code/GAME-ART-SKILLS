--!strict
--[[
	RebirthController — Confirmation modal for rebirthing.

	Shows current rebirth count, the cost for the next rebirth, and a confirm button.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Util = require(Shared:WaitForChild("Util"))
local Constants = require(Shared:WaitForChild("Constants"))

local UIKit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("UIKit"))
local ProfileController = require(script.Parent:WaitForChild("ProfileController"))
local HudController = require(script.Parent:WaitForChild("HudController"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local RebirthController = {}

local function rebirthCost(rebirths: number): number
	return math.floor(
		Constants.Economy.REBIRTH_REQUIREMENT_BASE * (Constants.Economy.REBIRTH_REQUIREMENT_GROWTH ^ rebirths)
	)
end

local function ensureRoot(): ScreenGui
	local existing = pg:FindFirstChild("RebirthUI")
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "RebirthUI"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 30
	sg.Parent = pg
	return sg
end

function RebirthController:Open()
	local sg = ensureRoot()
	local overlay, panel = UIKit.modal(sg, "RebirthPanel", UDim2.fromOffset(440, 360))
	UIKit.titleBar(panel, "Rebirth")

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -32, 1, -120)
	body.Position = UDim2.new(0, 16, 0, 56)
	body.BackgroundTransparency = 1
	body.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.Padding = UDim.new(0, 10)
	layout.Parent = body

	local p = ProfileController:Get()
	local cur = p and p.rebirths or 0
	local cost = rebirthCost(cur)

	UIKit.label(
		body,
		string.format("Current rebirths: %d", cur),
		UDim2.new(1, 0, 0, 24),
		UIKit.colors.text,
		Enum.Font.GothamBold
	)
	UIKit.label(
		body,
		string.format("Next rebirth cost: $%s", Util.formatNumber(cost)),
		UDim2.new(1, 0, 0, 24),
		UIKit.colors.gold,
		Enum.Font.GothamBold
	)
	UIKit.label(
		body,
		string.format(
			"Reward: +%d%% income permanent, +%d gems",
			math.floor(Constants.Economy.REBIRTH_INCOME_BONUS * 100),
			Constants.Economy.REBIRTH_GEMS
		),
		UDim2.new(1, 0, 0, 24),
		UIKit.colors.primary,
		Enum.Font.GothamBold
	)
	UIKit.label(
		body,
		"Warning: this will REMOVE all your bosses and reset your cash.",
		UDim2.new(1, 0, 0, 48),
		UIKit.colors.danger,
		Enum.Font.GothamBold
	).TextWrapped =
		true

	local confirm = UIKit.button(panel, "REBIRTH", UIKit.colors.danger)
	confirm.AnchorPoint = Vector2.new(0.5, 1)
	confirm.Position = UDim2.new(0.5, 0, 1, -16)
	confirm.Size = UDim2.fromOffset(220, 44)
	confirm.MouseButton1Click:Connect(function()
		Net:FireServer("RequestRebirth")
		overlay.Visible = false
	end)

	overlay.Visible = true
end

function RebirthController:Toggle()
	local sg = ensureRoot()
	local overlay = sg:FindFirstChild("RebirthPanel") :: Frame?
	if overlay and overlay.Visible then
		overlay.Visible = false
	else
		self:Open()
	end
end

function RebirthController:Start()
	HudController.PanelButtonClicked:Connect(function(name)
		if name == "Rebirth" then
			self:Toggle()
		end
	end)
end

return RebirthController
