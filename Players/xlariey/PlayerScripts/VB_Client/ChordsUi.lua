local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local State = require(script.Parent.State)
local Play = require(script.Parent.Play)
local Theme = require(script.Parent.Theme)
local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local UiKit = require(script.Parent.UiKit)
local ChordEngine = require(script.Parent.ChordEngine)
local VB_Layout = require(ReplicatedStorage:WaitForChild("VB_Layout"))

local ChordsUi = {}
local v

if UiKit.dropDown then
	v = 38
else
	v = 28
end
local v2

if UiKit.dropDown then
	v2 = 218
else
	v2 = 176
end

local color = Color3.fromRGB(80, 255, 160)
local color2 = Color3.fromRGB(240, 96, 88)
local color3 = Color3.fromRGB(255, 196, 72)
local color4 = Color3.new(1, 1, 1)

local v3 = {}
local object = setmetatable({}, { __mode = "k" })

function ChordsUi.attach(cells, p)
	local v4 = { cells = cells, instrument = p and p.instrument or "guitar", marks = {}, lit = {} }
	v3[#v3 + 1] = v4
	return v4
end

local function markFor(p, key, key2)
	key2 -= State.fretShift
	local v4 = key .. ":" .. key2
	local mark = p.marks[v4]
	if mark then return mark end
	local v5 = p.cells[key] and p.cells[key][key2]
	local parent = v5 and (v5.glow and v5.glow.Parent or v5.btn)
	if not parent then return nil end
	local chordMark = Instance.new("Frame")
	chordMark.Name = "ChordMark"
	chordMark.AnchorPoint = Vector2.new(0.5, 0.5)
	chordMark.Position = UDim2.fromScale(0.5, 0.5)
	chordMark.Size = UDim2.fromScale(0.88, 0.88)
	chordMark.BackgroundTransparency = 1
	chordMark.BorderSizePixel = 0
	chordMark.Active = false
	chordMark.Visible = false
	chordMark.ZIndex = 2
	chordMark.Parent = parent
	local uiCorner = Instance.new("UICorner", chordMark)
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 3
	uiStroke.Parent = chordMark
	local v6 = { frame = chordMark, stroke = uiStroke }
	p.marks[v4] = v6
	return v6
end

local function paintMark(p, item) -- 2 equivalent calls inferred from this helper
	local skin = Theme.skin()
	if item == nil then
		p.frame.Visible = false
	elseif item == "target" then
		p.frame.Visible = true
		p.frame.BackgroundColor3 = skin.accent
		p.frame.BackgroundTransparency = 0.72
		p.stroke.Color = color4
		p.stroke.Transparency = 0
	elseif item == "done" then
		p.frame.Visible = true
		p.frame.BackgroundColor3 = color
		p.frame.BackgroundTransparency = 0.35
		p.stroke.Color = color
		p.stroke.Transparency = 0
	elseif item == "bad" then
		p.frame.Visible = true
		p.frame.BackgroundColor3 = color2
		p.frame.BackgroundTransparency = 0.25
		p.stroke.Color = color2
		p.stroke.Transparency = 0
	end
end

local function setMarks(items)
	for _, v4 in ipairs(v3) do
		for _, mark in pairs(v4.marks) do
			paintMark(mark) -- inferred equivalent call
		end
		table.clear(v4.lit)
		if items and v4.instrument == Play.neckKind() then
			for k, item in pairs(items) do
				local match, v5 = k:match("^(%d+):(%d+)$")
				local v6 = markFor(v4, tonumber(match), tonumber(v5))
				if v6 then
					paintMark(v6, item)
					v4.lit[k] = v6
				end
			end
		end
	end
end

local function flashBad(key, p, drawMarks)
	for _, v4 in ipairs(v3) do
		if v4.instrument == Play.neckKind() then
			local v5 = markFor(v4, key, p)
			if v5 then
				paintMark(v5, "bad") -- inferred equivalent call

				local v6 = (object[v5] or 0) + 1
				object[v5] = v6
				TweenService:Create(v5.frame, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
				task.delay(0.55, function()
					if object[v5] == v6 then drawMarks() end
				end)
			end
		end
	end
end

function ChordsUi.build(data)
	local panel = data.panel
	local gui = data.gui

	local v4 = {
		root = 0,
		typeId = "maj",
		cat = 1,
		query = "",
		view = "browse",
		level = "easy",
		vIdx = 1,
		tabView = "keys",
		mode = "note",
		window = 0.5,
		anyOctave = false,
	}

	local fretShift = State.fretShift
	local practice = ChordEngine.newPractice({ mode = v4.mode, window = v4.window, anyOctave = v4.anyOctave })
	local model, lastValue, chord, generate, easy, v5
	local flag = false
	local v6 = { kind = "ready", text = "", last = "" }
	local count = 0

	local chordsWindow = UiKit.newPopup(panel, UDim2.new(0, data.side, 0, 44), 100, v2)
	chordsWindow.Name = "ChordsWindow"
	chordsWindow.AnchorPoint = Vector2.new(0, 1)
	chordsWindow.Size = UDim2.new(1, -data.side, 0, v2)
	chordsWindow.ZIndex = 25
	chordsWindow.Active = true

	local function newBody(name)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.fromOffset(8, 7)
		frame.Size = UDim2.new(1, -16, 1, -14)
		frame.ZIndex = 26
		frame.Parent = chordsWindow
		return frame
	end
	local parent2 = newBody("Browse")
	local parent3 = newBody("Practice")

	local function label(p, p2, udim, udim2, maxTextSize, textXAlignment, value) -- 13 equivalent calls inferred from this helper
		local label2 = UiKit.newLabel(p, p2, udim, udim2, value or 27)
		local uiTextSizeConstraint = label2:FindFirstChildOfClass("UITextSizeConstraint")
		if uiTextSizeConstraint and maxTextSize then
			uiTextSizeConstraint.MaxTextSize = maxTextSize
		end
		if textXAlignment then label2.TextXAlignment = textXAlignment end
		return label2
	end
	local function btn(parent, name, text, pos, size, role, value)
		return UiKit.button({
			parent = parent,
			name = name,
			text = text,
			pos = pos,
			size = size,
			role = role,
			visual = name:sub(1, 8) == "ChordCat" and "tab" or name:sub(1, 9) == "ChordRoot" and "note" or nil,
			z = value or 27,
		})
	end

	local function envNow() -- 1 equivalent call inferred from this helper
		return ChordEngine.gameEnv({
			State = State,
			Play = Play,
			Shared = VB_Shared,
			shiftMatters = UserInputService.KeyboardEnabled,
		})
	end

	local function ensureModel(): boolean -- 5 equivalent calls inferred from this helper
		local v7 = envNow() -- inferred equivalent call
		local v8 = v7.signature .. "|" .. tostring(v7.shiftMatters)
		if model and v8 == lastValue then return false end
		model = ChordEngine.buildModel(v7)
		lastValue = v8
		return true
	end

	local function tuningText()
		if State.phin then
			local phinTuning = Play.phinTuning()
			return (State.banjo and "BANJO  " or "PHIN  ")
				.. (phinTuning and phinTuning.Name or "")
				.. (State.capo > 0 and "  CAPO " .. State.capo or "")
				.. (State.octaveUp and "  CAPS" or "")
		end
		local flag2 = false
		for _, v7 in ipairs(State.stringTune) do
			if v7 ~= 0 then flag2 = true end
		end
		local tuning = State.TUNINGS[State.tuningIdx]
		local instrument = string.upper(State.instrument)
		local name = tuning.name
		local v7 = if flag2 then " *" else ""
		return instrument
			.. "  "
			.. name
			.. v7
			.. (State.capo > 0 and "  CAPO " .. State.capo or "")
			.. (State.octaveUp and "  CAPS" or "")
	end

	local function stopTimer() -- 8 equivalent calls inferred from this helper
		count += 1
	end

	local function computeVoicings(id)
		chord = ChordEngine.chord(v4.root, v4.typeId)
		generate = ChordEngine.generate(model, chord)
		easy = v4.level == "easy" and generate.easy or generate.advanced
		local found = 1
		if id then
			for i, v7 in ipairs(easy) do
				if v7.id == id then
					found = i
					break
				end
			end
		end

		v4.vIdx = math.max(1, math.min(found, #easy))
		v5 = easy[v4.vIdx]
		stopTimer() -- inferred equivalent call

		practice:load(v5, chord)
		if chordsWindow.Visible and v4.view == "practice" then State.hook("slideTo", 0) end
	end

	local function bindText(bind) -- 1 equivalent call inferred from this helper
		if not bind then return "?" end
		if UserInputService.KeyboardEnabled then return bind.text end
		return bind.touchText
	end

	local v7 = btn(parent3, "ChordsBack", "BACK", UDim2.fromOffset(0, 0), UDim2.fromOffset(78, v))
	local label3 = label(parent3, "", UDim2.fromOffset(86, 0), UDim2.fromOffset(112, v), 24, nil, 27) -- inferred equivalent call
	local label4 = label(parent3, "", UDim2.fromOffset(202, 0), UDim2.new(1, -404, 0, 14), 12, nil, 27) -- inferred equivalent call
	local label5 = label(parent3, "", UDim2.fromOffset(202, 14), UDim2.new(1, -404, 0, 14), 12, nil, 27) -- inferred equivalent call
	local v8 = btn(parent3, "ChordsAnyOctave", "ANY OCT", UDim2.new(1, -196, 0, 0), UDim2.fromOffset(78, v))
	local v9 = btn(parent3, "ChordsReset", "RESET", UDim2.new(1, -112, 0, 0), UDim2.fromOffset(62, v))
	local v10 = btn(parent3, "ChordsClose", "X", UDim2.new(1, -46, 0, 0), UDim2.fromOffset(46, v), "danger")

	local v11 = v + 5
	local function rb(value, p, xScale, p2) -- 10 equivalent calls inferred from this helper
		return btn(parent3, value, p, UDim2.new(xScale, 0, 0, v11), UDim2.new(p2 - xScale, -3, 0, v))
	end

	local v12 = rb("ChordsEasy", "EASY", 0, 0.08) -- inferred equivalent call
	local v13 = rb("ChordsAdv", "ADV", 0.08, 0.16) -- inferred equivalent call
	local v14 = rb("ChordsPrev", "<", 0.17, 0.215) -- inferred equivalent call
	local v15 = rb("ChordsNext", ">", 0.31, 0.355) -- inferred equivalent call

	local label6 = label( -- inferred equivalent call
		parent3,
		"1/1",
		UDim2.new(0.215, 0, 0, v11),
		UDim2.new(0.095, -3, 0, v),
		16,
		Enum.TextXAlignment.Center,
		27
	)
	local v16 = rb("ChordsKeys", "KEYS", 0.375, 0.46) -- inferred equivalent call
	local v17 = rb("ChordsTab", "TAB", 0.46, 0.545) -- inferred equivalent call
	local v18 = rb("ChordsNotes", "NOTES", 0.565, 0.665) -- inferred equivalent call
	local v19 = rb("ChordsStrum", "STRUM", 0.665, 0.765) -- inferred equivalent call
	local v20 = rb("ChordsWinMinus", "-", 0.785, 0.83) -- inferred equivalent call
	local v21 = rb("ChordsWinPlus", "+", 0.955, 1) -- inferred equivalent call

	local label7 = label( -- inferred equivalent call
		parent3,
		"0.5 s",
		UDim2.new(0.83, 0, 0, v11),
		UDim2.new(0.125, -3, 0, v),
		16,
		Enum.TextXAlignment.Center,
		27
	)
	local v22 = { v20.btn, v21.btn, label7 }

	local v23 = 2 * v + 10
	local tabArea = Instance.new("Frame")
	tabArea.Name = "TabArea"
	tabArea.BackgroundTransparency = 1
	tabArea.Position, tabArea.Size = UDim2.fromOffset(0, v23), UDim2.new(0.6, 0, 0, 94)
	tabArea.ZIndex = 27
	tabArea.Parent = parent3

	local v24 = {}
	for i = 1, 6 do
		local v25 = {}
		v25.frame = Instance.new("Frame")
		v25.frame.Name = "TabRow" .. i
		v25.frame.BackgroundTransparency = 1
		v25.frame.Size = UDim2.new(1, 0, 0, 15)
		v25.frame.ZIndex = 27
		v25.frame.Visible = false
		v25.frame.Parent = tabArea
		v25.name = label( -- inferred equivalent call
			v25.frame,
			"",
			UDim2.fromOffset(0, 0),
			UDim2.new(0, 66, 1, 0),
			12,
			Enum.TextXAlignment.Left,
			27
		)
		v25.line = Instance.new("Frame")
		v25.line.Name = "StringLine"
		v25.line.AnchorPoint = Vector2.new(0, 0.5)
		local line = v25.line
		local line2 = v25.line
		line.Position, line2.Size = UDim2.new(0, 68, 0.5, 0), UDim2.new(1, -72, 0, 2)
		v25.line.BorderSizePixel = 0
		v25.line.ZIndex = 27
		v25.line.Parent = v25.frame
		v25.bubble = Instance.new("TextLabel")
		v25.bubble.Name = "Note"
		v25.bubble.AnchorPoint = Vector2.new(0, 0.5)
		v25.bubble.Position = UDim2.new(0.3, 0, 0.5, 0)
		v25.bubble.Size = UDim2.fromOffset(60, 14)
		v25.bubble.FontFace = VB_UI.font("body", "Bold")
		v25.bubble.TextScaled = true
		v25.bubble.BorderSizePixel = 0
		v25.bubble.ZIndex = 29
		v25.bubble.Parent = v25.frame
		local uiCorner = Instance.new("UICorner", v25.bubble)
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
		uiTextSizeConstraint.MaxTextSize = 13
		uiTextSizeConstraint.MinTextSize = 8
		uiTextSizeConstraint.Parent = v25.bubble
		v25.stroke = Instance.new("UIStroke")
		v25.stroke.Thickness = 2
		v25.stroke.Parent = v25.bubble
		v25.info = label( -- inferred equivalent call
			v25.frame,
			"",
			UDim2.new(0.3, 68, 0, 0),
			UDim2.new(0.7, -72, 1, 0),
			12,
			Enum.TextXAlignment.Left,
			28
		)
		v24[i] = v25
	end

	local emptyMessage = label( -- inferred equivalent call
		tabArea,
		"",
		UDim2.fromOffset(4, 4),
		UDim2.new(1, -8, 1, -8),
		14,
		Enum.TextXAlignment.Left,
		27
	)
	emptyMessage.TextWrapped = true
	emptyMessage.TextYAlignment = Enum.TextYAlignment.Top
	emptyMessage.Name = "EmptyMessage"

	local feedback = Instance.new("Frame")
	feedback.Name = "Feedback"
	feedback.BackgroundTransparency = 1
	feedback.Position, feedback.Size = UDim2.new(0.62, 0, 0, v23), UDim2.new(0.38, 0, 0, 94)
	feedback.ZIndex = 27
	feedback.Parent = parent3
	local label8 = label(feedback, "", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 18), 12, nil, 27) -- inferred equivalent call
	local label9 = label(feedback, "", UDim2.fromOffset(0, 19), UDim2.new(1, 0, 0, 30), 22, nil, 27) -- inferred equivalent call
	local label10 = label(feedback, "", UDim2.fromOffset(0, 50), UDim2.new(1, 0, 0, 16), 12, nil, 27) -- inferred equivalent call
	local label11 = label(feedback, "", UDim2.fromOffset(0, 67), UDim2.new(1, 0, 0, 27), 11, nil, 27) -- inferred equivalent call
	label11.TextWrapped = true
	label11.TextScaled = false
	label11.TextSize = 13
	label11.TextYAlignment = Enum.TextYAlignment.Top

	local chordSearch = Instance.new("TextBox")
	chordSearch.Name = "ChordSearch"
	chordSearch.Position, chordSearch.Size = UDim2.fromOffset(0, 0), UDim2.new(1, -50, 0, v)
	chordSearch.FontFace = VB_UI.font("body", "Medium")
	chordSearch.TextSize = 17
	chordSearch.TextXAlignment = Enum.TextXAlignment.Left
	chordSearch.PlaceholderText = "Search a chord: Am, C7, F#m7b5, sus4 ..."
	chordSearch.Text = ""
	chordSearch.ClearTextOnFocus = false
	chordSearch.BorderSizePixel = 0
	chordSearch.ZIndex = 27
	chordSearch.Parent = parent2
	local uiCorner = Instance.new("UICorner", chordSearch)
	uiCorner.CornerRadius = UDim.new(0, 10)
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, 10)
	uiPadding.Parent = chordSearch
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 1
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = chordSearch
	local v25 = btn(parent2, "ChordsBrowseClose", "X", UDim2.new(1, -46, 0, 0), UDim2.fromOffset(46, v), "danger")

	local v26 = {}
	for i, root in ipairs(ChordEngine.ROOTS) do
		local name = root.name
		v26[i] = btn(
			parent2,
			"ChordRoot" .. root.name,
			name,
			UDim2.new((i - 1) / 12, 0, 0, v + 5),
			UDim2.new(1 / 12, -3, 0, v + 4)
		)
	end

	local count2 = #ChordEngine.CATEGORIES
	local v27 = {}
	local v28 = {}
	local v29 = {}
	for i, category in ipairs(ChordEngine.CATEGORIES) do
		v27[i] = btn(
			parent2,
			"ChordCat" .. category.name,
			category.name,
			UDim2.new((i - 1) / count2, 0, 0, 2 * v + 14),
			UDim2.new(1 / count2, -3, 0, v + 2)
		)
		local frame = Instance.new("Frame")
		frame.Name = "Chips" .. category.name
		frame.BackgroundTransparency = 1
		frame.Position, frame.Size = UDim2.fromOffset(0, 3 * v + 21), UDim2.new(1, 0, 0, v + 6)
		frame.ZIndex = 27
		frame.Visible = false
		frame.Parent = parent2
		v28[i] = frame
		local count3 = #category.types
		v29[i] = {}
		for j, kind in ipairs(category.types) do
			v29[i][j] = btn(
				frame,
				"Chord" .. kind,
				kind,
				UDim2.new((j - 1) / count3, 0, 0, 0),
				UDim2.new(1 / count3, -3, 1, 0),
				nil,
				28
			)
		end
	end

	local searchResults = Instance.new("ScrollingFrame")
	searchResults.Name = "SearchResults"
	searchResults.BackgroundTransparency = 1
	searchResults.BorderSizePixel = 0
	local udim = UDim2.fromOffset(0, 3 * v + 21)
	local udim2 = UDim2.new(1, 0, 0, v + 10)
	searchResults.Position = udim
	searchResults.Size = udim2
	searchResults.ScrollBarThickness = 4
	searchResults.ScrollingDirection = Enum.ScrollingDirection.X
	searchResults.CanvasSize = UDim2.fromOffset(0, 0)
	searchResults.ZIndex = 27
	searchResults.Visible = false
	searchResults.Parent = parent2
	local valuesByKey = {}

	local label12 = label(parent2, "", UDim2.fromOffset(4, 4 * v + 33), UDim2.new(1, -8, 0, 17), 14, nil, 27) -- inferred equivalent call

	local function emptyText(): string
		if not chord then return "" end
		local v30 = tuningText()
		local v31 = v4.level == "easy" and #generate.advanced or #generate.easy
		if v31 > 0 then
			return string.format(
				"No %s voicing for %s with this set-up (%s).\nTry %s: %d available.",
				v4.level == "easy" and "EASY" or "ADVANCED",
				chord.symbol,
				v30,
				v4.level == "easy" and "ADV" or "EASY",
				v31
			)
		end
		return string.format(
			"No suitable voicing for %s with this set-up (%s).\nTry another tuning or capo, or pick a different chord.",
			chord.symbol,
			v30
		)
	end

	local function drawTab()
		local skin = Theme.skin()
		local v30 = model and #model.rows or 6
		local v31 = math.min(20, math.floor(94 / v30))
		emptyMessage.Visible = v5 == nil and chord ~= nil
		emptyMessage.Text = emptyText()
		for i, v32 in ipairs(v24) do
			local v45 = model and model.rows[i]
			if not (v5 and v45) then
				v32.frame.Visible = false
			else
				v32.frame.Visible = true
				v32.frame.Position = UDim2.fromOffset(0, (i - 1) * v31)
				v32.frame.Size = UDim2.new(1, 0, 0, v31)
				v32.bubble.Size = UDim2.fromOffset(60, v31 - 2)
				v32.line.BackgroundColor3 = skin.hint
				v32.line.BackgroundTransparency = 0.45
				local noteLabel = ChordEngine.noteLabel(chord, model.openPitch[v45])
				v32.name.Text = model.stringNumber[v45] .. "  " .. noteLabel
				v32.name.TextColor3 = skin.hint
				local v46
				for j, note in ipairs(v5.notes) do
					if note.row == v45 then v46 = j end
				end
				if not v46 then
					v32.bubble.Text = "x"
					v32.bubble.BackgroundTransparency = 1
					v32.bubble.TextColor3 = skin.hint
					v32.stroke.Enabled = false
					v32.info.Text = "not played"
					v32.info.TextColor3 = skin.hint
				else
					local note = v5.notes[v46]
					local v47 = practice.done[v46]
					local tone = chord.tones[note.tone]
					local noteLabel2 = ChordEngine.noteLabel(chord, note.midi)
					local text = bindText(note.bind) -- inferred equivalent call
					if v4.tabView == "keys" then
						v32.bubble.Text = text
						v32.info.Text = string.format("%s (%s)  fret %d", noteLabel2, tone.label, note.fret)
					else
						v32.bubble.Text = tostring(note.fret)
						v32.info.Text = string.format("%s (%s)  key %s", noteLabel2, tone.label, text)
					end
					v32.bubble.BackgroundTransparency = 0
					v32.bubble.BackgroundColor3 = v47 and color or skin.buttonBottom
					v32.bubble.TextColor3 = v47 and Color3.fromRGB(6, 42, 22) or skin.text
					v32.stroke.Enabled = true
					v32.stroke.Color = v47 and color or skin.accent
					v32.info.TextColor3 = v47 and color or skin.text
				end
			end
		end
	end

	local function hintText()
		if not v5 then return "" end
		local keyboardEnabled = UserInputService.KeyboardEnabled
		local v30 = {}
		if v4.mode == "note" then
			v30[#v30 + 1] = "Play each note once, in any order."
		else
			v30[#v30 + 1] = string.format("Play all notes within %.1f s. A wrong note restarts the strum.", v4.window)
		end
		if not keyboardEnabled then
			v30[#v30 + 1] = "Tap the glowing keys on the neck."
		elseif v5.mixShift then
			v30[#v30 + 1] = "Plain keys first, then hold Shift for the Sh+ keys."
		elseif v5.usesShift then
			v30[#v30 + 1] = "Hold Shift for the Sh+ keys."
		end
		return table.concat(v30, " ")
	end

	local function drawFeedback()
		local skin = Theme.skin()
		local visible = v5 ~= nil
		feedback.Visible = visible
		if not visible then return end
		local count3, v30 = practice:count()
		local v31 = if v4.mode == "note" then "NOTES" else string.format("STRUM %.1f s", v4.window)
		label8.Text = string.format("%s %d/%d  -  %s", v31, count3, v30, string.upper(v5.inversionName))
		label8.TextColor3 = skin.hint
		local kind = v6.kind
		if practice.complete then kind = "complete" end
		local text = v6.text
		if text == "" or kind == "ready" then text = "PLAY THE NOTES" end
		label9.Text = string.upper(text)
		label9.TextColor3 = (kind == "good" or kind == "complete") and color
			or kind == "bad" and color2
			or kind == "near" and color3
			or skin.text
		label10.Text = v6.last
		label10.TextColor3 = skin.hint
		local text2 = hintText()
		if practice.complete then text2 = "Press RESET to play it again. " .. text2 end
		label11.Text = text2
		label11.TextColor3 = skin.hint
	end

	local function drawMarks()
		if not chordsWindow.Visible or v4.view ~= "practice" or not (v5 and model) then
			setMarks(nil)
			return
		end
		local v30 = {}
		for i, note in ipairs(v5.notes) do
			v30[note.row .. ":" .. note.fret] = practice.done[i] and "done" or "target"
		end
		setMarks(v30)
	end

	local function drawControls()
		v12.setOn(v4.level == "easy")
		v13.setOn(v4.level == "adv")
		v16.setOn(v4.tabView == "keys")
		v17.setOn(v4.tabView == "tab")
		v18.setOn(v4.mode == "note")
		v19.setOn(v4.mode == "strum")
		v8.setOn(v4.anyOctave)
		for _, v30 in ipairs(v22) do
			v30.Visible = v4.mode == "strum"
		end
		label7.Text = string.format("%.1f s", v4.window)
		label6.Text = if easy then #easy > 0 and v4.vIdx .. "/" .. #easy or "0/0" else "-"
		label3.Text = chord and chord.symbol or ""
		label4.Text = chord and chord.name .. ":  " .. chord.noteList or ""
		label5.Text = tuningText()
	end

	local function drawPractice() -- 1 equivalent call inferred from this helper
		drawControls()
		drawTab()
		drawFeedback()
		drawMarks()
	end

	local function availability(root, kind) -- 1 equivalent call inferred from this helper
		local chord2 = ChordEngine.chord(root, kind)
		local generate2 = ChordEngine.generate(model, chord2)
		return #generate2.easy, #generate2.advanced, chord2
	end

	local function drawBrowse()
		local skin = Theme.skin()
		if not model then
			ensureModel() -- inferred equivalent call
		end
		local visible = v4.query ~= ""
		for i, v30 in ipairs(v26) do
			v30.setOn(i - 1 == v4.root)
		end
		for i, v30 in ipairs(v27) do
			v30.setOn(not visible and i == v4.cat)
		end
		for i, v30 in ipairs(v28) do
			v30.Visible = not visible and i == v4.cat
		end
		searchResults.Visible = visible
		local name = ChordEngine.ROOTS[v4.root + 1].name
		if not visible then
			local category = ChordEngine.CATEGORIES[v4.cat]
			for i, kind in ipairs(category.types) do
				local v30 = v29[v4.cat][i]
				local v31, v32 = availability(v4.root, kind) -- inferred equivalent call
				v30.setText(name .. ChordEngine.TYPES[kind].sym)
				v30.setOn(chord ~= nil and v4.root == chord.rootPc and v4.typeId == kind and v5 ~= nil)
				for _, label2 in ipairs(v30.btn:GetChildren()) do
					if label2:IsA("TextLabel") then
						label2.TextTransparency = if v31 + v32 == 0 then 0.6 else 0
					end
				end
			end
		end
		label12.TextColor3 = skin.hint
		label12.Text = tuningText() .. "   -   pick a root, then a chord"
	end

	local function redraw() -- 10 equivalent calls inferred from this helper
		if v4.view == "practice" then
			local parent = parent2
			parent3.Visible = true
			parent.Visible = false
			drawPractice() -- inferred equivalent call
		else
			local parent = parent2
			parent3.Visible = false
			parent.Visible = true
			drawBrowse()
			setMarks(nil)
		end
	end

	local function resetPractice(last) -- 1 equivalent call inferred from this helper
		stopTimer() -- inferred equivalent call
		practice:reset()
		v6 = {
			kind = "ready",
			text = "",
			last = last or "",
		}
	end

	local function selectChord(root, typeId)
		v4.root = root
		v4.typeId = typeId
		ensureModel() -- inferred equivalent call

		computeVoicings(nil)
		v6 = { kind = "ready", text = "", last = "" }
		v4.view = "practice"
		State.hook("slideTo", 0)
		redraw() -- inferred equivalent call
	end

	local function selectVoicing(p)
		if not easy or #easy == 0 then return end
		v4.vIdx = (v4.vIdx - 1 + p) % #easy + 1
		v5 = easy[v4.vIdx]
		stopTimer() -- inferred equivalent call

		practice:load(v5, chord)
		v6 = { kind = "ready", text = "", last = "" }
		redraw() -- inferred equivalent call
	end

	local function setLevel(level) -- 2 equivalent calls inferred from this helper
		if v4.level == level then return end
		v4.level = level
		ensureModel() -- inferred equivalent call

		computeVoicings(nil)
		v6 = { kind = "ready", text = "", last = "" }
		redraw() -- inferred equivalent call
	end

	local function setMode(mode)
		if v4.mode == mode then return end
		v4.mode = mode
		stopTimer() -- inferred equivalent call

		practice:setMode(mode)
		v6 = { kind = "ready", text = "", last = "Switched mode: progress restarted." }
		redraw() -- inferred equivalent call
	end

	local function setWindowSec(windowSec)
		v4.window = math.max(0.1, math.min(2, math.floor(windowSec * 10 + 0.5) / 10))
		stopTimer() -- inferred equivalent call

		practice:setWindow(v4.window)
		v6 = { kind = "ready", text = "", last = "Time window changed: progress restarted." }
		redraw() -- inferred equivalent call
	end

	local count3 = 0
	local function runSearch()
		v4.query = chordSearch.Text
		local search = ChordEngine.search(v4.query, 40)
		for _, v30 in ipairs(valuesByKey) do
			v30.btn.Visible = false
		end
		for i, v30 in ipairs(search) do
			local v31 = valuesByKey[i]
			if not v31 then
				v31 = UiKit.button({
					parent = searchResults,
					name = "Result" .. i,
					text = "",
					pos = UDim2.fromOffset((i - 1) * 96, 0),
					size = UDim2.fromOffset(92, v + 4),
					z = 28,
				})
				v31.btn.Activated:Connect(function() selectChord(v31.root, v31.typeId) end)
				valuesByKey[i] = v31
			end
			v31.root, v31.typeId = v30.root, v30.typeId
			v31.setText(ChordEngine.chord(v30.root, v30.typeId).symbol)
			v31.btn.Visible = true
		end
		searchResults.CanvasSize = UDim2.fromOffset(#search * 96, 0)
		drawBrowse()
		if v4.query ~= "" and #search == 0 then
			label12.Text = "No chord matches \"" .. v4.query .. "\"."
		end
	end
	chordSearch:GetPropertyChangedSignal("Text"):Connect(function()
		count3 += 1
		local previousCount = count3
		task.delay(0.15, function()
			if previousCount == count3 then runSearch() end
		end)
	end)

	local function fn()
		local expiry = practice:nextExpiry(os.clock())
		if not expiry then return end
		count += 1
		local previousCount = count
		task.delay(expiry + 0.02, function()
			if previousCount ~= count then return end
			if practice:expire(os.clock()) then
				v6 = {
					kind = "near",
					text = "Too slow",
					last = string.format("Play all notes within %.1f s.", v4.window),
				}
				drawTab()
				drawFeedback()
				drawMarks()
			end
			fn()
		end)
	end

	Play.onNote(function(key, p, _, p2, p3)
		if not chordsWindow.Visible or v4.view ~= "practice" or not (v5 and model) then return end
		if p3 then
			v6 = { kind = "near", text = "ALT is held", last = "Harmonics are not counted. Let go of ALT." }
			drawFeedback()
			return
		end
		local v30 = practice:onNote(key, p, p2, os.clock())
		if not v30 then return end
		local v31 = model.stringNumber[key]
		local kind = v30.kind
		v6 = {
			kind = if kind == "hit" or kind == "same" or kind == "oct"
				then "good"
				elseif kind == "wrong" then "bad"
				elseif kind == "near" or kind == "tone" then "near"
				else "info",

			text = v30.text,
			last = string.format("You played %s (string %s, fret %d)", v30.label, tostring(v31), p),
		}
		drawTab()
		drawFeedback()
		drawMarks()
		if kind == "wrong" or kind == "near" or kind == "tone" then
			flashBad(key, p, drawMarks)
		end
		if v4.mode == "strum" and not practice.complete then fn() end
	end)

	local scaleBtn = data.scaleBtn
	local parent = scaleBtn.Parent
	scaleBtn.Size = UDim2.new(0.5, -4, 1, 0)
	local button = VB_UI.button(parent, {
		name = "Chords",
		text = "Chords",
		icon = "grid",
		size = UDim2.new(0.5, -4, 1, 0),
		props = { Position = UDim2.new(0.5, 4, 0, 0) },
	})

	local function place() -- 3 equivalent calls inferred from this helper
		local scale = data.uiScale.Scale
		if scale <= 0 then return end
		local total = 44
		local v30 = panel.AbsolutePosition.Y - gui.AbsolutePosition.Y
		local v31 = v30 + (total - v2) * scale
		if v31 < 4 then total += (4 - v31) / scale end
		chordsWindow.Position = UDim2.new(0, data.side, 0, total)
	end
	panel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		if chordsWindow.Visible then
			place() -- inferred equivalent call
		end
	end)
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if chordsWindow.Visible then
			place() -- inferred equivalent call
		end
	end)

	local function setupChanged()
		if not chord then return end
		computeVoicings(v5 and v5.id or nil)
		if v5 then
			v6 = {
				kind = "near",
				text = "Set-up changed",
				last = "Voicings updated: " .. tuningText(),
			}
		else
			v6 = {
				kind = "near",
				text = "Set-up changed",
				last = "No voicing for " .. chord.symbol .. " in this set-up.",
			}
		end
	end

	chordsWindow:GetPropertyChangedSignal("Visible"):Connect(function()
		VB_Layout.setToolExtra("chords", chordsWindow.Visible and v2 - 44 or 0)
		VB_UI.setButton(button, {
			kind = chordsWindow.Visible and "primary" or "normal",
		})
		if chordsWindow.Visible then
			place() -- inferred equivalent call
			ensureModel() -- inferred equivalent call

			if flag then
				flag = false
				if chord then computeVoicings(nil) end
				v6 = { kind = "ready", text = "", last = "" }
			end

			redraw() -- inferred equivalent call
		else
			stopTimer() -- inferred equivalent call

			practice:reset()
			v6 = { kind = "ready", text = "", last = "" }
			chordSearch:ReleaseFocus()
			setMarks(nil)
		end
	end)

	local function refresh()
		if fretShift ~= State.fretShift then
			fretShift = State.fretShift
			drawMarks()
		end
		if ensureModel() then -- inferred equivalent call
			if chordsWindow.Visible then
				setupChanged()
				redraw() -- inferred equivalent call
			else
				flag = true
			end
		elseif chordsWindow.Visible and v4.view == "practice" then
			drawControls()
		end
	end

	v10.btn.Activated:Connect(function() chordsWindow.Visible = false end)
	v25.btn.Activated:Connect(function() chordsWindow.Visible = false end)
	v7.btn.Activated:Connect(function()
		stopTimer() -- inferred equivalent call
		practice:reset()
		v6 = { kind = "ready", text = "", last = "" }
		v4.view = "browse"
		redraw() -- inferred equivalent call
	end)
	v9.btn.Activated:Connect(function()
		resetPractice("Reset: play the notes again.") -- inferred equivalent call
		drawTab()
		drawFeedback()
		drawMarks()
	end)
	v8.btn.Activated:Connect(function()
		v4.anyOctave = not v4.anyOctave
		stopTimer() -- inferred equivalent call

		practice:setAnyOctave(v4.anyOctave)
		v6 = {
			kind = "ready",
			text = "",
			last = v4.anyOctave and "Any octave of a note now counts." or "Only the exact octave counts.",
		}
		redraw() -- inferred equivalent call
	end)
	v12.btn.Activated:Connect(function()
		setLevel("easy") -- inferred equivalent call
	end)
	v13.btn.Activated:Connect(function()
		setLevel("adv") -- inferred equivalent call
	end)
	v14.btn.Activated:Connect(function() selectVoicing(-1) end)
	v15.btn.Activated:Connect(function() selectVoicing(1) end)
	v16.btn.Activated:Connect(function()
		v4.tabView = "keys"
		drawControls()
		drawTab()
	end)
	v17.btn.Activated:Connect(function()
		v4.tabView = "tab"
		drawControls()
		drawTab()
	end)
	v18.btn.Activated:Connect(function() setMode("note") end)
	v19.btn.Activated:Connect(function() setMode("strum") end)
	v20.btn.Activated:Connect(function() setWindowSec(v4.window - 0.1) end)
	v21.btn.Activated:Connect(function() setWindowSec(v4.window + 0.1) end)
	for i, v30 in ipairs(v26) do
		v30.btn.Activated:Connect(function()
			v4.root = i - 1
			drawBrowse()
		end)
	end
	for i, v30 in ipairs(v27) do
		v30.btn.Activated:Connect(function()
			v4.cat = i
			if chordSearch.Text ~= "" then chordSearch.Text = "" end
			v4.query = ""
			drawBrowse()
		end)
		for j, kind in ipairs(ChordEngine.CATEGORIES[i].types) do
			local typeId = kind
			v29[i][j].btn.Activated:Connect(function() selectChord(v4.root, typeId) end)
		end
	end

	Theme.bind(function(p)
		chordSearch.BackgroundColor3 = VB_UI.color("Sunk")
		chordSearch.TextColor3 = VB_UI.color("Text")
		chordSearch.PlaceholderColor3 = VB_UI.color("Muted")
		uiStroke.Color = p.accent
		if chordsWindow.Visible then
			redraw() -- inferred equivalent call
		end
	end)

	return { win = chordsWindow, btn = button, refresh = refresh, close = function()
			chordsWindow.Visible = false
		end }
end

return ChordsUi