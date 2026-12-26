local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local userFlag = flagUtil.getUserFlag("UserFixOrbitalCameraAzimuth")

local CameraInput = require(script.Parent:WaitForChild("CameraInput"))

local Players = game:GetService("Players")

local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local OrbitalCamera = setmetatable({}, BaseCamera)
OrbitalCamera.__index = OrbitalCamera

function OrbitalCamera.new()
	local self = setmetatable(BaseCamera.new(), OrbitalCamera)

	self.lastUpdate = tick()

	self.changedSignalConnections = {}
	self.refAzimuthRad = nil
	self.curAzimuthRad = nil
	self.minAzimuthAbsoluteRad = nil
	self.maxAzimuthAbsoluteRad = nil
	self.useAzimuthLimits = nil
	self.curElevationRad = nil
	self.minElevationRad = nil
	self.maxElevationRad = nil
	self.curDistance = nil
	self.minDistance = nil
	self.maxDistance = nil

	self.gamepadDollySpeedMultiplier = 1

	self.lastUserPanCamera = tick()

	self.externalProperties = {}
	self.externalProperties.InitialDistance = 25
	self.externalProperties.MinDistance = 10
	self.externalProperties.MaxDistance = 100
	self.externalProperties.InitialElevation = 35
	self.externalProperties.MinElevation = 35
	self.externalProperties.MaxElevation = 35
	self.externalProperties.ReferenceAzimuth = -45
	self.externalProperties.CWAzimuthTravel = 90
	self.externalProperties.CCWAzimuthTravel = 90
	self.externalProperties.UseAzimuthLimits = false
	self:LoadNumberValueParameters()

	return self
end

function OrbitalCamera:LoadOrCreateNumberValueParameter(name: string, className, callback)
	local v = script:FindFirstChild(name)

	if v and v:IsA(className) then
		self.externalProperties[name] = v.Value
	elseif self.externalProperties[name] ~= nil then
		v = Instance.new(className)
		v.Name = name
		v.Parent = script
		v.Value = self.externalProperties[name]
	else
		return
	end

	if callback then
		if self.changedSignalConnections[name] then
			self.changedSignalConnections[name]:Disconnect()
		end
		self.changedSignalConnections[name] = v.Changed:Connect(function(p)
			self.externalProperties[name] = p
			callback(self)
		end)
	end
end

function OrbitalCamera:SetAndBoundsCheckAzimuthValues()
	local referenceAzimuth = math.rad(self.externalProperties.ReferenceAzimuth)
	self.minAzimuthAbsoluteRad = referenceAzimuth - math.abs(math.rad(self.externalProperties.CWAzimuthTravel))
	local referenceAzimuth2 = math.rad(self.externalProperties.ReferenceAzimuth)
	self.maxAzimuthAbsoluteRad = referenceAzimuth2 + math.abs(math.rad(self.externalProperties.CCWAzimuthTravel))
	self.useAzimuthLimits = self.externalProperties.UseAzimuthLimits
	if self.useAzimuthLimits then
		self.curAzimuthRad = math.max(self.curAzimuthRad, self.minAzimuthAbsoluteRad)
		self.curAzimuthRad = math.min(self.curAzimuthRad, self.maxAzimuthAbsoluteRad)
	end
end

function OrbitalCamera:SetAndBoundsCheckElevationValues()
	local v = math.max(self.externalProperties.MinElevation, -80)
	local v2 = math.min(self.externalProperties.MaxElevation, 80)

	self.minElevationRad = math.rad(math.min(v, v2))
	self.maxElevationRad = math.rad(math.max(v, v2))
	self.curElevationRad = math.max(self.curElevationRad, self.minElevationRad)
	self.curElevationRad = math.min(self.curElevationRad, self.maxElevationRad)
end

function OrbitalCamera:SetAndBoundsCheckDistanceValues()
	self.minDistance = self.externalProperties.MinDistance
	self.maxDistance = self.externalProperties.MaxDistance
	self.curDistance = math.max(self.curDistance, self.minDistance)
	self.curDistance = math.min(self.curDistance, self.maxDistance)
end

function OrbitalCamera:LoadNumberValueParameters()
	self:LoadOrCreateNumberValueParameter("InitialElevation", "NumberValue", nil)
	self:LoadOrCreateNumberValueParameter("InitialDistance", "NumberValue", nil)

	self:LoadOrCreateNumberValueParameter(
		"ReferenceAzimuth",
		"NumberValue",
		if userFlag then self.SetAndBoundsCheckAzimuthValues else self.SetAndBoundsCheckAzimuthValue
	)
	self:LoadOrCreateNumberValueParameter("CWAzimuthTravel", "NumberValue", self.SetAndBoundsCheckAzimuthValues)
	self:LoadOrCreateNumberValueParameter("CCWAzimuthTravel", "NumberValue", self.SetAndBoundsCheckAzimuthValues)
	self:LoadOrCreateNumberValueParameter("MinElevation", "NumberValue", self.SetAndBoundsCheckElevationValues)
	self:LoadOrCreateNumberValueParameter("MaxElevation", "NumberValue", self.SetAndBoundsCheckElevationValues)
	self:LoadOrCreateNumberValueParameter("MinDistance", "NumberValue", self.SetAndBoundsCheckDistanceValues)
	self:LoadOrCreateNumberValueParameter("MaxDistance", "NumberValue", self.SetAndBoundsCheckDistanceValues)
	self:LoadOrCreateNumberValueParameter("UseAzimuthLimits", "BoolValue", self.SetAndBoundsCheckAzimuthValues)

	self.curAzimuthRad = math.rad(self.externalProperties.ReferenceAzimuth)
	self.curElevationRad = math.rad(self.externalProperties.InitialElevation)
	self.curDistance = self.externalProperties.InitialDistance

	self:SetAndBoundsCheckAzimuthValues()
	self:SetAndBoundsCheckElevationValues()
	self:SetAndBoundsCheckDistanceValues()
end

function OrbitalCamera:GetModuleName(): string
	return "OrbitalCamera"
end

function OrbitalCamera:GetCameraToSubjectDistance()
	return self.curDistance
end

function OrbitalCamera:SetCameraToSubjectDistance(value)
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		self.currentSubjectDistance = math.clamp(value, self.minDistance, self.maxDistance)

		self.currentSubjectDistance = math.max(self.currentSubjectDistance, self.FIRST_PERSON_DISTANCE_THRESHOLD)
	end
	self.inFirstPerson = false
	self:UpdateMouseBehavior()
	return self.currentSubjectDistance
end

function OrbitalCamera.CalculateNewLookVector(object, vector3: Vector3, vector2: Vector2)
	local y2 = vector3 or object:GetCameraLookVector()
	local v = math.asin(y2.Y)
	local y = math.clamp(
		vector2.Y,
		v - math.rad(80),
		v - math.rad(-80)
	)

	local vector2_2 = Vector2.new(vector2.X, y)
	local cframe = CFrame.new(Vector3.new(0, 0, 0), y2)
	local lookVector = (CFrame.Angles(0, -vector2_2.X, 0) * cframe * CFrame.Angles(
		-vector2_2.Y,
		0,
		0
	)).LookVector
	return lookVector
end

function OrbitalCamera:Update(p: number)
	local now = tick()
	local v = now - self.lastUpdate
	local v2 = CameraInput.getRotation(p) ~= Vector2.new()
	local currentCamera = workspace.CurrentCamera
	local cframe = currentCamera.CFrame
	local lastCameraFocus = currentCamera.Focus
	local localPlayer = Players.LocalPlayer
	local cameraSubject = currentCamera and currentCamera.CameraSubject
	local isVehicleSeat = cameraSubject and cameraSubject:IsA("VehicleSeat")
	local isSkateboardPlatform = cameraSubject and cameraSubject:IsA("SkateboardPlatform")

	if self.lastUpdate == nil or v > 1 then
		self.lastCameraTransform = nil
	end

	if v2 then
		self.lastUserPanCamera = tick()
	end

	local subjectPosition = self:GetSubjectPosition()

	if subjectPosition and localPlayer and currentCamera then
		if self.gamepadDollySpeedMultiplier ~= 1 then
			self:SetCameraToSubjectDistance(self.currentSubjectDistance * self.gamepadDollySpeedMultiplier)
		end

		lastCameraFocus = CFrame.new(subjectPosition)

		local rotation = CameraInput.getRotation(p)

		self.curAzimuthRad -= rotation.X

		if self.useAzimuthLimits then
			self.curAzimuthRad = math.clamp(self.curAzimuthRad, self.minAzimuthAbsoluteRad, self.maxAzimuthAbsoluteRad)
		else
			self.curAzimuthRad = self.curAzimuthRad ~= 0
				and math.sign(self.curAzimuthRad) * (math.abs(self.curAzimuthRad) % (2 * math.pi))
				or 0
		end

		self.curElevationRad = math.clamp(self.curElevationRad + rotation.Y, self.minElevationRad, self.maxElevationRad)

		local currentSubjectDistance = self.currentSubjectDistance
		local v3 = currentSubjectDistance
			* (CFrame.fromEulerAnglesYXZ(-self.curElevationRad, self.curAzimuthRad, 0) * Vector3.new(0, 0, 1))
		local v4 = subjectPosition + v3

		cframe = CFrame.new(v4, subjectPosition)

		self.lastCameraTransform = cframe
		self.lastCameraFocus = lastCameraFocus
		if (isVehicleSeat or isSkateboardPlatform) and cameraSubject:IsA("BasePart") then
			self.lastSubjectCFrame = cameraSubject.CFrame
		else
			self.lastSubjectCFrame = nil
		end
	end

	self.lastUpdate = now
	return cframe, lastCameraFocus
end

return OrbitalCamera