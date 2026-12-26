local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local State = require(script.Parent.State)
local Theme = require(script.Parent.Theme)
local UiKit = require(script.Parent.UiKit)
local VB_Easy = require(script.Parent.VB_Easy)
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_TourArt = require(game:GetService("ReplicatedFirst"):WaitForChild("VB_TourArt"))

local SlideNeck = {}

local dropDown = UiKit.dropDown

function SlideNeck.on(): boolean
	if State.neck ~= "slide" or ReplicatedStorage:GetAttribute("VB_SlideNeckOff") == true or VB_Easy.busy() then
		return false
	end
	if State.phin then return State.banjo == true end
	return not State.strum and not VB_Easy.on()
end

function SlideNeck.build(data)
	local v = { on = false, ruler = false, compact = false, folded = false }
	local lastValue = 0
	local v2 = 48

	local frame = VB_UI.new("Frame", data.panel, {
		Name = "SlideBar",
		Position = UDim2.fromOffset(data.side, -56),
		Size = UDim2.new(1, -data.side, 0, 48),
		Visible = false,
	})
	local function jump(name, text, p, p2)
		local v3 = UiKit.button({
			parent = frame, name = name, text = text, caption = not dropDown and "CAPS" or nil, value = text,
			anchor = Vector2.new(p and 1 or 0, 0), pos = UDim2.fromScale(p and 1 or 0, 0), size = UDim2.new(0, 88, 1, -3),
			z = 2,
		})
		v3.btn.Activated:Connect(function() v.move(p2) end)
		return v3
	end
	local v3 = jump("FretsLow", "0-12", false, 0)
	local v4 = jump("FretsHigh", "13-24", true, 12)

	local frame2 = VB_UI.new("Frame", frame, {
		Name = "Track",
		Active = true,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(96, 0),
		Size = UDim2.new(1, -192, 1, -3),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		radius = 10,
		ZIndex = 2,
	})
	local uiGradient = VB_UI.new("UIGradient", frame2, { Rotation = 90 })
	local v5 = {}
	local rects = {}
	local v6 = ({})
	for i = 0, 23 do
		v5[i] = UiKit.rect(
			frame2,
			"Fret" .. i,
			Color3.new(),
			UDim2.new(0, i == 0 and 4 or 1, 1, 0),
			UDim2.fromScale((i + 1) / 25, 0),
			Vector2.new(0.5, 0),
			3
		)
	end

	for i = 1, 4 do
		v6[i] = UiKit.rect(
			frame2,
			"String" .. i,
			Color3.new(),
			UDim2.new(1, 0, 0, 1),
			UDim2.fromScale(0, (i - 0.5) / 4),
			nil,
			3
		)
	end
	for _, v7 in ipairs({ 3, 5, 7, 9, 12, 15, 17, 19, 21, 24 }) do
		for _, yScale in ipairs(v7 % 12 == 0 and {
			0.28,
			0.72,
		} or { 0.5 }) do
			local rect = UiKit.rect(
				frame2,
				"Dot" .. v7,
				Color3.new(),
				UDim2.fromOffset(10, 10),
				UDim2.fromScale((v7 + 0.5) / 25, yScale),
				Vector2.one / 2,
				4
			)
			VB_UI.corner(rect, "full")
			rects[#rects + 1] = rect
		end
	end
	local v7 = {}
	for i = 1, 2 do
		v7[i] = UiKit.rect(
			frame2,
			"Shade" .. i,
			Color3.new(),
			UDim2.fromScale(1, 1),
			UDim2.new(),
			Vector2.new(i == 1 and 1 or 0, 0),
			5
		)
		v7[i].BackgroundTransparency = 0.5
	end
	local rect = UiKit.rect(frame2, "Window", Color3.new(), UDim2.new(0.52, -4, 1, -4), UDim2.fromOffset(2, 2), nil, 6)
	rect.BackgroundTransparency = 0.8
	VB_UI.corner(rect, 8)
	local uiStroke = VB_UI.new("UIStroke", rect, { Thickness = 2 })
	local frame3 = VB_UI.new("Frame", data.panel, {
		Name = "FretNumbers",
		Position = UDim2.fromOffset(data.side, 46),
		Size = UDim2.new(1, -data.side, 0, 20),
		BackgroundTransparency = 0,
		radius = 4,
		ZIndex = 3,
		Visible = false,
	})
	local v8 = {}
	for i = 0, 12 do
		local fretX = if i == 0 then 0 else data.fretX(i - 1)
		local fretX2 = data.fretX(i)
		v8[i] = VB_UI.text(frame3, "", "strong", {
			Position = UDim2.fromScale(fretX, 0),
			Size = UDim2.fromScale(fretX2 - fretX, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 4,
		})
	end

	Theme.bind(function(data2)
		uiGradient.Color = ColorSequence.new(data2.woodTop, data2.woodBottom)
		for k, v9 in pairs(v5) do
			v9.BackgroundColor3 = k == 0 and data2.nut or data2.fret
		end
		for _, v9 in ipairs(v6) do
			v9.BackgroundColor3 = data2.stringWound
		end
		for _, v9 in ipairs(rects) do
			v9.BackgroundColor3 = data2.inlay
		end
		rect.BackgroundColor3, uiStroke.Color = data2.accent, data2.accent
		frame3.BackgroundColor3 = data2.popupBg
		for _, v9 in pairs(v8) do
			v9.TextColor3 = data2.text
		end
		for _, neck in ipairs(data.necks) do
			neck.slid = nil
		end
		task.defer(function() v.refresh() end)
	end)

	local function show(neck)
		local fretShift = State.fretShift
		local skin = Theme.skin()
		local slid = v.on and fretShift or -1
		if neck.slid == slid then return end
		if neck.slid == nil and slid == -1 and not neck.moved then
			neck.slid = slid
			return
		end
		neck.slid = slid
		neck.moved = true
		local function place(_, p) -- 2 equivalent calls inferred from this helper
			local v9 = (p - fretShift - 1) % 12 + 1
			return data.fretX(v9 - 1), data.fretX(v9)
		end
		for i, v9 in ipairs({ 3, 5, 7, 9, 12, 12 }) do
			local _ = neck.dots[i]
			local v10, v11 = place(nil, v9) -- inferred equivalent call
			neck.dots[i].Position = UDim2.fromScale((v10 + v11) / 2, neck.dots[i].Position.Y.Scale)
		end
		local fretAlignedInlays = neck.board:FindFirstChild("FretAlignedInlays")
		for _, v9 in ipairs(fretAlignedInlays and fretAlignedInlays:GetChildren() or {}) do
			local v10, v11 = place(nil, tonumber(v9.Name:match("%d+"))) -- inferred equivalent call
			v9.Position, v9.Size = UDim2.fromScale(v10, 0), UDim2.fromScale(v11 - v10, 1)
		end
		neck.nut.Size = UDim2.new(0, fretShift == 0 and 6 or 3, 1, 0)
		neck.nut.BackgroundColor3 = fretShift == 0 and skin.nut or skin.fret
		neck.openZone.BackgroundTransparency = if fretShift == 0 then 0 else 1
		for _, label in ipairs(neck.labels) do
			label.lbl.Text = dropDown and v.on and tostring(label.col + fretShift) or label.text
		end
		data.paintLabels(neck)
	end

	function v.refresh()
		v.on = SlideNeck.on()
		v.ruler = v.on and not dropDown
		if v.on then State.octaveUp = false end
		State.fretShift = v.on and lastValue or 0
		frame.Visible, frame3.Visible = v.on and not (v.compact and v.folded), v.ruler
		for _, neck in ipairs(data.necks) do
			if neck.board.Visible then show(neck) end
		end
		if not v.on then return end
		for k, v9 in pairs(v8) do
			v9.Text = tostring(k + lastValue)
		end
		v3.setOn(lastValue == 0)
		v4.setOn(lastValue == 12)
		VB_TourArt.go(rect, 0.08, {
			Position = UDim2.new(lastValue / 25, 2, 0, 2),
		})
		v7[1].Position = UDim2.fromScale(lastValue / 25, 0)
		v7[2].Position = UDim2.fromScale((lastValue + 13) / 25, 0)
	end
	function v.move(p)
		p = math.clamp(math.floor(p + 0.5), 0, 12)
		if p == lastValue then return end
		lastValue = p
		data.moved()
	end
	function v.toggle(): boolean
		if not v.on then return false end
		v.move(if lastValue == 12 then 0 else 12)
		return true
	end
	function v.extra(p)
		if v.compact then return 0 end
		return v.on and (p and 48 or v2) + 8 or 0
	end
	function v.place(p)
		if v.compact then
			frame.Position, frame.Size = UDim2.fromOffset(data.side, 0), UDim2.new(1, -data.side, 0, 44)
			return
		end
		v2 = dropDown and math.max(48, math.ceil(46 / p) + 3) or 48
		local udim = UDim2.fromOffset(data.side, -v2 - 8)
		local udim2 = UDim2.new(1, -data.side, 0, v2)
		frame.Position = udim
		frame.Size = udim2
	end
	function v.width(p)
		frame3.Size = UDim2.new(p.X.Scale, p.X.Offset, 0, 20)
	end
	v.RULER_H = 20

	ReplicatedStorage:GetAttributeChangedSignal("VB_SlideNeckOff"):Connect(data.moved)

	local ownerKey, inputChangedConnection, inputEndedConnection
	local function let() -- 2 equivalent calls inferred from this helper
		if inputChangedConnection then
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
		end
		ownerKey = nil
		inputChangedConnection = nil
		inputEndedConnection = nil
	end
	frame2.InputBegan:Connect(function(input)
		if not (UiKit.isTap(input.UserInputType) and UiKit.isFreshTap(input)) or UiKit.ownerAlive(ownerKey) then
			return
		end
		let() -- inferred equivalent call

		local function at(position) -- 4 equivalent calls inferred from this helper
			return (position.X - frame2.AbsolutePosition.X) / frame2.AbsoluteSize.X * 25
		end
		local v9 = at(input.Position) - lastValue -- inferred equivalent call
		if v9 < 0 or v9 > 13 then
			v.move(at(input.Position) - 6.5) -- inferred equivalent call
			v9 = at(input.Position) - lastValue -- inferred equivalent call
		end
		ownerKey = UiKit.ownerKey(input)
		inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
			if UiKit.ownsMove(ownerKey, input2) then
				v.move(at(input2.Position) - v9) -- inferred equivalent call
			end
		end)
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
			if UiKit.ownsEnd(ownerKey, input2) then
				let() -- inferred equivalent call
			end
		end)
	end)
	return v
end

return SlideNeck