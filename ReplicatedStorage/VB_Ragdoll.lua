local VBRagdoll = {}

local object = setmetatable({}, { __mode = "k" })
local v = {
	Neck = { 40, 30 }, Waist = { 30, 20 }, Root = { 0, 0 },
	LeftShoulder = { 100, 60 }, RightShoulder = { 100, 60 },
	LeftElbow = { 85, 5 }, RightElbow = { 85, 5 },
	LeftWrist = { 40, 20 }, RightWrist = { 40, 20 },
	LeftHip = { 80, 30 }, RightHip = { 80, 30 },
	LeftKnee = { 85, 5 }, RightKnee = { 85, 5 },
	LeftAnkle = { 30, 10 }, RightAnkle = { 30, 10 },
}
local v2 = { 70, 40 }

function VBRagdoll.isRagdolled(key): boolean
	return object[key] ~= nil
end

function VBRagdoll.start(instance, options): boolean
	options = options or {}
	if not (instance and instance.Parent) or object[instance] then return false end
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not humanoidRootPart then return false end

	local v3 = {
		made = {}, motors = {}, collide = {}, hum = humanoid, hrp = humanoidRootPart, player = options.player,
		autoRotate = humanoid.AutoRotate, platformStand = humanoid.PlatformStand,
	}
	object[instance] = v3

	for _, motor6D in ipairs(instance:GetDescendants()) do
		if
			motor6D:IsA("Motor6D")
			and motor6D.Part0
			and motor6D.Part1
			and motor6D.Name ~= "RootJoint"
			and motor6D.Name ~= "Root"
			and motor6D.Enabled
		then
			local v4 = v[motor6D.Name] or v2
			local VB_RagA0 = Instance.new("Attachment")
			local VB_RagA1 = Instance.new("Attachment")
			VB_RagA0.Name = "VB_RagA0"
			VB_RagA1.Name = "VB_RagA1"
			VB_RagA0.CFrame, VB_RagA1.CFrame = motor6D.C0, motor6D.C1
			VB_RagA0.Parent, VB_RagA1.Parent = motor6D.Part0, motor6D.Part1
			local VB_RagJoint = Instance.new("BallSocketConstraint")
			VB_RagJoint.Name = "VB_RagJoint"
			VB_RagJoint.Attachment0 = VB_RagA0
			VB_RagJoint.Attachment1 = VB_RagA1
			local upperAngle = v4[1]
			VB_RagJoint.LimitsEnabled = true
			VB_RagJoint.UpperAngle = upperAngle
			local twistLowerAngle = -v4[2]
			local twistUpperAngle = v4[2]
			VB_RagJoint.TwistLimitsEnabled = true
			VB_RagJoint.TwistLowerAngle = twistLowerAngle
			VB_RagJoint.TwistUpperAngle = twistUpperAngle
			VB_RagJoint.Parent = motor6D.Part0
			local VB_RagNoHit = Instance.new("NoCollisionConstraint")
			VB_RagNoHit.Name = "VB_RagNoHit"
			VB_RagNoHit.Part0, VB_RagNoHit.Part1 = motor6D.Part0, motor6D.Part1
			VB_RagNoHit.Parent = motor6D.Part0
			motor6D.Enabled = false
			v3.motors[#v3.motors + 1] = motor6D
			v3.made[#v3.made + 1] = VB_RagA0
			v3.made[#v3.made + 1] = VB_RagA1
			v3.made[#v3.made + 1] = VB_RagJoint
			v3.made[#v3.made + 1] = VB_RagNoHit
		end
	end

	for _, part in ipairs(instance:GetChildren()) do
		if not (part:IsA("BasePart") and part ~= humanoidRootPart) then
			continue
		end
		v3.collide[part] = part.CanCollide
		part.CanCollide = true
	end

	humanoid.AutoRotate = false
	humanoid.PlatformStand = true
	pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.PlatformStanding) end)
	if options.player then pcall(function() humanoidRootPart:SetNetworkOwner(nil) end) end

	v3.diedConn = humanoid.Died:Connect(function() VBRagdoll.forget(instance) end)
	v3.gone = instance.AncestryChanged:Connect(function(_, parent)
		if not parent then VBRagdoll.forget(instance) end
	end)
	return true
end

function VBRagdoll.forget(instance)
	local v3 = object[instance]
	if not v3 then return end
	object[instance] = nil
	if v3.diedConn then v3.diedConn:Disconnect() end
	if v3.gone then v3.gone:Disconnect() end
	for _, v4 in ipairs(v3.made) do
		if v4.Parent then v4:Destroy() end
	end
end

function VBRagdoll.stop(instance): boolean
	local v3 = object[instance]
	if not v3 then return false end
	object[instance] = nil
	if v3.diedConn then v3.diedConn:Disconnect() end
	if v3.gone then v3.gone:Disconnect() end
	local hum = v3.hum
	local hrp = v3.hrp
	for _, v4 in ipairs(v3.made) do
		if v4.Parent then v4:Destroy() end
	end
	if not (instance.Parent and hum.Parent and hrp.Parent) or hum.Health <= 0 then return true end

	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") then
			part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	end

	local position = hrp.Position
	local lookVector = hrp.CFrame.LookVector
	local v4 = Vector3.new(lookVector.X, 0, lookVector.Z)
	if v4.Magnitude < 0.1 then
		v4 = -hrp.CFrame.UpVector
		v4 = Vector3.new(v4.X, 0, v4.Z)
	end
	if v4.Magnitude < 0.1 then v4 = Vector3.new(0, 0, -1) end
	v4 = v4.Unit
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { instance }
	local raycastResult = workspace:Raycast(position + Vector3.new(0, 2, 0), Vector3.new(0, -12, 0), raycastParams)
	local v5 = hum.RigType == Enum.HumanoidRigType.R15 and hum.HipHeight + hrp.Size.Y / 2 or 3
	local v6 = raycastResult and raycastResult.Position.Y + v5 + 0.1 or position.Y + 2
	instance:PivotTo(CFrame.lookAt(
		Vector3.new(position.X, v6, position.Z),
		Vector3.new(position.X, v6, position.Z) + v4
	))

	for _, motor in ipairs(v3.motors) do
		if motor.Parent then motor.Enabled = true end
	end
	for k, canCollide in pairs(v3.collide) do
		if k.Parent then k.CanCollide = canCollide end
	end
	hum.AutoRotate = v3.autoRotate
	hum.PlatformStand = v3.platformStand
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
	if v3.player and v3.player.Parent then
		pcall(function() hrp:SetNetworkOwner(v3.player) end)
	end
	return true
end

return VBRagdoll