local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_SheetsShared = require(ReplicatedStorage:WaitForChild("VB_SheetsShared"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local parent = script.Parent.Parent
local VB_Client = parent:WaitForChild("VB_Client")
local State = require(VB_Client:WaitForChild("State"))
local Audio = require(VB_Client:WaitForChild("Audio"))
local Remote = require(VB_Client:WaitForChild("Remote"))
local Play = require(VB_Client:WaitForChild("Play"))

local CollectionService = game:GetService("CollectionService")
local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))
local VB_PianoClient = parent:WaitForChild("VB_PianoClient", 15)
local PianoAudio = VB_PianoClient and require(VB_PianoClient:WaitForChild("PianoAudio"))
local PianoAnim = VB_PianoClient and require(VB_PianoClient:WaitForChild("PianoAnim"))

local LocalPlayer = Players.LocalPlayer
local VB_SheetsRemote = ReplicatedStorage:WaitForChild("VB_SheetsRemote")

local SheetPlayer = {}
SheetPlayer.onChange = nil
SheetPlayer.SPEEDS = { 0.5, 0.75, 1 }

SheetPlayer.WINDOWS = { { name = "RELAXED", ms = 900 }, { name = "NORMAL", ms = 500 }, { name = "STRICT", ms = 250 } }
SheetPlayer.windowIdx = if game:GetService("UserInputService").TouchEnabled then 1 else 2

local function changed() -- 23 equivalent calls inferred from this helper
	if SheetPlayer.onChange then task.defer(SheetPlayer.onChange) end
end

function SheetPlayer.invoke(p)
	local success, result = pcall(function() return VB_SheetsRemote:InvokeServer(p) end)
	if not success or type(result) ~= "table" then
		return { ok = false, message = "Could not reach the server. Please try again." }
	end
	return result
end

local function kitOfPlayer(player) -- 2 equivalent calls inferred from this helper
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local seatPart = humanoid and humanoid.SeatPart
	local parent2 = seatPart and seatPart.Parent and seatPart.Parent.Parent
	return parent2 and parent2:IsA("Model") and parent2 or nil
end

local function pianoOfPlayer(player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local seatPart = humanoid and humanoid.SeatPart
	local seatPartModel = seatPart and seatPart:FindFirstAncestorWhichIsA("Model")
	while seatPartModel do
		if CollectionService:HasTag(seatPartModel, VB_Piano.TAG) then return seatPartModel end
		seatPartModel = seatPartModel:FindFirstAncestorWhichIsA("Model")
	end
	return nil
end
function SheetPlayer.heldPiano()
	return pianoOfPlayer(LocalPlayer)
end

function SheetPlayer.pianoToneIndex(p)
	return VB_Piano.toneNumber(p)
end
local function pianoToneId(kit) -- 1 equivalent call inferred from this helper
	return VB_Piano.toneFromNumber(kit)
end

function SheetPlayer.heldInstrument(): nil | number
	if pianoOfPlayer(LocalPlayer) then return 4 end
	if VB_SheetsBus.drumKit and VB_SheetsBus.drumKit() then return 3 end
	local character = LocalPlayer.Character
	if character then
		for _, tool in ipairs(character:GetChildren()) do
			if tool:IsA("Tool") and tool:GetAttribute("VB_Guitar") then
				return if tool:GetAttribute("VB_Instrument") == "bass" then 2 else 1
			end
		end
	end
	return nil
end

function SheetPlayer.needMessage(instrument): string
	if instrument == 3 then return "Sit at a drum kit first." end
	if instrument == 4 then return "Sit at a keyboard first." end
	return ("Equip your %s first."):format(VB_SheetsShared.INSTRUMENT_NAMES[instrument] or "instrument")
end

local v = {}
local entries = {}
local v2 = {}

function SheetPlayer.forget(key)
	v[key] = nil
	for i = #entries, 1, -1 do
		if entries[i] == key then table.remove(entries, i) end
	end
end

function SheetPlayer.fetch(id, p)
	local v3 = v[id]
	if v3 then
		if p then return v3 end
		local result = SheetPlayer.invoke({ action = "Check", id = id })
		if result.ok then return v3 end
		if result.gone then SheetPlayer.forget(id) end
		return nil, result.message, result.gone == true
	else
		while v2[id] do
			task.wait(0.05)
		end
		if v[id] then return v[id] end
		v2[id] = true
		local result = SheetPlayer.invoke({ action = "GetData", id = id })
		v2[id] = nil
		if not result.ok then
			if result.gone then SheetPlayer.forget(id) end
			return nil, result.message, result.gone == true
		else
			local decoded, v4 = VB_SheetsShared.decode(VB_SheetsShared.b64decode(result.data))
			if not decoded then return nil, v4 or "That recording is damaged." end
			local ok, err = VB_SheetsShared.validate(decoded)
			if not ok then return nil, err end
			decoded.kit = result.kit or decoded.kit
			local v5 = { rec = decoded, meta = result.meta }
			v[id] = v5
			entries[#entries + 1] = id
			if #entries > 10 then v[table.remove(entries, 1)] = nil end
			return v5
		end
	end
end
local v3 = {}
local heartbeatConnection
local ensureConn
local v4 = {}

local function kitIdxOf(p) -- 4 equivalent calls inferred from this helper
	return VB_Drums.KIT_ORDER[p.kit] and p.kit or 1
end

local function setLight(data, light)
	local v5 = data.kind == "pad" and "d" .. data.pad
		or data.kind == "piano" and "p" .. data.key
		or ("g%d:%d"):format(data.row, data.fret)
	local v6 = (v4[v5] or 0) + (if light then 1 else -1)
	if v6 < 0 then v6 = 0 end
	v4[v5] = v6 > 0 and v6 or nil
	if light and v6 == 1 or not light and v6 == 0 then
		if data.kind == "pad" then
			if VB_SheetsBus.drumGuide then VB_SheetsBus.drumGuide(data.pad, light) end
		elseif data.kind == "piano" then
			if VB_SheetsBus.pianoGuide then VB_SheetsBus.pianoGuide(data.key, light) end
		else
			State.hook("guide", data.row, data.fret, light)
		end
	end
end

local function clearLights(p)
	if p.lit then
		for _, v5 in ipairs(p.lit) do
			setLight(v5, false)
		end
		p.lit = {}
	end
end

local function findKey(p, key, p2)
	local v5 = p == 2
	local v6 = bit32.band(bit32.rshift(p2, 3), 7)
	local v7 = bit32.band(bit32.rshift(p2, 11), 15)
	local bassStrings = State.bassStrings or 4
	local function uiOf(p3) -- 2 equivalent calls inferred from this helper
		return v5 and (VB_Shared.BASS.uiFromRow(bassStrings, p3) or math.clamp(p3 + 2, 3, 6)) or p3
	end
	if (State.instrument == "bass") ~= v5 then
		return uiOf(v6), v7 -- inferred equivalent call
	end
	local v8 = bit32.band(p2, 512) ~= 0
	local v9, v10, v11
	for i = 1, v5 and bassStrings or 6 do
		for j = 0, 12 do
			local success, result = pcall(Play.noteFor, i, j, true)
			if success and v8 then
				result += 19
				while (v5 and VB_Shared.BASS.HIGH or VB_Shared.HIGH) < result do
					result -= 12
				end
			end

			if not (success and result == key) then
				continue
			end

			local v12 = if i == v6 and j == v7 then 0 else j + 1
			if not v11 or v12 < v11 then
				v9 = i
				v10 = j
				v11 = v12
			end
		end
	end

	if not v9 then return nil end
	return uiOf(v9), v10 -- inferred equivalent call
end

local function pianoEvent(state, p, p2)
	if not PianoAudio then return end
	if p.a == 0 then
		PianoAudio.pedal(state, p.b == 1)
		if state ~= PianoAudio.PREVIEW and PianoAnim then PianoAnim.pedal(state, p.b == 1) end
		return
	end
	local a = math.clamp(p.a, VB_Piano.FIRST_KEY, VB_Piano.LAST_KEY)
	if p.b > 0 then
		PianoAudio.noteOn(state, a, p.a, p.b / 127)
		if state ~= PianoAudio.PREVIEW and PianoAnim then PianoAnim.keyDown(state, a) end
		if p2 and VB_SheetsBus.pianoShow then VB_SheetsBus.pianoShow(a, true) end
	else
		PianoAudio.noteOff(state, a)
		if state ~= PianoAudio.PREVIEW and PianoAnim then PianoAnim.keyUp(state, a) end
		if p2 and VB_SheetsBus.pianoShow then VB_SheetsBus.pianoShow(a, false) end
	end
end

local function pianoQuiet(data)
	if not PianoAudio or data.rec.instrument ~= 4 then return end
	if data.preview then
		PianoAudio.allOff(PianoAudio.PREVIEW)
		return
	end
	local piano = data.piano
	if piano and piano.Parent then
		PianoAudio.allOff(piano)
		if PianoAnim then PianoAnim.allUp(piano) end
		local v5 = piano:GetAttribute("Sustain") == true
		if data.own then
			local v6 = VB_SheetsBus.pianoState and VB_SheetsBus.pianoState()
			if v6 then v5 = v6.sustain end
		end
		PianoAudio.pedal(piano, v5)
		if PianoAnim then PianoAnim.pedal(piano, v5) end
	end
	if data.own and VB_SheetsBus.pianoShowClear then VB_SheetsBus.pianoShowClear() end
end

local function playPreview(rec, p)
	if rec.instrument == 4 then
		pianoEvent(PianoAudio and PianoAudio.PREVIEW, p, false)
		return
	end
	if rec.instrument == 3 then
		if VB_SheetsBus.drumPreview then
			VB_SheetsBus.drumPreview(p.a, kitIdxOf(rec), p.b > 0 and p.b or nil) -- inferred equivalent call
		end
		return
	end
	local b = p.b
	if b == 1024 then
		Audio.dampOwner("pv")
		return
	end

	Audio.play(p.a, b, "pv" .. bit32.band(bit32.rshift(b, 3), 7), nil, nil, true)
end

local function withCurrentTone(b) -- 1 equivalent call inferred from this helper
	return VB_Shared.withTone(b, State.toneFor())
end

local function bendOwner(data) -- 2 equivalent calls inferred from this helper
	if data.preview then return "pv" end
	if data.own then return "me" end
	return data.plr and data.plr.UserId .. "_" or nil
end

local function clearBends(state)
	if
		not (state and state.rec)
		or state.rec.instrument ~= 1 and state.rec.instrument ~= 2
		or state.kind == "tutor"
		or not state.bent
	then
		return
	end

	local v5 = bendOwner(state) -- inferred equivalent call
	if v5 then
		for k in pairs(state.bent) do
			Audio.setStringBend(v5, k, 0)
		end
	end
	state.bent = nil
end

local function playEvent(state, p)
	local rec = state.rec
	if p.a == 0 and (rec.instrument == 1 or rec.instrument == 2) then
		local v5 = bit32.rshift(p.b, 5)
		local v6 = bit32.band(p.b, 31) / 10

		local v7 = bendOwner(state) -- inferred equivalent call
		if v7 then
			Audio.setStringBend(v7, v5, v6)
			state.bent = state.bent or {}
			state.bent[v5] = v6 > 0 or nil
		end
		return
	end
	if state.preview then
		playPreview(rec, p)
		return
	end
	if rec.instrument == 4 then
		local piano = state.plr and pianoOfPlayer(state.plr) or state.piano
		if not piano then return end
		if state.piano and state.piano ~= piano then pianoQuiet(state) end
		state.piano = piano
		pianoEvent(piano, p, state.own)
		return
	end
	if rec.instrument == 3 then
		local v5 = state.own and VB_SheetsBus.drumKit and VB_SheetsBus.drumKit()
			or state.plr and kitOfPlayer(state.plr) -- inferred equivalent call
			or nil
		if not (v5 and VB_SheetsBus.drumPlay) then return end
		VB_SheetsBus.drumPlay(v5, p.a, state.own, kitIdxOf(rec), nil, p.b > 0 and p.b or nil) -- inferred equivalent call
		if state.own and p.a > 0 and VB_SheetsBus.drumFlash then VB_SheetsBus.drumFlash(p.a) end
		return
	end
	local a = p.a
	local b = p.b
	if state.own then
		if b == 1024 then
			Audio.dampOwner("me")
		else
			local v5 = bit32.band(bit32.rshift(b, 3), 7)
			Audio.play(a, withCurrentTone(b), "me" .. v5) -- inferred equivalent call
			State.hook("flash", rec.instrument == 2 and v5 + 2 or v5, bit32.band(bit32.rshift(b, 11), 15))
		end
	elseif state.plr then
		local v5 = state.plr.UserId .. "_" .. bit32.band(bit32.rshift(b, 3), 7)
		Audio.play(a, b, v5, Remote.remoteFor(state.plr.UserId))
	end
end

local v5 = 0
local function dispatch(p, event) -- 2 equivalent calls inferred from this helper
	v5 += 1
	local success, result = pcall(playEvent, p, event)
	v5 -= 1
	if not success then warn("[VB Sheets] playback event failed: " .. tostring(result)) end
end
function SheetPlayer.isPlayback(): boolean
	return v5 > 0 or v3["auto:" .. LocalPlayer.UserId] ~= nil
end

local function lowerBound(events, p)
	local v6 = 1
	local v7 = #events + 1
	while v6 < v7 do
		local v8 = (v6 + v7) // 2
		if events[v8].t < p then
			v6 = v8 + 1
		else
			v7 = v8
		end
	end
	return v6
end

local function posOf(data, p)
	if data.kind == "local" then
		if not data.running then return data.base end
		return data.base + (os.clock() - data.t0) * data.speed
	end
	if data.state == "pause" then return nil end
	if p < data.startAt then return nil end
	return data.offset + (p - data.startAt) * data.speed
end

local function stopConn() -- 1 equivalent call inferred from this helper
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

local function endSession(key, p)
	local v6 = v3[key]
	if not v6 then return end
	v3[key] = nil
	clearBends(v6)
	if v6.kind == "tutor" then
		clearLights(v6)
	elseif v6.rec.instrument == 4 then
		pianoQuiet(v6)
	elseif v6.preview then
		Audio.dampOwner("pv")
		if v6.rec.instrument == 3 and VB_SheetsBus.drumPreviewStop then
			VB_SheetsBus.drumPreviewStop()
		end
	end
	if next(v3) == nil then
		stopConn() -- inferred equivalent call
	end
	if v6.onEnd then task.defer(v6.onEnd, p == true) end
	changed() -- inferred equivalent call
end

local function fn(rec) -- 1 equivalent call inferred from this helper
	return VB_SheetsShared.markBends(rec, VB_SheetsShared.buildSteps(rec))
end

local function tutorMessage(p, msg, p2) -- 6 equivalent calls inferred from this helper
	local msgBad = p2 == true
	local now = os.clock()
	p.msg = msg
	p.msgBad = msgBad
	p.msgAt = now
end

local function pianoTranspose() -- 4 equivalent calls inferred from this helper
	local v6 = VB_SheetsBus.pianoState and VB_SheetsBus.pianoState()
	return v6 and v6.transpose or 0
end

local function setupSignature(p)
	if p and p.rec.instrument == 4 then
		return "piano|" .. tostring(pianoTranspose()) -- inferred equivalent call
	end
	return tostring(State.tuningIdx)
		.. "|"
		.. tostring(State.capo)
		.. "|"
		.. tostring(State.octaveUp)
		.. "|"
		.. tostring(State.instrument)
		.. "|"
		.. (type(State.stringTune) == "table" and table.concat(State.stringTune, ",") or "")
end

local function targetNames(p)
	if not p.lit or #p.lit == 0 then return nil end
	local result = {}
	if p.rec.instrument == 3 then
		for _, v6 in p.lit do
			local pad = VB_Drums.PADS[v6.pad]
			result[#result + 1] = pad and pad.id:gsub("(%l)(%u)", "%1 %2") or "Pad"
		end
		return result
	elseif p.rec.instrument == 4 then
		for _, v6 in ipairs(p.lit) do
			result[#result + 1] = VB_Piano.LABEL[v6.key] or VB_Piano.noteName(v6.key)
		end
		return result
	else
		for _, v6 in ipairs(p.lit) do
			local success, result2 = pcall(State.hook, "keyLabel", v6.row, v6.fret)
			if success and type(result2) == "string" and result2 ~= "" then
				result[#result + 1] = result2
			else
				result[#result + 1] = ("string %d, fret %d"):format(
					p.rec.instrument == 2 and v6.row - 2 or v6.row,
					v6.fret
				)
			end
		end
		return result
	end
end

local function findWithCaps(p, p2, p3)
	local key, v6 = findKey(p, p2, p3)
	if key then return key, v6 end
	local key2, v7 = findKey(p, p2 + (State.octaveUp and 12 or -12), p3)
	if key2 then
		if State.octaveUp then return key2, v7, "off" end
		return key2, v7, "on"
	end
	return nil
end
function SheetPlayer.setupSignature(rec)
	return setupSignature({ rec = rec })
end

local v6 = { 6, 5, 5, 4, 4, 4, 3, 3, 1, 1, 1, 1, 2, 2, 5 }
local v7 = {
	"KICK",
	"SNR",
	"RIM",
	"T1",
	"T2",
	"T3",
	"HAT",
	"OPEN",
	"CR L",
	"CR R",
	"CHI",
	"SPL",
	"RIDE",
	"BELL",
	"COW",
}
function SheetPlayer.noteView(state, data)
	if state.instrument == 3 then
		local pad = VB_Drums.PADS[data.a]
		local v8 = pad and pad.keys[1]
		return {
			lane = v6[data.a] or 5,
			key = typeof(v8) == "EnumItem" and v8.Name:gsub("Comma", ",") or tostring(v8 or "?"),
			other = v7[data.a] or "?",
		}
	else
		if state.instrument == 4 then
			local v8 = data.a - pianoTranspose() -- inferred equivalent call
			return {
				lane = math.clamp(8 - data.a // 12, 1, 6),
				key = VB_Piano.LABEL[v8] or "?",
				other = VB_Piano.noteName(data.a),
			}
		end
		local b = data.b
		local v8 = {
			mute = bit32.band(b, 1) ~= 0,
			vib = bit32.band(b, 2) ~= 0,
			harm = bit32.band(b, 512) ~= 0,
			bend = data.bend and math.max(0.5, math.floor(data.bend * 2 + 0.5) / 2),
		}
		local instrument = state.instrument
		local a = data.a
		local lane, fret = findKey(instrument, a, b)
		local caps

		if not lane then
			lane, fret = findKey(instrument, a + (State.octaveUp and 12 or -12), b)
			if lane then
				caps = if State.octaveUp then "off" else "on"
			else
				lane = nil
				fret = nil
			end
		end

		if lane then
			local success, result = pcall(State.hook, "keyLabel", lane, fret)
			v8.fret = fret
			if not success or type(result) ~= "string" or result == "" or not result then
				result = tostring(fret)
			end
			v8.lane = lane
			v8.caps = caps
			v8.key = result
			v8.other = tostring(fret + ((caps == "on" or not caps and State.octaveUp) and 12 or 0))
			return v8
		else
			local clamped = math.clamp(bit32.band(bit32.rshift(b, 3), 7) + (state.instrument == 2 and 2 or 0), 1, 6)
			local noteName = VB_Piano.noteName(data.a)
			v8.lane = clamped
			v8.key = noteName
			v8.other = "?"
			v8.need = true
			return v8
		end
	end
end

local object = setmetatable({}, { __mode = "k" })
function SheetPlayer.tuningFor(p)
	if p.instrument ~= 1 then return nil end
	if object[p] == nil then
		object[p] = false
		local minA = math.huge
		local v8 = math.huge
		for _, event in ipairs(p.events) do
			if event.a > 0 and event.b ~= 1024 then minA = math.min(minA, event.a) end
		end
		for _, tuning in ipairs(State.TUNINGS) do
			local v9 = minA - (VB_Shared.STRINGS[6] + tuning.off[6])

			if not (v9 >= 0 and v9 < v8) then
				continue
			end

			v8 = v9
			object[p] = tuning.name
		end
	end
	return object[p] or nil
end

function SheetPlayer.stepWords(rec, list, p)
	local v8 = {}
	local v9 = false
	local v10 = false
	local v11 = false
	local v12, v13, v14
	for i, item in ipairs(list) do
		local noteView = SheetPlayer.noteView(rec, item)
		v8[i] = p and noteView.key or rec.instrument <= 2 and "fret " .. noteView.other or noteView.other
		v9 = v9 or noteView.mute
		v10 = v10 or noteView.vib
		v11 = v11 or noteView.harm
		v13 = v13 or noteView.caps
		if noteView.bend then v12 = math.max(v12 or 0, noteView.bend) end
		v14 = v14 or noteView.need
	end
	if v14 and rec.instrument == 1 and SheetPlayer.heldInstrument() == 1 and SheetPlayer.tuningFor(rec) then
		return "Set TUNING to " .. SheetPlayer.tuningFor(rec)
	end
	local v15 = not game:GetService("UserInputService").KeyboardEnabled
	local v16 = v13 and "CAPS " .. v13 .. ",  " or ""
	local v17 = if v9 then (if v15 then "MUTE + " else "SPACE + ") else ""
	local v18 = if v11 then (if v15 then "HARMONIC + " else "ALT + ") else ""
	return v16
		.. v17
		.. v18
		.. (if v10 then v15 and "VIBRATO + " or "CTRL + " else "")
		.. table.concat(v8, " + ")
		.. (v12 and ("  bend %g"):format(v12) or "")
end

function SheetPlayer.now()
	local v8 = v3["local"] or v3["auto:" .. LocalPlayer.UserId]
	if not v8 then return nil end
	if v8.kind == "tutor" then return v8.rec, v8.idx, nil, v8.title end
	local v9 = posOf(v8, workspace:GetServerTimeNow())
	return v8.rec, nil, v9 and v9 * 1000 or (v8.offset or 0) * 1000, v8.title
end

function SheetPlayer.sheetLines(p)
	local v8 = {}
	local v9 = {}
	local function mark(key, p2) -- 6 equivalent calls inferred from this helper
		v9[key] = p2
	end
	local sheetLines = VB_SheetsShared.sheetLines(
		VB_SheetsShared.markBends(p, VB_SheetsShared.buildSteps(p)),
		function(data)
			local v10 = data.a .. "|" .. data.b .. "|" .. (data.bend or 0)
			if v8[v10] then return v8[v10] end
			local noteView = SheetPlayer.noteView(p, data)
			local v11 = noteView.key
			if noteView.caps == "on" then
				v11 = "^" .. v11
				mark(1, "^k = CAPS on") -- inferred equivalent call
			elseif noteView.caps then
				v11 = "_" .. v11
				mark(1, "_k = CAPS off") -- inferred equivalent call
			end
			if noteView.mute then
				v11 ..= "(m)"
				mark(2, "(m) = mute, SPACE") -- inferred equivalent call
			end
			if noteView.harm then
				v11 ..= "(h)"
				mark(3, "(h) = harmonic, ALT") -- inferred equivalent call
			end
			if noteView.vib then
				v11 ..= "(v)"
				mark(4, "(v) = vibrato, CTRL") -- inferred equivalent call
			end
			if noteView.bend then
				v11 ..= ("(b%g)"):format(noteView.bend)
				mark(5, "(b1) = bend 1 step") -- inferred equivalent call
			end
			v8[v10] = v11
			return v11
		end
	)
	local v10 = {}
	v10[#v10 + 1] = v9[1]
	v10[#v10 + 1] = v9[2]
	v10[#v10 + 1] = v9[3]
	v10[#v10 + 1] = v9[4]
	v10[#v10 + 1] = v9[5]
	if #v10 > 0 then table.insert(sheetLines, 1, table.concat(v10, "    ") .. "\n") end
	return sheetLines
end

local function lightStep(state)
	clearLights(state)
	state.blocked = false
	state.caps = nil
	if not state.need then return end
	for _, v8 in ipairs(state.need) do
		if not v8.done then
			local v9
			if state.rec.instrument == 3 then
				v9 = { kind = "pad", pad = v8.a }
			elseif state.rec.instrument == 4 then
				local key = v8.a - pianoTranspose() -- inferred equivalent call
				if VB_Piano.FIRST_KEY <= key and key <= VB_Piano.LAST_KEY then
					v9 = { kind = "piano", key = key }
				else
					state.blocked = true
				end
			else
				local key, fret = findKey(state.rec.instrument, v8.a, v8.b)
				if key then
					v9 = { kind = "key", row = key, fret = fret }
				else
					state.blocked = true
					local instrument = state.rec.instrument
					local a = v8.a
					local b = v8.b
					local key2 = findKey(instrument, a, b)
					local v10

					if not key2 then
						local key3 = findKey(instrument, a + (State.octaveUp and 12 or -12), b)
						if key3 then v10 = State.octaveUp and "off" or "on" end
					end

					state.caps = state.caps or v10
				end
			end
			if v9 then
				state.lit[#state.lit + 1] = v9
				setLight(v9, true)
			end
		end
	end
	state.targets = targetNames(state)

	local step = state.steps[state.idx + 1]
	local lit = {}
	if step then
		for _, item in step.items do
			if state.rec.instrument == 3 then
				table.insert(lit, { pad = item.a })
			elseif state.rec.instrument == 4 then
				local key = item.a - pianoTranspose() -- inferred equivalent call
				if VB_Piano.FIRST_KEY <= key and key <= VB_Piano.LAST_KEY then
					table.insert(lit, { key = key })
				end
			else
				local key, fret = findKey(state.rec.instrument, item.a, item.b)
				if key then table.insert(lit, { row = key, fret = fret }) end
			end
		end
	end

	state.upcoming = targetNames({ rec = state.rec, lit = lit })
	state.sig = setupSignature(state)
end

local function startRun(state) -- 2 equivalent calls inferred from this helper
	state.runId = (state.runId or 0) + 1
	local runId = state.runId
	state.runReady = nil
	state.ranked = nil
	state.result = nil
	if not state.sheetId then
		state.runReady = false
		return
	end
	task.spawn(function()
		local result = SheetPlayer.invoke({ action = "PlayStart", id = state.sheetId })
		if not result.ok and result.message == "Please wait a moment." then
			task.wait(1.1)
			result = SheetPlayer.invoke({ action = "PlayStart", id = state.sheetId })
		end
		if state.runId ~= runId then return end
		state.runReady, state.ranked = result.ok == true, result.ok and result.ranked == true
		changed() -- inferred equivalent call
	end)
end

local function finishRun(state)
	local runId = state.runId
	local v8 = {
		steps = #state.steps, hits = state.hits, mistakes = state.mistakes, skipped = state.skipped, window = state.windowIdx,
		rhythm = state.rhythmN > 0 and math.floor(100 * state.rhythmOk / state.rhythmN + 0.5) or nil,
	}
	local v9 = VB_SheetsShared.playResult(v8)
	state.result = { pending = true, grade = v9.grade, pct = v9.pct }
	if state.looped then
		state.result = {
			grade = v9.grade,
			pct = v9.pct,
			coins = 0,
			ranked = false,
			message = "Practice run: a loop was used, so no coins or score.",
		}
		changed() -- inferred equivalent call

		return
	end
	task.spawn(function()
		local startTime = os.clock()
		while state.runReady == nil and os.clock() - startTime < 6 and state.runId == runId do
			task.wait(0.1)
		end
		if state.runId ~= runId then return end
		local result
		if state.runReady then
			result = SheetPlayer.invoke({
				action = "PlayFinish", id = state.sheetId, hits = v8.hits, mistakes = v8.mistakes, skipped = v8.skipped,
				rhythm = v8.rhythm, window = v8.window,
			})
		end
		if state.runId ~= runId then return end
		if result and result.ok then
			state.result = result
		else
			state.result = {
				grade = v9.grade, pct = v9.pct, score = v9.score, coins = 0, ranked = false,
				message = result and result.message or nil,
			}
		end
		if SheetPlayer.onResult then
			task.spawn(SheetPlayer.onResult, state.sheetId, state.result)
		end
		changed() -- inferred equivalent call
	end)
end

local function beginStep(state)
	state.partialAt = nil
	state.stepClean = true
	local step = state.steps[state.idx]
	if not step then
		state.need = nil
		state.done = true
		state.targets = nil
		clearLights(state)
		tutorMessage(state, "You played the whole recording!") -- inferred equivalent call

		finishRun(state)
		changed() -- inferred equivalent call

		return
	end
	state.need = {}
	for i, item in ipairs(step.items) do
		state.need[i] = { a = item.a, b = item.b, done = false }
	end
	lightStep(state)
	changed() -- inferred equivalent call
end

local function resetTutor(p) -- 2 equivalent calls inferred from this helper
	p.idx = 1
	p.done = false
	p.hits = 0
	p.mistakes = 0
	p.skipped = 0
	p.combo = 0
	p.maxCombo = 0
	p.stepClean = true
	p.rhythmOk = 0
	p.rhythmN = 0
	p.prevFirstAt = nil
	p.stepFirstAt = nil
	p.msg = nil
	p.msgBad = false
	p.msgAt = 0
	p.partialAt = nil
	p.blocked = false
	p.looped = false
end

local function advance(state) -- 2 equivalent calls inferred from this helper
	state.idx += 1
	if state.loopOn then
		local idx, v8 = VB_SheetsShared.loopBounds(state.loopA, state.loopB, 0)
		if state.idx == v8 + 1 then
			state.idx = idx
			state.prevFirstAt = nil
			state.stepFirstAt = nil
		end
	end
end

local function remainingOf(state) -- 1 equivalent call inferred from this helper
	local count = 0
	if state.need then
		for _, v8 in ipairs(state.need) do
			if not v8.done then count += 1 end
		end
	end
	return count
end

local function restartStep(state, msg)
	for _, v8 in ipairs(state.need or {}) do
		v8.done = false
	end
	state.partialAt = nil
	lightStep(state)
	tutorMessage(state, msg, true) -- inferred equivalent call
	changed() -- inferred equivalent call
end

local function tutorInput(state, p)
	local ms = SheetPlayer.WINDOWS[state.windowIdx].ms
	if state.partialAt and ms < (os.clock() - state.partialAt) * 1000 then
		restartStep(state, "Too slow for the whole chord. Press its notes closer together.")
	end
	local found
	for _, v8 in ipairs(state.need or {}) do
		if not v8.done and v8.a == p then
			found = v8
			break
		end
	end

	if not found then
		state.mistakes += 1
		state.combo = 0
		state.stepClean = false
		tutorMessage( -- inferred equivalent call
			state,
			if state.rec.instrument == 3 then "Not that pad. Hit the lit pad." else "Not that note. Play the lit key.",
			true
		)
		changed() -- inferred equivalent call

		return
	end
	found.done = true
	state.hits += 1
	local now = os.clock()
	if not (state.stepFirstAt and state.partialAt) then state.stepFirstAt = now end
	if remainingOf(state) > 0 then -- inferred equivalent call
		if not state.partialAt then state.partialAt = now end
		lightStep(state)
		tutorMessage(state, "Good! Now the other lit " .. (state.rec.instrument == 3 and "pads." or "keys.")) -- inferred equivalent call
		changed() -- inferred equivalent call

		return
	end

	if state.prevFirstAt and state.idx > 1 then
		local v8 = (state.steps[state.idx].t0 - state.steps[state.idx - 1].t0) / 1000
		local v9 = state.stepFirstAt - state.prevFirstAt
		local v10 = ms / 1000 + 0.15 * v8
		state.rhythmN += 1
		if v10 >= math.abs(v9 - v8) then state.rhythmOk += 1 end
	end
	state.prevFirstAt = state.stepFirstAt
	state.stepFirstAt = nil
	if state.stepClean then
		state.combo += 1
		state.maxCombo = math.max(state.maxCombo, state.combo)
	end
	advance(state) -- inferred equivalent call
	tutorMessage(state, "Good!") -- inferred equivalent call

	beginStep(state)
end

function SheetPlayer.onNote(p, p2)
	if SheetPlayer.onPlayed and p2 ~= 1024 then SheetPlayer.onPlayed(p) end
	local v8 = v3["local"]
	if not v8 or v8.kind ~= "tutor" or v8.done or v8.rec.instrument == 3 then return end
	if p2 == 1024 then return end
	tutorInput(v8, p)
end
function SheetPlayer.onPiano(p, p2)
	if SheetPlayer.onPlayed and p > 0 and p2 > 0 then SheetPlayer.onPlayed(p) end
	local v8 = v3["local"]
	if not v8 or v8.kind ~= "tutor" or v8.done or v8.rec.instrument ~= 4 or p == 0 or p2 == 0 then
		return
	end
	tutorInput(v8, p)
end
function SheetPlayer.onDrum(p)
	if SheetPlayer.onPlayed and p > 0 then SheetPlayer.onPlayed(p) end
	local v8 = v3["local"]
	if not v8 or v8.kind ~= "tutor" or v8.done or v8.rec.instrument ~= 3 or p == 0 then return end
	tutorInput(v8, p)
end

local function tutorTick(data)
	if data.done then return end
	if data.partialAt and (os.clock() - data.partialAt) * 1000 > SheetPlayer.WINDOWS[data.windowIdx].ms then
		restartStep(data, "Too slow for the whole chord. Press its notes closer together.")
	end
	if data.rec.instrument ~= 3 and data.sig ~= setupSignature(data) then
		lightStep(data)
		changed() -- inferred equivalent call
	end
end

function SheetPlayer.prepareGuide(inst)
	if v3["auto:" .. LocalPlayer.UserId] then return false, "Stop Auto Play first." end
	if SheetPlayer.heldInstrument() == inst then return true end
	local result = SheetPlayer.invoke({ action = "GuideEquip", inst = inst })
	if not result.ok then return false, result.message end
	local v8 = os.clock() + 5
	repeat
		task.wait(0.05)
		if SheetPlayer.heldInstrument() == inst and (inst >= 3 or (State.instrument == "bass") == (inst == 2)) then
			return true
		end
	until v8 < os.clock()
	return false, "Instrument didn't become ready. Try Play Along again."
end
function SheetPlayer.startTutorial(p, options)
	options = options or {}
	local rec = p.rec
	if SheetPlayer.heldInstrument() ~= rec.instrument then
		return nil, SheetPlayer.needMessage(rec.instrument)
	end
	if v3["auto:" .. LocalPlayer.UserId] then return nil, "Stop the automatic playback first." end

	local steps = fn(rec) -- inferred equivalent call
	if #steps == 0 then return nil, "There is nothing to play along with in that recording." end
	endSession("local")
	local v8 = {
		kind = "tutor",
		mode = "guide",
		rec = rec,
		title = options.title or "",
		steps = steps,
		windowIdx = SheetPlayer.windowIdx,
		lit = {},
		onEnd = options.onEnd,
		sheetId = options.id,
	}
	resetTutor(v8) -- inferred equivalent call

	v3["local"] = v8
	ensureConn()
	startRun(v8) -- inferred equivalent call

	beginStep(v8)
	return v8
end

local function byFret(rec) -- 2 equivalent calls inferred from this helper
	return rec.instrument <= 2 and VB_AutoLayout.screen({ AbsoluteSize = Vector2.zero }).touch
end
function SheetPlayer.tutorial()
	local v8 = v3["local"]
	if not v8 or v8.kind ~= "tutor" then return nil end
	local v9 = byFret(v8.rec) and v8.steps[v8.idx + 1] -- inferred equivalent call
	local v10 = os.clock() - (v8.msgAt or 0) < 3
	return {
		title = v8.title, inst = v8.rec.instrument, step = math.min(v8.idx, #v8.steps), total = #v8.steps, done = v8.done,
		hits = v8.hits, mistakes = v8.mistakes, skipped = v8.skipped, combo = v8.combo, maxCombo = v8.maxCombo,
		result = v8.result, ranked = v8.ranked, sheetId = v8.sheetId,
		rhythm = v8.rhythmN > 0 and math.floor(100 * v8.rhythmOk / v8.rhythmN + 0.5) or nil,
		window = SheetPlayer.WINDOWS[v8.windowIdx],
		message = v10 and v8.msg or nil, bad = v8.msgBad, blocked = v8.blocked, caps = v8.caps,
		words = v8.need
			and not v8.partialAt
			and v8.steps[v8.idx]
			and SheetPlayer.stepWords(v8.rec, v8.steps[v8.idx].items, not byFret(v8.rec)) -- inferred equivalent call
			or nil,
		partial = v8.need ~= nil and v8.partialAt ~= nil,
		upcoming = v9 and { SheetPlayer.stepWords(v8.rec, v9.items, false) } or v8.upcoming,
		targets = v8.targets,
		first = v8.idx == 1 and v8.hits == 0 and not v8.done,
	}
end

function SheetPlayer.cycleWindow()
	SheetPlayer.windowIdx = SheetPlayer.windowIdx % #SheetPlayer.WINDOWS + 1
	local v8 = v3["local"]
	if v8 and v8.kind == "tutor" then v8.windowIdx = SheetPlayer.windowIdx end
	changed() -- inferred equivalent call
end

function SheetPlayer.skipStep()
	local v8 = v3["local"]
	if not v8 or v8.kind ~= "tutor" or v8.done then return end
	v8.skipped += 1
	v8.combo = 0
	v8.prevFirstAt = nil
	v8.stepFirstAt = nil
	advance(v8) -- inferred equivalent call
	tutorMessage(v8, "Skipped.") -- inferred equivalent call

	beginStep(v8)
end

local function step()
	local serverTimeNow = workspace:GetServerTimeNow()
	for k, v8 in pairs(v3) do
		if v8.kind == "tutor" then
			tutorTick(v8)
		else
			local v9
			if v8.kind ~= "local" or v8.running then v9 = posOf(v8, serverTimeNow) end
			if v9 then
				local events = v8.rec.events
				local count = #v8.rec.events
				local v10 = v9 * 1000
				while v8.idx <= count and events[v8.idx].t <= v10 do
					local event = events[v8.idx]
					if event.t >= v10 - 300 or v8.rec.instrument == 4 and (event.b == 0 or event.a == 0) then
						dispatch(v8, event) -- inferred equivalent call
					end
					v8.idx += 1
				end
				local v11, v12
				if v8.loopOn then v11, v12 = VB_SheetsShared.loopBounds(v8.loopA, v8.loopB, 1) end
				if v12 and v12 <= v9 then
					SheetPlayer.seekTo(v11)
				elseif v8.kind == "local" and events[count].t + 1200 < v10 then
					endSession(k, true)
				end
			end
		end
	end
end

function ensureConn()
	if not heartbeatConnection then heartbeatConnection = RunService.Heartbeat:Connect(step) end
end

local function seek(state, p, p2)
	clearBends(state)
	state.idx = lowerBound(state.rec.events, p * 1000 - (p2 and 0 or 300))
	if state.rec.instrument == 4 then
		pianoQuiet(state)
		for i = state.idx - 1, 1, -1 do
			local event = state.rec.events[i]
			if event.a == 0 then
				dispatch(state, event) -- inferred equivalent call
				return
			end
		end
	end
end

function SheetPlayer.startPreview(p, options)
	options = options or {}
	local rec = p.rec
	if v3["auto:" .. LocalPlayer.UserId] then return nil, "Stop the automatic playback first." end
	endSession("local")
	if rec.instrument == 4 then
		if not PianoAudio then return nil, "The keyboard sounds are not available." end
		PianoAudio.setPreview(pianoToneId(rec.kit), 0.8) -- inferred equivalent call
		PianoAudio.warm(PianoAudio.PREVIEW)
	elseif rec.instrument == 3 then
		if VB_SheetsBus.drumPreviewWarm then
			VB_SheetsBus.drumPreviewWarm(kitIdxOf(rec)) -- inferred equivalent call
		end
	else
		Audio.prepare(rec.instrument == 2 and "bass" or "guitar")
	end
	local v8 = {
		kind = "local", mode = "preview", preview = true,
		rec = rec, title = options.title or "",
		speed = options.speed or 1, base = -1, t0 = os.clock(), running = true, onEnd = options.onEnd,
	}
	seek(v8, 0)
	v3["local"] = v8
	ensureConn()
	changed() -- inferred equivalent call

	return v8
end

function SheetPlayer.localSession()
	return v3["local"]
end

function SheetPlayer.pause()
	local v8 = v3["local"]
	if v8 and v8.kind == "local" and v8.running then
		v8.base = posOf(v8, 0)
		v8.running = false
		Audio.dampOwner("pv")
		pianoQuiet(v8)
		if v8.rec.instrument == 3 and VB_SheetsBus.drumPreviewStop then
			VB_SheetsBus.drumPreviewStop()
		end
		changed() -- inferred equivalent call
	end
end
function SheetPlayer.resume()
	local v8 = v3["local"]
	if v8 and v8.kind == "local" and not v8.running then
		v8.t0 = os.clock()
		v8.running = true
		seek(v8, v8.base, true)
		changed() -- inferred equivalent call
	end
end

function SheetPlayer.seekTo(base)
	local v8 = v3["local"]
	if not v8 or v8.kind ~= "local" then return end
	local events = v8.rec.events
	base = math.clamp(base, 0, events[#events].t / 1000)
	Audio.dampOwner("pv")
	pianoQuiet(v8)
	if v8.rec.instrument == 3 and VB_SheetsBus.drumPreviewStop then
		VB_SheetsBus.drumPreviewStop()
	end
	local now = os.clock()
	v8.base = base
	v8.t0 = now
	seek(v8, base, true)
	changed() -- inferred equivalent call
end
function SheetPlayer.restart()
	local v8 = v3["local"]
	if not v8 then return end
	if v8.kind == "tutor" then
		resetTutor(v8) -- inferred equivalent call

		if v8.loopOn then
			local idx = VB_SheetsShared.loopBounds(v8.loopA, v8.loopB, 0)
			v8.looped = true
			v8.idx = idx
		end
		startRun(v8) -- inferred equivalent call

		beginStep(v8)
		changed() -- inferred equivalent call

		return
	end
	Audio.dampOwner("pv")
	pianoQuiet(v8)
	if v8.rec.instrument == 3 and VB_SheetsBus.drumPreviewStop then
		VB_SheetsBus.drumPreviewStop()
	end
	local now = os.clock()
	v8.base = -0.6
	v8.t0 = now
	v8.running = true
	seek(v8, 0)
	changed() -- inferred equivalent call
end
function SheetPlayer.setSpeed(speed)
	local v8 = v3["local"]
	if not v8 or v8.kind ~= "local" then return end
	v8.base = posOf(v8, 0)
	v8.t0 = os.clock()
	v8.speed = speed
	changed() -- inferred equivalent call
end
function SheetPlayer.stop()
	endSession("local")
end

local function loopSession() -- 4 equivalent calls inferred from this helper
	local v8 = v3["local"]
	if v8 and (v8.kind ~= "tutor" or not v8.done) then return v8 end
	return nil
end
local function loopOn(state)
	state.loopOn = true
	local idx, v8 = VB_SheetsShared.loopBounds(state.loopA, state.loopB, if state.kind == "tutor" then 0 else 1)
	if state.kind == "tutor" then
		state.looped = true
		if state.idx < idx or v8 < state.idx then
			state.idx = idx
			state.prevFirstAt = nil
			state.stepFirstAt = nil
			beginStep(state)
		end
	elseif v8 <= posOf(state, 0) then
		SheetPlayer.seekTo(idx)
	end
end
function SheetPlayer.loopSet(value)
	local v8 = loopSession() -- inferred equivalent call
	if not v8 then return end
	local v9 = v8.idx
	if v8.kind ~= "tutor" then
		v9 = math.clamp(posOf(v8, 0), 0, v8.rec.events[#v8.rec.events].t / 1000)
	end
	if value == "a" then
		v8.loopA = v9
	else
		v8.loopB = v9
	end
	if v8.loopA and v8.loopB then loopOn(v8) end
	changed() -- inferred equivalent call
end
function SheetPlayer.loopToggle()
	local v8 = loopSession() -- inferred equivalent call
	if not (v8 and v8.loopA and v8.loopB) then return end
	if v8.loopOn then
		v8.loopOn = false
	else
		loopOn(v8)
	end
	changed() -- inferred equivalent call
end
function SheetPlayer.loopClear()
	local v8 = loopSession() -- inferred equivalent call
	if not v8 then return end
	v8.loopA = nil
	v8.loopB = nil
	v8.loopOn = false
	changed() -- inferred equivalent call
end

function SheetPlayer.loopInfo()
	local v8 = loopSession() -- inferred equivalent call
	if not v8 then return nil end
	local isTutor = v8.kind == "tutor"
	local v9 = v8.loopA
	local v10 = v8.loopB
	if v9 and v10 and v10 < v9 then v10, v9 = v9, v10 end
	local function word(p, p2) -- 2 equivalent calls inferred from this helper
		return p2 and p .. " " .. (isTutor and tostring(p2) or VB_SheetsShared.fmtTime(p2)) or p
	end
	local v11 = {
		a = word("A", v9), -- inferred equivalent call
		b = word("B", v10), -- inferred equivalent call
		on = v8.loopOn == true,
	}
	if v9 or v10 then
		local v12 = isTutor and #v8.steps or math.max(1, v8.rec.events[#v8.rec.events].t / 1000)
		local v13 = v9 or v10
		local v14 = v10 or v9
		if v9 and v10 then
			v13, v14 = VB_SheetsShared.loopBounds(v9, v10, if isTutor then 0 else 1)
		end
		if isTutor then v13 -= 1 end
		local v15 = v13 / v12
		v11.from, v11.to = math.clamp(v15, 0, 1), math.clamp(v14 / v12, 0, 1)
	end
	return v11
end

local function parseAuto(VB_AutoSheet)
	if type(VB_AutoSheet) ~= "string" then return nil end
	local parts = string.split(VB_AutoSheet, "|")
	if #parts ~= 7 then return nil end
	local startAt = tonumber(parts[3])
	local speed = tonumber(parts[4])
	local offset = tonumber(parts[5])
	if not (startAt and speed and offset) then return nil end
	return { id = parts[1], state = parts[2], startAt = startAt, speed = speed, offset = offset }
end

local function syncAuto(player)
	local v8 = "auto:" .. player.UserId
	local v9 = parseAuto(player:GetAttribute("VB_AutoSheet"))
	if not v9 or v9.state ~= "run" and v9.state ~= "pause" then
		endSession(v8)
		return
	end
	local v10 = v3[v8]
	if v10 and v10.sheetId == v9.id then
		v10.state, v10.startAt, v10.speed, v10.offset = v9.state, v9.startAt, v9.speed, v9.offset
		seek(
			v10,
			v9.state == "pause" and v9.offset
				or math.max(0, v9.offset + (workspace:GetServerTimeNow() - v9.startAt) * v9.speed)
		)
		changed() -- inferred equivalent call

		return
	end
	endSession(v8)
	task.spawn(function()
		local fetched = SheetPlayer.fetch(v9.id, player == LocalPlayer)
		local v11 = parseAuto(player:GetAttribute("VB_AutoSheet"))
		if not (fetched and v11) or v11.id ~= v9.id or v3[v8] then return end
		local own = player == LocalPlayer
		if fetched.rec.instrument == 4 and PianoAudio then
			local v12 = pianoOfPlayer(player)
			if v12 then PianoAudio.warm(v12) end
		end
		if fetched.rec.instrument == 3 and VB_SheetsBus.drumWarm then
			local v12 = own and VB_SheetsBus.drumKit and VB_SheetsBus.drumKit() or kitOfPlayer(player) -- inferred equivalent call
			if v12 then
				VB_SheetsBus.drumWarm(v12, kitIdxOf(fetched.rec)) -- inferred equivalent call
			end
		end
		local v12 = {
			kind = "auto", mode = "auto",
			rec = fetched.rec, own = own, plr = player, sheetId = v9.id, title = fetched.meta and fetched.meta.title
				or "",
			state = v11.state, startAt = v11.startAt, speed = v11.speed, offset = v11.offset,
		}
		seek(
			v12,
			v11.state == "pause" and v11.offset
				or math.max(0, v11.offset + (workspace:GetServerTimeNow() - v11.startAt) * v11.speed)
		)
		v3[v8] = v12
		ensureConn()
		changed() -- inferred equivalent call
	end)
end

local v8 = {}
local function watch(player)
	if v8[player] then return end
	v8[player] = player:GetAttributeChangedSignal("VB_AutoSheet"):Connect(function()
		syncAuto(player)
	end)
	if player:GetAttribute("VB_AutoSheet") then syncAuto(player) end
end
Players.PlayerAdded:Connect(watch)
for _, player in ipairs(Players:GetPlayers()) do
	watch(player)
end
Players.PlayerRemoving:Connect(function(player)
	if v8[player] then
		v8[player]:Disconnect()
		v8[player] = nil
	end
	endSession("auto:" .. player.UserId)
end)

function SheetPlayer.current()
	local v9 = v3["local"] or v3["auto:" .. LocalPlayer.UserId]
	if not v9 then return nil end
	if v9.kind == "tutor" then
		return { kind = "tutor", mode = "guide", title = v9.title, state = "run", speed = 1, pos = 0, dur = 0 }
	end
	local v10
	if v9.kind == "local" then
		v10 = posOf(v9, 0)
	elseif v9.state == "pause" then
		v10 = v9.offset
	else
		v10 = v9.offset + math.max(0, workspace:GetServerTimeNow() - v9.startAt) * v9.speed
	end
	local v11 = #v9.rec.events
	return {
		kind = v9.kind, mode = v9.mode, title = v9.title, speed = v9.speed,
		state = if v9.kind == "local" then v9.running and "run" or "pause" else v9.state,
		pos = math.max(0, v10), dur = v9.rec.events[v11].t / 1000,
	}
end

function SheetPlayer.control(key)
	if v3["local"] then
		if key == "pause" then
			SheetPlayer.pause()
			return
		elseif key == "resume" then
			SheetPlayer.resume()
			return
		end
		if key == "restart" then
			SheetPlayer.restart()
			return
		elseif key == "stop" then
			SheetPlayer.stop()
		end
		return
	end
	if v3["auto:" .. LocalPlayer.UserId] then
		local v9 = { pause = "AutoPause", resume = "AutoResume", restart = "AutoRestart", stop = "AutoStop" }
		if v9[key] then task.spawn(function() SheetPlayer.invoke({ action = v9[key] }) end) end
	end
end

task.spawn(function()
	while true do
		task.wait(0.5)
		local v9 = v3["local"]
		if v9 and v9.kind == "tutor" and SheetPlayer.heldInstrument() ~= v9.rec.instrument then
			SheetPlayer.stop()
		end
	end
end)

return SheetPlayer