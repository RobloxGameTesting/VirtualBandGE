local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local v = flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationD")
	or flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationDGA")

local userFlag = flagUtil.getUserFlag("UserPlayerScriptsClassicThumbstickRenameUI")
local userFlag2 = flagUtil.getUserFlag("UserAbilitiesUserInterfaceC")
local userFlag3 = flagUtil.getUserFlag("UserPlayerScriptsResetDTTouchOnCreate")

local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local TransformerContext = InputContexts:WaitForChild("TransformerContext")
local ThumbstickAction = TransformerContext:WaitForChild("ThumbstickAction")

local vector2 = Vector2.new(-1, -1)

local AvatarAbilitiesInterface = require(script.Parent:WaitForChild("AvatarAbilitiesInterface"))
local v2

if v then
	v2 = AvatarAbilitiesInterface.get(Players.LocalPlayer)
end

local ActionController = require(script.Parent:WaitForChild("ActionController"))
local ClassicThumbstick = setmetatable({}, ActionController)
ClassicThumbstick.__index = ClassicThumbstick

function ClassicThumbstick.new(data)
	local self = setmetatable(ActionController.new(), ClassicThumbstick)

	self.data = data
	self.enabled = false

	self.isTouchActive = false
	self.isFollowStick = false

	self.thumbstickFrame = nil
	self.screenPos = nil
	self.stickImage = nil
	self.thumbstickSize = nil

	return self
end

local function setupThumbstickInput(state)
	for _, child in ThumbstickAction:GetChildren() do
		if child.Name == "DynamicTouchBinding" or child.Name == "ClassicTouchBinding" then
			child:Destroy()
		end
	end
	local classicTouchBinding = Instance.new("InputBinding")
	classicTouchBinding.Name = "ClassicTouchBinding"
	classicTouchBinding.KeyCode = Enum.KeyCode.TouchPosition
	classicTouchBinding.UIModifier = state.thumbstickButton
	classicTouchBinding.Parent = ThumbstickAction
end

local function enableThumbstickInput(object, flag: boolean) -- 2 equivalent calls inferred from this helper
	if flag then
		setupThumbstickInput(object)
		object.thumbstickStateChangedConn = ThumbstickAction.StateChanged:Connect(object.onStateChanged)
		ThumbstickAction.Enabled = true
	else
		ThumbstickAction.Enabled = false
		if object.thumbstickStateChangedConn then
			object.thumbstickStateChangedConn:Disconnect()
			object.thumbstickStateChangedConn = nil
		end
	end
end

function ClassicThumbstick:Enable(enabled: boolean?, p)
	if enabled == nil then
		return false
	end
	enabled = if enabled then true else false
	if self.enabled == enabled then
		return true
	end
	ActionController.Enable(self, enabled)

	self.isJumping = false

	if enabled then
		if not self.thumbstickFrame then
			self:Create(p)
		end
		if userFlag3 then
			enableThumbstickInput(self, true) -- inferred equivalent call
		else
			self.thumbstickStateChangedConn = ThumbstickAction.StateChanged:Connect(self.onStateChanged)
			ThumbstickAction.Enabled = true
		end
		self.thumbstickFrame.Visible = true
	else
		if userFlag3 then
			enableThumbstickInput(self, false) -- inferred equivalent call
		else
			ThumbstickAction.Enabled = false
			if self.thumbstickStateChangedConn then
				self.thumbstickStateChangedConn:Disconnect()
				self.thumbstickStateChangedConn = nil
			end
		end
		self.thumbstickFrame.Visible = false
		self:OnInputEnded()
	end
	self.enabled = enabled
end

function ClassicThumbstick:OnInputEnded()
	self.isTouchActive = false
	self.thumbstickFrame.Position = self.screenPos
	self.stickImage.Position = UDim2.new(
		0,
		self.thumbstickFrame.Size.X.Offset / 2 - self.thumbstickSize / 4,
		0,
		self.thumbstickFrame.Size.Y.Offset / 2 - self.thumbstickSize / 4
	)

	local classicThumbstickScriptableBinding = self.data.controlModule.actions.MoveAction:FindFirstChild("ClassicThumbstickScriptableBinding")
	if classicThumbstickScriptableBinding then
		classicThumbstickScriptableBinding:Fire(Vector2.zero)
	end

	self.isJumping = false
	self.thumbstickFrame.Position = self.screenPos
end
function ClassicThumbstick:Create(parent)
	if self.thumbstickFrame then
		ThumbstickAction.Enabled = false
		if self.thumbstickStateChangedConn then
			self.thumbstickStateChangedConn:Disconnect()
			self.thumbstickStateChangedConn = nil
		end
		self.thumbstickFrame:Destroy()
		self.thumbstickFrame = nil
		if self.absoluteSizeChangedConn then
			self.absoluteSizeChangedConn:Disconnect()
			self.absoluteSizeChangedConn = nil
		end
		if self.avatarAbilitiesEnabledChangedConn then
			self.avatarAbilitiesEnabledChangedConn:Disconnect()
			self.avatarAbilitiesEnabledChangedConn = nil
		end
	end

	self.thumbstickFrame = Instance.new("Frame")
	local thumbstickFrame = self.thumbstickFrame
	thumbstickFrame.Name = if userFlag then "ClassicThumbstickFrame" else "ThumbstickFrame"

	self.thumbstickFrame.Active = true
	self.thumbstickFrame.Visible = false
	self.thumbstickFrame.BackgroundTransparency = 1

	local outerImage = Instance.new("ImageLabel")
	outerImage.Name = "OuterImage"
	outerImage.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
	outerImage.ImageRectOffset = Vector2.new()
	outerImage.ImageRectSize = Vector2.new(220, 220)
	outerImage.BackgroundTransparency = 1
	outerImage.Position = UDim2.new(0, 0, 0, 0)

	self.stickImage = Instance.new("ImageLabel")
	self.stickImage.Name = "StickImage"
	self.stickImage.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
	self.stickImage.ImageRectOffset = Vector2.new(220, 0)
	self.stickImage.ImageRectSize = Vector2.new(111, 111)
	self.stickImage.BackgroundTransparency = 1
	self.stickImage.ZIndex = 2

	local function ResizeThumbstick()
		local v3 = math.min(parent.AbsoluteSize.X, parent.AbsoluteSize.Y)
		local v4 = v3 <= 500

		local v5 = if v then v2:isEnabled() else AvatarAbilitiesInterface.isEnabled()
		if v5 then
			local v6 = if v4 then 64 else 100
			local v7 = if v4 then 64 else 112
			self.thumbstickSize = if v4 then 72 else 120
			self.screenPos = UDim2.new(0, v6, 1, -self.thumbstickSize - v7)
		else
			self.thumbstickSize = if v4 then 70 else 120
			self.screenPos = v4 and UDim2.new(0, self.thumbstickSize / 2 - 10, 1, -self.thumbstickSize - 20)
				or UDim2.new(0, self.thumbstickSize / 2, 1, -self.thumbstickSize * 1.75)
		end

		self.thumbstickFrame.Size = UDim2.fromOffset(self.thumbstickSize, self.thumbstickSize)
		self.thumbstickFrame.Position = self.screenPos
		outerImage.Size = UDim2.fromOffset(self.thumbstickSize, self.thumbstickSize)
		self.stickImage.Size = UDim2.fromOffset(self.thumbstickSize / 2, self.thumbstickSize / 2)
		self.stickImage.Position = UDim2.new(
			0,
			self.thumbstickSize / 2 - self.thumbstickSize / 4,
			0,
			self.thumbstickSize / 2 - self.thumbstickSize / 4
		)
	end

	ResizeThumbstick()
	self.absoluteSizeChangedConn = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(ResizeThumbstick)
	if v then
		self.avatarAbilitiesEnabledChangedConn = v2:GetEnabledChangedSignal():Connect(ResizeThumbstick)
	else
		self.avatarAbilitiesEnabledChangedConn = AvatarAbilitiesInterface.GetEnabledChangedSignal()
			:Connect(ResizeThumbstick)
	end

	outerImage.Parent = self.thumbstickFrame
	self.stickImage.Parent = self.thumbstickFrame

	self.thumbstickButton = Instance.new("ImageButton")
	self.thumbstickButton.Name = "ClassicThumbstickUIModifier"
	self.thumbstickButton.BackgroundTransparency = 1
	self.thumbstickButton.ImageTransparency = 1
	self.thumbstickButton.AutoButtonColor = false
	self.thumbstickButton.Size = UDim2.fromScale(1, 1)
	self.thumbstickButton.ZIndex = self.thumbstickFrame.ZIndex
	self.thumbstickButton.Visible = true
	self.thumbstickButton.Active = false
	self.thumbstickButton.Parent = self.thumbstickFrame

	if not userFlag3 then
		local classicTouchBinding = Instance.new("InputBinding")
		classicTouchBinding.Name = "ClassicTouchBinding"
		classicTouchBinding.KeyCode = Enum.KeyCode.TouchPosition
		classicTouchBinding.UIModifier = self.thumbstickButton
		classicTouchBinding.Parent = ThumbstickAction
	end

	local vector2_2

	local function DoMove(vector2_3: Vector2)
		local v3 = vector2_3 / (self.thumbstickSize / 2)

		local magnitude = v3.magnitude
		local selected

		if magnitude < 0.05 then
			selected = Vector2.new()
		else
			selected = v3.unit * math.min(1, (magnitude - 0.05) / 0.95)
		end

		v3 = Vector2.new(selected.X, -selected.Y)
		local classicThumbstickScriptableBinding = self.data.controlModule.actions.MoveAction:FindFirstChild("ClassicThumbstickScriptableBinding")
		if classicThumbstickScriptableBinding then
			classicThumbstickScriptableBinding:Fire(v3)
		end
	end

	local function MoveStick(vector3: Vector3)
		local v3 = Vector2.new(vector3.X - vector2_2.X, vector3.Y - vector2_2.Y)
		local magnitude = v3.magnitude
		local v4 = self.thumbstickFrame.AbsoluteSize.X / 2
		if self.isFollowStick and v4 < magnitude then
			local v5 = v3.unit * v4
			if userFlag2 then
				local absolutePosition = parent.AbsolutePosition
				self.thumbstickFrame.Position = UDim2.new(
					0,
					vector3.X - absolutePosition.X - self.thumbstickFrame.AbsoluteSize.X / 2 - v5.X,
					0,
					vector3.Y - absolutePosition.Y - self.thumbstickFrame.AbsoluteSize.Y / 2 - v5.Y
				)
			else
				self.thumbstickFrame.Position = UDim2.new(
					0,
					vector3.X - self.thumbstickFrame.AbsoluteSize.X / 2 - v5.X,
					0,
					vector3.Y - self.thumbstickFrame.AbsoluteSize.Y / 2 - v5.Y
				)
			end
		else
			magnitude = math.min(magnitude, v4)
			v3 = v3.unit * magnitude
		end
		self.stickImage.Position = UDim2.new(
			0,
			v3.X + self.stickImage.AbsoluteSize.X / 2,
			0,
			v3.Y + self.stickImage.AbsoluteSize.Y / 2
		)
	end

	function self.onStateChanged(vector2_3: Vector2)
		if vector2_3 ~= vector2 then
			local min = GuiService:GetInsetArea(Enum.ScreenInsets.None).Min
			local vector3 = Vector3.new(vector2_3.X + min.X, vector2_3.Y + min.Y, 0)

			if self.isTouchActive then
				vector2_2 = Vector2.new(
					self.thumbstickFrame.AbsolutePosition.X + self.thumbstickFrame.AbsoluteSize.X / 2,
					self.thumbstickFrame.AbsolutePosition.Y + self.thumbstickFrame.AbsoluteSize.Y / 2
				)
				local vector2_4 = Vector2.new(vector3.X - vector2_2.X, vector3.Y - vector2_2.Y)
				DoMove(vector2_4)
				MoveStick(vector3)
			else
				self.isTouchActive = true
				if userFlag2 then
					local absolutePosition = parent.AbsolutePosition
					self.thumbstickFrame.Position = UDim2.new(
						0,
						vector3.X - absolutePosition.X - self.thumbstickFrame.Size.X.Offset / 2,
						0,
						vector3.Y - absolutePosition.Y - self.thumbstickFrame.Size.Y.Offset / 2
					)
				else
					self.thumbstickFrame.Position = UDim2.new(
						0,
						vector3.X - self.thumbstickFrame.Size.X.Offset / 2,
						0,
						vector3.Y - self.thumbstickFrame.Size.Y.Offset / 2
					)
				end
				vector2_2 = Vector2.new(
					self.thumbstickFrame.AbsolutePosition.X + self.thumbstickFrame.AbsoluteSize.X / 2,
					self.thumbstickFrame.AbsolutePosition.Y + self.thumbstickFrame.AbsoluteSize.Y / 2
				)
			end
		elseif self.isTouchActive then
			self:OnInputEnded()
		end
	end

	GuiService.MenuOpened:Connect(function()
		if self.isTouchActive then
			self:OnInputEnded()
		end
	end)

	self.thumbstickFrame.Parent = parent
end
return ClassicThumbstick