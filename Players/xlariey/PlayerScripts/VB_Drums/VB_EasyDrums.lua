local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_Client = script.Parent.Parent:WaitForChild("VB_Client")
local UiKit = require(VB_Client:WaitForChild("UiKit"))
local VB_Easy = require(VB_Client:WaitForChild("VB_Easy"))
local VB_EasyEdit = require(VB_Client:WaitForChild("VB_EasyEdit"))
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))

local VBEasyDrums = {}
VBEasyDrums.CFG = {
	GAP = 6,
	WIDE = 1.2,
	TALL = 0.42,
	HOLD = 0.16,
	ROLL = 0.075,
	ROLL_LEVEL = 0.85,
}

VBEasyDrums.PADS = {
	{ "CrashLeft", "CRASH", "cym" }, { "HiHatOpen", "OPEN HAT", "cym" }, { "Tom1", "TOM 1", "drum" }, {
		"Tom2",
		"TOM 2",
		"drum",
	}, { "Ride", "RIDE", "cym" },
	{ "HiHatClosed", "HAT", "cym" }, { "Kick", "KICK", "kick", 1 }, { "Snare", "SNARE", "snare" }, {
		"Kick",
		"KICK",
		"kick",
		2,
	}, { "Tom3", "FLOOR", "drum" },
}

function VBEasyDrums.layout(p, p2)
	local cfg = VBEasyDrums.CFG
	local v = math.min(p2, p * cfg.TALL)
	local v2 = p / 5
	local v3 = v / 2
	local v4 = v3 - cfg.GAP
	local v5 = math.min(v2 - cfg.GAP, v4 * cfg.WIDE)
	local result = {}
	for i = 1, #VBEasyDrums.PADS do
		result[i] = { x = v2 * ((i - 1) % 5 + 0.5), y = p2 - v + v3 * ((i - 1) // 5 + 0.5), w = v5, h = v4 }
	end
	return result
end

function VBEasyDrums:build(data)
	local v = { recs = {} }
	local frame = VB_UI.new("Frame", data.parent, {
		Name = "Easy",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	v.frame = frame
	v.area = frame

	local function level(data2, p) -- 1 equivalent call inferred from this helper
		local touch = VB_Easy.get("touch")
		local v2 = touch > 0 and data.tap(data2.btn, p) or VB_Drums.VEL_NORMAL
		return touch == 1 and VB_Drums.vel(VB_Drums.VEL_NORMAL + (v2 - VB_Drums.VEL_NORMAL) / 2) or v2
	end
	local function kickOf(p)
		if not (p.slot and data.own.handle) then return nil end
		local c, c2
		for _, slot in ipairs(data.own.handle.slots) do
			if slot.pad == p.id then
				if not c or slot.c.p[1] < c.p[1] then c = slot.c end
				if not c2 or slot.c.p[1] > c2.p[1] then c2 = slot.c end
			end
		end
		local v2 = p.slot == 1 and c or c2
		return v2 and v2.u
	end
	local function fingers(p)
		local count = 0
		for k in pairs(p.fingers) do
			if UiKit.ownerAlive(k) then
				count += 1
			else
				p.fingers[k] = nil
			end
		end
		return count
	end
	local function roll(state, p)
		state.rolling = true
		local v2 = os.clock() + VBEasyDrums.CFG.HOLD
		while true do
			task.wait(math.max(0, v2 - os.clock()))
			if fingers(state) < 2 or not (self.gui.Enabled and frame.Visible) then
				break
			end
			data.hit(state.index, state.slot, VB_Drums.vel(p * VBEasyDrums.CFG.ROLL_LEVEL), kickOf(state))
			v2 = math.max(v2 + VBEasyDrums.CFG.ROLL, os.clock())
		end
		state.rolling = false
	end
	function v.down(data2, p)
		if not UiKit.isFreshTap(p) then return end
		local v2 = level(data2, p) -- inferred equivalent call

		data.hit(data2.index, data2.slot, v2, kickOf(data2))
		data2.fingers[UiKit.ownerKey(p)] = true
		if not data2.rolling and fingers(data2) == 2 then task.spawn(roll, data2, v2) end
	end

	for i, pad in ipairs(VBEasyDrums.PADS) do
		local pad2 = data.makePad(i, { pad[1], pad[2], 0, 0, 40, 40, pad[3] }, nil, nil, v, pad[4])
		pad2.fingers = {}
		pad2.name.Text = pad[2]
	end
	function v.items()
		local result = {}
		for i, v2 in ipairs(VBEasyDrums.layout(v.w - 8, v.h - VB_Easy.BAR_H - 2)) do
			result[i] = {
				id = "p" .. i,
				gui = v.recs[i].btn,
				x = v2.x + 4,
				y = v2.y + VB_Easy.BAR_H,
				w = v2.w,
				h = v2.h,
			}
		end
		return result, v.w, v.h
	end
	function v.place(xOffset, yOffset)
		frame.Size = UDim2.fromOffset(xOffset, yOffset)
		v.w = xOffset
		v.h = yOffset
		VB_EasyEdit.place("drums", v.items())
		for _, rec in ipairs(v.recs) do
			VB_UI.style(rec.name, "heading")
		end
	end
	local toolPanel
	local bar = VB_Easy.bar(frame, {
		exit = data.standUp, settings = function() toolPanel.toggle("all") end,
		own = {
			id = "Auto",
			text = "Auto",
			icon = "play",
			on = function() self.setAuto(not data.auto.on) end,
		},
	})

	local valuesByKey = {}
	local function part(part2, layoutOrder, p)
		local box = VB_UI.box(part2, { LayoutOrder = layoutOrder })
		VB_UI.list(box, 6)
		VB_UI.text(box, p, "strong", { LayoutOrder = 1 })
		return box
	end
	toolPanel = VB_UI.toolPanel({
		name = "VB_EasyDrumPanel",
		title = "Drums",
		icon = "drums",
		host = self.gui,
		size = Vector2.new(420, 520),
		tabs = {
			{
				"all",
				"",
				nil,
				function(p)
					local state = data.State
					local ds = data.ds
					valuesByKey[1] = VB_UI.slider(p, {
						label = "My volume",
						min = 10,
						max = 150,
						step = 5,
						fmt = "%d %%",
						order = 1,
						get = function() return (state.volume or 1) * 100 end,
						set = function(value) state.volume = value / 100 end,
						commit = data.changed,
					})
					local segment = VB_UI.segment(part(p, 2, "Hit harder in the middle"), {
						{ 0, "Off" },
						{ 1, "Soft" },
						{ 2, "Strong" },
					}, function(value) VB_Easy.set("touch", value) end, {
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 50),
					})
					VB_UI.button(p, {
						text = "Move and resize the pads",
						icon = "hand",
						size = UDim2.new(1, 0, 0, 48),
						props = { LayoutOrder = 0 },
						on = function()
							toolPanel.close()
							VB_EasyEdit.start("drums", frame, v.items)
						end,
					})
					local v2 = {}
					local v3 = {}
					for i, v4 in ipairs(VB_Drums.KIT_ORDER) do
						v2[i] = { v4, VB_Drums.KITS[v4].name }
					end
					for i, pattern in ipairs(VB_Drums.PATTERNS) do
						v3[i] = { pattern.id, pattern.name }
					end
					local choices = VB_UI.choices(
						part(p, 3, "Sound"),
						v2,
						function(p2) VB_SheetsBus.drumSoundKit(p2) end,
						1
					)
					local v4 = part(p, 4, "Auto beat")
					valuesByKey[2] = VB_UI.stepper(v4, {
						label = "Tempo",
						fmt = "%d BPM",
						min = VB_Drums.MIN_BPM,
						max = VB_Drums.MAX_BPM,
						step = 5,
						order = 2,
						get = function() return ds().bpm end,
						set = function(bpm)
							local ds_2 = ds()
							ds_2.bpm = bpm
							data.changed()
						end,
					})
					local choices2 = VB_UI.choices(v4, v3, function(pattern)
						local ds_2 = ds()
						ds_2.pattern = pattern
						data.changed()
						self.refresh()
					end, 2)
					local segment2 = VB_UI.segment(part(p, 5, "Pads look like"), {
						{ "glass", "Stage glass" },
						{ "real", "Real kit" },
					}, function(look)
						local ds_2 = ds()
						ds_2.look = look
						data.changed()
						self.restyle()
						self.refresh()
					end, { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 50) })
					valuesByKey[3] = function()
						segment(VB_Easy.get("touch"))
						choices(ds().kit)
						choices2(ds().pattern)
						segment2(ds().look)
					end
					valuesByKey[3]()
				end,
			},
		},
	})

	local refresh = self.refresh
	function self.refresh()
		refresh()
		bar.own.setOn(data.auto.on)
		bar.own.setIcon(data.auto.on and "stop" or "play")
		for _, v2 in ipairs(valuesByKey) do
			v2()
		end
	end
	function v.show()
		local visible = VB_Easy.on()
		if visible then
			self.closeWindows()
		else
			toolPanel.close()
		end
		frame.Visible = visible
		return visible
	end
	return v
end

function VBEasyDrums.selfTest(): string
	for _, v in ipairs({
		{ 844, 332 },
		{ 844, 390 },
		{ 667, 317 },
		{ 568, 262 },
		{ 1024, 710 },
		{
			1366,
			966,
		},
	}) do
		local v2 = v[1] - 8
		local v3 = v[2] - VB_Easy.BAR_H - 2
		local layout = VBEasyDrums.layout(v2, v3)
		for i, v4 in ipairs(layout) do
			assert(v4.w >= 80 and v4.h >= 80, "small pad at " .. v[1])
			assert(
				v4.x - v4.w / 2 >= 0 and v4.x + v4.w / 2 <= v2 and v4.y - v4.h / 2 >= 0 and v4.y + v4.h / 2 <= v3,
				"outside at " .. v[1]
			)
			for j = i + 1, #layout do
				local v5 = layout[j]
				assert(
					math.abs(v4.x - v5.x) >= (v4.w + v5.w) / 2 or math.abs(v4.y - v5.y) >= (v4.h + v5.h) / 2,
					"overlap at " .. v[1]
				)
			end
		end
	end
	return "ok"
end

return VBEasyDrums