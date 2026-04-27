--!strict
--[[
	CameraController — Camera shake, focus pulses, and FOV breathing.
]]

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local CameraController = {}

local camera = Workspace.CurrentCamera
local trauma = 0
local connection: RBXScriptConnection?

local function update(dt: number)
	trauma = math.max(0, trauma - dt * 1.6)
	if trauma > 0 then
		local intensity = trauma * trauma
		local offset = CFrame.Angles(
			math.rad((math.random() - 0.5) * 4 * intensity),
			math.rad((math.random() - 0.5) * 4 * intensity),
			math.rad((math.random() - 0.5) * 4 * intensity)
		)
		camera.CFrame = camera.CFrame * offset
	end
end

function CameraController:Init()
	camera = Workspace.CurrentCamera
	connection = RunService.RenderStepped:Connect(update)

	Net:OnEvent("CameraShake", function(amount, _duration)
		self:Shake(amount or 0.5, 1)
	end)
end

function CameraController:Shake(amount: number, scale: number?)
	trauma = math.min(1.0, trauma + amount * (scale or 1))
end

function CameraController:Destroy()
	if connection then
		connection:Disconnect()
		connection = nil
	end
end

return CameraController
