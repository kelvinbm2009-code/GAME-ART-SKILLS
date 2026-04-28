--!strict
--[[
	UIController — Builds and manages all in-game UI procedurally.

	Screens owned: MainMenu, HUD, SkillsBar, Inventory, Shop, Settings, DamageNumbers.
	Each screen is built lazily and toggled via :Toggle(name). Tweens use TweenService.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Util = require(Shared:WaitForChild("Util"))
local Net = require(Shared:WaitForChild("Net"))
local Animes = require(Shared:WaitForChild("Configs"):WaitForChild("Animes"))
local Items = require(Shared:WaitForChild("Configs"):WaitForChild("Items"))

local UIController = {}
local controllers: any

local localPlayer = Players.LocalPlayer
local profile: any = nil

local screenGui: ScreenGui?
local screens: { [string]: GuiObject } = {}

-- ───── Theme helpers ──────────────────────────────────────────────────────────
local THEME = {
	bg = Color3.fromRGB(16, 18, 24),
	bgSoft = Color3.fromRGB(26, 30, 40),
	accent = Color3.fromRGB(100, 200, 255),
	accentWarn = Color3.fromRGB(255, 180, 60),
	accentErr = Color3.fromRGB(255, 80, 80),
	accentOk = Color3.fromRGB(80, 220, 140),
	text = Color3.fromRGB(235, 240, 245),
	textDim = Color3.fromRGB(160, 170, 180),
	stroke = Color3.fromRGB(60, 70, 90),
}

local function corner(parent: Instance, radius: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 10)
	c.Parent = parent
	return c
end

local function stroke(parent: Instance, thickness: number?, color: Color3?)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1
	s.Color = color or THEME.stroke
	s.Parent = parent
	return s
end

local function frame(props: { [string]: any }): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = THEME.bg
	f.BorderSizePixel = 0
	for k, v in pairs(props) do
		(f :: any)[k] = v
	end
	return f
end

local function label(props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 16
	l.TextColor3 = THEME.text
	l.TextXAlignment = Enum.TextXAlignment.Left
	for k, v in pairs(props) do
		(l :: any)[k] = v
	end
	return l
end

local function button(props: { [string]: any }): TextButton
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = THEME.bgSoft
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextColor3 = THEME.text
	for k, v in pairs(props) do
		(b :: any)[k] = v
	end
	corner(b, 8)
	stroke(b)

	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(Constants.UI.TWEEN_FAST), { BackgroundColor3 = THEME.accent, TextColor3 = THEME.bg }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(Constants.UI.TWEEN_FAST), { BackgroundColor3 = THEME.bgSoft, TextColor3 = THEME.text }):Play()
	end)
	return b
end

local function progressBar(parent: Instance, color: Color3): (Frame, Frame)
	local bg = frame({ BackgroundColor3 = THEME.bgSoft, Size = UDim2.new(1, 0, 0, 16), Parent = parent })
	corner(bg, 6)
	stroke(bg)
	local fill = frame({ BackgroundColor3 = color, Size = UDim2.new(1, 0, 1, 0), Parent = bg, ZIndex = 2 })
	corner(fill, 6)
	return bg, fill
end

local function ensureGui()
	if screenGui then
		return
	end
	local pg = localPlayer:WaitForChild("PlayerGui")
	screenGui = Instance.new("ScreenGui")
	;(screenGui :: ScreenGui).Name = "MortalGui"
	;(screenGui :: ScreenGui).ResetOnSpawn = false
	;(screenGui :: ScreenGui).IgnoreGuiInset = true
	;(screenGui :: ScreenGui).DisplayOrder = 10
	;(screenGui :: ScreenGui).Parent = pg
end

-- ───── HUD ────────────────────────────────────────────────────────────────────
local hudRefs: any = {}

local function buildHud(): Frame
	local root = frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Name = "HUD" })

	-- Top-left: portrait + level + bars
	local panel = frame({
		Size = UDim2.new(0, 320, 0, 120),
		Position = UDim2.fromOffset(20, 20),
		BackgroundColor3 = THEME.bg,
		BackgroundTransparency = 0.15,
		Parent = root,
	})
	corner(panel, 12)
	stroke(panel)

	local portrait = frame({
		Size = UDim2.fromOffset(80, 80),
		Position = UDim2.fromOffset(20, 20),
		BackgroundColor3 = THEME.bgSoft,
		Parent = panel,
	})
	corner(portrait, 999)
	stroke(portrait, 2, THEME.accent)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = `https://www.roblox.com/headshot-thumbnail/image?userId={localPlayer.UserId}&width=150&height=150`
	img.Parent = portrait

	local nameLabel = label({
		Position = UDim2.fromOffset(120, 16),
		Size = UDim2.new(1, -130, 0, 22),
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		Text = localPlayer.DisplayName,
		Parent = panel,
	})
	hudRefs.name = nameLabel

	local lvlLabel = label({
		Position = UDim2.fromOffset(120, 38),
		Size = UDim2.new(1, -130, 0, 16),
		Font = Enum.Font.Gotham,
		TextSize = 14,
		TextColor3 = THEME.textDim,
		Text = "Lv 1",
		Parent = panel,
	})
	hudRefs.lvl = lvlLabel

	local hpBg, hpFill = progressBar(panel, Color3.fromRGB(220, 80, 80))
	hpBg.Position = UDim2.fromOffset(120, 60)
	hpBg.Size = UDim2.new(0, 180, 0, 12)
	hudRefs.hpFill = hpFill

	local enBg, enFill = progressBar(panel, Color3.fromRGB(120, 200, 255))
	enBg.Position = UDim2.fromOffset(120, 76)
	enBg.Size = UDim2.new(0, 180, 0, 8)
	hudRefs.enFill = enFill

	local stBg, stFill = progressBar(panel, Color3.fromRGB(220, 200, 110))
	stBg.Position = UDim2.fromOffset(120, 88)
	stBg.Size = UDim2.new(0, 180, 0, 6)
	hudRefs.stFill = stFill

	local xpBg, xpFill = progressBar(panel, Color3.fromRGB(180, 120, 255))
	xpBg.Position = UDim2.fromOffset(120, 98)
	xpBg.Size = UDim2.new(0, 180, 0, 5)
	hudRefs.xpFill = xpFill

	-- Block / state indicator (shows above the bars when active).
	local stateBadge = label({
		Position = UDim2.fromOffset(120, 6),
		Size = UDim2.new(0, 180, 0, 14),
		Text = "",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Visible = false,
		Parent = panel,
	})
	hudRefs.stateBadge = stateBadge

	-- Top-right: beli + fruit indicator
	local beliPanel = frame({
		Size = UDim2.fromOffset(220, 50),
		Position = UDim2.new(1, -240, 0, 20),
		BackgroundColor3 = THEME.bg,
		BackgroundTransparency = 0.2,
		Parent = root,
	})
	corner(beliPanel, 10)
	stroke(beliPanel)
	label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0, 20, 1, 0),
		Text = "₿",
		TextColor3 = THEME.accentWarn,
		TextSize = 22,
		Font = Enum.Font.GothamBold,
		Parent = beliPanel,
	})
	local beliText = label({
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Text = "0",
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		Parent = beliPanel,
	})
	hudRefs.beli = beliText

	local fruitPanel = frame({
		Size = UDim2.fromOffset(220, 36),
		Position = UDim2.new(1, -240, 0, 78),
		BackgroundColor3 = THEME.bg,
		BackgroundTransparency = 0.2,
		Parent = root,
	})
	corner(fruitPanel, 10)
	stroke(fruitPanel, 1, THEME.accent)
	local fruitText = label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = "No fruit (press N)",
		TextSize = 14,
		Font = Enum.Font.GothamMedium,
		TextColor3 = THEME.accent,
		Parent = fruitPanel,
	})
	hudRefs.fruit = fruitText

	-- Bottom: skills bar
	local skillBar = frame({
		Size = UDim2.fromOffset(420, 70),
		Position = UDim2.new(0.5, -210, 1, -90),
		BackgroundColor3 = THEME.bg,
		BackgroundTransparency = 0.15,
		Parent = root,
	})
	corner(skillBar, 12)
	stroke(skillBar)
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, 4)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Parent = skillBar
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = skillBar

	hudRefs.slots = {}
	local slotKeys = { "skill1", "skill2", "skill3", "skill4", "skill5", "skill6" }
	local slotLabels = { "Q", "E", "R", "F", "T", "Z" }
	for i, key in ipairs(slotKeys) do
		local slot = frame({
			Size = UDim2.fromOffset(60, 60),
			BackgroundColor3 = THEME.bgSoft,
			Parent = skillBar,
			LayoutOrder = i,
		})
		corner(slot, 8)
		stroke(slot)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -4, 0, 2),
			Size = UDim2.fromOffset(20, 16),
			Text = slotLabels[i],
			TextSize = 13,
			TextColor3 = THEME.accent,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = slot,
		})
		local nameLbl = label({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -4),
			Size = UDim2.new(1, -4, 0, 16),
			Text = "—",
			TextSize = 11,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = THEME.textDim,
			Parent = slot,
		})
		local cdMask = frame({
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			Parent = slot,
			ZIndex = 5,
			Visible = false,
		})
		corner(cdMask, 8)
		local cdLbl = label({
			Size = UDim2.fromScale(1, 1),
			Text = "",
			TextSize = 18,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = cdMask,
			ZIndex = 6,
		})
		hudRefs.slots[key] = { slot = slot, name = nameLbl, mask = cdMask, cdLbl = cdLbl }
	end

	return root
end

local function refreshHud()
	if not profile or not hudRefs.hpFill then
		return
	end
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		local r = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		TweenService:Create(hudRefs.hpFill, TweenInfo.new(0.2), { Size = UDim2.new(r, 0, 1, 0) }):Play()
	end
	if char then
		local energy = (char :: any):GetAttribute("Energy") or 0
		local maxE = (char :: any):GetAttribute("MaxEnergy") or 100
		TweenService:Create(hudRefs.enFill, TweenInfo.new(0.2), { Size = UDim2.new(energy / math.max(maxE, 1), 0, 1, 0) }):Play()

		if hudRefs.stFill then
			local stamina = (char :: any):GetAttribute("Stamina") or 0
			local maxS = (char :: any):GetAttribute("MaxStamina") or 100
			TweenService:Create(hudRefs.stFill, TweenInfo.new(0.15), { Size = UDim2.new(stamina / math.max(maxS, 1), 0, 1, 0) }):Play()
		end

		if hudRefs.stateBadge then
			local now = workspace:GetServerTimeNow()
			local stunnedUntil = (char :: any):GetAttribute("StunnedUntil") or 0
			local recoveryUntil = (char :: any):GetAttribute("RecoveryUntil") or 0
			local blocking = (char :: any):GetAttribute("Blocking") or false
			local dashing = (char :: any):GetAttribute("Dashing") or false
			if now < stunnedUntil then
				hudRefs.stateBadge.Text = "STUNNED"
				hudRefs.stateBadge.TextColor3 = Color3.fromRGB(255, 110, 110)
				hudRefs.stateBadge.Visible = true
			elseif blocking then
				hudRefs.stateBadge.Text = "BLOCK"
				hudRefs.stateBadge.TextColor3 = Color3.fromRGB(180, 220, 255)
				hudRefs.stateBadge.Visible = true
			elseif dashing then
				hudRefs.stateBadge.Text = "DASH"
				hudRefs.stateBadge.TextColor3 = Color3.fromRGB(220, 240, 180)
				hudRefs.stateBadge.Visible = true
			elseif now < recoveryUntil then
				hudRefs.stateBadge.Text = "RECOVERY"
				hudRefs.stateBadge.TextColor3 = Color3.fromRGB(220, 200, 140)
				hudRefs.stateBadge.Visible = true
			else
				hudRefs.stateBadge.Visible = false
			end
		end
	end
	hudRefs.lvl.Text = `Lv {profile.level or 1}`
	hudRefs.beli.Text = Util.formatNumber(profile.beli or 0)
	local cur = profile.currentAnime
	if cur then
		local def = Animes.getById(cur)
		hudRefs.fruit.Text = def and def.name or cur
	else
		hudRefs.fruit.Text = "No fruit (press N)"
	end

	-- XP bar
	local lvl = profile.level or 1
	local needed = Util.xpForLevel(lvl, Constants.Progression.XP_BASE, Constants.Progression.XP_GROWTH)
	local r = math.clamp((profile.xp or 0) / needed, 0, 1)
	TweenService:Create(hudRefs.xpFill, TweenInfo.new(0.2), { Size = UDim2.new(r, 0, 1, 0) }):Play()

	-- Skills bar names
	if cur then
		local def = Animes.getById(cur)
		if def then
			local skillsByBind: { [string]: any } = {}
			for _, s in ipairs(def.skills) do
				skillsByBind[s.bind] = s
			end
			for key, refs in pairs(hudRefs.slots) do
				local s = skillsByBind[key] or (key == "skill6" and skillsByBind["ult"]) or nil
				refs.name.Text = (s and s.name) or "—"
			end
		end
	else
		for _, refs in pairs(hudRefs.slots) do
			refs.name.Text = "—"
		end
	end
end

-- ───── MAIN MENU ──────────────────────────────────────────────────────────────
local function buildMainMenu(): Frame
	local root = frame({
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = THEME.bg,
		BackgroundTransparency = 0.05,
		Name = "MainMenu",
		ZIndex = 30,
	})

	label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 80),
		Size = UDim2.new(1, 0, 0, 80),
		Text = "MortalGGG57",
		Font = Enum.Font.GothamBlack,
		TextSize = 64,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = root,
		ZIndex = 31,
	})
	label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 160),
		Size = UDim2.new(1, 0, 0, 30),
		Text = "Anime Adventure RPG",
		Font = Enum.Font.GothamMedium,
		TextSize = 20,
		TextColor3 = THEME.textDim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = root,
		ZIndex = 31,
	})

	local container = frame({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromOffset(280, 240),
		BackgroundTransparency = 1,
		Parent = root,
		ZIndex = 31,
	})
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 12)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Parent = container

	local play = button({
		Size = UDim2.fromOffset(280, 50),
		Text = "PLAY",
		Parent = container,
		LayoutOrder = 1,
		ZIndex = 32,
	})
	play.MouseButton1Click:Connect(function()
		UIController:HideScreen("MainMenu")
	end)

	local settings = button({
		Size = UDim2.fromOffset(280, 50),
		Text = "SETTINGS",
		Parent = container,
		LayoutOrder = 2,
		ZIndex = 32,
	})
	settings.MouseButton1Click:Connect(function()
		UIController:Toggle("Settings")
	end)

	local credits = button({
		Size = UDim2.fromOffset(280, 50),
		Text = "CREDITS",
		Parent = container,
		LayoutOrder = 3,
		ZIndex = 32,
	})
	credits.MouseButton1Click:Connect(function()
		controllers.NotificationController:Push({ kind = "info", text = "Framework by Devin & you. Made with Rojo." })
	end)

	return root
end

-- ───── INVENTORY ──────────────────────────────────────────────────────────────
local invRefs: any = {}

local function buildInventory(): Frame
	local root = frame({
		Size = UDim2.fromOffset(720, 480),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = THEME.bg,
		Name = "Inventory",
		Visible = false,
		ZIndex = 20,
	})
	corner(root, 14)
	stroke(root)

	label({
		Position = UDim2.fromOffset(20, 14),
		Size = UDim2.new(1, -40, 0, 28),
		Text = "Inventory",
		Font = Enum.Font.GothamBold,
		TextSize = 24,
		Parent = root,
		ZIndex = 21,
	})

	local close = button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(34, 34),
		Text = "✕",
		Parent = root,
		ZIndex = 21,
	})
	close.MouseButton1Click:Connect(function()
		UIController:HideScreen("Inventory")
	end)

	local grid = Instance.new("ScrollingFrame")
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.Position = UDim2.fromOffset(20, 60)
	grid.Size = UDim2.new(1, -40, 1, -80)
	grid.ScrollBarThickness = 6
	grid.CanvasSize = UDim2.new()
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.Parent = root

	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(150, 90)
	layout.CellPadding = UDim2.fromOffset(10, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	invRefs.grid = grid
	return root
end

local function refreshInventory()
	if not invRefs.grid or not profile then
		return
	end
	for _, child in ipairs(invRefs.grid:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for itemKey, count in pairs(profile.inventory or {}) do
		local item = Items[itemKey]
		if item then
			local card = frame({
				BackgroundColor3 = THEME.bgSoft,
				Parent = invRefs.grid,
			})
			corner(card, 8)
			stroke(card)
			local icon = Instance.new("ImageLabel")
			icon.BackgroundTransparency = 1
			icon.Position = UDim2.fromOffset(8, 8)
			icon.Size = UDim2.fromOffset(40, 40)
			icon.Image = item.icon or ""
			icon.Parent = card
			label({
				Position = UDim2.fromOffset(56, 6),
				Size = UDim2.new(1, -60, 0, 18),
				Text = item.displayName,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				Parent = card,
			})
			label({
				Position = UDim2.fromOffset(56, 22),
				Size = UDim2.new(1, -60, 0, 14),
				Text = `x{count}`,
				TextSize = 12,
				TextColor3 = THEME.textDim,
				Parent = card,
			})
			label({
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 8, 1, -6),
				Size = UDim2.new(1, -16, 0, 14),
				Text = item.rarity,
				TextSize = 11,
				TextColor3 = THEME.accent,
				Parent = card,
			})
			if item.type == "fruit" and item.appliesAnime then
				local btn = button({
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -6, 1, -6),
					Size = UDim2.fromOffset(48, 22),
					Text = "Eat",
					Parent = card,
					TextSize = 12,
				})
				btn.MouseButton1Click:Connect(function()
					Net:FireServer("FruitEquipRequest", item.appliesAnime)
				end)
			end
		end
	end
end

-- ───── SETTINGS ───────────────────────────────────────────────────────────────
local function buildSettings(): Frame
	local root = frame({
		Size = UDim2.fromOffset(560, 420),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = THEME.bg,
		Name = "Settings",
		Visible = false,
		ZIndex = 25,
	})
	corner(root, 14)
	stroke(root)

	label({
		Position = UDim2.fromOffset(20, 14),
		Size = UDim2.new(1, -40, 0, 28),
		Text = "Settings",
		Font = Enum.Font.GothamBold,
		TextSize = 24,
		Parent = root,
		ZIndex = 26,
	})

	local close = button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(34, 34),
		Text = "✕",
		Parent = root,
		ZIndex = 26,
	})
	close.MouseButton1Click:Connect(function()
		UIController:HideScreen("Settings")
	end)

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = root
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 60)
	pad.PaddingLeft = UDim.new(0, 24)
	pad.PaddingRight = UDim.new(0, 24)
	pad.Parent = root

	local function makeSlider(name: string, key: string, default: number)
		local row = frame({ Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = root })
		label({ Size = UDim2.new(0, 200, 1, 0), Text = name, Parent = row })
		local valLbl = label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.new(0, 60, 1, 0),
			Text = string.format("%d%%", default * 100),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = THEME.accent,
			Parent = row,
		})
		local barBg = frame({
			Position = UDim2.fromOffset(210, 10),
			Size = UDim2.new(1, -280, 0, 10),
			BackgroundColor3 = THEME.bgSoft,
			Parent = row,
		})
		corner(barBg, 4)
		local fill = frame({
			Size = UDim2.new(default, 0, 1, 0),
			BackgroundColor3 = THEME.accent,
			Parent = barBg,
		})
		corner(fill, 4)
		barBg.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local conn
				conn = RunService.RenderStepped:Connect(function()
					local mouse = UserInputService:GetMouseLocation()
					local rel = mouse.X - barBg.AbsolutePosition.X
					local r = math.clamp(rel / barBg.AbsoluteSize.X, 0, 1)
					fill.Size = UDim2.new(r, 0, 1, 0)
					valLbl.Text = string.format("%d%%", r * 100)
					if profile then
						profile.settings[key] = r
						Net:FireServer("SettingsChanged", profile.settings)
					end
				end)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						conn:Disconnect()
					end
				end)
			end
		end)
	end

	makeSlider("Master Volume", "masterVolume", 0.7)
	makeSlider("Music Volume", "musicVolume", 0.6)
	makeSlider("SFX Volume", "sfxVolume", 0.9)

	-- Graphics quality
	local row = frame({ Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = root })
	label({ Size = UDim2.new(0, 200, 1, 0), Text = "Graphics Quality", Parent = row })
	local qualities = { "Low", "Medium", "High", "Ultra" }
	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Horizontal
	listLayout.Padding = UDim.new(0, 6)
	listLayout.Parent = row
	local pad2 = Instance.new("UIPadding")
	pad2.PaddingLeft = UDim.new(0, 210)
	pad2.Parent = row
	for i, q in ipairs(qualities) do
		local btn = button({
			Size = UDim2.fromOffset(70, 28),
			Text = q,
			Parent = row,
			LayoutOrder = i,
			TextSize = 13,
		})
		btn.MouseButton1Click:Connect(function()
			if profile then
				profile.settings.graphicsQuality = q
				Net:FireServer("SettingsChanged", profile.settings)
				controllers.NotificationController:Push({ kind = "info", text = `Graphics: {q}` })
			end
		end)
	end

	-- Camera shake toggle
	local toggleRow = frame({ Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = root })
	label({ Size = UDim2.new(0, 200, 1, 0), Text = "Camera Shake", Parent = toggleRow })
	local toggleBtn = button({
		Position = UDim2.fromOffset(210, 0),
		Size = UDim2.fromOffset(80, 28),
		Text = "ON",
		Parent = toggleRow,
		TextSize = 13,
	})
	toggleBtn.MouseButton1Click:Connect(function()
		if not profile then
			return
		end
		profile.settings.cameraShake = not profile.settings.cameraShake
		toggleBtn.Text = profile.settings.cameraShake and "ON" or "OFF"
		Net:FireServer("SettingsChanged", profile.settings)
	end)

	return root
end

-- ───── DAMAGE NUMBERS ─────────────────────────────────────────────────────────
function UIController:ShowDamage(payload: any)
	if not profile or not profile.settings.showDamageNumbers then
		return
	end
	if not payload.position then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.AlwaysOnTop = true
	bb.Size = UDim2.fromOffset(120, 50)
	bb.StudsOffset = Vector3.new(0, 4, 0)
	bb.MaxDistance = 200
	bb.Adornee = nil

	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.5, 0.5, 0.5)
	anchor.Position = payload.position + Vector3.new(0, 4, 0)
	anchor.Parent = workspace
	bb.Adornee = anchor
	bb.Parent = anchor

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = if payload.isCrit then 36 else 28
	lbl.TextColor3 = if payload.isCrit then Color3.fromRGB(255, 220, 60) else Color3.fromRGB(255, 100, 100)
	lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	lbl.TextStrokeTransparency = 0
	lbl.Text = string.format("%d", math.floor(payload.amount))
	lbl.Parent = bb

	TweenService:Create(lbl, TweenInfo.new(Constants.UI.DAMAGE_NUMBER_LIFETIME), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	TweenService:Create(anchor, TweenInfo.new(Constants.UI.DAMAGE_NUMBER_LIFETIME), {
		Position = anchor.Position + Vector3.new(0, 6, 0),
	}):Play()

	task.delay(Constants.UI.DAMAGE_NUMBER_LIFETIME + 0.1, function()
		anchor:Destroy()
	end)
end

-- ───── PUBLIC API ─────────────────────────────────────────────────────────────
function UIController:ShowScreen(name: string)
	local s = screens[name]
	if not s then
		return
	end
	s.Visible = true
	s.BackgroundTransparency = 1
	TweenService:Create(s, TweenInfo.new(Constants.UI.HUD_FADE_TIME), { BackgroundTransparency = 0.05 }):Play()
end

function UIController:HideScreen(name: string)
	local s = screens[name]
	if not s then
		return
	end
	local t = TweenService:Create(s, TweenInfo.new(Constants.UI.HUD_FADE_TIME), { BackgroundTransparency = 1 })
	t:Play()
	t.Completed:Once(function()
		s.Visible = false
	end)
end

function UIController:Toggle(name: string)
	local s = screens[name]
	if not s then
		return
	end
	if s.Visible then
		self:HideScreen(name)
	else
		self:ShowScreen(name)
		if name == "Inventory" then
			refreshInventory()
		end
	end
end

function UIController:Init(deps: any)
	controllers = deps
	ensureGui()

	screens.HUD = buildHud()
	screens.HUD.Parent = screenGui
	screens.MainMenu = buildMainMenu()
	screens.MainMenu.Parent = screenGui
	screens.Inventory = buildInventory()
	screens.Inventory.Parent = screenGui
	screens.Settings = buildSettings()
	screens.Settings.Parent = screenGui

	-- Profile sync.
	Net:OnEvent("ProfileLoaded", function(p)
		profile = p
		refreshHud()
		refreshInventory()
	end)
	Net:OnEvent("ProfileUpdated", function(p)
		profile = p
		refreshHud()
		refreshInventory()
	end)

	-- Hide main menu on PLAY.
	-- Toggle with input.
	controllers.InputController.Pressed:Connect(function(action)
		if action == "inventory" then
			self:Toggle("Inventory")
		elseif action == "settings" then
			self:Toggle("Settings")
		end
	end)

	-- Periodic HUD refresh (health/energy come from attributes).
	task.spawn(function()
		while true do
			task.wait(0.15)
			refreshHud()
		end
	end)
end

return UIController
