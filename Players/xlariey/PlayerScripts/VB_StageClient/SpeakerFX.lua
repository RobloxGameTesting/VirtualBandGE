local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_Stage = require(ReplicatedStorage:WaitForChild("VB_Stage"))

local SpeakerFX = {}

local UserInputService = game:GetService("UserInputService")
local v

if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
	v = 20
else
	v = 30
end

local v2 = {}
local flag = true
local flag2 = false
local flag3 = false
local v3 = 0
local v4 = 0
local v5 = 0
SpeakerFX.forced = nil

local function collect()
	v2 = {}
	local v6 = {}
	for _, v7 in ipairs(VB_Stage.stages()) do
		for _, childName in ipairs({
			"StageSpeakerLeft",
			"StageSpeakerRight",
		}) do
			local child = v7:FindFirstChild(childName)
			if child then v6[#v6 + 1] = { child, v7 } end
		end
	end
	local child = workspace:FindFirstChild(VB_Stage.MODEL_NAME)
	local virtualBandMap = workspace:FindFirstChild("VirtualBandMap")
	local mainStage = virtualBandMap and virtualBandMap:FindFirstChild("MainStage")
	if mainStage and child then
		for _, model in ipairs(mainStage:GetChildren()) do
			if model.Name == "SpeakerStack" and model:IsA("Model") then
				v6[#v6 + 1] = { model, child }
			end
		end
	end

	for _, v7 in ipairs(v6) do
		local v8 = v7[1]
		local position = v8:GetBoundingBox().Position
		local v9 = { cones = {}, edges = {}, lights = {}, stage = v7[2] }
		local descendants = {}
		local descendants2 = {}
		local descendants3 = {}
		for _, descendant in ipairs(v8:GetDescendants()) do
			if descendant:IsA("BasePart") then
				if descendant.Name == "Cone" then
					descendants3[#descendants3 + 1] = descendant
				elseif descendant.Name == "ConeCap" then
					descendants[#descendants + 1] = descendant
				elseif descendant.Name == "ConeRing" then
					descendants2[#descendants2 + 1] = descendant
				elseif descendant.Name == "EdgeGlow" then
					v9.edges[#v9.edges + 1] = { part = descendant, base = descendant.Transparency }
				end
			elseif descendant:IsA("PointLight") and descendant.Name == "PulseLight" then
				v9.lights[#v9.lights + 1] = descendant
			end
		end
		local function nearest(descendants4, position2)
			local v10
			local v11 = 0.7
			for _, item in ipairs(descendants4) do
				local magnitude = (item.Position - position2).Magnitude
				if magnitude < v11 then
					v10 = item
					v11 = magnitude
				end
			end
			return v10
		end
		for _, part in ipairs(descendants3) do
			local rightVector = part.CFrame.RightVector
			if rightVector:Dot(part.Position - position) < 0 then rightVector = -rightVector end
			local cap = nearest(descendants, part.Position)
			local ring = nearest(descendants2, part.Position)
			v9.cones[#v9.cones + 1] = {
				part = part, base = part.CFrame, dir = rightVector,
				cap = cap, capBase = cap and cap.CFrame,
				ring = ring, ringBase = ring and ring.Transparency or 0.9,
				phase = math.random() * 6.28,
			}
		end
		v2[#v2 + 1] = v9
	end
	flag = false

	for _, v7 in ipairs(v2) do
		if #v7.cones == 0 then
			flag = true
			break
		end
	end

	if #v2 == 0 then flag = true end
end

local lastNearest
local function apply(p, p2, p3)
	p3 = p3 or lastNearest
	for _, v6 in ipairs(v2) do
		if v6.stage == p3 then
			for _, cone in ipairs(v6.cones) do
				local part = cone.part
				if part.Parent then
					local v7 = math.sin(p2 * 38 + cone.phase) * 0.18 + 1
					part.CFrame = cone.base + cone.dir * (p * 0.2 * v7)
					if cone.cap and cone.cap.Parent then
						cone.cap.CFrame = cone.capBase + cone.dir * (p * 0.34 * v7)
					end
					if cone.ring and cone.ring.Parent then
						cone.ring.Transparency = cone.ringBase - (cone.ringBase - 0.15) * (math.min)(p, 1)
					end
				else
					flag = true
				end
			end
			for _, edge in ipairs(v6.edges) do
				if edge.part.Parent then
					edge.part.Transparency = edge.base * (1 - (math.min)(p, 1))
				end
			end
			for _, light in ipairs(v6.lights) do
				local brightness = (math.min)(p, 1) * 2.2
				if
					light.Parent
					and (
						math.abs(light.Brightness - brightness) >= 0.17600000000000002
						or brightness == 0 and light.Brightness ~= 0
					)
				then
					light.Brightness = brightness
				end
			end
		end
	end
end

local function sample()
	local maxPlaybackLoudness = 0
	local v6 = lastNearest and VB_Stage.emitter(lastNearest)
	if v6 then
		for _, sound in ipairs(v6:GetChildren()) do
			if sound:IsA("Sound") and sound.IsPlaying then
				maxPlaybackLoudness = math.max(maxPlaybackLoudness, sound.PlaybackLoudness)
			end
		end
	end
	for _, attachment in ipairs(workspace.Terrain:GetChildren()) do
		if attachment:IsA("Attachment") and attachment.Name:sub(1, 10) == "VB_Source_" then
			local v7 = tonumber(attachment.Name:sub(11))
			local playerByUserId = v7 and Players:GetPlayerByUserId(v7)
			if playerByUserId and lastNearest and VB_Stage.stageOf(playerByUserId) == lastNearest then
				for _, sound in ipairs(attachment:GetChildren()) do
					if sound:IsA("Sound") and sound.IsPlaying then
						maxPlaybackLoudness = math.max(maxPlaybackLoudness, sound.PlaybackLoudness)
					end
				end
			end
		end
	end
	return maxPlaybackLoudness
end

function SpeakerFX.hit(value)
	v4 = math.max(v4, value or 0.6)
end

function SpeakerFX.rescan()
	flag = true
end

function SpeakerFX.rest()
	apply(0, 0)
	flag3 = false
	v3 = 0
	v4 = 0
end

function SpeakerFX.start()
	if flag2 then return end
	flag2 = true
	local elapsed = 0
	local elapsed2 = 0
	local elapsed3 = 0
	local elapsed4 = 0
	RunService.Heartbeat:Connect(function(dt)
		if game:GetService("ReplicatedStorage"):GetAttribute("VB_LightsOff") then return end
		elapsed2 += dt
		elapsed += dt
		elapsed3 += dt
		elapsed4 += dt
		if elapsed4 < 1 / v then return end
		dt = elapsed4
		elapsed4 = 0
		if flag and elapsed3 > 1 then
			elapsed3 = 0
			collect()
		end
		if #v2 == 0 then return end

		local currentCamera = workspace.CurrentCamera
		local nearest = VB_Stage.nearest(currentCamera and currentCamera.CFrame.Position)
		if nearest ~= lastNearest then
			if lastNearest then apply(0, elapsed2, lastNearest) end
			lastNearest = nearest
			v3 = 0
			v4 = 0
		end
		local outputPart = VB_Stage.outputPart(lastNearest)
		if currentCamera and outputPart and (outputPart.Position - currentCamera.CFrame.Position).Magnitude > 220 then
			return
		end
		if lastNearest and VB_Stage.audible(lastNearest) <= 0 then
			if flag3 then
				apply(0, elapsed2)
				flag3 = false
				v3 = 0
				v4 = 0
			end
			return
		end

		if elapsed >= 1 / 30 then
			elapsed = 0
			if SpeakerFX.forced then
				v5 = SpeakerFX.forced
			else
				v5 = math.clamp((sample() / 350) ^ 0.6, 0, 1)
			end
		end
		v4 *= math.exp(-dt * 10)
		local v6 = math.max(v5, v4)
		v3 = math.max(v6, v3 * math.exp(-dt * 8))

		if v3 < 0.004 then
			if flag3 then
				apply(0, elapsed2)
				flag3 = false
			end
			return
		end
		flag3 = true
		apply(v3, elapsed2)
	end)
end

return SpeakerFX