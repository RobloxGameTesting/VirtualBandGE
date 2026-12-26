local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local VB_Note = ReplicatedStorage:WaitForChild("VB_Note")

local _ = { START = 20, EVERY = 0.05, MAX = 16 }
local sendNote
local fn

local nows = {}
local v
local flag = false
local function flush(p)
	flag = false
	if not v then return end
	local v2 = v
	v = nil
	for i = 1, #v2, 16 do
		VB_Note:FireServer(table.move(v2, i, math.min(#v2, i + 16 - 1), 1, {}), nil, nil, p)
	end
end

function sendNote(p, p2, p3, p4, p5)
	local now = os.clock()
	nows[#nows + 1] = now
	while nows[1] and now - nows[1] > 1 do
		table.remove(nows, 1)
	end
	if v or #nows > 20 and ReplicatedStorage:GetAttribute("VB_NoteBatchOff") ~= true then
		v = v or {}
		v[#v + 1] = { p, p2, p3, p5 }
		if not flag then
			flag = true
			task.delay(0.05, flush, p4)
		end
	else
		VB_Note:FireServer(p, p2, p3, p4, p5)
	end
end

local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local VB_JamSync = require(ReplicatedStorage:WaitForChild("VB_JamSync"))

local KeyCode = Enum.KeyCode
local TUNINGS = State.TUNINGS

local Play = {}

local v2 = {
	KeyCode.Backquote,
	KeyCode.One,
	KeyCode.Two,
	KeyCode.Three,
	KeyCode.Four,
	KeyCode.Five,
	KeyCode.Six,
	KeyCode.Seven,
	KeyCode.Eight,
	KeyCode.Nine,
	KeyCode.Zero,
	KeyCode.Minus,
	KeyCode.Equals,
}
local codes = {
	KeyCode.Q,
	KeyCode.W,
	KeyCode.E,
	KeyCode.R,
	KeyCode.T,
	KeyCode.Y,
	KeyCode.U,
	KeyCode.I,
	KeyCode.O,
	KeyCode.P,
	KeyCode.LeftBracket,
	KeyCode.RightBracket,
	KeyCode.BackSlash,
}
local codes2 = {
	KeyCode.A,
	KeyCode.S,
	KeyCode.D,
	KeyCode.F,
	KeyCode.G,
	KeyCode.H,
	KeyCode.J,
	KeyCode.K,
	KeyCode.L,
	KeyCode.Semicolon,
	KeyCode.Quote,
	KeyCode.Semicolon,
	KeyCode.Quote,
}
local codes3 = {
	KeyCode.Z,
	KeyCode.X,
	KeyCode.C,
	KeyCode.V,
	KeyCode.B,
	KeyCode.N,
	KeyCode.M,
	KeyCode.Comma,
	KeyCode.Period,
	KeyCode.Slash,
	KeyCode.Comma,
	KeyCode.Period,
	KeyCode.Slash,
}
local v3 = { v2, codes, v2, codes, codes2, codes3 }

local valuesByKey = {}
local boundKeys = {}
local set = {}
for i = 1, 6 do
	for j = 1, 13 do
		local v4 = v3[i][j]
		local v5 = i <= 2 or i == 5 and j >= 12 or i == 6 and j >= 11
		valuesByKey[v4] = valuesByKey[v4] or {}
		valuesByKey[v4][v5] = { i, j - 1 }
		if not set[v4] then
			set[v4] = true
			boundKeys[#boundKeys + 1] = v4
		end
	end
end
for _, v4 in ipairs({
	KeyCode.Space,
	KeyCode.LeftShift,
	KeyCode.RightShift,
	KeyCode.LeftAlt,
	KeyCode.RightAlt,
	KeyCode.LeftControl,
	KeyCode.RightControl,
	KeyCode.CapsLock,
	KeyCode.Backspace,
}) do
	boundKeys[#boundKeys + 1] = v4
end
Play.keyMap = valuesByKey
Play.boundKeys = boundKeys
Play.lowBKeyMap = {}
for i, v4 in ipairs(v2) do
	Play.lowBKeyMap[v4] = { 7, i - 1 }
end

local phinKeyMap = {}
for i, v4 in ipairs({
	{ codes = codes, shiftFrom = 99 },
	{ codes = codes2, shiftFrom = 11 },
	{ codes = codes3, shiftFrom = 10 },
}) do
	for j = 0, 12 do
		local code = v4.codes[j + 1]
		phinKeyMap[code] = phinKeyMap[code] or {}
		phinKeyMap[code][v4.shiftFrom <= j] = { i, j }
	end
	for j = 13, 15 do
		local code = v4.codes[j - 12]
		phinKeyMap[code] = phinKeyMap[code] or {}
		phinKeyMap[code][true] = { i, j }
	end
end
Play.phinKeyMap = phinKeyMap
Play.PHIN_ROWS = 3
Play.PHIN_POSITIONS = 16

local VB_Phin = ReplicatedStorage:WaitForChild("VB_Phin", 15)
local phinProfile = VB_Phin and VB_Phin:WaitForChild("PhinProfile", 15)
local success, result = pcall(function() return phinProfile and require(phinProfile) end)
local phinProfile2 = success and result or nil

Play.PhinProfile = phinProfile2

local VB_Banjo = require(ReplicatedStorage:WaitForChild("VB_Banjo"))
Play.banjoKeyMap = {}

local v4 = { [3] = 1, [4] = 2, [5] = 3, [6] = 4, [1] = 5 }
for k, v5 in pairs(valuesByKey) do
	for k2, v6 in pairs(v5) do
		local v7 = v4[v6[1]]
		if v7 then
			Play.banjoKeyMap[k] = Play.banjoKeyMap[k] or {}
			Play.banjoKeyMap[k][k2] = { v7, v6[2] }
		end
	end
end

function Play.profile()
	return State.banjo and VB_Banjo or phinProfile2
end

function Play.phinTuning()
	local profile = Play.profile()
	if not profile then return nil end
	return profile.Tunings[State.phinTuningIdx] or profile.Tunings[1]
end

function Play.neckKind(): string
	return if State.banjo
		then "banjo"
		elseif State.phin and phinProfile2 then "phin"
		elseif State.instrument == "bass" then "bass"
		else "guitar"
end

function Play.phinNoteFor(p, p2)
	local phinTuning = Play.phinTuning()
	local v5 = State.banjo and VB_Shared.FRETS < p2
	local v6 = phinTuning and Play.profile().midiAt(p, v5 and p2 - 12 or p2, phinTuning.Id)
	if not v6 then return nil end
	if v5 then v6 += 12 end
	v6 += State.capo + (State.octaveUp and 12 or 0)
	while VB_Shared.PHIN_HIGH < v6 do
		v6 -= 12
	end
	while v6 < 48 do
		v6 += 12
	end
	return v6
end

function Play.noteFor(key, lastFret, p)
	if State.phin then return Play.phinNoteFor(key, lastFret) or VB_Shared.LOW end
	local isBass = State.instrument == "bass"
	local v5 = isBass and VB_Shared.BASS.STRINGS[key] or VB_Shared.STRINGS[key] or key == 7 and VB_Shared.GUITAR7_LOW_B
	local low = VB_Shared.LOW
	local high = VB_Shared.HIGH
	if isBass then
		low = VB_Shared.BASS.LOW
		high = VB_Shared.BASS.HIGH
	end
	local v6 = key
	local v7 = key
	if isBass then
		v6 = VB_Shared.BASS.TUNE_ROW[key] or key + 2
		v7 = VB_Shared.BASS.uiFromRow(State.bassStrings or 4, key) or key + 2
	end
	local v8 = v5
		+ TUNINGS[State.tuningIdx].off[v6]
		+ (State.stringTune[v7] or 0)
		+ State.capo
		+ lastFret
		+ (if State.octaveUp then 12 else 0)
	if State.held.harm and not p then v8 += 19 end
	while high < v8 do
		v8 -= 12
	end

	while v8 < low do
		v8 += 12
	end
	return v8
end

function Play.openMidi(key)
	if State.phin then return Play.phinNoteFor(key, 0) or VB_Shared.LOW end
	if State.instrument == "bass" then
		local rowFromUi = VB_Shared.BASS.rowFromUi(State.bassStrings or 4, key)
		if not rowFromUi then return VB_Shared.BASS.STRINGS[1] end
		return VB_Shared.BASS.STRINGS[rowFromUi]
			+ TUNINGS[State.tuningIdx].off[VB_Shared.BASS.TUNE_ROW[rowFromUi]]
			+ State.stringTune[key]
	end
	return (VB_Shared.STRINGS[key] or key == 7 and VB_Shared.GUITAR7_LOW_B)
		+ TUNINGS[State.tuningIdx].off[key]
		+ (State.stringTune[key] or 0)
end

function Play.canTune(key, p): boolean
	if State.phin then return false end
	if math.abs(State.stringTune[key] + p) > State.STRING_TUNE_MAX then return false end
	local low = VB_Shared.LOW
	local high = VB_Shared.HIGH
	if State.instrument == "bass" then
		low = VB_Shared.BASS.LOW
		high = VB_Shared.BASS.HIGH
	end
	local v5 = Play.openMidi(key) + p
	return low <= v5 and v5 <= high
end

function Play.tuneString(key, p): boolean
	if not Play.canTune(key, p) then return false end
	State.stringTune[key] += p
	State.changed()
	return true
end

function Play.resetStringTune()
	State.stringTune = { 0, 0, 0, 0, 0, 0, 0 }
	State.changed()
end

local entries = {}
function Play.onNote(p)
	entries[#entries + 1] = p
	return function()
		for i, v5 in ipairs(entries) do
			if v5 == p then
				table.remove(entries, i)
				break
			end
		end
	end
end

Play.holding = {}
Play.noteAt = 0

local holdEntries = {}
local function rememberStrike(uiRow, lastFret, holdKey, mute)
	local now = os.clock()
	local index = 1
	while index <= #holdEntries do
		if now - holdEntries[index].t > 0.07 then
			table.remove(holdEntries, index)
		else
			index += 1
		end
	end
	holdEntries[#holdEntries + 1] = { t = now, uiRow = uiRow, fret = lastFret, holdKey = holdKey, muted = mute == true }
end

function Play.strike(p, lastFret, holdKey)
	local held = State.held
	local v5 = VB_Shared.FRETS < lastFret and (not State.phin or State.banjo) and lastFret - 12 or lastFret
	if holdKey then Play.holding[holdKey] = true end
	Play.noteAt = os.clock()
	if State.phin then
		local profile = Play.profile()
		if p < 1 or profile.StringCount < p or lastFret < 0 or profile.PositionCount <= v5 then
			return
		end
		local phinNoteFor = Play.phinNoteFor(p, lastFret)
		if not phinNoteFor then return end
		local mute = held.mute or State.mutedKeys[(State.banjo and "j" or "p") .. p .. ":" .. lastFret] or false
		rememberStrike(p, lastFret, holdKey, mute)
		local v6 = (mute and 1 or 0)
			+ (held.vib and 2 or 0)
			+ (State.ringOn and 4 or 0)
			+ p * 8
			+ VB_Shared.toneBits(State.toneFor())
			+ v5 * 2048
		Play.lastRow = p
		Play.lastUiRow = p
		Play.lastFret = lastFret
		Audio.play(phinNoteFor, v6, "me" .. p, nil, nil, nil, holdKey)
		sendNote(phinNoteFor, workspace:GetServerTimeNow(), v6, VB_JamSync.myLag())
		State.hook("flash", p, lastFret)
		if VB_SheetsBus.note then VB_SheetsBus.note(phinNoteFor, v6) end
		if entries[1] then
			for _, callback in ipairs(entries) do
				pcall(callback, p, lastFret, phinNoteFor, phinNoteFor, false)
			end
		end
		return
	end
	local isBass = State.instrument == "bass"
	local lastRow = p
	if isBass then
		lastRow = VB_Shared.BASS.rowFromUi(State.bassStrings or 4, p)
		if not lastRow then return end
	end
	if not isBass and (lastRow < 1 or (State.guitarStrings or 6) < lastRow) then return end
	local noteFor = Play.noteFor(lastRow, lastFret)
	local mute = held.mute or State.mutedKeys[p .. ":" .. lastFret] or false
	rememberStrike(p, lastFret, holdKey, mute)
	local v6 = (mute and 1 or 0)
		+ (held.vib and 2 or 0)
		+ (State.ringOn and 4 or 0)
		+ lastRow * 8
		+ VB_Shared.toneBits(State.toneFor())
		+ (held.harm and 512 or 0)
		+ v5 * 2048
		+ (if isBass then 32768 else 0)
	Play.lastRow = lastRow
	Play.lastUiRow = p
	Play.lastFret = lastFret
	Audio.play(noteFor, v6, "me" .. lastRow, nil, nil, nil, holdKey)
	sendNote(noteFor, workspace:GetServerTimeNow(), v6, VB_JamSync.myLag())
	State.hook("flash", p, lastFret)
	local VB_LocalNote = game:GetService("ReplicatedStorage"):FindFirstChild("VB_LocalNote")
	if VB_LocalNote then VB_LocalNote:Fire() end
	if VB_SheetsBus.note then VB_SheetsBus.note(noteFor, v6) end
	if fn then fn(noteFor, v6, holdKey) end
	if entries[1] then
		local noteFor2 = Play.noteFor(lastRow, lastFret, true)
		for _, callback in ipairs(entries) do
			pcall(callback, p, lastFret, noteFor, noteFor2, held.harm == true)
		end
	end
end

local VB_NoteRelease = ReplicatedStorage:WaitForChild("VB_NoteRelease", 10)
function Audio.onOwnRelease(p)
	if VB_NoteRelease then
		VB_NoteRelease:FireServer(p, workspace:GetServerTimeNow(), VB_JamSync.myLag())
	end
end
function Play.release(key)
	if key then
		Play.holding[key] = nil
		Audio.release(key)
	end
end

function Play.setHeld(key, p, value)
	if key == "harm" and State.banjo then
		if p then
			Play.strike(5, 0, "drone")
			return
		end
		Play.release("drone")
		return
	end
	State.held[key] = p
	if key == "vib" then Audio.setVibrato(p == true) end
	if key == "mute" and p then
		local v5
		if not value then
			local now = os.clock()
			for _, v6 in ipairs(holdEntries) do
				if not v6.muted and now - v6.t <= 0.07 then
					v5 = v5 or {}
					v5[#v5 + 1] = v6
				end
			end
		end
		Audio.dampOwner("me", if v5 then 0.02 else nil)
		sendNote(VB_Shared.LOW, workspace:GetServerTimeNow(), 1024, VB_JamSync.myLag())
		if VB_SheetsBus.note then VB_SheetsBus.note(VB_Shared.LOW, 1024) end
		if v5 then
			holdEntries = {}
			for _, v6 in ipairs(v5) do
				Play.strike(v6.uiRow, v6.fret, v6.holdKey)
			end
		end
	end
	State.hook("refreshUI")
end

function Play.toggleOctave()
	if State.hook("slideJump") then return end
	State.octaveUp = not State.octaveUp
	State.hook("refreshUI")
end

local Players = game:GetService("Players")
local pedalsById = {}
for _, pedal in ipairs(State.PEDALS) do
	pedalsById[pedal.id] = pedal
end
local function usable(key) -- 4 equivalent calls inferred from this helper
	local v5 = pedalsById[key]
	return v5 ~= nil and State.usable(v5)
end
local function on(key) -- 3 equivalent calls inferred from this helper
	return usable(key) and State.pedalOn[key] == true -- inferred equivalent call
end
local function knob(key, key2) -- 6 equivalent calls inferred from this helper
	local param = pedalsById[key].params[key2]
	return param and State.pv(param) or 0
end
local function holdingGuitar(): boolean
	local character = Players.LocalPlayer.Character
	if not character then return false end
	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("VB_Guitar") then return true end
	end
	return false
end

local v5 = 0
local function gateCheck(p)
	if v5 ~= p or not on("gate") or next(Play.holding) ~= nil then -- inferred equivalent call
		return
	end
	Audio.dampOwner("me", knob("gate", 2)) -- inferred equivalent call
	sendNote(VB_Shared.LOW, workspace:GetServerTimeNow(), 1024, VB_JamSync.myLag())
end

local lastValue = false

local _ = {
	MAX_NOTES = 200,
	MAX_FREE = 30,
	MIN_LEN = 0.3,
	DOUBLE_TAP = 0.4,
	HOLD = 1.2,
	TAG = 65,
}
local looper = {
	state = "empty",
	layers = {},
	idx = {},
	redo = nil,
	cur = nil,
	len = 0,
	start = 0,
	t0 = 0,
	group = 0,
	full = false,
	msg = nil,
}
State.looper = looper
local function now() -- 15 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end
local function count() -- 2 equivalent calls inferred from this helper
	local v6 = looper.cur and #looper.cur or 0
	for _, layer in ipairs(looper.layers) do
		v6 += #layer.notes
	end
	return v6
end
local function mode(): string -- 2 equivalent calls inferred from this helper
	local v6 = pedalsById.looper and pedalsById.looper.params[3] and pedalsById.looper.params[3].v or 0
	return if v6 < 0.34 then "free" elseif v6 < 0.67 then "bars" else "sync"
end
Play.looperMode = mode
local function grid()
	local success2, result2 = pcall(function()
		return VB_SheetsBus.metronomeGrid and VB_SheetsBus.metronomeGrid()
	end)
	if
		success2
		and type(result2) == "table"
		and type(result2.bpm) == "number"
		and result2.bpm > 0
		and type(result2.start) == "number"
	then
		return result2
	end
	return nil
end

local function beatInfo() -- 2 equivalent calls inferred from this helper
	local v6 = grid()
	if v6 then return v6.bpm, v6.beats or 4, v6.start end
	return math.floor(knob("looper", 4) + 0.5), 4, nil -- inferred equivalent call
end
local v6 = {}
for i = 1, 2 do
	local VB_LooperClick = Instance.new("Sound")
	VB_LooperClick.Name = "VB_LooperClick"
	VB_LooperClick.SoundId = "rbxassetid://106127155741993"
	local playbackSpeed = if i == 1 then 1.35 else 1
	local volume = if i == 1 then 1 else 0.7
	VB_LooperClick.PlaybackSpeed = playbackSpeed
	VB_LooperClick.Volume = volume
	VB_LooperClick.Parent = game:GetService("SoundService")
	v6[i] = VB_LooperClick
end
local function seek(key, p) -- 3 equivalent calls inferred from this helper
	local notes = looper.layers[key].notes
	local index = 1
	while index <= #notes and notes[index].t <= p do
		index += 1
	end
	looper.idx[key] = index
end
local function closeLayer(value)
	if looper.cur and #looper.cur > 0 then
		table.sort(looper.cur, function(a, b): boolean return a.t < b.t end)
		looper.layers[#looper.layers + 1] = { notes = looper.cur, g = looper.group }
		looper.redo = nil
		seek(#looper.layers, value or -1) -- inferred equivalent call
	end
	looper.cur = nil
end
local function startPlay(start) -- 2 equivalent calls inferred from this helper
	looper.start = start
	looper.state = "play"
	for i = 1, #looper.layers do
		looper.idx[i] = 1
	end
end
local function clear() -- 6 equivalent calls inferred from this helper
	looper.state = "empty"
	looper.layers = {}
	looper.idx = {}
	looper.redo = nil
	looper.cur = nil
	looper.len = 0
	looper.full = false
end
local function startRec()
	if State.pedalOn.looper ~= true and State.pedalCount() >= State.MAX_PEDALS then
		looper.msg, looper.msgAt = "MAX " .. State.MAX_PEDALS, os.clock()
	else
		clear() -- inferred equivalent call

		local bpm, beats, v7 = beatInfo() -- inferred equivalent call
		local v8 = beats * 60 / bpm
		local bars = math.floor(knob("looper", 5) + 0.5) -- inferred equivalent call
		local click = v7 == nil
		local lastClick = -bars * beats - 1
		looper.bpm = bpm
		looper.beats = beats
		looper.bars = bars
		looper.click = click
		looper.lastClick = lastClick
		looper.group = 1
		looper.cur = {}
		if bars == 0 then
			local t0 = now() -- inferred equivalent call
			looper.state = "rec"
			looper.t0 = t0
			if v7 == nil then looper.click = false end
		else
			local t0 = now() + bars * v8 + 0.05 -- inferred equivalent call
			looper.state = "count"
			looper.t0 = t0
			if v7 then
				looper.t0 = v7 + math.ceil((now() + bars * v8 * 0.6 - v7) / v8) * v8 -- inferred equivalent call
			end
		end

		looper.len = mode() == "bars" and math.floor(knob("looper", 1) + 0.5) * v8 or 0 -- inferred equivalent call
	end
end
local function endRec()
	local v7 = now() -- inferred equivalent call
	if looper.len == 0 then
		local len = v7 - looper.t0
		local v8 = false

		if mode() == "sync" then -- inferred equivalent call
			v8 = grid() or { bpm = looper.bpm, start = looper.t0 }
		end
		if v8 then
			local v9 = 60 / v8.bpm
			local t0 = v8.start + math.floor((looper.t0 - v8.start) / v9 + 0.5) * v9
			for _, v10 in ipairs(looper.cur) do
				v10.t = math.max(0, v10.t + (looper.t0 - t0))
			end
			len = math.max(1, math.floor((v7 - t0) / v9 + 0.5)) * v9
			looper.t0 = t0
		end
		looper.len = len
	elseif v7 < looper.t0 + looper.len - 0.25 then
		local v8 = looper.beats * 60 / looper.bpm
		looper.len = math.clamp(math.floor((v7 - looper.t0) / v8 + 0.5), 1, 8) * v8
	end
	for i = #looper.cur, 1, -1 do
		if looper.cur[i].t >= looper.len then table.remove(looper.cur, i) end
	end
	if looper.len < 0.3 or #looper.cur == 0 then
		clear() -- inferred equivalent call
		return
	end
	closeLayer()
	startPlay(looper.t0 + looper.len) -- inferred equivalent call
	if now() > looper.start + 0.05 then -- inferred equivalent call
		for i = 1, #looper.layers do
			seek(i, now() - looper.start - 0.05) -- inferred equivalent call
		end
	end
end
local function pos() -- 5 equivalent calls inferred from this helper
	return (now() - looper.start) % looper.len -- inferred equivalent call
end
local function tap()
	local state = looper.state
	if state == "empty" then
		startRec()
	elseif state == "count" then
		clear() -- inferred equivalent call
	elseif state == "rec" then
		endRec()
	elseif state == "play" then
		local now2 = os.clock()
		looper.state = "dub"
		looper.cur = {}
		looper.dubAt = now2
		looper.group += 1
	elseif state == "dub" then
		closeLayer(pos()) -- inferred equivalent call
		looper.state = "play"
	elseif state == "stop" then
		startPlay(now()) -- inferred equivalent call
	end
end
local function stop()
	if looper.state == "count" then
		clear() -- inferred equivalent call
		return
	end
	if looper.state == "rec" then endRec() end
	if looper.state == "dub" then
		if looper.dubAt and os.clock() - looper.dubAt < 0.5 then looper.cur = nil end
		closeLayer(pos()) -- inferred equivalent call
		looper.state = "play"
	end
	if looper.state == "play" then looper.state = "stop" end
end
local function undo()
	if looper.state == "dub" then
		closeLayer(pos()) -- inferred equivalent call
		looper.state = "play"
	end
	local layer = looper.layers[#looper.layers]
	if layer and layer.g > 1 then
		local g = layer.g
		local redo = {}
		while looper.layers[#looper.layers] and looper.layers[#looper.layers].g == g do
			table.insert(redo, 1, table.remove(looper.layers))
			looper.idx[#looper.layers + 1] = nil
		end
		looper.redo = redo
		looper.full = count() >= 200 -- inferred equivalent call
	elseif looper.redo then
		local v7 = looper.state == "play" and pos() or -1 -- inferred equivalent call
		for _, v8 in ipairs(looper.redo) do
			looper.layers[#looper.layers + 1] = v8
			seek(#looper.layers, v7) -- inferred equivalent call
		end
		looper.redo = nil
	end
end
local function hold() -- 1 equivalent call inferred from this helper
	if looper.state == "stop" or looper.state == "count" then
		clear() -- inferred equivalent call
	elseif looper.state ~= "empty" then
		undo()
	end
end
function Play.looperDo(p)
	if not usable("looper") then -- inferred equivalent call
		return
	elseif p == "tap" then
		tap()
	elseif p == "stop" then
		stop()
	elseif p == "undo" then
		undo()
	elseif p == "clear" then
		clear() -- inferred equivalent call
	end
end
local lastTime
local flag2 = false
local v7 = 0
function State.hooks.looperPress()
	if not usable("looper") then -- inferred equivalent call
		return
	end
	local now2 = os.clock()
	lastTime = now2
	flag2 = false
	task.delay(1.2, function()
		if lastTime == now2 then
			flag2 = true
			hold() -- inferred equivalent call
		end
	end)
end
function State.hooks.looperRelease()
	if not lastTime then return end
	lastTime = nil
	if flag2 then return end
	local now2 = os.clock()
	if now2 - v7 < 0.4 then
		v7 = 0
		stop()
	else
		v7 = now2
		tap()
	end
end
State.hooks.looperButton = Play.looperDo
function Play.looperState()
	return looper.state
end

local nows2 = {}
function State.hooks.looperTempoTap()
	if looper.state ~= "empty" and looper.state ~= "count" then return end
	local now2 = os.clock()
	if #nows2 > 0 and now2 - nows2[#nows2] > 2 then table.clear(nows2) end
	nows2[#nows2 + 1] = now2
	if #nows2 > 5 then table.remove(nows2, 1) end
	if #nows2 >= 2 then
		local param = pedalsById.looper.params[4]
		local value = 60 / ((now2 - nows2[1]) / (#nows2 - 1))
		local PedalBoard = require(script.Parent.PedalBoard)
		if param.ui then
			PedalBoard.setKnob(pedalsById.looper, param, param.ui, (value - param.min) / (param.max - param.min))
		end
	end
end

function State.looperView()
	local state = looper.state
	local v8 = now() -- inferred equivalent call
	local bpm = looper.bpm
	local v9 = looper.beats
	local v10 = state ~= "empty" and bpm
	if not v10 then
		v10, v9 = beatInfo() -- inferred equivalent call
	end
	local v11 = 60 / v10
	local v12 = {
		state = state,
		title = "READY",
		line = v10 .. " BPM   tap = tempo",
		part = 0,
		beatOn = false,
		count = nil,
	}
	local function barBeat(p) -- 1 equivalent call inferred from this helper
		return math.floor(p / (v11 * v9)) + 1, math.floor(p / v11) % v9 + 1
	end
	if state == "count" then
		local v13 = math.max(0, looper.t0 - v8)
		v12.count = math.clamp(math.ceil(v13 / v11), 1, looper.bars * v9)
		v12.beatOn = v13 / v11 % 1 > 0.5
		v12.title = "GET READY " .. v12.count
		v12.line = "recording starts at 0"
		v12.part = 1 - math.min(1, v13 / (v11 * v9))
	elseif state == "rec" then
		local v13 = math.max(0, v8 - looper.t0)
		local v14, v15 = barBeat(v13) -- inferred equivalent call

		v12.title = "REC"
		v12.beatOn = v13 / v11 % 1 < 0.5
		if looper.len > 0 then
			local title = "REC  BAR " .. v14
			local formatted = ("bar %d of %d   beat %d"):format(v14, math.floor(looper.len / (v11 * v9) + 0.5), v15)
			local part = math.min(1, v13 / looper.len)
			v12.title = title
			v12.line = formatted
			v12.part = part
		else
			v12.line, v12.part = ("%.1f s   tap = play"):format(v13), v13 % (v11 * v9) / (v11 * v9)
		end
	elseif (state == "play" or state == "dub") and looper.len > 0 then
		local v13 = (v8 - looper.start) % looper.len
		local maxG = 0
		for _, layer in ipairs(looper.layers) do
			maxG = math.max(maxG, layer.g)
		end
		v12.title = state == "dub" and "ADDING" or "PLAY"
		v12.line = ("%.1f s   layers %d"):format(looper.len, maxG)
		v12.part, v12.beatOn = v13 / looper.len, v13 / v11 % 1 < 0.5
	elseif state == "stop" then
		v12.title = "STOPPED"
		v12.line = "tap = play   hold = clear"
	end
	if looper.full then v12.line = "FULL" end
	return v12
end

local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.KeyCode ~= KeyCode.Return or not holdingGuitar() then return end
	State.hook("looperPress")
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == KeyCode.Return then State.hook("looperRelease") end
end)

fn = function(noteFor, fx, _)
	local now2 = os.clock()
	v5 = now2
	if on("gate") then -- inferred equivalent call
		task.delay(knob("gate", 1), gateCheck, now2) -- inferred equivalent call
	end
	local v8 = looper.state == "count" and looper.cur and looper.t0 - now() < 0.15 -- inferred equivalent call
	if (looper.state == "rec" or looper.state == "dub" or v8) and looper.cur then
		if count() >= 200 then -- inferred equivalent call
			looper.full = true
		else
			local v9 = looper.state == "dub" and pos() or math.max(0, now() - looper.t0) -- inferred equivalent call
			looper.cur[#looper.cur + 1] = { t = v9, midi = noteFor, fx = fx }
		end
	end
end

local function playLoopNote(note, p, vol)
	if vol <= 0.01 then return end
	Audio.play(note.midi, note.fx, "me" .. bit32.band(bit32.rshift(note.fx, 3), 7), nil, {
		vol = vol,
		shift = 0,
		loopReplay = true,
		tag = 65,
	})
	sendNote(note.midi, p, note.fx, VB_JamSync.myLag(), vol)
end

task.spawn(function()
	while true do
		task.wait()
		local v8 = on("freeze") and holdingGuitar() -- inferred equivalent call
		if v8 ~= lastValue then
			lastValue = v8
			local freezeKnobs = Audio.freezeKnobs(nil)
			if v8 then
				Audio.freezeCapture("me", freezeKnobs)
			else
				Audio.freezeRelease("me", freezeKnobs.decay)
			end
		end

		local isCount = looper.state == "count"
			or looper.state == "rec"
			or looper.state == "play"
			or looper.state == "dub"
		if looper.state == "count" and now() >= looper.t0 then -- inferred equivalent call
			looper.state = "rec"
		end
		if looper.click and (looper.state == "count" or looper.state == "rec") then
			local v9 = 60 / looper.bpm
			local lastClick = math.floor((now() - looper.t0) / v9 + 0.02) -- inferred equivalent call
			if lastClick ~= looper.lastClick then
				looper.lastClick = lastClick
				local v10 = v6[if lastClick % looper.beats == 0 then 1 else 2]
				v10.TimePosition = 0
				v10:Play()
			end
		end
		if isCount and not (usable("looper") and holdingGuitar()) then -- inferred equivalent call
			stop()
		end
		if looper.state == "rec" then
			local v9 = now() - looper.t0 -- inferred equivalent call
			if looper.len > 0 and looper.len <= v9 or looper.len == 0 and v9 >= 30 then
				if looper.len == 0 then looper.len = 30 end
				endRec()
			end
		end
		if (looper.state == "play" or looper.state == "dub") and looper.len > 0 then
			local v9 = now() -- inferred equivalent call
			if v9 - looper.start >= looper.len then
				looper.start += math.floor((v9 - looper.start) / looper.len) * looper.len
				if looper.state == "dub" then
					closeLayer()
					looper.cur = {}
				end
				for i = 1, #looper.layers do
					looper.idx[i] = 1
				end
			end
			local v10 = v9 - looper.start
			if v10 >= 0 then
				local vol = knob("looper", 2) -- inferred equivalent call

				for i, layer in ipairs(looper.layers) do
					local index = looper.idx[i] or 1
					while index <= #layer.notes and layer.notes[index].t <= v10 do
						local note = layer.notes[index]
						index += 1
						playLoopNote(note, looper.start + note.t, vol)
					end
					looper.idx[i] = index
				end
			end
		end

		local isCount2 = looper.state == "count"
			or looper.state == "rec"
			or looper.state == "play"
			or looper.state == "dub"
		if isCount2 and State.pedalOn.looper ~= true and State.pedalCount() >= State.MAX_PEDALS then
			looper.msg, looper.msgAt = "MAX " .. State.MAX_PEDALS, os.clock()
			stop()
			isCount2 = false
		end
		if (State.pedalOn.looper == true) ~= isCount2 then
			State.pedalOn.looper = isCount2 or nil
			Audio.applyPedals()
			State.hook("refreshUI")
		end
	end
end)

return Play