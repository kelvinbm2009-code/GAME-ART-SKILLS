--!strict
--[[
	InputController — Owns UserInputService and routes inputs to other controllers.

	Reads the player's keybind profile (from settings) and dispatches events.
]]

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Signal = require(Shared:WaitForChild("Signal"))

local InputController = {}
InputController.Pressed = Signal.new() -- (action: string)
InputController.Released = Signal.new() -- (action: string)

local activeBinds: { [string]: Enum.KeyCode } = {}

local function loadBinds()
	-- Defaults; profile load may overwrite later.
	for action, key in pairs(Constants.Keybinds) do
		activeBinds[action] = key
	end
end

local function actionForKey(key: Enum.KeyCode): string?
	for action, bound in pairs(activeBinds) do
		if bound == key then
			return action
		end
	end
	return nil
end

function InputController:Init(_deps: any)
	loadBinds()

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local action = actionForKey(input.KeyCode)
			if action then
				InputController.Pressed:Fire(action)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			InputController.Pressed:Fire("m1")
		end
	end)

	UserInputService.InputEnded:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local action = actionForKey(input.KeyCode)
			if action then
				InputController.Released:Fire(action)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			InputController.Released:Fire("m1")
		end
	end)
end

function InputController:GetBind(action: string): Enum.KeyCode?
	return activeBinds[action]
end

function InputController:SetBind(action: string, key: Enum.KeyCode)
	activeBinds[action] = key
end

return InputController
