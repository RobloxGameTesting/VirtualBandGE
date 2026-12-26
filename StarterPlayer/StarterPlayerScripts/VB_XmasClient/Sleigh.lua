local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bells = require(script.Parent:WaitForChild("Bells"))

local Sleigh = {}
local sleighFlight, heartbeatConnection

local function swing(p): number -- 10 equivalent calls inferred from this helper
	return math.sin(2 * math.pi * p)
end
local function fold(p): number -- 6 equivalent calls inferred from this helper
	return math.max(0, math.cos(2 * math.pi * p))
end
local v = {
	Ass = function(p)
		return 5 * swing(p + 0.1) -- inferred equivalent call
	end,
	Neck1 = function(p)
		return -7 + 6 * swing(p + 0.3) -- inferred equivalent call
	end, Neck2 = function(p)
		return -3 + 5 * swing(p + 0.36) -- inferred equivalent call
	end, Fakehead = function(p)
		return 6 - 7 * swing(p + 0.33) -- inferred equivalent call
	end,
	Tail = function(p)
		return -28 + 14 * swing(p + 0.5) -- inferred equivalent call
	end,
}
for k, v2 in pairs({
	L = 0,
	R = 0.09,
}) do
	v[k .. "Shoulder"] = function(p)
		return 16 + 40 * swing(p - v2) -- inferred equivalent call
	end
	v[k .. "Forearm"] = function(p)
		return -8 - 62 * fold(p - v2) -- inferred equivalent call
	end
	v[k .. "Lowerforearm"] = function(p)
		return -4 - 44 * fold(p - v2 - 0.03) -- inferred equivalent call
	end
	v[k .. "Wrist"] = function(p)
		return -6 - 30 * fold(p - v2 - 0.06) -- inferred equivalent call
	end
	v[k .. "Thigh"] = function(p)
		return -8 + 38 * swing(p - v2 + 0.46) -- inferred equivalent call
	end
	v[k .. "Knee"] = function(p)
		return -30 * fold(p - v2 + 0.46) -- inferred equivalent call
	end
	v[k .. "Calf"] = function(p)
		return 6 + 34 * fold(p - v2 + 0.43) -- inferred equivalent call
	end
	v[k .. "Ankle"] = function(p)
		return -8 - 34 * fold(p - v2 + 0.4) -- inferred equivalent call
	end
end
local function skeleton(reindeer)
	local result = {}
	local pivotsByName = {}
	local v2 = reindeer:GetChildren()
	while #v2 > 0 do
		local v3 = {}
		for _, part in ipairs(v2) do
			local up = part:GetAttribute("Up")
			if up and not pivotsByName[up] and reindeer:FindFirstChild(up) then
				v3[#v3 + 1] = part
			else
				local pivot = part:GetAttribute("Pivot") or part.Position
				pivotsByName[part.Name] = pivot
				result[#result + 1] = {
					name = part.Name,
					up = pivotsByName[up or ""] and up or nil,
					joint = pivot,
					from = pivot - (pivotsByName[up or ""] or Vector3.new(0, 0, 0)),
					rest = CFrame.new(-pivot) * part.CFrame,
				}
			end
		end
		if #v3 == #v2 then
			break
		end
		v2 = v3
	end
	return result
end

function Sleigh.stop()
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	if sleighFlight then
		sleighFlight:Destroy()
		sleighFlight = nil
	end
end

local function sparkles(parent, rate, max, y)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 226, 140), Color3.fromRGB(255, 255, 255))
	local numberRange = NumberRange.new(1.4, 2.6)
	local numberRange2 = NumberRange.new(max * 0.4, max)
	local vector2 = Vector2.new(y, y)
	particleEmitter.Rate = rate
	particleEmitter.Lifetime = numberRange
	particleEmitter.Speed = numberRange2
	particleEmitter.SpreadAngle = vector2
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.9, 0.3),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Acceleration = Vector3.new(0, -4, 0)
	particleEmitter.LightEmission = 0.8
	particleEmitter.LightInfluence = 0
	particleEmitter.Drag = 1
	particleEmitter.Parent = parent
	return particleEmitter
end

local function fly(parent, data, p, seed)
	local random = Random.new(seed)
	local v2 = math.rad(random:NextNumber(-24, 24)) + (if seed % 2 == 0 then math.pi else 0)
	local vector3 = Vector3.new(math.cos(v2), 0, math.sin(v2))
	sleighFlight = Instance.new("Model")
	sleighFlight.Name = "SleighFlight"
	local v3 = {}
	local v4 = {}
	local v5 = {}
	local function own(p2) -- 4 equivalent calls inferred from this helper
		v5[#v5 + 1] = { p2, p2.Transparency }
	end
	local entries = {}

	local clone = data.Sleigh:Clone()
	if p < 2 and clone:FindFirstChild("Presents") then clone.Presents:Destroy() end
	clone:ScaleTo(1.5)
	for _, part in ipairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then
			entries[#entries + 1] = { part, part.CFrame }
			own(part) -- inferred equivalent call
		end
	end
	clone.Parent = sleighFlight
	local parent2 = entries[1][1]

	local clone2 = data.Rider:Clone()
	clone2:ScaleTo(clone2:GetScale() * 0.8 * 1.5)
	for _, part in ipairs(clone2:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency < 1 then
			own(part) -- inferred equivalent call
		end
	end
	local humanoidRootPart = clone2.HumanoidRootPart
	local cframe = CFrame.new(0, 2.175, 1.0499999999999998) * clone2:GetPivot():ToObjectSpace(humanoidRootPart.CFrame)
	clone2.Parent = sleighFlight
	local v6 = skeleton(data.Reindeer)
	local v7 = {}
	for i = 1, if p == 2 then 3 elseif p == 1 then 2 else 1 do
		for j = -1, 1, 2 do
			local clone3 = data.Reindeer:Clone()
			clone3:ScaleTo(1.5)
			local childrenByName = {}
			for _, child in ipairs(clone3:GetChildren()) do
				childrenByName[child.Name] = child
				own(child) -- inferred equivalent call
			end
			clone3.Parent = sleighFlight
			v7[#v7 + 1] = {
				parts = childrenByName,
				at = CFrame.new(j * 2.5, 0, -5.5 - i * 9.6),
				phase = i * 0.31 + j * 0.07,
			}
		end
	end
	local v8 = -5.5 - #v7 / 2 * 9.6
	local function rope(p2, lookAt)
		local part = Instance.new("Part")
		local v9 = lookAt - p2
		local vector3_2 = Vector3.new(0.13, 0.13, v9.Magnitude)
		local color = Color3.fromRGB(96, 22, 24)
		local fabric = Enum.Material.Fabric
		part.Size = vector3_2
		part.Color = color
		part.Material = fabric
		local parent3 = sleighFlight
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Parent = parent3
		entries[#entries + 1] = { part, CFrame.lookAt((p2 + lookAt) / 2, lookAt) }
		own(part) -- inferred equivalent call
	end

	rope(Vector3.new(-0.7, 6.2, -2), Vector3.new(-1.35, 5.6, v8))
	rope(Vector3.new(-1.2, 2.4, -6), Vector3.new(-1.35, 4.4, v8))
	rope(Vector3.new(0.7, 6.2, -2), Vector3.new(1.35, 5.6, v8))
	rope(Vector3.new(1.2, 2.4, -6), Vector3.new(1.35, 4.4, v8))

	local touch = Instance.new("Part")
	touch.Size = Vector3.new(18, 18, 26 - v8)
	touch.Transparency = 1
	touch.Anchored = true
	touch.CanCollide = false
	touch.CanTouch = false
	touch.CastShadow = false
	local parent3 = sleighFlight
	touch.Name = "Touch"
	touch.Parent = parent3
	entries[#entries + 1] = { touch, CFrame.new(0, 4, v8 / 2) }
	local v9 = p > 0 and not ReplicatedStorage:GetAttribute("VB_KitFxOff")
	local v10 = v9 and sparkles(parent2, p == 2 and 45 or 20, 4, 25)
	local v11 = Bells.loop(touch, "rbxassetid://9114826038", 0.32, 420)
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 500
	clickDetector.Parent = touch
	local lastTime = 0
	clickDetector.MouseClick:Connect(function()
		if os.clock() - lastTime < 1 then return end
		lastTime = os.clock()
		Bells.play(touch, "rbxassetid://9114826043", 0.6, 500)
		if v9 then sparkles(parent2, 0, 26, 180):Emit(if p == 2 then 90 else 45) end
	end)
	sleighFlight.Parent = parent
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://507770239"
	local track = clone2.Humanoid.Animator:LoadAnimation(animation)
	track.Looped = true
	track:Play()
	local lastClamped = -1
	local v12 = 0
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local v13 = workspace:GetServerTimeNow() - seed * 180
		if v13 >= 20 then
			Sleigh.stop()
			return
		end
		local function at(p2) -- 2 equivalent calls inferred from this helper
			local v14 = (p2 * 2 - 1) * 300
			return Vector3.new(25, 0, 84) + vector3 * v14 + Vector3.new(0, 60 + 100 * (v14 / 300) ^ 2, 0)
		end
		local v14 = v13 / 20
		local v15 = at(v14) -- inferred equivalent call

		local v16 = CFrame.lookAt(v15, at(v14 + 0.01)) -- inferred equivalent call
			* CFrame.new(0, math.sin(v13 * 2) * 0.6, 0)
			* CFrame.Angles(math.sin(v13 * 2 + 1) * 0.027925268031909273, 0, math.sin(v13 * 1.3) * math.rad(2))
		local count = 0
		for _, v17 in ipairs(entries) do
			count += 1
			v3[count], v4[count] = v17[1], v16 * v17[2]
		end
		local VB_MotionOff = ReplicatedStorage:GetAttribute("VB_MotionOff")
		for _, v17 in ipairs(v7) do
			local v18 = if VB_MotionOff then 0.2 else (v13 * 1.55 + v17.phase) % 1
			local v19 = v16
				* v17.at
				* CFrame.new(0, 0.55 * swing(v18 + 0.2), 0.3 * swing(v18)) -- inferred equivalent call
				* CFrame.new(0, 5.5, 0)
				* CFrame.Angles(math.rad(7) * swing(v18 + 0.42), 0, 0) -- inferred equivalent call
				* CFrame.new(0, -5.5, 0)
			local v20 = {}
			for _, v21 in ipairs(v6) do
				local v22 = v[v21.name]
				local v23 = v21.up and v20[v21.up] or v19
				local v24 = v23 * CFrame.new(v21.from * 1.5)
				if v22 then v24 *= CFrame.Angles(math.rad(v22(v18)), 0, 0) end
				v20[v21.name] = v24
				local part = v17.parts[v21.name]
				if part then
					count += 1
					local v25 = v24 * CFrame.new(v21.rest.Position * 1.5) * v21.rest.Rotation
					v3[count] = part
					v4[count] = v25
				end
			end
		end
		humanoidRootPart.CFrame = v16 * cframe
		workspace:BulkMoveTo(v3, v4, Enum.BulkMoveMode.FireCFrameChanged)
		local clamped = math.clamp(math.max(1 - v13 / 1.2, 1 - (20 - v13) / 1.2), 0, 1)
		if clamped ~= lastClamped then
			lastClamped = clamped
			for _, v17 in ipairs(v5) do
				v17[1].Transparency = 1 - (1 - v17[2]) * (1 - clamped)
			end
		end
		if v12 == 0 and v13 > 7.199999999999999 then
			v12 = 1
			if v13 < 10 then Bells.play(touch, "rbxassetid://126126977746470", 0.3, 420) end
		elseif v12 == 1 and v13 > 8.4 then
			v12 = 2
			if v13 < 12 then Bells.play(touch, "rbxassetid://121145660103072", 0.8, 500) end
		end
		if v10 then v10.Enabled = clamped == 0 end
		v11.Volume = (1 - clamped) * 0.32
	end)
end

function Sleigh.step(parent, data, p)
	local serverTimeNow = workspace:GetServerTimeNow()
	local v2 = serverTimeNow // 180
	if not sleighFlight and serverTimeNow - v2 * 180 < 17 then fly(parent, data, p, v2) end
end
return Sleigh