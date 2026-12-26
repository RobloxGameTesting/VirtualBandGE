local Config = require(script.Parent.Config)
local Core = require(script.Parent.Core)
local Sheet = require(script.Parent.Sheet)
local Button = require(script.Parent.Button)
local Inputs = require(script.Parent.Inputs)
local Window = require(script.Parent.Window)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local Instrument = {}

function Instrument.playBar(p, options)
	options = options or {}
	local vertical = options.vertical == true
	local v = { vertical = vertical, items = {} }
	local frame = Core.new("Frame", p, {
		Name = "Bar",
		bg = "Surface",
		radius = Config.RADIUS.card,
		line = "LineSoft",
		Active = true,
		ZIndex = 40,
		AutomaticSize = Enum.AutomaticSize.XY,
		pad = if vertical then 4 else 6,
	})
	frame.BackgroundTransparency = 0.06
	Core.list(frame, if vertical then 3 else 6, not vertical)
	local uiScale = Core.new("UIScale", frame, {})
	v.frame = frame
	v.scale = uiScale
	local fold = options.fold == true
	local frames = {}
	local count = 0
	local touch = if Core.device == "pc" then 42 else Config.TOUCH
	local function nextOrder() -- 3 equivalent calls inferred from this helper
		count += 1
		return count
	end

	function v.label(p2, p3)
		if vertical then return end
		local frame2 = Core.new("Frame", frame, {
			Name = "Name",
			Size = fromOffset(0, touch),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = nextOrder(), -- inferred equivalent call
			pad = { 8, 0 },
		})
		Core.list(frame2, 8, true)
		Core.icon(frame2, p2, 22, "Accent", { LayoutOrder = 1 })
		return Core.text(frame2, p3, "heading", { LayoutOrder = 2 })
	end
	function v.button(props)
		local short = vertical and (props.short or props.text) or props.text
		local v2

		if vertical then
			v2 = 60
		else
			v2 = not props.iconOnly and props.w
				or props.iconOnly and touch
				or props.text and math.ceil(#props.text * 9) + (props.icon and 28 or 0) + 26
				or touch
		end
		local button = Button.button(frame, {
			name = props.id, text = (vertical or not props.iconOnly) and short or nil, label = props.text, icon = props.icon, kind = props.kind,
			size = fromOffset(v2, if vertical then options.rowHeight or 48 else touch),
			lift = if vertical then 3 else 4, iconSize = if vertical then 19 else 20, stack = vertical, style = vertical
				and "caption"
				or nil, on = props.on, props = {
				LayoutOrder = props.order or nextOrder(), -- inferred equivalent call
			},
		})
		local v3 = { btn = button }
		function v3.setOn(on)
			Button.setButton(button, {
				kind = on and "primary" or props.kind or "normal",
			})
		end
		function v3.setText(text)
			if vertical or not props.iconOnly then Button.setButton(button, { text = text }) end
		end
		function v3.setIcon(icon)
			Button.setButton(button, { icon = icon })
		end
		v.items[props.id] = v3
		return v3
	end
	function v.volume(callback, callback2, on)
		if vertical then
			local button = v.button({ id = "Volume", text = "100", icon = "volume", on = on })
			return function() button.setText(tostring(math.floor(callback() * 100 + 0.5))) end
		end
		return v.stepper({
			id = "Vol",
			label = "Volume",
			get = function(): string return math.floor(callback() * 100 + 0.5) .. " %" end,
			step = function(dt) callback2(dt * 0.1) end,
		})
	end
	function v.stepper(data)
		if fold and #frames == 0 then
			local visible = false
			local button
			button = v.button({
				id = "More",
				text = "Key and volume",
				icon = "volume",
				iconOnly = true,
				on = function()
					visible = not visible
					button.setOn(visible)
					for _, v2 in ipairs(frames) do
						v2.Visible = visible
					end
				end,
			})
		end
		local frame2 = Core.new("Frame", frame, {
			Name = data.id,
			Size = fromOffset(touch * 2 + 72, touch),
			LayoutOrder = nextOrder(), -- inferred equivalent call
			Visible = not fold,
		})
		if fold then frames[#frames + 1] = frame2 end
		for _, v2 in ipairs({
			-1,
			1,
		}) do
			Button.button(frame2, {
				name = v2 < 0 and "Less" or "More", icon = v2 < 0 and "minus" or "plus", label = data.label
					.. (v2 < 0 and " less" or " more"), size = fromOffset(touch, touch), lift = 4, iconSize = 18,
				on = function() data.step(v2) end, props = {
					AnchorPoint = Vector2.new(v2 < 0 and 0 or 1, 0),
					Position = fromScale(v2 < 0 and 0 or 1, 0),
				},
			})
		end
		Core.text(frame2, data.label, "caption", {
			Position = fromOffset(touch, 1),
			Size = fromOffset(72, 18),
			TextXAlignment = Enum.TextXAlignment.Center,
			tx = "Muted",
		})
		local text = Core.text(frame2, "", "strong", {
			Position = fromOffset(touch, 18),
			Size = fromOffset(72, 20),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		return function() text.Text = data.get() end
	end
	function v.place(p2, p3, p4, p5)
		v.fit(p3 - 16, Core.device == "pc" and math.clamp(p4 / 900, 1, 2) or (if fold then 0.9 else 1))
		frame.AnchorPoint, frame.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -p2 - 8)
		v.edge = p2 + 8 + (touch + 12) * v.scale.Scale + (p5 and 28 or 0)
		if p5 then
			local vector2 = Vector2.new(0.5, 1)
			local udim = UDim2.new(0.5, 0, 1, -p2 - 14 - (touch + 12) * v.scale.Scale)
			p5.AnchorPoint = vector2
			p5.Position = udim
		end
	end
	function v.top()
		return v.edge or 0
	end
	function v.onResize(callback)
		local flag = false
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if flag then return end
			flag = true
			task.defer(function()
				flag = false
				if frame.Parent then callback() end
			end)
		end)
	end
	function v.fit(p2, value, value2)
		p2 /= value2 or 1
		local v2 = frame.AbsoluteSize.X / (value2 or 1) / math.max(0.01, v.scale.Scale)
		local clamped = math.clamp(p2 / v2, 0.5, value or 1)
		if v2 > 1 and math.abs(clamped - v.scale.Scale) > 0.015 then v.scale.Scale = clamped end
	end
	return v
end

function Instrument.hintLine(p, p2)
	local text = Core.text(p, p2, "caption", {
		Name = "Hint",
		Size = fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		tx = "Muted",
		bg = "Surface",
		radius = "full",
		pad = { 10, 0 },
	})
	text.BackgroundTransparency = 0.25
	return text
end

function Instrument.toolPanel(data)
	local v = { pages = {} }
	local valuesByKey = {}
	local v2, tabs
	local window
	local function page(key)
		v2 = key
		for k, v3 in pairs(valuesByKey) do
			v3.Visible = k == key
		end
		if not valuesByKey[key] then
			for _, tab in ipairs(data.tabs) do
				if tab[1] == key then
					local scroll = Core.scroll(window.body, {
						Name = "Page_" .. key,
						Position = fromOffset(0, #data.tabs > 1 and 54 or 0),
						Size = UDim2.new(1, 0, 1, #data.tabs > 1 and -54 or 0),
						pad = { 2, 2, 10, 14 },
					}, 8)
					local pages = v.pages
					valuesByKey[key] = scroll
					pages[key] = scroll
					tab[4](scroll, v)
				end
			end
		end
		if data.onTab then data.onTab(key) end
	end
	window = Window.window({
		name = data.name, title = data.title, icon = data.icon, kind = "tool", size = data.size or Vector2.new(400, 500), anchor = data.anchor,
		position = data.position, layer = data.layer, onClose = function()
			if data.onClose then data.onClose() end
		end,
		build = function(p)
			if #data.tabs > 1 then
				local v3 = {}
				for i, tab in ipairs(data.tabs) do
					v3[i] = { tab[1], tab[2], tab[3] }
				end
				tabs = Inputs.tabs(p.body, v3, page)
			end
		end,
	})
	v.win = window
	if data.sheet then
		local styleLink = window.gui:FindFirstChildOfClass("StyleLink")
		styleLink.StyleSheet = data.sheet
	end
	local v3
	local function stand()
		local v4 = data.above and v3 and data.above() or 0
		if v4 <= 0 or Core.device == "phone" or v3 - v4 < 300 then return end
		local frame = window.frame
		local frame2 = window.frame
		frame.AnchorPoint, frame2.Position = Vector2.one, UDim2.new(1, -16, 1, -v4 - 8)
		window.frame.Size = fromOffset(
			window.frame.Size.X.Offset,
			math.min((data.size or Vector2.new(400, 500)).Y, v3 - v4 - 16)
		)
	end
	window.onLayout(function(_, _, p)
		v3 = p
		stand()
	end)
	function v.show(p)
		stand()
		p = p or v2 or data.tabs[1][1]
		if not window.isOpen() then window.open() end
		if tabs then tabs(p) end
		page(p)
	end
	function v.close(p)
		window.close(p)
	end
	function v.isOpen(p)
		return window.isOpen() and (p == nil or v2 == p)
	end
	function v.toggle(box)
		if v.isOpen(box) then
			window.close()
		else
			v.show(box)
		end
	end
	if data.host then
		data.host:GetPropertyChangedSignal("Enabled"):Connect(function()
			if not data.host.Enabled then window.close(true) end
		end)
		data.host.Destroying:Connect(function()
			window.close(true)
			Window.windows[data.name] = nil
			window.gui:Destroy()
		end)
	end
	return v
end

local function words(name) -- 3 equivalent calls inferred from this helper
	return name:sub(1, 1) .. name:sub(2):lower()
end
function Instrument.effects(p, data)
	local v = {}
	local function refresh() -- 3 equivalent calls inferred from this helper
		for _, v2 in ipairs(v) do
			v2()
		end
	end
	for i, v2 in ipairs(data.fx) do
		local box = Core.box(p, { Name = v2.id, LayoutOrder = i })
		Core.list(box, 6)
		local v3 = {}
		if v2.always then
			Core.text(box, v2.name == "EQ" and "Equalizer" or words(v2.name), "strong", { -- inferred equivalent call
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 26),
			})
		else
			v[#v + 1] = Inputs.toggle(box, {
				label = words(v2.name), -- inferred equivalent call
				order = 1,
				get = function(): boolean return data.get(v2.onAttr) == true end,
				set = function(value)
					data.set(v2.onAttr, value)
					refresh() -- inferred equivalent call
				end,
			})
		end
		for j, knob in ipairs(v2.knobs) do
			local v4 = knob
			local v5 = knob
			local slider, v6 = Inputs.slider(box, {
				label = knob.name == "FDBK" and "Repeats" or words(knob.name), order = j + 1, min = 0, max = data.steps, step = 1, mid = false, -- inferred equivalent call
				fmt = knob.center and function(p2): string
					local v6 = math.floor((p2 / data.steps - 0.5) * 24 + 0.5)
					return if v6 == 0 then "0" else ("%+d dB"):format(v6)
				end or function(p2): string return ("%.1f"):format(p2 / data.steps * 10) end,
				get = function(): number
					return math.clamp(math.floor((tonumber(data.get(v4.attr)) or v4.def) + 0.5), 0, data.steps)
				end, set = function(value) data.set(v5.attr, value) end,
			})
			v[#v + 1] = slider
			v3[j] = v6
		end
		if not v2.always then
			v[#v + 1] = function()
				local visible = data.get(v2.onAttr) == true
				for _, v4 in ipairs(v3) do
					v4.Visible = visible
				end
			end
		end
	end
	Button.button(p, {
		text = "Reset the effects",
		icon = "refresh",
		size = UDim2.new(1, 0, 0, Config.TOUCH),
		props = { LayoutOrder = 99 },
		on = function()
			for _, v2 in ipairs(data.fx) do
				if v2.onAttr then data.set(v2.onAttr, false) end
				for _, knob in ipairs(v2.knobs) do
					data.set(knob.attr, knob.def)
				end
			end

			refresh() -- inferred equivalent call
		end,
	})
	refresh() -- inferred equivalent call

	return refresh
end

function Instrument.choices(p, list, callback, value)
	local textButtons = {}
	local function set(value2)
		for k, v in pairs(textButtons) do
			local visible = k == value2
			Sheet.tag(v, "Bg", visible and "AccentSoft" or "Raised")
			Sheet.tag(v.UIStroke, "Ln", visible and "Accent" or "LineSoft")
			v.Icon.Visible = visible
			v:SetAttribute("Selected", visible or nil)
		end
	end
	for i, item in ipairs(list) do
		local textButton = Core.new("TextButton", p, {
			Name = "Pick_" .. tostring(item[1]),
			Size = UDim2.new(1, 0, 0, item[3] and 58 or math.max(Config.TOUCH, Core.rowH())),
			bg = "Raised",
			radius = Config.RADIUS.button,
			line = "LineSoft",
			LayoutOrder = (value or 0) + i,
		})
		Core.text(textButton, item[2], "strong", {
			Name = "Label",
			Position = fromOffset(14, item[3] and 8 or 0),
			Size = item[3] and UDim2.new(1, -52, 0, 22) or UDim2.new(1, -52, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		if item[3] then
			Core.text(textButton, item[3], "caption", {
				Position = fromOffset(14, 30),
				Size = UDim2.new(1, -52, 0, 20),
				tx = "Muted",
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		end
		Core.icon(textButton, "check", 20, "Accent", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Visible = false,
		})
		textButton:SetAttribute("AccessibleName", item[2])
		require(game.ReplicatedStorage.VB_ReactiveUI).bind(textButton, function(_, p2)
			if not textButton:GetAttribute("Selected") then
				Sheet.tag(textButton, "Bg", p2 and "RaisedHi" or "Raised")
			end
		end)
		textButton.Activated:Connect(function() callback(item[1]) end)
		textButtons[item[1]] = textButton
	end
	return set, textButtons
end
return Instrument