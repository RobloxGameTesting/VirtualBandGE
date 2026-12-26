local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local UiKit = require(script.Parent.UiKit)
local Theme = require(script.Parent.Theme)
local StrumNeck = require(script.Parent.StrumNeck)
local VB_Easy = require(script.Parent.VB_Easy)

local StrumUi = {}
StrumUi.__index = StrumUi

local v = { [8] = "8", [9] = "9", [10] = "0", [11] = "-", [12] = "=" }
local v2 = not UserInputService.TouchEnabled

function StrumUi.speedReserve(): number
	return if v2 then 84 else 0
end

local v3 = {
	{
		name = "Major",
		types = { "maj", "6" },
	}, {
		name = "Minor",
		types = { "min", "m6" },
	}, {
		name = "7th",
		types = { "dom7", "9" },
	}, {
		name = "Maj7",
		types = { "maj7", "maj9" },
	}, {
		name = "Min7",
		types = { "min7", "m9" },
	}, {
		name = "Sus",
		types = { "sus2", "sus4", "7sus4" },
	}, {
		name = "Dim",
		types = { "dim", "dim7", "m7b5" },
	}, {
		name = "Aug",
		types = { "aug", "aug7" },
	}, { name = "Add", types = { "add9", "madd9", "pow" } },
}
local function catOf(t)
	for i, v4 in ipairs(v3) do
		for _, kind in ipairs(v4.types) do
			if kind == t then return i end
		end
	end
	return 1
end
local v4 = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }

local function styled(p, p2) -- 10 equivalent calls inferred from this helper
	p.TextScaled = false
	VB_UI.style(p, p2)
	p.TextTruncate = Enum.TextTruncate.AtEnd
	return p
end

local function isPointer(input): boolean -- 2 equivalent calls inferred from this helper
	local userInputType = input.UserInputType
	return userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1
end

local function watchRelease(input2, fn)
	local connections = {}
	local flag = false
	local function finish() -- 2 equivalent calls inferred from this helper
		if flag then return end
		flag = true
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		fn()
	end
	connections[#connections + 1] = input2:GetPropertyChangedSignal("UserInputState"):Connect(function()
		local userInputState = input2.UserInputState
		if userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
			finish() -- inferred equivalent call
		end
	end)
	connections[#connections + 1] = UserInputService.InputEnded:Connect(function(input)
		if
			input == input2
			or input2.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseButton1
		then
			finish() -- inferred equivalent call
		end
	end)
	return finish
end

function StrumUi.new(ctx)
	local object = setmetatable({}, StrumUi)
	object.ctx = ctx
	object.conns = {}
	object.cancelers = {}
	object.pills = {}
	object.stringLabels = {}
	object.stringCount = 0
	object.destroyed = false
	object.gesture = ctx.Gesture.new({ stringCount = #ctx.getTuning(), lowOnTop = true })
	object:_build()
	object:_connect()
	object:_buildEditor()
	object:refresh()
	Theme.bind(function(p)
		if object.destroyed then return end
		object:_paint(p)
	end)
	return object
end

function StrumUi:_build()
	local ctx = self.ctx
	local skin = Theme.skin()

	local frame = Instance.new("Frame")
	frame.Name = "StrumPanel_" .. ctx.instrument
	frame.Position, frame.Size = UDim2.new(0, ctx.side, 0, 48), UDim2.new(1, -ctx.side, 0, 200)
	frame.BackgroundColor3 = skin.popupBg
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.ZIndex = 8
	frame.Visible = false
	frame.Parent = ctx.parent
	local uiCorner = Instance.new("UICorner", frame)
	uiCorner.CornerRadius = UDim.new(0, 10)
	self.root = frame

	local top = Instance.new("Frame")
	top.Name = "Top"
	top.BackgroundTransparency = 1
	top.Position, top.Size = UDim2.fromOffset(8, 3), UDim2.new(1, -16, 0, 46)
	top.ZIndex = 9
	top.Parent = frame
	local isBass = ctx.instrument == "bass"
	local v5 = if VB_Easy.off() then 0 else 118
	local v6 = v5 + (isBass and 130 or 0) + 104
	local slots = Instance.new("Frame")
	slots.Name = "Slots"
	slots.BackgroundTransparency = 1
	slots.Size = UDim2.new(1, -v6 - 4, 1, 0)
	slots.ZIndex = 9
	slots.Parent = top

	local slotScroll = Instance.new("ScrollingFrame")
	slotScroll.Name = "SlotScroll"
	slotScroll.BackgroundTransparency = 1
	slotScroll.BorderSizePixel = 0
	slotScroll.Position, slotScroll.Size = UDim2.fromOffset(-4, -4), UDim2.new(1, 2, 1, 8)
	slotScroll.ScrollingDirection = Enum.ScrollingDirection.X
	slotScroll.ScrollBarThickness = 3
	slotScroll.ElasticBehavior = Enum.ElasticBehavior.Never
	slotScroll.CanvasSize = UDim2.new()
	slotScroll.ZIndex = 9
	slotScroll.Parent = slots
	local keyboardEnabled = UserInputService.KeyboardEnabled
	for i = 1, ctx.Chords.SLOT_COUNT do
		local button = UiKit.button({
			parent = slotScroll, name = "Slot" .. i, text = "", pos = UDim2.fromOffset(4, 4),
			size = UDim2.fromOffset(60, 43),
			z = 10,
			radius = 10,
		})
		button.mainLabel.UITextSizeConstraint:Destroy()
		styled(button.mainLabel, "title") -- inferred equivalent call
		button.badge = VB_UI.text(button.btn, v[i] or tostring(i), "caption", {
			Name = "Key",
			Position = UDim2.fromOffset(8, 3),
			ZIndex = 14,
			Visible = keyboardEnabled,
		})
		self.pills[i] = button
	end
	self.slotsHolder = slots
	self.scroller = slotScroll
	self:_layoutSlots()
	if isBass then
		self.styleBtn = UiKit.button({
			parent = top,
			name = "BassStyle",
			caption = "Bass plays",
			value = "",
			pos = UDim2.new(1, -v6, 0, 0),
			size = UDim2.new(0, 126, 1, -3),
			z = 10,
			radius = 10,
		})
	end
	self.edit = UiKit.button({
		parent = top,
		name = "EditChords",
		icon = "edit",
		caption = "Chords",
		value = "Edit",
		pos = UDim2.new(1, -v5 - 104, 0, 0),
		size = UDim2.new(0, 104 - (v5 > 0 and 4 or 0), 1, -3),
		z = 10,
		radius = 10,
	})
	if v5 > 0 then
		local segment, v7 = VB_UI.segment(top, {
			{ "easy", "EASY" },
			{ "pro", "PRO" },
		}, function(p)
			if p == "easy" then VB_Easy.set("strum", "easy") end
		end, {
			Name = "Mode",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, v5 - 4, 1, -2),
			ZIndex = 10,
		})
		v7.UIPadding:Destroy()
		segment("pro")
		VB_Easy.onChanged(function() segment("pro") end)
	end

	local stringArea = Instance.new("Frame")
	stringArea.Name = "StringArea"
	stringArea.Active = true
	stringArea.Position, stringArea.Size = UDim2.fromOffset(8, 52), UDim2.new(1, -16, 1, -60)
	stringArea.BorderSizePixel = 0
	stringArea.ClipsDescendants = true
	stringArea.ZIndex = 10
	stringArea.Parent = frame
	local uiCorner_2 = Instance.new("UICorner", stringArea)
	uiCorner_2.CornerRadius = UDim.new(0, 8)
	self.area = stringArea
	self.neck = StrumNeck.new(stringArea, { span = 0.86 })

	local frame2 = VB_UI.new("Frame", stringArea, {
		Name = "Foot",
		Position = UDim2.fromScale(0, 0.86),
		Size = UDim2.fromScale(1, 0.14),
		BackgroundTransparency = 0.15,
		ZIndex = 17,
	})
	self.foot = frame2
	local label = UiKit.newLabel(frame2, "", UDim2.fromOffset(12, 0), UDim2.new(0.4, -12, 1, 0), 18)
	styled(label, "strong") -- inferred equivalent call
	self.readout = label
	local label2 = UiKit.newLabel(
		frame2,
		UserInputService.KeyboardEnabled and "Drag, or S down / W up.  Click one string to pick it"
			or "Swipe to strum.  Tap one string to pick it",
		UDim2.fromScale(0.4, 0),
		UDim2.new(0.6, -12, 1, 0),
		18
	)
	styled(label2, "caption") -- inferred equivalent call
	self.hint = label2
	self.hint.TextXAlignment = Enum.TextXAlignment.Right
	self:_rebuildLines()
	self:_buildSpeed()
end

function StrumUi:_scale()
	local uiScale = self.ctx.parent:FindFirstChildOfClass("UIScale")
	return uiScale and uiScale.Scale > 0 and uiScale.Scale or 1
end

function StrumUi:_layoutSlots()
	local slotsHolder = self.slotsHolder
	local scroller = self.scroller
	if not (slotsHolder and scroller) then return end
	local v5 = slotsHolder.AbsoluteSize.X / self:_scale()
	if v5 <= 0 then return end
	self.inView = math.clamp(v5 // 58, 3, 7)
	local slotW = v5 / self.inView
	self.slotW = slotW
	for i, pill in ipairs(self.pills) do
		pill.btn.Position = UDim2.fromOffset(4 + (i - 1) * slotW, 4)
		pill.btn.Size = UDim2.fromOffset(slotW - 4, 43)
	end
	self.canvasW = 2 + #self.pills * slotW
	scroller.CanvasSize = UDim2.fromOffset(self.canvasW, 0)
end

function StrumUi:_scrollTo(x, p)
	local scroller = self.scroller
	if not (scroller and self.canvasW) then return end
	local v5 = scroller.AbsoluteWindowSize.X / self:_scale()
	x = math.clamp(x, 0, math.max(0, self.canvasW - v5)) * self:_scale()
	if p then
		TweenService:Create(scroller, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CanvasPosition = Vector2.new(x, 0),
		})
			:Play()
	else
		scroller.CanvasPosition = Vector2.new(x, 0)
	end
end

function StrumUi:_reveal(activeSlot)
	local scroller = self.scroller
	if not (scroller and self.slotW) then return end
	local v5 = scroller.AbsoluteWindowSize.X / self:_scale()
	if v5 <= 0 then return end
	local v6 = (activeSlot - 1) * self.slotW
	local v7 = 2 + activeSlot * self.slotW
	local v8 = scroller.CanvasPosition.X / self:_scale()
	if v6 < v8 - 1 then
		self:_scrollTo(v6, true)
	elseif v8 + v5 + 1 < v7 then
		self:_scrollTo((activeSlot - self.inView) * self.slotW, true)
	end
end

function StrumUi:_speedValue(): number
	local strumSpeed = self.ctx.getConfig().strumSpeed
	if type(strumSpeed) ~= "number" then return 100 end
	return math.clamp(math.floor(strumSpeed + 0.5), 0, 100)
end

function StrumUi:_buildSpeed()
	if not v2 then return end
	local ctx = self.ctx
	local frame = Instance.new("Frame")
	frame.Name = "StrumSpeed_" .. ctx.instrument
	frame.Position, frame.Size = UDim2.new(1, 8, 0, 48), UDim2.fromOffset(76, 200)
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.ZIndex = 8
	frame.Visible = self.root.Visible
	frame.Parent = ctx.parent
	local uiCorner = Instance.new("UICorner", frame)
	uiCorner.CornerRadius = UDim.new(0, 10)
	self.speedBox = frame

	local function centered(label) -- 4 equivalent calls inferred from this helper
		label.TextXAlignment = Enum.TextXAlignment.Center
		return label
	end
	local label = UiKit.newLabel(frame, "Speed", UDim2.fromOffset(4, 6), UDim2.new(1, -8, 0, 20), 9)
	styled(label, "strong") -- inferred equivalent call
	centered(label) -- inferred equivalent call
	local label2 = UiKit.newLabel(frame, "Fast", UDim2.fromOffset(4, 32), UDim2.new(1, -8, 0, 18), 9)
	styled(label2, "caption") -- inferred equivalent call
	centered(label2) -- inferred equivalent call
	local label3 = UiKit.newLabel(frame, "Slow", UDim2.fromOffset(4, 152), UDim2.new(1, -8, 0, 18), 9)
	styled(label3, "caption") -- inferred equivalent call
	centered(label3) -- inferred equivalent call
	label2.TextTransparency = 0.25
	label3.TextTransparency = 0.25
	local label4 = UiKit.newLabel(frame, "100", UDim2.fromOffset(4, 171), UDim2.new(1, -8, 0, 24), 9)
	styled(label4, "strong") -- inferred equivalent call
	centered(label4) -- inferred equivalent call
	self.speedValue = label4

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.BackgroundTransparency = 1
	track.Active = true
	track.Position, track.Size = UDim2.fromOffset(0, 62), UDim2.new(1, 0, 0, 80)
	track.ZIndex = 9
	track.Parent = frame
	self.speedHit = track

	local groove = Instance.new("Frame")
	groove.Name = "Groove"
	groove.BorderSizePixel = 0
	groove.Active = false
	groove.AnchorPoint = Vector2.new(0.5, 0)
	groove.Position, groove.Size = UDim2.new(0.5, 0, 0, 0), UDim2.new(0, 8, 1, 0)
	groove.ZIndex = 10
	groove.Parent = track
	local uiCorner_2 = Instance.new("UICorner", groove)
	uiCorner_2.CornerRadius = UDim.new(1, 0)
	self.speedGroove = groove

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BorderSizePixel = 0
	fill.Active = false
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position, fill.Size = UDim2.new(0, 0, 1, 0), UDim2.new(1, 0, 1, 0)
	fill.ZIndex = 11
	fill.Parent = groove
	local uiCorner_3 = Instance.new("UICorner", fill)
	uiCorner_3.CornerRadius = UDim.new(1, 0)
	self.speedFill = fill

	local thumb = Instance.new("Frame")
	thumb.Name = "Thumb"
	thumb.BorderSizePixel = 0
	thumb.Active = false
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Size = UDim2.fromOffset(46, 20)
	thumb.ZIndex = 12
	thumb.Parent = track
	local uiCorner_4 = Instance.new("UICorner", thumb)
	uiCorner_4.CornerRadius = UDim.new(0, 8)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Thickness = 3
	uiStroke.Parent = thumb
	local grip = Instance.new("Frame")
	grip.Name = "Grip"
	grip.BorderSizePixel = 0
	grip.Active = false
	grip.AnchorPoint = Vector2.new(0.5, 0.5)
	grip.Position, grip.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(20, 3)
	grip.BackgroundColor3 = Color3.new(0, 0, 0)
	grip.BackgroundTransparency = 0.55
	grip.ZIndex = 13
	grip.Parent = thumb
	local uiCorner_5 = Instance.new("UICorner", grip)
	uiCorner_5.CornerRadius = UDim.new(1, 0)
	self.speedThumb = thumb
	self.speedThumbStroke = uiStroke

	self:_paintSpeed()
end

function StrumUi:_paintSpeed()
	if not self.speedBox then return end
	local skin = Theme.skin()
	self.speedBox.BackgroundColor3 = skin.popupBg
	self.speedGroove.BackgroundColor3 = skin.woodBottom
	self.speedFill.BackgroundColor3 = skin.accent
	self.speedThumb.BackgroundColor3 = skin.accent
	self.speedThumbStroke.Color = skin.outline
	local speedValue = self:_speedValue()
	self.speedFill.Size = UDim2.new(1, 0, speedValue / 100, 0)
	self.speedThumb.Position = UDim2.new(0.5, 0, 1 - speedValue / 100, 0)
	self.speedValue.Text = tostring(speedValue)
end

function StrumUi:_connectSpeed(callback)
	local speedHit = self.speedHit
	if not speedHit then return end
	local ctx = self.ctx
	local function setFromY(y) -- 2 equivalent calls inferred from this helper
		local y2 = speedHit.AbsoluteSize.Y
		if y2 <= 0 then return end
		local clamped = math.clamp((y - speedHit.AbsolutePosition.Y) / y2, 0, 1)
		local config = ctx.getConfig()
		config.strumSpeed = math.floor((1 - clamped) * 100 + 0.5)
		self:_paintSpeed()
	end
	callback(speedHit.InputBegan, function(input2)
		if input2.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		setFromY(input2.Position.Y) -- inferred equivalent call
		local v5
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				setFromY(input.Position.Y) -- inferred equivalent call
			end
		end)
		v5 = watchRelease(input2, function()
			inputChangedConnection:Disconnect()
			self.cancelers[v5] = nil
			ctx.saveConfig(ctx.getConfig())
		end)
		self.cancelers[v5] = true
	end)
end

function StrumUi:_rebuildLines()
	for _, stringLabel in ipairs(self.stringLabels) do
		stringLabel:Destroy()
	end
	self.stringLabels = {}
	local tuning = self.ctx.getTuning()
	local count = #tuning
	self.stringCount = count
	self.neck.set(count, self.ctx.instrument)
	for i = 1, count do
		local label = UiKit.newLabel(
			self.area,
			v4[tuning[i] % 12 + 1],
			UDim2.new(0, 4, (i - 0.5) / count * 0.86, -9),
			UDim2.fromOffset(28, 18),
			16
		)
		styled(label, "caption") -- inferred equivalent call
		label.TextXAlignment = Enum.TextXAlignment.Center
		VB_UI.corner(label, "full")
		label.BackgroundTransparency = 0.1
		self.stringLabels[i] = label
	end
	self.gesture:setGeometry(self.area.AbsoluteSize.Y * 0.86, count)
	if self.sk then self:_paint(self.sk) end
end

function StrumUi:_paint(sk)
	self.sk = sk
	self.root.BackgroundColor3 = sk.popupBg
	self.neck.paint(sk)
	for _, stringLabel in ipairs(self.stringLabels) do
		stringLabel.TextColor3, stringLabel.BackgroundColor3 = sk.keyText, sk.openZone
	end
	self.foot.BackgroundColor3 = sk.popupBg
	local hint = self.hint
	local readout = self.readout
	hint.TextColor3, readout.TextColor3 = sk.hint, sk.text
	self.scroller.ScrollBarImageColor3 = sk.accent
	self:_paintSpeed()
	self:refresh()
end

function StrumUi:_connect()
	local ctx = self.ctx
	local strum = ctx.strum
	local function on(object, fn) -- 7 equivalent calls inferred from this helper
		self.conns[#self.conns + 1] = object:Connect(fn)
	end

	on(self.area:GetPropertyChangedSignal("AbsoluteSize"), function() -- inferred equivalent call
		self.gesture:setGeometry(self.area.AbsoluteSize.Y * 0.86, self.stringCount)
	end)
	on(self.slotsHolder:GetPropertyChangedSignal("AbsoluteSize"), function() self:_layoutSlots() end) -- inferred equivalent call
	self.unsub = {
		strum:onChanged(function() self:refresh() end),
		strum:onPluck(self.neck.pluck),
	}

	for i, pill in ipairs(self.pills) do
		on(pill.btn.InputBegan, function(input2) -- inferred equivalent call
			if not isPointer(input2) then -- inferred equivalent call
				return
			end
			strum:pressBegin(i)

			local x = input2.Position.X
			local x2 = self.scroller.CanvasPosition.X
			local flag = false
			self.pointerBusy = true
			local connection, v5
			local function onMove(position)
				local v6 = position.X - x
				if not flag and math.abs(v6) > 10 then
					flag = true
					strum:pressCancel(i)
				end
				if flag and input2.UserInputType == Enum.UserInputType.MouseButton1 then
					self:_scrollTo((x2 - v6) / self:_scale())
				end
			end
			if input2.UserInputType == Enum.UserInputType.Touch then
				connection = input2.Changed:Connect(function(p)
					if p == "Position" then onMove(input2.Position) end
				end)
			else
				connection = UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement then
						onMove(input.Position)
					end
				end)
			end
			v5 = watchRelease(input2, function()
				connection:Disconnect()
				self.pointerBusy = false
				self.cancelers[v5] = nil
				strum:pressEnd(i)
			end)
			self.cancelers[v5] = true
		end)
	end

	local area = self.area
	on(area.InputBegan, function(input2) -- inferred equivalent call
		if not isPointer(input2) then -- inferred equivalent call
			return
		end
		local v5 = input2.Position.X - area.AbsolutePosition.X
		local v6 = input2.Position.Y - area.AbsolutePosition.Y
		local rowAt = self.gesture:rowAt(v6)
		if rowAt then
			strum:onPlucks({
				{ string = self.gesture:stringOfRow(rowAt), row = rowAt, dir = 1, speed01 = 0.5, order = 1, offset = 0 },
			})
		end
		self.gesture:began(input2, v5, v6, os.clock(), rowAt)
		local connection, v7
		local function onMove(position)
			local v8 = position.X - area.AbsolutePosition.X
			local v9 = position.Y - area.AbsolutePosition.Y
			local x = area.AbsoluteSize.X
			local y = area.AbsoluteSize.Y
			if v8 < -0.1 * x or 1.1 * x < v8 or v9 < -0.25 * y or 1.25 * y < v9 then
				v7()
				return
			end
			strum:onPlucks(self.gesture:moved(input2, v8, v9, os.clock()))
		end
		if input2.UserInputType == Enum.UserInputType.Touch then
			connection = input2.Changed:Connect(function(p)
				if p == "Position" then onMove(input2.Position) end
			end)
		else
			connection = UserInputService.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement then
					onMove(input.Position)
				end
			end)
		end
		v7 = watchRelease(input2, function()
			connection:Disconnect()
			self.gesture:ended(input2)
			self.cancelers[v7] = nil
		end)
		self.cancelers[v7] = true
	end)

	on(UserInputService.WindowFocusReleased, function() self:cancelInputs() end) -- inferred equivalent call

	on(self.edit.btn.Activated, function() self:openEditor() end) -- inferred equivalent call
	self:_connectSpeed(on)
	if self.styleBtn then
		on(self.styleBtn.btn.Activated, function() -- inferred equivalent call
			local config = ctx.getConfig()
			local BASS_STYLES = ctx.Chords.BASS_STYLES
			local v5 = 1
			for i, bassStyle in ipairs(BASS_STYLES) do
				if bassStyle == config.bass.style then v5 = i end
			end
			config.bass.style = BASS_STYLES[v5 % #BASS_STYLES + 1]
			ctx.saveConfig(config)
			strum:setConfig(config)
		end)
	end
end

function StrumUi:cancelInputs()
	local v5 = {}
	for k in pairs(self.cancelers) do
		v5[#v5 + 1] = k
	end
	for _, v6 in ipairs(v5) do
		v6()
	end
	self.gesture:cancel()
	self.ctx.strum.core:cancelPresses()
end

function StrumUi:refresh()
	local ctx = self.ctx
	local skin = Theme.skin()
	local chords = ctx.Chords
	local core = ctx.strum.core
	if #ctx.getTuning() ~= self.stringCount then self:_rebuildLines() end
	local slots = core:slots()
	local activeSlot = core:activeSlot()
	for i, pill in ipairs(self.pills) do
		local slot = slots[i]
		pill.setText(chords.name(slot.r, slot.t, slot.b))
		pill.setOn(i == activeSlot)
		pill.setMarked(i ~= activeSlot and i == core.selected)
		pill.badge.TextColor3 = i == activeSlot and skin.accentText or skin.hint
	end
	if activeSlot ~= self.lastActive then
		self.lastActive = activeSlot
		if not self.pointerBusy then self:_reveal(activeSlot) end
	end
	self:_paintSpeed()
	local slot = slots[activeSlot]
	self.readout.Text = chords.longName(slot.r, slot.t, slot.b)
	if self.styleBtn then
		self.styleBtn.setValue(chords.BASS_STYLE_LABEL[ctx.getConfig().bass.style] or chords.BASS_STYLE_LABEL.root)
	end
end

function StrumUi:setVisible(visible)
	self.root.Visible = if visible then true else false
	if self.speedBox then self.speedBox.Visible = self.root.Visible end
	if not visible then
		self:cancelInputs()
		self.win.Visible = false
	end
end

function StrumUi:openEditor()
	self.win.Visible = true
end

function StrumUi:_buildEditor()
	local ctx = self.ctx
	local chords = ctx.Chords
	local strum = ctx.strum
	local instrument = ctx.instrument

	local modal = UiKit.newModal(ctx.gui, instrument == "bass" and "Edit bass chords" or "Edit chords")
	modal.Name = "StrumEditor_" .. instrument
	modal.Position, modal.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.96, 0.98)
	for _, uiSizeConstraint in ipairs(modal:GetChildren()) do
		if uiSizeConstraint:IsA("UISizeConstraint") then
			local vector2 = Vector2.new(820, 460)
			local vector2_2 = Vector2.new(300, 230)
			uiSizeConstraint.MaxSize = vector2
			uiSizeConstraint.MinSize = vector2_2
		end
	end
	modal.Active = true
	self.win = modal

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position, frame.Size = UDim2.fromOffset(10, 46), UDim2.new(1, -20, 1, -56)
	frame.ZIndex = 31
	frame.Parent = modal

	local v5 = {}
	local v6 = 1
	local v7 = 1
	local v8 = {}
	local v9 = {}
	local v10 = {}
	local frames = {}
	local valuesByKey = {}
	local v11 = {}

	local function group(name, xScale, xScale2, yScale, yScale2)
		local frame2 = VB_UI.new("Frame", frame, {
			Name = name,
			Position = UDim2.new(xScale, xScale > 0 and 8 or 0, yScale, -56 * yScale),
			Size = UDim2.new(xScale2, xScale > 0 and -8 or -4, yScale2, -56 * yScale2),
			ZIndex = 32,
		})
		styled(UiKit.newLabel(frame2, name, UDim2.fromOffset(2, 0), UDim2.new(1, -4, 0, 20), 32), "caption") -- inferred equivalent call
		return VB_UI.new("Frame", frame2, {
			Name = "Rows",
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 1, -26),
			ZIndex = 32,
		})
	end
	local function cell(parent, p, p2, p3, p4) -- 1 equivalent call inferred from this helper
		p4.parent = parent
		p4.z = 33
		p4.radius = 8
		p4.pos = UDim2.new((p - 1) % p2 / p2, 0, (p - 1) // p2 / p3, 0)
		p4.size = UDim2.new(1 / p2, -4, 1 / p3, -5)
		return UiKit.button(p4)
	end
	local parent = group("Your chords", 0, 0.32, 0, 1)
	local parent2 = group("Root", 0.32, 0.6799999999999999, 0, 0.36)
	local v12 = group("Type", 0.32, 0.6799999999999999, 0.36, 0.38)
	local parent3 = group("Bass note", 0.32, 0.6799999999999999, 0.74, 0.26)
	for i = 1, chords.SLOT_COUNT do
		v8[i] = cell(parent, i, 3, 4, { text = "" })
	end
	for i = 0, 11 do
		v9[i] = cell(parent2, i + 1, 6, 2, { text = chords.ROOT_NAMES[i + 1], visual = "note" })
	end
	local frame2 = VB_UI.new("Frame", v12, {
		Name = "Tabs",
		Size = UDim2.fromScale(1, 0.5),
		ZIndex = 32,
	})
	for i, v13 in ipairs(v3) do
		v10[i] = cell(frame2, i, #v3, 1, { text = v13.name, visual = "tab" })
		local frame3 = VB_UI.new("Frame", v12, {
			Name = "Chips" .. v13.name,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 0.5),
			ZIndex = 32,
			Visible = false,
		})
		frames[i] = frame3
		valuesByKey[i] = {}
		for j, kind in ipairs(v13.types) do
			valuesByKey[i][j] = cell(frame3, j, #v13.types, 1, { text = kind })
		end
	end

	local v13 = cell(parent3, 1, 7, 1, { text = "Root" }) -- inferred equivalent call
	local frame3 = VB_UI.new("Frame", parent3, {
		Name = "Notes",
		Position = UDim2.fromScale(1 / 7, 0),
		Size = UDim2.fromScale(6 / 7, 1),
		ZIndex = 32,
	})
	for i = 0, 11 do
		v11[i] = cell(frame3, i + 1, 12, 1, { text = chords.ROOT_NAMES[i + 1] })
	end
	local label = UiKit.newLabel(frame, "", UDim2.new(0, 2, 1, -54), UDim2.new(0.42, -6, 0, 54), 32)
	styled(label, "caption") -- inferred equivalent call
	label.TextWrapped = true
	label.TextTruncate = Enum.TextTruncate.None
	local v14 = {}
	for i, v15 in ipairs({
		{ "PREVIEW", "Listen" },
		{ "RESET SLOT", "Reset chord" },
		{ "RESET ALL", "Reset all" },
		{ "SAVE", "Save" },
	}) do
		v14[v15[1]] = UiKit.button({
			parent = frame,
			text = v15[2],
			name = v15[1],
			pos = UDim2.new(0.42 + (i - 1) * 0.145, 0, 1, -48),
			size = UDim2.new(0.145, -5, 0, 44),
			z = 32,
			radius = 8,
		})
	end

	local function describe()
		local v15 = v5[v6]
		local tuning = ctx.getTuning()
		local range, hi = ctx.getRange()
		local notesForChord = strum.core:notesForChord(v15.r, v15.t, v15.b)
		local v16 = {}
		for i, v17 in ipairs(notesForChord) do
			v16[i] = chords.noteName(v17.midi)
		end
		local v17 = chords.longName(v15.r, v15.t, v15.b) .. "\n"
		if instrument == "guitar" or ctx.getConfig().bass.style == "full" then
			local voicing = chords.voicing(v15.r, v15.t, tuning, {
				instrument = instrument,
				lo = range,
				hi = hi,
				maxFret = if instrument == "bass" then 7 else nil,
				bass = v15.b,
			})
			if voicing then
				local v18 = {}
				for i = 1, #tuning do
					v18[i] = voicing.frets[i] < 0 and "x" or tostring(voicing.frets[i])
				end
				v17 ..= "Frets: " .. table.concat(v18, " ") .. "     "
			end
		end
		return v17 .. "Notes: " .. (#v16 > 0 and table.concat(v16, " ") or "none in range")
	end

	local function refreshEditor()
		local v15 = v5[v6]
		for i, v16 in ipairs(v8) do
			v16.setText(i .. "  " .. chords.name(v5[i].r, v5[i].t, v5[i].b))
			v16.setOn(i == v6)
		end
		for k, v16 in pairs(v9) do
			v16.setOn(v15.r == k)
		end
		for i, v16 in ipairs(v10) do
			v16.setOn(i == v7)
			frames[i].Visible = i == v7
		end
		for i, list in ipairs(valuesByKey) do
			for j, item in ipairs(list) do
				local kind = v3[i].types[j]
				item.setText(chords.name(v15.r, kind))
				item.setOn(v15.t == kind)
			end
		end
		v13.setOn(v15.b == nil)
		for k, v16 in pairs(v11) do
			v16.setOn(v15.b == k)
		end
		v14.SAVE.setOn(true)
		label.Text = describe()
	end

	local function loadWork()
		v5 = {}
		for i, slot in ipairs(ctx.getConfig()[instrument].slots) do
			v5[i] = { r = slot.r, t = slot.t, b = slot.b }
		end
		v7 = catOf(v5[v6].t)
		refreshEditor()
	end
	modal:GetPropertyChangedSignal("Visible"):Connect(function()
		if modal.Visible then loadWork() end
	end)
	loadWork()

	for i, v15 in ipairs(v8) do
		v15.btn.Activated:Connect(function()
			v6 = i
			v7 = catOf(v5[i].t)
			refreshEditor()
		end)
	end
	for k, v15 in pairs(v9) do
		v15.btn.Activated:Connect(function()
			v5[v6].r = k
			if v5[v6].b == k then v5[v6].b = nil end
			refreshEditor()
		end)
	end
	for i, v15 in ipairs(v10) do
		v15.btn.Activated:Connect(function()
			v7 = i
			refreshEditor()
		end)
	end
	for i, list in ipairs(valuesByKey) do
		for j, item in ipairs(list) do
			local v15 = j
			item.btn.Activated:Connect(function()
				v5[v6].t = v3[i].types[v15]
				refreshEditor()
			end)
		end
	end
	v13.btn.Activated:Connect(function()
		v5[v6].b = nil
		refreshEditor()
	end)
	for k, v15 in pairs(v11) do
		v15.btn.Activated:Connect(function()
			if k == v5[v6].r then
				v5[v6].b = nil
			else
				v5[v6].b = k
			end
			refreshEditor()
		end)
	end
	v14.PREVIEW.btn.Activated:Connect(function() strum:previewChord(v5[v6].r, v5[v6].t, v5[v6].b) end)
	v14["RESET SLOT"].btn.Activated:Connect(function()
		v5[v6] = chords.defaultSlot(v6)
		v7 = catOf(v5[v6].t)
		refreshEditor()
	end)
	v14["RESET ALL"].btn.Activated:Connect(function()
		v5 = chords.defaultSlots()
		v7 = catOf(v5[v6].t)
		refreshEditor()
	end)
	v14.SAVE.btn.Activated:Connect(function()
		local config = ctx.getConfig()
		for i = 1, chords.SLOT_COUNT do
			config[instrument].slots[i] = { r = v5[i].r, t = v5[i].t, b = v5[i].b }
		end
		ctx.saveConfig(config)
		strum:setConfig(config)
		modal.Visible = false
		self:refresh()
	end)
end

function StrumUi.makeBassStyleControl(parent, data, zIndex)
	local chords = data.Chords
	local bassStrumStyle = Instance.new("Frame")
	bassStrumStyle.Name = "BassStrumStyle"
	bassStrumStyle.BackgroundTransparency = 1
	bassStrumStyle.Size = UDim2.new(1, 0, 0, 50)
	bassStrumStyle.ZIndex = zIndex or 32
	bassStrumStyle.Parent = parent
	local buttonsByBassStyle = {}
	local function refresh()
		local style = data.getConfig().bass.style
		for k, v5 in pairs(buttonsByBassStyle) do
			v5.setOn(k == style)
		end
	end
	for i, bassStyle in ipairs(chords.BASS_STYLES) do
		local button = UiKit.button({
			parent = bassStrumStyle, text = chords.BASS_STYLE_LABEL[bassStyle], pos = UDim2.new((i - 1) / 3, 0, 0, 0),
			size = UDim2.new(1 / 3, -4, 1, -3), z = (zIndex or 32) + 1,
			radius = 10,
		})
		buttonsByBassStyle[bassStyle] = button
		button.btn.Activated:Connect(function()
			local config = data.getConfig()
			config.bass.style = bassStyle
			data.saveConfig(config)
			data.strum:setConfig(config)
			refresh()
		end)
	end
	refresh()
	return bassStrumStyle, refresh
end

function StrumUi:destroy()
	self.destroyed = true
	self:cancelInputs()
	for _, v5 in ipairs(self.unsub or {}) do
		v5()
	end
	for _, conn in ipairs(self.conns) do
		conn:Disconnect()
	end
	self.conns = {}
	if self.win then self.win:Destroy() end
	if self.speedBox then self.speedBox:Destroy() end
	if self.root then self.root:Destroy() end
end

return StrumUi