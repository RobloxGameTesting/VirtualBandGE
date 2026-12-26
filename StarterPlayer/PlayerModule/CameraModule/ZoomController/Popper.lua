local Players = game:GetService("Players")

local CommonUtils = require(script.Parent.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local cameraWrapper = CommonUtils.get("CameraWrapper")
local connectionUtil = CommonUtils.get("ConnectionUtil")

local userFlag = flagUtil.getUserFlag("UserCurrentCameraUpdate2")
local userFlag2 = flagUtil.getUserFlag("UserPlayerConnectionMemoryLeak")
local v

if userFlag then v = cameraWrapper.new() end
local v2

if not userFlag then v2 = game.Workspace.CurrentCamera end

if userFlag then
	v:Enable()
end

local min = math.min
local tan = math.tan
local rad = math.rad

local raycastParams = RaycastParams.new()
raycastParams.IgnoreWater = true
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local raycastParams2 = RaycastParams.new()
raycastParams2.IgnoreWater = true
raycastParams2.FilterType = Enum.RaycastFilterType.Include
local v3

if userFlag2 then v3 = connectionUtil.new() end

local function getTotalTransparency(trussPart) -- 1 equivalent call inferred from this helper
	return 1 - (1 - trussPart.Transparency) * (1 - trussPart.LocalTransparencyModifier)
end

local nearPlaneZ, v4, v5
if userFlag then
	local function updateProjection() -- 1 equivalent call inferred from this helper
		local camera = v:getCamera()
		local fieldOfView = rad(camera.FieldOfView)
		local viewportSize = camera.ViewportSize
		local v6 = viewportSize.X / viewportSize.Y

		v5 = tan(fieldOfView / 2) * 2
		v4 = v6 * v5
	end

	v:Connect("FieldOfView", updateProjection)
	v:Connect("ViewportSize", updateProjection)
	updateProjection() -- inferred equivalent call

	nearPlaneZ = v:getCamera().NearPlaneZ
	v:Connect("NearPlaneZ", function()
		nearPlaneZ = v:getCamera().NearPlaneZ
	end)
else
	local function updateProjection() -- 1 equivalent call inferred from this helper
		local fieldOfView = rad(v2.FieldOfView)
		local viewportSize = v2.ViewportSize
		local v6 = viewportSize.X / viewportSize.Y
		v5 = tan(fieldOfView / 2) * 2
		v4 = v6 * v5
	end

	v2:GetPropertyChangedSignal("FieldOfView"):Connect(updateProjection)
	v2:GetPropertyChangedSignal("ViewportSize"):Connect(updateProjection)
	updateProjection() -- inferred equivalent call

	nearPlaneZ = v2.NearPlaneZ
	v2:GetPropertyChangedSignal("NearPlaneZ"):Connect(function()
		nearPlaneZ = v2.NearPlaneZ
	end)
end

local filterDescendantsInstances = {}

local v6 = {}

local function refreshIgnoreList() -- 4 equivalent calls inferred from this helper
	local index = 1
	filterDescendantsInstances = {}
	for _, v7 in pairs(v6) do
		filterDescendantsInstances[index] = v7
		index += 1
	end
end

local function playerAdded(player)
	local function characterAdded(character) -- 1 equivalent call inferred from this helper
		v6[player] = character
		refreshIgnoreList() -- inferred equivalent call
	end
	local function characterRemoving()
		v6[player] = nil
		refreshIgnoreList() -- inferred equivalent call
	end

	if userFlag2 then
		v3:trackConnection(
			`{player.UserId}CharacterAdded`,
			player.CharacterAdded:Connect(characterAdded)
		)
		v3:trackConnection(
			`{player.UserId}CharacterRemoving`,
			player.CharacterRemoving:Connect(characterRemoving)
		)
	else
		player.CharacterAdded:Connect(characterAdded)
		player.CharacterRemoving:Connect(characterRemoving)
	end

	if player.Character then
		characterAdded(player.Character) -- inferred equivalent call
	end
end

local function playerRemoving(player)
	v6[player] = nil
	refreshIgnoreList() -- inferred equivalent call

	if userFlag2 then
		v3:disconnect(`{player.UserId}CharacterAdded`)
		v3:disconnect(`{player.UserId}CharacterRemoving`)
	end
end

Players.PlayerAdded:Connect(playerAdded)
Players.PlayerRemoving:Connect(playerRemoving)

for _, player in ipairs(Players:GetPlayers()) do
	playerAdded(player)
end

refreshIgnoreList() -- inferred equivalent call

local rootPart
local v7

if userFlag then
	v:Connect("CameraSubject", function()
		local cameraSubject = v:getCamera().CameraSubject
		if cameraSubject and cameraSubject:IsA("Humanoid") then
			v7 = cameraSubject.RootPart
		elseif cameraSubject and cameraSubject:IsA("BasePart") then
			v7 = cameraSubject
		else
			v7 = nil
		end
	end)
else
	v2:GetPropertyChangedSignal("CameraSubject"):Connect(function()
		local cameraSubject = v2.CameraSubject
		if cameraSubject:IsA("Humanoid") then
			v7 = cameraSubject.RootPart
		elseif cameraSubject:IsA("BasePart") then
			v7 = cameraSubject
		else
			v7 = nil
		end
	end)
end

local function canOcclude(trussPart): boolean -- 1 equivalent call inferred from this helper
	return getTotalTransparency(trussPart) < 0.25 -- inferred equivalent call
		and rootPart ~= (trussPart:GetRootPart() or trussPart)
		and not trussPart:IsA("TrussPart")
end

local v8 = {
	Vector2.new(0.4, 0),
	Vector2.new(-0.4, 0),
	Vector2.new(0, -0.4),
	Vector2.new(0, 0.4),
	Vector2.new(0, 0.2),
}

local function getCollisionPoint(position, direction) -- 2 equivalent calls inferred from this helper
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances

	local raycastResult = workspace:Raycast(position, direction, raycastParams)
	if raycastResult then
		return raycastResult.Position, true
	end

	return position + direction, false
end

local function queryPoint(p, p2, total, origin)
	debug.profilebegin("queryPoint")

	total += nearPlaneZ
	local v9 = p + p2 * total

	local v10 = math.huge
	local v11 = math.huge
	local v12 = p

	local count = 0

	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	repeat
		local raycastResult = workspace:Raycast(v12, v9 - v12, raycastParams)

		if not raycastResult then
			break
		end

		count += 1

		local instance = raycastResult.Instance
		local position = raycastResult.Position
		local magnitude = (position - p).Magnitude

		if count >= 64 then
			v11 = magnitude
		elseif canOcclude(instance) then -- inferred equivalent call
			raycastParams2.FilterDescendantsInstances = { instance }

			local raycastResult2 = workspace:Raycast(v9, position - v9, raycastParams2)
			if raycastResult2 then
				local v13 = if origin
					then workspace:Raycast(origin, v9 - origin, raycastParams2) or workspace:Raycast(
						v9,
						origin - v9,
						raycastParams2
					)
					else false

				if v13 then
					v11 = magnitude
				elseif total < v10 then
					v10 = magnitude
				end
			else
				v11 = magnitude
			end
		end

		raycastParams:AddToFilter(instance)
		v12 = position - p2 * 0.001
	until v11 < math.huge or not instance

	debug.profileend()
	return v10 - nearPlaneZ, v11 - nearPlaneZ
end

local function queryViewport(data, total)
	debug.profilebegin("queryViewport")

	local position = data.Position
	local rightVector = data.rightVector
	local upVector = data.upVector
	local v9 = -data.lookVector

	v2 = if userFlag then v:getCamera() else v2

	local viewportSize = v2.ViewportSize

	local v10 = math.huge
	local v11 = math.huge

	for i = 0, 1 do
		local v12 = rightVector * ((i - 0.5) * v4)

		for j = 0, 1 do
			local v13 = upVector * ((j - 0.5) * v5)

			local v14 = position + nearPlaneZ * (v12 + v13)
			local origin = v2:ViewportPointToRay(viewportSize.x * i, viewportSize.y * j).Origin

			local v15, v16 = queryPoint(v14, v9, total, origin)

			if v16 < v10 then
				v10 = v16
			end
			if v15 < v11 then
				v11 = v15
			end
		end
	end
	debug.profileend()

	return v11, v10
end

local function testPromotion(data, total, data2): boolean
	debug.profilebegin("testPromotion")

	local position = data.Position
	local rightVector = data.rightVector
	local upVector = data.upVector
	local v9 = -data.lookVector

	debug.profilebegin("extrapolate")

	local magnitude = (getCollisionPoint(position, data2.posVelocity * 1.25) - position).Magnitude -- inferred equivalent call

	local magnitude2 = data2.posVelocity.magnitude

	for i = 0, min(1.25, data2.rotVelocity.magnitude + magnitude / magnitude2), 0.0625 do
		local extrapolate = data2.extrapolate(i)

		if total <= queryPoint(extrapolate.Position, -extrapolate.lookVector, total) then
			return false
		end
	end

	debug.profileend()

	debug.profilebegin("testOffsets")

	for _, v10 in ipairs(v8) do
		local collisionPoint = getCollisionPoint(position, rightVector * v10.x + upVector * v10.y) -- inferred equivalent call
		if queryPoint(collisionPoint, (position + v9 * total - collisionPoint).Unit, total) == math.huge then
			return false
		end
	end

	debug.profileend()

	debug.profileend()
	return true
end

local function Popper(data, p, data2)
	debug.profilebegin("popper")

	rootPart = v7 and v7:GetRootPart() or v7

	local v9 = p
	local v10, v11 = queryViewport(data, p)
	if v11 < v9 then
		v9 = v11
	end
	if v10 < v9 and testPromotion(data, p, data2) then
		v9 = v10
	end

	rootPart = nil

	debug.profileend()
	return v9
end

return Popper