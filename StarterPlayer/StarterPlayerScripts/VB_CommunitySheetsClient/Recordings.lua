local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_SheetsShared = require(ReplicatedStorage:WaitForChild("VB_SheetsShared"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local SheetPlayer = require(script.Parent:WaitForChild("SheetPlayer"))
local SheetDock = require(script.Parent:WaitForChild("SheetDock"))
local SheetNotes = require(script.Parent:WaitForChild("SheetNotes"))
local SheetPages = require(script.Parent:WaitForChild("SheetPages"))
local LIMITS = VB_SheetsShared.LIMITS

local Recordings = {}
local v

local ui = {
	sub = "Browse", inst = 1, sortIdx = 1, query = "", page = 1,
	genreIdx = #VB_SheetsShared.GENRES, title = "", reason = "", lib = nil, mine = nil, pend = nil, creating = nil,

	sel = {},
	batch = false,
}
local recorder = { on = false }
local function toast(text, level) -- 14 equivalent calls inferred from this helper
	if v then v.showToast(text, level) end
end

local function addEvent(p, p2)
	if not recorder.on then return end
	local now = os.clock()
	if not recorder.t0 then recorder.t0 = now end
	local v2 = math.floor((now - recorder.t0) * 100 + 0.5) * 10
	local events = recorder.events
	local MAX_EVENTS_DRUMS = recorder.inst == 3 and LIMITS.MAX_EVENTS_DRUMS
		or recorder.inst == 4 and LIMITS.MAX_EVENTS_PIANO
		or LIMITS.MAX_EVENTS
	if MAX_EVENTS_DRUMS <= #events or LIMITS.MAX_DURATION * 1000 < v2 then
		Recordings.stopRecording("The recording reached its limit, so it was stopped.")
		return
	end

	if recorder.inst ~= 4 and #events >= LIMITS.MAX_RATE and v2 - events[#events - LIMITS.MAX_RATE + 1].t < 1000 then
		return
	end
	events[#events + 1] = { t = v2, a = p, b = p2 }
end
function VB_SheetsBus.note(p, p2)
	if not SheetPlayer.isPlayback() then addEvent(p, p2) end
	SheetPlayer.onNote(p, p2)
end

function VB_SheetsBus.bend(key, p)
	if SheetPlayer.isPlayback() or not recorder.on or recorder.inst ~= 1 and recorder.inst ~= 2 then
		return
	end
	p = math.clamp(math.floor(p + 0.5), 0, 30)
	if (recorder.bend[key] or 0) == p then return end
	local now = os.clock()
	if p > 0 and recorder.bendAt[key] and now - recorder.bendAt[key] < 0.1 then return end
	local bend = recorder.bend
	local bendAt = recorder.bendAt
	bend[key] = p
	bendAt[key] = now
	addEvent(0, key * 32 + p)
end
function VB_SheetsBus.drum(p, p2)
	if not SheetPlayer.isPlayback() then
		addEvent(p, p > 0 and math.clamp(math.floor(tonumber(p2) or 0), 0, 127) or 0)
	end
	SheetPlayer.onDrum(p)
end

local function addPiano(key, p)
	if not recorder.on or recorder.inst ~= 4 then return end
	if key == 0 then
		recorder.sustain = p == 1
		if recorder.started then addEvent(0, p) end
		return
	end
	if p > 0 then
		local now = os.clock()
		local downs = recorder.downs
		while #downs > 0 and now - downs[1] > 1 do
			table.remove(downs, 1)
		end
		if #downs >= LIMITS.MAX_RATE_PIANO then
			recorder.skip[key] = true
			return
		end
		downs[#downs + 1] = now
		if not recorder.started then
			recorder.started = true
			addEvent(0, if recorder.sustain then 1 else 0)
		end
		recorder.held[key] = true
		addEvent(key, p)
	else
		if recorder.skip[key] then
			recorder.skip[key] = nil
			return
		end
		if not (recorder.started and recorder.held[key]) then return end
		recorder.held[key] = nil
		addEvent(key, 0)
	end
end
function VB_SheetsBus.piano(p, p2)
	if not SheetPlayer.isPlayback() then addPiano(p, p2) end
	SheetPlayer.onPiano(p, p2)
end

function Recordings.startRecording()
	if recorder.on then return false end
	if SheetPlayer.current() or SheetPlayer.isPlayback() then
		return false, "Stop the preview, play along or auto play first."
	end
	local heldInstrument = SheetPlayer.heldInstrument()
	if not heldInstrument then
		return false, "Equip your Guitar or Bass, sit at a drum kit or at a keyboard, then start recording."
	end
	recorder.on = true
	recorder.inst = heldInstrument
	recorder.events = {}
	recorder.t0 = nil
	recorder.bend = {}
	recorder.bendAt = {}
	recorder.kit = heldInstrument == 3 and VB_SheetsBus.drumKitIdx and VB_SheetsBus.drumKitIdx() or 0
	if heldInstrument == 4 then
		local v2 = VB_SheetsBus.pianoState and VB_SheetsBus.pianoState()
		recorder.kit = SheetPlayer.pianoToneIndex(v2 and v2.tone)
		recorder.sustain = v2 ~= nil and v2.sustain == true
		recorder.started = false
		recorder.held = {}
		recorder.skip = {}
		recorder.downs = {}
	end
	ui.creating = nil
	return true
end

function Recordings.stopRecording(reason)
	if not recorder.on then return end
	recorder.on = false
	if recorder.inst == 4 and recorder.started and #recorder.events > 0 then
		local t = recorder.events[#recorder.events].t
		for k in pairs(recorder.held) do
			recorder.events[#recorder.events + 1] = { t = t, a = k, b = 0 }
		end
		recorder.held = {}
	end
	local rec = { instrument = recorder.inst, kit = recorder.kit or 0, events = recorder.events }
	local ok, msg = VB_SheetsShared.validate(rec)
	ui.creating = { rec = rec, ok = ok, msg = msg, reason = reason }
	ui.sub = "Record"
	if v then v.open() end
end

local count = 0

local function dropStale(id) -- 2 equivalent calls inferred from this helper
	SheetPlayer.forget(id)
	ui.lib = nil
	ui.mine = nil
	ui.pend = nil
	if v.isShowing() then Recordings.render() end
end

local function begin(data, p)
	local id = data.id
	if p == "auto" and recorder.on then
		toast("Stop recording first (the red button at the top).", true) -- inferred equivalent call

		return
	end
	if p == "guide" and recorder.on then
		toast("Stop recording first.", true) -- inferred equivalent call
		return
	end
	count += 1
	local previousCount = count
	if p == "auto" and data.inst and SheetPlayer.heldInstrument() ~= data.inst then
		toast(SheetPlayer.needMessage(data.inst), true) -- inferred equivalent call
		return
	end

	toast("Loading...") -- inferred equivalent call

	local fetched, v2, v3 = SheetPlayer.fetch(id)
	if previousCount ~= count or not v.isShowing() then return end
	if not fetched then
		toast(v2 or "Could not load that recording.", true) -- inferred equivalent call
		if v3 then
			dropStale(id) -- inferred equivalent call
		end
		return
	end
	if p == "auto" then
		if SheetPlayer.heldInstrument() ~= fetched.rec.instrument then
			toast(SheetPlayer.needMessage(fetched.rec.instrument), true) -- inferred equivalent call
			return
		end
		local result = SheetPlayer.invoke({ action = "AutoStart", id = id, speed = 1 })
		if not result.ok then
			toast(result.message, true) -- inferred equivalent call
			if result.gone then
				dropStale(id) -- inferred equivalent call
			end
			return
		end
		v.close()
	elseif p == "guide" then
		if SheetPlayer.localSession() then SheetPlayer.stop() end
		local v4, v5 = SheetPlayer.prepareGuide(fetched.rec.instrument)
		if previousCount ~= count or not v.isShowing() then return end
		if not v4 then
			toast(v5, true) -- inferred equivalent call
			return
		end
		SheetDock.collapse()
		local v6, v7 = SheetPlayer.startTutorial(fetched, { title = data.title, id = id })
		if not v6 then
			toast(v7, true) -- inferred equivalent call
			return
		end
		if not SheetNotes.hidden then SheetNotes.open(fetched.rec, data.title) end
		v.close()
	else
		local v4, v5 = SheetPlayer.startPreview(fetched, { title = data.title, speed = 1 })
		if not v4 then
			toast(v5, true) -- inferred equivalent call
		end
	end
end

local function removeRecording(p)
	local result = SheetPlayer.invoke({ action = "Delete", id = p.id })
	if result.ok or result.gone then SheetPlayer.forget(p.id) end
	toast(result.message or "Removed.", not result.ok) -- inferred equivalent call
	ui.lib = nil
	ui.mine = nil
	ui.pend = nil
	Recordings.render()
end

local batch = {
	Approve = { doing = "Approving", done = "Approved", note = "They will appear in Browse for everybody." },
	Reject = { doing = "Rejecting", done = "Rejected", note = "The players see the reason typed in the box." },
	Delete = { doing = "Removing", done = "Removed", note = "They are deleted for good. This can't be undone." },
}
local function runBatch(list, decision)
	if ui.batch then return end
	ui.batch = true
	local v2 = batch[decision]
	local reason = ui.reason
	task.spawn(function()
		local count2 = 0
		local count3 = 0
		local v3
		local set = {}
		local function result(key, p) -- 4 equivalent calls inferred from this helper
			if p then
				count3 += 1
				v3 = p
				ui.sel[key] = true
			else
				count2 += 1
				ui.sel[key] = nil
				set[key] = true
			end
		end
		if decision == "Delete" then
			for i, item in ipairs(list) do
				local formatted, v4 = ("%s %d of %d..."):format(v2.doing, i, #list)
				toast(formatted, v4) -- inferred equivalent call
				local v5 = { action = "Delete", id = item.id }
				local result2 = SheetPlayer.invoke(v5)
				if not result2.ok and result2.message == "Please wait a moment." then
					task.wait(1.2)
					result2 = SheetPlayer.invoke(v5)
				end
				if result2.ok then
					SheetPlayer.forget(item.id)
					result(item.id) -- inferred equivalent call
				else
					result(item.id, result2.message or "Remove failed.") -- inferred equivalent call
				end
				if i < #list then task.wait(1.15) end
			end
		else
			for i = 1, #list, 40 do
				local ids = {}
				for j = i, math.min(i + 39, #list) do
					table.insert(ids, list[j].id)
				end
				local formatted, v4 = ("%s %d sheets…"):format(v2.doing, #ids)
				toast(formatted, v4) -- inferred equivalent call
				local v5 = { action = "ReviewBatch", ids = ids, decision = decision, reason = reason }
				local result2 = SheetPlayer.invoke(v5)
				if not result2.ok and result2.message == "Please wait a moment." then
					task.wait(0.55)
					result2 = SheetPlayer.invoke(v5)
				end
				for _, id in ipairs(ids) do
					if result2.ok and type(result2.errors) == "table" then
						result(id, result2.errors[id]) -- inferred equivalent call
					else
						result(id, result2.message or "Review failed.") -- inferred equivalent call
					end
				end
			end
		end
		ui.batch = false
		ui.lib = nil
		ui.mine = nil
		if ui.pend and ui.pend.res.ok then
			local cards = ui.pend.res.cards
			for i = #cards, 1, -1 do
				if set[cards[i].id] then table.remove(cards, i) end
			end
			ui.pend.at = os.clock()
		end
		local formatted = count3 == 0 and ("%s %d sheet%s."):format(v2.done, count2, count2 == 1 and "" or "s")
			or ("%s %d, %d failed: %s"):format(v2.done, count2, count3, tostring(v3))
		toast(formatted, count3 > 0) -- inferred equivalent call
		if v.isShowing() and ui.sub == "Review" then Recordings.render() end
	end)
end

function Recordings.closePreview()
	count += 1
	local localSession = SheetPlayer.localSession()
	if localSession and localSession.kind == "local" then SheetPlayer.stop() end
end
function Recordings.render()
	if v and v.isShowing() then SheetPages.render() end
end
function Recordings.build(p)
	SheetPages.build(p, {
		ui = ui, recorder = recorder, isAdmin = v.isAdmin, toast = toast, begin = begin, remove = removeRecording, gone = dropStale,
		batch = runBatch, BATCH = batch, startRecording = Recordings.startRecording, close = v.close,
	})
end
function Recordings.init(p)
	v = p
	function SheetPlayer.onResult(key, p2)
		if type(p2) == "table" and type(p2.best) == "table" then
			ui.bests = ui.bests or {}
			ui.bests[key] = p2.best
		end
	end
	SheetDock.start({ recorder = recorder, stopRecording = Recordings.stopRecording })
end

return Recordings