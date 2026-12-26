local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))

local PianoAnim = {}
local valuesByKey = {}

local function info(instance)
	local v = valuesByKey[instance]
	if v then return v end
	local pivot = instance:GetPivot()
	local lookVector = pivot.LookVector
	local rightVector = pivot.RightVector
	local v2 = {
		keys = {},
		look = lookVector,
		right = rightVector,
		hands = {
			Left = { key = 53, press = 0, last = 0, idle = 1 },
			Right = { key = 67, press = 0, last = 0, idle = 1 },
		},
	}
	local keys = instance:FindFirstChild("Keys")
	for _, part in ipairs(keys and keys:GetChildren() or {}) do
		local midi = part:GetAttribute("Midi") or tonumber(part.Name:match("(%d+)$"))
		if midi and part:IsA("BasePart") then
			local z = part.Size.Z
			v2.keys[midi] = {
				part = part, base = part.CFrame, hinge = part.Position - lookVector * (z / 2), len = z, target = 0, k = 0,
				deg = if VB_Piano.isBlack(midi) then 5.5 else 4.2,
			}
			local VB_SaxWeld = part:FindFirstChild("VB_SaxWeld")
			if VB_SaxWeld then
				local key = v2.keys[midi]
				local cframe = CFrame.new(part.PivotOffset.Position)
				function key.move(k)
					VB_SaxWeld.C0 = key.weld * cframe * CFrame.Angles(math.rad(key.deg * k), 0, 0) * cframe:Inverse()
				end
				key.weld = VB_SaxWeld.C0
			end
		end
	end
	local pedal_Plate = instance:FindFirstChild("Pedal_Plate", true)
	if pedal_Plate then
		local z = pedal_Plate.Size.Z
		v2.pedal = {
			part = pedal_Plate,
			base = pedal_Plate.CFrame,
			hinge = pedal_Plate.Position - lookVector * (z / 2),
			target = 0,
			k = 0,
		}
	end
	valuesByKey[instance] = v2
	instance.Destroying:Connect(function() valuesByKey[instance] = nil end)
	return v2
end

local function tilt(data, degrees) -- 2 equivalent calls inferred from this helper
	local hinge = data.hinge
	return CFrame.new(hinge) * CFrame.fromAxisAngle(data.axis, -math.rad(degrees)) * CFrame.new(-hinge) * data.base
end

local function assign(p, key)
	local left = p.hands.Left
	local right = p.hands.Right
	local v
	if math.abs(key - left.key) <= 4 and math.abs(key - left.key) < math.abs(key - right.key) then
		v = left
	elseif math.abs(key - right.key) <= 4 then
		v = right
	else
		v = key < 60 and left or right
	end
	if v == left and right.key - 3 < key then right.key = math.min(VB_Piano.LAST_KEY, key + 5) end
	if v == right and key < left.key + 3 then left.key = math.max(VB_Piano.FIRST_KEY, key - 5) end
	local now = os.clock()
	v.key = key
	v.press = 1
	v.last = now
end

function PianoAnim.keyDown(instance, value)
	local v = info(instance)
	local key = v.keys[value]
	if key then key.target = 1 end
	assign(v, math.clamp(value, VB_Piano.FIRST_KEY, VB_Piano.LAST_KEY))
end

function PianoAnim.keyUp(key, key2)
	local v = valuesByKey[key]
	local v2 = v and v.keys[key2]
	if v2 then v2.target = 0 end
end

function PianoAnim.keysOf(key)
	return valuesByKey[key] and valuesByKey[key].keys
end

function PianoAnim.allUp(key)
	local v = valuesByKey[key]
	if not v then return end
	for _, key2 in pairs(v.keys) do
		key2.target = 0
	end
	if v.pedal then v.pedal.target = 0 end
end

function PianoAnim.pedal(instance, p)
	if not instance.Parent then return end
	local v = info(instance)
	if v.pedal then v.pedal.target = if p then 1 else 0 end
end

local function isJoint(instance) -- 2 equivalent calls inferred from this helper
	return instance ~= nil and (instance:IsA("Motor6D") or instance:IsA("AnimationConstraint"))
end
local function c0(motor6D) -- 11 equivalent calls inferred from this helper
	if motor6D:IsA("Motor6D") then return motor6D.C0 end
	return motor6D.Attachment0 and motor6D.Attachment0.CFrame or CFrame.identity
end
local function c1(motor6D) -- 11 equivalent calls inferred from this helper
	if motor6D:IsA("Motor6D") then return motor6D.C1 end
	return motor6D.Attachment1 and motor6D.Attachment1.CFrame or CFrame.identity
end

local function align(p, p2, vector)
	local unit = p.Unit
	local v = Vector3.new(0, 0, 1) - unit * unit.Z
	if v.Magnitude < 0.001 then v = Vector3.new(1, 0, 0) - unit * unit.X end
	v = v.Unit
	local unit2 = p2.Unit
	local v2 = vector - unit2 * vector:Dot(unit2)
	if v2.Magnitude < 0.001 then v2 = Vector3.new(0, 1, 0) - unit2 * unit2.Y end
	v2 = v2.Unit
	return CFrame.fromMatrix(Vector3.new(0, 0, 0), unit2, v2)
		* CFrame.fromMatrix(Vector3.new(0, 0, 0), unit, v):Inverse()
end

local function limb(p, motor6D, motor6D2, motor6D3, p2, vector, vector2, vector3, p3)
	local position = (p * c0(motor6D)).Position -- inferred equivalent call
	local offset = c0(motor6D2).Position - c1(motor6D).Position -- inferred equivalent call
	local offset2 = c0(motor6D3).Position - c1(motor6D2).Position -- inferred equivalent call
	local magnitude = offset.Magnitude
	local magnitude2 = offset2.Magnitude
	local v = p2 - position
	local magnitude3 = math.clamp(v.Magnitude, math.abs(magnitude - magnitude2) + 0.02, magnitude + magnitude2 - 0.005)
	local unit = v.Magnitude > 0.0001 and v.Unit or Vector3.new(0, -1, 0)
	local clamped = math.clamp(
		(magnitude * magnitude + magnitude3 * magnitude3 - magnitude2 * magnitude2) / (2 * magnitude * magnitude3),
		-1,
		1
	)
	local v2 = vector - unit * vector:Dot(unit)
	local unit2 = v2.Magnitude > 0.001 and v2.Unit or Vector3.new(0, 1, 0)
	local v3 = unit * clamped + unit2 * math.sqrt(1 - clamped * clamped)
	local v4 = position + v3 * magnitude
	local v5 = position + unit * magnitude3 - v4
	local v6 = p * c0(motor6D) -- inferred equivalent call

	local v7 = align(offset, v3, vector2)
	local v8 = v6.Rotation:Inverse() * v7 * c1(motor6D).Rotation -- inferred equivalent call
	local v9 = v6 * v8 * c1(motor6D):Inverse() * c0(motor6D2) -- inferred equivalent call

	local v10 = align(offset2, v5, vector3)
	local v11 = v9.Rotation:Inverse() * v10 * c1(motor6D2).Rotation -- inferred equivalent call
	local v12 = v9 * v11 * c1(motor6D2):Inverse() -- inferred equivalent call
	local v13 = p3 and (v12 * c0(motor6D3)).Rotation:Inverse() * p3 * c1(motor6D3).Rotation or nil -- inferred equivalent call
	return v8, v11, v13
end

local v = {
	Waist = "UpperTorso",
	Neck = "Head",
	LeftHip = "LeftUpperLeg",
	RightHip = "RightUpperLeg",
	LeftKnee = "LeftLowerLeg",
	RightKnee = "RightLowerLeg",
	LeftAnkle = "LeftFoot",
	RightAnkle = "RightFoot",
	LeftShoulder = "LeftUpperArm",
	RightShoulder = "RightUpperArm",
	LeftElbow = "LeftLowerArm",
	RightElbow = "RightLowerArm",
	LeftWrist = "LeftHand",
	RightWrist = "RightHand",
}

local v2 = {}
local v3 = {}

local function jointsOf(instance)
	local v4 = v2[instance]
	if v4 then return v4 end
	local lowerTorso = instance:FindFirstChild("LowerTorso")
	local lowerTorsoRoot = lowerTorso and lowerTorso:FindFirstChild("Root")
	if not isJoint(lowerTorsoRoot) then -- inferred equivalent call
		return nil
	end
	local childrenByChildName = { Root = lowerTorsoRoot }
	for childName, childName2 in pairs(v) do
		local child = instance:FindFirstChild(childName2)
		local child2 = child and child:FindFirstChild(childName)
		if not isJoint(child2) then -- inferred equivalent call
			return nil
		end
		childrenByChildName[childName] = child2
	end
	v2[instance] = childrenByChildName
	instance.Destroying:Connect(function()
		v2[instance] = nil
		v3[instance] = nil
	end)
	return childrenByChildName
end

local function release(k) -- 1 equivalent call inferred from this helper
	local v4 = v2[k]
	if v4 then
		for _, v5 in pairs(v4) do
			if v5.Parent then v5.Transform = CFrame.identity end
		end
	end
	v3[k] = nil
end

local function keyPoint(state, key, p)
	local v4 = state.keys[key] or state.keys[math.clamp(key, VB_Piano.FIRST_KEY, VB_Piano.LAST_KEY)]
	if not v4 then return nil end
	local part = v4.part
	local v5 = if VB_Piano.isBlack(key) then 0.12 else 0.26
	local v6 = part.Position + Vector3.new(0, 1, 0) * (part.Size.Y / 2 - p)
	return v6 + state.look * (v4.len * v5), v6 + state.look * (v4.len / 2)
end

local function pose(instance, state, instance2, instance3, p, p2): boolean
	local v4 = jointsOf(instance2)
	local humanoidRootPart = instance2:FindFirstChild("HumanoidRootPart")
	if not (v4 and humanoidRootPart) then return false end

	local look = state.look
	local v5 = -look
	local right = state.right

	local rightVector = instance3.CFrame.RightVector
	local function lateral(pos) -- 3 equivalent calls inferred from this helper
		return (pos - instance3.Position):Dot(rightVector)
	end
	local left = state.hands.Left
	local right2 = state.hands.Right
	local v6 = 0
	if left.pos and right2.pos then
		v6 = (lateral(left.pos) + lateral(right2.pos)) / 2 -- inferred equivalent call
	end
	state.lean = (state.lean or 0) + (math.clamp(v6, -2.5, 2.5) - (state.lean or 0)) * (1 - math.exp(-p * 3))
	state.phrase = (state.phrase or 0)
		+ (math.max(left.press, right2.press) - (state.phrase or 0)) * (1 - math.exp(-p * 9))
	local phrase = state.phrase
	local v7 = math.sin(p2 * 1.5)
	v4.Waist.Transform = CFrame.Angles(
		math.rad(-10 - 2 * phrase + v7 * 0.8),
		math.rad(-7 * state.lean),
		math.rad(-3 * state.lean)
	)
	local v8 = left.last > right2.last and left or right2
	state.gaze = (state.gaze or 0) + ((v8.pos and lateral(v8.pos) or 0) - (state.gaze or 0)) * (1 - math.exp(-p * 4)) -- inferred equivalent call
	v4.Neck.Transform = CFrame.Angles(
		math.rad(-16),
		math.rad(math.clamp(-9 * state.gaze, -22, 22)) + math.rad(math.sin(p2 * 0.3) * 2),
		0
	)

	local root = v4.Root
	local cframe = humanoidRootPart.CFrame * c0(root) -- inferred equivalent call
	local v9 = cframe * c1(root) -- inferred equivalent call
		:Inverse() * c0(v4.LeftHip) -- inferred equivalent call
	local v10 = cframe * c1(root) -- inferred equivalent call
		:Inverse() * CFrame.new(0, c0(v4.LeftHip).Position.Y, 0) -- inferred equivalent call
	local v11 = instance3.Position.Y + instance3.Size.Y / 2 + 0.5
	local v12 = instance3.Position + look * 0.15
	local vector3 = Vector3.new(v12.X - v10.Position.X, v11 - v9.Position.Y, v12.Z - v10.Position.Z)
	local cframe2 = CFrame.new(cframe.Rotation:Inverse() * vector3)
	root.Transform = cframe2
	local v13 = cframe * cframe2 * c1(root):Inverse() -- inferred equivalent call
	local v14 = v13 * c0(v4.Waist) * v4.Waist.Transform * c1(v4.Waist):Inverse() -- inferred equivalent call

	for _, v15 in ipairs({
		"Left",
		"Right",
	}) do
		local hand = state.hands[v15]
		hand.press = math.max(0, hand.press - p * 6)
		local key = state.keys[hand.key]
		local target = key and key.target or 0
		hand.idle += ((target == 0 and os.clock() - hand.last > 1.4 and 1 or 0) - hand.idle) * (1 - math.exp(-p * 2.5))
		local v16 = math.max(hand.press * hand.press * (3 - 2 * hand.press), target * 0.8)
		local v17, v18 = keyPoint(state, hand.key, 0)
		if v17 then
			local v19 = math.max(0, os.clock() - hand.last)
			local v20 = math.sin(math.pi * math.clamp((v19 - 0.075) / 0.25, 0, 1)) * (1 - target)
			local pos = v18
				+ look * (0.3 + 0.036 * v20)
				+ Vector3.new(0, 1, 0) * (0.14 + 0.16 * hand.idle + 0.068 * v20 - v16 * 0.095)
			if not hand.pos then
				hand.pos = pos
				hand.vel = Vector3.new(0, 0, 0)
			end
			local v21 = (pos - hand.pos) * Vector3.new(1, 0, 1)
			pos += Vector3.new(0, 1, 0) * math.min(0.32, v21.Magnitude * 0.39)
			local count = math.max(1, math.ceil(p / (1 / 120)))
			local v22 = p / count
			for _ = 1, count do
				local v23 = (pos - hand.pos) * 484 - hand.vel * 44
				hand.vel += v23 * v22
				hand.pos += hand.vel * v22
			end

			local v23 = if v15 == "Left" then 1 else -1
			local v24 = right * (0.6 * v23) - Vector3.new(0, 1, 0) + look * 0.45
			local v25 = v17 - Vector3.new(0, 1, 0) * (v16 * 0.08) - hand.pos
			local unit = v25.Magnitude > 0.05 and v25.Unit or (v5 - Vector3.new(0, 1, 0)).Unit
			local v26 = align(Vector3.new(0, -1, 0), unit, -Vector3.new(0, 1, 0))
			local transform, transform2, transform3 = limb(
				v14,
				v4[v15 .. "Shoulder"],
				v4[v15 .. "Elbow"],
				v4[v15 .. "Wrist"],
				hand.pos,
				v24,
				v24,
				-Vector3.new(0, 1, 0),
				v26
			)
			v4[v15 .. "Shoulder"].Transform = transform
			v4[v15 .. "Elbow"].Transform = transform2
			v4[v15 .. "Wrist"].Transform = transform3
		end
	end

	local y = instance:GetPivot().Position.Y
	local k = state.pedal and state.pedal.k or 0
	for _, v15 in ipairs({
		"Left",
		"Right",
	}) do
		local v16 = v13 * c0(v4[v15 .. "Hip"]) -- inferred equivalent call
		local v17
		if v15 == "Right" and state.pedal then
			local part = state.pedal.part
			v17 = part.Position + Vector3.new(0, 1, 0) * (0.32 - k * 0.05) + look * 0.18
		else
			v17 = Vector3.new(v16.Position.X, y + 0.3, v16.Position.Z) + v5 * 1.15 + right * 0.15
		end
		local v18 = v5 + Vector3.new(0, 0.6, 0)
		local v19 = v15 == "Right" and math.rad(-10 - 10 * k) or 0
		local cframe3 = CFrame.lookAt(Vector3.new(0, 0, 0), Vector3.new(v5.X, 0, v5.Z)) * CFrame.Angles(v19, 0, 0)
		local transform, transform2, transform3 = limb(
			v13,
			v4[v15 .. "Hip"],
			v4[v15 .. "Knee"],
			v4[v15 .. "Ankle"],
			v17,
			v18,
			-Vector3.new(0, 1, 0),
			look,
			cframe3
		)
		v4[v15 .. "Hip"].Transform = transform
		v4[v15 .. "Knee"].Transform = transform2
		v4[v15 .. "Ankle"].Transform = transform3
	end
	return true
end

local function face(parent, name, size, cframe)
	local _piano_Body = parent:FindFirstChild("Piano_Body")
	local child = parent:FindFirstChild(name)
	if child then return child end
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CFrame = parent:GetPivot() * cframe * CFrame.Angles(math.rad(90), 0, 0)
	part.Parent = parent
	return part
end

local function label(surfaceGui, text, xScale, xScale2, _, color, p)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.Position = UDim2.fromScale(xScale, 0.5)
	textLabel.Size = UDim2.fromScale(xScale2, 1)
	textLabel.Text = text
	textLabel.TextScaled = true
	textLabel.Font = p or Enum.Font.GothamBold
	textLabel.TextColor3 = color or Color3.fromRGB(200, 200, 205)
	textLabel.Parent = surfaceGui
	return textLabel
end

function PianoAnim.screen(instance)
	if instance:GetAttribute("VB_ScreenDone") then return end
	if instance:GetAttribute("NoScreen") then return end

	local parent = face(instance, "VB_PanelLabels", Vector3.new(6, 0.11, 0.01), CFrame.new(0, 3.483, 0.19))
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 140
	surfaceGui.LightInfluence = 0.4
	surfaceGui.Parent = parent

	for _, v4 in ipairs({
		{ -2.15, "SHEETS" }, { -1.75, "TONE" }, { -1.35, "SUSTAIN" }, { -0.95, "DEMO" },
		{ 0.95, "TRANS -" }, { 1.35, "TRANS +" }, { 1.85, "VOL -" }, { 2.25, "VOL +" },
	}) do
		label(surfaceGui, v4[2], (v4[1] + 3) / 6, 0.065, nil, Color3.fromRGB(196, 198, 204))
	end

	local parent2 = face(instance, "VB_Lcd", Vector3.new(1.36, 0.4, 0.01), CFrame.new(0, 3.53, 0.55))
	local surfaceGui2 = Instance.new("SurfaceGui")
	surfaceGui2.Face = Enum.NormalId.Front
	surfaceGui2.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui2.PixelsPerStud = 160
	surfaceGui2.LightInfluence = 0
	surfaceGui2.Brightness = 1.6
	surfaceGui2.Parent = parent2
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Vertical
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.Parent = surfaceGui2
	local v4 = {}
	for i = 1, 3 do
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Size = UDim2.fromScale(0.92, 0.3)
		textLabel.TextScaled = true
		textLabel.Font = Enum.Font.Code
		textLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
		textLabel.LayoutOrder = i
		textLabel.Parent = surfaceGui2
		v4[i] = textLabel
	end
	local function refresh()
		local tone = VB_Piano.tone(instance:GetAttribute("Tone"))
		local transpose = instance:GetAttribute("Transpose") or 0
		v4[1].Text = tone.name
		v4[2].Text = string.format("Transpose %s%d", transpose > 0 and "+" or "", transpose)
		v4[3].Text = string.format(
			"Volume %d%%%s",
			math.floor((instance:GetAttribute("Volume") or 0.8) * 100 + 0.5),
			instance:GetAttribute("Sustain") and "  SUS" or ""
		)
	end
	refresh()
	instance.AttributeChanged:Connect(refresh)
	instance:SetAttribute("VB_ScreenDone", true)
end

function PianoAnim.start()
	RunService.RenderStepped:Connect(function(dt)
		local currentCamera = workspace.CurrentCamera
		local position = currentCamera and currentCamera.CFrame.Position
		for k, v4 in pairs(valuesByKey) do
			if k.Parent and (not position or (k:GetPivot().Position - position).Magnitude < 160) then
				for _, key in pairs(v4.keys) do
					if key.k ~= key.target then
						local v5 = if key.target > key.k then 40 else 14
						key.k = key.target > key.k and math.min(key.target, key.k + dt * v5)
							or math.max(key.target, key.k - dt * v5)
						if key.move then
							key.move(key.k)
						else
							key.axis = key.axis or v4.right
							key.part.CFrame = key.k <= 0 and key.base or tilt(key, key.deg * key.k) -- inferred equivalent call
						end
					end
				end
				local pedal = v4.pedal
				if pedal and pedal.k ~= pedal.target then
					pedal.k = pedal.target > pedal.k and math.min(1, pedal.k + dt * 12) or math.max(0, pedal.k - dt * 8)
					pedal.axis = pedal.axis or v4.right
					pedal.part.CFrame = pedal.k <= 0 and pedal.base or tilt(pedal, 8 * pedal.k) -- inferred equivalent call
				end
			end
		end
	end)

	local flag = false
	RunService.PreSimulation:Connect(function(dt)
		local now = os.clock()
		local set = {}
		for _, v4 in ipairs(CollectionService:GetTagged(VB_Piano.TAG)) do
			local seat = v4:FindFirstChild("Seat", true)
			local occupant = seat and seat.Occupant
			if occupant and occupant.Parent and occupant.Parent:GetAttribute("VB_BandBot") then
				local success, result = pcall(pose, v4, info(v4), occupant.Parent, seat, dt, now)
				if success and result then
					set[occupant.Parent] = true
					v3[occupant.Parent] = true
				end
			end
			local player = v4:GetAttribute("Player")
			if not (player and player ~= 0 and v4:IsDescendantOf(workspace)) then
				continue
			end
			local playerByUserId = Players:GetPlayerByUserId(player)
			local character = playerByUserId and playerByUserId.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local seat2 = v4:FindFirstChild("Seat", true)
			if not (humanoid and seat2 and humanoid.SeatPart == seat2) then
				continue
			end
			local success, result = pcall(pose, v4, info(v4), character, seat2, dt, now)
			if success and result then
				set[character] = true
				v3[character] = true
			end
			if not (success or flag) then
				flag = true
				warn("[VB piano] pose: " .. tostring(result))
			end
		end

		for k in pairs(v3) do
			if not set[k] then
				release(k) -- inferred equivalent call
			end
		end
	end)
end

return PianoAnim