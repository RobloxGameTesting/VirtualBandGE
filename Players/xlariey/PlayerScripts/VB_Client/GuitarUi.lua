local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local VB_Shared = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Shared"))
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local Play = require(script.Parent.Play)
local Theme = require(script.Parent.Theme)
local UiKit = require(script.Parent.UiKit)
local VB_TourArt = require(game.ReplicatedFirst:WaitForChild("VB_TourArt"))
local VB_UI = require(game.ReplicatedStorage:WaitForChild("VB_UI"))
local HelpUi = require(script.Parent.HelpUi)
local PedalBoard = require(script.Parent.PedalBoard)
local Whammy = require(script.Parent.Whammy)
local AmpLink = require(script.Parent.AmpLink)
local Bend = require(script.Parent.Bend)
local Scales = require(script.Parent.Scales)
local ScaleUi = require(script.Parent.ScaleUi)
local ChordsUi = require(script.Parent.ChordsUi)
local VB_Layout = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Layout"))
local VB_AutoLayout = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_AutoLayout"))
local VB_Chords = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Chords"))
local VB_StrumCore = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_StrumCore"))
local VB_StrumGesture = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_StrumGesture"))
local Strum = require(script.Parent.Strum)
local StrumUi = require(script.Parent.StrumUi)
local StrumData = require(script.Parent.StrumData)
local VB_Easy = require(script.Parent.VB_Easy)
local VB_EasyChords = require(script.Parent.VB_EasyChords)
local SlideNeck = require(script.Parent.SlideNeck)
local FeelUi = require(script.Parent.FeelUi)

local rect = UiKit.rect
local isTap = UiKit.isTap
local TUNINGS = State.TUNINGS
local TONES = State.TONES
local held = State.held

local GuitarUi = {}

local PhinProfile = Play.PhinProfile
local PHIN_POSITIONS = Play.PHIN_POSITIONS or 16
local v = { 4, 5, 6 }

local v2 = {
	{ "~", "!", "@", "#", "$", "%", "^", "&", "*", "(", ")", "_", "+" },
	{ "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "{", "}", "|" },
	{ "`", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" },
	{ "q", "w", "e", "r", "t", "y", "u", "i", "o", "p", "[", "]", "\\" },
	{ "a", "s", "d", "f", "g", "h", "j", "k", "l", ";", "'", ":", "\"" },
	{ "z", "x", "c", "v", "b", "n", "m", ",", ".", "/", "<", ">", "?" },
	{ "R⇧`", "R⇧1", "R⇧2", "R⇧3", "R⇧4", "R⇧5", "R⇧6", "R⇧7", "R⇧8", "R⇧9", "R⇧0", "R⇧-", "R⇧=" },
}

local function phinKeyLabel(key, p) -- 2 equivalent calls inferred from this helper
	local v3 = v2[v[key]]
	if p <= 12 then return v3[p + 1] end
	return string.upper(v3[p - 12])
end

local v3 = { 3, 4, 5, 6, 1 }

local v4 = { h = 304, top = 48, neck = 200, bar = 256, barH = 48 }
local v5 = {}

local v6 = { 0.85, 1, 1.2 }

local v7 = {
	0.72,
	0.86,
	1,
}
function GuitarUi.build()
	local player = State.player

	local virtualBand = Instance.new("ScreenGui")
	virtualBand.Name = "VirtualBand"
	virtualBand.ResetOnSpawn = false
	virtualBand.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	virtualBand.Enabled = false
	virtualBand:SetAttribute("VB_OwnStyle", true)
	local variant, v8 = VB_UI.sheet.variant()
	local styleLink = Instance.new("StyleLink")
	styleLink.StyleSheet = variant
	styleLink.Parent = virtualBand
	Theme.bind(function(p) v8(p.accent) end)
	virtualBand.Parent = player:WaitForChild("PlayerGui")

	local systemCorner = Instance.new("Frame")
	systemCorner.Name = "SystemCorner"
	systemCorner.AnchorPoint = Vector2.new(1, 0)

	local function placeCorner() -- 1 equivalent call inferred from this helper
		local y = GuiService:GetGuiInset().Y
		systemCorner.Position = UDim2.new(1, -12, 0, math.max(4, (y - 46) / 2) - y)
	end
	systemCorner.Size = UDim2.fromOffset(104, 50)
	placeCorner() -- inferred equivalent call

	pcall(function() GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(placeCorner) end)
	systemCorner.BackgroundTransparency = 1
	systemCorner.ZIndex = 50
	systemCorner.Parent = virtualBand
	game:GetService("CollectionService"):AddTag(systemCorner, "VB_TopRightCorner")
	local button = UiKit.button({
		parent = systemCorner,
		name = "HideUI",
		icon = "eye",
		pos = UDim2.fromOffset(0, 0),
		size = UDim2.fromOffset(46, 46),
		radius = 23,
		z = 50,
	})
	local button2 = UiKit.button({
		parent = systemCorner,
		name = "Exit",
		icon = "x",
		role = "danger",
		pos = UDim2.fromOffset(56, 0),
		size = UDim2.fromOffset(46, 46),
		radius = 23,
		z = 50,
	})
	local btn = button.btn
	local btn2 = button2.btn

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 1)
	panel.Position = UDim2.new(0.5, 0, 1, -8)
	panel.Size = UDim2.fromOffset(1000, 304)
	panel.BackgroundTransparency = 1
	panel.Parent = virtualBand
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = panel

	local strip = Instance.new("Frame")
	strip.Name = "Strip"
	strip.Position, strip.Size = UDim2.new(0, 92, 0, 0), UDim2.new(1, -92, 0, 44)
	strip.BackgroundTransparency = 1
	strip.ZIndex = 15
	strip.Parent = panel

	local button3 = UiKit.button({
		parent = strip, name = "Tuning", icon = "tuning", caption = "TUNING", value = "STANDARD",
		pos = UDim2.new(0, 0, 0, 0), size = UDim2.new(0.29, -4, 1, 0),
		z = 16,
	})
	local button4 = UiKit.button({
		parent = strip, name = "Tone", icon = "tone", caption = "TONE", value = "CLEAN",
		pos = UDim2.new(0.29, 0, 0, 0), size = UDim2.new(0.25, -4, 1, 0),
		z = 16,
	})
	local button5 = UiKit.button({
		parent = strip, name = "Gear", icon = "gear", anchor = Vector2.new(1, 0),
		pos = UDim2.new(1, 0, 0, 0), size = UDim2.fromOffset(48, 44),
		z = 16,
	})
	local switch = UiKit.switch({
		parent = strip, text = "RING", anchor = Vector2.new(1, 0),
		pos = UDim2.new(1, -56, 0, 0), size = UDim2.fromOffset(128, 44),
		z = 16,
	})
	local button6 = UiKit.button({
		parent = strip, name = "Amp", caption = "AMP", value = "OFF",
		pos = UDim2.new(0.54, 0, 0, 0), size = UDim2.new(0.46, -192, 1, 0),
		z = 16,
	})
	AmpLink.bindChip(button6)

	local button7 = UiKit.button({
		parent = panel,
		name = "Pedals",
		text = "PEDALS",
		pos = UDim2.fromOffset(0, 52),
		size = UDim2.fromOffset(84, 58),
		z = 2,
	})
	local button8 = UiKit.button({
		parent = panel,
		name = "Caps",
		text = "CAPS",
		pos = UDim2.fromOffset(0, 122),
		size = UDim2.fromOffset(84, 58),
		z = 2,
	})

	local button9 = UiKit.button({
		parent = panel,
		name = "DNNeck",
		caption = "NECK",
		value = "BASS",
		pos = UDim2.fromOffset(0, 0),
		size = UDim2.fromOffset(84, 44),
		z = 2,
	})
	button9.btn.Visible = false
	local icon = VB_UI.icon(panel, "guitar", 36, "Accent", { Name = "InstrumentBadge", ZIndex = 5 })
	local uiScale2 = Instance.new("UIScale", icon)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromOffset(42, 22)

	local button10 = UiKit.button({
		parent = panel,
		name = "More",
		icon = "tuning",
		pos = UDim2.fromOffset(0, 0),
		size = UDim2.fromOffset(84, 44),
		z = 16,
	})
	button10.btn.Visible = false
	local activated = false
	button9.btn.Activated:Connect(function()
		if activated then return end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not (humanoid and backpack) then return end
		local v9 = State.instrument == "bass" and "guitar" or "bass"
		activated = true
		local v10 = true

		if v9 == "bass" then
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local VB_ShopRemotes = ReplicatedStorage:FindFirstChild("VB_ShopRemotes")
			local VB_DNNeck = VB_ShopRemotes and VB_ShopRemotes:FindFirstChild("VB_DNNeck")
			local success, result = pcall(function()
				return VB_DNNeck and VB_DNNeck:InvokeServer("bass")
			end)
			v10 = success and result == true
		end
		if v10 then
			for _, tool in ipairs(backpack:GetChildren()) do
				if
					tool:IsA("Tool")
					and tool:GetAttribute("VB_Instrument") == v9
					and not tool:GetAttribute("VB_Acoustic")
				then
					humanoid:EquipTool(tool)
					break
				end
			end
		end

		activated = false
	end)

	local button11 = UiKit.button({
		parent = panel,
		name = "Aura",
		caption = "AURA",
		value = "ON",
		pos = UDim2.fromOffset(0, -52),
		size = UDim2.fromOffset(84, 44),
		z = 2,
	})
	button11.btn.Visible = false
	button11.btn.Activated:Connect(function()
		local VB_LimitedSale = game:GetService("ReplicatedStorage"):FindFirstChild("VB_LimitedSale")
		if not VB_LimitedSale then return end
		local VB_AuraOff = player:GetAttribute("VB_AuraOff") == true
		pcall(function() VB_LimitedSale:InvokeServer("aura", VB_AuraOff) end)
	end)
	local function paintAura()
		local VB_SkinCatalog = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_SkinCatalog"))
		local v9 = VB_SkinCatalog.get(State.rawSkinId)
		button11.btn.Visible = v9 ~= nil and v9.Aura ~= nil
		button11.setValue(player:GetAttribute("VB_AuraOff") == true and "OFF" or "ON")
	end
	player:GetAttributeChangedSignal("VB_AuraOff"):Connect(paintAura)

	local badge = Instance.new("Frame")
	badge.Name = "Badge"
	badge.AnchorPoint = Vector2.new(1, 0)
	badge.Position, badge.Size = UDim2.new(1, 4, 0, -6), UDim2.fromOffset(24, 24)
	badge.BorderSizePixel = 0
	badge.ZIndex = 8
	badge.Visible = false
	badge.Parent = button7.btn
	local uiCorner = Instance.new("UICorner", badge)
	uiCorner.CornerRadius = UDim.new(1, 0)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 2
	uiStroke.Parent = badge
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.FontFace = VB_UI.font("body", "Bold")
	textLabel.TextScaled = true
	textLabel.ZIndex = 9
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = 16
	uiTextSizeConstraint.MinTextSize = 8
	uiTextSizeConstraint.Parent = textLabel
	textLabel.Parent = badge

	local bottomBar = Instance.new("Frame")
	bottomBar.Name = "BottomBar"
	bottomBar.Position, bottomBar.Size = UDim2.new(0, 92, 0, 256), UDim2.new(1, -92, 0, 48)
	bottomBar.BackgroundTransparency = 1
	bottomBar.Parent = panel

	local button12 = UiKit.button({
		parent = bottomBar,
		name = "Alt",
		text = "ALT",
		hint = "harmonic",
		pos = UDim2.new(0, 0, 0, 0),
		size = UDim2.new(0.17, -4, 1, -3),
		z = 2,
	})
	local button13 = UiKit.button({
		parent = bottomBar,
		name = "Ctrl",
		text = "CTRL",
		hint = "vibrato",
		pos = UDim2.new(0.17, 0, 0, 0),
		size = UDim2.new(0.17, -4, 1, -3),
		z = 2,
	})
	local button14 = UiKit.button({
		parent = bottomBar,
		name = "Space",
		text = "SPACE (MUTE)",
		hint = "hold to palm-mute",
		pos = UDim2.new(0.34, 0, 0, 0),
		size = UDim2.new(0.42, -4, 1, -3),
		z = 2,
	})

	local v9 = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }
	local refreshUI, applyScale
	local v10
	local v11 = {}
	local function words(value) -- 2 equivalent calls inferred from this helper
		if value:match("^[A-G]+$") then return value end
		return (value:gsub("%a+", function(value2) return value2:sub(1, 1) .. value2:sub(2):lower() end))
	end
	local toolPanel

	local function toneShown(key): boolean -- 2 equivalent calls inferred from this helper
		if State.banjo then return key == VB_Shared.BANJO_TONE end
		if State.phin then return State.PHIN_TONE_FIRST <= key and key <= State.PHIN_TONE_LAST end
		if State.instrument == "bass" then return key <= State.BASS_TONE_COUNT end
		if State.acoustic then return State.ACOUSTIC_TONES[key] == true end
		return key <= State.GUITAR_TONE_COUNT or State.EXTRA_GUITAR_TONES[key] == true
	end
	local function toneTab(p)
		local v12 = {}
		for i, tone in ipairs(TONES) do
			v12[i] = { i, words(tone) } -- inferred equivalent call
		end
		local choices, v13 = VB_UI.choices(p, v12, function(key)
			if State.banjo then return end
			if State.phin then
				if not toneShown(key) then -- inferred equivalent call
					return
				end
				State.phinToneIdx = key
			elseif State.acoustic then
				if not State.ACOUSTIC_TONES[key] then return end
				State.acousticToneIdx = key
			else
				if not State.isGuitarTone(key) then return end
				State.toneIdx = key
			end
			refreshUI()
			State.changed()
		end)
		v11[#v11 + 1] = function()
			for k, v14 in pairs(v13) do
				v14.Visible = toneShown(k) -- inferred equivalent call
			end
			choices(State.toneFor())
		end
	end

	local function rowsNow()
		if State.phin then return {} end
		if State.instrument == "bass" then
			return ({
				{ 6, 5, 4, 3 },
				{ 6, 5, 4, 3, 2 },
				{ 6, 5, 4, 3, 2, 1 },
			})[(State.bassStrings or 4) - 3]
		end
		return State.guitarStrings == 7 and { 7, 6, 5, 4, 3, 2, 1 } or { 6, 5, 4, 3, 2, 1 }
	end
	local function tuningTab(p)
		local box = VB_UI.box(p, { LayoutOrder = 1 })
		local box2 = VB_UI.box(p, { LayoutOrder = 2 })
		VB_UI.list(box, 8)
		VB_UI.list(box2, 8)
		local v12 = {}
		local v13 = {}
		for i, tuning in ipairs(TUNINGS) do
			v12[i] = { i, words(tuning.name), tuning.desc } -- inferred equivalent call
		end
		local choices = VB_UI.choices(box, v12, function(tuningIdx)
			State.tuningIdx = tuningIdx
			State.stringTune = { 0, 0, 0, 0, 0, 0, 0 }
			refreshUI()
			State.changed()
		end)
		for i, v14 in ipairs(PhinProfile and PhinProfile.Tunings or {}) do
			v13[i] = {
				i,
				v14.Name,
				PhinProfile.noteName(PhinProfile.openMidi(3, v14.Id)) .. " " .. PhinProfile.noteName(PhinProfile.openMidi(2, v14.Id)) .. " " .. PhinProfile.noteName(PhinProfile.openMidi(1, v14.Id)),
			}
		end
		local choices2 = VB_UI.choices(box2, v13, function(phinTuningIdx)
			State.phinTuningIdx = phinTuningIdx
			refreshUI()
			State.changed()
		end)
		local text = VB_UI.text(p, "Open G: g D G B D. The short fifth string is the drone.", "body", {
			LayoutOrder = 2,
		})

		local box3 = VB_UI.box(p, { LayoutOrder = 3 })
		VB_UI.list(box3, 8)
		VB_UI.text(box3, "Tune each string", "heading", { LayoutOrder = 1 })
		local valuesByKey = {}
		for i = 1, 7 do
			local stepper, frame = VB_UI.stepper(box3, {
				label = "String",
				order = 20 - i,
				fmt = "%+d",
				min = -24,
				max = 24,
				get = function() return State.stringTune[i] end,
				set = function(value)
					local v14 = value - State.stringTune[i]
					if v14 ~= 0 and Play.tuneString(i, v14 > 0 and 1 or -1) then refreshUI() end
				end,
			})
			valuesByKey[i] = { show = stepper, frame = frame, label = frame:FindFirstChild("Label", true) }
		end
		VB_UI.button(box3, {
			text = "Reset the strings",
			icon = "refresh",
			size = UDim2.new(1, 0, 0, 44),
			props = { LayoutOrder = 40 },
			on = function()
				Play.resetStringTune()
				refreshUI()
			end,
		})
		v11[#v11 + 1] = function()
			local v14 = State.phin == true and PhinProfile ~= nil
			local visible = v14 and not State.banjo
			local banjo = State.banjo
			box.Visible = not v14
			box3.Visible = not v14
			box2.Visible = visible
			text.Visible = banjo
			choices(State.tuningIdx)
			choices2(State.phinTuningIdx)
			for _, v15 in pairs(valuesByKey) do
				v15.frame.Visible = false
			end
			for i, v15 in ipairs(rowsNow()) do
				valuesByKey[v15].frame.Visible = true
				valuesByKey[v15].label.Text = "String " .. #rowsNow() + 1 - i .. ": " .. v9[Play.openMidi(v15) % 12 + 1]
				valuesByKey[v15].show()
			end
		end
	end

	local box = VB_UI.box(nil, { Name = "SettingsList" })
	VB_UI.list(box, 8)
	local function heading(layoutOrder, p) -- 3 equivalent calls inferred from this helper
		VB_UI.text(box, p, "heading", { LayoutOrder = layoutOrder })
	end

	heading(1, "Play with") -- inferred equivalent call
	heading(60, "Sound") -- inferred equivalent call
	v11[#v11 + 1] = VB_UI.slider(box, {
		label = "My volume",
		order = 61,
		min = 10,
		max = 150,
		step = 5,
		fmt = "%d %%",
		get = function() return State.volume * 100 end,
		set = function(value) State.volume = value / 100 end,
		commit = function()
			refreshUI()
			State.changed()
		end,
	})
	v11[#v11 + 1] = VB_UI.stepper(box, {
		label = "Capo",
		note = "Raises every string",
		order = 62,
		min = 0,
		max = 10,
		fmt = "%d",
		get = function() return State.capo end,
		set = function(capo)
			State.capo = capo
			refreshUI()
		end,
	})

	AmpLink.bindSetting((VB_UI.toggle(box, {
		label = "Plug in by itself",
		note = "When you walk up to a free amp",
		order = 63,
		get = function() return State.autoPlug end,
		set = AmpLink.setAutoPlug,
	})))

	local VB_JamSync = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_JamSync"))
	local v12, v13 = VB_UI.toggle(box, {
		label = "Band sync",
		note = "Follow the drummer's beat",
		order = 64,
		get = function() return VB_JamSync.sync end,
		set = function(value) VB_JamSync.setSync(value) end,
	})
	local note = v13:FindFirstChild("Note", true)
	local function showSync() -- 2 equivalent calls inferred from this helper
		local v14 = VB_JamSync.sync and VB_JamSync.leader()
		note.Text = not VB_JamSync.sync and "Follow the drummer's beat"
			or v14 and "Following " .. v14.DisplayName
			or "No drummer near you"
		v12()
	end
	VB_JamSync.onChanged(showSync)
	showSync() -- inferred equivalent call

	task.spawn(function()
		while virtualBand.Parent do
			task.wait(1)
			if virtualBand.Enabled and VB_JamSync.sync then
				showSync() -- inferred equivalent call
			end
		end
	end)
	heading(70, "Size on the screen") -- inferred equivalent call

	local segment = VB_UI.segment(box, {
		{ 1, "Small" },
		{ 2, "Medium" },
		{ 3, "Large" },
	}, function(uiSize)
		State.uiSize = uiSize
		applyScale()
		refreshUI()
		State.changed()
	end, { LayoutOrder = 71 })
	v11[#v11 + 1] = function() segment(State.uiSize) end

	toolPanel = VB_UI.toolPanel({
		name = "VB_GuitarPanel", title = "Guitar", icon = "guitar", host = virtualBand, sheet = variant, size = Vector2.new(440, 560),
		above = function() return (v4.h + (v10 and v10.extra() or 0)) * uiScale.Scale + 8 end,
		tabs = {
			{ "tone", "Tone", "amp", toneTab }, { "tuning", "Tuning", "sliders", tuningTab },
			{
				"settings",
				"Settings",
				"settings",
				function(parent) box.Parent = parent end,
			},
			{
				"help",
				"Help",
				"help",
				function(p) HelpUi.tab(p, function() toolPanel.close() end) end,
			},
		}, onTab = function() refreshUI() end,
	})

	local function fretX(p) -- 2 equivalent calls inferred from this helper
		if p == 0 then return 0.06 end
		return 0.06 + 0.94 * (1 - 2 ^ (-p / 12)) / 0.5
	end

	local function phinFretX(p)
		if p == 0 then return 0.06 end
		local fretOffset = PhinProfile.FretOffsets[p + 1]
		local v14 = (1 - 2 ^ (-fretOffset / 24)) / 0.5
		return 0.06 + 0.94 * (0.5 * v14 + 0.5 * (p / (PHIN_POSITIONS - 1)))
	end

	local function buildBoard(list, list2, isBass, isPhin, p)
		local count = #list
		local count2 = isPhin and PHIN_POSITIONS - 1 or VB_Shared.FRETS
		local v14 = isPhin and phinFretX or fretX
		local board = {
			cells = {},
			stringUI = {},
			labels = {},
			noteLabels = {},
			frets = {},
			dots = {},
			isBass = isBass,
			isPhin = isPhin,
		}

		local frame = Instance.new("Frame")
		frame.Name = isPhin and "PhinNeck" or isBass and "BassNeck" or p and "BanjoNeck" or "GuitarNeck"
		frame.Position, frame.Size = UDim2.new(0, 92, 0, 48), UDim2.new(1, -92, 0, 200)
		frame.BackgroundColor3 = Color3.new(1, 1, 1)
		frame.BorderSizePixel = 0
		frame.Parent = panel
		local uiCorner = Instance.new("UICorner", frame)
		uiCorner.CornerRadius = UDim.new(0, 10)
		board.board = frame
		board.wood = Instance.new("UIGradient")
		board.wood.Rotation = 90
		board.wood.Parent = frame

		board.openZone = rect(frame, "OpenZone", Color3.new(), UDim2.new(0.06, 0, 1, 0), UDim2.new(), nil, 1)
		board.nut = rect(
			frame,
			"Nut",
			Color3.new(),
			UDim2.new(0, 6, 1, 0),
			UDim2.new(0.06, 0, 0, 0),
			Vector2.new(0.5, 0),
			2
		)
		for i = 1, count2 do
			board.frets[i] = rect(
				frame,
				"Fret" .. i,
				Color3.new(),
				UDim2.new(0, 3, 1, 0),
				UDim2.new(v14(i), 0, 0, 0),
				Vector2.new(i == count2 and 1 or 0.5, 0),
				2
			)
		end

		local function dot(xScale, yScale)
			local v15 = rect(
				frame,
				"Dot",
				Color3.new(),
				UDim2.fromOffset(18, 18),
				UDim2.new(xScale, 0, yScale, 0),
				Vector2.new(0.5, 0.5),
				1
			)
			v15.BackgroundTransparency = 0.25
			local uiCorner = Instance.new("UICorner", v15)
			uiCorner.CornerRadius = UDim.new(0.5, 0)
			board.dots[#board.dots + 1] = v15
		end
		if isPhin then
			for _, v15 in ipairs({ 4, 12 }) do
				dot((v14(v15 - 1) + v14(v15)) / 2, 0.5)
			end
			dot((v14(7) + v14(8)) / 2, 1 / 3)
			dot((v14(7) + v14(8)) / 2, 2 / 3)
		else
			for _, v15 in ipairs({ 3, 5, 7, 9 }) do
				dot((fretX(v15 - 1) + fretX(v15)) / 2, 0.5) -- inferred equivalent call
			end

			dot((0.9441046913022624 + 1) / 2, 1 / 3)
			dot((0.9441046913022624 + 1) / 2, 2 / 3)
		end

		if VB_AutoLayout.screen(virtualBand).touch then
			for i, item in ipairs(list2) do
				list2[i] = math.max(item, 3)
			end
		end
		for i, item in ipairs(list) do
			local frame2 = rect(
				frame,
				"String" .. item,
				Color3.new(),
				UDim2.new(1, 0, 0, list2[i]),
				UDim2.new(0, 0, (i - 0.5) / count, 0),
				Vector2.new(0, 0.5),
				3
			)
			board.stringUI[item] = { frame = frame2, thick = list2[i], color = Color3.new(), index = i }
		end

		for i, item in ipairs(list) do
			board.cells[item] = {}
			for j = 0, count2 do
				local v15 = if j == 0 then 0 else v14(j - 1)
				local v16 = v14(j)
				local textButton = Instance.new("TextButton")
				textButton.Name = "Key" .. item .. "_" .. j
				textButton.Text = ""
				textButton.BackgroundTransparency = 1
				textButton.AutoButtonColor = false
				textButton.Position = UDim2.new(v15, 0, (i - 1) / count, 0)
				textButton.Size = UDim2.new(v16 - v15, 0, 1 / count, 0)
				textButton.ZIndex = 5
				textButton.Parent = frame

				local textLabel2 = Instance.new("TextLabel")
				textLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
				if isPhin then
					textLabel2.Position, textLabel2.Size = UDim2.fromScale(0.5, 0.28), UDim2.fromScale(0.9, 0.34)
				else
					textLabel2.Position, textLabel2.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.9, 0.62)
				end
				textLabel2.BackgroundTransparency = 1
				textLabel2.FontFace = VB_UI.font("body", "ExtraBold")
				textLabel2.TextScaled = true
				textLabel2.Text = isPhin and phinKeyLabel(item, j) -- inferred equivalent call
					or VB_AutoLayout.screen(virtualBand).touch and tostring(j)
					or v2[p and p[item] or item][j + 1]
				textLabel2.TextStrokeTransparency = 0.3
				textLabel2.ZIndex = 6
				local uiTextSizeConstraint2 = Instance.new("UITextSizeConstraint")
				uiTextSizeConstraint2.MaxTextSize = 26
				uiTextSizeConstraint2.MinTextSize = 8
				uiTextSizeConstraint2.Parent = textLabel2
				textLabel2.Parent = textButton
				local v17 = j

				local function key() -- 1 equivalent call inferred from this helper
					return (isPhin and "p" or p and "j" or "") .. item .. ":" .. v17 + State.fretShift
				end
				board.labels[#board.labels + 1] = { lbl = textLabel2, key = key, col = j, text = textLabel2.Text }
				if isPhin then
					local textLabel3 = Instance.new("TextLabel")
					textLabel3.AnchorPoint = Vector2.new(0.5, 0.5)
					textLabel3.Position, textLabel3.Size = UDim2.fromScale(0.5, 0.72), UDim2.fromScale(0.86, 0.34)
					textLabel3.BackgroundTransparency = 1
					textLabel3.FontFace = VB_UI.font("body", "Bold")
					textLabel3.TextScaled = true
					textLabel3.TextTransparency = 0.2
					textLabel3.Text = ""
					textLabel3.ZIndex = 6
					local uiTextSizeConstraint3 = Instance.new("UITextSizeConstraint")
					uiTextSizeConstraint3.MaxTextSize = 14
					uiTextSizeConstraint3.MinTextSize = 9
					uiTextSizeConstraint3.Parent = textLabel3
					textLabel3.Parent = textButton
					board.noteLabels[#board.noteLabels + 1] = { lbl = textLabel3, row = item, pos = j }
				end
				local frame2 = Instance.new("Frame")
				frame2.AnchorPoint = Vector2.new(0.5, 0.5)
				frame2.Position, frame2.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.85, 0.85)
				frame2.BackgroundTransparency = 1
				frame2.BorderSizePixel = 0
				frame2.Parent = textButton
				local uiCorner_2 = Instance.new("UICorner", frame2)
				uiCorner_2.CornerRadius = UDim.new(0.5, 0)

				if not isPhin then
					frame2.ZIndex = 5
					textLabel2.TextStrokeTransparency = 0.1
					textLabel2.Size = UDim2.fromScale(0.75, 0.59)
					uiTextSizeConstraint2.MaxTextSize = 19
				end
				board.cells[item][j] = { btn = textButton, glow = frame2 }
				local v18 = j
				textButton.InputBegan:Connect(function(input)
					local userInputType = input.UserInputType
					if isTap(userInputType) then
						if Bend.blocks() then return end
						local v19 = v18 + State.fretShift
						local v20 = "t" .. item .. ":" .. v19
						Play.strike(item, v19, v20)
						Bend.keyTouch(input, item, v19)
						local userInputStateChangedConnection
						userInputStateChangedConnection = input:GetPropertyChangedSignal("UserInputState")
							:Connect(function()
								if
									input.UserInputState == Enum.UserInputState.End
									or input.UserInputState == Enum.UserInputState.Cancel
								then
									userInputStateChangedConnection:Disconnect()
									Play.release(v20)
								end
							end)
					elseif userInputType == Enum.UserInputType.MouseButton2 then
						local v19 = key() -- inferred equivalent call
						State.mutedKeys[v19] = not State.mutedKeys[v19] or nil
						textLabel2.TextColor3 = State.mutedKeys[v19] and Theme.skin().keyMuted or Theme.skin().keyText
					end
				end)
			end
		end
		return board
	end

	local function paintLabels(p)
		local skin = Theme.skin()
		for _, label in ipairs(p.labels) do
			label.lbl.TextColor3 = State.mutedKeys[label.key()] and skin.keyMuted or skin.keyText
		end
	end
	local function paintNeck(data, data2)
		data.wood.Color = ColorSequence.new(data2.woodTop, data2.woodBottom)
		data.openZone.BackgroundColor3 = data2.openZone
		data.nut.BackgroundColor3 = data2.nut
		for _, fret in ipairs(data.frets) do
			fret.BackgroundColor3 = data2.fret
		end
		local v14 = not data.isPhin
			and require(game.ReplicatedStorage.VB_NeckArtwork).paint(data.board, data2.neckModel, data2.inlay)
		for _, dot in ipairs(data.dots) do
			dot.BackgroundColor3 = data2.inlay
			dot.Visible = not v14
		end
		for _, v15 in pairs(data.stringUI) do
			v15.color = data.isBass and data2.stringBass or v15.index <= 3 and data2.stringPlain or data2.stringWound
			v15.frame.BackgroundColor3 = v15.color
		end
		for _, label in ipairs(data.labels) do
			label.lbl.TextColor3 = State.mutedKeys[label.key()] and data2.keyMuted or data2.keyText
			local _, _, value = data2.keyText:ToHSV()
			label.lbl.TextStrokeColor3 = value > 0.55 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		end
		for _, noteLabel in ipairs(data.noteLabels) do
			noteLabel.lbl.TextColor3 = data2.keyText
		end
		for _, cell in pairs(data.cells) do
			for _, v15 in pairs(cell) do
				v15.glow.BackgroundColor3 = data2.keyGlow
			end
		end
	end

	local board = buildBoard({ 1, 2, 3, 4, 5, 6 }, { 2, 2, 3, 4, 5, 6 }, false)
	local board2 = buildBoard({ 1, 2, 3, 4, 5, 6, 7 }, { 2, 2, 3, 4, 5, 6, 7 }, false)
	board2.board.Name = "Guitar7Neck"
	board2.board.Visible = false
	local board3 = buildBoard({ 3, 4, 5, 6 }, { 3, 4.5, 6, 7.5 }, true)
	board3.board.Visible = false

	local board4 = buildBoard({ 2, 3, 4, 5, 6 }, { 3, 4.5, 6, 7.5, 9 }, true)
	board4.board.Visible = false
	local board5 = buildBoard({ 1, 2, 3, 4, 5, 6 }, { 2.5, 3, 4.5, 6, 7.5, 9 }, true)
	board5.board.Visible = false
	local v14 = { board3, board4, board5 }
	local function bassNeckFor(bassStrings) -- 1 equivalent call inferred from this helper
		return bassStrings == 6 and board5 or bassStrings == 5 and board4 or board3
	end

	local v15 = PhinProfile and buildBoard({ 1, 2, 3 }, { 2, 3, 4 }, false, true) or nil
	if v15 then v15.board.Visible = false end
	local board6 = buildBoard({ 1, 2, 3, 4, 5 }, { 2, 2, 3, 4, 2 }, false, nil, v3)
	board6.board.Visible = false
	Scales.attach(board6.cells, { instrument = "banjo" })
	ChordsUi.attach(board6.cells, { instrument = "banjo" })

	local function updatePhinNotes()
		if not v15 then return end
		for _, noteLabel in ipairs(v15.noteLabels) do
			local phinNoteFor = Play.phinNoteFor(noteLabel.row, noteLabel.pos)
			noteLabel.lbl.Text = phinNoteFor and PhinProfile.noteName(phinNoteFor) or ""
		end
	end
	if v15 then
		Scales.attach(v15.cells, { instrument = "phin" })
		ChordsUi.attach(v15.cells, { instrument = "phin" })
	end
	Scales.attach(board.cells, { instrument = "guitar" })
	Scales.attach(board2.cells, { instrument = "guitar" })
	for _, v16 in ipairs(v14) do
		Scales.attach(v16.cells, { instrument = "bass" })
	end

	ChordsUi.attach(board.cells, { instrument = "guitar" })
	ChordsUi.attach(board2.cells, { instrument = "guitar" })
	for _, v16 in ipairs(v14) do
		ChordsUi.attach(v16.cells, { instrument = "bass" })
	end
	local v16 = board.cells
	local v17 = board.stringUI
	Whammy.build(panel, 48, 200)
	Bend.build(panel)
	for _, v18 in ipairs({ board, board2, board3, board4, board5, board6, v15 }) do
		Bend.addNeck(v18.board, v18.stringUI, v18.cells)
	end

	Theme.bind(function(data)
		paintNeck(board, data)
		paintNeck(board2, data)
		for _, v18 in ipairs(v14) do
			paintNeck(v18, data)
		end
		if v15 then paintNeck(v15, data) end
		paintNeck(board6, data)
		badge.BackgroundColor3 = data.badge
		uiStroke.Color = data.outline
		textLabel.TextColor3 = data.accentText
	end)

	v10 = SlideNeck.build({
		panel = panel, side = 92, necks = { board, board2, board3, board4, board5, board6 }, fretX = fretX, paintLabels = paintLabels,
		moved = function() refreshUI() end,
	})
	State.hooks.slideOn = SlideNeck.on
	State.hooks.slideJump = v10.toggle
	function State.hooks.slideTo(p)
		if v10.on then v10.move(p) end
	end

	local function stopFlash(p) -- 2 equivalent calls inferred from this helper
		if p.flashTween then
			p.flashTween:Cancel()
			p.flashTween = nil
		end
	end
	function State.hooks.flash(key, p)
		local v18 = v16[key] and v16[key][p - State.fretShift]
		if v18 and not v18.guided then
			stopFlash(v18) -- inferred equivalent call

			if not VB_TourArt.reduced() then
				uiScale2.Scale = 1.12
				VB_TourArt.go(uiScale2, 0.2, { Scale = 1 })
			end
			v18.glow.BackgroundTransparency = 0.25
			local tween = TweenService:Create(v18.glow, TweenInfo.new(0.4), { BackgroundTransparency = 1 })
			v18.flashTween = tween
			tween.Completed:Once(function()
				if v18.flashTween == tween then v18.flashTween = nil end
			end)
			tween:Play()
		end
		local v19 = v17[key]
		if v19 then
			v19.frame.Size = UDim2.new(1, 0, 0, v19.thick * 2.5)
			v19.frame.BackgroundColor3 = Color3.new(1, 1, 1)
			TweenService:Create(v19.frame, TweenInfo.new(0.35), {
				Size = UDim2.new(1, 0, 0, v19.thick),
				BackgroundColor3 = v19.color,
			})
				:Play()
		end
	end

	local color = Color3.fromRGB(80, 255, 160)
	local udim = UDim2.fromScale(0.85, 0.85)
	function State.hooks.guide(key, key2, enabled)
		local v18 = v16[key] and v16[key][key2]
		if not v18 then return end
		stopFlash(v18) -- inferred equivalent call

		if v18.guideTween then
			v18.guideTween:Cancel()
			v18.guideTween = nil
		end
		if v18.popTween then
			v18.popTween:Cancel()
			v18.popTween = nil
		end
		local targetRing = v18.glow:FindFirstChild("TargetRing")
		if enabled and not targetRing then
			targetRing = Instance.new("UIStroke")
			targetRing.Name = "TargetRing"
			targetRing.Thickness = 2
			targetRing.Color = Color3.fromRGB(184, 255, 211)
			targetRing.Parent = v18.glow
		end
		if targetRing then targetRing.Enabled = enabled end
		if enabled then
			v18.guided = true
			v18.guideOrig = v18.guideOrig or v18.glow.BackgroundColor3
			v18.glow.BackgroundColor3 = color
			v18.glow.BackgroundTransparency = 0.15
			v18.glow.Size = UDim2.fromScale(1.2, 1.2)
			v18.popTween = TweenService:Create(
				v18.glow,
				TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Size = udim }
			)
			v18.popTween:Play()
			v18.guideTween = TweenService:Create(
				v18.glow,
				TweenInfo.new(0.46, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ BackgroundTransparency = 0.32 }
			)
			v18.guideTween:Play()
		else
			v18.guided = nil
			v18.glow.Size = udim
			v18.glow.BackgroundTransparency = 1
			if v18.guideOrig then
				v18.glow.BackgroundColor3 = v18.guideOrig
				v18.guideOrig = nil
			end
		end
	end

	local frame = VB_UI.new("Frame", panel, { Name = "TabOnNeck", ZIndex = 12, Visible = false })
	local v18
	local v19 = { [0] = 0.1, 0.1, 0.45, 0.7 }
	local function drawTab()
		frame:ClearAllChildren()
		frame.Visible = v18 ~= nil
		if not v18 then return end
		frame.Position, frame.Size = board.board.Position, board.board.Size
		local v20 = frame.AbsoluteSize / uiScale.Scale
		local v21
		local set = {}
		for i, list in ipairs(v18) do
			local v22 = i - 1
			local v23
			for _, item in ipairs(list) do
				local v24 = item.fret - State.fretShift + (if v10.on and item.caps == "on" then 12 else 0)
				local v25 = v16[item.lane] and v16[item.lane][v24]
				if v25 then
					local position = v25.btn.Position
					local size = v25.btn.Size
					local vector2 = Vector2.new(
						(position.X.Scale + size.X.Scale / 2) * v20.X,
						(position.Y.Scale + size.Y.Scale / 2) * v20.Y
					)
					local v26 = size.Y.Scale * v20.Y * 0.8
					v23 = v23 or vector2
					if not (list.lit or set[v25]) then
						local v27 = rect(
							frame,
							"Next" .. v22,
							v22 == 0 and color or Color3.fromRGB(255, 176, 60),
							UDim2.fromOffset(math.min(size.X.Scale * v20.X * 0.8, v26 * 1.7), v26),
							UDim2.fromOffset(vector2.X, vector2.Y),
							Vector2.one / 2,
							14
						)
						v27.BackgroundTransparency = v19[v22]
						VB_UI.corner(v27, "full")
						local text = VB_UI.text(v27, item.other, "strong", {
							Size = UDim2.fromScale(1, 1),
							TextXAlignment = Enum.TextXAlignment.Center,
							ZIndex = 15,
						})
						local v28 = v26 * 0.62
						local textSize = math.max(13, v28)
						local color2 = v22 <= 1 and Color3.fromRGB(24, 18, 10) or Color3.new(1, 1, 1)
						text.TextSize = textSize
						text.TextColor3 = color2
						if v22 > 1 then text.TextStrokeTransparency = 0.3 end
					end
					set[v25] = true
				end
			end
			if v23 and list.times > 1 then
				local text = VB_UI.text(frame, "x" .. list.times, "strong", {
					Position = UDim2.fromOffset(v23.X + 16, v23.Y - 18),
					Size = UDim2.fromOffset(28, 14),
					ZIndex = 16,
				})
				local color2 = Color3.new(1, 1, 1)
				text.TextSize = 14
				text.TextColor3 = color2
				text.TextStrokeTransparency = 0
			end
			if v23 and v21 and (v23 - v21).Magnitude > 4 then
				local v24 = v23 - v21
				local v25 = rect(
					frame,
					"Path" .. v22,
					Color3.fromRGB(255, 176, 60),
					UDim2.fromOffset(v24.Magnitude, 3),
					UDim2.fromOffset((v23.X + v21.X) / 2, (v23.Y + v21.Y) / 2),
					Vector2.one / 2,
					13
				)
				v25.Rotation = math.deg(math.atan2(v24.Y, v24.X))
				v25.BackgroundTransparency = v19[v22] + 0.15
			end
			v21 = v23 or v21
		end
	end
	function State.hooks.tabNext(state)
		v18 = state
		drawTab()
	end

	function State.hooks.keyLabel(key, p)
		if State.banjo then return v3[key] and v2[v3[key]][p + 1] end
		if State.phin then
			return v[key] and p >= 0 and p < PHIN_POSITIONS and phinKeyLabel(key, p) or nil -- inferred equivalent call
		end
		local v20 = v2[key]
		return v20 and v20[p + 1] or nil
	end

	local v20 = PedalBoard.build(panel)
	local pop = v20.pop
	local ui = v20.ui

	local v21 = ScaleUi.build({ gui = virtualBand, panel = panel, uiScale = uiScale, settingsList = box, side = 92 })

	local v22 = ChordsUi.build({
		gui = virtualBand,
		panel = panel,
		uiScale = uiScale,
		settingsList = box,
		side = 92,
		scaleBtn = v21.btn,
	})

	local v23 = {}
	local v24
	local function closeWindows(p)
		if p ~= toolPanel then toolPanel.close() end
		for _, v25 in ipairs({ pop, v21.win, v22.win }) do
			if v25 ~= p then v25.Visible = false end
		end
		if v24 and v24.win ~= p then v24.win.Visible = false end
		for _, v25 in pairs(v23) do
			if v25.ui.win ~= p then v25.ui.win.Visible = false end
		end
	end
	v24 = FeelUi.build({ gui = virtualBand, settingsList = box, bottomBar = bottomBar, closeWindows = closeWindows })
	local function toggleWindow(p) -- 3 equivalent calls inferred from this helper
		local visible = not p.Visible
		closeWindows(p)
		p.Visible = visible
	end
	v24.win:GetPropertyChangedSignal("Visible"):Connect(function()
		local v25 = (v4.h + v10.extra()) * uiScale.Scale + 16
		local v26 = virtualBand.AbsoluteSize.Y - v25 - 8
		local v27 = v26 >= 300
		v24.win.AnchorPoint = v27 and Vector2.one or Vector2.one / 2
		v24.win.Position = v27 and UDim2.new(1, -16, 1, -v25) or UDim2.fromScale(0.5, 0.5)
		v24.win.Size = v27 and UDim2.new(0, 520, 0, v26) or UDim2.fromScale(0.86, 0.94)
	end)
	local function toggleTab(p) -- 4 equivalent calls inferred from this helper
		closeWindows(toolPanel)
		toolPanel.toggle(p)
	end

	local function openMidiOf(p, key) -- 1 equivalent call inferred from this helper
		local v25 = TUNINGS[State.tuningIdx].off[key] + State.stringTune[key]
		if p == "bass" then return Play.openMidi(key) end
		return (VB_Shared.STRINGS[key] or key == 7 and VB_Shared.GUITAR7_LOW_B) + v25
	end

	local function bassUiRow(p) -- 2 equivalent calls inferred from this helper
		return 7 - p
	end
	local function tuningOf(p)
		local result = {}
		local count = if p == "bass" then State.bassStrings or 4 else State.guitarStrings or 6
		for i = 1, count do
			result[i] = openMidiOf(p, p == "bass" and bassUiRow(i) or count + 1 - i) -- inferred equivalent call
		end
		return result
	end
	local function rangeOf(p)
		if p == "bass" then return VB_Shared.BASS.LOW, VB_Shared.BASS.HIGH end
		return VB_Shared.LOW, VB_Shared.HIGH
	end
	local v25
	local function strumCtx(instrument, get)
		return {
			Chords = VB_Chords, Core = VB_StrumCore, instrument = instrument,
			getConfig = get,
			getTuning = function() return tuningOf(instrument) end,
			getRange = function() return rangeOf(instrument) end,
			isMuted = function(): boolean return held.mute == true end,
			getHuman = function() return State.feel.human or 0 end,
			chordStop = function(): boolean return State.feel.chordStop == true end,
			stopAll = function()
				if not held.mute then
					Play.setHeld("mute", true, true)
					Play.setHeld("mute", false)
				end
			end,
			playNote = function(_, _, p)
				if State.instrument ~= instrument or not State.active then return end
				local v26 = (State.guitarStrings or 6) + 1 - p.string
				if instrument == "bass" then
					v26 = bassUiRow(p.string) -- inferred equivalent call
				end
				if v26 >= 1 and v26 <= (if instrument == "bass" then 6 else State.guitarStrings or 6) and p.fret then
					Play.strike(v26, p.fret)
				end
			end,
		}
	end
	for _, instrument in ipairs({
		"guitar",
		"bass",
	}) do
		local strum = Strum.new(strumCtx(instrument, StrumData.get))
		local strumUi = StrumUi.new({
			parent = panel, gui = virtualBand, strum = strum, Chords = VB_Chords, Gesture = VB_StrumGesture, instrument = instrument,
			getConfig = StrumData.get, saveConfig = function() StrumData.save() end,
			getTuning = function() return tuningOf(instrument) end, getRange = function()
				return rangeOf(instrument)
			end,
			side = 92,
		})
		v23[instrument] = { strum = strum, ui = strumUi }
	end
	local v26, v27 = VB_UI.toggle(box, {
		label = "Strum mode",
		note = "Seven chords and a place to strum",
		order = 56,
		get = function(): boolean return State.strum == true and not State.phin end,
		set = function(strum)
			if State.phin then return end
			State.strum = strum
			if VB_UI.device == "phone" then closeWindows(nil) end
			State.hook("refreshUI")
		end,
	})
	local v28, v29 = VB_UI.toggle(box, {
		label = "EASY screen",
		note = "Ready chords and big strings",
		order = 2,
		get = function(): boolean return VB_Easy.get("mode") == "easy" end,
		set = function(value)
			closeWindows(nil)
			VB_Easy.set("mode", value and "easy" or "pro")
		end,
	})
	local function setNeck(neck) -- 2 equivalent calls inferred from this helper
		State.neck = neck
		State.changed()
		refreshUI()
	end
	local v30, v31 = VB_UI.toggle(box, {
		label = "Slide neck",
		note = "A bar slides the neck up to fret 24",
		order = 54,
		get = function(): boolean return State.neck == "slide" end,
		set = function(value)
			local v30 = if value then "slide" else "classic"
			setNeck(v30) -- inferred equivalent call
		end,
	})
	local VB_SheetsBus_2 = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_SheetsBus"))
	function VB_SheetsBus_2.neckMode(neck)
		if game.ReplicatedStorage:GetAttribute("VB_SlideNeckOff") == true then return nil end
		if neck then
			setNeck(neck) -- inferred equivalent call
		end
		return State.neck
	end
	local frame2 = VB_UI.new("Frame", box, {
		Name = "BassStrumStyleRow",
		Size = UDim2.new(1, 0, 0, 78),
		LayoutOrder = 57,
		Visible = false,
	})
	VB_UI.text(frame2, "Bass strum style", "strong", { Size = UDim2.new(1, 0, 0, 22) })
	local bassStyleControl, v32 = StrumUi.makeBassStyleControl(frame2, {
		Chords = VB_Chords, strum = v23.bass.strum, getConfig = StrumData.get, saveConfig = function()
			StrumData.save()
		end,
	}, 33)
	bassStyleControl.Position = UDim2.fromOffset(0, 26)

	function State.hooks.strumKey(p, key)
		local v33 = v23[State.instrument == "bass" and "bass" or "guitar"]
		if v25 and v25.on then return v25.key(p, key) end
		if State.strum and not State.phin then return v33.strum:handleKey(p, key) end
		if not key then
			for _, v34 in pairs(v23) do
				if v34.strum:handleKey(p, false) then return true end
			end
		end
		return false
	end
	function State.hooks.strumConfig()
		for _, v33 in pairs(v23) do
			v33.strum:invalidate()
		end
		v32()
	end
	function State.hooks.strumOff()
		for _, v33 in pairs(v23) do
			v33.shown = nil
			v33.ui:setVisible(false)
			v33.strum:setEnabled(false)
		end
	end

	function applyScale()
		local screen = VB_AutoLayout.screen(virtualBand)
		local v33 = screen.w
		local v34 = screen.h
		if v33 <= 0 or v34 <= 0 then return end
		local currentCamera = workspace.CurrentCamera
		if currentCamera and v34 == virtualBand.AbsoluteSize.Y and v34 < currentCamera.ViewportSize.Y * 0.5 then
			v33 = currentCamera.ViewportSize.X
			v34 = currentCamera.ViewportSize.Y
		end
		local v35 = v6[State.uiSize] or 1
		local scale, v37
		local dropDown = UiKit.dropDown
		v10.compact = dropDown and v34 < VB_AutoLayout.CFG.TALL
		if v10.compact then
			local toolExtra = VB_Layout.toolExtra()
			scale = math.clamp(v34 / 280 * 0.72, 0.62, 0.95)
			local v38 = math.min(
					v34 - 6 - math.max(VB_Layout.topReserve(), VB_Layout.cover()),
					v34 - 6 - toolExtra * scale
				)
				* (VB_AutoLayout.CFG.PHONE_SIZE[State.uiSize] or 1)
			v4.folded = v10.folded
			local top = if v10.on or v10.folded or toolExtra > 0 then 48 else 0
			v4.barH = 42
			v4.top = top
			v4.h = math.max(v38 / scale, v4.top + 160)
			v4.bar = v4.h - v4.barH
			v4.neck = v4.bar - v4.top - 5
			v37 = (v33 - 8) / scale
		elseif dropDown then
			local v38 = State.uiSize == 3

			local clamped = math.clamp(
				(v34 - 8 - (v38 and 14 or 68)) / (304 + v10.extra(true)),
				0.45,
				if v38 then 2.2 else 1.35
			)
			scale = clamped * (v7[State.uiSize] or v7[2])
			v37 = (v38 and v33 - 4 or math.min(v33 * 0.98, 1500)) / clamped
		else
			scale = math.clamp(math.min(v34 * 0.4 / 304, v33 * 0.76 / 1000), 0.7, 1.6) * v35
			scale = math.max(math.min(scale, v33 * 0.98 / (1000 + 2 * StrumUi.speedReserve())), 0.55)
			v37 = 1000
		end

		local v38 = v34 - 12 - VB_Layout.topReserve()
		local v39 = v38 / (math.max(v10.extra(true), VB_Layout.toolExtra()) + 304)
		if not v10.compact then
			v4.h = 304
			v4.top = 48
			v4.neck = 200
			v4.bar = 256
			v4.barH = 48
		end
		if v39 < scale and not v10.compact then
			local v40 = math.max(v39, 0.45)
			if dropDown then v37 = v37 * scale / v40 end
			scale = v40
		end
		uiScale.Scale = scale
		panel.Size = UDim2.fromOffset(v37, v4.h)
		panel.Position = UDim2.new(0.5, 0, 1, v10.compact and -3 or -8)
		v10.place(scale)
		local now = v4.h .. "|" .. v4.top
		if v4.now ~= now then
			v4.now = now
			if refreshUI and not v4.busy then refreshUI() end
		end
		if v18 then drawTab() end
	end
	virtualBand:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyScale)
	virtualBand:GetPropertyChangedSignal("Enabled"):Connect(applyScale)
	VB_Layout.onChange(applyScale)
	State.hooks.applyScale = applyScale
	applyScale()

	function refreshUI()
		if v24 then v24.refresh() end
		local isBass = State.instrument == "bass"
		icon.Visible = not v10.compact
			and State.rawSkinId ~= "guitar_westwood_dn"
			and State.rawSkinId ~= "bass_westwood_dn"
		VB_UI.setIcon(icon, isBass and "bass" or "guitar")
		Theme.use(State.skinId, State.instrument)
		local skin = Theme.skin()
		local isPhin = v15 ~= nil and Play.neckKind() == "phin"
		local banjo = State.banjo
		local v33 = banjo and board6
			or isPhin and v15
			or isBass and bassNeckFor(State.bassStrings) -- inferred equivalent call
			or State.guitarStrings == 7 and board2
			or board
		board.board.Visible = v33 == board
		board6.board.Visible = banjo
		board2.board.Visible = v33 == board2
		for _, v34 in ipairs(v14) do
			v34.board.Visible = v33 == v34
		end
		if v15 then
			v15.board.Visible = isPhin
			if isPhin then updatePhinNotes() end
		end
		v16, v17 = v33.cells, v33.stringUI

		local v34 = v25 ~= nil and State.active and VB_Easy.chords() and not State.phin
		if v25 then panel.Visible = v25.show(v34) end
		local v35 = State.strum and not State.phin and not v34
		local on = v10.on
		v10.refresh()
		if v10.on ~= on or v10.compact and v4.folded ~= v10.folded then
			v4.busy = true
			applyScale()
			v4.busy = nil
		end
		button10.btn.Visible = v10.compact
		button10.setOn(v10.folded)
		strip.Visible = not v10.compact or v10.folded
		if v35 then
			board.board.Visible = false
			board2.board.Visible = false
			for _, v36 in ipairs(v14) do
				v36.board.Visible = false
			end
		end
		for k, v36 in pairs(v23) do
			local shown = v35 and k == (isBass and "bass" or "guitar")
			if v36.shown ~= shown then
				v36.shown = shown
				v36.ui:setVisible(shown)
				v36.strum:setEnabled(shown)
			end
		end

		local v36 = false
		for _, v37 in ipairs(State.stringTune) do
			if v37 ~= 0 then v36 = true end
		end
		button3.setValue(
			TUNINGS[State.tuningIdx].name
				.. (v36 and " *" or "")
				.. (
					isBass and (State.bassStrings or 4) ~= 4 and " · " .. State.bassStrings .. "-STR"
					or not isBass and not State.phin and State.guitarStrings == 7 and " · 7-STR"
					or ""
				)
		)
		button9.btn.Visible = State.rawSkinId == "guitar_westwood_dn"
			or State.rawSkinId == "bass_westwood_dn"
			or State.rawSkinId == "guitar_westwood_dn_bg"
			or State.rawSkinId == "bass_westwood_dn_bg"
		button9.setValue(isBass and "GUITAR" or "BASS")
		paintAura()
		if State.phin then
			local phinTuning = Play.phinTuning()
			button3.setValue(phinTuning and phinTuning.Name or "E - A - E")
		end

		button4.setValue(TONES[State.toneFor()])
		if toolPanel.isOpen() then
			for _, v37 in ipairs(v11) do
				v37()
			end
		end
		local hint = button12.btn:FindFirstChild("Hint", true)
		if hint then hint.Text = banjo and "drone string" or "harmonic" end
		toolPanel.win.setTitle(banjo and "Banjo" or isPhin and "Phin" or isBass and "Bass" or "Guitar")

		switch.setOn(State.ringOn)
		button8.setOn(State.octaveUp or v10.on and State.fretShift == 12)
		button8.setText(v10.on and UiKit.dropDown and "JUMP" or "CAPS")

		for _, v37 in ipairs({
			{ button12, held.harm },
			{ button13, held.vib },
			{ button14, held.mute },
		}) do
			v37[1].setOn(v37[2])
			UiKit.setPressed(v37[1].btn, v37[2] == true)
		end

		local enabled = Whammy.enabled()
		local udim2 = UDim2.new(
			1,
			-92 - (enabled and (Whammy.panelWidth and Whammy.panelWidth() or Whammy.WIDTH) + 8 or 0),
			0,
			v10.ruler and v4.neck - v10.RULER_H or v4.neck
		)
		v10.width(udim2)
		for _, v37 in ipairs({ board, board2, board3, board4, board5, board6 }) do
			v37.board.Position = UDim2.fromOffset(92, v10.ruler and v4.top + v10.RULER_H or v4.top)
		end
		if v15 then v15.board.Position = UDim2.fromOffset(92, v4.top) end
		bottomBar.Position, bottomBar.Size = UDim2.new(0, 92, 0, v4.bar), UDim2.new(1, -92, 0, v4.barH)
		local whammyLever = panel:FindFirstChild("WhammyLever")
		if whammyLever then
			whammyLever.Position = UDim2.new(
				whammyLever.Position.X.Scale,
				whammyLever.Position.X.Offset,
				0,
				v4.top + (v4.neck - 200) / 2
			)
		end

		local lists = {}
		for _, list in ipairs({
			{ button10.btn },
			{ button11.btn },
			{ button9.btn },
			{ button7.btn },
			{ button8.btn },
			{ panel:FindFirstChild("BendMode") },
			{ panel:FindFirstChild("BendHalf"), panel:FindFirstChild("BendWhole") },
		}) do
			for _, item in ipairs(list) do
				v5[item] = v5[item] or { item.Position, item.Size }
			end
			if list[1].Visible then lists[#lists + 1] = list end
		end
		local v37 = (v4.h - (#lists - 1) * 6) / #lists
		for i, list in ipairs(lists) do
			for _, item in ipairs(list) do
				local v38 = v5[item]
				item.Position = v10.compact and UDim2.new(v38[1].X, UDim.new(0, (i - 1) * (v37 + 6))) or v38[1]
				item.Size = v10.compact and UDim2.new(v38[2].X, UDim.new(0, v37)) or v38[2]
			end
		end
		board.board.Size = udim2
		board2.board.Size = udim2
		for _, v38 in ipairs(v14) do
			v38.board.Size = udim2
		end
		if v15 then v15.board.Size = udim2 end
		board6.board.Size = udim2
		if v18 then drawTab() end
		for _, v38 in pairs(v23) do
			local root = v38.ui.root
			local root2 = v38.ui.root
			local udim3 = UDim2.fromOffset(92, v4.top)
			root.Size = udim2
			root2.Position = udim3
		end

		for _, frame3 in ipairs(panel:GetChildren()) do
			if frame3.Name == "BassNeck" and frame3:IsA("Frame") then
				local position = board3.board.Position
				frame3.Size = udim2
				frame3.Position = position
				if frame3 ~= board3.board then
					frame3.Visible = isBass and (State.bassStrings or 4) == 4 and not v10.on and not v10.compact
				end
			end
		end

		local count = 0
		for k, v38 in pairs(ui) do
			local pedalActive = Audio.pedalActive(k)
			if pedalActive then count += 1 end
			v38.led.BackgroundColor3 = pedalActive and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(70, 20, 20)
			if v38.setOn then
				v38.setOn(pedalActive)
			else
				v38.sw.Text = pedalActive and "ON" or "OFF"
				v38.sw.BackgroundColor3 = pedalActive and skin.accent or Color3.fromRGB(40, 40, 40)
				v38.sw.TextColor3 = pedalActive and skin.accentText or Color3.new(1, 1, 1)
			end
		end
		badge.Visible = count > 0
		v20.showVolume()
		textLabel.Text = tostring(count)

		Scales.refresh()
		v21.refresh()
		v22.refresh()
		v27.Visible = not State.phin
		v26()
		frame2.Visible = isBass and not isPhin
		v29.Visible = VB_Easy.touch() and not VB_Easy.off() and not State.phin
		v28()
		v31.Visible = not v34
			and (not State.phin or State.banjo == true)
			and game.ReplicatedStorage:GetAttribute("VB_SlideNeckOff") ~= true
		v30()
		for _, guiObject in ipairs(box:GetChildren()) do
			local layoutOrder = guiObject:IsA("GuiObject") and guiObject.LayoutOrder or 0
			if layoutOrder == 55 or layoutOrder == 70 or layoutOrder == 71 then
				guiObject.Visible = not (v34 and VB_Easy.on())
			elseif v34 and (layoutOrder == 57 or layoutOrder == 56 and VB_Easy.on()) then
				guiObject.Visible = false
			end
		end
	end
	State.hooks.refreshUI = refreshUI

	local v33 = {}
	function State.hooks.access()
		for _, pedal in ipairs(State.PEDALS) do
			if pedal.paid and not State.usable(pedal) then State.pedalOn[pedal.id] = nil end
			if State.trials[pedal.id] and not v33[pedal.id] then State.pedalOn[pedal.id] = true end
			v33[pedal.id] = State.trials[pedal.id]
		end
		v20.refresh()
		Audio.applyPedals()
		refreshUI()
	end

	local valuesByKey = {}
	local function holdButton(p, key) -- 4 equivalent calls inferred from this helper
		p.InputBegan:Connect(function(input)
			if not (isTap(input.UserInputType) and UiKit.isFreshTap(input)) then return end
			local v34 = valuesByKey[key]
			if not v34 then
				v34 = {}
				valuesByKey[key] = v34
			end
			for k in pairs(v34) do
				if not UiKit.ownerAlive(k) then v34[k] = nil end
			end
			v34[UiKit.ownerKey(input)] = true
			Play.setHeld(key, true)
		end)
	end
	holdButton(button12.btn, "harm") -- inferred equivalent call
	holdButton(button13.btn, "vib") -- inferred equivalent call
	holdButton(button14.btn, "mute") -- inferred equivalent call
	UserInputService.InputEnded:Connect(function(input)
		if not isTap(input.UserInputType) then return end
		local ownerKey = UiKit.ownerKey(input)
		local flag = false
		for k, v34 in pairs(valuesByKey) do
			if v34[ownerKey] then
				v34[ownerKey] = nil
				if next(v34) == nil then
					valuesByKey[k] = nil
					held[k] = false
					flag = true
				end
			end
		end
		if flag then refreshUI() end
	end)
	virtualBand:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not virtualBand.Enabled then table.clear(valuesByKey) end
	end)

	button8.btn.Activated:Connect(Play.toggleOctave)
	switch.btn.Activated:Connect(function()
		State.ringOn = not State.ringOn
		refreshUI()
	end)
	button3.btn.Activated:Connect(function()
		toggleTab("tuning") -- inferred equivalent call
	end)
	button4.btn.Activated:Connect(function()
		toggleTab("tone") -- inferred equivalent call
	end)
	local VB_SheetsBus = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_SheetsBus"))
	function VB_SheetsBus.openGuitarSettings(): boolean
		if not (virtualBand.Enabled and State.active) then return false end
		closeWindows(toolPanel)
		toolPanel.show("settings")
		return true
	end
	button10.btn.Activated:Connect(function()
		v10.folded = not v10.folded
		refreshUI()
	end)
	button7.btn.Activated:Connect(function()
		toggleWindow(pop) -- inferred equivalent call
	end)
	button5.btn.Activated:Connect(function()
		toggleTab("settings") -- inferred equivalent call
	end)
	local function leaveStrum() -- 2 equivalent calls inferred from this helper
		if State.strum then
			State.strum = false
			refreshUI()
		end
	end
	v21.btn.Activated:Connect(function()
		leaveStrum() -- inferred equivalent call
		toggleWindow(v21.win) -- inferred equivalent call
	end)
	v22.btn.Activated:Connect(function()
		leaveStrum() -- inferred equivalent call
		toggleWindow(v22.win) -- inferred equivalent call
	end)

	local lastTime = 0
	local count = 0
	local function stomp(k)
		local v34 = ui[k]
		if not State.pedalOn[k] and State.pedalCount() >= State.MAX_PEDALS then
			v34.sw.Text = "MAX " .. State.MAX_PEDALS
			task.delay(1.2, refreshUI)
			return
		end
		if k == "freeze" then
			local freeze = State.pedalOn.freeze == true
			local v35 = os.clock() - lastTime < 0.4
			lastTime = os.clock()
			count += 1
			local previousCount = count
			if v35 then
				State.pedalOn.freeze = nil
			elseif freeze then
				State.pedalOn.freeze = nil
				task.delay(0.41, function()
					if previousCount ~= count then return end
					State.pedalOn.freeze = true
					Audio.applyPedals()
					refreshUI()
				end)
			else
				State.pedalOn.freeze = true
			end
		else
			State.pedalOn[k] = not State.pedalOn[k]
		end
		Audio.applyPedals()
		refreshUI()
	end
	State.hooks.pedalStomp = stomp
	for k, v34 in pairs(ui) do
		v34.sw.Activated:Connect(function()
			if State.pedalHold[k] then return end
			if k == "looper" then return end
			stomp(k)
		end)
	end

	local lastHidden = false
	local function setUiHidden(hidden) -- 1 equivalent call inferred from this helper
		if lastHidden == hidden then return end
		lastHidden = hidden
		if hidden then closeWindows(nil) end
		panel.Visible = not hidden
		v25.hidden = hidden
		refreshUI()
		button.setIcon(hidden and "eyeoff" or "eye")
	end
	btn.Activated:Connect(function()
		setUiHidden(not lastHidden) -- inferred equivalent call
	end)

	v25 = VB_EasyChords.build({
		gui = virtualBand, strumCtx = strumCtx, tuningOf = tuningOf, rangeOf = rangeOf,
		settings = function()
			toggleTab("settings") -- inferred equivalent call
		end, holdMute = function(p)
			holdButton(p, "mute") -- inferred equivalent call
		end,
	})
	v20.refresh()
	Audio.applyPedals()
	refreshUI()

	return {
		gui = virtualBand, exitBtn = btn2, hideBtn = btn, panel = panel,
		closeWindows = closeWindows, refreshUI = refreshUI, setUiHidden = setUiHidden,
	}
end

return GuitarUi