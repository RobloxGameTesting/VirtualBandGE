local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config)
local Motion = require(script.Parent.Motion)
local ROOM = Config.ROOM
local LocalPlayer = Players.LocalPlayer
local cframe = CFrame.new(ROOM.AT)
local Room = {}

local v, lastKey
local v2 = 0
local count = 0
local clone
local v3 = false
local flag = false
local flag2 = false
local flag3 = false
local v4 = {}
local screenGui, frame, imageLabel
local lastTime = -1
local from
local v5

local v6
local function allowed(): boolean
	local character = LocalPlayer.Character
	local currentCamera = workspace.CurrentCamera
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (humanoid and currentCamera and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart")) then
		return false
	end
	if ReplicatedStorage:GetAttribute("VB_UIRoomOff") or humanoid.SeatPart then return false end
	if currentCamera.CameraType ~= Enum.CameraType.Custom or currentCamera.CameraSubject ~= humanoid then
		return false
	end
	if LocalPlayer:GetAttribute("VB_StageInput") or LocalPlayer:GetAttribute("VB_Concert") then
		return false
	end
	if v6 == nil then
		local VB_SheetsBus = ReplicatedStorage:FindFirstChild("VB_SheetsBus")
		local success, result = pcall(function() return VB_SheetsBus and require(VB_SheetsBus) end)
		v6 = success and result or false
	end
	return not (v6 and v6.rhythmSeat)
end
local function light(): boolean -- 3 equivalent calls inferred from this helper
	return ReplicatedStorage:GetAttribute("VB_LightsOff") == true
		and ReplicatedStorage:GetAttribute("VB_KitFxOff") == true
end

local function screen()
	if screenGui then return end
	screenGui = Instance.new("ScreenGui")
	local v7 = screenGui
	local v8 = screenGui
	local v9 = screenGui
	local v10 = screenGui
	local displayOrder = Config.LAYER.page - 1
	v7.Name = "VB_UI_RoomGui"
	v8.ResetOnSpawn = false
	v9.IgnoreGuiInset = true
	v10.DisplayOrder = displayOrder
	screenGui.ScreenInsets = Enum.ScreenInsets.None
	screenGui:SetAttribute("VB_OwnStyle", true)
	imageLabel = Instance.new("ImageLabel")
	local v11 = imageLabel
	local v12 = imageLabel
	local v13 = imageLabel
	local v14 = imageLabel
	local stage = Config.ART.stage
	local crop = Enum.ScaleType.Crop
	local udim = UDim2.fromScale(1, 1)
	v11.Name = "Photo"
	v12.Image = stage
	v13.ScaleType = crop
	v14.Size = udim
	local v15 = imageLabel
	local v16 = imageLabel
	local v17 = imageLabel
	local v18 = imageLabel
	v15.BackgroundColor3, v16.ImageColor3 = Config.COLOR.Back, Color3.new(0.4, 0.38, 0.36)
	v17.BorderSizePixel = 0
	v18.Visible = false
	imageLabel.Parent = screenGui
	frame = Instance.new("Frame")
	local v19 = frame
	local v20 = frame
	local v21 = frame
	local v22 = frame
	local v23 = frame
	local v24 = frame
	local udim2 = UDim2.fromScale(1, 1)
	local back = Config.COLOR.Back
	v19.Name = "Cover"
	v20.Size = udim2
	v21.BorderSizePixel = 0
	v22.BackgroundColor3 = back
	v23.BackgroundTransparency = 1
	v24.ZIndex = 2
	frame.Parent = screenGui
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function ensure(): boolean -- 1 equivalent call inferred from this helper
	if clone and clone.Parent then return true end
	local VB_UI_Room = ReplicatedStorage:FindFirstChild("VB_UI_Room")
	if not VB_UI_Room then return false end
	clone = VB_UI_Room:Clone()
	clone:PivotTo(cframe)
	clone.Parent = workspace
	return true
end
function Room.warm()
	if v3 or flag or light() then -- inferred equivalent call
		return
	end
	flag = true
	task.spawn(function()
		local VB_UI_Room = ReplicatedStorage:WaitForChild("VB_UI_Room", 30)
		if VB_UI_Room then pcall(ContentProvider.PreloadAsync, ContentProvider, { VB_UI_Room }) end
		v3 = VB_UI_Room ~= nil
		flag = false
	end)
end

local v7, lastKey2
local v8
local v9 = 0
local v10 = false
local v11 = {
	"LuaSourceContainer",
	"Sound",
	"LayerCollector",
	"ProximityPrompt",
	"ForceField",
	"ParticleEmitter",
	"Highlight",
	"TouchTransmitter",
}
local function dropAvatar() -- 4 equivalent calls inferred from this helper
	if v7 then
		v7:Destroy()
		v7 = nil
		lastKey2 = nil
	end
end
local function stand(instance, key, p)
	local spot = ROOM.SPOTS[key]
	local v12 = spot.who + Vector3.new(0, 1, 0) * (p + instance.PrimaryPart.Size.Y / 2)
	instance:PivotTo(
		cframe
			* CFrame.lookAt(v12, Vector3.new(spot.from.X, v12.Y, spot.from.Z))
			* CFrame.Angles(0, math.rad((spot.turn or 0) + v9), 0)
	)
end
local function putAvatar(key)
	local spot = ROOM.SPOTS[key]
	if not spot.who then return end
	if v7 and lastKey2 == key then return end
	dropAvatar() -- inferred equivalent call

	local v12 = v8 or LocalPlayer.Character
	local humanoidRootPart = v12 and v12:FindFirstChild("HumanoidRootPart")
	local humanoid = v12 and v12:FindFirstChildOfClass("Humanoid")
	if not (humanoidRootPart and humanoid) then return end
	local archivable = v12.Archivable
	v12.Archivable = true
	local you = v12:Clone()
	v12.Archivable = archivable
	if not you then return end
	local idle = you:FindFirstChild("Animate") and you.Animate:FindFirstChild("idle")
	local animation = idle and idle:FindFirstChildWhichIsA("Animation")
	local animationId = animation and animation.AnimationId or ""
	local flag4 = false
	for _, tool in ipairs(you:GetChildren()) do
		if tool:IsA("Tool") then
			flag4 = true
			local held = Instance.new("Model")
			held.Name = "Held"
			for _, child in ipairs(tool:GetChildren()) do
				child.Parent = held
			end
			tool:Destroy()
			held.Parent = you
		end
	end
	for _, descendant in ipairs(you:GetDescendants()) do
		for _, className in ipairs(v11) do
			if descendant:IsA(className) then
				descendant:Destroy()
				break
			end
		end
	end

	for _, tag in ipairs(you:GetTags()) do
		you:RemoveTag(tag)
	end
	for attributeName in pairs(you:GetAttributes()) do
		you:SetAttribute(attributeName, nil)
	end
	for _, part in ipairs(you:GetDescendants()) do
		for _, tag in ipairs(part:GetTags()) do
			part:RemoveTag(tag)
		end
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.Massless = true
			part.LocalTransparencyModifier = 0
			part.Anchored = flag4 or part.Name == "HumanoidRootPart"
		end
	end
	local humanoid2 = you:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart2 = you:FindFirstChild("HumanoidRootPart")
	if not (humanoid2 and humanoidRootPart2) then
		you:Destroy()
		return
	end
	local none = Enum.HumanoidDisplayDistanceType.None
	local alwaysOff = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid2.DisplayDistanceType = none
	humanoid2.HealthDisplayType = alwaysOff
	humanoid2.BreakJointsOnDeath = false
	humanoid2.EvaluateStateMachine = false
	you.Name = "You"
	you.PrimaryPart = humanoidRootPart2
	you:SetAttribute("Hip", humanoid.HipHeight)
	stand(you, key, humanoid.HipHeight)
	you.Parent = clone
	v7 = you
	lastKey2 = key
	if not flag4 and animationId ~= "" then
		pcall(function()
			local animation2 = Instance.new("Animation")
			animation2.AnimationId = animationId
			local track = (humanoid2:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid2)):LoadAnimation(animation2)
			track.Looped = true
			track:Play(0)
		end)
	end
end

local lastInstance
function Room.item(index)
	if lastInstance and lastInstance ~= index then lastInstance:Destroy() end
	lastInstance = nil
	local spot = ROOM.SPOTS[lastKey]
	if v ~= "room" or not spot then
		if index then index:Destroy() end
		return nil
	end
	lastInstance = index
	if index and clone then index.Parent = clone end
	return cframe * CFrame.lookAt(spot.from + (spot.at - spot.from).Unit * 7, spot.from) * CFrame.Angles(0, math.pi, 0)
end

local v12
local v13 = Vector2.zero
local function goalCF()
	local spot = ROOM.SPOTS[lastKey]
	local currentCamera = workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local v14 = math.atan(v2 * (viewportSize.X / math.max(viewportSize.Y, 1)) * math.tan(math.rad(ROOM.FOV / 2)))
	local v15 = spot.from
	local v16 = spot.at
	local head = v10 and v7 and v7:FindFirstChild("Head")
	if head then
		v16 = head.Position - ROOM.AT + Vector3.new(0, 0.1, 0)
		v15 = v16 + (Vector3.new(spot.from.X, v16.Y + 0.3, spot.from.Z) - v16).Unit * 5.5
	end
	return cframe * CFrame.new(v15) * CFrame.Angles(0, v14, 0) * CFrame.lookAt(v15, v16).Rotation
end
local v14
local function back() -- 2 equivalent calls inferred from this helper
	if not v14 then return end
	local v15 = v14
	v14 = nil
	local cam = v15.cam
	if (cam.CFrame.Position - ROOM.AT).Magnitude < 100 then
		cam.CFrame, cam.Focus = v15.cf, v15.focus
	end
	if math.abs(cam.FieldOfView - ROOM.FOV) < 0.01 then cam.FieldOfView = v15.fov end
end
local function draw(dt)
	back() -- inferred equivalent call
	local currentCamera = workspace.CurrentCamera
	if not (currentCamera and lastKey) then return end
	local cframe2 = goalCF()
	if v12 then
		v12.t = math.min(1, v12.t + dt / ROOM.MOVE)
		local t = v12.t
		local v15 = t < 0.5 and 4 * t * t * t or 1 - (-2 * t + 2) ^ 3 / 2
		cframe2 = v12.from:Lerp(cframe2, v15)
		if v12.t >= 1 then v12 = nil end
	end
	from = cframe2
	if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not Motion.reduced() then
		local mouseLocation = UserInputService:GetMouseLocation()
		local viewportSize = currentCamera.ViewportSize
		local vector2 = Vector2.new(
			math.clamp(mouseLocation.X / viewportSize.X * 2 - 1, -1, 1),
			math.clamp(mouseLocation.Y / viewportSize.Y * 2 - 1, -1, 1)
		)
		v13 = v13:Lerp(vector2, 1 - math.exp(-4 * dt))
		cframe2 *= CFrame.Angles(math.rad(-v13.Y * ROOM.DRIFT * 0.6), math.rad(-v13.X * ROOM.DRIFT), 0)
	end
	v14 = {
		cam = currentCamera,
		cf = currentCamera.CFrame,
		focus = currentCamera.Focus,
		fov = currentCamera.FieldOfView,
	}
	if v5[1] == Enum.ListenerType.Camera then
		SoundService:SetListener(Enum.ListenerType.CFrame, currentCamera.CFrame)
	end
	local focus = cframe2 * CFrame.new(0, 0, -10)
	local fov = ROOM.FOV
	currentCamera.CFrame = cframe2
	currentCamera.Focus = focus
	currentCamera.FieldOfView = fov
end

local brightness, brightnessChangedConnection
local screenGuiSet = {}
local v15 = {
	Enum.PlayerActions.CharacterForward,
	Enum.PlayerActions.CharacterBackward,
	Enum.PlayerActions.CharacterLeft,
	Enum.PlayerActions.CharacterRight,
	Enum.PlayerActions.CharacterJump,
	Enum.KeyCode.Thumbstick1,
}
local preRenderConnection, preAnimationConnection, heartbeatConnection
local v16 = { VirtualBand = "VB_Guitar", VB_SaxUI = "VB_Sax" }
local function holdsInstrument(attributeName): boolean
	for _, tool in ipairs(LocalPlayer.Character and LocalPlayer.Character:GetChildren() or {}) do
		if tool:IsA("Tool") and tool:GetAttribute(attributeName) then return true end
	end
	return false
end
local function start()
	if flag2 then return end
	flag2 = true
	if lastInstance then lastInstance.Parent = clone end
	v5 = table.pack(SoundService:GetListener())
	brightness = Lighting.Brightness
	Lighting.Brightness = 0
	brightnessChangedConnection = Lighting:GetPropertyChangedSignal("Brightness"):Connect(function()
		if Lighting.Brightness ~= 0 then
			brightness = Lighting.Brightness
			Lighting.Brightness = 0
		end
	end)
	for _, screenGui2 in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
		if
			not (
				screenGui2:IsA("ScreenGui")
				and screenGui2.Enabled
				and screenGui2 ~= screenGui
				and screenGui2.DisplayOrder < Config.LAYER.page - 1
			)
		then
			continue
		end
		screenGui2.Enabled = false
		screenGuiSet[screenGui2] = true
	end

	ContextActionService:BindActionAtPriority(
		"VB_UI_RoomStill",
		function() return Enum.ContextActionResult.Sink end,
		false,
		Enum.ContextActionPriority.High.Value + 50,
		table.unpack(v15)
	)
	ReplicatedStorage:SetAttribute("VB_UIRoomOpen", true)
	preRenderConnection = RunService.PreRender:Connect(draw)
	preAnimationConnection = RunService.PreAnimation:Connect(back)
	heartbeatConnection = RunService.Heartbeat:Connect(back)
end
local function stop()
	if not flag2 then return end
	flag2 = false
	ReplicatedStorage:SetAttribute("VB_UIRoomOpen", nil)
	preRenderConnection:Disconnect()
	preAnimationConnection:Disconnect()
	heartbeatConnection:Disconnect()
	back() -- inferred equivalent call

	brightnessChangedConnection:Disconnect()
	Lighting.Brightness = brightness
	SoundService:SetListener(table.unpack(v5, 1, v5.n))
	ContextActionService:UnbindAction("VB_UI_RoomStill")
	for k in pairs(screenGuiSet) do
		if k.Parent and not k.Enabled and (not v16[k.Name] or holdsInstrument(v16[k.Name])) then
			k.Enabled = true
		end
	end
	table.clear(screenGuiSet)
end

local function leave()
	Room.hide()
	for _, callback in ipairs(v4) do
		task.spawn(callback)
	end
end
local function showPhoto()
	stop()
	dropAvatar() -- inferred equivalent call
	v = "photo"
	Room.item(nil)
	imageLabel.Visible = true
	frame.BackgroundTransparency = 1
	for _, callback in ipairs(v4) do
		task.spawn(callback, "photo")
	end
end
local function watch(p)
	local count2 = 0
	local v17 = os.clock() + 1
	local heartbeatConnection2 = RunService.Heartbeat:Connect(function()
		if os.clock() > v17 then count2 += 1 end
	end)
	while p == count and v do
		task.wait(0.2)
		if p ~= count then
			break
		end
		if not allowed() then
			leave()
			break
		end

		if v == "room" and light() then -- inferred equivalent call
			showPhoto()
		end
		if not (os.clock() - v17 >= ROOM.SLOW_SECONDS) then
			continue
		end

		if v == "room" and count2 / (os.clock() - v17) < ROOM.SLOW_FPS and not RunService:IsStudio() then
			flag3 = true
			showPhoto()
		end
		count2 = 0
		v17 = os.clock()
	end

	heartbeatConnection2:Disconnect()
end
function Room.show(key, p)
	if not ROOM.SPOTS[key] then return nil end
	v2 = p or v2
	if v then
		if key ~= lastKey then
			lastKey = key
			if v == "room" and flag2 then
				v12 = not Motion.reduced() and from and { from = from, t = 0 } or nil
				putAvatar(key)
			end
		end
		return v
	else
		if not allowed() then return nil end
		screen()
		count += 1
		local previousCount = count
		local v17 = os.clock() - lastTime < 0.15 and from ~= nil and clone ~= nil and clone.Parent ~= nil
		lastKey = key
		if flag3 or light() or not ReplicatedStorage:FindFirstChild("VB_UI_Room") then -- inferred equivalent call
			showPhoto()
		elseif v17 then
			v = "room"
			frame.BackgroundTransparency = 1
			v12 = not Motion.reduced() and { from = from, t = 0 } or nil
			putAvatar(key)
			start()
		else
			local zero = Vector2.zero
			v = "room"
			v12 = nil
			v13 = zero
			Room.warm()
			Motion.to(frame, 0.12, { BackgroundTransparency = 0 })
			task.delay(if Motion.reduced() then 0 else 0.12, function()
				local startTime = os.clock()
				while previousCount == count and not v3 and os.clock() - startTime < ROOM.READY do
					task.wait()
				end
				if previousCount ~= count or v ~= "room" then return end
				if not (v3 and ensure()) then -- inferred equivalent call
					showPhoto()
					return
				end
				putAvatar(lastKey)
				start()
				task.wait(0.15)
				if previousCount == count then
					Motion.to(frame, 0.25, { BackgroundTransparency = 1 })
				end
			end)
		end

		task.spawn(watch, previousCount)
		return v
	end
end
function Room.hide()
	if not v then return end
	count += 1
	local previousCount = count
	local v17 = flag2
	v = nil
	lastKey = nil
	v12 = nil
	v8 = nil
	v9 = 0
	v10 = false
	Room.item(nil)
	lastTime = os.clock()
	stop()
	imageLabel.Visible = false
	if v17 and not Motion.reduced() then frame.BackgroundTransparency = 0 end
	Motion.to(frame, 0.25, { BackgroundTransparency = 1 })
	task.delay(ROOM.KEEP, function()
		if previousCount ~= count then return end
		dropAvatar() -- inferred equivalent call

		if clone then
			clone:Destroy()
			clone = nil
		end
		from = nil
	end)
	task.delay(0.2, function()
		if previousCount == count then
			dropAvatar() -- inferred equivalent call
		end
	end)
end
function Room.wear(p)
	v8 = p
	if v == "room" and flag2 then
		lastKey2 = nil
		putAvatar(lastKey)
	end
end
function Room.turn(p)
	v9 = (v9 + p) % 360
	if v7 and v7.PrimaryPart then stand(v7, lastKey2, v7:GetAttribute("Hip") or 2) end
end
function Room.near(actual)
	v10 = actual
	v12 = from and not Motion.reduced() and { from = from, t = 0 } or nil
end
function Room.mode()
	return v
end
function Room.aim(p)
	v2 = p
end
function Room.onChange(p)
	v4[#v4 + 1] = p
end
return Room