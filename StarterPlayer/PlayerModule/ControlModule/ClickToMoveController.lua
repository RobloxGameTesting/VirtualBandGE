local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserExcludeNonCollidableForPathfinding")
end)

local v = success and result

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserClickToMoveSupportAgentCanClimb2")
end)
local v2 = success2 and result2

local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")

local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")

local userFlag = flagUtil.getUserFlag("UserPSIASClickToMoveRelaxTeleport")
local userFlag2 = flagUtil.getUserFlag("UserPlayerScriptsRefactor2")
local userFlag3 = flagUtil.getUserFlag("UserDoubleJumpButtonFix")

local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local CharacterContext = InputContexts:WaitForChild("CharacterContext")
local ClickToMoveAction = CharacterContext:WaitForChild("ClickToMoveAction")
local ClickToMovePositionAction = CharacterContext:WaitForChild("ClickToMovePositionAction")

local showPath = true
local failureAnimationEnabled = true
local useDirectPath = false

local v3 = 1
local unreachableWaypointTimeout = 8

local LocalPlayer = Players.LocalPlayer

local ClickToMoveDisplay = require(script.Parent:WaitForChild("ClickToMoveDisplay"))

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

local v4 = {}
local function findPlayerHumanoid(localPlayer) -- 3 equivalent calls inferred from this helper
	local character = localPlayer and localPlayer.Character
	if character then
		local v5 = v4[localPlayer]
		if v5 and v5.Parent == character then
			return v5
		end
		v4[localPlayer] = nil
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			v4[localPlayer] = humanoid
		end
		return humanoid
	end
end

local ignoreList
local lastValue

local connection
local connection2

local function GetCharacter() -- 4 equivalent calls inferred from this helper
	return LocalPlayer and LocalPlayer.Character
end

local function UpdateIgnoreTag(tag)
	if tag == lastValue then
		return
	end
	if connection then
		connection:Disconnect()
		connection = nil
	end
	if connection2 then
		connection2:Disconnect()
		connection2 = nil
	end
	lastValue = tag
	ignoreList = { GetCharacter() } -- inferred equivalent call
	if lastValue ~= nil then
		local tagged = CollectionService:GetTagged(lastValue)
		for _, instance in ipairs(tagged) do
			table.insert(ignoreList, instance)
		end
		connection = CollectionService:GetInstanceAddedSignal(lastValue)
			:Connect(function(instance)
				table.insert(ignoreList, instance)
			end)
		connection2 = CollectionService:GetInstanceRemovedSignal(lastValue)
			:Connect(function(instance)
				for i = 1, #ignoreList do
					if ignoreList[i] == instance then
						ignoreList[i] = ignoreList[#ignoreList]
						table.remove(ignoreList)
						break
					end
				end
			end)
	end
end

local function getIgnoreList() -- 2 equivalent calls inferred from this helper
	if ignoreList then
		return ignoreList
	end
	ignoreList = {}
	assert(ignoreList, "")
	table.insert(ignoreList, GetCharacter()) -- inferred equivalent call
	return ignoreList
end

local function minV(vector3: Vector3, vector3_2: Vector3): Vector3 -- 1 equivalent call inferred from this helper
	return Vector3.new(
		math.min(vector3.X, vector3_2.X),
		math.min(vector3.Y, vector3_2.Y),
		math.min(vector3.Z, vector3_2.Z)
	)
end
local function maxV(data, data2): Vector3 -- 1 equivalent call inferred from this helper
	return Vector3.new(math.max(data.X, data2.X), math.max(data.Y, data2.Y), math.max(data.Z, data2.Z))
end
local function getCollidableExtentsSize(instance)
	if instance == nil or instance.PrimaryPart == nil then
		return
	end
	assert(instance, "")
	assert(instance.PrimaryPart, "")
	local inverse = instance.PrimaryPart.CFrame:Inverse()
	local v5 = Vector3.new(1e999, 1e999, 1e999)
	local v6 = Vector3.new(-1e999, -1e999, -1e999)
	for _, part in pairs(instance:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			local v7 = inverse * part.CFrame
			local vector3 = Vector3.new(part.Size.X / 2, part.Size.Y / 2, part.Size.Z / 2)
			local v8 = {
				Vector3.new(vector3.X, vector3.Y, vector3.Z),
				Vector3.new(vector3.X, vector3.Y, -vector3.Z),
				Vector3.new(vector3.X, -vector3.Y, vector3.Z),
				Vector3.new(vector3.X, -vector3.Y, -vector3.Z),
				Vector3.new(-vector3.X, vector3.Y, vector3.Z),
				Vector3.new(-vector3.X, vector3.Y, -vector3.Z),
				Vector3.new(-vector3.X, -vector3.Y, vector3.Z),
				Vector3.new(-vector3.X, -vector3.Y, -vector3.Z),
			}
			for _, v9 in ipairs(v8) do
				local v10 = v7 * v9
				v5 = minV(v5, v10) -- inferred equivalent call
				v6 = maxV(v6, v10) -- inferred equivalent call
			end
		end
	end
	local v7 = v6 - v5
	if v7.X < 0 or v7.Y < 0 or v7.Z < 0 then
		return nil
	end
	return v7
end

local function Pather(p, targetSurfaceNormal, flag: boolean?)
	local class = {}

	local directPath
	local directPath2
	if flag ~= nil then
		directPath = flag
		directPath2 = flag
	else
		directPath = useDirectPath
		directPath2 = true
	end

	class.Cancelled = false
	class.Started = false

	class.Finished = Instance.new("BindableEvent")
	class.PathFailed = Instance.new("BindableEvent")

	class.PathComputing = false
	class.PathComputed = false

	class.OriginalTargetPoint = p
	class.TargetPoint = p
	class.TargetSurfaceNormal = targetSurfaceNormal

	class.DiedConn = nil
	class.SeatedConn = nil
	class.BlockedConn = nil
	class.TeleportedConn = nil

	class.CurrentPoint = 0

	class.HumanoidOffsetFromPath = Vector3.new(0, 0, 0)

	class.CurrentWaypointPosition = nil
	class.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
	class.CurrentWaypointPlaneDistance = 0
	class.CurrentWaypointNeedsJump = false

	class.CurrentHumanoidPosition = Vector3.new(0, 0, 0)
	class.CurrentHumanoidVelocity = 0

	class.NextActionMoveDirection = Vector3.new(0, 0, 0)
	class.NextActionJump = false

	class.Timeout = 0
	class.Humanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
	class.OriginPoint = nil
	class.AgentCanFollowPath = false
	class.DirectPath = false
	class.DirectPathRiseFirst = false

	class.stopTraverseFunc = nil
	class.setPointFunc = nil
	class.pointList = nil

	local rootPart = class.Humanoid and class.Humanoid.RootPart
	if rootPart then
		class.OriginPoint = rootPart.CFrame.Position

		local agentRadius = 2
		local agentHeight = 5
		local agentCanJump = true

		local seatPart = class.Humanoid.SeatPart
		if seatPart and seatPart:IsA("VehicleSeat") then
			local model = seatPart:FindFirstAncestorOfClass("Model")
			if model then
				local primaryPart = model.PrimaryPart
				model.PrimaryPart = seatPart

				if directPath2 then
					local extentsSize = model:GetExtentsSize()
					agentRadius = v3 * 0.5 * math.sqrt(extentsSize.X * extentsSize.X + extentsSize.Z * extentsSize.Z)
					agentHeight = v3 * extentsSize.Y
					agentCanJump = false
					class.AgentCanFollowPath = true
					class.DirectPath = directPath2
				end

				model.PrimaryPart = primaryPart
			end
		else
			local v5
			if v then
				local character = GetCharacter() -- inferred equivalent call
				if character ~= nil then
					v5 = getCollidableExtentsSize(character)
				end
			end
			if v5 == nil then
				v5 = GetCharacter():GetExtentsSize() -- inferred equivalent call
			end
			assert(v5, "")
			agentRadius = v3 * 0.5 * math.sqrt(v5.X * v5.X + v5.Z * v5.Z)
			agentHeight = v3 * v5.Y
			agentCanJump = class.Humanoid.JumpPower > 0
			class.AgentCanFollowPath = true
			class.DirectPath = directPath
			class.DirectPathRiseFirst = class.Humanoid.Sit
		end

		if v2 then
			class.pathResult = PathfindingService:CreatePath({
				AgentRadius = agentRadius,
				AgentHeight = agentHeight,
				AgentCanJump = agentCanJump,
				AgentCanClimb = true,
			})
		else
			class.pathResult = PathfindingService:CreatePath({
				AgentRadius = agentRadius,
				AgentHeight = agentHeight,
				AgentCanJump = agentCanJump,
			})
		end
	end

	function class:Cleanup()
		if class.stopTraverseFunc then
			class.stopTraverseFunc()
			class.stopTraverseFunc = nil
		end

		if class.BlockedConn then
			class.BlockedConn:Disconnect()
			class.BlockedConn = nil
		end

		if class.DiedConn then
			class.DiedConn:Disconnect()
			class.DiedConn = nil
		end

		if class.SeatedConn then
			class.SeatedConn:Disconnect()
			class.SeatedConn = nil
		end

		if class.TeleportedConn then
			class.TeleportedConn:Disconnect()
			class.TeleportedConn = nil
		end

		class.Started = false
	end

	function class:Cancel()
		class.Cancelled = true
		class:Cleanup()
	end

	function class:IsActive()
		return class.AgentCanFollowPath and class.Started and not class.Cancelled
	end

	function class:OnPathInterrupted()
		class.Cancelled = true
		class:OnPointReached(false)
	end

	function class:ComputePath()
		if class.OriginPoint then
			if class.PathComputed or class.PathComputing then
				return
			end
			class.PathComputing = true
			if class.AgentCanFollowPath then
				if class.DirectPath then
					class.pointList = {
						PathWaypoint.new(class.OriginPoint, Enum.PathWaypointAction.Walk),
						PathWaypoint.new(
							class.TargetPoint,
							class.DirectPathRiseFirst and Enum.PathWaypointAction.Jump or Enum.PathWaypointAction.Walk
						),
					}
					class.PathComputed = true
				else
					class.pathResult:ComputeAsync(class.OriginPoint, class.TargetPoint)
					class.pointList = class.pathResult:GetWaypoints()
					class.BlockedConn = class.pathResult.Blocked:Connect(function(p2)
						class:OnPathBlocked(p2)
					end)
					class.PathComputed = class.pathResult.Status == Enum.PathStatus.Success
				end
			end
			class.PathComputing = false
		end
	end

	function class:IsValidPath()
		class:ComputePath()
		return class.PathComputed and class.AgentCanFollowPath
	end

	class.Recomputing = false
	function class:OnPathBlocked(p2)
		if not (class.CurrentPoint <= p2) or class.Recomputing then
			return
		end

		class.Recomputing = true

		if class.stopTraverseFunc then
			class.stopTraverseFunc()
			class.stopTraverseFunc = nil
		end

		class.OriginPoint = class.Humanoid.RootPart.CFrame.Position

		class.pathResult:ComputeAsync(class.OriginPoint, class.TargetPoint)
		class.pointList = class.pathResult:GetWaypoints()
		if #class.pointList > 0 then
			class.HumanoidOffsetFromPath = class.pointList[1].Position - class.OriginPoint
		end
		class.PathComputed = class.pathResult.Status == Enum.PathStatus.Success

		if showPath then
			class.stopTraverseFunc, class.setPointFunc = ClickToMoveDisplay.CreatePathDisplay(class.pointList)
		end
		if class.PathComputed then
			class.CurrentPoint = 1
			class:OnPointReached(true)
		else
			class.PathFailed:Fire()
			class:Cleanup()
		end

		class.Recomputing = false
	end

	function class:OnRenderStepped(p2: number)
		if class.Started and not class.Cancelled then
			class.Timeout += p2
			if class.Timeout > unreachableWaypointTimeout then
				class:OnPointReached(false)
				return
			end

			class.CurrentHumanoidPosition = class.Humanoid.RootPart.Position + class.HumanoidOffsetFromPath
			class.CurrentHumanoidVelocity = class.Humanoid.RootPart.Velocity

			while class.Started and class:IsCurrentWaypointReached() do
				class:OnPointReached(true)
			end

			if class.Started then
				class.NextActionMoveDirection = class.CurrentWaypointPosition - class.CurrentHumanoidPosition
				if class.NextActionMoveDirection.Magnitude > 1e-6 then
					class.NextActionMoveDirection = class.NextActionMoveDirection.Unit
				else
					class.NextActionMoveDirection = Vector3.new(0, 0, 0)
				end

				if class.CurrentWaypointNeedsJump then
					class.NextActionJump = true
					class.CurrentWaypointNeedsJump = false
				else
					class.NextActionJump = false
				end
			end
		end
	end

	function class:IsCurrentWaypointReached()
		local selected

		if class.CurrentWaypointPlaneNormal ~= Vector3.new(0, 0, 0) then
			local dot = class.CurrentWaypointPlaneNormal:Dot(class.CurrentHumanoidPosition)
			local v5 = dot - class.CurrentWaypointPlaneDistance

			local v6 = -class.CurrentWaypointPlaneNormal:Dot(class.CurrentHumanoidVelocity)

			selected = v5 < math.max(1, 0.0625 * v6)
		else
			selected = true
		end

		if selected then
			class.CurrentWaypointPosition = nil
			class.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
			class.CurrentWaypointPlaneDistance = 0
		end

		return selected
	end

	function class:OnPointReached(p2)
		if p2 and not class.Cancelled then
			if class.setPointFunc then
				class.setPointFunc(class.CurrentPoint)
			end

			local v5 = class.CurrentPoint + 1

			if #class.pointList < v5 then
				if class.stopTraverseFunc then
					class.stopTraverseFunc()
				end
				class.Finished:Fire()
				class:Cleanup()
			else
				local point = class.pointList[class.CurrentPoint]
				local point2 = class.pointList[v5]

				local state = class.Humanoid:GetState()
				local isFallingDown = state == Enum.HumanoidStateType.FallingDown
					or state == Enum.HumanoidStateType.Freefall
					or state == Enum.HumanoidStateType.Jumping

				if isFallingDown then
					local v6 = point2.Action == Enum.PathWaypointAction.Jump
					if not v6 and class.CurrentPoint > 1 then
						local point3 = class.pointList[class.CurrentPoint - 1]

						local offset = point.Position - point3.Position
						local offset2 = point2.Position - point.Position

						local unit = Vector2.new(offset.x, offset.z).Unit
						local unit2 = Vector2.new(offset2.x, offset2.z).Unit

						v6 = unit:Dot(unit2) < 0.996
					end

					if v6 then
						class.Humanoid.FreeFalling:Wait()

						wait(0.1)
					end
				end

				class:MoveToNextWayPoint(point, point2, v5)
			end
		else
			class.PathFailed:Fire()
			class:Cleanup()
		end
	end

	function class:MoveToNextWayPoint(point, props, currentPoint: number)
		class.CurrentWaypointPlaneNormal = point.Position - props.Position

		if not v2 or props.Label ~= "Climb" then
			class.CurrentWaypointPlaneNormal = Vector3.new(
				class.CurrentWaypointPlaneNormal.X,
				0,
				class.CurrentWaypointPlaneNormal.Z
			)
		end
		if class.CurrentWaypointPlaneNormal.Magnitude > 1e-6 then
			class.CurrentWaypointPlaneNormal = class.CurrentWaypointPlaneNormal.Unit
			class.CurrentWaypointPlaneDistance = class.CurrentWaypointPlaneNormal:Dot(props.Position)
		else
			class.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
			class.CurrentWaypointPlaneDistance = 0
		end

		class.CurrentWaypointNeedsJump = props.Action == Enum.PathWaypointAction.Jump

		class.CurrentWaypointPosition = props.Position

		class.CurrentPoint = currentPoint

		class.Timeout = 0
	end

	function class:Start(p2)
		if not class.AgentCanFollowPath then
			class.PathFailed:Fire()
			return
		end

		if class.Started then
			return
		end
		class.Started = true

		ClickToMoveDisplay.CancelFailureAnimation()

		if showPath and (p2 == nil or p2) then
			local pathDisplay, setPointFunc = ClickToMoveDisplay.CreatePathDisplay(
				class.pointList,
				class.OriginalTargetPoint
			)
			class.stopTraverseFunc = pathDisplay
			class.setPointFunc = setPointFunc
		end

		if #class.pointList > 0 then
			class.HumanoidOffsetFromPath = Vector3.new(0, class.pointList[1].Position.Y - class.OriginPoint.Y, 0)

			class.CurrentHumanoidPosition = class.Humanoid.RootPart.Position + class.HumanoidOffsetFromPath
			class.CurrentHumanoidVelocity = class.Humanoid.RootPart.Velocity

			class.SeatedConn = class.Humanoid.Seated:Connect(function(_, _)
				class:OnPathInterrupted()
			end)
			class.DiedConn = class.Humanoid.Died:Connect(function()
				class:OnPathInterrupted()
			end)
			if userFlag then
				class.lastPosition = class.Humanoid.RootPart.CFrame.Position
				class.TeleportedConn = class.Humanoid.RootPart:GetPropertyChangedSignal("CFrame"):Connect(function()
					local position = class.Humanoid.RootPart.CFrame.Position
					local magnitude = (position - class.lastPosition).Magnitude
					class.lastPosition = position
					if magnitude > class.Humanoid.WalkSpeed then
						class:OnPathInterrupted()
					end
				end)
			else
				class.TeleportedConn = class.Humanoid.RootPart:GetPropertyChangedSignal("CFrame"):Connect(function()
					class:OnPathInterrupted()
				end)
			end

			class.CurrentPoint = 1
			class:OnPointReached(true)
		else
			class.PathFailed:Fire()
			if class.stopTraverseFunc then
				class.stopTraverseFunc()
			end
		end
	end

	local v5 = class.TargetPoint + class.TargetSurfaceNormal * 1.5
	raycastParams.FilterDescendantsInstances = getIgnoreList() -- inferred equivalent call
	directPath2 = Workspace:Raycast(v5, -Vector3.new(0, 50, 0), raycastParams)

	if directPath2 then
		class.TargetPoint = directPath2.Position
	end
	class:ComputePath()

	return class
end

local function CheckAlive(): boolean
	local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
	return playerHumanoid ~= nil and playerHumanoid.Health > 0
end

local function GetEquippedTool(instance)
	if instance ~= nil then
		for _, tool in pairs(instance:GetChildren()) do
			if tool:IsA("Tool") then
				return tool
			end
		end
	end
end

local function DisconnectEvent(connection3) -- 10 equivalent calls inferred from this helper
	if connection3 then
		connection3:Disconnect()
	end
end

local function calculateLocalMoveVector(nextActionMoveDirection: Vector3)
	local vector3 = Vector3.new(nextActionMoveDirection.X, 0, nextActionMoveDirection.Z)
	if vector3.Magnitude < 1e-6 then
		return Vector2.zero
	end
	vector3 = vector3.Unit
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then
		return Vector2.new(vector3.X, -vector3.Z)
	end
	local _, ry = currentCamera.CFrame:ToEulerAnglesYXZ()
	local vectorToObjectSpace = CFrame.Angles(0, ry, 0):VectorToObjectSpace(vector3)
	return Vector2.new(vectorToObjectSpace.X, -vectorToObjectSpace.Z)
end

local ClickToMoveController = {}
ClickToMoveController.__index = ClickToMoveController

function ClickToMoveController.new()
	local self = setmetatable({}, ClickToMoveController)

	self.mouse2DownTime = tick()
	self.mouse2DownPos = Vector2.new()
	self.mouse2UpTime = tick()

	self.humanoidDiedConn = nil
	self.characterChildAddedConn = nil
	self.onCharacterAddedConn = nil
	self.characterChildRemovedConn = nil
	self.renderSteppedConn = nil
	self.menuOpenedConnection = nil
	self.preferredInputChangedConnection = nil
	if not userFlag3 then
		self.jumpEnabled = true
	end
	self.clickPressedConn = nil
	self.clickReleasedConn = nil
	self.shouldCleanupPath = false
	self.lastPatherJumped = false
	self.data = nil

	self.running = false

	return self
end

local v5

local eventConnection
local eventConnection2

function ClickToMoveController:CleanupPath()
	if v5 then
		v5:Cancel()
		v5 = nil
	end
	if eventConnection then
		eventConnection:Disconnect()
		eventConnection = nil
	end
	if eventConnection2 then
		eventConnection2:Disconnect()
		eventConnection2 = nil
	end

	self.shouldCleanupPath = true
end

function ClickToMoveController:HandleMoveTo(object, p, p2, instance, p3)
	self.shouldCleanupPath = false
	if v5 then
		self:CleanupPath()
	end
	v5 = object
	object:Start(p3)

	eventConnection = object.Finished.Event:Connect(function()
		self:CleanupPath()
		if p2 then
			local equippedTool = GetEquippedTool(instance)
			if equippedTool then
				equippedTool:Activate()
			end
		end
	end)
	eventConnection2 = object.PathFailed.Event:Connect(function()
		self:CleanupPath()
		if p3 == nil or p3 then
			local v6 = failureAnimationEnabled and not (v5 and v5:IsActive())
			if v6 then
				ClickToMoveDisplay.PlayFailureAnimation()
			end
			ClickToMoveDisplay.DisplayFailureWaypoint(p)
		end
	end)
end

function ClickToMoveController:ShowPathFailedFeedback(p)
	if v5 and v5:IsActive() then
		v5:Cancel()
	end
	if failureAnimationEnabled then
		ClickToMoveDisplay.PlayFailureAnimation()
	end
	ClickToMoveDisplay.DisplayFailureWaypoint(p)
end

function ClickToMoveController:OnTap(list, vector3: Vector3?)
	local currentCamera = Workspace.CurrentCamera
	local character = LocalPlayer.Character
	local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call

	if playerHumanoid == nil or not (playerHumanoid.Health > 0) then
		return
	end

	if #list == 1 or vector3 then
		if currentCamera then
			local screenPointToRay = currentCamera:ScreenPointToRay(list[1].X, list[1].Y)

			local v6
			local parents = getIgnoreList() or {} -- inferred equivalent call
			local raycastResult

			repeat
				local flag = true
				raycastParams.FilterDescendantsInstances = parents
				raycastResult = Workspace:Raycast(
					screenPointToRay.Origin,
					screenPointToRay.Direction * 1000,
					raycastParams
				)

				if raycastResult then
					local v7 = raycastResult.Instance
					if not v7.CanCollide then
						local humanoid, parent

						while true do
							humanoid = v7:FindFirstChildOfClass("Humanoid")

							parent = v7.Parent

							if humanoid or not parent then
								break
							end

							v7 = parent
						end

						if humanoid or not parent then
							v6 = v7
						else
							table.insert(parents, parent)
							flag = false
							v6 = nil
						end
					end
				end
			until flag

			if not (raycastResult and character) then
				return
			end

			local v7 = raycastResult.Position
			if vector3 then
				v7 = vector3
				v6 = nil
			end

			self:CleanupPath()
			local pather = Pather(v7, raycastResult.Normal)
			if pather:IsValidPath() then
				self:HandleMoveTo(pather, v7, v6, character)
			else
				pather:Cleanup()

				self:ShowPathFailedFeedback(v7)
			end
		end
	else
		local v6 = #list >= 2 and currentCamera and GetEquippedTool(character)
		if v6 then
			v6:Activate()
		end
	end
end

function ClickToMoveController:DisconnectEvents()
	DisconnectEvent(self.humanoidDiedConn) -- inferred equivalent call
	DisconnectEvent(self.characterChildAddedConn) -- inferred equivalent call
	DisconnectEvent(self.onCharacterAddedConn) -- inferred equivalent call
	DisconnectEvent(self.renderSteppedConn) -- inferred equivalent call
	DisconnectEvent(self.characterChildRemovedConn) -- inferred equivalent call
	DisconnectEvent(self.menuOpenedConnection) -- inferred equivalent call
	DisconnectEvent(self.preferredInputChangedConnection) -- inferred equivalent call
	DisconnectEvent(self.clickPressedConn) -- inferred equivalent call
	DisconnectEvent(self.clickReleasedConn) -- inferred equivalent call
end

function ClickToMoveController:OnPreferredInputChanged()
	local character = LocalPlayer.Character
	if character then
		local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		for _, tool in pairs(character:GetChildren()) do
			if tool:IsA("Tool") then
				tool.ManualActivationOnly = isTouch
			end
		end
	end
end

function ClickToMoveController:OnCharacterAdded(instance)
	self:DisconnectEvents()

	self.clickPressedConn = ClickToMoveAction.Pressed:Connect(function()
		local topLeftInset = GuiService:GetGuiInset()
		local mouse2DownPos = ClickToMovePositionAction:GetState()
		if mouse2DownPos.X == -1 and mouse2DownPos.Y == -1 then
			return
		end
		if userFlag2 then
			local min = GuiService:GetInsetArea(Enum.ScreenInsets.None).Min
			mouse2DownPos = Vector2.new(mouse2DownPos.X + min.X, mouse2DownPos.Y + min.Y)
		else
			mouse2DownPos = Vector2.new(mouse2DownPos.X - topLeftInset.X, mouse2DownPos.Y - topLeftInset.Y)
		end
		self.mouse2DownPos = mouse2DownPos
		self.mouse2DownTime = tick()
	end)

	self.clickReleasedConn = ClickToMoveAction.Released:Connect(function()
		self.mouse2UpTime = tick()
		local mouse2DownPos = self.mouse2DownPos

		if not (self.data and self.data.controlModule.actions.MoveAction) then
			return
		end

		local v6 = v5 or self.data.controlModule.actions.MoveAction:GetState().Magnitude <= 0
		if self.mouse2UpTime - self.mouse2DownTime < 0.25 and v6 then
			self:OnTap({ mouse2DownPos })
		end
	end)

	self.menuOpenedConnection = GuiService.MenuOpened:Connect(function()
		self:CleanupPath()
	end)

	local function OnCharacterChildAdded(child)
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch and child:IsA("Tool") then
			child.ManualActivationOnly = true
		end

		if child:IsA("Humanoid") then
			DisconnectEvent(self.humanoidDiedConn) -- inferred equivalent call
			self.humanoidDiedConn = child.Died:Connect(function() end)
		end
	end
	self.characterChildAddedConn = instance.ChildAdded:Connect(function(child)
		OnCharacterChildAdded(child)
	end)
	self.characterChildRemovedConn = instance.ChildRemoved:Connect(function(tool)
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch and tool:IsA("Tool") then
			tool.ManualActivationOnly = false
		end
	end)
	for _, child in pairs(instance:GetChildren()) do
		OnCharacterChildAdded(child)
	end

	self.preferredInputChangedConnection = UserInputService:GetPropertyChangedSignal("PreferredInput")
		:Connect(function()
			self:OnPreferredInputChanged()
		end)
end

function ClickToMoveController:Start()
	self:Enable(true)
end

function ClickToMoveController:Stop()
	self:Enable(false)
end

function ClickToMoveController:Enable(enabled: boolean, flag: boolean, touchJumpController)
	if enabled then
		if not self.running then
			if LocalPlayer.Character then
				self:OnCharacterAdded(LocalPlayer.Character)
			end
			self.onCharacterAddedConn = LocalPlayer.CharacterAdded:Connect(function(character)
				self:OnCharacterAdded(character)
			end)
			self.running = true
		end
		if not userFlag3 then
			self.touchJumpController = touchJumpController
			if self.touchJumpController then
				self.touchJumpController:Enable(self.jumpEnabled)
			end
		end
	else
		if self.running then
			self:DisconnectEvents()
			self:CleanupPath()

			if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
				local character = LocalPlayer.Character
				if character then
					for _, tool in pairs(character:GetChildren()) do
						if tool:IsA("Tool") then
							tool.ManualActivationOnly = false
						end
					end
				end
			end
			self.running = false
		end
		if not userFlag3 then
			if self.touchJumpController and not self.jumpEnabled then
				self.touchJumpController:Enable(true)
			end
			self.touchJumpController = nil
		end
	end

	ClickToMoveAction.Enabled = enabled
	ClickToMovePositionAction.Enabled = enabled

	self.wasdEnabled = enabled and flag or false
	self.enabled = enabled
end

function ClickToMoveController:Update(data, p)
	assert(data.controlModule.actions.MoveAction)
	assert(data.controlModule.actions.JumpAction)

	if not self.data then
		self.data = data
	end

	local previousValue = v5

	if previousValue then
		previousValue:OnRenderStepped(p)

		if v5 and v5 == previousValue then
			local moveVector = calculateLocalMoveVector(previousValue.NextActionMoveDirection)
			local clickToMoveScriptableBinding = data.controlModule.actions.MoveAction:FindFirstChild("ClickToMoveScriptableBinding")
			if clickToMoveScriptableBinding then
				clickToMoveScriptableBinding:Fire(moveVector)
			end
			data.controlModule.moveVector = moveVector

			if previousValue.NextActionJump then
				if data.controlModule.actions.JumpAction:GetState() ~= true then
					local clickToMoveScriptableBinding2 = data.controlModule.actions.JumpAction:FindFirstChild("ClickToMoveScriptableBinding")
					if clickToMoveScriptableBinding2 then
						clickToMoveScriptableBinding2:Fire(true)
					end
				end
				self.lastPatherJumped = true
				data.controlModule.isJumping = true
			elseif self.lastPatherJumped then
				if data.controlModule.actions.JumpAction:GetState() == true then
					local clickToMoveScriptableBinding2 = data.controlModule.actions.JumpAction:FindFirstChild("ClickToMoveScriptableBinding")
					if clickToMoveScriptableBinding2 then
						clickToMoveScriptableBinding2:Fire(false)
					end
				end
				self.lastPatherJumped = false
				data.controlModule.isJumping = false
			end
		elseif self.lastPatherJumped then
			if data.controlModule.actions.JumpAction:GetState() == true then
				local clickToMoveScriptableBinding = data.controlModule.actions.JumpAction:FindFirstChild("ClickToMoveScriptableBinding")
				if clickToMoveScriptableBinding then
					clickToMoveScriptableBinding:Fire(false)
				end
			end
			self.lastPatherJumped = false
		end
	end

	if self.shouldCleanupPath then
		self.shouldCleanupPath = false
		local clickToMoveScriptableBinding = data.controlModule.actions.MoveAction:FindFirstChild("ClickToMoveScriptableBinding")
		if clickToMoveScriptableBinding then
			clickToMoveScriptableBinding:Fire(Vector2.zero)
		end
		data.controlModule.moveVector = Vector2.zero
		self.lastPatherJumped = false
		local clickToMoveScriptableBinding2 = data.controlModule.actions.JumpAction:FindFirstChild("ClickToMoveScriptableBinding")
		if clickToMoveScriptableBinding2 then
			clickToMoveScriptableBinding2:Fire(false)
		end
		data.controlModule.isJumping = false
	end
end

function ClickToMoveController:SetShowPath(p)
	showPath = p
end

function ClickToMoveController:GetShowPath()
	return showPath
end

function ClickToMoveController:SetWaypointTexture(p)
	ClickToMoveDisplay.SetWaypointTexture(p)
end

function ClickToMoveController:GetWaypointTexture()
	return ClickToMoveDisplay.GetWaypointTexture()
end

function ClickToMoveController:SetWaypointRadius(p)
	ClickToMoveDisplay.SetWaypointRadius(p)
end

function ClickToMoveController:GetWaypointRadius()
	return ClickToMoveDisplay.GetWaypointRadius()
end

function ClickToMoveController:SetEndWaypointTexture(p)
	ClickToMoveDisplay.SetEndWaypointTexture(p)
end

function ClickToMoveController:GetEndWaypointTexture()
	return ClickToMoveDisplay.GetEndWaypointTexture()
end

function ClickToMoveController:SetWaypointsAlwaysOnTop(p)
	ClickToMoveDisplay.SetWaypointsAlwaysOnTop(p)
end

function ClickToMoveController:GetWaypointsAlwaysOnTop()
	return ClickToMoveDisplay.GetWaypointsAlwaysOnTop()
end

function ClickToMoveController:SetFailureAnimationEnabled(p)
	failureAnimationEnabled = p
end

function ClickToMoveController:GetFailureAnimationEnabled()
	return failureAnimationEnabled
end

function ClickToMoveController:SetIgnoredPartsTag(tag)
	UpdateIgnoreTag(tag)
end

function ClickToMoveController:GetIgnoredPartsTag()
	return lastValue
end

function ClickToMoveController:SetUseDirectPath(p)
	useDirectPath = p
end

function ClickToMoveController:GetUseDirectPath()
	return useDirectPath
end

function ClickToMoveController:SetAgentSizeIncreaseFactor(p: number)
	v3 = p / 100 + 1
end

function ClickToMoveController:GetAgentSizeIncreaseFactor()
	return (v3 - 1) * 100
end

function ClickToMoveController:SetUnreachableWaypointTimeout(p)
	unreachableWaypointTimeout = p
end

function ClickToMoveController:GetUnreachableWaypointTimeout()
	return unreachableWaypointTimeout
end

if not userFlag3 then
	function ClickToMoveController:SetUserJumpEnabled(jumpEnabled)
		self.jumpEnabled = jumpEnabled
		if self.touchJumpController then
			self.touchJumpController:Enable(jumpEnabled)
		end
	end

	function ClickToMoveController:GetUserJumpEnabled()
		return self.jumpEnabled
	end
end

function ClickToMoveController:MoveTo(p, p2, p3): boolean
	local character = LocalPlayer.Character
	if character == nil then
		return false
	end
	local pather = Pather(p, Vector3.new(0, 1, 0), p3)
	if pather and pather:IsValidPath() then
		self:HandleMoveTo(pather, p, nil, character, p2)
		return true
	end
	return false
end

return ClickToMoveController