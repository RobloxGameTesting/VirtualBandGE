local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")
local RunService = game:GetService("RunService")

local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))
local UIAnimations = require(script.Parent.UIAnimations)

local SkinPreview = {}

local cframe = CFrame.Angles(0, 0, math.rad(16))

local cframe2 = CFrame.Angles(0, 0, math.pi)
local cframe3 = CFrame.Angles(0, 0, 0)

local v = {}
local skinIdSet = {}
local ContentProvider = game:GetService("ContentProvider")
local v2 = {}
local set = {}
local flag = false

local function warmTextures(model)
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("MeshPart") and part.Transparency < 0.99 then
			local surfaceAppearance = part:FindFirstChildOfClass("SurfaceAppearance")
			local uri = surfaceAppearance and surfaceAppearance.ColorMapContent.Uri or part.TextureID
			if uri ~= "" and not set[uri] then
				v2[uri] = true
			end
		end
	end
	if flag or not next(v2) then return end
	flag = true
	task.defer(function()
		while next(v2) do
			local v3 = {}
			for k in pairs(v2) do
				v2[k] = nil
				if set[k] then
					continue
				end
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.Image = k
				v3[#v3 + 1] = imageLabel
				if #v3 == 16 then
					break
				end
			end
			if #v3 > 0 then
				pcall(function()
					ContentProvider:PreloadAsync(v3, function(key, p)
						if p == Enum.AssetFetchStatus.Success then
							set[key] = true
						end
					end)
				end)
				for _, v4 in ipairs(v3) do
					v4:Destroy()
				end
			end
			task.wait()
		end
		flag = false
	end)
end

local function strip(instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Sound")
			or descendant:IsA("JointInstance")
			or descendant:IsA("WeldConstraint")
			or descendant:IsA("ClickDetector")
			or descendant:IsA("ProximityPrompt")
			or descendant:IsA("Humanoid")
		then
			descendant:Destroy()
		end
	end
end

local function dropInvisible(instance)
	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency >= 1 and not part:FindFirstChildWhichIsA("BasePart", true) then
			part:Destroy()
		end
	end
end

local function placeholder()
	local model = Instance.new("Model")
	local function part(size, cframe4, color) -- 3 equivalent calls inferred from this helper
		local part2 = Instance.new("Part")
		part2.Size = size
		part2.CFrame = cframe4
		part2.Color = color
		part2.Material = Enum.Material.SmoothPlastic
		part2.Anchored = true
		part2.CanCollide = false
		part2.Parent = model
	end
	local color = Color3.fromRGB(110, 110, 125)
	part(Vector3.new(1.8, 2.2, 0.3), CFrame.new(-1.6, 0, 0), color) -- inferred equivalent call
	part(Vector3.new(3.6, 0.34, 0.2), CFrame.new(1.1, 0, 0), color) -- inferred equivalent call
	part(Vector3.new(0.9, 0.5, 0.18), CFrame.new(3.3, 0, 0), color) -- inferred equivalent call
	return model
end

local function buildTemplate(data)
	local instrumentType = data.InstrumentType
	local model
	if data.UseBuiltInModel then
		model = StarterPack:FindFirstChild(instrumentType == "bass" and "Bass" or "Guitar")
	else
		model = VB_SkinCatalog.findModel(data)
	end

	local v3, worldPivot
	local v4, v5, v6, v7, v8
	if model then
		if model:IsA("Model") then
			v3 = model:Clone()
		else
			v3 = Instance.new("Model")

			local clone = model:Clone()
			if clone:IsA("BasePart") then
				clone.Parent = v3
			else
				for _, child in ipairs(clone:GetChildren()) do
					child.Parent = v3
				end
				clone:Destroy()
			end
		end

		local handle = v3:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") then
			for _, weld in ipairs(v3:GetDescendants()) do
				if weld:IsA("Weld") and weld.Part0 == handle and weld.Part1 then
					weld.Part1.CFrame = handle.CFrame * weld.C0 * weld.C1:Inverse()
				end
			end
			worldPivot = handle.CFrame
		end
		local body = data.Facing and v3:FindFirstChild("Body", true)
		if body then
			worldPivot = body.CFrame * data.Facing
			v3.PrimaryPart = nil
		end
		local function at(childName) -- 9 equivalent calls inferred from this helper
			local part = v3:FindFirstChild(childName, true)
			return part and part:IsA("BasePart") and part.Position or nil
		end

		v8 = at("VB_Nut") ~= nil and at("VB_Bridge") ~= nil -- inferred equivalent call
		v4 = at("VB_Nut") or at("Headstock") or at("Tuners") -- inferred equivalent call
		v5 = at("VB_Bridge") -- inferred equivalent call
		v6 = at("Strings") or at("BStr1") -- inferred equivalent call
		v7 = at("Body") -- inferred equivalent call

		strip(v3)
		if data.Paint then
			for _, descendant in ipairs(v3:GetDescendants()) do
				VB_SkinCatalog.paintPart(descendant, data.Paint)
			end
		end
		dropInvisible(v3)
		local flag2 = false
		for _, part in ipairs(v3:GetDescendants()) do
			if part:IsA("BasePart") then
				flag2 = true
				part.Anchored = true
				part.CanCollide = false
				part.CanTouch = false
				part.CastShadow = false
			end
		end
		if not flag2 then
			v3:Destroy()
			v3 = nil
		end
	end

	if not v3 then
		if not skinIdSet[data.SkinId] then
			skinIdSet[data.SkinId] = true
			warn(("[VB Shop] no 3D model for skin '%s': showing a placeholder (expected '%s' in ReplicatedStorage > %s)"):format(
				data.SkinId,
				tostring(data.Model),
				VB_SkinCatalog.MODEL_FOLDER
			))
		end
		return { model = placeholder(), placeholder = true }
	end

	if not worldPivot then
		local cframe4, size = v3:GetBoundingBox()
		model = {
			{ cframe4.RightVector, size.X },
			{ cframe4.UpVector, size.Y },
			{ cframe4.LookVector, size.Z },
		}
		table.sort(model, function(a, b): boolean return a[2] > b[2] end)
		local v9 = model[1][1]
		local vector = model[3][1]
		if instrumentType ~= "sax" and instrumentType ~= "sticks" then
			if v4 and (v4 - (v5 or cframe4.Position)):Dot(v9) < 0 then v9 = -v9 end
			if v6 and v7 and (v6 - v7):Dot(vector) < 0 then vector = -vector end
		end
		local cframe5 = CFrame.fromMatrix(cframe4.Position, v9, vector:Cross(v9), vector)
		worldPivot = cframe5
			* (v8 and CFrame.identity or instrumentType == "bass" and cframe2 or cframe3)
			* CFrame.Angles(0, 0, math.rad(data.TweakZDeg or 0))
	end
	v3.WorldPivot = worldPivot
	v3:PivotTo(CFrame.new())
	if instrumentType ~= "sticks" then
		local boundingBox = v3:GetBoundingBox()
		local total = 0
		local total2 = 0
		for _, part in ipairs(v3:GetDescendants()) do
			if part:IsA("BasePart") then
				local v9 = part.Size.X * part.Size.Y * part.Size.Z
				total += part.Position.X * v9
				total2 += v9
			end
		end
		if total2 > 0 and total / total2 > boundingBox.Position.X then
			v3.WorldPivot = CFrame.new(boundingBox.Position)
			v3:PivotTo(CFrame.new(boundingBox.Position) * CFrame.Angles(0, 0, math.pi))
		end
	end
	local boundingBox = v3:GetBoundingBox()
	v3.WorldPivot = CFrame.new(boundingBox.Position)
	v3:PivotTo(CFrame.new())
	if instrumentType == "sticks" then
		local tip = v3:FindFirstChild("Tip", true) or v3:FindFirstChild("Blade", true)
		local v9 = if tip and tip:IsA("BasePart") and tip.Position.X < 0 then math.pi else 0
		local _, size = v3:GetBoundingBox()
		local clone = v3:Clone()
		v3:PivotTo(CFrame.Angles(0, 0, math.rad(58) + v9))
		clone:PivotTo(CFrame.new(0, 0, -size.Z * 1.2) * CFrame.Angles(0, 0, math.rad(122) + v9))
		local model2 = Instance.new("Model")
		v3.Parent = model2
		clone.Parent = model2
		local boundingBox2 = model2:GetBoundingBox()
		model2.WorldPivot = CFrame.new(boundingBox2.Position)
		model2:PivotTo(CFrame.new())
		v3 = model2
	end
	return { model = v3, placeholder = false, kind = instrumentType }
end

local function templateFor(data) -- 3 equivalent calls inferred from this helper
	local v3 = v[data.SkinId]
	if not v3 then
		v3 = buildTemplate(data)
		if not v3.placeholder then warmTextures(v3.model) end
		v[data.SkinId] = v3
	end
	return v3
end

function SkinPreview.stageCopies(p)
	local v3 = templateFor(p) -- inferred equivalent call
	if v3.placeholder then return end
	if v3.kind == "sax" then return v3.model:Clone() end
	if v3.kind == "sticks" then
		local clone = v3.model:FindFirstChildOfClass("Model"):Clone()
		clone:PivotTo(CFrame.new())
		local tip = clone:FindFirstChild("Tip", true) or clone:FindFirstChild("Blade", true)
		local v4 = tip and tip:IsA("BasePart") and tip.Position.X < 0
		clone:ScaleTo(clone:GetScale() * 2.28 / math.max(0.01, clone:GetExtentsSize().X))
		return clone, clone:Clone(), v4
	else
		local clone = v3.model:Clone()
		clone:PivotTo(CFrame.new())
		clone:ScaleTo(clone:GetScale() * (v3.kind == "bass" and 5.65 or 5.1) / math.max(0.01, clone:GetExtentsSize().X))
		return clone
	end
end
function SkinPreview.copy(p, p2)
	local clone = templateFor(p).model:Clone() -- inferred equivalent call
	clone:PivotTo(CFrame.new())
	local extentsSize = clone:GetExtentsSize()
	clone:ScaleTo(clone:GetScale() * p2 / math.max(0.01, extentsSize.X, extentsSize.Y, extentsSize.Z))
	for _, part in ipairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then part.CanQuery = false end
	end
	return clone
end
local class = {}
class.__index = class

local function configure(parent) -- 1 equivalent call inferred from this helper
	parent.BackgroundTransparency = 1
	parent.Ambient = Color3.fromRGB(170, 170, 180)
	parent.LightColor = Color3.fromRGB(255, 255, 255)
	parent.LightDirection = Vector3.new(-0.5, -0.8, -0.9)
end

function SkinPreview:newScene()
	configure(self) -- inferred equivalent call
	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = self
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.Parent = self
	self.CurrentCamera = camera
	local object = setmetatable(
		{ vp = self, world = worldModel, cam = camera, model = nil, radius = 2, yaw = math.rad(-18), rate = 0 },
		class
	)
	object.sizeConn = self:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		object:frame()
	end)
	return object
end

local function frameSax(data, p)
	local model = data.model
	local body = model.Body
	local VB_Frame = body:FindFirstChild("VB_Frame")
	local worldCFrame = VB_Frame and VB_Frame.WorldCFrame or body.CFrame
	local cframe4 = CFrame.fromMatrix(Vector3.new(0, 0, 0), Vector3.new(1, 0, 0), -Vector3.new(0, 1, 0))
	local cframe5 = CFrame.Angles(0, math.rad(-10), 0) * CFrame.Angles(math.rad(p >= 1.45 and 12 or 8), 0, 0)
	local cframe6 = CFrame.Angles(0, 0, math.rad(p >= 1.45 and 2 or p < 0.8 and 82 or 42))
	model:PivotTo(cframe6 * cframe5 * cframe4 * (worldCFrame.Rotation + body.Position):ToObjectSpace(model:GetPivot()))

	local v3 = math.tan(math.rad(data.cam.FieldOfView / 2)) * 0.88
	local v4 = v3 * p
	local maxValue = -math.huge
	local maxValue2 = -math.huge
	local maxValue3 = -math.huge
	local maxValue4 = -math.huge
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local v5 = part.Size * 0.5
			local cframe7 = part.CFrame
			for i = -1, 1, 2 do
				for j = -1, 1, 2 do
					for k = -1, 1, 2 do
						local v6 = cframe7 * (v5 * Vector3.new(i, j, k))
						maxValue = math.max(maxValue, -v6.X + v6.Z * v4)
						maxValue2 = math.max(maxValue2, v6.X + v6.Z * v4)
						maxValue3 = math.max(maxValue3, v6.Y + v6.Z * v3)
						maxValue4 = math.max(maxValue4, -v6.Y + v6.Z * v3)
					end
				end
			end
		end
	end
	local z = math.max((maxValue + maxValue2) / (2 * v4), (maxValue3 + maxValue4) / (v3 * 2))
	data.cam.CFrame = CFrame.new((maxValue2 - maxValue) / 2, (maxValue3 - maxValue4) / 2, z)
end

function class:frame()
	local absoluteSize = self.vp.AbsoluteSize
	if absoluteSize.X < 2 or absoluteSize.Y < 2 then return end
	if self.saxCard and self.model then return frameSax(self, absoluteSize.X / absoluteSize.Y) end

	local v3 = math.atan(0.2679491924311227 * (absoluteSize.X / absoluteSize.Y))
	local v4 = self.radius / math.tan(math.min(math.rad(15), v3)) * 1.08 / (self.zoom or 1)
	local vector3 = Vector3.new((self.shiftX or 0) * self.radius, (self.shiftY or 0) * self.radius, 0)
	self.cam.CFrame = CFrame.lookAt(vector3 + Vector3.new(0, 0, v4), vector3)
end

local function pose(data) -- 3 equivalent calls inferred from this helper
	if data.model then
		data.model:PivotTo(CFrame.Angles(0, data.yaw, 0) * (data.flat and CFrame.new() or data.tilt or cframe))
	end
end

function class:show(p, p2)
	if self.skinId == p.SkinId and self.model then return end
	if self.model then self.model:Destroy() end

	local v3 = templateFor(p) -- inferred equivalent call
	self.model = v3.model:Clone()
	self.skinId = p.SkinId
	self.placeholder = v3.placeholder
	self.flat = false
	local _, size = self.model:GetBoundingBox()
	self.radius = size.Magnitude / 2
	self.yaw = math.rad(-18)
	self.model.Parent = self.world
	pose(self) -- inferred equivalent call

	self:frame()
	if p2 then
		self.vp.ImageTransparency = 0.7
		UIAnimations.play(self.vp, UIAnimations.MED, { ImageTransparency = 0 })
	end
end

function class:setRotating(rotating)
	if rotating and not self.conn and self.model then
		self.rate = 0
		self.conn = RunService.RenderStepped:Connect(function(dt)
			dt = math.min(dt, 0.1)
			self.rate = math.min(1, self.rate + dt / 0.4)
			self.yaw += math.rad(48) * self.rate * dt
			pose(self) -- inferred equivalent call
		end)
	elseif not rotating and self.conn then
		self.conn:Disconnect()
		self.conn = nil
	end
end

function class:clear()
	self:setRotating(false)
	if self.model then
		self.model:Destroy()
		self.model = nil
	end
	self.skinId = nil
end

function class:destroy()
	self:clear()
	if self.sizeConn then self.sizeConn:Disconnect() end
	self.world:Destroy()
	self.cam:Destroy()
end

function SkinPreview:still(p, data)
	local scene = SkinPreview.newScene(self)
	scene:show(p, false)
	for _, part in ipairs(scene.model:GetDescendants()) do
		if part:IsA("BasePart") and (part.Name == "Strings" or part.Name:match("^BStr%d")) then
			part.Transparency = 1
		end
	end
	scene.yaw = math.rad(data and data.yaw or -28)
	if p.InstrumentType == "sax" and not p.Facing and not scene.placeholder and scene.model:FindFirstChild("Body") then
		scene.saxCard = true
		scene.cam.FieldOfView = 20
		self.Ambient = Color3.fromRGB(112, 103, 99)
		self.LightColor = Color3.fromRGB(255, 238, 206)
		self.LightDirection = Vector3.new(0.45, -0.85, -0.65)
	else
		if data and data.tilt then scene.tilt = CFrame.Angles(0, 0, math.rad(data.tilt)) end
		if data then
			scene.zoom, scene.shiftX, scene.shiftY = data.zoom, data.shiftX, data.shiftY
		end

		pose(scene) -- inferred equivalent call
	end

	scene:frame()
	return scene
end

return SkinPreview