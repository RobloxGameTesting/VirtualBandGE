local v = {
	0.10999999999999999,
	0.30000000000000004,
	0.4,
	0.5,
	0.6,
	0.7,
	0.75,
}
local v2 = {
	0.55,
	0.65,
	0.7,
	0.75,
	0.8,
	0.85,
	0.875,
}
local count = #v

local vector2 = Vector2.new(-1, -1)

local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local v3 = flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationD")
	or flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationDGA")
local userFlag = flagUtil.getUserFlag("UserAllowAbilityControlsBonus")
local userFlag2 = flagUtil.getUserFlag("UserDoubleJumpButtonFix")
local userFlag3 = flagUtil.getUserFlag("UserPlayerScriptsResetDTTouchOnCreate")

local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local TransformerContext = InputContexts:WaitForChild("TransformerContext")
local ThumbstickAction = TransformerContext:WaitForChild("ThumbstickAction")

local AvatarAbilitiesInterface = require(script.Parent:WaitForChild("AvatarAbilitiesInterface"))
local selected

if v3 then
	selected = AvatarAbilitiesInterface.get(Players.LocalPlayer)
end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local ActionController = require(script.Parent:WaitForChild("ActionController"))
local DynamicThumbstick = setmetatable({}, ActionController)
DynamicThumbstick.__index = DynamicThumbstick

function DynamicThumbstick.new(data)
	local self = setmetatable(ActionController.new(), DynamicThumbstick)

	self.data = data
	self.enabled = false

	self.isTouchActive = false
	self.moveTouchFirstChanged = false
	self.moveTouchStartPosition = nil

	self.startImage = nil
	self.endImage = nil
	self.endImageStroke = nil
	self.endImageCenter = nil
	self.middleImages = {}

	self.startImageFadeTween = nil
	self.endImageFadeTween = nil
	self.endImageCenterFadeTween = nil
	self.middleImageFadeTweens = {}

	self.isFirstTouch = true

	self.thumbstickFrame = nil

	self.onRenderSteppedConn = nil

	self.fadeInAndOutBalance = 0.5
	self.fadeInAndOutHalfDuration = 0.3
	self.hasFadedBackgroundInPortrait = false
	self.hasFadedBackgroundInLandscape = false

	self.tweenInAlphaStart = nil
	self.tweenOutAlphaStart = nil

	self.newStyle = false

	return self
end

function DynamicThumbstick:GetIsJumping()
	local isJumping = self.isJumping
	self.isJumping = false
	return isJumping
end

local function setupThumbstickInput(state)
	for _, child in ThumbstickAction:GetChildren() do
		if child.Name == "DynamicTouchBinding" or child.Name == "ClassicTouchBinding" then
			child:Destroy()
		end
	end
	local dynamicTouchBinding = Instance.new("InputBinding")
	dynamicTouchBinding.Name = "DynamicTouchBinding"
	dynamicTouchBinding.KeyCode = Enum.KeyCode.TouchPosition
	dynamicTouchBinding.UIModifier = state.thumbstickButton
	dynamicTouchBinding.Parent = ThumbstickAction
end

local function enableThumbstickInput(object, flag: boolean) -- 4 equivalent calls inferred from this helper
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

function DynamicThumbstick:Enable(flag: boolean?, p): nil | boolean
	if flag == nil then
		return false
	end
	flag = if flag then true else false
	if self.enabled == flag then
		return true
	end
	ActionController.Enable(self, flag)

	if flag then
		if not self.thumbstickFrame then
			self:Create(p)
			if v3 and not self.avatarAbilitiesEnabledChangedConn then
				self.avatarAbilitiesEnabledChangedConn = selected:GetEnabledChangedSignal()
					:Connect(function()
						if self.enabled then
							self:Create(p)
							if userFlag3 then
								enableThumbstickInput(self, true) -- inferred equivalent call
							else
								self.thumbstickStateChangedConn = ThumbstickAction.StateChanged:Connect(self.onStateChanged)
								ThumbstickAction.Enabled = true
							end
							self.thumbstickFrame.Visible = true
						end
					end)
			end
		end
		if userFlag3 then
			enableThumbstickInput(self, true) -- inferred equivalent call
		else
			self.thumbstickStateChangedConn = ThumbstickAction.StateChanged:Connect(self.onStateChanged)
			ThumbstickAction.Enabled = true
		end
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
		self:OnInputEnded()
	end

	self.enabled = flag
	self.thumbstickFrame.Visible = flag
	return nil
end

function DynamicThumbstick:OnInputEnded()
	self.isTouchActive = false
	local dynamicThumbstickScriptableBinding = self.data.controlModule.actions.MoveAction:FindFirstChild("DynamicThumbstickScriptableBinding")
	if dynamicThumbstickScriptableBinding then
		dynamicThumbstickScriptableBinding:Fire(Vector2.zero)
	end
	self:FadeThumbstick(false)
end

function DynamicThumbstick:FadeThumbstick(flag: boolean?)
	if not flag and self.isTouchActive then
		return
	end
	if self.isFirstTouch then
		return
	end

	if self.startImageFadeTween then
		self.startImageFadeTween:Cancel()
	end
	if self.endImageFadeTween then
		self.endImageFadeTween:Cancel()
	end
	if v3 and self.endImageCenterFadeTween then
		self.endImageCenterFadeTween:Cancel()
	end

	for i = 1, #self.middleImages do
		if self.middleImageFadeTweens[i] then
			self.middleImageFadeTweens[i]:Cancel()
		end
	end

	if flag then
		if v3 and self.newStyle then
			self.startImageFadeTween = TweenService:Create(self.startImage, tweenInfo, { BackgroundTransparency = 0.4 })
			self.startImageFadeTween:Play()

			self.endImageFadeTween = TweenService:Create(self.endImageStroke, tweenInfo, { Transparency = 0 })
			self.endImageFadeTween:Play()
			self.endImageCenterFadeTween = TweenService:Create(self.endImageCenter, tweenInfo, {
				BackgroundTransparency = 0,
			})
			self.endImageCenterFadeTween:Play()
		else
			self.startImageFadeTween = TweenService:Create(self.startImage, tweenInfo, { ImageTransparency = 0 })
			self.startImageFadeTween:Play()

			self.endImageFadeTween = TweenService:Create(self.endImage, tweenInfo, { ImageTransparency = 0.2 })
			self.endImageFadeTween:Play()
		end

		for i = 1, #self.middleImages do
			if v3 and self.newStyle then
				self.middleImageFadeTweens[i] = TweenService:Create(
					self.middleImages[i],
					tweenInfo,
					{ BackgroundTransparency = v2[i] }
				)
			else
				self.middleImageFadeTweens[i] = TweenService:Create(
					self.middleImages[i],
					tweenInfo,
					{ ImageTransparency = v[i] }
				)
			end
			self.middleImageFadeTweens[i]:Play()
		end
	else
		if v3 and self.newStyle then
			self.startImageFadeTween = TweenService:Create(self.startImage, tweenInfo, { BackgroundTransparency = 1 })
			self.startImageFadeTween:Play()

			self.endImageFadeTween = TweenService:Create(self.endImageStroke, tweenInfo, { Transparency = 1 })
			self.endImageFadeTween:Play()
			self.endImageCenterFadeTween = TweenService:Create(self.endImageCenter, tweenInfo, {
				BackgroundTransparency = 1,
			})
			self.endImageCenterFadeTween:Play()
		else
			self.startImageFadeTween = TweenService:Create(self.startImage, tweenInfo, { ImageTransparency = 1 })
			self.startImageFadeTween:Play()

			self.endImageFadeTween = TweenService:Create(self.endImage, tweenInfo, { ImageTransparency = 1 })
			self.endImageFadeTween:Play()
		end

		for i = 1, #self.middleImages do
			if v3 and self.newStyle then
				self.middleImageFadeTweens[i] = TweenService:Create(self.middleImages[i], tweenInfo, {
					BackgroundTransparency = 1,
				})
			else
				self.middleImageFadeTweens[i] = TweenService:Create(self.middleImages[i], tweenInfo, {
					ImageTransparency = 1,
				})
			end
			self.middleImageFadeTweens[i]:Play()
		end
	end
end

function DynamicThumbstick:FadeThumbstickFrame(p: number, fadeInAndOutBalance: number)
	self.fadeInAndOutHalfDuration = p * 0.5
	self.fadeInAndOutBalance = fadeInAndOutBalance
	self.tweenInAlphaStart = tick()
end

function DynamicThumbstick:DoFadeInBackground()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local v4 = false

	if playerGui then
		if
			playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeLeft
			or playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeRight
		then
			v4 = self.hasFadedBackgroundInLandscape
			self.hasFadedBackgroundInLandscape = true
		elseif playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.Portrait then
			v4 = self.hasFadedBackgroundInPortrait
			self.hasFadedBackgroundInPortrait = true
		end
	end

	if not v4 then
		self.fadeInAndOutHalfDuration = 0.3
		self.fadeInAndOutBalance = 0.5
		self.tweenInAlphaStart = tick()
	end
end

function DynamicThumbstick:DoMove(vector2_2: Vector2)
	local v4 = vector2_2

	local magnitude = v4.Magnitude
	local selected2

	if magnitude < self.radiusOfDeadZone then
		selected2 = Vector2.new()
	else
		local unit = v4.Unit
		selected2 = unit * (1 - math.max(0, (self.radiusOfMaxSpeed - v4.Magnitude) / self.radiusOfMaxSpeed))
	end

	v4 = Vector2.new(selected2.X, -selected2.Y)
	local dynamicThumbstickScriptableBinding = self.data.controlModule.actions.MoveAction:FindFirstChild("DynamicThumbstickScriptableBinding")
	if dynamicThumbstickScriptableBinding then
		dynamicThumbstickScriptableBinding:Fire(v4)
	end
end

function DynamicThumbstick:LayoutMiddleImages(vector3: Vector3, vector3_2: Vector3)
	local v4 = self.thumbstickSize / 2 + self.middleSize
	local v5 = vector3_2 - vector3
	local v6 = v5.Magnitude - self.thumbstickRingSize / 2 - self.middleSize
	local unit = v5.Unit

	local v7 = self.middleSpacing * count
	local v8 = self.middleSpacing

	if v7 < v6 then
		v8 = v6 / count
	end

	for i = 1, count do
		local middleImage = self.middleImages[i]
		local v9 = v4 + v8 * (i - 2)
		local v10 = v4 + v8 * (i - 1)

		if v9 < v6 then
			local v11 = vector3_2 - unit * v10
			local clamped = math.clamp(1 - (v10 - v6) / v8, 0, 1)

			middleImage.Visible = true
			middleImage.Position = UDim2.fromOffset(v11.X, v11.Y)
			middleImage.Size = UDim2.fromOffset(self.middleSize * clamped, self.middleSize * clamped)
		else
			middleImage.Visible = false
		end
	end
end

function DynamicThumbstick:MoveStick(p)
	local vector2_2 = Vector2.new(self.moveTouchStartPosition.X, self.moveTouchStartPosition.Y)
	local v4 = vector2_2 - self.thumbstickFrame.AbsolutePosition
	local v5 = Vector2.new(p.X, p.Y) - self.thumbstickFrame.AbsolutePosition
	self.endImage.Position = UDim2.fromOffset(v5.X, v5.Y)
	self:LayoutMiddleImages(v4, v5)
end

function DynamicThumbstick:Create(parent)
	local IMAGE_ID = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"

	if self.thumbstickFrame then
		if userFlag3 then
			enableThumbstickInput(self, false) -- inferred equivalent call
		else
			ThumbstickAction.Enabled = false
			if self.thumbstickStateChangedConn then
				self.thumbstickStateChangedConn:Disconnect()
				self.thumbstickStateChangedConn = nil
			end
		end
		self.thumbstickFrame:Destroy()
		self.thumbstickFrame = nil
		if self.onRenderSteppedConn then
			self.onRenderSteppedConn:Disconnect()
			self.onRenderSteppedConn = nil
		end
		if self.absoluteSizeChangedConn then
			self.absoluteSizeChangedConn:Disconnect()
			self.absoluteSizeChangedConn = nil
		end
		if not v3 and self.avatarAbilitiesEnabledChangedConn then
			self.avatarAbilitiesEnabledChangedConn:Disconnect()
			self.avatarAbilitiesEnabledChangedConn = nil
		end

		if v3 then
			if self.cameraChangedConn then
				self.cameraChangedConn:Disconnect()
				self.cameraChangedConn = nil
			end
			if self.currentCameraChangedConn then
				self.currentCameraChangedConn:Disconnect()
				self.currentCameraChangedConn = nil
			end
			if self.menuOpenedConnection then
				self.menuOpenedConnection:Disconnect()
				self.menuOpenedConnection = nil
			end
			if self.playerGuiChangedConn then
				self.playerGuiChangedConn:Disconnect()
				self.playerGuiChangedConn = nil
			end
		end
	end

	local function layoutThumbstickFrame(flag: boolean) -- 1 equivalent call inferred from this helper
		if flag then
			self.thumbstickFrame.Size = UDim2.new(1, 100, 0.4, 100)
			self.thumbstickFrame.Position = UDim2.new(0, -100, 0.6, 0)
		else
			self.thumbstickFrame.Size = UDim2.new(0.4, 100, 2 / 3, 100)
			self.thumbstickFrame.Position = UDim2.new(0, -100, 1 / 3, 0)
		end
	end

	self.newStyle = v3 and selected:isEnabled()

	self.thumbstickFrame = Instance.new("Frame")
	self.thumbstickFrame.BorderSizePixel = 0
	self.thumbstickFrame.Name = "DynamicThumbstickFrame"
	self.thumbstickFrame.Visible = false
	self.thumbstickFrame.BackgroundTransparency = 1
	self.thumbstickFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	self.thumbstickFrame.Active = false
	layoutThumbstickFrame(false) -- inferred equivalent call

	self.thumbstickButton = Instance.new("ImageButton")
	self.thumbstickButton.Name = "DynamicThumbstickUIModifier"
	self.thumbstickButton.BackgroundTransparency = 1
	self.thumbstickButton.ImageTransparency = 1
	self.thumbstickButton.AutoButtonColor = false
	self.thumbstickButton.Size = UDim2.fromScale(1, 1)
	self.thumbstickButton.ZIndex = self.thumbstickFrame.ZIndex
	self.thumbstickButton.Visible = true
	self.thumbstickButton.Active = false
	self.thumbstickButton.Parent = self.thumbstickFrame

	if not userFlag3 then
		local dynamicTouchBinding
		if userFlag2 then
			dynamicTouchBinding = ThumbstickAction:FindFirstChild("DynamicTouchBinding")
		end
		if not dynamicTouchBinding then
			dynamicTouchBinding = Instance.new("InputBinding")
			dynamicTouchBinding.Name = "DynamicTouchBinding"
			dynamicTouchBinding.KeyCode = Enum.KeyCode.TouchPosition
			dynamicTouchBinding.Parent = ThumbstickAction
		end
		dynamicTouchBinding.UIModifier = self.thumbstickButton
	end

	if v3 and self.newStyle then
		self.startImage = Instance.new("Frame")
		self.startImage.Name = "ThumbstickStart"
		self.startImage.BackgroundColor3 = Color3.fromRGB(18, 18, 21)
		self.startImage.BackgroundTransparency = 0.4
		self.startImage.AnchorPoint = Vector2.new(0.5, 0.5)
		self.startImage.ZIndex = 10
		self.startImage.Parent = self.thumbstickFrame

		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = self.startImage

		self.endImage = Instance.new("Frame")
		self.endImage.Name = "ThumbstickEnd"
		self.endImage.BackgroundTransparency = 1
		self.endImage.AnchorPoint = Vector2.new(0.5, 0.5)
		self.endImage.ZIndex = 10
		self.endImage.Parent = self.thumbstickFrame

		local uiCorner2 = Instance.new("UICorner")
		uiCorner2.CornerRadius = UDim.new(0.5, 0)
		uiCorner2.Parent = self.endImage

		self.endImageStroke = Instance.new("UIStroke")
		self.endImageStroke.Thickness = if userFlag2 then 1.5 else 2
		self.endImageStroke.Color = Color3.fromRGB(213, 215, 221)
		self.endImageStroke.Parent = self.endImage

		self.endImageCenter = Instance.new("Frame")
		self.endImageCenter.Name = "ThumbstickEndCenter"
		self.endImageCenter.BackgroundTransparency = 0
		self.endImageCenter.BackgroundColor3 = Color3.fromRGB(213, 215, 221)
		self.endImageCenter.AnchorPoint = Vector2.new(0.5, 0.5)
		self.endImageCenter.Size = UDim2.fromScale(0.74, 0.74)
		self.endImageCenter.Position = UDim2.fromScale(0.5, 0.5)
		self.endImageCenter.ZIndex = 10
		self.endImageCenter.Parent = self.endImage

		local uiCorner3 = Instance.new("UICorner")
		uiCorner3.CornerRadius = UDim.new(0.5, 0)
		uiCorner3.Parent = self.endImageCenter

		for i = 1, count do
			self.middleImages[i] = Instance.new("Frame")
			self.middleImages[i].Name = "ThumbstickMiddle"
			self.middleImages[i].Visible = false
			self.middleImages[i].BackgroundTransparency = v2[i]
			self.middleImages[i].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			self.middleImages[i].AnchorPoint = Vector2.new(0.5, 0.5)
			self.middleImages[i].ZIndex = 9
			self.middleImages[i].Parent = self.thumbstickFrame

			local uiCorner4 = Instance.new("UICorner")
			uiCorner4.CornerRadius = UDim.new(0.5, 0)
			uiCorner4.Parent = self.middleImages[i]
		end
	else
		self.startImage = Instance.new("ImageLabel")
		self.startImage.Name = "ThumbstickStart"
		self.startImage.Visible = true
		self.startImage.BackgroundTransparency = 1
		self.startImage.Image = IMAGE_ID
		self.startImage.ImageRectOffset = Vector2.new(1, 1)
		self.startImage.ImageRectSize = Vector2.new(144, 144)
		self.startImage.ImageColor3 = Color3.new(0, 0, 0)
		self.startImage.AnchorPoint = Vector2.new(0.5, 0.5)
		self.startImage.ZIndex = 10
		self.startImage.Parent = self.thumbstickFrame

		self.endImage = Instance.new("ImageLabel")
		self.endImage.Name = "ThumbstickEnd"
		self.endImage.Visible = true
		self.endImage.BackgroundTransparency = 1
		self.endImage.Image = IMAGE_ID
		self.endImage.ImageRectOffset = Vector2.new(1, 1)
		self.endImage.ImageRectSize = Vector2.new(144, 144)
		self.endImage.AnchorPoint = Vector2.new(0.5, 0.5)
		self.endImage.ZIndex = 10
		self.endImage.Parent = self.thumbstickFrame

		for i = 1, count do
			self.middleImages[i] = Instance.new("ImageLabel")
			self.middleImages[i].Name = "ThumbstickMiddle"
			self.middleImages[i].Visible = false
			self.middleImages[i].BackgroundTransparency = 1
			self.middleImages[i].Image = IMAGE_ID
			self.middleImages[i].ImageRectOffset = Vector2.new(1, 1)
			self.middleImages[i].ImageRectSize = Vector2.new(144, 144)
			self.middleImages[i].ImageTransparency = v[i]
			self.middleImages[i].AnchorPoint = Vector2.new(0.5, 0.5)
			self.middleImages[i].ZIndex = 9
			self.middleImages[i].Parent = self.thumbstickFrame
		end
	end

	local function ResizeThumbstick()
		local absoluteSize = parent.AbsoluteSize
		local v4 = math.min(absoluteSize.X, absoluteSize.Y) > 500
		local v5 = if v4 then 2 else 1
		local selected2 = if v3 then self.newStyle else AvatarAbilitiesInterface.isEnabled()
		if userFlag and selected2 and v4 then
			v5 = 60 / 37
		end

		self.thumbstickSize = 45 * v5
		self.thumbstickRingSize = 20 * v5
		self.middleSize = 10 * v5
		self.middleSpacing = 14 * v5
		self.radiusOfDeadZone = 2 * v5
		self.radiusOfMaxSpeed = 20 * v5
		local v6 = 74 * v5

		if not v3 or self.isFirstTouch then
			if selected2 then
				local v7 = if v4 then 100 else 64
				local v8 = if v4 then 112 else 64
				self.startImage.Position = UDim2.new(
					0,
					v6 * 0.5 + 100 + v7,
					1,
					-v6 * 0.5 - 100 - v8
				)
				self.startImage.Size = UDim2.fromOffset(v6, v6)
			else
				self.startImage.Position = UDim2.new(
					0,
					self.thumbstickRingSize * 3.3 + 100,
					1,
					-self.thumbstickRingSize * 2.8 - 100
				)
				self.startImage.Size = UDim2.fromOffset(v6, v6)
			end
		end

		self.endImage.Position = self.startImage.Position
		if v3 and self.newStyle then
			self.endImage.Size = UDim2.fromOffset(self.thumbstickSize * 0.6, self.thumbstickSize * 0.6)
		else
			self.endImage.Size = UDim2.fromOffset(self.thumbstickSize * 0.8, self.thumbstickSize * 0.8)
		end
	end

	ResizeThumbstick()
	self.absoluteSizeChangedConn = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(ResizeThumbstick)
	if not v3 then
		self.avatarAbilitiesEnabledChangedConn = AvatarAbilitiesInterface.GetEnabledChangedSignal()
			:Connect(ResizeThumbstick)
	end

	local function onCurrentCameraChanged()
		if self.cameraChangedConn then
			self.cameraChangedConn:Disconnect()
			self.cameraChangedConn = nil
		end
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			local function onViewportSizeChanged() -- 1 equivalent call inferred from this helper
				local viewportSize = currentCamera.ViewportSize
				local v4 = viewportSize.X < viewportSize.Y
				layoutThumbstickFrame(v4)
			end
			self.cameraChangedConn = currentCamera:GetPropertyChangedSignal("ViewportSize")
				:Connect(onViewportSizeChanged)
			onViewportSizeChanged() -- inferred equivalent call
		end
	end
	self.currentCameraChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(onCurrentCameraChanged)
	if workspace.CurrentCamera or v3 then
		onCurrentCameraChanged()
	end

	self.startImageFadeTween = nil
	self.endImageFadeTween = nil
	self.endImageCenterFadeTween = nil
	self.middleImageFadeTweens = {}

	if userFlag3 and self.isTouchActive then
		self:OnInputEnded()
	end
	self.moveTouchStartPosition = nil

	self.onRenderSteppedConn = RunService.RenderStepped:Connect(function()
		if self.tweenInAlphaStart ~= nil then
			local v4 = tick() - self.tweenInAlphaStart
			local v5 = self.fadeInAndOutHalfDuration * 2 * self.fadeInAndOutBalance
			self.thumbstickFrame.BackgroundTransparency = 1 - math.min(v4 / v5, 1) * 0.35
			if v5 < v4 then
				self.tweenOutAlphaStart = tick()
				self.tweenInAlphaStart = nil
			end
		elseif self.tweenOutAlphaStart ~= nil then
			local v4 = tick() - self.tweenOutAlphaStart
			local v5 = self.fadeInAndOutHalfDuration * 2 - self.fadeInAndOutHalfDuration * 2 * self.fadeInAndOutBalance
			self.thumbstickFrame.BackgroundTransparency = math.min(v4 / v5, 1) * 0.35 + 0.65
			if v5 < v4 then
				self.tweenOutAlphaStart = nil
			end
		end
	end)

	function self.onStateChanged(vector2_2: Vector2)
		if vector2_2 ~= vector2 then
			local min = GuiService:GetInsetArea(Enum.ScreenInsets.None).Min
			local vector3 = Vector3.new(vector2_2.X + min.X, vector2_2.Y + min.Y, 0)

			if self.isTouchActive then
				if self.moveTouchFirstChanged then
					self.moveTouchFirstChanged = false

					local vector2_3 = Vector2.new(
						self.moveTouchStartPosition.X - self.thumbstickFrame.AbsolutePosition.X,
						self.moveTouchStartPosition.Y - self.thumbstickFrame.AbsolutePosition.Y
					)
					self.startImage.Visible = true
					self.startImage.Position = UDim2.fromOffset(vector2_3.X, vector2_3.Y)
					self.endImage.Visible = true
					self.endImage.Position = self.startImage.Position

					self:FadeThumbstick(true)
					self:MoveStick(self.moveTouchStartPosition)
				end

				local vector2_3 = Vector2.new(
					vector3.X - self.moveTouchStartPosition.X,
					vector3.Y - self.moveTouchStartPosition.Y
				)
				if vector2_3.Magnitude > 0 then
					self:DoMove(vector2_3)
					self:MoveStick(vector3)
				end
			else
				self.isTouchActive = true

				if self.isFirstTouch then
					self.isFirstTouch = false
					local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0)
					TweenService:Create(self.startImage, tweenInfo2, {
						Size = UDim2.new(0, 0, 0, 0),
					}):Play()

					if not (v3 and self.newStyle) then
						TweenService:Create(self.endImage, tweenInfo2, {
							Size = UDim2.fromOffset(self.thumbstickSize, self.thumbstickSize),
							ImageColor3 = Color3.new(0, 0, 0),
						}):Play()
					end
				end

				self.moveTouchStartPosition = vector3
				self.moveTouchFirstChanged = true

				self:DoFadeInBackground()
			end
		elseif self.isTouchActive then
			self:OnInputEnded()
		end
	end

	self.menuOpenedConnection = GuiService.MenuOpened:Connect(function()
		if self.isTouchActive then
			self:OnInputEnded()
		end
	end)

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	while not playerGui do
		LocalPlayer.ChildAdded:wait()
		playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end

	local isLandscapeRight = true
	local currentScreenOrientation = playerGui.CurrentScreenOrientation
	if currentScreenOrientation ~= Enum.ScreenOrientation.LandscapeLeft then
		isLandscapeRight = playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeRight
	end
	local function longShowBackground() -- 3 equivalent calls inferred from this helper
		self.fadeInAndOutHalfDuration = 2.5
		self.fadeInAndOutBalance = 0.05
		self.tweenInAlphaStart = tick()
	end

	self.playerGuiChangedConn = playerGui:GetPropertyChangedSignal("CurrentScreenOrientation"):Connect(function()
		if
			isLandscapeRight and playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.Portrait
			or not isLandscapeRight and playerGui.CurrentScreenOrientation ~= Enum.ScreenOrientation.Portrait
		then
			self.playerGuiChangedConn:Disconnect()
			longShowBackground() -- inferred equivalent call

			if isLandscapeRight then
				self.hasFadedBackgroundInPortrait = true
			else
				self.hasFadedBackgroundInLandscape = true
			end
		end
	end)

	self.thumbstickFrame.Parent = parent

	if game:IsLoaded() then
		longShowBackground() -- inferred equivalent call
	else
		coroutine.wrap(function()
			game.Loaded:Wait()
			longShowBackground() -- inferred equivalent call
		end)()
	end
end

return DynamicThumbstick