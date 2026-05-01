--!strict
--[[
	StackController — Visualises Ryu Ishigori's Output Stacks (or any other
	stack-based passive). Floats a configurable number of glowing orbs in a
	rotating ring around the local character's HumanoidRootPart.

	The controller listens for "OutputStacks" net events to update the count.
	When stacks reach their cap, the orbs change colour and pulse to telegraph
	"the next skill is empowered". Calling :Consume() plays a one-shot burst
	and resets the count to zero.

	If no Output Stacks net event is wired up server-side yet, the controller
	is a no-op — it simply sits idle waiting for events.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local StackController = {}

local localPlayer = Players.LocalPlayer

local maxStacks = 5
local currentStacks = 0
local primedColor = Color3.fromRGB(255, 200, 80)
local readyColor = Color3.fromRGB(255, 60, 40)

local orbs: { BasePart } = {}
local rigConnection: RBXScriptConnection?
local rigRoot: Attachment?

local function clearRig()
	for _, orb in ipairs(orbs) do
		orb:Destroy()
	end
	orbs = {}
	if rigRoot then
		rigRoot:Destroy()
		rigRoot = nil
	end
	if rigConnection then
		rigConnection:Disconnect()
		rigConnection = nil
	end
end

local function buildRig()
	clearRig()
	local char = localPlayer.Character
	if not char then
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local attach = Instance.new("Attachment")
	attach.Name = "OutputStackHub"
	attach.Position = Vector3.new(0, 1.6, 0)
	attach.Parent = root
	rigRoot = attach

	for i = 1, maxStacks do
		local orb = Instance.new("Part")
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(0.6, 0.6, 0.6)
		orb.Material = Enum.Material.Neon
		orb.Color = primedColor
		orb.Anchored = true
		orb.CanCollide = false
		orb.CanQuery = false
		orb.CanTouch = false
		orb.CastShadow = false
		orb.Transparency = 1 -- start hidden until first stack
		orb.Name = `OutputStack_{i}`
		orb.Parent = root

		local light = Instance.new("PointLight")
		light.Color = primedColor
		light.Range = 6
		light.Brightness = 2
		light.Enabled = false
		light.Parent = orb

		orbs[i] = orb
	end

	rigConnection = RunService.RenderStepped:Connect(function()
		if not attach.Parent then
			return
		end
		local now = os.clock()
		local angularSpeed = currentStacks >= maxStacks and 4.5 or 1.6
		for i, orb in ipairs(orbs) do
			local theta = now * angularSpeed + (i - 1) * (math.pi * 2 / maxStacks)
			local radius = 2.6
			local pos = root.Position
				+ Vector3.new(math.cos(theta) * radius, 1.6 + math.sin(theta * 2) * 0.25, math.sin(theta) * radius)
			orb.CFrame = CFrame.new(pos)
		end
	end)
end

local function updateOrbVisibility()
	local atCap = currentStacks >= maxStacks
	for i, orb in ipairs(orbs) do
		local active = i <= currentStacks
		local light = orb:FindFirstChildOfClass("PointLight")
		if active then
			TweenService:Create(orb, TweenInfo.new(0.18), {
				Transparency = 0.05,
				Color = atCap and readyColor or primedColor,
			}):Play()
			if light then
				light.Enabled = true
				light.Color = atCap and readyColor or primedColor
				light.Brightness = atCap and 4 or 2
			end
		else
			TweenService:Create(orb, TweenInfo.new(0.18), { Transparency = 1 }):Play()
			if light then
				light.Enabled = false
			end
		end
	end
end

function StackController:SetCount(n: number, max: number?)
	if max then
		maxStacks = max
		if #orbs ~= maxStacks then
			buildRig()
		end
	end
	currentStacks = math.clamp(n, 0, maxStacks)
	if #orbs == 0 then
		buildRig()
	end
	updateOrbVisibility()
end

function StackController:Consume()
	-- Brief outward burst, then reset.
	for _, orb in ipairs(orbs) do
		if orb.Transparency < 1 then
			TweenService:Create(orb, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = Vector3.new(1.4, 1.4, 1.4),
				Transparency = 1,
			}):Play()
		end
	end
	task.delay(0.3, function()
		for _, orb in ipairs(orbs) do
			orb.Size = Vector3.new(0.6, 0.6, 0.6)
		end
		currentStacks = 0
		updateOrbVisibility()
	end)
end

function StackController:Init()
	-- Listen for server-driven stack updates. Unused by current server but
	-- here for forward-compatibility.
	Net:OnEvent("OutputStacks", function(payload)
		if typeof(payload) ~= "table" then
			return
		end
		if payload.action == "set" then
			self:SetCount(payload.count or 0, payload.max)
		elseif payload.action == "consume" then
			self:Consume()
		end
	end)

	localPlayer.CharacterAdded:Connect(function()
		task.wait(0.2)
		buildRig()
		self:SetCount(currentStacks, maxStacks)
	end)
	if localPlayer.Character then
		task.spawn(function()
			task.wait(0.2)
			buildRig()
		end)
	end
end

return StackController
