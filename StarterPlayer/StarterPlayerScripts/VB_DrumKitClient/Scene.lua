local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumKitBuilder = require(ReplicatedStorage:WaitForChild("VB_DrumKitBuilder"))
local KitState = require(script.Parent.KitState)
local Ui = require(script.Parent.Ui)
local Sound = require(script.Parent.Sound)
local Thumbs = require(script.Parent.Thumbs)

local Scene = { playing = false, snap = true }

local rad = math.rad
local clamp = math.clamp

local v, viewportFrame, camera, worldModel, kit, selection, v2
local valuesByKey = {}
local valuesByKey2 = {}
local textButtons = {}
local v3 = { yaw = 2.641592653589793, pitch = math.rad(20), dist = 17, at = Vector3.new(0, 3, -2) }
local v4 = { yaw = v3.yaw, pitch = v3.pitch, dist = v3.dist, at = v3.at }

local function half() -- 4 equivalent calls inferred from this helper
	local absoluteSize = viewportFrame.AbsoluteSize
	return absoluteSize.X / 2, absoluteSize.Y / 2, absoluteSize.Y / 2 / 0.36397023426620234
end
local function toRay(p) -- 2 equivalent calls inferred from this helper
	local v5, v6, v7 = half() -- inferred equivalent call
	local absolutePosition = viewportFrame.AbsolutePosition
	return
		camera.CFrame.Position,
		camera.CFrame:VectorToWorldSpace(Vector3.new(
			(p.X - absolutePosition.X - v5) / v7,
			-(p.Y - absolutePosition.Y - v6) / v7,
			-1
		)).Unit
end
local function toScreen(p): nil | Vector2
	local pointToObjectSpace = camera.CFrame:PointToObjectSpace(p)
	if pointToObjectSpace.Z > -0.3 then return nil end

	local v5, v6, v7 = half() -- inferred equivalent call
	return Vector2.new(
		v5 + pointToObjectSpace.X / -pointToObjectSpace.Z * v7,
		v6 - pointToObjectSpace.Y / -pointToObjectSpace.Z * v7
	)
end
function Scene.view(p)
	if p == "front" then
		v3.yaw = math.pi
		v3.pitch = math.rad(6)
		v3.dist = 17
		v3.at = Vector3.new(0, 3.4, -2)
	elseif p == "drummer" then
		v3.yaw = 0
		v3.pitch = math.rad(26)
		v3.dist = 9.5
		v3.at = Vector3.new(0, 4, -3)
	elseif p == "top" then
		v3.yaw = 0
		v3.pitch = math.rad(88)
		v3.dist = 19
		v3.at = Vector3.new(0, 2, -1.8)
	else
		v3.yaw = 2.641592653589793
		v3.pitch = math.rad(20)
		v3.dist = 17
		v3.at = Vector3.new(0, 3, -2)
	end
	v4.yaw = v3.yaw + (v4.yaw - v3.yaw + math.pi) % (2 * math.pi) - math.pi
end
local function drawCamera(dt)
	local v5 = 1 - math.exp(-dt * 16)
	v4.yaw += (v3.yaw - v4.yaw) * v5
	v4.pitch += (v3.pitch - v4.pitch) * v5
	v4.dist += (v3.dist - v4.dist) * v5
	v4.at = v4.at:Lerp(v3.at, v5)
	local absoluteSize = viewportFrame.AbsoluteSize
	local v6 = absoluteSize.Y > 0 and clamp(1.25 / (absoluteSize.X / absoluteSize.Y), 1, 2) or 1
	camera.CFrame = CFrame.new(v4.at)
		* CFrame.Angles(0, v4.yaw, 0)
		* CFrame.Angles(-v4.pitch, 0, 0)
		* CFrame.new(0, 0, v4.dist * v6)
end

local function part(parent, size, cframe, color, transparency, p) -- 10 equivalent calls inferred from this helper
	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanTouch = false
	part2.CanQuery = false
	part2.CastShadow = false
	local material = p or Enum.Material.SmoothPlastic
	part2.Size = size
	part2.CFrame = cframe
	part2.Color = color
	part2.Transparency = transparency or 0
	part2.Material = material
	part2.Parent = parent
	return part2
end
local figure
local function room()
	local room2 = Instance.new("Folder")
	room2.Name = "Room"
	room2.Parent = worldModel
	local cframe = CFrame.new(0, -0.08, -1.5)
	local color, v5, v6 = Color3.fromRGB(38, 28, 27)
	part(room2, Vector3.new(22, 0.1, 19), cframe, color, v5, v6) -- inferred equivalent call
	local color2 = Color3.fromRGB(78, 58, 50)
	for i = -10, 10, 2 do
		part(room2, Vector3.new(0.035, 0.02, 19), CFrame.new(i, -0.02, -1.5), color2) -- inferred equivalent call
	end

	for i = -10, 6, 2 do
		part(room2, Vector3.new(22, 0.02, 0.035), CFrame.new(0, -0.02, i), color2) -- inferred equivalent call
	end
	for i = 1, 40 do
		part( -- inferred equivalent call
			room2,
			Vector3.new(0.40903535, 0.03, 0.09),
			CFrame.Angles(0, i / 40 * 2 * math.pi, 0) * CFrame.new(0, 0, 4.2),
			Ui.C.amber,
			0.15,
			Enum.Material.Neon
		)
	end
	figure = Instance.new("Folder")
	figure.Name = "Figure"
	figure.Parent = room2
	local color3 = Color3.fromRGB(150, 160, 185)
	part(figure, Vector3.new(2, 2, 1), CFrame.new(0, 3.75, 0.1), color3, 0.55) -- inferred equivalent call
	local part2 = part(figure, Vector3.new(1.15, 1.15, 1.15), CFrame.new(0, 5.35, 0.1), color3, 0.55) -- inferred equivalent call
	part2.Shape = Enum.PartType.Ball
	for _, v7 in ipairs({ -1, 1 }) do
		part( -- inferred equivalent call
			figure,
			Vector3.new(0.85, 0.85, 1.9),
			CFrame.new(v7 * 0.7, 2.5, -0.9) * CFrame.Angles(0, -v7 * 0.3, 0),
			color3,
			0.55
		)
		part(figure, Vector3.new(0.75, 2.2, 0.75), CFrame.new(v7 * 1, 1.15, -1.75), color3, 0.55) -- inferred equivalent call
		part( -- inferred equivalent call
			figure,
			Vector3.new(0.6, 0.6, 1.7),
			CFrame.new(v7 * 1.35, 4, -0.7) * CFrame.Angles(0.35, 0, 0),
			color3,
			0.55
		)
	end
end
function Scene.showFigure(p)
	figure.Parent = p and worldModel.Room or nil
end

local function solid(instance)
	for _, part2 in ipairs(instance:GetDescendants()) do
		if part2:IsA("BasePart") then part2.CanQuery = true end
	end
end
local function body(instance) -- 2 equivalent calls inferred from this helper
	return instance:FindFirstChild("Plate") or instance:FindFirstChild("Hi Hat") or instance:FindFirstChild("Body")
end
local function drawBox()
	local selected = KitState.selected()
	local v5 = selected and valuesByKey[selected.u]
	local v6 = v5 and body(v5) -- inferred equivalent call
	selection.Parent = v6 and not Scene.playing and worldModel or nil
	if not selection.Parent then return end
	if not v6:FindFirstChildWhichIsA("BasePart", true) then v6 = v5 end
	local cframe = VB_DrumKitBuilder.cframe(selected)
	local v7 = Vector3.new(1, 1, 1) * math.huge
	local v8 = Vector3.new(1, 1, 1) * -math.huge
	for _, part2 in ipairs(v6:GetDescendants()) do
		if part2:IsA("BasePart") and part2.Transparency < 1 then
			local objectSpace = cframe:ToObjectSpace(part2.CFrame)
			local halfSize = part2.Size / 2
			local xVector = objectSpace.XVector
			local yVector = objectSpace.YVector
			local zVector = objectSpace.ZVector
			local vector3 = Vector3.new(
				math.abs(xVector.X) * halfSize.X + math.abs(yVector.X) * halfSize.Y + math.abs(zVector.X) * halfSize.Z,
				math.abs(xVector.Y) * halfSize.X + math.abs(yVector.Y) * halfSize.Y + math.abs(zVector.Y) * halfSize.Z,
				math.abs(xVector.Z) * halfSize.X + math.abs(yVector.Z) * halfSize.Y + math.abs(zVector.Z) * halfSize.Z
			)
			v7 = v7:Min(objectSpace.Position - vector3)
			v8 = v8:Max(objectSpace.Position + vector3)
		end
	end
	if v7.X > v8.X then
		selection.Parent = nil
		return
	end
	local midpoint = (v7 + v8) / 2
	local v9 = v8 - v7 + Vector3.new(0.16, 0.16, 0.16)
	local count = 0
	for i = 1, 3 do
		for j = -1, 1, 2 do
			for k = -1, 1, 2 do
				count += 1
				local v10 = selection:GetChildren()[count]
				local x = 0.03
				local vector3 = i == 1 and Vector3.new(0, j * v9.Y, k * v9.Z)
					or i == 2 and Vector3.new(j * v9.X, 0, k * v9.Z)
					or Vector3.new(j * v9.X, k * v9.Y, 0)
				v10.Size = i == 1 and Vector3.new(v9.X, x, x)
					or i == 2 and Vector3.new(x, v9.Y, x)
					or Vector3.new(x, x, v9.Z)
				v10.CFrame = cframe * CFrame.new(midpoint + vector3 / 2)
			end
		end
	end
	Scene.corners = {}

	for i = -1, 1, 2 do
		for j = -1, 1, 2 do
			table.insert(Scene.corners, cframe * (midpoint + v9 * Vector3.new(i, j, -1) / 2))
			table.insert(Scene.corners, cframe * (midpoint + v9 * Vector3.new(i, j, 1) / 2))
		end
	end
end

function Scene.sync(p)
	if not (worldModel and KitState.kit) then return end
	table.clear(valuesByKey2)
	local uSet = {}
	for _, child in ipairs(KitState.kit.c) do
		uSet[child.u] = true
		if not p or p == child.u then
			local v5 = valuesByKey[child.u]
			local v6 = v5 and VB_DrumKits.MODEL[child.m] and VB_DrumKitBuilder.refresh(v5, child, KitState.kit)
				or VB_DrumKitBuilder.component(child, KitState.kit)
			if v6 then
				v6.Parent = kit
				solid(v6)
			end
			valuesByKey[child.u] = v6
		end
	end
	if not p then
		for k, v5 in pairs(valuesByKey) do
			if not uSet[k] then
				v5:Destroy()
				valuesByKey[k] = nil
			end
		end
	end
	drawBox()
end
local function clearKit() -- 1 equivalent call inferred from this helper
	for _, v5 in pairs(valuesByKey) do
		v5:Destroy()
	end
	table.clear(valuesByKey)
	table.clear(valuesByKey2)
end

function Scene.hit(node)
	Sound.slot(node, KitState.kit)
	local u = node.c.u
	local v5 = valuesByKey[u]
	local body2 = v5 and body(v5) -- inferred equivalent call
	if not body2 then return end
	local v6 = valuesByKey2[u]
	if v6 then body2:PivotTo(v6.base) end
	valuesByKey2[u] = {
		t = 0,
		base = body2:GetPivot(),
		body = body2,
		cym = body2.Name ~= "Body",
		big = if node.name == "BELL" then 0.4 else 1,
	}
	if Scene.onHit then Scene.onHit(node) end
end
local function swing(dt)
	for k, v5 in pairs(valuesByKey2) do
		v5.t += dt
		local v6 = if v5.cym then 1.3 else 0.16
		if v6 <= v5.t or not v5.body.Parent then
			if v5.body.Parent then v5.body:PivotTo(v5.base) end
			valuesByKey2[k] = nil
		elseif v5.cym then
			v5.body:PivotTo(v5.base * CFrame.Angles(math.sin(v5.t * 15) * 0.16 * v5.big * (1 - v5.t / v6) ^ 2, 0, 0))
		else
			v5.body:PivotTo(v5.base * CFrame.new(0, -math.sin(v5.t / v6 * math.pi) * 0.06, 0))
		end
	end
end

local function pick(position)
	local position2, unit = toRay(position) -- inferred equivalent call
	local raycastParams = RaycastParams.new()
	local filterDescendantsInstances = { kit }
	local include = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	raycastParams.FilterType = include
	local raycastResult = worldModel:Raycast(position2, unit * 200, raycastParams)
	local instance = raycastResult and raycastResult.Instance
	while instance and instance.Parent ~= kit do
		instance = instance.Parent
	end
	if instance then return instance:GetAttribute("U"), raycastResult.Position end
	local v5
	local v6 = if Ui.touch then 26 else 12
	for _, child in ipairs(KitState.kit.c) do
		local v7 = VB_DrumKits.MODEL[child.m] and toScreen(VB_DrumKitBuilder.cframe(child).Position)
		local magnitude = v7 and (v7 + viewportFrame.AbsolutePosition - Vector2.new(position.X, position.Y)).Magnitude

		if not (magnitude and magnitude < v6) then
			continue
		end

		v5 = child
		v6 = magnitude
	end
	if v5 then return v5.u, VB_DrumKitBuilder.cframe(v5).Position end
end
local function slotAt(p, p2)
	local v5, v6
	for _, v7 in ipairs(VB_DrumKits.slots(KitState.kit)) do
		if v7.c.u == p then
			if v7.art == 1 then
				v5 = v7
			elseif v7.art == 2 then
				v6 = v7
			end
		end
	end
	if not (v6 and p2) then return v5 end
	local pointToObjectSpace = VB_DrumKitBuilder.cframe(v5.c):PointToObjectSpace(p2)
	local v7 = Vector2.new(pointToObjectSpace.X, pointToObjectSpace.Z).Magnitude / VB_DrumKitBuilder.size(v5.c)
	if v6.name == "BELL" and v7 < 0.28 or v6.name == "RIM" and v7 > 0.86 then return v6 end
	return v5
end

local function snapTo(p, p2) -- 3 equivalent calls inferred from this helper
	return Scene.snap and math.floor(p / p2 + 0.5) * p2 or math.floor(p * 100 + 0.5) / 100
end
function Scene.place(p, p2, p3, p4)
	local p5 = p.p
	local p6 = p.p
	local p7 = p.p
	local v5 = clamp(snapTo(p2, 0.1), VB_DrumKits.BOX.x[1], VB_DrumKits.BOX.x[2]) -- inferred equivalent call
	local v6 = clamp(snapTo(p3, 0.1), VB_DrumKits.BOX.y[1], VB_DrumKits.BOX.y[2]) -- inferred equivalent call
	local v7 = clamp(snapTo(p4, 0.1), VB_DrumKits.BOX.z[1], VB_DrumKits.BOX.z[2]) -- inferred equivalent call
	p5[1] = v5
	p6[2] = v6
	p7[3] = v7
end
local function turnTo(p, key, p2) -- 2 equivalent calls inferred from this helper
	p2 = Scene.snap and math.floor(p2 / 5 + 0.5) * 5 or math.floor(p2 * 2 + 0.5) / 2
	p.r[key] = (p2 + 180) % 360 - 180
end

local v5
local v6 = {}
local v7 = { t = 0 }
local function floorPoint(x, y, p)
	local position, vector = toRay(x) -- inferred equivalent call
	if math.abs(vector.Y) > 0.16 then
		local v8 = (y - position.Y) / vector.Y
		if v8 > 0 and v8 < 90 then return position + vector * v8 end
	end
	local unit = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z).Unit
	local v8 = (Vector3.new(p.p[1], y, p.p[3]) - position):Dot(unit) / vector:Dot(unit)
	local rightVector = camera.CFrame.RightVector
	local v9 = position + vector * v8
	local dot = (v9 - Vector3.new(p.p[1], y, p.p[3])):Dot(rightVector)
	return Vector3.new(p.p[1], y, p.p[3]) + Vector3.new(rightVector.X, 0, rightVector.Z) * dot
end
local function hold(kind, input)
	v5 = { kind = kind, input = input, from = input.Position, moved = false }
	local selected = KitState.selected()
	if selected then
		local v8 = v5
		local v9 = v5
		local v10 = v5
		local clone = table.clone(selected.p)
		local clone2 = table.clone(selected.r)
		v8.c = selected
		v9.p = clone
		v10.r = clone2
	end
	return v5
end
local function drag(position)
	local v8 = v5
	local vector2 = Vector2.new(position.X - v8.from.X, position.Y - v8.from.Y)
	if not v8.moved then
		if vector2.Magnitude < 7 then return end
		v8.moved = true
		v8.last = position
		if v8.c and v8.kind ~= "orbit" and v8.kind ~= "pan" then KitState.begin() end
	end
	local vector2_2 = Vector2.new(position.X - v8.last.X, position.Y - v8.last.Y)
	v8.last = position
	if v8.kind == "orbit" then
		v3.yaw -= vector2_2.X * 0.008
		v3.pitch = clamp(v3.pitch + vector2_2.Y * 0.008, math.rad(-8), math.rad(89))
	elseif v8.kind == "pan" then
		Scene.pan(vector2_2)
	else
		local v9 = KitState.find(v8.c.u)
		if not v9 then
			v5 = nil
			return
		end
		if v8.kind == "part" then
			local v10 = floorPoint(position, v8.y, { p = v8.p })
			Scene.place(v9, v8.p[1] + v10.X - v8.at.X, v8.p[2], v8.p[3] + v10.Z - v8.at.Z)
		elseif v8.kind == "y" then
			local _, _, v10 = half() -- inferred equivalent call

			Scene.place(
				v9,
				v8.p[1],
				v8.p[2] - vector2.Y * (camera.CFrame.Position - VB_DrumKitBuilder.cframe(v9).Position).Magnitude / v10,
				v8.p[3]
			)
		elseif v8.kind == "yaw" then
			turnTo(v9, 2, v8.r[2] + vector2.X * 0.6) -- inferred equivalent call
		elseif v8.kind == "tilt" then
			turnTo(v9, 1, v8.r[1] + vector2.Y * 0.4) -- inferred equivalent call
		end
		KitState.touched(v9.u)
	end
end
function Scene.pan(vector2)
	local _, _, v8 = half() -- inferred equivalent call
	local v9 = v4.dist / v8
	local v10 = v3.at - camera.CFrame.RightVector * vector2.X * v9 + camera.CFrame.UpVector * vector2.Y * v9
	v3.at = Vector3.new(clamp(v10.X, -9, 9), clamp(v10.Y, 0, 9), clamp(v10.Z, -10, 7))
end
function Scene.zoom(p)
	v3.dist = clamp(v3.dist * p, 4, 34)
end
local function drop()
	local v8 = v5
	v5 = nil
	if not v8 then return end
	if v8.moved then
		if v8.c and v8.kind ~= "orbit" and v8.kind ~= "pan" then KitState.commit() end
		return
	end
	if v8.kind ~= "orbit" and v8.kind ~= "part" then return end

	if Scene.playing then return end
	if v8.u and v7.u == v8.u and os.clock() - v7.t < 0.35 then
		local v9 = slotAt(v8.u, v8.point)
		if v9 then Scene.hit(v9) end
		v7 = { t = 0 }
	else
		v7 = { u = v8.u, t = os.clock() }
	end
	KitState.select(v8.u)
end

local function pressed(input)
	local userInputType = input.UserInputType
	if userInputType == Enum.UserInputType.Touch then
		v6[#v6 + 1] = input
		if #v6 == 2 then
			if v5 and v5.moved then drop() end
			v5 = nil
			local magnitude = (v6[1].Position - v6[2].Position).Magnitude
			local mid = (v6[1].Position + v6[2].Position) / 2
			v6.span = magnitude
			v6.mid = mid
			return
		elseif #v6 > 2 then
			return
		end
	else
		if userInputType == Enum.UserInputType.MouseButton2 or userInputType == Enum.UserInputType.MouseButton3 then
			hold("pan", input)
			return
		end
		if userInputType ~= Enum.UserInputType.MouseButton1 then return end
	end
	local v8, point = pick(input.Position)
	if Scene.playing and v8 then
		local v9 = slotAt(v8, point)
		if v9 then Scene.hit(v9) end
	end
	local v9 = v8 and v8 == KitState.sel and not Scene.playing
	local v10 = hold(v9 and "part" or "orbit", input)
	v10.u = v8
	v10.point = point
	if v9 then
		v10.y = point.Y
		v10.at = floorPoint(input.Position, v10.y, { p = v10.p })
	end
end

function Scene.build(p)
	v = p
	viewportFrame = Ui.new("ViewportFrame", p, {
		Name = "View",
		Size = UDim2.fromScale(1, 1),
		Active = true,
		ZIndex = 2,
	})
	Thumbs.light(viewportFrame)
	viewportFrame.LightDirection = Vector3.new(0.45, -1, 0.75)
	worldModel = Instance.new("WorldModel")
	worldModel.Parent = viewportFrame
	camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.Parent = viewportFrame
	viewportFrame.CurrentCamera = camera
	room()
	kit = Instance.new("Folder")
	kit.Name = "Kit"
	kit.Parent = worldModel
	selection = Instance.new("Folder")
	selection.Name = "Selection"
	for _ = 1, 12 do
		part(selection, Vector3.new(1, 1, 1), CFrame.new(), Ui.C.amber, nil, Enum.Material.Neon) -- inferred equivalent call
	end
	for i, v8 in ipairs({
		{ "y", "HEIGHT" },
		{ "yaw", "TURN" },
		{
			"tilt",
			"TILT",
		},
	}) do
		local textButton = Ui.new("TextButton", viewportFrame, {
			Name = v8[2], Text = v8[2], AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(
				Ui.touch and 56 or 58,
				Ui.touch and 44 or 28
			), BackgroundColor3 = Ui.C.bg, BackgroundTransparency = 0.12,
			TextColor3 = Ui.C.amber, FontFace = Ui.kit.font("body", "Bold"),
			TextSize = 14,
			Visible = false,
			ZIndex = 5,
		})
		Ui.corner(textButton, 8)
		Ui.stroke(textButton, Ui.C.amber, 0.2)
		textButton:SetAttribute("AccessibleName", "Drag to change " .. v8[2]:lower())
		textButton.InputBegan:Connect(function(input)
			if
				(
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				)
				and not v5
			then
				hold(v8[1], input)
			end
		end)
		textButtons[i] = textButton
	end
	viewportFrame.InputBegan:Connect(function(input)
		if v2 and KitState.kit then pressed(input) end
	end)
	viewportFrame.InputChanged:Connect(function(input)
		if v2 and input.UserInputType == Enum.UserInputType.MouseWheel then
			Scene.zoom(if input.Position.Z > 0 then 0.88 else 1.14)
		end
	end)
	KitState.on("kit", function(p2)
		if v2 then Scene.sync(p2) end
	end)
	KitState.on("select", function()
		if v2 then drawBox() end
	end)
end

local function placeHandles()
	local vector2
	if KitState.sel and selection.Parent and Scene.corners and not Scene.playing then
		local minX = math.huge
		local maxX = -math.huge
		local minY = math.huge
		for _, corner in ipairs(Scene.corners) do
			local v8 = toScreen(corner)
			if v8 then
				minX = math.min(minX, v8.X)
				maxX = math.max(maxX, v8.X)
				minY = math.min(minY, v8.Y)
			end
		end
		if minY < math.huge then vector2 = Vector2.new((minX + maxX) / 2, minY) end
	end
	local absoluteSize = viewportFrame.AbsoluteSize
	for i, v8 in ipairs(textButtons) do
		local visible = vector2 ~= nil
		if visible then
			visible = not v5 or not v5.moved
			if not visible then visible = v5.kind == ({ "y", "yaw", "tilt" })[i] end
		end
		v8.Visible = visible
		if vector2 then
			local v9 = v8.Size.X.Offset + 6
			v8.Position = UDim2.fromOffset(
				clamp(vector2.X, v9 * 1.5, math.max(v9 * 1.5, absoluteSize.X - v9 * 1.5)) + (i - 2) * v9,
				clamp(vector2.Y - v8.Size.Y.Offset / 2 - 8, 24, math.max(24, absoluteSize.Y - 76))
			)
		end
	end
end

function Scene.start()
	if v2 then return end
	v2 = {
		UserInputService.InputChanged:Connect(function(input)
			if #v6 == 2 and (input == v6[1] or input == v6[2]) then
				local magnitude = (v6[1].Position - v6[2].Position).Magnitude
				local mid = (v6[1].Position + v6[2].Position) / 2
				if magnitude > 1 and v6.span > 1 then
					Scene.zoom(clamp(v6.span / magnitude, 0.8, 1.25))
				end
				Scene.pan(Vector2.new(mid.X - v6.mid.X, mid.Y - v6.mid.Y))
				v6.span = magnitude
				v6.mid = mid
			elseif
				v5
				and (
					input == v5.input
					or v5.input.UserInputType ~= Enum.UserInputType.Touch
					and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			then
				drag(input.Position)
			end
		end),
		UserInputService.InputEnded:Connect(function(input)
			local index = table.find(v6, input)
			if index then table.remove(v6, index) end
			if
				v5
				and (
					input == v5.input
					or v5.input.UserInputType ~= Enum.UserInputType.Touch
					and input.UserInputType == v5.input.UserInputType
				)
			then
				drop()
			end
		end),
		UserInputService.WindowFocusReleased:Connect(function()
			table.clear(v6)
			if v5 then drop() end
		end),
		RunService.RenderStepped:Connect(function(dt)
			drawCamera(dt)
			swing(dt)
			placeHandles()
		end),
	}
	Scene.sync()
end
function Scene.stop()
	if not v2 then return end
	for _, connection in ipairs(v2) do
		connection:Disconnect()
	end
	v2 = nil
	v5 = nil
	table.clear(v6)
	Scene.playing = false
	clearKit() -- inferred equivalent call

	selection.Parent = nil
end
function Scene.refreshBox()
	drawBox()
end

return Scene