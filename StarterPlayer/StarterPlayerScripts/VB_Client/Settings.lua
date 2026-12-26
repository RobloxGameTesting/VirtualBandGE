local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local PedalBoard = require(script.Parent.PedalBoard)
local VB_Settings = require(ReplicatedStorage:WaitForChild("VB_Settings"))
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local StrumData = require(script.Parent.StrumData)

local Settings = {}

local VB_SaveSettings
local flag = false
local flag2 = false
local flag3 = false

local function round2(p): number -- 2 equivalent calls inferred from this helper
	return math.floor(p * 100 + 0.5) / 100
end

function Settings.collect()
	local phone = VB_AutoLayout.isPhone()
	local pedals = {}
	for _, pedal in ipairs(State.PEDALS) do
		local v = {}
		for i, param in ipairs(pedal.params) do
			v[i] = round2(param.v) -- inferred equivalent call
		end
		pedals[pedal.id] = { on = State.pedalOn[pedal.id] == true and not State.pedalHold[pedal.id], k = v }
	end
	return {
		v = VB_Settings.VERSION,
		tuning = State.tuningIdx,
		stringTune = table.clone(State.stringTune),
		tone = State.toneIdx,
		acousticTone = State.acousticToneIdx,
		phinTone = State.phinToneIdx,
		phinTuning = State.phinTuningIdx,
		volume = round2(State.volume), -- inferred equivalent call
		uiSize = not phone and State.uiSize or nil,
		phoneSize = phone and State.uiSize or nil,
		neck = State.neck,
		pianoLayout = State.pianoLayout,
		pianoKeySize = State.pianoKeySize,
		autoPlug = State.autoPlug == true,
		bassStrings = State.bassStringsUser or State.bassStrings or 4,
		ampTip = State.ampTipSeen == true or nil,
		drums = State.drums,
		strum = StrumData.get(),
		feel = State.feel,
		easy = State.easy,
		pedals = pedals,
		pedalOrder = table.clone(State.pedalOrder),
		pedalHold = table.clone(State.pedalHold),
		pedalSets = table.clone(State.pedalSets),
		pedalPaint = table.clone(State.pedalPaint),
	}
end

local function send() -- 2 equivalent calls inferred from this helper
	if VB_SaveSettings then VB_SaveSettings:FireServer(Settings.collect()) end
end

local function markDirty()
	if not flag then return end
	flag2 = true
	if flag3 then return end
	flag3 = true
	task.delay(2.5, function()
		flag3 = false
		if flag2 then
			flag2 = false
			send() -- inferred equivalent call
		end
	end)
end

function Settings.flush()
	if flag and flag2 then
		flag2 = false
		send() -- inferred equivalent call
	end
end

local function apply(data)
	local v = VB_Settings.sanitize(data)
	if v.tuning and v.tuning <= #State.TUNINGS then State.tuningIdx = v.tuning end
	if v.tone and State.isGuitarTone(v.tone) then State.toneIdx = v.tone end
	if v.acousticTone then State.acousticToneIdx = v.acousticTone end
	if v.phinTone then State.phinToneIdx = v.phinTone end
	if v.phinTuning then State.phinTuningIdx = v.phinTuning end
	if v.stringTune then
		State.stringTune = table.clone(v.stringTune)
		State.stringTune[7] = State.stringTune[7] or 0
	end
	if v.volume then State.volume = v.volume end
	if v.autoPlug ~= nil then State.autoPlug = v.autoPlug end
	if v.pianoLayout then State.pianoLayout = v.pianoLayout end
	if v.pianoKeySize then State.pianoKeySize = v.pianoKeySize end
	if v.bassStrings then
		State.bassStringsUser = v.bassStrings
	end

	if v.ampTip then State.ampTipSeen = true end
	State.hook("ampSetting")
	local uiSize = v.uiSize
	if VB_AutoLayout.isPhone() then uiSize = v.phoneSize or 3 end
	if uiSize then
		State.uiSize = uiSize
		State.hook("applyScale")
	end
	if v.neck then State.neck = v.neck end
	if v.drums then
		State.drums = v.drums
		State.hook("applyDrums")
	end
	State.easy = v.easy or {}
	State.hook("applyEasy", next(v) ~= nil)
	if v.feel then State.feel = v.feel end
	State.sendFeel()
	if v.strum then
		StrumData.adopt(v.strum)
		State.hook("strumConfig")
	end
	if v.pedalHold then State.pedalHold = table.clone(v.pedalHold) end
	PedalBoard.setOrder(v.pedalOrder or State.pedalOrder, true)
	if v.pedalSets then State.pedalSets = v.pedalSets end
	if v.pedalPaint then State.pedalPaint = v.pedalPaint end
	PedalBoard.repaint()
	if v.pedals then
		for _, pedal in ipairs(State.PEDALS) do
			local pedal2 = v.pedals[pedal.id]
			if pedal2 then
				State.pedalOn[pedal.id] = pedal2.on
				for i, param in ipairs(pedal.params) do
					if pedal2.k[i] and param.ui then
						PedalBoard.setKnob(pedal, param, param.ui, pedal2.k[i], true)
					end
				end
			end
		end
	end
	Audio.applyPedals()
	State.hook("refreshUI")
end

function Settings.start()
	State.onChanged = markDirty
	State.flushSettings = Settings.flush

	if
		not VB_Settings.matchesPedals(State.PEDALS)
		or VB_Settings.TUNING_COUNT ~= #State.TUNINGS
		or VB_Settings.TONE_COUNT ~= #State.TONES
	then
		warn("[VB] VB_Settings does not match the tunings / tones / pedals in State. Update VB_Settings (see INSTALL.md). Saved settings are switched off.")
		return
	end

	local VB_GetSettings = ReplicatedStorage:WaitForChild("VB_GetSettings", 15)
	VB_SaveSettings = ReplicatedStorage:WaitForChild("VB_SaveSettings", 15)
	if not (VB_GetSettings and VB_SaveSettings) then
		warn("[VB] VB_SettingsServer is not running (VB_GetSettings / VB_SaveSettings not found), so settings are not saved.")
		VB_SaveSettings = nil
		return
	end

	local success, result = pcall(function() return VB_GetSettings:InvokeServer() end)
	if success and type(result) == "table" then
		apply(result.data)
		if result.ok ~= true then
			warn("[VB] your saved settings could not be loaded right now; the server keeps trying and will not overwrite them")
		end
	else
		warn("[VB] could not ask the server for saved settings: " .. tostring(result))
	end
	flag = true
end

return Settings