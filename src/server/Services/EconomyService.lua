--!strict
--[[
	EconomyService — Beli (currency) tracking + shop transactions.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Items = require(Shared:WaitForChild("Configs"):WaitForChild("Items"))
local Constants = require(Shared:WaitForChild("Constants"))
local Net = require(Shared:WaitForChild("Net"))

local EconomyService = {}
local services: any

function EconomyService:GrantBeli(player: Player, amount: number)
	services.DataService:Update(player, function(profile)
		profile.beli = (profile.beli or 0) + amount
		local stat = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Beli")
		if stat then
			(stat :: any).Value = profile.beli
		end
	end)
end

function EconomyService:Purchase(player: Player, itemKey: string, count: number?): (boolean, string?)
	local item = Items[itemKey]
	if not item then
		return false, "Unknown item"
	end
	count = count or 1
	local cost = item.price * (count :: number)
	local profile = services.DataService:GetProfile(player)
	if not profile then
		return false, "Profile not loaded"
	end
	if profile.beli < cost then
		return false, "Not enough beli"
	end
	services.DataService:Update(player, function(p)
		p.beli -= cost
		p.inventory[itemKey] = (p.inventory[itemKey] or 0) + (count :: number)
		local stat = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Beli")
		if stat then
			(stat :: any).Value = p.beli
		end
	end)
	return true, nil
end

function EconomyService:Sell(player: Player, itemKey: string, count: number?): (boolean, string?)
	local item = Items[itemKey]
	if not item then
		return false, "Unknown item"
	end
	count = count or 1
	local profile = services.DataService:GetProfile(player)
	if not profile then
		return false, "Profile not loaded"
	end
	if (profile.inventory[itemKey] or 0) < count then
		return false, "Not enough"
	end
	local refund = math.floor(item.price * Constants.Economy.SHOP_BUYBACK_RATIO * (count :: number))
	services.DataService:Update(player, function(p)
		p.inventory[itemKey] -= count
		if p.inventory[itemKey] <= 0 then
			p.inventory[itemKey] = nil
		end
		p.beli += refund
		local stat = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Beli")
		if stat then
			(stat :: any).Value = p.beli
		end
	end)
	return true, nil
end

function EconomyService:Init(deps: any)
	services = deps

	Net:LimitEvent("ShopBuyRequest", 6)
	Net:OnEvent("ShopBuyRequest", function(player: Player, payload: any)
		if type(payload) ~= "table" then
			return
		end
		local ok, err = self:Purchase(player, payload.itemKey, payload.count)
		Net:FireClient("ShopBuyResult", player, { ok = ok, err = err, itemKey = payload.itemKey })
	end)
end

return EconomyService
