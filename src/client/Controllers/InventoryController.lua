--!strict
--[[
	InventoryController — Shows owned bosses, lets player Place / Sell.

	Owned bosses live in profile.owned (synced via ProfileController). Bosses with
	a non-nil slotIndex are currently placed; nil means in inventory.

	Place: send RequestPlaceBoss(instanceId, suggestedSlotIndex) — but server picks
		the slot itself; we just need to fire an event to the server. Since
		ConveyorService:_handleClaim already does PlaceBoss when claiming, the
		"Place" button only matters for inventory bosses (e.g. picked up but no slot
		was free at the time, or returned via code reward).
	Sell: server-side via RequestSellBoss(instanceId).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local BossesConfig = require(Shared:WaitForChild("Configs"):WaitForChild("Bosses"))
local Rarities = require(Shared.Configs:WaitForChild("Rarities"))
local Mutations = require(Shared.Configs:WaitForChild("Mutations"))

local UIKit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("UIKit"))
local ProfileController = require(script.Parent:WaitForChild("ProfileController"))
local HudController = require(script.Parent:WaitForChild("HudController"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local InventoryController = {}

local function ensureRoot(): ScreenGui
	local existing = pg:FindFirstChild("InventoryUI")
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "InventoryUI"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 30
	sg.Parent = pg
	return sg
end

local function buildRow(parent: Instance, owned: any): Frame
	local def = BossesConfig.get(owned.bossId)
	local rarity = Rarities.get(owned.rarity)
	local mutation = Mutations.get(owned.mutation)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 60)
	row.BackgroundColor3 = UIKit.colors.bgAccent
	row.BorderSizePixel = 0
	UIKit.corner(row, 10)
	UIKit.stroke(row, rarity.color, 2)
	row.Parent = parent

	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.new(0.55, -16, 1, 0)
	name.Position = UDim2.new(0, 12, 0, 0)
	name.Font = Enum.Font.GothamBold
	name.TextColor3 = UIKit.colors.text
	name.TextSize = 18
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.Text = string.format(
		'%s%s\n<font color="#%s">%s</font>%s',
		mutation.prefix and mutation.prefix .. " " or "",
		def and def.displayName or owned.bossId,
		string.format(
			"%02x%02x%02x",
			math.floor(rarity.color.R * 255),
			math.floor(rarity.color.G * 255),
			math.floor(rarity.color.B * 255)
		),
		rarity.displayName,
		owned.slotIndex and "  · placed" or ""
	)
	name.RichText = true
	name.Parent = row

	-- Action button (Sell if placed; otherwise show "Awaiting slot")
	local btn = UIKit.button(
		row,
		owned.slotIndex and "Sell" or "Inventory",
		owned.slotIndex and UIKit.colors.danger or UIKit.colors.warn
	)
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.new(1, -12, 0.5, 0)
	btn.Size = UDim2.new(0, 110, 0, 36)
	if owned.slotIndex then
		btn.MouseButton1Click:Connect(function()
			Net:FireServer("RequestSellBoss", owned.instanceId)
		end)
	else
		btn.AutoButtonColor = false
		btn.Active = false
	end
	return row
end

function InventoryController:Open()
	local sg = ensureRoot()
	local overlay, panel = UIKit.modal(sg, "InventoryPanel", UDim2.fromOffset(560, 520))
	UIKit.titleBar(panel, "Your Bosses")
	local list = UIKit.scrollList(panel)

	local function rebuild()
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		local p = ProfileController:Get()
		if not p or not p.owned or #p.owned == 0 then
			UIKit.label(
				list,
				"  No bosses yet — claim some from your conveyor!",
				UDim2.new(1, -16, 0, 60),
				UIKit.colors.subtle,
				Enum.Font.GothamMedium
			).Parent =
				list
			return
		end
		-- sort: placed first, then by rarity rank desc
		local order = Rarities.Order
		local function rank(k: string)
			for i, v in ipairs(order) do
				if v == k then
					return i
				end
			end
			return 0
		end
		table.sort(p.owned, function(a, b)
			if (a.slotIndex ~= nil) ~= (b.slotIndex ~= nil) then
				return (a.slotIndex ~= nil) and not (b.slotIndex ~= nil)
			end
			return rank(a.rarity) > rank(b.rarity)
		end)
		for _, owned in ipairs(p.owned) do
			buildRow(list, owned)
		end
	end

	rebuild()
	overlay.Visible = true
	-- Re-render on profile changes while open
	local conn = ProfileController.Changed:Connect(function()
		if overlay.Visible then
			rebuild()
		end
	end)
	overlay.AncestryChanged:Connect(function(_, parent)
		if not parent then
			conn:Disconnect()
		end
	end)
end

function InventoryController:Toggle()
	local sg = ensureRoot()
	local overlay = sg:FindFirstChild("InventoryPanel") :: Frame?
	if overlay and overlay.Visible then
		overlay.Visible = false
	else
		self:Open()
	end
end

function InventoryController:Start()
	HudController.PanelButtonClicked:Connect(function(name)
		if name == "Inventory" then
			self:Toggle()
		end
	end)
end

return InventoryController
