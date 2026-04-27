--!strict
--[[
	ShopController — Lists Gamepasses and DevProducts; clicking prompts purchase.

	If the player already owns a gamepass, its row shows "Owned" instead of price.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Gamepasses = require(Shared:WaitForChild("Configs"):WaitForChild("Gamepasses"))
local DevProducts = require(Shared.Configs:WaitForChild("DevProducts"))

local UIKit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("UIKit"))
local ProfileController = require(script.Parent:WaitForChild("ProfileController"))
local HudController = require(script.Parent:WaitForChild("HudController"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local ShopController = {}

local function ensureRoot(): ScreenGui
	local existing = pg:FindFirstChild("ShopUI")
	if existing and existing:IsA("ScreenGui") then
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "ShopUI"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 30
	sg.Parent = pg
	return sg
end

local function buildPassRow(parent: Instance, def: any, owned: boolean)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 64)
	row.BackgroundColor3 = UIKit.colors.bgAccent
	row.BorderSizePixel = 0
	UIKit.corner(row, 10)
	UIKit.stroke(row, owned and UIKit.colors.primary or UIKit.colors.gold, 2)
	row.Parent = parent

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(0.55, -16, 0.5, 0)
	title.Position = UDim2.new(0, 12, 0, 6)
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = UIKit.colors.text
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = def.displayName
	title.Parent = row

	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Size = UDim2.new(0.7, -16, 0.5, -6)
	sub.Position = UDim2.new(0, 12, 0.5, 0)
	sub.Font = Enum.Font.Gotham
	sub.TextColor3 = UIKit.colors.subtle
	sub.TextSize = 13
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextWrapped = true
	sub.Text = def.description
	sub.Parent = row

	local btn = UIKit.button(
		row,
		owned and "Owned" or string.format("R$ %d", def.priceRobux or 0),
		owned and UIKit.colors.subtle or UIKit.colors.gold
	)
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.new(1, -12, 0.5, 0)
	btn.Size = UDim2.new(0, 120, 0, 40)
	if not owned then
		btn.MouseButton1Click:Connect(function()
			if def.assetId == 0 then
				return
			end
			pcall(function()
				if def.priceRobux then
					-- Detect if it's a gamepass or devproduct by which config it came from
					if Gamepasses.get(def.key) then
						MarketplaceService:PromptGamePassPurchase(player, def.assetId)
					else
						MarketplaceService:PromptProductPurchase(player, def.assetId)
					end
				end
			end)
		end)
	else
		btn.AutoButtonColor = false
		btn.Active = false
	end
end

function ShopController:Open()
	local sg = ensureRoot()
	local overlay, panel = UIKit.modal(sg, "ShopPanel", UDim2.fromOffset(620, 600))
	UIKit.titleBar(panel, "Shop")

	-- Tabs: Passes | Products
	local tabs = Instance.new("Frame")
	tabs.Size = UDim2.new(1, -16, 0, 36)
	tabs.Position = UDim2.new(0, 8, 0, 50)
	tabs.BackgroundTransparency = 1
	tabs.Parent = panel
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.Parent = tabs

	local list = UIKit.scrollList(panel, "ShopList")
	list.Position = UDim2.new(0, 8, 0, 96)
	list.Size = UDim2.new(1, -16, 1, -104)

	local profile = ProfileController:Get()
	local function buildPasses()
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		for _, key in ipairs(Gamepasses.Order) do
			local def = Gamepasses.get(key)
			if def then
				local owned = profile and profile.gamepasses and profile.gamepasses[key] == true
				buildPassRow(list, def, owned)
			end
		end
	end
	local function buildProducts()
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		for _, def in pairs(DevProducts.DevProducts) do
			buildPassRow(list, def, false)
		end
	end

	local passBtn = UIKit.button(tabs, "Gamepasses", UIKit.colors.gold)
	passBtn.Size = UDim2.new(0, 140, 1, 0)
	local prodBtn = UIKit.button(tabs, "Products", UIKit.colors.primary)
	prodBtn.Size = UDim2.new(0, 140, 1, 0)
	passBtn.MouseButton1Click:Connect(buildPasses)
	prodBtn.MouseButton1Click:Connect(buildProducts)

	buildPasses()
	overlay.Visible = true
end

function ShopController:Toggle()
	local sg = ensureRoot()
	local overlay = sg:FindFirstChild("ShopPanel") :: Frame?
	if overlay and overlay.Visible then
		overlay.Visible = false
	else
		self:Open()
	end
end

function ShopController:Start()
	HudController.PanelButtonClicked:Connect(function(name)
		if name == "Shop" then
			self:Toggle()
		end
	end)
end

return ShopController
