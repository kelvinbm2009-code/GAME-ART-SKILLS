--!strict
--[[
	LeaderboardController — Renders the top-N panel with category tabs.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Util = require(Shared:WaitForChild("Util"))

local UIKit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("UIKit"))
local HudController = require(script.Parent:WaitForChild("HudController"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local LeaderboardController = {}
LeaderboardController._latest = nil :: any?

local function ensureRoot(): ScreenGui
	local existing = pg:FindFirstChild("LeaderboardUI")
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "LeaderboardUI"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 30
	sg.Parent = pg
	return sg
end

local function fmtValue(category: string, value: number): string
	if category == "NetWorth" then
		return "$" .. Util.formatNumber(value)
	end
	return Util.formatNumber(value)
end

local function buildList(panel: Frame, rows: any, category: string)
	local listName = "List_" .. category
	local existing = panel:FindFirstChild(listName)
	if existing then
		existing:Destroy()
	end
	local list = UIKit.scrollList(panel, listName)
	list.Position = UDim2.new(0, 8, 0, 96)
	list.Size = UDim2.new(1, -16, 1, -104)
	if not rows or not rows[category] then
		UIKit.label(list, "  No data yet — wait a moment…", UDim2.new(1, -16, 0, 60), UIKit.colors.subtle).Parent =
			list
		return
	end
	for i, row in ipairs(rows[category]) do
		local entry = Instance.new("Frame")
		entry.Size = UDim2.new(1, -8, 0, 36)
		entry.BackgroundColor3 = UIKit.colors.bgAccent
		entry.BorderSizePixel = 0
		UIKit.corner(entry, 8)
		UIKit.stroke(entry, UIKit.colors.stroke, 1)
		entry.Parent = list

		local rank = Instance.new("TextLabel")
		rank.BackgroundTransparency = 1
		rank.Size = UDim2.new(0, 50, 1, 0)
		rank.Position = UDim2.new(0, 8, 0, 0)
		rank.Font = Enum.Font.GothamBlack
		rank.TextColor3 = UIKit.colors.gold
		rank.TextSize = 18
		rank.TextXAlignment = Enum.TextXAlignment.Center
		rank.Text = "#" .. tostring(i)
		rank.Parent = entry

		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Size = UDim2.new(0.5, 0, 1, 0)
		name.Position = UDim2.new(0, 64, 0, 0)
		name.Font = Enum.Font.GothamBold
		name.TextColor3 = UIKit.colors.text
		name.TextSize = 16
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.Text = row.name or "???"
		name.Parent = entry

		local val = Instance.new("TextLabel")
		val.BackgroundTransparency = 1
		val.AnchorPoint = Vector2.new(1, 0)
		val.Size = UDim2.new(0.4, -16, 1, 0)
		val.Position = UDim2.new(1, -12, 0, 0)
		val.Font = Enum.Font.GothamBold
		val.TextColor3 = UIKit.colors.primary
		val.TextSize = 16
		val.TextXAlignment = Enum.TextXAlignment.Right
		val.Text = fmtValue(category, row.value or 0)
		val.Parent = entry
	end
end

function LeaderboardController:Open()
	local sg = ensureRoot()
	local overlay, panel = UIKit.modal(sg, "LeaderboardPanel", UDim2.fromOffset(560, 600))
	UIKit.titleBar(panel, "Leaderboard")

	local tabs = Instance.new("Frame")
	tabs.Size = UDim2.new(1, -16, 0, 36)
	tabs.Position = UDim2.new(0, 8, 0, 50)
	tabs.BackgroundTransparency = 1
	tabs.Parent = panel
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.Parent = tabs

	local cats = { "NetWorth", "Rebirths", "BossesOwned" }
	local function show(cat: string)
		buildList(panel, self._latest, cat)
	end
	for _, cat in ipairs(cats) do
		local b = UIKit.button(tabs, cat, UIKit.colors.gold)
		b.Size = UDim2.new(0, 140, 1, 0)
		b.MouseButton1Click:Connect(function()
			show(cat)
		end)
	end

	show("NetWorth")
	overlay.Visible = true
end

function LeaderboardController:Toggle()
	local sg = ensureRoot()
	local overlay = sg:FindFirstChild("LeaderboardPanel") :: Frame?
	if overlay and overlay.Visible then
		overlay.Visible = false
	else
		self:Open()
	end
end

function LeaderboardController:Start()
	Net:OnEvent("LeaderboardUpdated", function(rows)
		self._latest = rows
	end)
	HudController.PanelButtonClicked:Connect(function(name)
		if name == "Leaderboard" then
			self:Toggle()
		end
	end)
end

return LeaderboardController
