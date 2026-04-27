--!strict
--[[
	InputController — Maps panel hotkeys to their toggles.
	(Interact key E is owned by InteractController.)
]]

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local InventoryController = require(script.Parent:WaitForChild("InventoryController"))
local ShopController = require(script.Parent:WaitForChild("ShopController"))
local RebirthController = require(script.Parent:WaitForChild("RebirthController"))
local CodesController = require(script.Parent:WaitForChild("CodesController"))
local LeaderboardController = require(script.Parent:WaitForChild("LeaderboardController"))

local InputController = {}

function InputController:Start()
	UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then
			return
		end
		local kc = input.KeyCode
		if kc == Constants.Keybinds.inventory then
			InventoryController:Toggle()
		elseif kc == Constants.Keybinds.shop then
			ShopController:Toggle()
		elseif kc == Constants.Keybinds.rebirth then
			RebirthController:Toggle()
		elseif kc == Constants.Keybinds.codes then
			CodesController:Toggle()
		elseif kc == Constants.Keybinds.leaderboard then
			LeaderboardController:Toggle()
		end
	end)
end

return InputController
