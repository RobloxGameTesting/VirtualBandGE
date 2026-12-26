local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TweenService = game:GetService("TweenService")
local VB_Settings = require(ReplicatedStorage:WaitForChild("VB_Settings"))
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local UiKit = require(script.Parent.UiKit)
local rect = UiKit.rect
local newLabel = UiKit.newLabel
local newPopup = UiKit.newPopup
local isTap = UiKit.isTap
local screen = require(ReplicatedStorage:WaitForChild("VB_AutoLayout")).screen
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))

local PEDALS = State.PEDALS

local PedalBoard = {}

local color = Color3.fromRGB(255, 190, 70)

local v = {
	["dist.Level"] = "%", ["dist.Tone"] = "dB", ["dist.Out"] = "dB",
	["trem.Duty"] = "%", ["reverb.Kind"] = "type", ["drive.Out"] = "dB",
	["chorus.Depth"] = "%", ["chorus.Mix"] = "%", ["chorus.Rate"] = "Hz",
	["flange.Depth"] = "%", ["flange.Mix"] = "%", ["flange.Rate"] = "Hz",
	["trem.Depth"] = "%", ["trem.Frequency"] = "Hz",
	["delay.Delay"] = "ms", ["delay.Feedback"] = "%", ["delay.WetLevel"] = "dB",
	["reverb.DecayTime"] = "s", ["reverb.WetLevel"] = "dB",
	["whammy.Mode"] = "mode", ["whammy.Glide"] = "ms", ["whammy.Speed"] = "x",
	["wah.Sweep"] = "%", ["wah.Auto"] = "Hz",
	["octave.Blend"] = "%", ["octave.Dry"] = "%",
	["fuzz.Fuzz"] = "%", ["fuzz.Tone"] = "dB",
	["comp.Sustain"] = "%", ["comp.Level"] = "dB",
	["eq.Low"] = "dB", ["eq.Mid"] = "dB", ["eq.High"] = "dB",
	["drive.Drive"] = "%", ["drive.Tone"] = "dB",
	["stutter.Frequency"] = "Hz", ["stutter.Duty"] = "%", ["stutter.Depth"] = "%",
	["harmony.Interval"] = "iv", ["harmony.Blend"] = "%",
	["shimmer.Decay"] = "s", ["shimmer.Mix"] = "dB", ["shimmer.Glow"] = "%",

	["freeze.Time"] = "hold", ["freeze.Level"] = "%", ["freeze.Attack"] = "s", ["freeze.Decay"] = "s",
	["looper.Length"] = "bars", ["looper.Level"] = "%", ["looper.Mode"] = "lmode", ["looper.Tempo"] = "bpm", ["looper.Count"] = "count",
}
local v2 = { { 3, "m3" }, { 4, "M3" }, { 5, "P4" }, { 7, "P5" }, { 12, "8ve" } }

local v3
local function whammyModule() -- 2 equivalent calls inferred from this helper
	if v3 == nil then
		local success, whammy = pcall(require, script.Parent:FindFirstChild("Whammy"))
		v3 = success and whammy or false
	end
	return v3 or nil
end

function PedalBoard.format(value, p, p2)
	local v4 = v[value.id .. "." .. p.prop]
	if v4 == "type" then
		return if p2 < 0.34 then "ROOM" elseif p2 < 0.67 then "PLATE" else "HALL"
	elseif v4 == "mode" then
		local v5 = whammyModule() -- inferred equivalent call
		return v5 and v5.modeAt(p2)[1] or "MODE"
	elseif v4 == "%" then
		return math.floor(p2 * 100 + 0.5) .. "%"
	elseif v4 == "ms" then
		return math.floor(p2 * 1000 + 0.5) .. "ms"
	elseif v4 == "Hz" then
		return if p2 < 0.05 then "OFF" else ("%.1fHz"):format(p2)
	elseif v4 == "dB" then
		return ("%+.0fdB"):format(p2)
	elseif v4 == "s" then
		return ("%.1fs"):format(p2)
	elseif v4 == "hold" then
		return if p.v >= 0.995 then "HOLD" else ("%.1fs"):format(p2)
	elseif v4 == "lmode" then
		return if p2 < 0.34 then "FREE" elseif p2 < 0.67 then "BARS" else "SYNC"
	elseif v4 == "bars" then
		local v5 = math.floor(p2 + 0.5)
		return v5 .. (v5 == 1 and " BAR" or " BARS")
	elseif v4 == "bpm" then
		return tostring(math.floor(p2 + 0.5))
	elseif v4 == "count" then
		local v5 = math.floor(p2 + 0.5)
		if v5 == 0 then return "OFF" end
		return v5 .. (v5 == 1 and " BAR" or " BARS")
	elseif v4 == "st" then
		return math.floor(p2 + 0.5) .. "st"
	elseif v4 == "x" then
		return ("%.1fx"):format(p2)
	elseif v4 == "iv" then
		local v5 = v2[1]
		for _, v6 in ipairs(v2) do
			if math.abs(v6[1] - p2) < math.abs(v5[1] - p2) then v5 = v6 end
		end
		return v5[2]
	end
	return math.floor(p.v * 100 + 0.5) .. "%"
end

for _, pedal in ipairs(PEDALS) do
	for _, param in ipairs(pedal.params) do
		param.default = param.v
	end
end

local PedalLook = require(script.Parent.PedalLook)
local PAINTS = PedalLook.PAINTS
PedalBoard.scopes = {}
local drawBodiesById = {}
function PedalBoard.repaint()
	for _, v4 in pairs(drawBodiesById) do
		v4()
	end
end

function PedalBoard.snapshot()
	local v4 = {}
	for i, pedal in ipairs(PEDALS) do
		local values = { State.pedalOn[pedal.id] == true and State.usable(pedal) and pedal.id ~= "freeze" and pedal.id ~= "looper" and "1" or "0" }
		for _, param in ipairs(pedal.params) do
			values[#values + 1] = ("%.2f"):format(param.v)
		end
		v4[i] = table.concat(values, ",")
	end
	v4[#v4 + 1] = VB_Settings.orderText(State.pedalOrder)
	return table.concat(v4, ";")
end

function PedalBoard.applyText(p)
	local parts = VB_Settings.clampPedalText(p):split(";")
	for i, pedal in ipairs(PEDALS) do
		local parts2 = (parts[i] or ""):split(",")
		if #parts2 > 1 then
			State.pedalOn[pedal.id] = parts2[1] == "1" and State.usable(pedal) and not State.pedalHold[pedal.id] or nil
			for j, param in ipairs(pedal.params) do
				if param.ui and tonumber(parts2[j + 1]) then
					PedalBoard.setKnob(pedal, param, param.ui, tonumber(parts2[j + 1]), true)
				end
			end
		end
	end
	PedalBoard.setOrder(VB_Settings.orderFromText(parts[#PEDALS + 1]), true)
	Audio.applyPedals()
	State.hook("refreshUI")
end

local color2 = Color3.fromRGB(255, 176, 56)

local function shopOpen()
	local VB_EconomyConfig = ReplicatedStorage:FindFirstChild("VB_EconomyConfig")
	local success, result = pcall(function() return VB_EconomyConfig and require(VB_EconomyConfig) end)
	return success
		and result ~= nil
		and result.Enabled == true
		and result.Sections ~= nil
		and result.Sections.Pedals == true
end

local v4 = 0
local fn, v5, v6, v7
local v8
local v9 = false
local count = 0
local v10

function PedalBoard.parse(pedal, data, value): nil | number
	local value2 = tonumber((value:gsub(",", "."):match("[%+%-]?%d*%.?%d+")))
	if not value2 then return nil end
	local v11 = v[pedal.id .. "." .. data.prop]
	if v11 == "%" then
		value2 /= 100
	elseif v11 == "ms" then
		value2 /= 1000
	end
	if data.max == data.min then return nil end
	return math.clamp((value2 - data.min) / (data.max - data.min), 0, 1)
end

local v11
local function layoutBoxes()
	if not v11 then return end
	local count2 = 0
	local v12 = {}
	for i, v13 in ipairs(State.pedalOrder) do
		v12[v13] = i
	end
	for _, pedal in ipairs(PEDALS) do
		local v13 = v11[pedal.id]
		local mode = v13:FindFirstChild("Mode")
		if mode then mode.Text = State.pedalHold[pedal.id] and "HOLD" or "LATCH" end
		if v12[pedal.id] then
			v13.LayoutOrder = 100 + v12[pedal.id]
		else
			count2 += 1
			v13.LayoutOrder = count2
		end
	end
end

function PedalBoard.setOrder(p, p2)
	State.pedalOrder = VB_Settings.fullOrder(p)
	layoutBoxes()
	Audio.applyOrder(Audio.groups, State.pedalOrder)
	if not p2 then
		State.pedalsDirty = true
		State.changed()
	end
end
local v12, v13

local v14 = false
local ownerKey

function PedalBoard.setKnob(pedal, state, state2, value, p)
	local clamped = 1
	if state.cap and state.max ~= state.min then
		clamped = math.clamp((state.cap - state.min) / (state.max - state.min), 0, 1)
	end
	state.v = math.clamp(value, 0, clamped)
	state2.knob.Rotation = -135 + 270 * state.v
	state2.lbl.Text = state.label .. "\n" .. PedalBoard.format(pedal, state, State.valueAt(state, state.v))
	state2.lbl.TextColor3 = state.cap and state.v >= clamped - 0.001 and color or Color3.new(1, 1, 1)
	state2.top = clamped
	Audio.setParam(pedal, state)
	if not p then
		State.pedalsDirty = true
		State.changed()
	end
end

function PedalBoard.build(instance)
	local pedalBoard = newPopup(instance, UDim2.new(0, 0, 0, -6), 900, 250)
	local uiSizeConstraint = Instance.new("UISizeConstraint")
	if UiKit.dropDown then
		pedalBoard.AnchorPoint, pedalBoard.Position = Vector2.one, UDim2.fromScale(1, 1)
		pedalBoard.Size = UDim2.new(1, -92, 0, 250)
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = pedalBoard
		local function fitPop()
			local uiScale2 = instance:FindFirstChildOfClass("UIScale")
			local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
			if not (uiScale2 and screenGui) then return end
			local v15 = math.max(uiScale2.Scale, 0.01)
			local v16 = screen(screenGui)
			local v17 = (v16.w - instance.Size.X.Offset * v15) / 2
			uiScale.Scale = math.clamp(
				math.min(
					(v16.h - 16) / (v15 * 250),
					(instance.Size.X.Offset * v15 + v17 - 8) / ((instance.Size.X.Offset - 92) * v15)
				),
				1,
				math.max(1, 1 / v15)
			)
		end
		instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPop)
		pedalBoard:GetPropertyChangedSignal("Visible"):Connect(fitPop)
		local vector2 = Vector2.new(520, 250)
		local vector2_2 = Vector2.new(1100, 250)
		uiSizeConstraint.MinSize = vector2
		uiSizeConstraint.MaxSize = vector2_2
	else
		pedalBoard.Size = UDim2.new(0.92, 0, 0, 250)
		local vector2 = Vector2.new(640, 250)
		local vector2_2 = Vector2.new(1100, 250)
		uiSizeConstraint.MinSize = vector2
		uiSizeConstraint.MaxSize = vector2_2
	end
	uiSizeConstraint.Parent = pedalBoard
	pedalBoard.Name = "PedalBoard"

	local dropDown = UiKit.dropDown
	local v15 = VB_UI.playBar(pedalBoard)
	local header = v15.frame
	local frame = v15.frame
	local frame2 = v15.frame
	local udim = UDim2.fromOffset(4, 2)
	header.Name = "Header"
	frame.Position = udim
	frame2.ZIndex = 22
	local frame3 = v15.frame
	local uiStroke = v15.frame.UIStroke
	local frame4 = v15.frame
	frame3.BackgroundTransparency = 1
	uiStroke.Enabled = false
	frame4.Active = false
	if not dropDown then v15.label("sliders", "Pedalboard") end
	local function goShop()
		pedalBoard.Visible = false
		local humanoid = State.player.Character and State.player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid:UnequipTools() end
		task.delay(0.25, function()
			local VB_OpenShop = ReplicatedStorage:FindFirstChild("VB_OpenShop")
			if VB_OpenShop then VB_OpenShop:Fire("pedals") end
		end)
	end
	local showPresets, setPainting
	local button = v15.button({
		id = "PRESETS",
		text = "Presets",
		icon = "bookmark",
		iconOnly = dropDown,
		on = function() showPresets() end,
	})
	local button2 = v15.button({
		id = "PAINT",
		text = "Paint",
		icon = "palette",
		iconOnly = dropDown,
		on = function() setPainting() end,
	})
	local button3 = v15.button({ id = "ALLOFF", text = "All off", icon = "power", iconOnly = dropDown })
	v15.button({
		id = "FLOOR",
		text = "Floor",
		icon = "down",
		iconOnly = dropDown,
		on = function() State.hook("floorBoard") end,
	})
	local button4 = v15.button({
		id = "RESET",
		text = "Pedals back in order",
		icon = "refresh",
		iconOnly = true,
		on = function() PedalBoard.setOrder(nil) end,
	})
	local button5 = v15.button({ id = "UndoPreset", text = "Undo the preset", icon = "undo", iconOnly = true })
	button5.btn.Visible = false
	local stepper = v15.stepper({
		id = "Volume",
		label = "Volume",
		get = function(): string return math.floor(State.volume * 100 + 0.5) .. " %" end,
		step = function(dt)
			State.volume = math.clamp(math.floor((State.volume + dt * 0.1) * 100 + 0.5) / 100, 0.1, 1.5)
			State.hook("refreshUI")
			State.changed()
		end,
	})
	stepper()

	VB_UI.text(v15.frame, "Abuse = Ban", "strong", { Name = "AbuseWarning", tx = "Bad", LayoutOrder = 50 })
	local button6 = v15.button({
		id = "GETMORE",
		text = "Get more pedals",
		icon = "cart",
		iconOnly = true,
		order = 60,
		on = goShop,
	})
	button6.btn.Visible = shopOpen()
	v15.button({
		id = "Close",
		text = "Close",
		icon = "close",
		iconOnly = true,
		order = 70,
		on = function() pedalBoard.Visible = false end,
	})
	local function fitHeader()
		local v16 = math.max(pedalBoard.AbsoluteSize.Y / 250, 0.01)
		v15.fit(pedalBoard.AbsoluteSize.X - v16 * 8, 1, v16)
	end
	pedalBoard:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHeader)
	v15.onResize(fitHeader)

	local pedals = Instance.new("ScrollingFrame")
	pedals.Name = "Pedals"
	pedals.BackgroundTransparency = 1
	pedals.BorderSizePixel = 0
	pedals.Position, pedals.Size = UDim2.fromOffset(8, 58), UDim2.new(1, -16, 1, -64)
	pedals.ScrollingDirection = Enum.ScrollingDirection.X
	pedals.ScrollBarThickness = 6
	pedals.CanvasSize = UDim2.new()
	pedals.AutomaticCanvasSize = Enum.AutomaticSize.X
	pedals.ZIndex = 21
	pedals.Parent = pedalBoard
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.Padding = UDim.new(0, 18)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = pedals

	local ui = {}
	local v16 = {}

	local v17 = false
	local v18 = require(script.Presets).build(pedalBoard, 58, PedalBoard, function()
		if shopOpen() then goShop() end
	end, button5.btn)
	function showPresets(visible)
		if visible == nil then visible = not v18.pane.Visible end
		v18.pane.Visible = visible
		pedals.Visible = not visible
		button.setOn(visible)
		button4.btn.Visible = not visible
		if visible then
			setPainting(false)
			v18.refresh()
		else
			button5.btn.Visible = false
		end
	end
	button3.btn.Activated:Connect(function()
		State.hook("looperButton", "stop")
		for _, pedal in ipairs(PEDALS) do
			State.pedalOn[pedal.id] = nil
		end
		Audio.applyPedals()
		State.hook("refreshUI")
	end)

	local function endCap(name, p, layoutOrder)
		local frame5 = Instance.new("Frame")
		frame5.Name = name
		frame5.LayoutOrder = layoutOrder
		frame5.Size = UDim2.new(0, 50, 1, -12)
		frame5.BackgroundTransparency = 1
		frame5.ZIndex = 21
		frame5.Parent = pedals
		local v19 = newLabel(frame5, p, UDim2.fromOffset(0, 96), UDim2.new(1, 0, 0, 40), 22)
		v19.TextXAlignment = Enum.TextXAlignment.Center
		return frame5
	end

	local function cable(p)
		local v19 = rect(
			p,
			"Cable",
			Color3.fromRGB(20, 20, 20),
			UDim2.fromOffset(18, 5),
			UDim2.fromOffset(-18, 116),
			Vector2.new(0, 0.5),
			23
		)
		for _, v20 in ipairs({ 0, 1 }) do
			local v21 = rect(
				v19,
				"Jack",
				Color3.fromRGB(205, 205, 210),
				UDim2.fromOffset(7, 11),
				UDim2.new(v20, 0, 0.5, 0),
				Vector2.new(v20, 0.5),
				24
			)
			local uiCorner = Instance.new("UICorner", v21)
			uiCorner.CornerRadius = UDim.new(0, 2)
		end
	end
	endCap("GuitarEnd", "GUITAR\nOUT >", 0)
	cable(endCap("AmpEnd", "> AMP\nIN", 1000))

	local set = {}
	for _, v19 in ipairs(VB_Settings.DEFAULT_ORDER) do
		set[v19] = true
	end
	local v19, v20, joined

	local function moveTo(x)
		local clone = table.clone(State.pedalOrder)
		table.remove(clone, table.find(clone, v19))
		local found
		local v21 = 0
		for i, v22 in ipairs(clone) do
			local v23 = v16[v22]
			if v23.Visible then
				if x < v23.AbsolutePosition.X + v23.AbsoluteSize.X / 2 then
					found = i
					break
				end

				v21 = i
			end
		end
		table.insert(clone, found or v21 + 1, v19)
		State.pedalOrder = clone
		layoutBoxes()
		local x2 = pedals.AbsolutePosition.X
		local v22 = pedals.AbsolutePosition.X + pedals.AbsoluteSize.X
		if x < x2 + 40 then
			pedals.CanvasPosition -= Vector2.new(14, 0)
		elseif v22 - 40 < x then
			pedals.CanvasPosition += Vector2.new(14, 0)
		end
	end

	UserInputService.InputChanged:Connect(function(input)
		if v19 and UiKit.ownsMove(v20, input) then moveTo(input.Position.X) end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if not (v19 and UiKit.ownsEnd(v20, input)) then return end
		v16[v19].BackgroundTransparency = 0
		local v21 = table.concat(State.pedalOrder, ",") ~= joined
		v19 = nil
		v20 = nil
		pedals.ScrollingEnabled = true
		if v21 then PedalBoard.setOrder(State.pedalOrder) end
	end)

	local color3 = Color3.fromRGB(236, 238, 242)
	local color4 = Color3.fromRGB(120, 122, 130)
	local function lighter(p, alpha) -- 1 equivalent call inferred from this helper
		return p:Lerp(Color3.new(1, 1, 1), alpha)
	end
	local function darker(p, alpha)
		return p:Lerp(Color3.new(0, 0, 0), alpha)
	end
	local function round(parent, udim2) -- 17 equivalent calls inferred from this helper
		local uiCorner = Instance.new("UICorner", parent)
		uiCorner.CornerRadius = udim2 or UDim.new(0.5, 0)
	end
	local function chrome(parent, rotation)
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color3), ColorSequenceKeypoint.new(0.55, Color3.fromRGB(170, 172, 180)),
			ColorSequenceKeypoint.new(1, color4),
		})
		uiGradient.Rotation = rotation or 45
		uiGradient.Parent = parent
	end
	local color5 = Color3.fromRGB(245, 240, 230)

	for i, pedal in ipairs(PEDALS) do
		local frame5 = Instance.new("Frame")
		frame5.Name = pedal.id
		frame5.LayoutOrder = i
		local isLooper = pedal.id == "looper"
		local v21 = if isLooper then 0.72 else 0.5
		frame5.Size = UDim2.new(0, isLooper and 304 or #pedal.params >= 4 and 182 or 142, 1, -12)
		frame5.BackgroundColor3 = Color3.new(1, 1, 1)
		frame5.BorderSizePixel = 0
		frame5.ZIndex = 21
		frame5.Visible = State.usable(pedal)
		frame5.Parent = pedals
		v16[pedal.id] = frame5
		round(frame5, UDim.new(0, 10)) -- inferred equivalent call
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Parent = frame5
		local function bodyColor() -- 1 equivalent call inferred from this helper
			return PAINTS[State.pedalPaint[pedal.id] or 0] or pedal.color
		end
		local art = PedalLook.art(frame5, pedal.id, 21)
		if art then
			art.AnchorPoint = Vector2.new(0.5, 0)
			art.Position, art.Size = UDim2.fromScale(v21, 0), UDim2.new(0, 142, 1, 0)
		end
		local uiStroke2 = Instance.new("UIStroke")
		uiStroke2.Color = Color3.fromRGB(12, 12, 12)
		uiStroke2.Thickness = 2
		uiStroke2.Parent = frame5
		local v22 = rect(
			frame5,
			"Bevel",
			Color3.new(1, 1, 1),
			UDim2.new(1, -18, 0, 2),
			UDim2.new(0.5, 0, 0, 3),
			Vector2.new(0.5, 0),
			22
		)
		v22.BackgroundTransparency = 0.6
		round(v22, UDim.new(0, 1)) -- inferred equivalent call

		for j, v23 in ipairs({
			{ 0, 0 },
			{ 1, 0 },
			{ 0, 1 },
			{
				1,
				1,
			},
		}) do
			local parent = rect(
				frame5,
				"Screw",
				pedal.paid and color2 or Color3.new(1, 1, 1),
				UDim2.fromOffset(9, 9),
				UDim2.new(v23[1], v23[1] == 0 and 7 or -7, v23[2], v23[2] == 0 and 7 or -7),
				Vector2.new(v23[1], v23[2]),
				23
			)
			round(parent) -- inferred equivalent call

			if not pedal.paid then chrome(parent) end
			local uiStroke3 = Instance.new("UIStroke")
			uiStroke3.Color = Color3.fromRGB(30, 30, 30)
			uiStroke3.Thickness = 1
			uiStroke3.Parent = parent
			local v24 = rect(
				parent,
				"Slot",
				Color3.fromRGB(40, 40, 44),
				UDim2.fromOffset(7, 2),
				UDim2.fromScale(0.5, 0.5),
				Vector2.new(0.5, 0.5),
				24
			)
			v24.Rotation = 25 + j * 37
		end
		local lastValue = false
		local function drawBody()
			local v23 = bodyColor() -- inferred equivalent call
			uiGradient.Color = PedalLook.gradient(v23)
			uiStroke2.Color = lastValue and lighter(v23, 0.62) or pedal.paid and color2 or Color3.fromRGB(12, 12, 12) -- inferred equivalent call
			uiStroke2.Thickness = if lastValue or pedal.paid then 3 else 2
		end
		drawBodiesById[pedal.id] = drawBody
		drawBody()

		local parent = rect(
			frame5,
			"NamePlate",
			Color3.fromRGB(14, 14, 16),
			UDim2.new(1, -34, 0, 20),
			UDim2.new(0.5, 0, 0, 8),
			Vector2.new(0.5, 0),
			22
		)
		round(parent, UDim.new(0, 4)) -- inferred equivalent call
		local uiStroke3 = Instance.new("UIStroke")
		uiStroke3.Color = pedal.paid and color2 or Color3.fromRGB(150, 150, 158)
		uiStroke3.Thickness = 1
		uiStroke3.Parent = parent
		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Size = UDim2.new(1, -6, 1, 0)
		title.Position = UDim2.fromOffset(3, 0)
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextColor3 = pedal.paid and color2 or Color3.new(1, 1, 1)
		title.Text = pedal.name
		title.ZIndex = 23
		title.Parent = parent
		local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
		uiTextSizeConstraint.MaxTextSize = 13
		uiTextSizeConstraint.Parent = title
		local logo = PedalLook.logo(parent, pedal.id, 23)
		if logo then
			logo.Size, logo.Position = UDim2.new(1, -8, 1, -2), UDim2.fromOffset(4, 1)
			logo.ImageColor3 = pedal.paid and color2 or Color3.new(1, 1, 1)
			title.Visible = false
		end
		local brand = PedalLook.brand(frame5, 22)
		brand.AnchorPoint = Vector2.new(0.5, 1)
		local udim2 = UDim2.fromOffset(46, 17)
		local udim3 = UDim2.new(if isLooper then 0.24 else 1, if isLooper then 0 else -27, 1, -4)
		brand.Size = udim2
		brand.Position = udim3
		brand.ImageTransparency = 0.12
		if not isLooper then brand.Position = UDim2.new(1, -30, 1, -16) end
		if pedal.paid then
			local trialTag = Instance.new("TextLabel")
			trialTag.Name = "TrialTag"
			trialTag.BackgroundColor3 = color2
			trialTag.BorderSizePixel = 0
			trialTag.Font = Enum.Font.GothamBold
			trialTag.TextSize = 10
			trialTag.TextColor3 = Color3.fromRGB(48, 26, 8)
			trialTag.Text = "TRIAL"
			trialTag.AnchorPoint = Vector2.new(0.5, 0)
			trialTag.Position, trialTag.Size = UDim2.new(0.5, 0, 0, 30), UDim2.fromOffset(48, 13)
			trialTag.Visible = false
			trialTag.ZIndex = 26
			trialTag.Parent = frame5
			round(trialTag, UDim.new(0, 6)) -- inferred equivalent call
		end

		cable(frame5)
		if set[pedal.id] then
			local grip = Instance.new("TextButton")
			grip.Name = "Grip"
			grip.Text = ""
			grip.BackgroundTransparency = 1
			grip.Size = UDim2.new(1, 0, 0, 32)
			grip.ZIndex = 25
			grip.Parent = frame5
			grip.InputBegan:Connect(function(input)
				if not isTap(input.UserInputType) then return end
				if v19 and UiKit.ownerAlive(v20) then return end
				v19, v20 = pedal.id, UiKit.ownerKey(input)
				joined = table.concat(State.pedalOrder, ",")
				pedals.ScrollingEnabled = false
				frame5.BackgroundTransparency = 0.35
			end)
		end

		local count2 = #pedal.params
		local v23 = if count2 >= 3 then 34 else 40

		for j, param in ipairs(pedal.params) do
			local udim4 = UDim2.new((j - 0.5) / count2, 0, 0, 60)

			local scale = Instance.new("Frame")
			scale.Name = "Scale"
			scale.BackgroundTransparency = 1
			scale.AnchorPoint = Vector2.new(0.5, 0.5)
			local udim5 = UDim2.fromOffset(v23 + 14, v23 + 14)
			scale.Position = udim4
			scale.Size = udim5
			scale.ZIndex = 22
			scale.Parent = frame5
			for k = 0, 10 do
				local v24 = math.rad(k * 27 + -135)
				local v25 = v23 / 2 + 4
				local v26 = k % 5 == 0
				local v27 = rect(
					scale,
					"Tick",
					color5,
					UDim2.fromOffset(v26 and 3 or 2, v26 and 3 or 2),
					UDim2.new(0.5, math.sin(v24) * v25, 0.5, -math.cos(v24) * v25),
					Vector2.new(0.5, 0.5),
					22
				)
				v27.BackgroundTransparency = if v26 then 0 else 0.3
				round(v27) -- inferred equivalent call
			end

			local parent2 = rect(
				frame5,
				"Skirt",
				Color3.new(1, 1, 1),
				UDim2.fromOffset(v23, v23),
				udim4,
				Vector2.new(0.5, 0.5),
				22
			)
			round(parent2) -- inferred equivalent call

			local uiGradient2 = Instance.new("UIGradient")
			uiGradient2.Color = ColorSequence.new(Color3.fromRGB(78, 78, 84), Color3.fromRGB(14, 14, 16))
			uiGradient2.Rotation = 60
			uiGradient2.Parent = parent2
			local uiStroke4 = Instance.new("UIStroke")
			uiStroke4.Color = Color3.fromRGB(200, 200, 200)
			uiStroke4.Thickness = 1.5
			uiStroke4.Parent = parent2

			local knob = Instance.new("TextButton")
			knob.Name = "Knob"
			knob.Text = ""
			knob.AutoButtonColor = false
			knob.BackgroundTransparency = 1
			knob.AnchorPoint = Vector2.new(0.5, 0.5)
			knob.Size = UDim2.fromOffset(v23, v23)
			knob.Position = udim4
			knob.ZIndex = 23
			knob.Parent = frame5
			local parent3 = rect(
				knob,
				"Cap",
				Color3.new(1, 1, 1),
				UDim2.new(1, -10, 1, -10),
				UDim2.fromScale(0.5, 0.5),
				Vector2.new(0.5, 0.5),
				23
			)
			round(parent3) -- inferred equivalent call

			local uiGradient3 = Instance.new("UIGradient")
			uiGradient3.Color = ColorSequence.new(Color3.fromRGB(64, 64, 70), Color3.fromRGB(8, 8, 10))
			uiGradient3.Rotation = 90
			uiGradient3.Parent = parent3
			round( -- inferred equivalent call
				rect(
					knob,
					"Tick",
					Color3.new(1, 1, 1),
					UDim2.new(0, 3, 0.42, 0),
					UDim2.new(0.5, 0, 0, 1),
					Vector2.new(0.5, 0),
					24
				),
				UDim.new(0, 1)
			)

			local textButton = Instance.new("TextButton")
			textButton.AutoButtonColor = false
			textButton.BackgroundTransparency = 1
			local udim6 = UDim2.new((j - 1) / count2, 0, 0, 60 + v23 / 2 + 5)
			local udim7 = UDim2.new(1 / count2, 0, 0, 26)
			textButton.Position = udim6
			textButton.Size = udim7
			textButton.Font = Enum.Font.GothamBold
			textButton.TextSize = 10
			textButton.TextColor3 = Color3.new(1, 1, 1)
			textButton.TextStrokeTransparency = 0.6
			textButton.ZIndex = 22
			textButton.Parent = frame5

			local ui2 = { knob = knob, lbl = textButton }
			param.ui = ui2
			PedalBoard.setKnob(pedal, param, ui2, param.v, true)
			local v24 = param
			textButton.Activated:Connect(function()
				local v25 = v[pedal.id .. "." .. v24.prop]
				if v25 == "count" then
					PedalBoard.setKnob(pedal, v24, ui2, if v24.v < 0.25 then 0.5 elseif v24.v < 0.75 then 1 else 0)
					return
				elseif v25 == "lmode" then
					PedalBoard.setKnob(pedal, v24, ui2, if v24.v < 0.34 then 0.5 elseif v24.v < 0.67 then 1 else 0)
					return
				elseif v25 == "type" then
					PedalBoard.setKnob(pedal, v24, ui2, if v24.v < 0.34 then 0.5 elseif v24.v < 0.67 then 1 else 0)
					return
				elseif v25 == "mode" then
					local v26 = whammyModule() -- inferred equivalent call
					if v26 then
						local _, v27 = v26.modeAt(v24.v)
						local v28 = v27 % #v26.MODES
						PedalBoard.setKnob(pedal, v24, ui2, v28 / (#v26.MODES - 1))
					end
					return
				elseif v25 == "iv" then
					return
				end
				local textBox = Instance.new("TextBox")
				textBox.Size, textBox.Position = textButton.Size, textButton.Position
				textBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
				textBox.TextColor3 = Color3.new(1, 1, 1)
				textBox.Font = Enum.Font.GothamBold
				textBox.TextSize = 12
				textBox.Text = ""
				textBox.PlaceholderText = v25 or "%"
				textBox.ClearTextOnFocus = false
				textBox.ZIndex = 26
				textBox.Parent = frame5
				textBox.FocusLost:Connect(function()
					local parsed = PedalBoard.parse(pedal, v24, textBox.Text)
					textBox:Destroy()
					if parsed then PedalBoard.setKnob(pedal, v24, ui2, parsed) end
				end)
				textBox:CaptureFocus()
			end)
			local v25 = 0
			local knobArea = Instance.new("TextButton")
			knobArea.Name = "KnobArea"
			knobArea.Text = ""
			knobArea.BackgroundTransparency = 1
			knobArea.AnchorPoint = Vector2.new(0.5, 0.5)
			local udim8 = UDim2.new(1 / count2, -2, 0, v23 + 16)
			knobArea.Position = udim4
			knobArea.Size = udim8
			knobArea.ZIndex = 22
			knobArea.Parent = frame5
			local v26 = param

			local function grab(input)
				if not isTap(input.UserInputType) then return end
				if fn and UiKit.ownerAlive(ownerKey) then return end
				local now = os.clock()
				if v13 == knob then
					v25 = 0
					v13 = nil
				end
				if now - v25 < 0.4 and v26.default ~= nil then
					v25 = 0
					PedalBoard.setKnob(pedal, v26, ui2, v26.default)
					return
				end
				v25 = now
				ownerKey = UiKit.ownerKey(input)
				pedals.ScrollingEnabled = false
				fn = function(p)
					PedalBoard.setKnob(pedal, v26, ui2, p)
					return v26.v
				end
				v4, v5, v6 = input.Position.X, input.Position.Y, v26.v
				v12 = input.Position.Y - input.Position.X
				PedalBoard.showing = {
					name = title,
					logo = logo,
					text = pedal.name,
					line = function()
						return v26.label .. "  " .. PedalBoard.format(pedal, v26, State.valueAt(v26, v26.v))
					end,
				}
				v8 = knob
				v9 = false
				v10 = uiStroke4
				count += 1
				local previousCount = count
				task.delay(0.45, function()
					if previousCount == count and fn and v13 ~= knob then
						v9 = true
						uiStroke4.Color = color
					end
				end)
				v7 = v26.v
				v14 = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
			end

			local v27 = param

			local function wheel(input)
				if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
				local v28 = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
				PedalBoard.setKnob(pedal, v27, ui2, v27.v + math.sign(input.Position.Z) * (v28 and 0.01 or 0.05))
			end
			for _, v28 in ipairs({ knob, knobArea }) do
				v28.InputBegan:Connect(grab)
				v28.InputChanged:Connect(wheel)
			end
			knobArea.MouseEnter:Connect(function()
				if UserInputService.MouseEnabled then pedals.ScrollingEnabled = false end
			end)
			knobArea.MouseLeave:Connect(function()
				if not v19 then pedals.ScrollingEnabled = true end
			end)
		end

		local parent2 = rect(
			frame5,
			"Bezel",
			Color3.new(1, 1, 1),
			UDim2.fromOffset(16, 16),
			UDim2.new(v21, 0, 0, 114),
			Vector2.new(0.5, 0.5),
			22
		)
		round(parent2) -- inferred equivalent call

		chrome(parent2, 120)
		local v24 = rect(
			frame5,
			"Light",
			Color3.fromRGB(70, 20, 20),
			UDim2.fromOffset(10, 10),
			UDim2.new(v21, 0, 0, 114),
			Vector2.new(0.5, 0.5),
			23
		)
		round(v24) -- inferred equivalent call

		local footswitch = Instance.new("TextButton")
		footswitch.Name = "Footswitch"
		footswitch.AutoButtonColor = false
		footswitch.BackgroundTransparency = 1
		footswitch.Text = ""
		footswitch.Font = Enum.Font.GothamBold
		footswitch.TextSize = 10
		footswitch.TextColor3 = Color3.new(1, 1, 1)
		footswitch.TextStrokeTransparency = 0.4
		footswitch.TextYAlignment = Enum.TextYAlignment.Bottom
		footswitch.AnchorPoint = Vector2.new(0.5, 0)
		footswitch.Position, footswitch.Size = UDim2.new(v21, 0, 0, 124), UDim2.fromOffset(62, 46)
		footswitch.ZIndex = 23
		footswitch.Parent = frame5
		local parent3 = rect(
			footswitch,
			"Nut",
			Color3.new(1, 1, 1),
			UDim2.fromOffset(38, 38),
			UDim2.new(0.5, 0, 0, 19),
			Vector2.new(0.5, 0.5),
			23
		)
		round(parent3) -- inferred equivalent call

		chrome(parent3, 45)
		local uiStroke4 = Instance.new("UIStroke")
		uiStroke4.Color = Color3.fromRGB(40, 40, 44)
		uiStroke4.Thickness = 1.5
		uiStroke4.Parent = parent3
		local parent4 = rect(
			footswitch,
			"Cap",
			Color3.new(1, 1, 1),
			UDim2.fromOffset(26, 26),
			UDim2.new(0.5, 0, 0, 19),
			Vector2.new(0.5, 0.5),
			24
		)
		round(parent4) -- inferred equivalent call

		chrome(parent4, 225)
		local uiStroke5 = Instance.new("UIStroke")
		uiStroke5.Color = Color3.fromRGB(90, 92, 98)
		uiStroke5.Thickness = 1
		uiStroke5.Parent = parent4
		ui[pedal.id] = { led = v24, sw = footswitch, setOn = function() footswitch.Text = "" end }

		local uiStroke6 = Instance.new("UIStroke")
		uiStroke6.Color = Color3.fromRGB(255, 80, 70)
		uiStroke6.Thickness = 4
		uiStroke6.Transparency = 1
		uiStroke6.Parent = v24
		v24:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			local backgroundColor3 = v24.BackgroundColor3
			uiStroke6.Transparency = if backgroundColor3.R > 0.8 then 0.55 else 1
			local v25 = math.max(backgroundColor3.R, backgroundColor3.G) > 0.6
			if v25 ~= lastValue then
				lastValue = v25
				drawBody()
			end
		end)

		local ownerKey2
		local function stomp(p)
			TweenService:Create(parent4, TweenInfo.new(0.06), {
				Size = p and UDim2.fromOffset(22, 22) or UDim2.fromOffset(26, 26),
			}):Play()
			TweenService:Create(parent3, TweenInfo.new(0.06), {
				Size = p and UDim2.fromOffset(36, 36) or UDim2.fromOffset(38, 38),
			}):Play()
		end
		local function engage(p) -- 3 equivalent calls inferred from this helper
			State.pedalOn[pedal.id] = p or nil
			Audio.applyPedals()
			State.hook("refreshUI")
		end
		local ownerKey3
		local ownerKey4
		footswitch.InputBegan:Connect(function(input)
			if not (isTap(input.UserInputType) and UiKit.isFreshTap(input)) then return end
			ownerKey3 = UiKit.ownerKey(input)
			stomp(true)
			if pedal.id == "looper" then
				ownerKey4 = UiKit.ownerKey(input)
				State.hook("looperPress")
				return
			end
			if not State.pedalHold[pedal.id] then return end
			if not State.pedalOn[pedal.id] and State.pedalCount() >= State.MAX_PEDALS then
				return
			end
			ownerKey2 = UiKit.ownerKey(input)
			engage(true) -- inferred equivalent call
		end)
		UserInputService.InputEnded:Connect(function(input)
			if ownerKey3 and UiKit.ownsEnd(ownerKey3, input) then
				ownerKey3 = nil
				stomp(false)
			end
			if ownerKey4 and UiKit.ownsEnd(ownerKey4, input) then
				ownerKey4 = nil
				State.hook("looperRelease")
			end
			if ownerKey2 and UiKit.ownsEnd(ownerKey2, input) then
				ownerKey2 = nil
				engage(nil) -- inferred equivalent call
			end
		end)

		if pedal.id == "looper" then
			local v25 = {
				rec = Color3.fromRGB(255, 50, 50), play = Color3.fromRGB(60, 230, 90), dub = Color3.fromRGB(255, 180, 40),
				stop = Color3.fromRGB(40, 120, 50), empty = Color3.fromRGB(70, 20, 20),
			}
			local v26 = v21

			local function lbtn(p, text, p2, yOffset)
				local v27 = UiKit.mk(
					frame5,
					text,
					Color3.fromRGB(24, 24, 26),
					UDim2.new(v26, p2 == 0 and -80 or 34, 0, yOffset),
					UDim2.fromOffset(46, 30),
					24
				)
				v27.Name = "Looper" .. p
				local lastTime = -9
				v27.Activated:Connect(function()
					if p == "clear" and State.looper and #State.looper.layers > 0 and os.clock() - lastTime > 2 then
						lastTime = os.clock()
						v27.Text = "SURE?"
						task.delay(2, function() v27.Text = text end)
						return
					end
					v27.Text = text
					State.hook("looperButton", p)
				end)
				return v27
			end
			local v27 = lbtn("tap", "REC", 1, 105)
			lbtn("undo", "UNDO", 1, 140)
			lbtn("stop", "STOP", 0, 105)
			lbtn("clear", "CLEAR", 0, 140)

			local screen2 = Instance.new("TextButton")
			screen2.Name = "Screen"
			screen2.Text = ""
			screen2.AutoButtonColor = false
			screen2.BorderSizePixel = 0
			screen2.BackgroundColor3 = Color3.fromRGB(8, 20, 16)
			screen2.Position, screen2.Size = UDim2.fromOffset(10, 107), UDim2.fromOffset(122, 60)
			screen2.ZIndex = 23
			screen2.Parent = frame5
			round(screen2, UDim.new(0, 4)) -- inferred equivalent call
			local uiStroke7 = Instance.new("UIStroke")
			uiStroke7.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			uiStroke7.Color = Color3.fromRGB(150, 152, 160)
			uiStroke7.Thickness = 1.5
			uiStroke7.Parent = screen2
			local function lline(yOffset, yOffset2, textSize, fontFace)
				local textLabel = Instance.new("TextLabel")
				textLabel.BackgroundTransparency = 1
				local udim4 = UDim2.fromOffset(6, yOffset)
				local udim5 = UDim2.new(1, -12, 0, yOffset2)
				textLabel.Position = udim4
				textLabel.Size = udim5
				textLabel.FontFace = fontFace
				textLabel.TextSize = textSize
				textLabel.TextXAlignment = Enum.TextXAlignment.Left
				textLabel.TextColor3 = Color3.fromRGB(140, 255, 190)
				textLabel.ZIndex = 24
				textLabel.Parent = screen2
				return textLabel
			end
			local v28 = lline(4, 22, 18, VB_UI.font("body", "ExtraBold"))
			local v29 = lline(28, 16, 13, VB_UI.font("body", "Bold"))
			local v30 = rect(
				screen2,
				"Track",
				Color3.fromRGB(30, 60, 50),
				UDim2.new(1, -12, 0, 5),
				UDim2.new(0, 6, 1, -9),
				Vector2.zero,
				24
			)
			local v31 = rect(
				v30,
				"Fill",
				Color3.fromRGB(140, 255, 190),
				UDim2.fromScale(0, 1),
				UDim2.new(),
				Vector2.zero,
				25
			)
			screen2.Activated:Connect(function() State.hook("looperTempoTap") end)
			game:GetService("RunService").RenderStepped:Connect(function()
				local looper = State.looper
				if not (looper and pedalBoard.Visible and frame5.Visible and frame5.Parent) then
					return
				end
				local state = looper.state
				local backgroundColor = v25[state] or v25.empty
				local v32 = State.looperView and State.looperView()
				if v32 then
					v28.Text, v29.Text = v32.title, v32.line
					v31.Size = UDim2.fromScale(v32.part, 1)
					local dub = state == "count" and v25.dub
						or state == "rec" and v25.rec
						or state == "dub" and v25.dub
						or Color3.fromRGB(140, 255, 190)
					v28.TextColor3 = dub
					v31.BackgroundColor3 = dub
				end
				if state == "count" then
					backgroundColor = v32 and v32.beatOn and v25.dub or v25.empty
				end
				if state == "stop" and os.clock() % 1 > 0.5 then backgroundColor = v25.empty end
				v24.BackgroundColor3 = backgroundColor
				local text

				if state == "empty" then
					text = "REC"
				elseif state == "count" then
					text = "CANCEL"
				elseif state == "play" then
					text = "ADD"
				else
					text = "PLAY"
				end
				if v27.Text ~= text then v27.Text = text end
				local msg = if looper.full then "FULL" else ""
				if looper.msg and looper.msgAt and os.clock() - looper.msgAt < 1.5 then
					msg = looper.msg
				end
				if footswitch.Text ~= msg then footswitch.Text = msg end
			end)
		end
		if not isLooper then
			local scope = Instance.new("TextButton")
			scope.Name = "Scope"
			scope.Text = ""
			scope.AutoButtonColor = false
			scope.BorderSizePixel = 0
			scope.BackgroundColor3 = Color3.fromRGB(8, 16, 20)
			scope.Position, scope.Size = UDim2.fromOffset(6, 126), UDim2.fromOffset(38, 30)
			scope.ZIndex = 23
			scope.Parent = frame5
			round(scope, UDim.new(0, 3)) -- inferred equivalent call
			local uiStroke7 = Instance.new("UIStroke")
			uiStroke7.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			uiStroke7.Color = Color3.fromRGB(150, 152, 160)
			uiStroke7.Thickness = 1
			uiStroke7.Parent = scope
			local bars = {}
			for j = 1, 11 do
				bars[j] = rect(
					scope,
					"Bar",
					Color3.fromRGB(110, 230, 255),
					UDim2.new(0, 2, 0.05, 0),
					UDim2.new((j - 0.5) / 11, 0, 0.5, 0),
					Vector2.new(0.5, 0.5),
					24
				)
			end
			PedalBoard.scopes[pedal.id] = { box = frame5, bars = bars, def = pedal }
			local v25 = ({ delay = 1, trem = 2, stutter = 1 })[pedal.id]
			if v25 or pedal.id == "freeze" then
				local tap = Instance.new("TextLabel")
				tap.Name = "Tap"
				tap.BackgroundTransparency = 1
				tap.Position, tap.Size = UDim2.fromOffset(2, 157), UDim2.fromOffset(46, 12)
				local font = VB_UI.font("body", "Bold")
				local color6 = Color3.new(1, 1, 1)
				local text = if v25 then "TAP" else "2x off"
				tap.FontFace = font
				tap.TextSize = 12
				tap.TextColor3 = color6
				tap.Text = text
				tap.TextStrokeTransparency = 0.5
				tap.ZIndex = 23
				tap.Parent = frame5
			end
			if v25 then
				local v26
				scope.Activated:Connect(function()
					local now = os.clock()
					local v27 = v26 and now - v26
					v26 = now
					if not v27 or v27 > 2 then return end
					local param = pedal.params[v25]
					local value = pedal.id == "delay" and v27 or 1 / v27
					if pedal.id == "stutter" then
						value *= 4
					elseif pedal.id == "trem" then
						value *= 2
					end
					PedalBoard.setKnob(pedal, param, param.ui, (value - param.min) / (param.max - param.min))
				end)
			end
		end
		if VB_Settings.HOLD_PEDALS[pedal.id] then
			local mode = UiKit.mk(
				frame5,
				"LATCH",
				Color3.fromRGB(30, 30, 32),
				UDim2.new(1, -47, 0, 122),
				UDim2.fromOffset(42, 42),
				24
			)
			brand.Visible = false
			mode.Name = "Mode"
			mode.Activated:Connect(function()
				State.pedalHold[pedal.id] = not State.pedalHold[pedal.id]
				mode.Text = State.pedalHold[pedal.id] and "HOLD" or "LATCH"
				engage(nil) -- inferred equivalent call
			end)
		end
	end
	UserInputService.InputChanged:Connect(function(input)
		if not (fn and UiKit.ownsMove(ownerKey, input)) then return end
		if math.abs(input.Position.Y - input.Position.X - v12) > 6 then v13 = v8 end
		local v21 = v9
			or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
		if v21 ~= v14 then
			v14 = v21
			v4, v5 = input.Position.X, input.Position.Y
			v6 = v7
		end

		v7 = fn(v6 + (v5 - input.Position.Y + input.Position.X - v4) / (v21 and 480 or 120))
		local showing = PedalBoard.showing
		if showing then
			showing.name.Text = showing.line()
			showing.name.Visible = true
			if showing.logo then showing.logo.Visible = false end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if UiKit.ownsEnd(ownerKey, input) then
			if ownerKey ~= Enum.UserInputType.MouseButton1 and not v19 then
				pedals.ScrollingEnabled = true
			end
			fn = nil
			ownerKey = nil
			v9 = false
			local showing = PedalBoard.showing
			if showing then
				showing.name.Text = showing.text
				if showing.logo then
					local logo = showing.logo
					local name = showing.name
					logo.Visible = true
					name.Visible = false
				end
				PedalBoard.showing = nil
			end
			if v10 then v10.Color = Color3.fromRGB(200, 200, 200) end
		end
	end)

	local v21 = {}
	function setPainting(visible)
		if visible == nil then
			visible = not v17
			if v18.pane.Visible then showPresets(false) end
		end
		v17 = visible
		button2.setOn(visible)
		for _, v22 in ipairs(v21) do
			v22.Visible = visible
		end
	end
	for _, pedal in ipairs(PEDALS) do
		local parent = rect(
			v16[pedal.id],
			"PaintSheet",
			Color3.fromRGB(12, 12, 14),
			UDim2.new(1, -14, 0, 74),
			UDim2.new(0.5, 0, 0, 32),
			Vector2.new(0.5, 0),
			27
		)
		parent.BackgroundTransparency = 0.12
		parent.Active = true
		parent.Visible = false
		round(parent, UDim.new(0, 8)) -- inferred equivalent call
		local uiGridLayout = Instance.new("UIGridLayout")
		local udim2 = UDim2.fromOffset(20, 20)
		local udim3 = UDim2.fromOffset(4, 4)
		uiGridLayout.CellSize = udim2
		uiGridLayout.CellPadding = udim3
		local center = Enum.HorizontalAlignment.Center
		local center2 = Enum.VerticalAlignment.Center
		uiGridLayout.HorizontalAlignment = center
		uiGridLayout.VerticalAlignment = center2
		uiGridLayout.FillDirectionMaxCells = 5
		uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiGridLayout.Parent = parent
		for i = 1, #PAINTS + 1 do
			local paint = PAINTS[i]
			local textButton = Instance.new("TextButton")
			textButton.Name = paint and "Paint" .. i or "Own"
			textButton.LayoutOrder = i
			textButton.Text = paint and "" or "X"
			local gothamBold = Enum.Font.GothamBold
			local color6 = Color3.new(1, 1, 1)
			textButton.Font = gothamBold
			textButton.TextSize = 11
			textButton.TextColor3 = color6
			textButton.TextStrokeTransparency = 0.4
			textButton.AutoButtonColor = false
			textButton.BorderSizePixel = 0
			textButton.BackgroundColor3 = paint or pedal.color
			textButton.ZIndex = 28
			textButton.Parent = parent
			round(textButton) -- inferred equivalent call

			local uiStroke2 = Instance.new("UIStroke")
			uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			uiStroke2.Color = Color3.fromRGB(240, 240, 240)
			uiStroke2.Thickness = 1
			uiStroke2.Parent = textButton
			local v22 = i
			textButton.Activated:Connect(function()
				State.pedalPaint[pedal.id] = paint and v22 or 0
				drawBodiesById[pedal.id]()
				State.changed()
			end)
		end
		v21[#v21 + 1] = parent
	end

	local v22 = 0
	game:GetService("RunService").Heartbeat:Connect(function()
		local now = os.clock()
		if now - v22 < 0.066 or not pedalBoard.Visible or not pedals.Visible or pedals.AbsoluteSize.X == 0 then
			return
		end
		v22 = now
		local x = pedals.AbsolutePosition.X
		local v23 = pedals.AbsolutePosition.X + pedals.AbsoluteSize.X
		for k, scope in pairs(PedalBoard.scopes) do
			local x2 = scope.box.AbsolutePosition.X
			if not (scope.box.Visible and x2 < v23 and x < x2 + scope.box.AbsoluteSize.X) then
				continue
			end
			local v24 = State.pedalOn[k] == true
			local v25 = {}
			for i, param in ipairs(scope.def.params) do
				v25[i] = param.v
			end
			for i, bar in ipairs(scope.bars) do
				bar.Size = UDim2.new(0, 2, PedalLook.scope(k, v25, (i - 0.5) / #scope.bars, v24 and now or 0) * 0.9, 0)
				bar.BackgroundTransparency = if v24 then 0 else 0.65
			end
		end
	end)

	v11 = v16
	layoutBoxes()

	local function refresh()
		local count2 = 0
		for _, pedal in ipairs(PEDALS) do
			local usable = State.usable(pedal)
			v16[pedal.id].Visible = usable
			local mode = v16[pedal.id]:FindFirstChild("Mode")
			if mode then mode.Text = State.pedalHold[pedal.id] and "HOLD" or "LATCH" end
			if usable then count2 += 1 end
			local trialTag = v16[pedal.id]:FindFirstChild("TrialTag")
			if trialTag then trialTag.Visible = State.trials[pedal.id] == true end
		end
		button6.btn.Visible = shopOpen()
		return count2
	end

	return { pop = pedalBoard, ui = ui, refresh = refresh, showVolume = stepper }
end

return PedalBoard