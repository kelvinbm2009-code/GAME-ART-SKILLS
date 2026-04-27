--!strict
--[[
	HudController — Top-of-screen HUD with cash, gems, rate/sec, rebirth count.

	Also renders the bottom-left button row that opens panels (Inventory, Shop,
	Rebirth, Codes, Leaderboard, Settings).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Util = require(Shared:WaitForChild("Util"))

local ProfileController = require(script.Parent:WaitForChild("ProfileController"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local HudController = {}
HudController._labels = {} :: { [string]: TextLabel }
HudController._panelButtons = {} :: { [string]: TextButton }
HudController.PanelButtonClicked = nil :: any -- set in Start

local function ensureRoot(): ScreenGui
	local existing = pg:FindFirstChild("HUD")
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "HUD"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 10
	sg.Parent = pg
	return sg
end

local function makeStatPill(parent: Instance, name: string, color: Color3): (Frame, TextLabel)
	local pill = Instance.new("Frame")
	pill.Name = name
	pill.Size = UDim2.new(0, 200, 0, 44)
	pill.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	pill.BackgroundTransparency = 0.15
	pill.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = pill
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 2
	stroke.Parent = pill

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(0, 80, 1, 0)
	title.Position = UDim2.new(0, 12, 0, 0)
	title.Font = Enum.Font.GothamBlack
	title.Text = name:upper()
	title.TextColor3 = color
	title.TextScaled = false
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = pill

	local value = Instance.new("TextLabel")
	value.BackgroundTransparency = 1
	value.Size = UDim2.new(1, -100, 1, 0)
	value.Position = UDim2.new(0, 96, 0, 0)
	value.Font = Enum.Font.GothamBold
	value.Text = "0"
	value.TextColor3 = Color3.fromRGB(255, 255, 255)
	value.TextScaled = false
	value.TextSize = 22
	value.TextXAlignment = Enum.TextXAlignment.Left
	value.Parent = pill

	pill.Parent = parent
	return pill, value
end

local function makeButton(parent: Instance, text: string, color: Color3): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = text
	btn.Size = UDim2.new(0, 110, 0, 40)
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
	btn.BackgroundTransparency = 0.15
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.Font = Enum.Font.GothamBlack
	btn.TextColor3 = color
	btn.TextSize = 16
	btn.TextStrokeTransparency = 0.5
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = btn
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 2
	stroke.Parent = btn
	btn.Parent = parent
	return btn
end

function HudController:GetButton(name: string): TextButton?
	return self._panelButtons[name]
end

function HudController:Start()
	local Signal = require(Shared:WaitForChild("Signal"))
	self.PanelButtonClicked = Signal.new()

	local sg = ensureRoot()

	-- Top bar with stats
	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(0, 720, 0, 56)
	topBar.Position = UDim2.new(0.5, -360, 0, 8)
	topBar.BackgroundTransparency = 1
	topBar.Parent = sg

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 8)
	layout.Parent = topBar

	local _, cashLbl = makeStatPill(topBar, "Cash", Color3.fromRGB(120, 255, 140))
	local _, gemsLbl = makeStatPill(topBar, "Gems", Color3.fromRGB(120, 220, 255))
	local _, rateLbl = makeStatPill(topBar, "$/Sec", Color3.fromRGB(255, 220, 100))
	local _, rebirthLbl = makeStatPill(topBar, "Rebirth", Color3.fromRGB(255, 130, 200))

	self._labels.cash = cashLbl
	self._labels.gems = gemsLbl
	self._labels.rate = rateLbl
	self._labels.rebirth = rebirthLbl

	-- Bottom button row
	local bottomBar = Instance.new("Frame")
	bottomBar.Name = "Buttons"
	bottomBar.AnchorPoint = Vector2.new(0, 1)
	bottomBar.Position = UDim2.new(0, 16, 1, -16)
	bottomBar.Size = UDim2.new(0, 720, 0, 48)
	bottomBar.BackgroundTransparency = 1
	bottomBar.Parent = sg
	local btnLayout = Instance.new("UIListLayout")
	btnLayout.FillDirection = Enum.FillDirection.Horizontal
	btnLayout.Padding = UDim.new(0, 8)
	btnLayout.Parent = bottomBar

	local function addBtn(name: string, color: Color3)
		local btn = makeButton(bottomBar, name, color)
		btn.MouseButton1Click:Connect(function()
			self.PanelButtonClicked:Fire(name)
		end)
		self._panelButtons[name] = btn
	end
	addBtn("Inventory", Color3.fromRGB(255, 220, 100))
	addBtn("Shop", Color3.fromRGB(120, 255, 140))
	addBtn("Rebirth", Color3.fromRGB(255, 130, 200))
	addBtn("Codes", Color3.fromRGB(120, 220, 255))
	addBtn("Leaderboard", Color3.fromRGB(180, 140, 255))

	-- Subscribe to profile changes
	local function refresh()
		local p = ProfileController:Get()
		if not p then
			return
		end
		cashLbl.Text = "$" .. Util.formatNumber(p.cash or 0)
		gemsLbl.Text = Util.formatNumber(p.gems or 0)
		rebirthLbl.Text = tostring(p.rebirths or 0)
		rateLbl.Text = "$" .. Util.formatNumber(ProfileController.ratePerSec or 0)
	end
	ProfileController.Changed:Connect(refresh)
	-- also tick rate display every 0.5s in case server is silent
	task.spawn(function()
		while true do
			task.wait(0.5)
			refresh()
		end
	end)
end

return HudController
