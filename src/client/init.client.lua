--!strict
--[[
	Client bootstrap.

	Loads all controllers in dependency order. Mirrors the server's pattern.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Controllers = script:WaitForChild("Controllers")

-- Force-require Net + Remotes early so server events are connected.
require(Shared:WaitForChild("Remotes"))
require(Shared:WaitForChild("Net"))

local function loadController(name: string)
	local module = Controllers:FindFirstChild(name)
	assert(module, `[Client] Missing controller: {name}`)
	return require(module)
end

local UIController = loadController("UIController")
local NotificationController = loadController("NotificationController")
local InputController = loadController("InputController")
local CameraController = loadController("CameraController")
local AnimationController = loadController("AnimationController")
local PostFXController = loadController("PostFXController")
local AtmosphereController = loadController("AtmosphereController")
local ImpactController = loadController("ImpactController")
local StackController = loadController("StackController")
local VFXController = loadController("VFXController")
local SFXController = loadController("SFXController")
local CombatController = loadController("CombatController")

local controllers = {
	UIController = UIController,
	NotificationController = NotificationController,
	InputController = InputController,
	CameraController = CameraController,
	AnimationController = AnimationController,
	PostFXController = PostFXController,
	AtmosphereController = AtmosphereController,
	ImpactController = ImpactController,
	StackController = StackController,
	VFXController = VFXController,
	SFXController = SFXController,
	CombatController = CombatController,
}

for name, c in pairs(controllers) do
	if c.Init then
		local ok, err = pcall(c.Init, c, controllers)
		if not ok then
			warn(`[Client] {name}:Init failed: {err}`)
		end
	end
end

for name, c in pairs(controllers) do
	if c.Start then
		task.spawn(function()
			local ok, err = pcall(c.Start, c)
			if not ok then
				warn(`[Client] {name}:Start failed: {err}`)
			end
		end)
	end
end

print("[MortalGGG57] Client controllers initialised.")
