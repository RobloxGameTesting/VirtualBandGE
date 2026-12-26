local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local State = require(script.Parent.State)
local Theme = require(script.Parent.Theme)
local UiKit = require(script.Parent.UiKit)
local Scales = require(script.Parent.Scales)
local Strum = require(script.Parent.Strum)
local StrumNeck = require(script.Parent.StrumNeck)
local VB_Easy = require(script.Parent.VB_Easy)
local VB_EasyEdit = require(script.Parent.VB_EasyEdit)
local VB_Settings = require(ReplicatedStorage:WaitForChild("VB_Settings"))
local VB_Chords = require(ReplicatedStorage:WaitForChild("VB_Chords"))
local VB_StrumGesture = require(ReplicatedStorage:WaitForChild("VB_StrumGesture"))
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))

local VBEasyChords = {}

local v = {
	{ 0, "maj" },
	{ 7, "maj" },
	{ 9, "min" },
	{ 5, "maj" },
	{ 2, "min" },
	{ 4, "min" },
	{ 10, "maj" },
	{ 9, "dom7" },
}
local v2 = {
	{ 0, "min" },
	{ 8, "maj" },
	{ 3, "maj" },
	{ 10, "maj" },
	{ 5, "min" },
	{ 7, "min" },
	{ 7, "maj" },
	{ 5, "maj" },
}
VBEasyChords.CHORDS = {
	major = v, majpent = v, natminor = v2, minpent = v2,
	blues = {
		{ 0, "dom7" },
		{ 5, "dom7" },
		{ 7, "dom7" },
		{ 9, "min" },
		{ 2, "dom7" },
		{ 10, "dom7" },
		{ 3, "maj" },
		{ 4, "dom7" },
	},
	dorian = {
		{ 0, "min7" },
		{ 5, "dom7" },
		{ 10, "maj" },
		{ 3, "maj" },
		{ 2, "min" },
		{ 7, "min" },
		{ 0, "min" },
		{ 5, "maj" },
	},
	mixolydian = {
		{ 0, "maj" },
		{ 10, "maj" },
		{ 5, "maj" },
		{ 7, "min" },
		{ 2, "min" },
		{ 9, "min" },
		{ 0, "dom7" },
		{ 3, "maj" },
	},
	phrygian = {
		{ 0, "min" },
		{ 1, "maj" },
		{ 3, "maj" },
		{ 8, "maj" },
		{ 10, "min" },
		{ 5, "min" },
		{ 0, "maj" },
		{ 10, "maj" },
	},
	harmminor = {
		{ 0, "min" },
		{ 7, "dom7" },
		{ 5, "min" },
		{ 8, "maj" },
		{ 3, "maj" },
		{ 10, "maj" },
		{ 7, "maj" },
		{ 8, "dom7" },
	},
	lydian = {
		{ 0, "maj" },
		{ 2, "maj" },
		{ 7, "maj" },
		{ 9, "min" },
		{ 4, "min" },
		{ 11, "min" },
		{ 2, "dom7" },
		{ 5, "maj" },
	},
}
function VBEasyChords.slots(p, key)
	local result = {}
	for i, v3 in ipairs(VBEasyChords.CHORDS[key] or v) do
		result[i] = { r = (p + v3[1]) % 12, t = v3[2] }
	end
	return result
end

function VBEasyChords.bassNotes(p, list, lo, hi)
	local v3 = VB_Chords.styleNotes(p.r, p.t, list, "bass", "root", { lo = lo, hi = hi })[1]
	local result = {}
	for i, item in ipairs(list) do
		if v3 and i == v3.string then
			result[#result + 1] = v3
		else
			local v4
			for _, v5 in ipairs({ 0, 7, VB_Chords.typeInfo(p.t).iv[2] }) do
				for j = 0, 4 do
					local midi = item + j
					if v4 or midi % 12 ~= (p.r + v5) % 12 or not (lo <= midi) or not (midi <= hi) then
						continue
					end
					v4 = { string = i, midi = midi, fret = j }
				end
			end
			result[#result + 1] = v4
		end
	end
	return result, v3
end

local KeyCode = Enum.KeyCode
local v3 = {
	[KeyCode.One] = 1,
	[KeyCode.Two] = 2,
	[KeyCode.Three] = 3,
	[KeyCode.Four] = 4,
	[KeyCode.Five] = 5,
	[KeyCode.Six] = 6,
	[KeyCode.Seven] = 7,
	[KeyCode.Eight] = 8,
}
local v4 = { [KeyCode.S] = 1, [KeyCode.W] = -1 }
local v5 = { W = 960, H = 340, SIZE = { 0.85, 1, 1.2 } }

function VBEasyChords.build(data)
	local v6 = { hidden = false }
	local slots = VBEasyChords.slots(VB_Easy.get("key"), VB_Easy.get("scale"))
	local v7 = {
		guitar = { slots = slots },
		bass = { slots = slots, style = "full" },
		sens = 1,
		holdSec = 0.25,
		strumSpeed = 75,
	}
	local v8 = {}
	for _, v9 in ipairs({ "guitar", "bass" }) do
		v8[v9] = Strum.new(data.strumCtx(v9, function() return v7 end))
	end
	local v9 = {}
	local lastValue
	local v10 = {}
	function v8.bass.core:notesFor(selected)
		selected = selected or self:activeSlot()
		local tuning = data.tuningOf("bass")
		local joined = table.concat(tuning, ",")
		if joined ~= lastValue then
			lastValue = joined
			v10 = {}
			v9 = {}
		end
		if not v10[selected] then
			local v11 = v10
			local v12 = v9
			local bassNotes, v13 = VBEasyChords.bassNotes(slots[selected], tuning, data.rangeOf("bass"))
			v11[selected] = bassNotes
			v12[selected] = v13
		end
		return v10[selected]
	end
	local function strum() -- 6 equivalent calls inferred from this helper
		return v8[State.instrument == "bass" and "bass" or "guitar"]
	end

	local frame = VB_UI.new("Frame", data.gui, {
		Name = "Easy",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	v6.root = frame
	local uiScale = VB_UI.new("UIScale", frame, {})
	local hintLine = VB_UI.hintLine(frame, "1 - 8 chords     S / W strum down / up     Space mute")
	hintLine.AnchorPoint, hintLine.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, -4)
	local frame2 = VB_UI.new("Frame", frame, { Name = "Chords", ZIndex = 5 })
	local valuesByKey = ({})
	local valuesByKey2 = ({})
	for i = 1, 8 do
		valuesByKey[i] = VB_UI.button(frame2, {
			name = "Chord" .. i,
			text = "",
			style = "title",
			size = UDim2.fromOffset(100, 60),
			radius = 12,
		})
		valuesByKey2[i] = VB_UI.text(valuesByKey[i], tostring(i), "caption", {
			Name = "Key",
			Position = UDim2.fromOffset(10, 6),
			ZIndex = 6,
			tx = "Muted",
		})
	end
	local button = VB_UI.button(frame, {
		name = "EasyMute",
		text = "MUTE",
		icon = "hand",
		stack = true,
		size = UDim2.fromOffset(72, 100),
		radius = 12,
	})
	data.holdMute(button)
	local frame3 = VB_UI.new("Frame", frame, { Name = "Strings", Active = true, ClipsDescendants = true, radius = 12 })
	local strumNeck = StrumNeck.new(frame3)
	local VB_StrumGesture2 = VB_StrumGesture.new({ stringCount = 6, lowOnTop = true })
	local count = 6
	local function drawStrings() -- 1 equivalent call inferred from this helper
		count = #data.tuningOf(State.instrument)
		strumNeck.set(count, State.instrument)
		VB_StrumGesture2:setGeometry(frame3.AbsoluteSize.Y, count)
	end
	Theme.bind(strumNeck.paint)
	frame3:GetPropertyChangedSignal("AbsoluteSize")
		:Connect(function() VB_StrumGesture2:setGeometry(frame3.AbsoluteSize.Y, count) end)
	local bar
	local function place()
		local screen = VB_AutoLayout.screen(data.gui)
		if screen.w <= 0 then return end
		local BAR_H = VB_Easy.BAR_H
		if screen.tablet then BAR_H = math.max(BAR_H, screen.h - math.max(330, screen.w * 0.42)) end
		local w = screen.w
		local h = screen.h
		uiScale.Scale = 1
		if not screen.touch then
			uiScale.Scale = math.min(
				math.clamp(screen.h / 760, 0.85, 2) * (v5.SIZE[State.uiSize] or 1),
				(screen.w - 24) / v5.W
			)
			w = v5.W
			h = v5.H
		end
		hintLine.Visible = not screen.touch
		for _, v11 in ipairs(valuesByKey2) do
			v11.Visible = not screen.touch
		end
		local v11 = w - 24
		local v12 = h - BAR_H - 8
		frame.Size = UDim2.fromOffset(w, h)
		local v13 = math.floor(v11 * 0.39)
		frame2.Size = UDim2.fromOffset(w, h)
		local function item(id, gui, p, p2, p3, p4) -- 3 equivalent calls inferred from this helper
			return { id = id, gui = gui, x = p + p3 / 2, y = p2 + p4 / 2, w = p3, h = p4 }
		end
		local v14 = v13 / 2 - 4
		local v15 = (v12 + 6) / 4 - 6
		local items = {
			item("mute", button, v13 + 12 + 6, BAR_H, 72, v12), -- inferred equivalent call
			item("strings", frame3, v13 + 12 + 88, BAR_H, v11 - v13 - 88, v12), -- inferred equivalent call
		}
		for i, v16 in ipairs(valuesByKey) do
			items[i + 2] = item( -- inferred equivalent call
				"c" .. i,
				v16,
				12 + (i - 1) % 2 * (v13 / 2 + 4),
				BAR_H + (i - 1) // 2 * (v12 + 6) / 4,
				v14,
				v15
			)
		end
		v6.items = items
		v6.w = w
		v6.h = h
		VB_EasyEdit.place("guitar", items, w, h)
	end

	local function mark()
		for i, v11 in ipairs(valuesByKey) do
			VB_UI.setButton(v11, {
				text = Scales.ROOTS[slots[i].r + 1].name .. VB_Chords.typeInfo(slots[i].t).suffix,
				kind = i == strum().core.selected and "primary" or "normal", -- inferred equivalent call
			})
			VB_UI.tag(valuesByKey2[i], "Tx", i == strum().core.selected and "OnAccent" or "Muted") -- inferred equivalent call
		end
	end
	local function tapChord(selected)
		local v11 = strum() -- inferred equivalent call
		if not v11:isEnabled() then return end
		v11.epoch += 1
		v11.core.selected = selected
		if State.instrument == "bass" then
			v11.core:notesFor(selected)
			local v12 = v9[selected]
			if v12 then
				v11:onPlucks({
					{ string = v12.string, dir = 1, speed01 = 0.6, order = 1, offset = 0 },
				})
			end
		else
			v11:keyStrum(1)
		end
		mark()
	end
	function v6.key(key, key2): boolean
		if UserInputService:GetFocusedTextBox() then return false end
		local selected = v3[key]
		local v11 = v4[key]
		if key2 and selected then
			tapChord(selected)
		elseif key2 and v11 then
			strum():keyStrum(v11) -- inferred equivalent call
		end
		return selected ~= nil or v11 ~= nil
	end
	for i, v11 in ipairs(valuesByKey) do
		v11.InputBegan:Connect(function(input)
			if UiKit.isTap(input.UserInputType) and UiKit.isFreshTap(input) then tapChord(i) end
		end)
	end
	local v11 = {}
	frame3.InputBegan:Connect(function(input)
		if not UiKit.isTap(input.UserInputType) then return end
		local ownerKey = UiKit.ownerKey(input)
		if v11[ownerKey] then return end
		v11[ownerKey] = true
		local function at(position) -- 2 equivalent calls inferred from this helper
			return position.X - frame3.AbsolutePosition.X, position.Y - frame3.AbsolutePosition.Y
		end
		local v12, v13 = at(input.Position) -- inferred equivalent call
		local rowAt = VB_StrumGesture2:rowAt(v13)
		if rowAt then
			strum():onPlucks({ -- inferred equivalent call
				{
					string = VB_StrumGesture2:stringOfRow(rowAt),
					dir = 1,
					speed01 = 0.5,
					order = 1,
					offset = 0,
				},
			})
		end
		VB_StrumGesture2:began(ownerKey, v12, v13, os.clock(), rowAt)
		local inputChangedConnection, inputEndedConnection
		local function finish() -- 2 equivalent calls inferred from this helper
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			v11[ownerKey] = nil
			VB_StrumGesture2:ended(ownerKey)
		end
		inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
			if not UiKit.ownsMove(ownerKey, input2) then return end
			local v14, v15 = at(input2.Position) -- inferred equivalent call
			local absoluteSize = frame3.AbsoluteSize
			if
				not frame.Visible
				or v14 < -0.1 * absoluteSize.X
				or 1.1 * absoluteSize.X < v14
				or v15 < -0.25 * absoluteSize.Y
				or 1.25 * absoluteSize.Y < v15
			then
				finish() -- inferred equivalent call
				return
			end
			strum():onPlucks(VB_StrumGesture2:moved(ownerKey, v14, v15, os.clock())) -- inferred equivalent call
		end)
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
			if UiKit.ownsEnd(ownerKey, input2) then
				finish() -- inferred equivalent call
			end
		end)
	end)
	for _, v12 in pairs(v8) do
		v12:onPluck(strumNeck.pluck)
	end

	local segment, segment2, choices
	local function song()
		local v12 = VB_Easy.get("key")
		local scale = VB_Easy.get("scale")
		table.move(VBEasyChords.slots(v12, scale), 1, 8, 1, slots)
		lastValue = nil
		for _, v13 in pairs(v8) do
			v13:invalidate()
		end
		mark()
		bar.own.setText(Scales.ROOTS[v12 + 1].name .. " " .. Scales.get(scale).name)
		if segment then
			segment(v12)
			segment2(v12)
			choices(scale)
		end
	end
	local toolPanel = VB_UI.toolPanel({
		name = "VB_EasySong",
		title = "Song",
		icon = "note",
		host = data.gui,
		size = Vector2.new(440, 520),
		tabs = {
			{
				"all",
				"",
				nil,
				function(p)
					local v12 = { {}, {} }
					for i, root in ipairs(Scales.ROOTS) do
						table.insert(v12[i <= 6 and 1 or 2], { i - 1, root.name })
					end
					local function pick(value)
						VB_Easy.set("key", value)
					end
					VB_UI.button(p, {
						text = "Move and resize the buttons",
						icon = "hand",
						size = UDim2.new(1, 0, 0, 48),
						props = { LayoutOrder = 0 },
						on = function() v6.edit() end,
					})
					VB_UI.text(p, "Key", "heading", { LayoutOrder = 1 })
					segment = VB_UI.segment(p, v12[1], pick, {
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 50),
					})
					segment2 = VB_UI.segment(p, v12[2], pick, {
						LayoutOrder = 3,
						Size = UDim2.new(1, 0, 0, 50),
					})
					VB_UI.text(p, "Scale", "heading", { LayoutOrder = 4 })
					local v13 = {}
					for i, easyScale in ipairs(VB_Settings.EASY_SCALES) do
						v13[i] = { easyScale, Scales.get(easyScale).name }
					end
					choices = VB_UI.choices(p, v13, function(value) VB_Easy.set("scale", value) end, 4)
					song()
				end,
			},
		},
	})
	function v6.edit()
		toolPanel.close()
		VB_EasyEdit.start("guitar", frame, function() return v6.items, v6.w, v6.h end)
	end
	local function pro()
		if State.strum then VB_Easy.set("strum", "pro") end
		if VB_Easy.on() then VB_Easy.set("mode", "pro") end
	end
	bar = VB_Easy.bar(frame, {
		settings = data.settings,
		pro = pro,
		own = {
			id = "Song",
			text = "C Major",
			icon = "note",
			w = 210,
			on = function() toolPanel.toggle("all") end,
		},
	})

	v6.on = false
	function v6.show(on): boolean
		local on2 = v6.on
		if on and not on2 then State.octaveUp = false end
		if not on and on2 then toolPanel.close() end

		v6.on = on
		frame.Visible = on and not v6.hidden
		for k, v12 in pairs(v8) do
			v12:setEnabled(on and k == State.instrument)
		end
		if on then
			place()
			drawStrings() -- inferred equivalent call

			mark()
			VB_UI.setButton(button, {
				kind = State.held.mute and "primary" or "normal",
			})
		end
		return not on and not v6.hidden
	end
	VB_Easy.onChanged(function()
		song()
		State.hook("refreshUI")
	end)
	VB_AutoLayout.watch(data.gui, place)
	data.gui:GetPropertyChangedSignal("Enabled"):Connect(place)
	place()
	song()
	return v6
end

function VBEasyChords.selfTest(list)
	local count = 0
	for _, easyScale in ipairs(VB_Settings.EASY_SCALES) do
		assert(#VBEasyChords.CHORDS[easyScale] == 8 and Scales.get(easyScale), easyScale)
		for i = 0, 11 do
			for _, v6 in ipairs(VBEasyChords.slots(i, easyScale)) do
				for _, item in ipairs(list) do
					local set = {}
					for _, v7 in ipairs(VB_Chords.typeInfo(v6.t).iv) do
						set[(v6.r + v7) % 12] = true
					end
					local v7 = {
						VB_Chords.styleNotes(v6.r, v6.t, item.guitar, "guitar", "full", {
							lo = item.glo,
							hi = item.ghi,
						}),
						(VBEasyChords.bassNotes(v6, item.bass, item.blo, item.bhi)),
					}
					assert(
						#v7[1] >= 3 and #v7[2] == #item.bass,
						("%s key %d chord %d%s: %d / %d notes"):format(easyScale, i, v6.r, v6.t, #v7[1], #v7[2])
					)
					for _, list2 in ipairs(v7) do
						for _, item2 in ipairs(list2) do
							assert(set[item2.midi % 12], "wrong note")
							count += 1
						end
					end
				end
			end
		end
	end
	return count
end

return VBEasyChords