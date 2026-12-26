local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local VB_DrumKitBuilder = require(ReplicatedStorage:WaitForChild("VB_DrumKitBuilder"))
local KitState = require(script.Parent.KitState)
local Ui = require(script.Parent.Ui)
local Scene = require(script.Parent.Scene)
local Sound = require(script.Parent.Sound)
local LookPage = require(script.Parent.LookPage)
local C = Ui.C

local Inspector = {}
local v = "PLACE"
local v2
local v3
local v4
local callbacks = {}
local v5, scroll, lastValue

local v6 = {
	Period = ".",
	Comma = ",",
	Slash = "/",
	Semicolon = ";",
	Quote = "'",
	LeftBracket = "[",
	RightBracket = "]",
	Minus = "-",
	Equals = "=",
	BackSlash = "\\",
	Zero = "0",
	One = "1",
	Two = "2",
	Three = "3",
	Four = "4",
	Five = "5",
	Six = "6",
	Seven = "7",
	Eight = "8",
	Nine = "9",
}

function Inspector.keyText(value)
	return v6[value] or value:gsub("^Keypad", "Num ")
end

local function keep(callback) -- 8 equivalent calls inferred from this helper
	callbacks[#callbacks + 1] = callback
	callback()
end
local function edit(fn) -- 3 equivalent calls inferred from this helper
	KitState.edit(function(p)
		local selected = KitState.selected()
		if selected then fn(selected, p) end
	end)
end
local function slotsOf(p)
	local result = {}
	for _, v7 in ipairs(VB_DrumKits.slots(KitState.kit)) do
		if v7.c.u == p then result[#result + 1] = v7 end
	end
	return result
end
local function words(value) -- 2 equivalent calls inferred from this helper
	return (value:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)$", "%1 %2"))
end
local function partName(part) -- 3 equivalent calls inferred from this helper
	local v7 = VB_DrumKits.MODEL[part.m]
	return v7 and v7.name or "Unknown part"
end

local actions = {}
Inspector.actions = actions
function actions.delete()
	local selected, v7 = KitState.selected()
	if not selected then return end
	KitState.edit(function(node) table.remove(node.c, v7) end)
	KitState.select(nil)
	Ui.toast(partName(selected) .. " removed") -- inferred equivalent call
end
function actions.duplicate(_)
	local selected = KitState.selected()
	if not selected then return end
	if #KitState.kit.c >= VB_DrumKits.MAX_PARTS then
		Ui.toast(("A kit holds up to %d parts."):format(VB_DrumKits.MAX_PARTS), true)
		return
	end
	local u
	KitState.edit(function(node)
		local copy = VB_DrumKits.copy(selected)
		copy.u = VB_DrumKits.newId(node)
		u = copy.u
		local v7 = math.max(1, VB_DrumKitBuilder.size(selected))
		copy.p[1] = selected.p[1] + v7 * 1.7 <= VB_DrumKits.BOX.x[2] and selected.p[1] + v7 * 1.7
			or selected.p[1] - v7 * 1.7
		copy.p[1] = math.floor(copy.p[1] * 10 + 0.5) / 10
		for _, v8 in ipairs(copy.a or {}) do
			v8.k = nil
			v8.t = nil
		end
		node.c[#node.c + 1] = copy
		VB_DrumKits.fillKeys(node)
	end)
	KitState.select(u)
end
function actions.mirror()
	local function fn(selected)
		local p = selected.p
		local r = selected.r
		local r2 = selected.r
		p[1], r[2], r2[3] = -selected.p[1], -selected.r[2], -selected.r[3]
	end

	KitState.edit(function(p)
		local selected = KitState.selected()
		if selected then fn(selected, p) end
	end)
end
function actions.hear()
	local selected = KitState.selected()
	local v7 = selected and slotsOf(selected.u)[1]
	if v7 then Scene.hit(v7) end
end

local function placePage()
	local function row(order, label, fn, fn2, step, min, max, fmt)
		keep(Ui.stepper(scroll, { -- inferred equivalent call
			label = label, order = order, step = step, min = min, max = max, fmt = fmt, begin = KitState.begin, commit = KitState.commit,
			get = function()
				local selected = KitState.selected()
				return selected and fn(selected) or 0
			end,
			set = function(value)
				local selected = KitState.selected()
				if selected then
					fn2(selected, value)
					KitState.touched(selected.u)
				end
			end,
		}))
	end
	local function axis(order, label, key, z, p) -- 2 equivalent calls inferred from this helper
		local v7 = if p then -1 else 1
		row(
			order,
			label,
			function(p2) return p2.p[key] * v7 end,
			function(p2, p3) p2.p[key] = math.floor(p3 * v7 * 100 + 0.5) / 100 end,
			0.1,
			p and -z[2] or z[1],
			p and -z[1] or z[2],
			"%.1f"
		)
	end
	axis(1, "Left / Right", 1, VB_DrumKits.BOX.x) -- inferred equivalent call
	axis(2, "Height", 2, VB_DrumKits.BOX.y) -- inferred equivalent call
	axis(3, "Forward", 3, VB_DrumKits.BOX.z, true)
	for i, v7 in ipairs({ { "Tilt", 1 }, { "Turn", 2 }, { "Roll", 3 } }) do
		row(
			3 + i,
			v7[1],
			function(p) return p.r[v7[2]] end,
			function(p, p2) p.r[v7[2]] = math.floor(p2 * 2 + 0.5) / 2 end,
			Scene.snap and 5 or 1,
			-180,
			180,
			"%d°"
		)
	end
	local selected = KitState.selected()
	local cat = VB_DrumKits.MODEL[selected.m].cat
	local function slide(order, label, key, list)
		keep(Ui.slider(scroll, { -- inferred equivalent call
			label = label, order = order, min = list[1] * 100, max = list[2] * 100, step = 2, fmt = "%d %%", begin = KitState.begin, commit = KitState.commit,
			get = function()
				local selected2 = KitState.selected()
				return selected2 and selected2[key] * 100 or 100
			end,
			set = function(value)
				local selected2 = KitState.selected()
				if selected2 then
					selected2[key] = value / 100
					KitState.touched(selected2.u)
				end
			end,
		}))
	end
	slide(7, "Size", "s", VB_DrumKits.SIZE)
	if VB_DrumKits.DRUMS[cat] then slide(8, "Shell depth", "d", VB_DrumKits.DEPTH) end
	if cat ~= "kick" and cat ~= "floortom" and cat ~= "throne" and cat ~= "pedal" and cat ~= "stand" then
		keep(Ui.toggle(scroll, { -- inferred equivalent call
			label = "Own stand", order = 9, get = function(): boolean
				local selected2 = KitState.selected()
				return selected2 ~= nil and selected2.st == 1
			end,
			set = function(value)
				edit(function(p) p.st = value and 1 or 0 end) -- inferred equivalent call
			end,
		}))
	end
	Ui.button(scroll, "Reset this part", "ghost", UDim2.new(1, 0, 0, Ui.rowH()), function()
		local function fn(state, p)
			local part = VB_DrumKits.newPart(p, state.m, state.p[1], state.p[3])
			local p2 = state.p
			p2[2], state.r = part.p[2], part.r
			state.s = 1
			state.d = 1
			state.st = 1
		end

		KitState.edit(function(p)
			local selected2 = KitState.selected()
			if selected2 then fn(selected2, p) end
		end)
	end, { LayoutOrder = 10 })
end

local function soundPage()
	local selected = KitState.selected()
	local v7 = slotsOf(selected.u)
	if #v7 == 0 then
		Ui.note(scroll, "This part makes no sound.", 1)
	elseif v3 and v7[v3] then
		local count = v3
		local soundLibrary = VB_DrumKits.soundLibrary()
		Ui.button(scroll, "Back", "ghost", UDim2.new(1, 0, 0, Ui.rowH()), function()
			v3 = nil
			Inspector.draw()
		end, { LayoutOrder = 1 }, "back")
		if not v4 then
			v4 = 1
			for i, list in ipairs(soundLibrary) do
				for _, item in ipairs(list) do
					if VB_DrumKits.sound(item[1]) == VB_DrumKits.sound(Sound.ref(v7[count])) then
						v4 = i
					end
				end
			end
		end
		local scroll2 = Ui.scroll(scroll, {
			Size = UDim2.new(1, 0, 0, Ui.rowH() + 6),
			LayoutOrder = 2,
		}, true)
		Ui.list(scroll2, 4, true, { VerticalAlignment = Enum.VerticalAlignment.Top })
		local total = 0
		for i, v8 in ipairs(soundLibrary) do
			local v9 = #v8.group * 8 + 22
			Ui.button(scroll2, v8.group, i == v4 and "primary" or "ghost", UDim2.fromOffset(v9, Ui.rowH()), function()
				v4 = i
				Inspector.draw()
			end, { LayoutOrder = i })
			if i == v4 then
				task.defer(function()
					scroll2.CanvasPosition = Vector2.new(math.max(0, total - 30), 0)
				end)
			end
			if i < v4 then total += v9 + 4 end
		end
		local function choose(sn)
			edit(function(p) -- inferred equivalent call
				p.a = p.a or {}

				for i = 1, count do
					p.a[i] = p.a[i] or {}
				end

				p.a[count].sn = sn
			end)
			local selected2 = KitState.selected()
			local v8 = slotsOf(KitState.sel)[count]
			Sound.play(Sound.ref(v8), selected2.vol * KitState.kit.mix.vol / 100, selected2.pit, selected2.pan)
		end
		local function byHand() -- 2 equivalent calls inferred from this helper
			local v8 = KitState.selected() and slotsOf(KitState.sel)[count]
			return v8 and v8.c.a and v8.c.a[count] and v8.c.a[count].sn
		end
		local button = Ui.button(
			scroll,
			VB_DrumKits.MODEL[selected.m].own and "Automatic (its own sound)" or "Automatic (sound kit)",
			"secondary",
			UDim2.new(1, 0, 0, Ui.rowH() + 2),
			function() choose(nil) end,
			{ LayoutOrder = 3 },
			"refresh"
		)
		keep(function() -- inferred equivalent call
			Ui.setKind(button, byHand() and "secondary" or "success") -- inferred equivalent call
		end)
		for i, v8 in ipairs(soundLibrary[v4]) do
			local button2 = Ui.button(scroll, words(v8[2]), "secondary", UDim2.new(1, 0, 0, Ui.rowH() + 2), function() -- inferred equivalent call
				choose(v8[1])
			end, {
				LayoutOrder = 3 + i,
			}, "play")
			keep(function() -- inferred equivalent call
				local v9 = byHand() -- inferred equivalent call
				Ui.setKind(
					button2,
					v9 and VB_DrumKits.sound(v9) == VB_DrumKits.sound(v8[1]) and "success" or "secondary"
				)
			end)
		end
	else
		for i, v8 in ipairs(v7) do
			local block = Ui.block(scroll, i, 4)
			Ui.heading(block, v8.name, 1)
			local frame = Ui.frame(block, {
				Size = UDim2.new(1, 0, 0, Ui.rowH() + 4),
				LayoutOrder = 2,
			})
			local v9 = Ui.rowH() + 4
			Ui.iconButton(frame, "play", "Hear " .. v8.name, v9, function()
				local v10 = slotsOf(KitState.sel)[i]
				if v10 then Scene.hit(v10) end
			end)
			local button = Ui.button(frame, "-", "secondary", UDim2.new(1, -v9 - 6, 1, 0), function()
				v3 = i
				v4 = nil
				Inspector.draw()
			end, {
				Position = UDim2.fromOffset(v9 + 6, 0),
			}, "note")
			keep(function() -- inferred equivalent call
				local v10 = KitState.selected() and slotsOf(KitState.sel)[i]
				if not v10 then return end
				local sn = v10.c.a and v10.c.a[i] and v10.c.a[i].sn
				local v11 = words(select(3, VB_DrumKits.sound(Sound.ref(v10))) or "No sound") -- inferred equivalent call
				Ui.setKind(button, "secondary", sn and "Own sound: " .. v11 or v10.own and v11 or "Automatic: " .. v11)
			end)
		end
		local function slide(order, label, key, min, max, step, fmt, mid)
			keep(Ui.slider(scroll, { -- inferred equivalent call
				label = label, order = order, min = min, max = max, step = step, fmt = fmt, mid = mid, begin = KitState.begin, commit = function()
					KitState.commit()
					actions.hear()
				end,
				get = function()
					local selected2 = KitState.selected()
					return selected2 and selected2[key] or 0
				end, set = function(value)
					local selected2 = KitState.selected()
					if selected2 then selected2[key] = value end
				end,
			}))
		end
		slide(10, "Volume", "vol", 0, 150, 1, "%d %%")
		slide(
			11,
			"Pitch",
			"pit",
			-12,
			12,
			0.5,
			function(p): string return if p == 0 then "0" else ("%+.1f"):format(p) end,
			true
		)
		slide(12, "Left / Right speaker", "pan", -100, 100, 5, function(p)
			if p == 0 then return "Middle" end
			return p < 0 and "L " .. -p or "R " .. p
		end, true)
	end
end

local function slotName(node) -- 2 equivalent calls inferred from this helper
	return partName(node.c) .. (node.name ~= "HIT" and node.name ~= "KICK" and " " .. node.name or "") -- inferred equivalent call
end
local function keysPage()
	local selected = KitState.selected()
	local v7 = slotsOf(selected.u)
	if #v7 == 0 then
		Ui.note(scroll, "This part is not played with a key.", 1)
		return
	end
	if Ui.touch and not UserInputService.KeyboardEnabled then
		Ui.note(scroll, "Keys are for a keyboard. On a phone use LAYOUT to place the pads.", 0)
	end
	for i, v8 in ipairs(v7) do
		local block = Ui.block(scroll, i, 4)
		Ui.heading(block, v8.name, 1)
		for j, key in ipairs(v8.keys) do
			local frame = Ui.frame(block, {
				Size = UDim2.new(1, 0, 0, Ui.rowH() + 4),
				LayoutOrder = 1 + j,
			})
			local v9 = v2 and v2.u == selected.u and v2.art == i and v2.index == j
			local index = j
			Ui.button(
				frame,
				v9 and "Press a key ..." or Inspector.keyText(key),
				v9 and "primary" or "secondary",
				UDim2.new(1, -Ui.rowH() - 10, 1, 0),
				function()
					v2 = { u = selected.u, art = i, index = index }
					Inspector.draw()
				end
			)
			local v10 = j
			Ui.iconButton(frame, "close", "Remove key", Ui.rowH() + 4, function()
				edit(function(p) table.remove(p.a[i].k, v10) end) -- inferred equivalent call
				v2 = nil
				Inspector.draw()
			end, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) })
		end
		if #v8.keys < 3 then
			local v9 = v2 and v2.u == selected.u and v2.art == i and v2.index > #v8.keys
			Ui.button(
				block,
				v9 and "Press a key ..." or "Add a key",
				v9 and "primary" or "ghost",
				UDim2.new(1, 0, 0, Ui.rowH() + 4),
				function()
					v2 = { u = selected.u, art = i, index = #v8.keys + 1 }
					Inspector.draw()
				end,
				{ LayoutOrder = 9 },
				not v9 and "plus" or nil
			)
		end
	end

	Ui.note(scroll, "Space, Backspace, Tab and Enter can not be used.", 20)
end
function Inspector.isWaiting(): boolean
	return v2 ~= nil
end
function Inspector.key(p): boolean
	if not v2 then return false end
	local v7 = v2
	local name = p.Name
	v2 = nil
	if VB_Drums.keyFromName(name) then
		local v8
		KitState.edit(function(p2)
			local v9, v10, v11
			for _, v12 in ipairs(VB_DrumKits.slots(p2)) do
				if v12.c.u == v7.u and v12.art == v7.art then v9 = v12 end
				local index = table.find(v12.keys, name)
				if index then
					v10 = v12
					v11 = index
				end
			end
			if not v9 or v10 == v9 then return end
			local c = v9.c
			c.a = c.a or {}
			for i = 1, v7.art do
				c.a[i] = c.a[i] or {}
			end
			local k = c.a[v7.art].k or {}
			c.a[v7.art].k = k
			local v12 = k[v7.index]
			if v10 then
				if v12 then
					v10.keys[v11] = v12
				else
					table.remove(v10.keys, v11)
				end
				v8 = Inspector.keyText(name) .. " was " .. slotName(v10) .. (v12 and ". Swapped." or ". Moved here.") -- inferred equivalent call
			end
			k[math.min(v7.index, #k + 1)] = name
			if v10 and #v10.keys == 0 then
				VB_DrumKits.fillKeys(p2)
				for _, v13 in ipairs(VB_DrumKits.slots(p2)) do
					if v13.c.u == v10.c.u and v13.art == v10.art then
						v8 = Inspector.keyText(name)
							.. " was "
							.. slotName(v10) -- inferred equivalent call
							.. ". It is now on "
							.. Inspector.keyText(v13.keys[1] or "?")
							.. "."
					end
				end
			end
		end)
		if v8 then Ui.toast(v8) end
		Inspector.draw()
		return true
	end

	Ui.toast("That key can not be used.", true)
	Inspector.draw()
	return true
end

local v7 = {
	PLACE = placePage,
	LOOK = function()
		LookPage({
			body = scroll,
			keep = keep,
			edit = edit,
			redraw = function()
				if v == "LOOK" and KitState.selected() then Inspector.draw() end
			end,
		})
	end,
	SOUND = soundPage,
	KEYS = keysPage,
}
local frame, tabs, v8, v9
local function kitPage()
	Ui.note(scroll, "Tap a part to change it. Tap one in Parts to add it.", 1)
	keep(Ui.slider(scroll, { -- inferred equivalent call
		label = "Kit volume", order = 2, min = 0, max = 150, step = 1, fmt = "%d %%", begin = KitState.begin, commit = KitState.commit,
		get = function() return KitState.kit and KitState.kit.mix.vol or 100 end, set = function(vol)
			if KitState.kit then KitState.kit.mix.vol = vol end
		end,
	}))
	Ui.heading(scroll, "Sound kit", 3)
	Ui.note(
		scroll,
		"The drums play this one, whatever they look like. Triangle, wood block and other extras keep their own sound.",
		4
	)
	local v10 = {}
	for i, v11 in ipairs(VB_Drums.KIT_ORDER) do
		v10[i] = { v11, VB_Drums.KITS[v11].name }
	end
	local choices
	choices = Ui.kit.choices(scroll, v10, function(p)
		Sound.kit(p)
		Sound.warm(KitState.kit)
		choices(p)
	end, 4)
	choices(Sound.kit())
	Ui.button(scroll, "All parts automatic", "secondary", UDim2.new(1, 0, 0, Ui.rowH()), function()
		local count = 0
		KitState.edit(function(node)
			for _, child in ipairs(node.c) do
				for _, v11 in ipairs(child.a or {}) do
					if v11.sn then
						v11.sn = nil
						count += 1
					end
				end
			end
		end)
		Ui.toast(
			count > 0 and ("%d sounds follow the sound kit again"):format(count)
				or "Every part already follows the sound kit"
		)
	end, { LayoutOrder = 30 })
	local function switch(order, label, fn, fn2) -- 2 equivalent calls inferred from this helper
		Ui.toggle(scroll, { label = label, order = order, get = fn, set = fn2 })
	end
	switch(31, "Snap", function() return Scene.snap end, function(snap) Scene.snap = snap end) -- inferred equivalent call
	switch(32, "Drummer figure", function() return v9.figure end, function(figure) -- inferred equivalent call
		v9.figure = figure
		Scene.showFigure(figure)
	end)
	Ui.button(scroll, "Save as new kit", "secondary", UDim2.new(1, 0, 0, Ui.rowH()), function()
		v9.saveAs()
	end, {
		LayoutOrder = 33,
	})
	Ui.button(scroll, "Reset the kit", "danger", UDim2.new(1, 0, 0, Ui.rowH()), function()
		Ui.dialog({
			title = "Reset the kit?",
			message = "Every part goes back to how it was when you opened this kit. UNDO brings your changes back.",
			buttons = {
				{ "Cancel", "ghost" },
				{ "Reset", "danger", function() KitState.resetKit() end },
			},
		})
	end, { LayoutOrder = 34 })
end

function Inspector.draw()
	if not (v5 and KitState.kit) then return end
	local selected = KitState.selected()
	if v2 and (not selected or v2.u ~= selected.u or v ~= "KEYS") then v2 = nil end
	local v10 = (selected and selected.u .. selected.m or "kit") .. v .. tostring(v3) .. tostring(v4)
	local canvasPosition = v10 == lastValue and scroll.CanvasPosition or Vector2.zero
	lastValue = v10
	callbacks = {}
	for _, guiObject in ipairs(scroll:GetChildren()) do
		if guiObject:IsA("GuiObject") then guiObject:Destroy() end
	end
	for _, child in ipairs(frame:GetChildren()) do
		child:Destroy()
	end
	local v11 = selected and VB_DrumKits.MODEL[selected.m]
	local touch = selected and Ui.touch
	Ui.text(frame, selected and partName(selected) or "Your kit", "strong", "Text", { -- inferred equivalent call
		Size = touch and UDim2.new(1, -146, 0, 44) or UDim2.new(1, 0, 0, 24),
		TextWrapped = touch,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	v8.Visible = v11 ~= nil
	local v12 = 28
	if selected then
		local v13 = if Ui.touch then 44 else 38
		local v14 = {
			{
				"Copy",
				function() actions.duplicate() end,
				icon = "copy",
			},
			{ "Mirror", actions.mirror, icon = "mirror" },
			{ "Delete", actions.delete, "danger", icon = "trash" },
		}
		for i, v15 in ipairs(v14) do
			if touch then
				Ui.iconButton(frame, v15.icon, v15[1], v13, v15[2], {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, (i - 3) * (v13 + 4), 0, 0),
				})
			else
				Ui.button(frame, v15[1], v15[3] or "secondary", UDim2.new(1 / 3, -3, 0, v13), v15[2], {
					Position = UDim2.new((i - 1) / 3, i > 1 and 2 or 0, 0, 27),
				})
			end
		end
		local v15 = touch and v13 + 4 or 33 + v13
		v8.Position = UDim2.fromOffset(0, v15)
		v12 = v15 + Ui.rowH() + (if touch then 4 else 8)
	end
	local v13 = scroll
	local v14 = scroll
	v13.Position, v14.Size = UDim2.fromOffset(0, v12), UDim2.new(1, 0, 1, -v12)
	if not selected then
		kitPage()
	elseif v11 then
		tabs(v)
		v7[v]()
	else
		Ui.note(
			scroll,
			"This part comes from a newer version of the game. It is kept, but it can not be changed here.",
			1
		)
	end

	task.defer(function() scroll.CanvasPosition = canvasPosition end)
end

function Inspector.setTab(tab)
	v = tab
	v3 = nil
	v2 = nil
	Inspector.draw()
end
function Inspector.build(p, p2)
	v5 = p
	v9 = p2
	frame = Ui.frame(p, { Size = UDim2.new(1, 0, 0, 80) })
	tabs, v8 = Ui.tabs(p, {
		{ "PLACE", "Place" },
		{ "LOOK", "Look" },
		{ "SOUND", "Sound" },
		{ "KEYS", "Keys" },
	}, { Size = UDim2.new(1, 0, 0, Ui.rowH()) }, Inspector.setTab)
	scroll = Ui.scroll(p, {})
	Ui.list(scroll, if Ui.touch then 6 else 5)
	Ui.pad(scroll, 2, 3, 9, 14)
	local m
	KitState.on("select", function()
		v3 = nil
		v4 = nil
		v2 = nil
		m = KitState.selected() and KitState.selected().m
		Inspector.draw()
	end)
	KitState.on("kit", function()
		local selected = KitState.selected()
		if not KitState.kit then return end
		if (selected and selected.m) ~= m or v == "KEYS" and not KitState.held then
			m = selected and selected.m
			Inspector.draw()
			return
		end
		for _, v10 in ipairs(callbacks) do
			v10()
		end
	end)
end

return Inspector