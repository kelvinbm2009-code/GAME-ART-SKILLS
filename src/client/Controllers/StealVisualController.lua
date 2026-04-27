--!strict
--[[
	StealVisualController — Renders a hold-progress bar above the target boss
	while a steal is in progress, plus screen-edge alerts when YOU are being stolen.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local StealVisualController = {}

local function findBossModel(instanceId: string): Model?
	local container = Workspace:FindFirstChild("LiveBosses")
	if not container then
		return nil
	end
	for _, m in ipairs(container:GetChildren()) do
		if m:IsA("Model") and m:GetAttribute("InstanceId") == instanceId then
			return m
		end
	end
	return nil
end

local function showProgressBar(model: Model, finishAt: number)
	local prim = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not prim then
		return
	end
	-- Remove old
	local existing = model:FindFirstChild("StealProgress")
	if existing then
		existing:Destroy()
	end

	local bb = Instance.new("BillboardGui")
	bb.Name = "StealProgress"
	bb.Adornee = prim
	bb.Size = UDim2.new(0, 220, 0, 22)
	bb.StudsOffset = Vector3.new(0, 12, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 80
	bb.Parent = model

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	frame.BorderSizePixel = 0
	frame.Parent = bb
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
	fill.BorderSizePixel = 0
	fill.Parent = frame
	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(0, 6)
	fc.Parent = fill

	local total = math.max(finishAt - os.clock(), 0.1)
	TweenService:Create(fill, TweenInfo.new(total, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) }):Play()
	task.delay(total + 0.5, function()
		if bb.Parent then
			bb:Destroy()
		end
	end)
end

local function showVictimAlert()
	local sg = pg:FindFirstChild("VictimAlertUI")
	if not sg then
		sg = Instance.new("ScreenGui")
		sg.Name = "VictimAlertUI"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 60
		sg.Parent = pg
	end
	local frame = sg:FindFirstChild("Edge") :: Frame?
	if frame then
		frame:Destroy()
	end
	frame = Instance.new("Frame")
	frame.Name = "Edge"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.Parent = sg
	for _, side in ipairs({ "Top", "Bottom", "Left", "Right" }) do
		local edge = Instance.new("Frame")
		edge.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		edge.BackgroundTransparency = 0.4
		edge.BorderSizePixel = 0
		if side == "Top" then
			edge.Size = UDim2.new(1, 0, 0, 8)
			edge.Position = UDim2.new(0, 0, 0, 0)
		elseif side == "Bottom" then
			edge.Size = UDim2.new(1, 0, 0, 8)
			edge.Position = UDim2.new(0, 0, 1, -8)
		elseif side == "Left" then
			edge.Size = UDim2.new(0, 8, 1, 0)
			edge.Position = UDim2.new(0, 0, 0, 0)
		else
			edge.Size = UDim2.new(0, 8, 1, 0)
			edge.Position = UDim2.new(1, -8, 0, 0)
		end
		edge.Parent = frame
		TweenService:Create(edge, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 4, true), {
			BackgroundTransparency = 0.85,
		}):Play()
	end
	task.delay(4, function()
		if frame and frame.Parent then
			frame:Destroy()
		end
	end)
end

function StealVisualController:Start()
	Net:OnEvent("PlayEffect", function(payload)
		if type(payload) ~= "table" then
			return
		end
		if payload.kind == "StealStart" and payload.instanceId then
			local model = findBossModel(payload.instanceId)
			if model and payload.finishAt then
				showProgressBar(model, payload.finishAt)
			end
		elseif payload.kind == "StealCancel" and payload.instanceId then
			local model = findBossModel(payload.instanceId)
			if model then
				local existing = model:FindFirstChild("StealProgress")
				if existing then
					existing:Destroy()
				end
			end
		elseif payload.kind == "BeingStolen" then
			showVictimAlert()
			-- progress bar above the boss too
			if payload.instanceId then
				local model = findBossModel(payload.instanceId)
				if model and payload.finishAt then
					showProgressBar(model, payload.finishAt)
				end
			end
		end
	end)
end

return StealVisualController
