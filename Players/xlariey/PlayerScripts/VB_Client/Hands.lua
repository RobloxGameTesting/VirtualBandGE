local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GuitarStrings = require(script.Parent.GuitarStrings)
local VB_Shared = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Shared"))

local Hands = {}
local placeArm

local v = { "ShoulderBallSocket", "ElbowBallSocket", "WristBallSocket" }

local valuesByKey = {}
local v2 = {}

local function dropStrings(key) -- 3 equivalent calls inferred from this helper
	local v3 = v2[key]
	if v3 then
		v2[key] = nil
		pcall(function() v3.obj:Destroy() end)
	end
end

local function syncStrings(key, instance)
	local v3 = v2[key]
	if v3 and (not instance or v3.tool ~= instance or not v3.obj:IsAlive()) then
		dropStrings(key) -- inferred equivalent call

		v3 = nil
	end
	if not instance or v3 then return end

	local obj = GuitarStrings.create(instance, instance:GetAttribute("VB_Instrument") == "bass")
	if obj then
		obj.RealOrder = instance:GetAttribute("VB_RealStringOrder") == true
		v2[key] = { tool = instance, obj = obj }
	end
end

local function guitarOf(player)
	local character = player.Character
	if not character then return nil end
	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("VB_Guitar") then return tool, character end
	end
end

local function tooFar(userId, instance): boolean -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if not (currentCamera and humanoidRootPart) then return false end
	local magnitude = (humanoidRootPart.Position - currentCamera.CFrame.Position).Magnitude
	return (valuesByKey[userId] and 170 or 140) < magnitude
end

local function freeArmLimits(p, instance)
	p.sockets = {}
	for _, v3 in ipairs({ "Left", "Right" }) do
		for _, v4 in ipairs(v) do
			for _, ballSocketConstraint in ipairs(instance:GetDescendants()) do
				if ballSocketConstraint.Name ~= v3 .. v4 or not ballSocketConstraint:IsA("BallSocketConstraint") then
					continue
				end
				if ballSocketConstraint:GetAttribute("VB_LimOrig") == nil then
					ballSocketConstraint:SetAttribute("VB_LimOrig", ballSocketConstraint.LimitsEnabled)
					ballSocketConstraint:SetAttribute("VB_TwistOrig", ballSocketConstraint.TwistLimitsEnabled)
				end
				ballSocketConstraint:SetAttribute(
					"VB_LimFree",
					(ballSocketConstraint:GetAttribute("VB_LimFree") or 0) + 1
				)
				ballSocketConstraint.LimitsEnabled = false
				ballSocketConstraint.TwistLimitsEnabled = false
				p.sockets[#p.sockets + 1] = ballSocketConstraint
			end
		end
	end
end

local function restoreArmLimits(p)
	for _, v3 in ipairs(p.sockets or {}) do
		if v3.Parent then
			local v4 = math.max((v3:GetAttribute("VB_LimFree") or 1) - 1, 0)
			v3:SetAttribute("VB_LimFree", v4)
			if v4 == 0 then
				local VB_LimOrig = v3:GetAttribute("VB_LimOrig")
				local VB_TwistOrig = v3:GetAttribute("VB_TwistOrig")
				if VB_LimOrig ~= nil then v3.LimitsEnabled = VB_LimOrig end
				if VB_TwistOrig ~= nil then v3.TwistLimitsEnabled = VB_TwistOrig end
				v3:SetAttribute("VB_LimOrig", nil)
				v3:SetAttribute("VB_TwistOrig", nil)
				v3:SetAttribute("VB_LimFree", nil)
			end
		end
	end
	p.sockets = nil
end

local function armLength(_, p, instance, instance2, instance3)
	local child = instance:FindFirstChild(p .. "ShoulderRigAttachment")
	local child2 = instance:FindFirstChild(p .. "ElbowRigAttachment")
	local child3 = instance2:FindFirstChild(p .. "ElbowRigAttachment")
	local child4 = instance2:FindFirstChild(p .. "WristRigAttachment")
	local child5 = instance3:FindFirstChild(p .. "WristRigAttachment")
	if not (child and child2 and child3 and child4 and child5) then
		return (instance.Size.Y + instance2.Size.Y) * 0.8
	end
	return (child.Position - child2.Position).Magnitude
		+ (child3.Position - child4.Position).Magnitude
		+ child5.Position.Magnitude
end

local function destroyRig(key)
	local v3 = valuesByKey[key]
	if not v3 then return end
	valuesByKey[key] = nil
	restoreArmLimits(v3)
	for _, obj in ipairs(v3.objs) do
		if obj.Parent then obj:Destroy() end
	end
end

local function fretPoint(data, p, value, p2): Vector3 -- 1 equivalent call inferred from this helper
	local v3 = (math.max)(p - 0.5, 1)
	local v4 = data.lanes and data.lanes[p2 or value]
	if v4 then
		local lerped = v4.nut:Lerp(v4.bridge, 1 - 2 ^ (-v3 / 12))
		return Vector3.new(lerped.X, lerped.Y, lerped.Z - 0.4)
	end
	local v5 = (3.5 - value) * 0.06
	if data.bigOnTop then v5 = (value - 4.5) * 0.07 end
	if data.realOrder then v5 = (value - 3.5) * 0.06 * data.sizeK end
	return Vector3.new(data.nut - data.scale * (1 - 2 ^ (-v3 / 12)), v5, data.stringZ - 0.4)
end

local function buildRig(_, instance, instance2)
	local humanoid = instance2:FindFirstChildOfClass("Humanoid")
	local handle = instance:FindFirstChild("Handle")
	local upperTorso = instance2:FindFirstChild("UpperTorso")
	local leftUpperArm = instance2:FindFirstChild("LeftUpperArm")
	local leftHand = instance2:FindFirstChild("LeftHand")
	local rightUpperArm = instance2:FindFirstChild("RightUpperArm")
	local rightHand = instance2:FindFirstChild("RightHand")
	if not (humanoid and handle and upperTorso and leftUpperArm and leftHand and rightUpperArm and rightHand) then
		return nil
	end

	local v3 = {
		tool = instance, char = instance2, handle = handle, objs = {},
		nut = instance:GetAttribute("VB_NutX") or 3.7,
		scale = instance:GetAttribute("VB_Scale") or 5,
		stringZ = instance:GetAttribute("VB_StringZ") or 0.225, dir = 1, last = 0,

		bigOnTop = instance:FindFirstChild("BStr1") ~= nil and instance:GetAttribute("VB_Instrument") == "bass",
		realOrder = instance:GetAttribute("VB_RealStringOrder") == true,
		sizeK = instance:GetAttribute("VB_SizeScale") or 1,
		skinId = instance:GetAttribute("VB_AcousticFinish") or instance:GetAttribute("VB_SkinId"),
		lanes = {},
	}
	local function att(parent, name, position) -- 4 equivalent calls inferred from this helper
		local attachment = Instance.new("Attachment")
		attachment.Name = name
		attachment.Position = position
		attachment.Parent = parent
		v3.objs[#v3.objs + 1] = attachment
		return attachment
	end
	for i = 1, 7 do
		local child = instance:FindFirstChild("VB_StringNut" .. i)
		local child2 = instance:FindFirstChild("VB_StringBridge" .. i)
		local weld = child and child:FindFirstChildOfClass("Weld")
		local weld2 = child2 and child2:FindFirstChildOfClass("Weld")
		if weld and weld2 then
			v3.lanes[i] = { nut = weld.C0.Position, bridge = weld2.C0.Position }
		end
	end
	v3.fretGoal = fretPoint(v3, 2, 3) -- inferred equivalent call

	v3.strumFrac = 0.95
	v3.strumLift = 0.15

	local rightShoulderRigAttachment = upperTorso:FindFirstChild("RightShoulderRigAttachment")
	local v4 = armLength(
			instance2,
			"Right",
			rightUpperArm,
			instance2:FindFirstChild("RightLowerArm") or rightUpperArm,
			rightHand
		)
		* 0.92
		* 0.95
	if rightShoulderRigAttachment then
		local v5
		local v6 = math.huge
		local v7
		local v8 = math.huge
		for i = 0, 8 do
			for j = 0, 4 do
				local v9 = i * 0.025 + 0.8
				local v10 = j * 0.06 + 0.15
				local magnitude = (handle.CFrame:PointToWorldSpace(Vector3.new(v3.nut - v3.scale * v9, v10, v3.stringZ + 0.08)) - rightShoulderRigAttachment.WorldPosition).Magnitude
				local v11 = math.abs(v9 - 0.95) * v3.scale + (v10 - 0.15)
				if magnitude <= v4 and v11 < v6 then
					v5 = { v9, v10 }
					v6 = v11
				end
				if magnitude < v8 then
					v7 = { v9, v10 }
					v8 = magnitude
				end
			end
		end
		local v9 = v5 or v7
		v3.strumFrac, v3.strumLift = v9[1], v9[2]
	end

	v3.strumGoal = Vector3.new(v3.nut - v3.scale * v3.strumFrac, v3.strumLift, v3.stringZ + 0.08)
	v3.fretPos, v3.strumPos = v3.fretGoal, v3.strumGoal
	v3.fretAtt = att(handle, "VB_FretHand", v3.fretPos) -- inferred equivalent call
	v3.strumAtt = att(handle, "VB_StrumHand", v3.strumPos) -- inferred equivalent call
	local poleL = att(upperTorso, "VB_PoleL", Vector3.new(-2.4, -1.6, 1)) -- inferred equivalent call
	local poleR = att(upperTorso, "VB_PoleR", Vector3.new(2.8, -1.4, 0.3)) -- inferred equivalent call
	v3.torso = upperTorso
	v3.poleL = poleL
	v3.poleR = poleR
	local leftShoulderRigAttachment = upperTorso:FindFirstChild("LeftShoulderRigAttachment")
	local rightShoulderRigAttachment2 = upperTorso:FindFirstChild("RightShoulderRigAttachment")
	v3.shL = leftShoulderRigAttachment
	v3.shR = rightShoulderRigAttachment2
	v3.reachL = armLength(
			instance2,
			"Left",
			leftUpperArm,
			instance2:FindFirstChild("LeftLowerArm") or leftUpperArm,
			leftHand
		)
		* 0.92
	v3.reachR = armLength(
			instance2,
			"Right",
			rightUpperArm,
			instance2:FindFirstChild("RightLowerArm") or rightUpperArm,
			rightHand
		)
		* 0.92
	freeArmLimits(v3, instance2)

	local function ik(chainRoot, endEffector, target, pole) -- 2 equivalent calls inferred from this helper
		local success, result = pcall(Instance.new, "IKControl")
		if not success then return end
		result.Type = Enum.IKControlType.Position
		result.ChainRoot = chainRoot
		result.EndEffector = endEffector
		result.Target = target
		result.Pole = pole
		result.SmoothTime = 0.03
		result.Weight = 1
		result.Parent = humanoid
		v3.objs[#v3.objs + 1] = result
	end
	ik(leftUpperArm, leftHand, v3.fretAtt, poleL) -- inferred equivalent call
	ik(rightUpperArm, rightHand, v3.strumAtt, poleR) -- inferred equivalent call
	return v3
end

function Hands.note(key, value, p, damped, value2, p2)
	local v3 = v2[key]
	local v4 = valuesByKey[key]
	if p2 then
		local tool = v3 and v3.tool or v4 and v4.tool
		local VB_BassStrings = tool and tool:GetAttribute("VB_BassStrings") or v3 and v3.obj.Count or 4
		local clamped = math.clamp(VB_BassStrings, 4, 6)
		value = VB_Shared.BASS.uiFromRow(clamped, p2) or value
	end
	local v5
	if v3 then
		local v6 = math.clamp(value - (v3.obj.RowShift or 0), 1, v3.obj.Count or 6)
		if v3.obj.RealOrder then v6 = (v3.obj.Count or 6) + 1 - v6 end
		if value2 then v6 = math.clamp(value2, 1, v3.obj.Count or 3) end
		v5 = v6
		v3.obj:Pluck(v6, if damped then 0.3 else 0.75 + 0.25 * math.random())
	end
	if not v4 then return end
	value = math.clamp(value, 1, v4.tool:GetAttribute("VB_GuitarStrings") == 7 and 7 or 6)
	if p > 0 then v4.fretGoal = fretPoint(v4, p, value, v5) end
	local now = os.clock()
	local v6 = now - v4.last
	local isBass = v4.tool:GetAttribute("VB_Instrument") == "bass"

	if v6 > 0.032 or not v4.stroke then
		v4.dir = -v4.dir
		v4.last = now
		v4.stroke = (isBass and 0.085 or value2 and 0.095 or 0.19) * math.clamp(v6 / 0.17, 0.56, 1)
		v4.strokeTime = if isBass then 0.19 else 0.245
	end
	v4.pluck = isBass
	v4.damped = damped
	local v7 = v4.lanes and v4.lanes[v5 or value]
	v4.lane = v7 and v7.nut:Lerp(v7.bridge, v4.strumFrac).Y or (3.5 - value) * 0.017
end

function placeArm(p, p2, position, p3, p4, p5, p6)
	local handle = p.handle
	local torso = p.torso
	if not (p3 and p3.Parent and torso and torso.Parent and handle.Parent) then
		p2.Position = position
		return
	end
	local worldPosition = p3.WorldPosition
	local v3 = handle.CFrame:PointToWorldSpace(position)
	local v4 = v3 - worldPosition
	local v5 = v4.Magnitude
	if p5 < v5 then
		v3 = worldPosition + v4 / v5 * p5
		v5 = p5
	end
	p2.Position = handle.CFrame:PointToObjectSpace(v3)
	if v5 < 0.05 then return end
	local v6 = (v3 - worldPosition) / v5
	local cframe = torso.CFrame
	local vector = -Vector3.new(0, 1, 0) + cframe.RightVector * (p6 * 0.8) - cframe.LookVector * 0.35
	vector -= v6 * vector:Dot(v6)
	if vector.Magnitude < 0.2 then
		vector = cframe.RightVector * p6 - v6 * (cframe.RightVector * p6):Dot(v6)
		if vector.Magnitude < 0.2 then return end
	end
	p4.Position = cframe:PointToObjectSpace(worldPosition + v6 * (v5 * 0.5) + vector.Unit * 2)
end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed >= 0.25 then
		elapsed = 0
		for _, player in ipairs(Players:GetPlayers()) do
			local v3, char = guitarOf(player)
			if v3 and player ~= Players.LocalPlayer and tooFar(player.UserId, char) then -- inferred equivalent call
				v3 = nil
			end
			local v4 = valuesByKey[player.UserId]
			if
				v4
				and (
					v3 ~= v4.tool
					or char ~= v4.char
					or not v4.handle:IsDescendantOf(workspace)
					or (v3:GetAttribute("VB_AcousticFinish") or v3:GetAttribute("VB_SkinId")) ~= v4.skinId
				)
			then
				destroyRig(player.UserId)
				v4 = nil
			end
			if v3 and not v4 then valuesByKey[player.UserId] = buildRig(player, v3, char) end
			syncStrings(player.UserId, v3)
		end
	end
	local now = os.clock()
	local v3 = 1 - math.exp(-dt * 28)
	local _ = 1 - math.exp(-dt * 18)
	for _, v4 in pairs(valuesByKey) do
		local clamped = math.clamp((now - v4.last) / (v4.strokeTime or 0.24), 0, 1)
		local v5 = math.sin(clamped * math.pi) * (1 - clamped) * 1.65
		local v6 = math.sin(math.pi * clamped * 2) * math.sin(math.pi * clamped)
		local v7 = (v4.stroke or 0) * (if v4.damped then 0.48 else 1)
		local x = v4.nut - v4.scale * v4.strumFrac - (v4.damped and (1 - clamped) * 0.07 or 0)
		local v8 = v4.strumLift + (v4.lane or 0) * (1 - clamped) + v4.dir * v7 * v5
		local v9 = v4.stringZ + 0.08 + (v4.pluck and 0.088 or 0.045) * v6
		v4.strumGoal = Vector3.new(x, v8, v9)
		local v10 = 1 - math.exp(-dt * 32)
		v4.fretPos = v4.fretPos:Lerp(v4.fretGoal, v3)
		v4.strumPos = v4.strumPos:Lerp(v4.strumGoal, v10)
		placeArm(v4, v4.fretAtt, v4.fretPos, v4.shL, v4.poleL, v4.reachL, -1)
		placeArm(v4, v4.strumAtt, v4.strumPos, v4.shR, v4.poleR, v4.reachR, 1)
	end
end)
Players.PlayerRemoving:Connect(function(player)
	destroyRig(player.UserId)
	dropStrings(player.UserId) -- inferred equivalent call
end)

function Hands.addBot(key, instance, instance2)
	valuesByKey[key] = valuesByKey[key] or buildRig(nil, instance, instance2)
	syncStrings(key, instance)
end
function Hands.removeBot(p)
	destroyRig(p)
	dropStrings(p) -- inferred equivalent call
end

return Hands