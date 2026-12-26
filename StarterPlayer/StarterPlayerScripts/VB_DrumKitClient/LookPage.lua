local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumShop = require(ReplicatedStorage:WaitForChild("VB_DrumShop"))
local VB_DrumShopLooks = require(ReplicatedStorage:WaitForChild("VB_DrumShopLooks"))
local KitState = require(script.Parent.KitState)
local Ui = require(script.Parent.Ui)
local Thumbs = require(script.Parent.Thumbs)
local Locks = require(script.Parent.Locks)
local C = Ui.C
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

local v = {
	drum = {
		{ "sc", "Shell" },
		{ "rc", "Rims" },
		{ "lc", "Lugs" },
		{ "hc", "Head" },
		{ "hw", "Stand" },
	}, cymbal = { { "sc", "Cymbal" }, { "hw", "Stand" } },
	percussion = {
		{ "sc", "Body" },
		{ "lc", "Fittings" },
		{ "hw", "Stand" },
	}, throne = {
		{ "sc", "Seat" },
		{ "hw", "Legs" },
	}, metal = { { "hw", "Metal" } },
}
local v2 = {
	sc = { "sc", "s2", "tm", "f" },
	rc = { "rc", "nt" },
	lc = { "lc" },
	hc = { "hc", "h", "a1", "a2" },
	hw = { "hw" },
}
local v3 = { "sc", "s2", "tm", "f", "rc", "nt", "lc", "hc", "h", "a1", "a2", "hw" }
local function classOf(cat) -- 1 equivalent call inferred from this helper
	if VB_DrumKits.DRUMS[cat] then
		return "drum"
	elseif VB_DrumKits.CYMBALS[cat] then
		return "cymbal"
	end
	return v[cat] and cat or "metal"
end

local kind = "sc"
local v4
local v5
local entries = {}
local v6 = false
local function remember(p) -- 2 equivalent calls inferred from this helper
	local index = table.find(entries, p)
	if index then table.remove(entries, index) end
	table.insert(entries, 1, p)
	entries[9] = nil
end
local function toHex(hue, saturation, value) -- 3 equivalent calls inferred from this helper
	return Color3.fromHSV(hue, saturation, value):ToHex():upper()
end

local function dragBox(frame, fn, done) -- 2 equivalent calls inferred from this helper
	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local scrollingFrame = frame:FindFirstAncestorOfClass("ScrollingFrame")
		if scrollingFrame then scrollingFrame.ScrollingEnabled = false end
		KitState.begin()
		local function at(position) -- 2 equivalent calls inferred from this helper
			fn(
				math.clamp((position.X - frame.AbsolutePosition.X) / frame.AbsoluteSize.X, 0, 1),
				math.clamp((position.Y - frame.AbsolutePosition.Y) / frame.AbsoluteSize.Y, 0, 1)
			)
		end
		at(input.Position) -- inferred equivalent call
		local inputEndedConnection
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
			if
				input2 == input
				or input.UserInputType == Enum.UserInputType.MouseButton1
				and input2.UserInputType == Enum.UserInputType.MouseMovement
			then
				at(input2.Position) -- inferred equivalent call
			end
		end)
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
			if input2 ~= input then return end
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			if scrollingFrame and scrollingFrame.Parent then
				scrollingFrame.ScrollingEnabled = true
			end
			done()
			KitState.commit()
		end)
	end)
end

return function(data)
	local body = data.body
	local keep = data.keep
	local edit = data.edit
	local selected = KitState.selected()
	local cat = VB_DrumKits.MODEL[selected.m].cat

	local class = classOf(cat) -- inferred equivalent call
	local v7 = v[class]
	local v8 = false
	for _, v9 in ipairs(v7) do
		v8 = v8 or v9[1] == kind
	end
	if not v8 then
		kind = v7[1][1]
		v4 = nil
	end

	local function tiles(p, p2, list, fn, fn2)
		local block = Ui.block(body, p, 4)
		Ui.heading(block, p2, 1)
		local frame = Ui.frame(block, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
		})
		Ui.new("UIGridLayout", frame, {
			CellSize = UDim2.new(1 / 3, -4, 0, 80),
			CellPadding = fromOffset(4, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
		for i, item in ipairs(list) do
			local textButton = Ui.new("TextButton", frame, {
				Name = "Tile_" .. tostring(item[1]),
				Text = "",
				AutoButtonColor = false,
				BackgroundColor3 = C.raised,
				LayoutOrder = i,
			})
			Ui.corner(textButton, 5)
			textButton:SetAttribute("AccessibleName", item[2])
			local stroke = Ui.stroke(textButton, C.edge, 0.3)
			item[4](Ui.new("ViewportFrame", textButton, {
				Position = fromOffset(2, 2),
				Size = UDim2.new(1, -4, 1, -20),
			}))
			Ui.text(textButton, item[2], "caption", "Text", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 2, 1, -2),
				Size = UDim2.new(1, -4, 0, 16),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			if item[3] then Locks.tag(textButton, item[3]) end
			textButton.Activated:Connect(function() edit(function(p3) fn2(p3, item[1]) end) end)
			keep(function()
				local selected2 = KitState.selected()
				local v9 = selected2 ~= nil and fn(selected2) == item[1]
				stroke.Color = v9 and C.amber or C.edge
				stroke.Thickness = v9 and 3 or 1
				stroke.Transparency = v9 and 0 or 0.3
			end)
		end
	end

	local v9 = {}
	for _, model in ipairs(VB_DrumKits.MODELS) do
		if model.cat == cat then
			v9[#v9 + 1] = { model.id, model.name, "p:" .. model.id, function(p)
					Thumbs.model(p, model.id)
				end }
		end
	end
	if #v9 > 1 then
		tiles(1, "Model", v9, function(p) return p.m end, function(p, p2) p.m = p2 end)
	end

	local frame = Ui.frame(body, { Size = UDim2.new(1, 0, 0, Ui.rowH()), LayoutOrder = 2 })
	local button
	Ui.button(
		frame,
		"Copy look",
		"secondary",
		UDim2.new(0.5, -3, 1, 0),
		function()
			local selected2 = KitState.selected()
			v5 = { class = class, fields = {} }
			for _, v10 in ipairs(v3) do
				v5.fields[v10] = selected2[v10]
			end
			Ui.setKind(button, "secondary")
			Ui.toast("Look copied. Tap another part and paste it.")
		end,
		nil,
		"copy"
	)
	button = Ui.button(frame, "Paste look", "secondary", UDim2.new(0.5, -3, 1, 0), function()
		if not v5 then return end
		edit(function(p)
			for _, v10 in ipairs(v5.class == class and v3 or v2.hw) do
				p[v10] = v5.fields[v10]
			end
		end)
	end, { Position = UDim2.new(0.5, 3, 0, 0) }, "clipboard")
	if not v5 then Ui.setKind(button, "disabled") end

	if #v7 > 1 then
		local tabs = Ui.tabs(body, v7, { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, Ui.rowH()) }, function(p)
			kind = p
			v4 = nil
			data.redraw()
		end)
		tabs(kind)
	end
	local function slotsNow()
		local selected2 = KitState.selected()
		if kind == "sc" and class == "drum" and selected2 and selected2.tm then
			return {
				{ "sc", "Colour 1" },
				{ "s2", "Colour 2" },
			}
		end
		if
			kind == "hc"
			and selected2
			and selected2.h
			and VB_DrumShopLooks.HEAD[selected2.h]
			and VB_DrumShopLooks.HEAD[selected2.h].draw
		then
			return {
				{ "hc", "Head" },
				{ "a1", "Art 1" },
				{ "a2", "Art 2" },
			}
		end
		return {
			{ kind, "" },
		}
	end
	local v10 = slotsNow()
	local v11 = false
	for _, v12 in ipairs(v10) do
		v11 = v11 or v12[1] == v4
	end
	if not v11 then v4 = v10[1][1] end
	if #v10 > 1 then
		local tabs = Ui.tabs(body, v10, { LayoutOrder = 4, Size = UDim2.new(1, 0, 0, Ui.rowH()) }, function(p)
			v4 = p
			data.redraw()
		end)
		tabs(v4)
	end
	keep(function()
		if KitState.selected() and #slotsNow() ~= #v10 then task.defer(data.redraw) end
	end)

	if kind == "rc" then
		local block = Ui.block(body, 5, 4)
		Ui.toggle(block, {
			label = "Neon rims",
			note = "They glow in their colour",
			order = 1,
			get = function(): boolean
				local selected2 = KitState.selected()
				return selected2 ~= nil and selected2.nt == 1
			end,
			set = function(value) edit(function(p) p.nt = value and 1 or nil end) end,
		})
		Locks.tag(block:FindFirstChildWhichIsA("Frame"), "f:neon", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 8, 0, -6),
			ZIndex = 6,
		})
	end

	local function get() -- 4 equivalent calls inferred from this helper
		local selected2 = KitState.selected()
		return selected2 and selected2[v4]
	end
	local function set(value) -- 2 equivalent calls inferred from this helper
		if value then
			remember(value) -- inferred equivalent call
		end
		edit(function(p) p[v4] = value end)
	end
	local block = Ui.block(body, 6, 6)
	local rowH = Ui.rowH()
	local frame2 = Ui.frame(block, { Size = UDim2.new(1, 0, 0, rowH), LayoutOrder = 1 })
	local frame3 = Ui.new("Frame", frame2, { Size = fromOffset(rowH, rowH), BackgroundColor3 = C.raised })
	Ui.corner(frame3, 6)
	Ui.stroke(frame3, C.edge, 0.2)
	local input, hex = Ui.kit.input(frame2, {
		hint = "Own colour",
		props = {
			Position = fromOffset(rowH + 6, 0),
		},
		size = UDim2.new(1, -rowH * 2 - 12, 1, 0),
		on = function(value)
			local upper = value:gsub("[#%s]", ""):upper()
			if upper == (get() or "") then -- inferred equivalent call
				return
			elseif upper:match("^%x%x%x%x%x%x$") then
				set(upper) -- inferred equivalent call
				return
			end
			if upper ~= "" then Ui.toast("A colour code has 6 signs: 0-9 and A-F.", true) end
			data.redraw()
		end,
	})
	hex.Name = "Hex"
	local iconButton = Ui.iconButton(frame2, "palette", "Any colour", rowH, function()
		v6 = not v6
		data.redraw()
	end, { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0) })
	if v6 then Ui.setKind(iconButton, "success") end
	keep(function()
		local v12 = get() -- inferred equivalent call
		frame3.BackgroundColor3 = v12 and Color3.fromHex(v12) or C.raised
		if not input:IsFocused() then input.Text = v12 or "" end
	end)

	if v6 then
		local v12 = 0
		local v13 = 1
		local v14 = 1
		local block2 = Ui.block(block, 2, 6)
		local frame4 = Ui.frame(block2, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1 })
		Ui.text(frame4, "Any colour", "caption", "Muted", { Size = fromScale(0.6, 1) })
		Locks.tag(frame4, "#any", { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0) })
		local frame5 = Ui.new("Frame", block2, {
			Name = "Shade",
			Size = UDim2.new(1, 0, 0, 130),
			LayoutOrder = 2,
			BackgroundColor3 = Color3.new(1, 0, 0),
			Active = true,
		})
		Ui.corner(frame5, 6)
		for i, v15 in ipairs({
			{ Color3.new(1, 1, 1), NumberSequence.new(0, 1), 0 },
			{ Color3.new(), NumberSequence.new(1, 0), 90 },
		}) do
			local frame6 = Ui.new("Frame", frame5, {
				Size = fromScale(1, 1),
				BackgroundColor3 = v15[1],
				ZIndex = i + 1,
			})
			Ui.corner(frame6, 6)
			Ui.new("UIGradient", frame6, { Transparency = v15[2], Rotation = v15[3] })
		end
		local frame6 = Ui.new("Frame", block2, {
			Name = "Hue",
			Size = UDim2.new(1, 0, 0, Ui.touch and 32 or 22),
			LayoutOrder = 3,
			BackgroundColor3 = Color3.new(1, 1, 1),
			Active = true,
		})
		Ui.corner(frame6, 6)
		local colorSequenceKeypoints = {}
		for i = 0, 6 do
			colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1))
		end
		Ui.new("UIGradient", frame6, {
			Color = ColorSequence.new(colorSequenceKeypoints),
		})
		local function dot(frame7)
			local frame8 = Ui.new("Frame", frame7, {
				AnchorPoint = Vector2.one / 2,
				Size = fromOffset(16, 16),
				BackgroundColor3 = Color3.new(1, 1, 1),
				ZIndex = 6,
			})
			Ui.corner(frame8, 8)
			Ui.stroke(frame8, Color3.new(), 0, 2)
			return frame8
		end
		local v15 = dot(frame5)
		local v16 = dot(frame6)
		local function show()
			frame5.BackgroundColor3 = Color3.fromHSV(v12, 1, 1)
			local udim = fromScale(v13, 1 - v14)
			local color = Color3.fromHSV(v12, v13, v14)
			local udim2 = fromScale(v12, 0.5)
			v15.Position = udim
			v15.BackgroundColor3 = color
			v16.Position = udim2
		end
		local function put() -- 2 equivalent calls inferred from this helper
			show()
			local selected2 = KitState.selected()
			if selected2 then
				selected2[v4] = toHex(v12, v13, v14) -- inferred equivalent call
				KitState.touched(selected2.u)
			end
		end
		local function done()
			remember(toHex(v12, v13, v14)) -- inferred equivalent call
		end
		dragBox(frame5, function(p, p2) -- inferred equivalent call
			local v17 = 1 - p2
			v13 = p
			v14 = v17
			put() -- inferred equivalent call
		end, done)
		dragBox(frame6, function(p) -- inferred equivalent call
			v12 = math.min(p, 0.999)
			if v13 < 0.05 or v14 < 0.05 then
				v13 = 1
				v14 = 1
			end
			put() -- inferred equivalent call
		end, done)
		keep(function()
			local v17 = get() -- inferred equivalent call
			if v17 and v17 ~= toHex(v12, v13, v14) then -- inferred equivalent call
				local hue, saturation, value = Color3.fromHex(v17):ToHSV()
				if saturation > 0 and value > 0 then v12 = hue end
				v13 = saturation
				v14 = value
			end
			show()
		end)
	end

	local v12 = {}
	local function group(p, p2, p3)
		local block2 = Ui.block(block, p, 3)
		local frame4 = Ui.frame(block2, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1 })
		Ui.text(frame4, p2, "caption", "Muted", { Size = fromScale(0.6, 1) })
		if p3 then
			Locks.tag(frame4, p3, { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0) })
		end
		local frame5 = Ui.frame(block2, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
		})
		Ui.new("UIGridLayout", frame5, {
			CellSize = Ui.touch and fromOffset(44, 44) or UDim2.new(0.125, -4, 0, 31),
			CellPadding = fromOffset(4, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
		return frame5, block2
	end
	local function swatch(p, layoutOrder, hex2, value)
		local v13 = { hex = hex2 }
		local textButton = Ui.new("TextButton", p, {
			Name = "Swatch_" .. (hex2 or "own"),
			Text = hex2 and "" or "Own",
			TextSize = 14,
			FontFace = Ui.kit.font("body", "Bold"),
			TextColor3 = C.text,
			AutoButtonColor = false,
			BackgroundColor3 = hex2 and Color3.fromHex(hex2) or C.raised,
			LayoutOrder = layoutOrder,
		})
		textButton:SetAttribute("AccessibleName", value or "Own colour")
		Ui.corner(textButton, 5)
		local stroke = Ui.stroke(textButton, C.edge, 0.3)
		v13.button = textButton
		v13.edge = stroke
		textButton.Activated:Connect(function()
			set(v13.hex) -- inferred equivalent call
		end)
		v12[#v12 + 1] = v13
		return v13
	end
	local v13, v14 = group(3, "Recent")
	local v15 = {}
	for i = 1, 8 do
		v15[i] = swatch(v13, i, "FFFFFF", "Recent colour")
	end
	for i, list in ipairs(VB_DrumShop.PALETTES) do
		local v16 = group(3 + i, list.name, "#" .. list[1][1])
		if i == 1 then swatch(v16, 0, nil) end
		for j, item in ipairs(list) do
			swatch(v16, j, item[1], item[2])
		end
	end
	keep(function()
		v14.Visible = #entries > 0
		for i, v16 in ipairs(v15) do
			v16.hex = entries[i]
			v16.button.Visible = entries[i] ~= nil
			if entries[i] then v16.button.BackgroundColor3 = Color3.fromHex(entries[i]) end
		end
		local v16 = get() -- inferred equivalent call

		for _, v17 in ipairs(v12) do
			local match = v17.hex == v16
			local edge = v17.edge
			local edge2 = v17.edge
			local edge3 = v17.edge
			edge.Color = match and C.amber or C.edge
			edge2.Thickness = match and 3 or 1
			edge3.Transparency = match and 0 or 0.3
		end
	end)

	local function spread(layoutOrder, p, fn)
		Ui.button(body, p, "primary", UDim2.new(1, 0, 0, Ui.rowH()), function()
			local count = 0
			edit(function(p2, node)
				for _, child in ipairs(node.c) do
					local v16 = VB_DrumKits.MODEL[child.m]
					if v16 and fn(v16.cat) then
						for _, v17 in ipairs(v2[kind]) do
							child[v17] = p2[v17]
						end
						count += 1
					end
				end
			end)
			Ui.toast(("Done on %d parts"):format(count))
		end, { LayoutOrder = layoutOrder })
	end
	local lower
	for _, cat2 in ipairs(VB_DrumKits.CATS) do
		if cat2[1] == cat then lower = cat2[2]:lower() end
	end
	spread(7, "Use on all " .. lower, function(p): boolean return p == cat end)
	if kind == "hw" then
		spread(8, "Use on the whole kit", function(): boolean return true end)
	elseif class == "drum" then
		spread(8, "Use on all drums", function(key) return VB_DrumKits.DRUMS[key] end)
	elseif class == "cymbal" then
		spread(8, "Use on all cymbals", function(key) return VB_DrumKits.CYMBALS[key] end)
	end

	if class ~= "drum" then return end
	if kind == "sc" then
		local v16 = {
			{
				nil,
				"One colour",
				nil,
				function(p) Thumbs.look(p, "tom_rack", { f = "plain", sc = "2B5FD0" }) end,
			},
		}
		for _, v17 in ipairs(VB_DrumShopLooks.TWO) do
			v16[#v16 + 1] = {
				v17.id,
				v17.name,
				"t:" .. v17.id,
				function(p)
					Thumbs.look(p, "tom_rack", { f = "plain", sc = "2B5FD0", s2 = "F2D13B", tm = v17.id })
				end,
			}
		end
		tiles(9, "One or two colours", v16, function(p) return p.tm end, function(p, tm)
			p.tm = tm
			if not tm then p.s2 = nil end
		end)
		local v17 = {
			{
				nil,
				"Own",
				nil,
				function(p) Thumbs.model(p, selected.m) end,
			},
		}
		for _, finish in ipairs(VB_DrumShopLooks.FINISHES) do
			v17[#v17 + 1] = {
				finish.id,
				finish.name,
				"f:" .. finish.id,
				function(p) Thumbs.look(p, "tom_rack", { f = finish.id, sc = "5AA0E0" }) end,
			}
		end
		tiles(10, "Finish", v17, function(p) return p.f end, function(p, p2) p.f = p2 end)
	elseif kind == "hc" then
		local v16 = {
			{
				nil,
				"Own",
				nil,
				function(p)
					Thumbs.look(p, "tom_rack", { f = "plain", sc = "151518" }, Vector3.new(0, 1, 0.05))
				end,
			},
		}
		for _, head in ipairs(VB_DrumShopLooks.HEADS) do
			v16[#v16 + 1] = {
				head.id,
				head.name,
				"h:" .. head.id,
				function(p)
					Thumbs.look(p, "tom_rack", { f = "plain", sc = "151518", h = head.id }, Vector3.new(0, 1, 0.05))
				end,
			}
		end
		tiles(9, cat == "kick" and "Front head art" or "Head art", v16, function(p) return p.h end, function(p, p2)
			p.h = p2
			if not p2 then
				p.a1 = nil
				p.a2 = nil
			end
		end)
	end
end