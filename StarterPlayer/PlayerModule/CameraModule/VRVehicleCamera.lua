local v = { 0, 30 }

local VRBaseCamera = require(script.Parent:WaitForChild("VRBaseCamera"))
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local mapClamp = CameraUtils.mapClamp

local VehicleCameraConfig = require(script.Parent:WaitForChild("VehicleCamera"):FindFirstChild("VehicleCameraConfig"))

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

local function yawVelocity(subjectRotVelocity: Vector3, subjectCFrame: CFrame): number -- 1 equivalent call inferred from this helper
	return math.abs(subjectCFrame.YVector:Dot(subjectRotVelocity))
end

local function computeCameraCFrame(cframe: CFrame, vector3: Vector3, p: number) -- 3 equivalent calls inferred from this helper
	local v2 = math.atan2(vector3.X, vector3.Z)
	return CFrame.new(cframe.Position + vector3 * p) * CFrame.Angles(0, v2, 0)
end

local function vrOccludeDisplace(cframe: CFrame, vector: Vector3, cameraToSubjectDistance: number, vehicleModel)
	local cameraCFrame = computeCameraCFrame(cframe, vector, cameraToSubjectDistance) -- inferred equivalent call
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return cameraCFrame
	end
	local position = cframe.Position
	local v2 = (cameraCFrame.Position - position) * Vector3.new(1, 0, 1)
	local magnitude = v2.Magnitude
	if magnitude < 0.5 then
		return cameraCFrame
	end
	local filterDescendantsInstances = { currentCamera }
	if vehicleModel then
		table.insert(filterDescendantsInstances, vehicleModel)
	end
	local character = LocalPlayer and LocalPlayer.Character
	if character then
		table.insert(filterDescendantsInstances, character)
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local unit = v2.Unit
	local raycastResult = workspace:Raycast(position, v2, raycastParams)
	if raycastResult and raycastResult.Normal:Dot(unit) < 0 then
		local v3 = (raycastResult.Position - position).Magnitude - 0.5
		if v3 < magnitude then
			local v4 = math.max(v3, 0.5)
			return CFrame.new(cframe.Position + unit * v4) * cameraCFrame.Rotation
		end
	end
	return cameraCFrame
end

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude

local function findObstructions(cframe: CFrame, cframe2: CFrame, p: number, vehicleModel)
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return 0, {}
	end
	local position = cframe2.Position
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local headScale = currentCamera.HeadScale
	local v2 = cframe * (CFrame.new(userCFrame.Position * headScale) * userCFrame.Rotation)
	local v3 = v2.Position - position
	local magnitude = v3.Magnitude

	if magnitude < 0.5 then
		return 0, {}
	end
	local filterDescendantsInstances = { currentCamera }
	if vehicleModel then
		table.insert(filterDescendantsInstances, vehicleModel)
	end
	local character = LocalPlayer and LocalPlayer.Character
	if character then
		table.insert(filterDescendantsInstances, character)
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = workspace:Raycast(position, v3, raycastParams)
	if raycastResult then
		local magnitude2 = (raycastResult.Position - position).Magnitude
		if magnitude2 < magnitude then
			local lookVector = v2.LookVector
			local v4 = -v3.Unit:Dot(lookVector)
			local clamped = math.clamp((1 - v4) / 0.1339745962155613, 0, 1)
			local v5 = 1 - magnitude2 / p
			local v6 = math.max(clamped, v5, 0.15)

			local position2 = raycastResult.Position
			local position3 = v2.Position
			local midpoint = (position2 + position3) / 2
			local vector3 = Vector3.new(2, 2, (position3 - position2).Magnitude)
			local cframe3 = CFrame.lookAt(midpoint, position3)
			overlapParams.FilterDescendantsInstances = filterDescendantsInstances
			local partBoundsInBox = workspace:GetPartBoundsInBox(cframe3, vector3, overlapParams)

			return v6, partBoundsInBox
		end
	end
	return 0, {}
end

local v2 = 1 / 60
local VRVehicleCamera = setmetatable({}, VRBaseCamera)
VRVehicleCamera.__index = VRVehicleCamera

function VRVehicleCamera.new()
	local self = setmetatable(VRBaseCamera.new(), VRVehicleCamera)
	self.skipOcclusion = true
	self:Reset()

	if self.thirdPersonOptionChanged then
		self.thirdPersonOptionChanged:Disconnect()
		self.thirdPersonOptionChanged = nil
	end

	RunService.Stepped:Connect(function(_: number, dt: number)
		v2 = dt
	end)

	return self
end

function VRVehicleCamera:Reset()
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	assert(currentCamera, "VRVehicleCamera initialization error")
	assert(cameraSubject)
	assert(cameraSubject:IsA("VehicleSeat"))

	self.lastOrbitalDir = nil
	self.wasInFirstPerson = nil

	local connectedParts = cameraSubject:GetConnectedParts(true)
	table.insert(connectedParts, cameraSubject)
	local looseBoundingSphere, assemblyRadius = CameraUtils.getLooseBoundingSphere(connectedParts)
	local cameraSubjectModel = cameraSubject:FindFirstAncestorOfClass("Model") or cameraSubject.Parent
	self.vehicleModel = cameraSubjectModel

	assemblyRadius = math.max(assemblyRadius, 5)

	self.assemblyRadius = assemblyRadius
	self.assemblyOffset = cameraSubject.CFrame:Inverse() * looseBoundingSphere

	self.gamepadZoomLevels = {}
	for _, v3 in v do
		table.insert(self.gamepadZoomLevels, v3 * self.headScale * self.assemblyRadius / 10)
	end
	self.lastCameraFocus = nil
	if not self:IsInFirstPerson() then
		self:SetCameraToSubjectDistance(self.gamepadZoomLevels[#self.gamepadZoomLevels])
	end

	self.needsReset = false
end

function VRVehicleCamera:_getThirdPersonLocalOffset()
	return self.assemblyOffset + Vector3.new(0, self.assemblyRadius * VehicleCameraConfig.verticalCenterOffset, 0)
end

function VRVehicleCamera:_getFirstPersonLocalOffset(cframe: CFrame)
	local character = LocalPlayer.Character

	if character and character.Parent then
		local head = character:FindFirstChild("Head")

		if head and head:IsA("BasePart") then
			return cframe:Inverse() * head.Position
		end
	end

	return self:_getThirdPersonLocalOffset()
end

function VRVehicleCamera:_vrOccludeVignette(cframe: CFrame, vector3: Vector3, p: number)
	local cameraCFrame = computeCameraCFrame(cframe, vector3, p) -- inferred equivalent call
	local obstructions, lastOccludedParts = findObstructions(cameraCFrame, cframe, p, self.vehicleModel)
	local vrFade = Lighting:FindFirstChild("VRFade")
	if not vrFade then
		vrFade = Instance.new("ColorCorrectionEffect")
		vrFade.Name = "VRFade"
		vrFade.Parent = Lighting
	end
	vrFade.Brightness = -obstructions

	if self.lastOccludedParts then
		for _, lastOccludedPart in self.lastOccludedParts do
			lastOccludedPart.LocalTransparencyModifier = 0
		end
	end
	if #lastOccludedParts > 0 then
		for _, v3 in lastOccludedParts do
			v3.LocalTransparencyModifier = 1
		end
		self:StartVREdgeBlur(LocalPlayer, true)
	end
	self.lastOccludedParts = lastOccludedParts

	return cameraCFrame
end

function VRVehicleCamera:Update()
	local v3 = v2
	v2 = 0

	self:UpdateFadeFromBlack(v3)
	self:UpdateEdgeBlur(LocalPlayer, v3)

	local v4, v5 = self:_updateStepRotation(v3)

	return v4, v5
end

function VRVehicleCamera:_updateStepRotation(p: number)
	local subjectCFrame = self:GetSubjectCFrame()
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()

	local v3 = mapClamp(cameraToSubjectDistance, 0.5, self.assemblyRadius, 1, 0)

	local thirdPersonLocalOffset = self:_getThirdPersonLocalOffset()
	local firstPersonLocalOffset = self:_getFirstPersonLocalOffset(subjectCFrame)
	local lerped = thirdPersonLocalOffset:Lerp(firstPersonLocalOffset, v3)
	local v4 = subjectCFrame * lerped

	local cframe = CFrame.new(v4 + Vector3.new(0, self:GetCameraHeight(), 0))

	if self.needsReset or self.recentered then
		self.lastOrbitalDir = nil
		self.needsReset = false
		self.recentered = false
	end

	local vector = self.lastOrbitalDir
	if not vector then
		vector = (subjectCFrame.LookVector * Vector3.new(-1, 0, -1)).Unit
		self:StartFadeFromBlack()
	end

	local v5 = self:GetSubjectVelocity() * Vector3.new(1, 0, 1)
	local v6 = v5.Magnitude > 2

	if v6 then
		CameraInput.getRotation(p)
	else
		local rotation = self:getRotation(p)
		if math.abs(rotation) > 0 then
			local cframe2 = CFrame.Angles(0, -rotation, 0) * CFrame.new(vector)
			vector = cframe2.Position.Unit
			self.lastRotateTime = os.clock()
		end
	end

	local v7
	if self:IsInFirstPerson() then
		if not self.wasInFirstPerson or v6 then
			vector = (subjectCFrame.LookVector * Vector3.new(-1, 0, -1)).Unit
			self.wasInFirstPerson = true
		end
		local lastVehicleYaw = math.atan2(-subjectCFrame.LookVector.X, -subjectCFrame.LookVector.Z)
		if self.lastVehicleYaw then
			local v8 = (lastVehicleYaw - self.lastVehicleYaw + math.pi) % (2 * math.pi) - math.pi
			if math.abs(v8) > 0.001 then
				local cframe2 = CFrame.Angles(0, v8, 0) * CFrame.new(vector)
				vector = cframe2.Position.Unit
			end
		end
		self.lastVehicleYaw = lastVehicleYaw
		v7 = computeCameraCFrame(cframe, vector, cameraToSubjectDistance) -- inferred equivalent call
	else
		self.wasInFirstPerson = false
		self.lastVehicleYaw = nil

		local v8 = self.lastRotateTime and os.clock() - self.lastRotateTime < VehicleCameraConfig.autocorrectDelay
		if v6 and not v8 then
			local unit = (subjectCFrame.LookVector * Vector3.new(-1, 0, -1)).Unit
			local angle = math.acos(math.clamp(vector:Dot(unit), -1, 1))
			local v9 = yawVelocity(self:GetSubjectRotVelocity(), subjectCFrame) -- inferred equivalent call

			local v10 = math.min(0.01 + angle / math.pi * 0.05 + v9 * 0.02, 0.15)
			vector = vector:Lerp(unit, v10)
		end

		v7 = vrOccludeDisplace(cframe, vector, cameraToSubjectDistance, self.vehicleModel)
	end

	self.lastOrbitalDir = vector

	return v7, v7 * CFrame.new(0, 0, -cameraToSubjectDistance)
end

return VRVehicleCamera