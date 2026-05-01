--!strict
--[[
	AtmosphereController — Receives AtmosphereChanged events from the server
	and applies the corresponding biome's Lighting/Atmosphere/Sky locally.

	Lighting properties set on the *client* don't replicate to other clients,
	so each player can be in a different biome simultaneously — exactly what
	we want for arenas.

	The controller also drives PostFXController:SetBaseline so post-processing
	pulses ease back to the biome's tone instead of the neutral default.
]]

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Atmospheres = require(Shared:WaitForChild("Configs"):WaitForChild("Atmospheres"))

local AtmosphereController = {}

local controllers: any
local currentBiome: string? = nil

local function ensureAtmosphere(): Atmosphere
	local atmos = Lighting:FindFirstChild("BiomeAtmosphere")
	if atmos and atmos:IsA("Atmosphere") then
		return atmos
	end
	atmos = Instance.new("Atmosphere")
	atmos.Name = "BiomeAtmosphere"
	atmos.Parent = Lighting
	return atmos :: Atmosphere
end

local function ensureSky(): Sky
	local sky = Lighting:FindFirstChild("BiomeSky")
	if sky and sky:IsA("Sky") then
		return sky
	end
	sky = Instance.new("Sky")
	sky.Name = "BiomeSky"
	sky.Parent = Lighting
	return sky :: Sky
end

local function tweenLightingProps(props: { [string]: any }, duration: number)
	if not props then
		return
	end
	-- Lighting has TweenService support since 2020.
	TweenService:Create(Lighting, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), props)
		:Play()
end

local function applyTableProps(target: Instance, props: { [string]: any }?)
	if not props then
		return
	end
	for k, v in pairs(props) do
		(target :: any)[k] = v
	end
end

local function applyBiome(biomeKey: string?, fadeSec: number)
	if biomeKey == currentBiome then
		return
	end
	currentBiome = biomeKey

	local profile = biomeKey and Atmospheres[biomeKey] or nil
	if profile then
		tweenLightingProps(profile.lighting, fadeSec)
		applyTableProps(ensureAtmosphere(), profile.atmosphere)
		applyTableProps(ensureSky(), profile.sky)
		if controllers and controllers.PostFXController and profile.postFXBaseline then
			controllers.PostFXController:SetBaseline(profile.postFXBaseline, fadeSec)
		end
	else
		-- Returning to the neutral world default. Reduce fog to "none".
		tweenLightingProps({
			Brightness = 2,
			ClockTime = 14,
			FogStart = 100000,
			FogEnd = 100000,
			ColorShift_Top = Color3.fromRGB(0, 0, 0),
			ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
			Ambient = Color3.fromRGB(70, 70, 70),
			OutdoorAmbient = Color3.fromRGB(127, 127, 127),
		}, fadeSec)
		local atmos = Lighting:FindFirstChild("BiomeAtmosphere")
		if atmos then
			atmos:Destroy()
		end
		local sky = Lighting:FindFirstChild("BiomeSky")
		if sky then
			sky:Destroy()
		end
		if controllers and controllers.PostFXController then
			controllers.PostFXController:ResetBaseline(fadeSec)
		end
	end
end

function AtmosphereController:Init(deps: any)
	controllers = deps
	Net:OnEvent("AtmosphereChanged", function(payload)
		if typeof(payload) ~= "table" then
			return
		end
		applyBiome(payload.biome, payload.fadeSec or 1.5)
	end)
end

function AtmosphereController:Apply(biomeKey: string?, fadeSec: number?)
	applyBiome(biomeKey, fadeSec or 1.0)
end

return AtmosphereController
