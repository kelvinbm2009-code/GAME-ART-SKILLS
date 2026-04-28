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

	-- Snapshot rest-state colors lazily on first hover, so callers that
	-- override BackgroundColor3 / TextColor3 after creation (primary buttons,
	-- warning buttons, etc.) get their custom palette restored on MouseLeave
	-- instead of the default bgSoft/text combo. When the rest colors already
	-- match the default hover target (THEME.accent), tween to a brighter
	-- highlight so the button still has visible hover feedback.
	local restBg, restText
	local function approxEq(a: Color3, c: Color3): boolean
		return math.abs(a.R - c.R) < 0.02 and math.abs(a.G - c.G) < 0.02 and math.abs(a.B - c.B) < 0.02
	end
	b.MouseEnter:Connect(function()
		if restBg == nil then
			restBg = b.BackgroundColor3
			restText = b.TextColor3
		end
		local hoverBg = THEME.accent
		local hoverText = THEME.bg
		if approxEq(restBg, THEME.accent) then
			-- Brighten by ~25% (clamped) so primary buttons still show feedback.
			hoverBg = Color3.new(
				math.min(1, restBg.R + 0.18),
				math.min(1, restBg.G + 0.18),
				math.min(1, restBg.B + 0.18)
			)
			hoverText = restText
		end
		TweenService:Create(b, TweenInfo.new(Constants.UI.TWEEN_FAST), {
			BackgroundColor3 = hoverBg,
			TextColor3 = hoverText,
		}):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(Constants.UI.TWEEN_FAST), {
			BackgroundColor3 = restBg or THEME.bgSoft,
			TextColor3 = restText or THEME.text,
		}):Play()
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
	enBg.Position = UDim2.fromOffset(120, 78)
	enBg.Size = UDim2.new(0, 180, 0, 10)
	hudRefs.enFill = enFill

	local xpBg, xpFill = progressBar(panel, Color3.fromRGB(180, 120, 255))
	xpBg.Position = UDim2.fromOffset(120, 94)
	xpBg.Size = UDim2.new(0, 180, 0, 6)
	hudRefs.xpFill = xpFill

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
local menuRefs: any = {}

-- Static patch notes for the news panel. Add new entries to the top.
local PATCH_NOTES = {
	{
		date = "v0.3",
		title = "Combat overhaul",
		body = "Stamina, block/parry, dash with i-frames, skill recovery and stuns. Server-authoritative state.",
	},
	{
		date = "v0.2",
		title = "Konoha Battleground",
		body = "4–8 player PvP arena added with spawn points and round timer.",
	},
	{
		date = "v0.1",
		title = "Framework launch",
		body = "Initial framework: services, inventory, currencies, multi-anime power kits, base VFX.",
	},
}

local MENU_BUTTONS = {
	{ key = "play", label = "PLAY", primary = true },
	{ key = "inventory", label = "INVENTORY", screen = "Inventory" },
	{ key = "settings", label = "SETTINGS", screen = "Settings" },
	{ key = "swap", label = "SWAP STYLE" },
	{ key = "credits", label = "CREDITS" },
	{ key = "quit", label = "QUIT" },
}

local function gradient(parent: Instance, colors: ColorSequence, rotation: number?)
	local g = Instance.new("UIGradient")
	g.Color = colors
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

local function buildMainMenu(): Frame
	local root = frame({
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = THEME.bg,
		BackgroundTransparency = 0,
		Name = "MainMenu",
		ZIndex = 30,
	})

	-- Animated background gradient.
	local bg = frame({
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = THEME.bg,
		Parent = root,
		ZIndex = 30,
	})
	local bgGrad = gradient(bg, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 10, 18)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 24, 38)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 18)),
	}), 35)
	menuRefs.bgGrad = bgGrad

	-- Soft accent vignette top-right.
	local glow = frame({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(700, 700),
		BackgroundColor3 = THEME.accent,
		BackgroundTransparency = 0.85,
		Parent = root,
		ZIndex = 30,
	})
	corner(glow, 350)
	gradient(glow, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
	}), 0)

	-- ── Title block ─────────────────────────────────────────────────────────
	local titleBlock = frame({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 56),
		Size = UDim2.new(1, 0, 0, 110),
		BackgroundTransparency = 1,
		Parent = root,
		ZIndex = 31,
	})

	local title = label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, 72),
		Text = "MORTAL GGG 57",
		Font = Enum.Font.GothamBlack,
		TextSize = 64,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = titleBlock,
		ZIndex = 32,
	})
	gradient(title, ColorSequence.new({
		ColorSequenceKeypoint.new(0, THEME.accent),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 130, 255)),
	}), 90)
	stroke(title, 2, Color3.fromRGB(0, 0, 0))

	label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 76),
		Size = UDim2.new(1, 0, 0, 24),
		Text = "ANIME ADVENTURE RPG  •  PRE-ALPHA",
		Font = Enum.Font.GothamMedium,
		TextSize = 16,
		TextColor3 = THEME.textDim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = titleBlock,
		ZIndex = 32,
	})

	-- ── Three-column layout ─────────────────────────────────────────────────
	local body = frame({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.58),
		Size = UDim2.new(1, -120, 0, 460),
		BackgroundTransparency = 1,
		Parent = root,
		ZIndex = 31,
	})

	local cols = Instance.new("UIListLayout")
	cols.FillDirection = Enum.FillDirection.Horizontal
	cols.HorizontalAlignment = Enum.HorizontalAlignment.Center
	cols.VerticalAlignment = Enum.VerticalAlignment.Center
	cols.Padding = UDim.new(0, 24)
	cols.SortOrder = Enum.SortOrder.LayoutOrder
	cols.Parent = body

	-- Left column: character preview ────────────────────────────────────────
	local leftCol = frame({
		Size = UDim2.fromOffset(320, 460),
		BackgroundColor3 = THEME.bgSoft,
		BackgroundTransparency = 0.1,
		Parent = body,
		LayoutOrder = 1,
		ZIndex = 32,
	})
	corner(leftCol, 14)
	stroke(leftCol)

	local leftPad = Instance.new("UIPadding")
	leftPad.PaddingTop = UDim.new(0, 18)
	leftPad.PaddingBottom = UDim.new(0, 18)
	leftPad.PaddingLeft = UDim.new(0, 18)
	leftPad.PaddingRight = UDim.new(0, 18)
	leftPad.Parent = leftCol

	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "PROFILE",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = leftCol,
		ZIndex = 33,
	})

	-- Avatar circle.
	local avatarHolder = frame({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 28),
		Size = UDim2.fromOffset(160, 160),
		BackgroundColor3 = THEME.bg,
		Parent = leftCol,
		ZIndex = 33,
	})
	corner(avatarHolder, 80)
	stroke(avatarHolder, 2, THEME.accent)

	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.fromScale(1, 1)
	avatar.BackgroundTransparency = 1
	avatar.ScaleType = Enum.ScaleType.Crop
	avatar.Image = ""
	avatar.Parent = avatarHolder
	corner(avatar, 80)
	menuRefs.avatar = avatar

	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(
				localPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size420x420
			)
		end)
		if ok and content and avatar.Parent then
			avatar.Image = content
		end
	end)

	local nameLbl = label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 196),
		Size = UDim2.new(1, 0, 0, 24),
		Text = localPlayer.DisplayName,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = leftCol,
		ZIndex = 33,
	})
	menuRefs.name = nameLbl

	local userLbl = label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 220),
		Size = UDim2.new(1, 0, 0, 18),
		Text = "@" .. localPlayer.Name,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.textDim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = leftCol,
		ZIndex = 33,
	})
	menuRefs.user = userLbl

	-- Level + XP bar.
	local levelLbl = label({
		Position = UDim2.new(0, 0, 0, 252),
		Size = UDim2.new(1, 0, 0, 18),
		Text = "Level 1",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = leftCol,
		ZIndex = 33,
	})
	menuRefs.level = levelLbl

	local xpLbl = label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 252),
		Size = UDim2.new(0, 120, 0, 18),
		Text = "0 / 100 XP",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = THEME.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = leftCol,
		ZIndex = 33,
	})
	menuRefs.xpLbl = xpLbl

	local xpBg = frame({
		Position = UDim2.new(0, 0, 0, 274),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = THEME.bg,
		Parent = leftCol,
		ZIndex = 33,
	})
	corner(xpBg, 4)
	local xpFill = frame({
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = THEME.accent,
		Parent = xpBg,
		ZIndex = 34,
	})
	corner(xpFill, 4)
	menuRefs.xpFill = xpFill

	-- Quick stats grid.
	local statsRow = frame({
		Position = UDim2.new(0, 0, 0, 296),
		Size = UDim2.new(1, 0, 0, 100),
		BackgroundTransparency = 1,
		Parent = leftCol,
		ZIndex = 33,
	})
	local statsGrid = Instance.new("UIGridLayout")
	statsGrid.CellSize = UDim2.new(0.5, -4, 0, 46)
	statsGrid.CellPadding = UDim2.fromOffset(8, 8)
	statsGrid.SortOrder = Enum.SortOrder.LayoutOrder
	statsGrid.Parent = statsRow

	local function makeStatTile(parent: Frame, order: number)
		local tile = frame({
			BackgroundColor3 = THEME.bg,
			Parent = parent,
			ZIndex = 34,
			LayoutOrder = order,
		})
		corner(tile, 8)
		stroke(tile)
		local k = label({
			Position = UDim2.fromOffset(8, 4),
			Size = UDim2.new(1, -16, 0, 14),
			Text = "",
			TextSize = 11,
			TextColor3 = THEME.textDim,
			Font = Enum.Font.GothamMedium,
			Parent = tile,
			ZIndex = 35,
		})
		local v = label({
			Position = UDim2.fromOffset(8, 18),
			Size = UDim2.new(1, -16, 0, 24),
			Text = "",
			TextSize = 18,
			TextColor3 = THEME.text,
			Font = Enum.Font.GothamBold,
			Parent = tile,
			ZIndex = 35,
		})
		return k, v
	end
	menuRefs.beliK, menuRefs.beliV = makeStatTile(statsRow, 1)
	menuRefs.styleK, menuRefs.styleV = makeStatTile(statsRow, 2)
	menuRefs.killsK, menuRefs.killsV = makeStatTile(statsRow, 3)
	menuRefs.bossK, menuRefs.bossV = makeStatTile(statsRow, 4)

	-- Center column: action buttons ─────────────────────────────────────────
	local centerCol = frame({
		Size = UDim2.fromOffset(320, 460),
		BackgroundTransparency = 1,
		Parent = body,
		LayoutOrder = 2,
		ZIndex = 32,
	})

	local cList = Instance.new("UIListLayout")
	cList.Padding = UDim.new(0, 12)
	cList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	cList.VerticalAlignment = Enum.VerticalAlignment.Center
	cList.SortOrder = Enum.SortOrder.LayoutOrder
	cList.Parent = centerCol

	for i, def in ipairs(MENU_BUTTONS) do
		local btn = button({
			Size = if def.primary then UDim2.fromOffset(300, 64) else UDim2.fromOffset(300, 44),
			Text = def.label,
			TextSize = if def.primary then 22 else 16,
			Parent = centerCol,
			LayoutOrder = i,
			ZIndex = 33,
		})
		if def.primary then
			btn.BackgroundColor3 = THEME.accent
			btn.TextColor3 = THEME.bg
			gradient(btn, ColorSequence.new({
				ColorSequenceKeypoint.new(0, THEME.accent),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 130, 255)),
			}), 0)
		end

		if def.key == "play" then
			btn.MouseButton1Click:Connect(function()
				UIController:HideScreen("MainMenu")
			end)
		elseif def.key == "swap" then
			btn.MouseButton1Click:Connect(function()
				local list = Animes.list()
				local cur = profile and profile.currentAnime
				local idx = 1
				for i, id in ipairs(list) do
					if id == cur then
						idx = (i % #list) + 1
						break
					end
				end
				Net:FireServer("FruitEquipRequest", list[idx])
			end)
		elseif def.key == "quit" then
			btn.MouseButton1Click:Connect(function()
				localPlayer:Kick("Left from main menu.")
			end)
		elseif def.screen then
			local screenName = def.screen
			btn.MouseButton1Click:Connect(function()
				UIController:Toggle(screenName)
			end)
		elseif def.key == "credits" then
			btn.MouseButton1Click:Connect(function()
				if controllers.NotificationController then
					controllers.NotificationController:Push({
						kind = "info",
						text = "Framework by Devin & MortalGG1. Made with Rojo + Lua. No ©'d assets.",
					})
				end
			end)
		end
	end

	-- Right column: news / patch notes ──────────────────────────────────────
	local rightCol = frame({
		Size = UDim2.fromOffset(320, 460),
		BackgroundColor3 = THEME.bgSoft,
		BackgroundTransparency = 0.1,
		Parent = body,
		LayoutOrder = 3,
		ZIndex = 32,
	})
	corner(rightCol, 14)
	stroke(rightCol)

	local rightPad = Instance.new("UIPadding")
	rightPad.PaddingTop = UDim.new(0, 18)
	rightPad.PaddingBottom = UDim.new(0, 18)
	rightPad.PaddingLeft = UDim.new(0, 18)
	rightPad.PaddingRight = UDim.new(0, 18)
	rightPad.Parent = rightCol

	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "NEWS",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = THEME.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = rightCol,
		ZIndex = 33,
	})

	local scroller = Instance.new("ScrollingFrame")
	scroller.Position = UDim2.new(0, 0, 0, 28)
	scroller.Size = UDim2.new(1, 0, 1, -28)
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroller.ScrollBarThickness = 4
	scroller.ScrollBarImageColor3 = THEME.accent
	scroller.Parent = rightCol
	scroller.ZIndex = 33

	local sList = Instance.new("UIListLayout")
	sList.Padding = UDim.new(0, 10)
	sList.SortOrder = Enum.SortOrder.LayoutOrder
	sList.Parent = scroller

	for i, note in ipairs(PATCH_NOTES) do
		local card = frame({
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = THEME.bg,
			Parent = scroller,
			LayoutOrder = i,
			ZIndex = 34,
		})
		corner(card, 8)
		stroke(card)
		local cardPad = Instance.new("UIPadding")
		cardPad.PaddingTop = UDim.new(0, 10)
		cardPad.PaddingBottom = UDim.new(0, 10)
		cardPad.PaddingLeft = UDim.new(0, 10)
		cardPad.PaddingRight = UDim.new(0, 10)
		cardPad.Parent = card
		local cList2 = Instance.new("UIListLayout")
		cList2.Padding = UDim.new(0, 4)
		cList2.SortOrder = Enum.SortOrder.LayoutOrder
		cList2.Parent = card

		label({
			Size = UDim2.new(1, 0, 0, 14),
			Text = note.date,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = THEME.accent,
			Parent = card,
			LayoutOrder = 1,
			ZIndex = 35,
		})
		label({
			Size = UDim2.new(1, 0, 0, 18),
			Text = note.title,
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = THEME.text,
			Parent = card,
			LayoutOrder = 2,
			ZIndex = 35,
		})
		local body3 = label({
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = note.body,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = THEME.textDim,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = card,
			LayoutOrder = 3,
			ZIndex = 35,
		})
		body3.RichText = false
	end

	-- ── Footer: version + server info ───────────────────────────────────────
	local footer = frame({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.new(1, -120, 0, 24),
		BackgroundTransparency = 1,
		Parent = root,
		ZIndex = 31,
	})

	label({
		Size = UDim2.new(0.5, 0, 1, 0),
		Text = string.format("v%s  •  Place %d  •  Job %s", "0.3.0", game.PlaceId, string.sub(game.JobId or "studio", 1, 8)),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = THEME.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = footer,
		ZIndex = 32,
	})

	local serverLbl = label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		Text = "Players: 1",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = THEME.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = footer,
		ZIndex = 32,
	})
	menuRefs.serverLbl = serverLbl

	-- Periodic player count refresh on this menu.
	task.spawn(function()
		while serverLbl.Parent do
			local n = #Players:GetPlayers()
			serverLbl.Text = string.format("Players online: %d / %d", n, Players.MaxPlayers)
			task.wait(2)
		end
	end)

	-- Entry tween: the body slides up from below, title fades in.
	root:GetPropertyChangedSignal("Visible"):Connect(function()
		if not root.Visible then
			return
		end
		body.Position = UDim2.fromScale(0.5, 0.7)
		body.Size = UDim2.new(1, -120, 0, 460)
		TweenService:Create(body, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0.5, 0.58),
		}):Play()
		title.TextTransparency = 1
		TweenService:Create(title, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
	end)

	return root
end

local function refreshMainMenu()
	if not profile or not menuRefs.level then
		return
	end
	local lvl = profile.level or 1
	local xp = profile.xp or 0
	local needed = Util.xpForLevel(lvl, Constants.Progression.XP_BASE, Constants.Progression.XP_GROWTH)
	menuRefs.level.Text = string.format("Level %d", lvl)
	menuRefs.xpLbl.Text = string.format("%d / %d XP", xp, needed)
	local pct = if needed > 0 then math.clamp(xp / needed, 0, 1) else 0
	TweenService:Create(menuRefs.xpFill, TweenInfo.new(0.25), { Size = UDim2.new(pct, 0, 1, 0) }):Play()

	menuRefs.beliK.Text = "BELI"
	menuRefs.beliV.Text = Util.formatNumber(profile.beli or 0)
	menuRefs.styleK.Text = "STYLE"
	local style = profile.currentAnime
	local animeDef = style and Animes.getById(style)
	if animeDef then
		menuRefs.styleV.Text = animeDef.name or style
	else
		menuRefs.styleV.Text = "—"
	end
	menuRefs.killsK.Text = "KILLS"
	menuRefs.killsV.Text = tostring((profile.stats and profile.stats.kills) or 0)
	menuRefs.bossK.Text = "BOSSES"
	menuRefs.bossV.Text = tostring((profile.stats and profile.stats.bossKills) or 0)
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
		refreshMainMenu()
	end)
	Net:OnEvent("ProfileUpdated", function(p)
		profile = p
		refreshHud()
		refreshInventory()
		refreshMainMenu()
	end)

	-- Toggle with input. `menu` reopens the main menu after PLAY was pressed.
	controllers.InputController.Pressed:Connect(function(action)
		if action == "inventory" then
			self:Toggle("Inventory")
		elseif action == "settings" then
			self:Toggle("Settings")
		elseif action == "menu" then
			self:Toggle("MainMenu")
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
