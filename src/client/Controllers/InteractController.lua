--!strict
--[[
	InteractController — Decides what pressing E does based on the nearest boss.

	Logic:
		- If the player is near a boss currently on their own plot's conveyor belt
		  (OnBelt=true, PlotIndex=myPlot, OwnerUserId=0), pressing E sends
		  RequestClaimBoss(instanceId).
		- If the player is near a boss placed on someone else's plot
		  (OnBelt=false, OwnerUserId != mine), pressing AND HOLDING E starts a
		  steal. Releasing E (or moving away) cancels.
		- Otherwise nothing.

	A floating BillboardGui is added/updated above the candidate boss with the
	current action name. Polls every 0.15s.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Constants = require(Shared:WaitForChild("Constants"))

local player = Players.LocalPlayer

local InteractController = {}
InteractController._candidate = nil :: { instanceId: string, action: string, model: Model }?
InteractController._stealing = false
InteractController._lastPlotIndex = 0

Net:OnEvent("PlotAssigned", function(payload)
	if type(payload) == "table" and payload.plotIndex then
		InteractController._lastPlotIndex = payload.plotIndex
	end
end)

local function getCharPos(): Vector3?
	local char = player.Character
	if not char then
		return nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	return hrp and hrp.Position or nil
end

local function ensurePromptUI(model: Model, text: string, color: Color3)
	local existing = model:FindFirstChild("InteractPrompt") :: BillboardGui?
	if existing then
		local lbl = existing:FindFirstChild("Label") :: TextLabel?
		if lbl and lbl.Text ~= text then
			lbl.Text = text
			lbl.TextColor3 = color
		end
		return
	end
	local prim = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not prim then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "InteractPrompt"
	bb.Adornee = prim
	bb.Size = UDim2.new(0, 200, 0, 56)
	bb.StudsOffset = Vector3.new(0, 9, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 60
	bb.Parent = model

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 2
	stroke.Parent = frame
	frame.Parent = bb

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Label"
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = color
	lbl.TextSize = 18
	lbl.Text = text
	lbl.TextWrapped = true
	lbl.Parent = frame
end

local function clearPromptOnAllExcept(except: Model?)
	local container = Workspace:FindFirstChild("LiveBosses")
	if not container then
		return
	end
	for _, m in ipairs(container:GetChildren()) do
		if m:IsA("Model") and m ~= except then
			local p = m:FindFirstChild("InteractPrompt")
			if p then
				p:Destroy()
			end
		end
	end
end

local function pollLoop()
	while true do
		task.wait(0.15)
		local pos = getCharPos()
		if not pos then
			clearPromptOnAllExcept(nil)
			InteractController._candidate = nil
			continue
		end
		local container = Workspace:FindFirstChild("LiveBosses")
		if not container then
			continue
		end

		local best: { instanceId: string, action: string, model: Model, dist: number }? = nil
		for _, m in ipairs(container:GetChildren()) do
			if m:IsA("Model") and m.PrimaryPart then
				local d = (m.PrimaryPart.Position - pos).Magnitude
				local instanceId = m:GetAttribute("InstanceId")
				if type(instanceId) == "string" then
					local onBelt = m:GetAttribute("OnBelt") == true
					local plotIdx = m:GetAttribute("PlotIndex")
					local ownerId = m:GetAttribute("OwnerUserId")
					local action: string? = nil
					if
						onBelt
						and plotIdx == InteractController._lastPlotIndex
						and d <= Constants.Plot.CLAIM_BOSS_RANGE
					then
						action = "[E] Claim"
					elseif
						not onBelt
						and ownerId
						and ownerId ~= 0
						and ownerId ~= player.UserId
						and d <= Constants.Plot.STEAL_BOSS_RANGE
					then
						action = "[Hold E] Steal"
					end
					if action and (not best or d < best.dist) then
						best = { instanceId = instanceId, action = action, model = m, dist = d }
					end
				end
			end
		end

		if best then
			ensurePromptUI(
				best.model,
				best.action,
				best.action:find("Steal") and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(120, 255, 140)
			)
			clearPromptOnAllExcept(best.model)
			InteractController._candidate = { instanceId = best.instanceId, action = best.action, model = best.model }
		else
			clearPromptOnAllExcept(nil)
			InteractController._candidate = nil
		end
	end
end

local function onInputBegan(input: InputObject, gpe: boolean)
	if gpe then
		return
	end
	if input.KeyCode ~= Constants.Keybinds.interact then
		return
	end
	local cand = InteractController._candidate
	if not cand then
		return
	end
	if cand.action:find("Claim") then
		Net:FireServer("RequestClaimBoss", cand.instanceId)
	elseif cand.action:find("Steal") then
		InteractController._stealing = true
		Net:FireServer("RequestStartSteal", cand.instanceId)
	end
end

local function onInputEnded(input: InputObject, gpe: boolean)
	if gpe then
		return
	end
	if input.KeyCode ~= Constants.Keybinds.interact then
		return
	end
	if InteractController._stealing then
		InteractController._stealing = false
		Net:FireServer("RequestCancelSteal")
	end
end

function InteractController:Start()
	task.spawn(pollLoop)
	UserInputService.InputBegan:Connect(onInputBegan)
	UserInputService.InputEnded:Connect(onInputEnded)
end

return InteractController
