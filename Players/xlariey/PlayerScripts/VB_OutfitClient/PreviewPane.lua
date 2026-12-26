local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_OutfitCompose = require(ReplicatedStorage:WaitForChild("VB_OutfitCompose"))
local VB_OutfitBody = require(ReplicatedStorage:WaitForChild("VB_OutfitBody"))

local LocalPlayer = Players.LocalPlayer

local PreviewPane = {}
PreviewPane.__index = PreviewPane

local v
local function getBase()
	if v then return v end
	local success, result = pcall(function()
		return Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
	end)
	if not success or typeof(result) ~= "Instance" then
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local success2
		success2, result = pcall(function() return humanoid and humanoid:GetAppliedDescription() end)
		if not success2 or typeof(result) ~= "Instance" then
			result = Instance.new("HumanoidDescription")
		end
	end
	v = result
	return result
end

function PreviewPane.new(p)
	local self = setmetatable({ yaw = 15, token = 0, inRoom = false }, PreviewPane)
	local viewportFrame = VB_UI.new("ViewportFrame", p, {
		Name = "Viewport",
		Size = UDim2.fromScale(1, 1),
		Ambient = Color3.fromRGB(150, 146, 142),
		LightColor = Color3.fromRGB(255, 244, 230),
		LightDirection = Vector3.new(-0.4, -1, 0.8),
	})
	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	camera.Parent = viewportFrame
	viewportFrame.CurrentCamera = camera
	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = viewportFrame
	self.vp = viewportFrame
	self.cam = camera
	self.world = worldModel
	self.status = VB_UI.para(p, "", "caption", {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -16, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
	})
	self:dragOn(viewportFrame)
	return self
end

function PreviewPane:dragOn(viewportFrame)
	local v2
	viewportFrame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			v2 = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not v2 then return end
		local v3 = v2.UserInputType == Enum.UserInputType.Touch and input == v2
			or v2.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if v3 then self:rotate(input.Delta.X * 0.7) end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			v2
			and (
				input == v2
				or v2.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			v2 = nil
		end
	end)
end

function PreviewPane:setStatus(text, p)
	if self.inRoom then
		if p then VB_UI.toast(text, "bad") end
		return
	end
	self.status.Text = text or ""
	self.status.Visible = text ~= nil
end

function PreviewPane:place(inRoom)
	self.inRoom = inRoom
	if inRoom then
		self.status.Visible = false
		if self.model then self.model.Parent = nil end
		VB_UI.room.wear(self.model)
	elseif self.model then
		self.model.Parent = self.world
		self:frame()
		self:applyYaw()
	end
end

function PreviewPane:frame()
	local model = self.model
	if not model then return end
	local cframe, size = model:GetBoundingBox()
	local v2 = cframe.Position
	local v3 = math.clamp(math.max(size.Y, size.X * 0.9), 4.5, 10)
	if self.zoom == "face" then
		local head = model:FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			v2 = head.Position + Vector3.new(0, 0.15, 0)
			v3 = math.clamp(head.Size.Y * 3.2, 2.4, 4.5)
		end
	end
	local v4 = v3 * 0.5 / math.tan(math.rad(self.cam.FieldOfView * 0.5)) * 1.12
	self.cam.CFrame = CFrame.lookAt(v2 + Vector3.new(0, 0, -v4), v2)
end

function PreviewPane:setZoom(zoom)
	zoom = zoom == "face" and "face" or "full"
	if self.zoom == zoom then return end
	self.zoom = zoom
	if self.inRoom then
		VB_UI.room.near(zoom == "face")
	else
		self:frame()
	end
end

function PreviewPane:applyYaw()
	if self.model then self.model:PivotTo(CFrame.Angles(0, math.rad(self.yaw), 0)) end
end

function PreviewPane:rotate(p)
	if self.inRoom then
		VB_UI.room.turn(p)
		return
	end
	self.yaw = (self.yaw + p) % 360
	self:applyYaw()
end

function PreviewPane:swap(model, list)
	if self.model then self.model:Destroy() end
	self.model = model
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	if self.inRoom then
		VB_UI.room.wear(model)
		return
	end
	model:PivotTo(CFrame.new(0, 0, 0))
	model.Parent = self.world
	self:frame()
	self:applyYaw()

	local flag = false
	for _, item in ipairs(list) do
		if item.kind == "anims" and item.fields and item.fields.IdleAnimation then flag = true end
	end
	local animation
	local animate = model:FindFirstChild("Animate")
	local idle = animate and animate:FindFirstChild("idle")
	if idle then animation = idle:FindFirstChildWhichIsA("Animation") end
	if flag and animation and animation.AnimationId ~= "" and humanoid then
		task.spawn(function()
			pcall(function()
				local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
				local animation2 = Instance.new("Animation")
				animation2.AnimationId = animation.AnimationId
				local track = animator:LoadAnimation(animation2)
				track.Looped = true
				track:Play()
			end)
		end)
	end
end

function PreviewPane:show(p, p2, p3)
	self.token += 1
	local token = self.token
	self:setStatus("Updating...")
	task.delay(0.25, function()
		if token ~= self.token then return end

		local success
		local result

		for _ = 1, 2 do
			success, result = pcall(function()
				local base = getBase()
				local v2 = p == "blank" and VB_OutfitCompose.blank(base) or base
				local v3 = VB_OutfitCompose.build(v2, p2)
				v3 = VB_OutfitBody.applyCopy(v3, p3)
				return Players:CreateHumanoidModelFromDescriptionAsync(
					v3,
					Enum.HumanoidRigType.R15,
					Enum.AssetTypeVerification.Always
				)
			end)

			if success and result or token ~= self.token then
				break
			end
			task.wait(1)
		end
		if token ~= self.token then
			if success and result then result:Destroy() end
			return
		end
		if not (success and result) then
			self:setStatus("Preview unavailable. Try again.", true)
			return
		end
		self:swap(result, p2)
		self:setStatus(nil)
	end)
end

PreviewPane.getBase = getBase

return PreviewPane