--!strict
--[[
	CodesController — Text input for redeeming promo codes.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local UIKit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("UIKit"))
local HudController = require(script.Parent:WaitForChild("HudController"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local CodesController = {}

local function ensureRoot(): ScreenGui
	local existing = pg:FindFirstChild("CodesUI")
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "CodesUI"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 30
	sg.Parent = pg
	return sg
end

function CodesController:Open()
	local sg = ensureRoot()
	local overlay, panel = UIKit.modal(sg, "CodesPanel", UDim2.fromOffset(440, 240))
	UIKit.titleBar(panel, "Redeem Code")

	local input = Instance.new("TextBox")
	input.Size = UDim2.new(1, -32, 0, 44)
	input.Position = UDim2.new(0, 16, 0, 70)
	input.BackgroundColor3 = UIKit.colors.bgAccent
	input.BorderSizePixel = 0
	input.Font = Enum.Font.GothamBold
	input.TextColor3 = UIKit.colors.text
	input.TextSize = 18
	input.PlaceholderText = "Enter a code (e.g. RELEASE)…"
	input.PlaceholderColor3 = UIKit.colors.subtle
	input.ClearTextOnFocus = false
	UIKit.corner(input, 8)
	UIKit.stroke(input, UIKit.colors.gold, 2)
	input.Parent = panel

	local btn = UIKit.button(panel, "Redeem", UIKit.colors.gold)
	btn.AnchorPoint = Vector2.new(0.5, 1)
	btn.Position = UDim2.new(0.5, 0, 1, -16)
	btn.Size = UDim2.fromOffset(180, 44)
	btn.MouseButton1Click:Connect(function()
		local code = string.upper((input.Text or ""):gsub("%s+", ""))
		if #code == 0 then
			return
		end
		Net:FireServer("RequestRedeemCode", code)
		input.Text = ""
	end)

	overlay.Visible = true
end

function CodesController:Toggle()
	local sg = ensureRoot()
	local overlay = sg:FindFirstChild("CodesPanel") :: Frame?
	if overlay and overlay.Visible then
		overlay.Visible = false
	else
		self:Open()
	end
end

function CodesController:Start()
	HudController.PanelButtonClicked:Connect(function(name)
		if name == "Codes" then
			self:Toggle()
		end
	end)
end

return CodesController
