local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

local DrumUi = {}
DrumUi.COLUMN = 76

local v = { { "glass", "Stage glass" }, { "real", "Real kit" } }

function DrumUi:build(cx)
	local ds = cx.ds
	local changed = cx.changed
	local state = cx.State
	local auto = cx.auto
	local own = cx.own
	local phone = cx.phone
	local recs = cx.recs
	local function openBuilder()
		self.closeWindows()
		if VB_SheetsBus.openDrumKitEditor then
			VB_SheetsBus.openDrumKitEditor(own.handle and own.handle.ref)
		end
	end
	local function toBuilder(p): boolean -- 3 equivalent calls inferred from this helper
		if not (own.handle and VB_SheetsBus.openDrumKitEditor) then return false end
		self.closeWindows()
		VB_SheetsBus.openDrumKitEditor(own.handle.ref, p)
		return true
	end

	local toolPanel
	local v2 = VB_UI.playBar(self.pro, { vertical = phone })
	v2.label("drums", "Drums")
	local button = v2.button({
		id = "Kit",
		text = "Sound",
		icon = phone and "note" or "down",
		w = 220,
		on = function() toolPanel.toggle("kit") end,
	})
	local v3 = not phone and v2.button({ id = "Builder", text = "Build", icon = "wrench", on = openBuilder }) or nil
	local volume = v2.volume(function() return state.volume or 1 end, function(p)
		state.volume = math.clamp((state.volume or 1) + p, 0.1, 1.5)
		self.showVolume()
		changed()
	end, function() toolPanel.toggle("settings") end)
	local button2 = v2.button({
		id = "Auto",
		text = "Auto",
		icon = "play",
		on = function() toolPanel.toggle("auto") end,
	})
	local button3 = v2.button({ id = "Choke", text = "Choke  (Space)", short = "Choke", icon = "hand" })
	button3.btn.InputBegan:Connect(function(input)
		if cx.TAP[input.UserInputType] then cx.choke() end
	end)
	local v4 = not phone and v2.button({
		id = "Vel",
		text = "Level 100",
		w = 108,
		on = function()
			cx.vel.base = VB_Drums.VEL_NORMAL
			self.showVel()
		end,
	}) or nil
	v2.button({
		id = "Settings",
		text = "Settings",
		short = "Setup",
		icon = "settings",
		iconOnly = true,
		w = 44,
		on = function() toolPanel.toggle("settings") end,
	})
	v2.button({
		id = "Exit",
		text = "Leave",
		icon = "exit",
		iconOnly = true,
		w = 44,
		kind = "danger",
		on = function() cx.standUp() end,
	})

	local hintLine = VB_UI.hintLine(self.pro, phone and "Middle of a pad = loud, edge = soft" or cx.velHintText())
	if not phone then cx.setVelHint(hintLine) end

	function self.showVolume()
		volume()
		if self.volumeRow then self.volumeRow() end
	end
	function self.showVel()
		if v4 then v4.setText("Level " .. cx.vel.base) end
	end

	local choices, choices2, stepper, button4, segment, segment2
	local function kitTab(p)
		if VB_SheetsBus.openDrumKitEditor then
			VB_UI.button(p, {
				text = "Build your own kit (the look)",
				icon = "wrench",
				size = UDim2.new(1, 0, 0, 48),
				on = openBuilder,
				props = { LayoutOrder = 1 },
			})
		end
		VB_UI.text(p, "Sound kit", "heading", { LayoutOrder = 2 })
		local v5 = {}
		for i, v6 in ipairs(VB_Drums.KIT_ORDER) do
			v5[i] = { v6, VB_Drums.KITS[v6].name }
		end
		choices = VB_UI.choices(p, v5, function(p2) VB_SheetsBus.drumSoundKit(p2) end, 2)
		choices(ds().kit)
	end
	local function autoTab(p)
		button4 = VB_UI.button(p, {
			text = "Start",
			icon = "play",
			kind = "primary",
			size = UDim2.new(1, 0, 0, 48),
			on = function() self.setAuto(not auto.on) end,
			props = { LayoutOrder = 1 },
		})
		stepper = VB_UI.stepper(p, {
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
				changed()
			end,
		})
		VB_UI.text(p, "Beat", "heading", { LayoutOrder = 3 })
		local v5 = {}
		for i, pattern in ipairs(VB_Drums.PATTERNS) do
			v5[i] = { pattern.id, pattern.name }
		end
		choices2 = VB_UI.choices(p, v5, function(pattern)
			local ds_2 = ds()
			ds_2.pattern = pattern
			changed()
			self.refresh()
		end, 3)
		self.refresh()
	end
	local function titled(p, layoutOrder, p2)
		local box = VB_UI.box(p, { LayoutOrder = layoutOrder })
		VB_UI.list(box, 6)
		VB_UI.text(box, p2, "strong", { LayoutOrder = 1 })
		return box
	end
	local function settingsTab(p)
		self.volumeRow = VB_UI.slider(p, {
			label = "My volume", min = 10, max = 150, step = 5, fmt = "%d %%", order = 1,
			get = function() return (state.volume or 1) * 100 end, set = function(value)
				state.volume = value / 100
				volume()
			end, commit = changed,
		})
		segment = VB_UI.segment(titled(p, 2, "Pads look like"), v, function(look)
			local ds_2 = ds()
			ds_2.look = look
			changed()
			self.restyle()
			self.refresh()
		end, { LayoutOrder = 2 })
		if phone then
			if VB_SheetsBus.easyMode and VB_SheetsBus.easyMode() then
				VB_UI.button(p, {
					text = "EASY screen: ten big pads",
					icon = "hand",
					size = UDim2.new(1, 0, 0, 48),
					props = { LayoutOrder = 0 },
					on = function() VB_SheetsBus.easyMode("easy") end,
				})
			end
			segment2 = VB_UI.segment(titled(p, 3, "Hi-hats"), {
				{ false, "On the left" },
				{ true, "On the right" },
			}, function(hatsRight)
				local ds_2 = ds()
				ds_2.hatsRight = hatsRight
				changed()
				self.placePads(true)
				self.refresh()
			end, { LayoutOrder = 2 })
			VB_UI.button(p, {
				text = "Move the pads",
				icon = "move",
				size = UDim2.new(1, 0, 0, 48),
				props = { LayoutOrder = 4 },
				on = function()
					if toBuilder("layout") then -- inferred equivalent call
						return
					end

					self.closeWindows()
					self.setEditing(true)
				end,
			})
			VB_UI.button(p, {
				text = "Reset the pads",
				icon = "refresh",
				kind = "danger",
				size = UDim2.new(1, 0, 0, 48),
				props = { LayoutOrder = 5 },
				on = function()
					if toBuilder("layout") then -- inferred equivalent call
						return
					end
					VB_UI.dialog({
						title = "Reset the pads?",
						text = "Every pad goes back to its place. Pads you added are removed.",
						buttons = {
							{ "Cancel", "normal" },
							{ "Reset", "danger", function() cx.resetLayout() end },
						},
					})
				end,
			})
		else
			local segment3 = VB_UI.segment(titled(p, 3, "Size on the screen"), {
				{ 1, "Small" },
				{ 2, "Medium" },
				{ 3, "Large" },
			}, function(uiSize)
				state.uiSize = uiSize
				cx.fit()
				changed()
			end, { LayoutOrder = 2 })
			segment3(state.uiSize or 2)
		end
		self.refresh()
	end

	local v5
	local v6 = {}
	local v7 = ({})
	local function showKeys()
		for _, v8 in ipairs(v7) do
			VB_UI.setButton(v8.btn, {
				text = v5 == v8 and "Press a key" or cx.modLabel(v8.which),
				kind = v5 == v8 and "primary" or "normal",
			})
		end
		cx.updateVelHint()
		for _, v8 in ipairs(v6) do
			VB_UI.setButton(v8.btn, {
				text = v5 == v8 and "Press a key"
					or cx.keyText(cx.keyNames(VB_Drums.PADS[VB_Drums.INDEX[v8.padId]])[v8.slot]),
				kind = v5 == v8 and "primary" or "normal",
			})
		end
	end
	local function listen(p) -- 1 equivalent call inferred from this helper
		v5 = p
		pcall(function() ContextActionService:UnbindAction("VB_Drums") end)
		showKeys()
	end
	local function stopListening() -- 1 equivalent call inferred from this helper
		if not v5 then return end
		v5 = nil
		cx.rebindKeys()
		showKeys()
	end
	local function keysTab(p)
		VB_UI.para(p, "Click a key, then press the new one. Escape cancels.", "body", { LayoutOrder = 1 })
		local function row(p2, p3, p4, p5)
			local _, v8 = VB_UI.field(p, p3, p4, p2)
			p5.btn = VB_UI.button(v8, {
				text = "",
				size = UDim2.new(0, 124, 1, 0),
				props = { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0) },
				on = function()
					listen(p5) -- inferred equivalent call
				end,
			})
			return p5
		end
		v7[1] = row(2, "Ghost note", "Hold it for soft hits", { which = "ghost" })
		v7[2] = row(3, "Accent", "Hold it for loud hits", { which = "accent" })
		local v8 = 5
		for _, pad in ipairs(VB_Drums.PADS) do
			for i = 1, #pad.keys do
				v8 += 1
				local v9 = pad.id:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)", "%1 %2")
				v6[#v6 + 1] = row(v8, i == 1 and v9 or v9 .. " (2nd key)", nil, { padId = pad.id, slot = i })
			end
		end
		VB_UI.button(p, {
			text = "Reset all keys",
			icon = "refresh",
			kind = "danger",
			size = UDim2.new(1, 0, 0, 44),
			props = { LayoutOrder = 99 },
			on = function()
				v5 = nil
				local ds_2 = ds()
				ds_2.keys = {}
				local v9 = ds()
				local v10 = ds()
				v9.ghostKey = nil
				v10.accentKey = nil
				changed()
				cx.rebindKeys()
				self.refresh()
			end,
		})
		showKeys()
	end
	cx.keep(UserInputService.InputBegan:Connect(function(input)
		if not v5 or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local v8 = v5
		v5 = nil
		local keyCode = input.KeyCode
		if v8.which then
			if keyCode ~= Enum.KeyCode.Escape then
				local name = keyCode.Name
				local v9 = if v8.which == "ghost" then "accent" else "ghost"
				if
					not VB_Drums.keyFromName(name)
					or cx.padHasKey(name)
					or name == "LeftAlt"
					or name == "RightAlt"
					or table.find(cx.modNames(v9), name)
				then
					cx.rebindKeys()
					showKeys()
					VB_UI.toast("That key is already in use", "bad")
					return
				end
				local ds_2 = ds()
				ds_2[v8.which .. "Key"] = name
				changed()
			end
		elseif keyCode ~= Enum.KeyCode.Escape and VB_Drums.keyFromName(keyCode.Name) then
			local v9 = ds()
			local function names(padId) -- 3 equivalent calls inferred from this helper
				if not v9.keys[padId] then
					v9.keys[padId] = table.clone(cx.keyNames(VB_Drums.PADS[VB_Drums.INDEX[padId]]))
				end
				return v9.keys[padId]
			end
			local namesBySlot = names(v8.padId) -- inferred equivalent call
			local v10 = namesBySlot[v8.slot]
			for _, v11 in ipairs(v6) do
				if v11 ~= v8 and names(v11.padId)[v11.slot] == keyCode.Name then -- inferred equivalent call
					local names_2 = names(v11.padId) -- inferred equivalent call
					names_2[v11.slot] = v10
				end
			end
			for _, v11 in ipairs({ "ghost", "accent" }) do
				if table.find(cx.modNames(v11), keyCode.Name) then v9[v11 .. "Key"] = v10 end
			end
			namesBySlot[v8.slot] = keyCode.Name
			changed()
		end
		cx.rebindKeys()
		self.refresh()
	end))

	local tabs = {
		{ "kit", "Sound", "note", kitTab },
		{ "auto", "Auto", "play", autoTab },
		{ "settings", "Settings", "settings", settingsTab },
	}
	if not phone then tabs[4] = { "keys", "Keys", "keyboard", keysTab } end
	toolPanel = VB_UI.toolPanel({
		name = "VB_DrumPanel", title = "Drums", icon = "drums", host = self.gui, above = not phone and v2.top or nil, tabs = tabs, size = Vector2.new(phone and 400 or 440, 520),
		position = UDim2.new(1, phone and -DrumUi.COLUMN or -16, 0.5, 0), onTab = function(p)
			if p ~= "keys" then
				stopListening() -- inferred equivalent call
				return
			end

			toBuilder("keys") -- inferred equivalent call
		end, onClose = stopListening,
	})
	function self.closeWindows()
		toolPanel.close()
	end
	function self.openSettings()
		toolPanel.show("settings")
	end
	function self.setAuto(on)
		auto.on = on
		if on then
			local nextT = os.clock() + 0.05
			auto.step = 0
			auto.nextT = nextT
		end
		self.refresh()
	end

	local v8, v9, v10, v11, v12
	local button5, button6, button7, button8
	local function editButtons()
		if not v8 then return end
		local VB_DrumPadAddOff = ReplicatedStorage:GetAttribute("VB_DrumPadAddOff") == true
		local disabled = #recs >= VB_Drums.MAX_PADS or VB_DrumPadAddOff
		button5.setText(#recs .. "/" .. VB_Drums.MAX_PADS)
		local btn = button5.btn
		local btn2 = button8.btn
		btn.Visible = not VB_DrumPadAddOff
		btn2.Visible = not VB_DrumPadAddOff
		VB_UI.setButton(button5.btn, { disabled = disabled })
		VB_UI.setButton(button8.btn, { disabled = disabled })
		local visible = v10 ~= nil and v10.added ~= nil
		local btn3 = button6.btn
		local btn4 = button7.btn
		btn3.Visible = visible
		btn4.Visible = visible
		local frame = v8.frame
		local frame2 = v9.frame
		frame.Visible, frame2.Visible = cx.editing() and not v10, cx.editing() and v10 ~= nil
	end
	function self.selectPad(p)
		if v10 and v10.btn.Parent then
			local stroke = v10.stroke
			local stroke2 = v10.stroke
			stroke.Color, stroke2.Thickness = v10.baseStroke, v10.baseThick
		end
		v10 = p
		if p then
			local stroke = p.stroke
			local stroke2 = p.stroke
			stroke.Color, stroke2.Thickness = VB_UI.color("Info"), p.baseThick + 3
		end
		editButtons()
	end
	local function resize(p) -- 2 equivalent calls inferred from this helper
		if not v10 then return end
		v10.s = math.clamp(math.floor((v10.s + p) * 10 + 0.5) / 10, cx.PAD_MIN, cx.PAD_MAX)
		cx.applySize(v10)
	end
	local function pick(p)
		v12 = p
		v11 = v11
			or VB_UI.toolPanel({
				name = "VB_DrumPick",
				title = "Pick a sound",
				icon = "drums",
				host = self.gui,
				size = Vector2.new(400, 520),
				position = UDim2.new(1, -DrumUi.COLUMN, 0.5, 0),
				tabs = {
					{
						"all",
						"",
						nil,
						function(p2)
							local v13 = {}
							for i, pad in ipairs(VB_Drums.PADS) do
								v13[i] = { pad.id, self.pieceName(pad.id) }
							end
							VB_UI.choices(p2, v13, function(piece)
								v11.close()
								if v12 == "add" then
									local v14 = self.addPad({
										piece = piece,
										x = math.floor(cx.layout.w / 2),
										y = math.floor(cx.layout.h / 2),
									})
									if v14 then self.selectPad(v14) end
								elseif v12 and v12.btn.Parent then
									self.setPiece(v12, piece)
									self.selectPad(v12)
								end
							end)
						end,
					},
				},
			})
		v11.show("all")
	end
	if phone then
		v8 = VB_UI.playBar(self.pro, { vertical = true })
		v9 = VB_UI.playBar(self.pro, { vertical = true })
		local editBar = v8.frame
		local padBar = v9.frame
		editBar.Name = "EditBar"
		padBar.Name = "PadBar"
		v8.button({
			id = "Save",
			text = "Save",
			icon = "save",
			kind = "primary",
			on = function()
				self.selectPad(nil)
				cx.saveLayout()
				self.setEditing(false)
			end,
		})
		button5 = v8.button({
			id = "Add",
			text = "Add",
			icon = "plus",
			on = function() pick("add") end,
		})
		v8.button({
			id = "Reset",
			text = "Reset",
			icon = "refresh",
			on = function()
				self.selectPad(nil)
				cx.resetLayout()
				editButtons()
			end,
		})
		v8.button({
			id = "Cancel",
			text = "Cancel",
			icon = "close",
			on = function()
				self.selectPad(nil)
				self.buildAdded()
				self.placePads(true)
				self.setEditing(false)
			end,
		})
		v9.button({
			id = "Done",
			text = "Done",
			icon = "check",
			kind = "primary",
			on = function() self.selectPad(nil) end,
		})
		v9.button({
			id = "Bigger",
			text = "Bigger",
			icon = "plus",
			on = function()
				resize(0.1) -- inferred equivalent call
			end,
		})
		v9.button({
			id = "Smaller",
			text = "Smaller",
			icon = "minus",
			on = function()
				resize(-0.1) -- inferred equivalent call
			end,
		})
		button8 = v9.button({
			id = "Clone",
			text = "Copy",
			icon = "copy",
			on = function()
				if not v10 then return end
				local v13 = self.addPad({
					piece = v10.id,
					x = math.clamp(v10.x + 50, 0, cx.layout.w),
					y = math.clamp(v10.y + 20, 0, cx.layout.h),
					s = v10.s ~= 1 and v10.s or nil,
				})
				if v13 then self.selectPad(v13) end
			end,
		})
		button6 = v9.button({
			id = "Sound",
			text = "Sound",
			icon = "note",
			on = function()
				if v10 and v10.added then pick(v10) end
			end,
		})
		button7 = v9.button({
			id = "Delete",
			text = "Delete",
			icon = "trash",
			kind = "danger",
			on = function()
				if not (v10 and v10.added) then return end
				local v13 = v10
				self.selectPad(nil)
				self.dropPad(v13)
				editButtons()
			end,
		})
		local v13 = { v2, v8, v9 }
		for _, v14 in ipairs(v13) do
			local frame = v14.frame
			local frame2 = v14.frame
			frame.AnchorPoint, frame2.Position = Vector2.new(1, 0.5), UDim2.new(1, -4, 0.5, 0)
		end
		hintLine.Position = fromOffset(4, 2)
	end
	function self.setEditing(editing)
		cx.editing(editing)
		self.selectPad(nil)
		v2.frame.Visible = not editing
		if phone then
			hintLine.Text = editing and "Drag the pads. Tap one to change it." or "Middle of a pad = loud, edge = soft"
		end
		if editing then
			self.closeWindows()
		elseif v11 then
			v11.close()
		end
	end
	editButtons()

	function self.placeBar(p, p2, p3)
		if phone then
			local scale = math.min(1, (p3 - 4) / 313)
			for _, v13 in ipairs({ v2, v8, v9 }) do
				v13.scale.Scale = scale
			end
			return
		end
		v2.place(p + 6, p2, p3, hintLine)
	end
	if not phone then v2.onResize(cx.fit) end

	function self.refresh()
		local v13 = ds()
		if not phone then button.setText("Sound: " .. VB_Drums.KITS[v13.kit].name) end
		if v3 then v3.btn.Visible = VB_SheetsBus.openDrumKitEditor ~= nil end
		if choices then choices(v13.kit) end
		if choices2 then
			choices2(v13.pattern)
			stepper()
			VB_UI.setButton(button4, {
				text = auto.on and "Stop" or "Start",
				icon = auto.on and "stop" or "play",
			})
		end
		if segment then segment(v13.look) end
		if segment2 then segment2(v13.hatsRight) end
		button2.setOn(auto.on)
		button2.setIcon(auto.on and "stop" or "play")
		self.showVolume()
		self.showVel()
		self.refreshLabels()
		showKeys()
	end
end
return DrumUi