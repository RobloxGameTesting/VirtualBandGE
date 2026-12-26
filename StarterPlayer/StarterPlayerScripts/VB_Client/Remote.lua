local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local VB_Settings = require(ReplicatedStorage:WaitForChild("VB_Settings"))
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local VB_Note = ReplicatedStorage:WaitForChild("VB_Note")
local VB_JamSync = require(ReplicatedStorage:WaitForChild("VB_JamSync"))

local player = State.player
local PEDALS = State.PEDALS

local VB_PlayerMix = require(ReplicatedStorage:WaitForChild("VB_PlayerMix"))

local Remote = {}

local valuesByKey = {}
Remote.remote = valuesByKey
local v = {}

function Remote.applyRemoteVolume(data)
	local vol = data.vol
	VB_PlayerMix.set(data.uid, data.vol)
	local comp = data.comp or 1
	for _, group in ipairs(data.groups) do
		group.group.Volume = group.base * vol * comp * VB_PlayerMix.level(data.uid)
	end
end

VB_PlayerMix.changed:Connect(function(key)
	if valuesByKey[key] then Remote.applyRemoteVolume(valuesByKey[key]) end
end)

function Remote.applyRemotePedals(state)
	local playerByUserId = Players:GetPlayerByUserId(state.uid)
	local VB_Pedals = playerByUserId and playerByUserId:GetAttribute("VB_Pedals")
	local parts = type(VB_Pedals) == "string" and VB_Pedals:split(";") or {}
	local want = {}
	for i, pedal in ipairs(PEDALS) do
		local parts2 = parts[i] and parts[i]:split(",") or {}
		local v2 = parts2[1] == "1"
		state.using[pedal.id] = v2
		state.knobs[pedal.id] = {}
		local v3 = {}
		for j, param in ipairs(pedal.params) do
			local v4 = tonumber(parts2[j + 1])
			if v4 then
				v4 = math.clamp(v4, 0, 1)
				state.knobs[pedal.id][j] = v4
				v3[param.prop] = State.valueAt(param, v4)
			end
		end
		if v2 and not state.off then want[pedal.id] = v3 end
	end
	state.want = want
	state.order = VB_Settings.orderFromText(parts[#VB_Settings.PEDALS + 1])
	for _, group in ipairs(state.groups) do
		Audio.dressGroup(group, want, state.order)
	end
	state.comp = Audio.pedalGain(function(key) return state.using[key] and not state.off end)

	local frozen = state.using.freeze == true and not state.off
	if frozen ~= (state.frozen == true) then
		state.frozen = frozen
		local freezeKnobs = Audio.freezeKnobs(state.knobs.freeze)
		if frozen then
			Audio.freezeCapture(state.uid .. "_", freezeKnobs, true)
		else
			Audio.freezeRelease(state.uid .. "_", freezeKnobs.decay)
		end
	end
	Remote.applyRemoteVolume(state)
	if state.onChange then state.onChange() end
end

function Remote.remoteFor(userId)
	local v2 = valuesByKey[userId]
	if v2 then return v2 end
	local v3 = v[userId]
	local v4 = {
		uid = userId,
		groups = {},
		byTone = {},
		want = {},
		lastUsed = os.clock(),
		vol = v3 and v3.vol or 1,
		off = v3 and v3.off or false,
		using = {},
		knobs = {},
		gain = Audio.hearGain(userId),
	}
	valuesByKey[userId] = v4
	function v4.getGroup(key)
		v4.lastUsed = os.clock()
		local v5 = v4.byTone[key]
		if not v5 then
			v5 = Audio.makeGroup("VB_" .. userId .. "_", key, true)
			Audio.dressGroup(v5, v4.want, v4.order)
			v5.group.Volume = v5.base * v4.vol * (v4.comp or 1) * VB_PlayerMix.level(userId)
			v4.byTone[key] = v5
			v4.groups[#v4.groups + 1] = v5
		end
		return v5
	end
	local playerByUserId = Players:GetPlayerByUserId(userId)
	local function readTheirVolume() -- 1 equivalent call inferred from this helper
		v4.theirVol = math.clamp(playerByUserId and tonumber(playerByUserId:GetAttribute("VB_Volume")) or 1, 0.1, 1.5)
	end

	readTheirVolume() -- inferred equivalent call

	if playerByUserId then
		playerByUserId:GetAttributeChangedSignal("VB_Volume"):Connect(readTheirVolume)
	end

	local function readTheirFeel() -- 1 equivalent call inferred from this helper
		v4.feel = VB_Settings.parseFeelText(playerByUserId and playerByUserId:GetAttribute("VB_Feel"))
			or VB_Settings.sanitizeFeel(nil)
	end

	readTheirFeel() -- inferred equivalent call

	if playerByUserId then
		playerByUserId:GetAttributeChangedSignal("VB_Feel"):Connect(readTheirFeel)
	end
	if playerByUserId then
		playerByUserId:GetAttributeChangedSignal("VB_Pedals"):Connect(function()
			Remote.applyRemotePedals(v4)
		end)
	end
	Remote.applyRemoteVolume(v4)
	Remote.applyRemotePedals(v4)
	return v4
end

Players.PlayerRemoving:Connect(function(player2)
	local v2 = valuesByKey[player2.UserId]
	if not v2 then return end
	v[player2.UserId] = { vol = v2.vol, off = v2.off }
	valuesByKey[player2.UserId] = nil
	task.delay(8, function()
		for _, group in ipairs(v2.groups) do
			group.group:Destroy()
		end
	end)
end)

local entries = {}
local v2 = {}

local VB_Whammy = ReplicatedStorage:WaitForChild("VB_Whammy")

VB_Whammy.OnClientEvent:Connect(function(value, value2)
	if typeof(value) ~= "number" or typeof(value2) ~= "number" or value2 ~= value2 then return end
	if value == player.UserId then return end
	local v3 = valuesByKey[value]
	local off = v3 and v3.off or v[value] and v[value].off
	if off then return end
	Audio.setBend(value, math.clamp(value2, -360, 360) / 10)
end)

local VB_Wah = ReplicatedStorage:WaitForChild("VB_Wah")
VB_Wah.OnClientEvent:Connect(function(value, value2)
	if typeof(value) ~= "number" or typeof(value2) ~= "number" or value2 ~= value2 or value == player.UserId then
		return
	end
	local v3 = valuesByKey[value]
	if not v3 or v3.off then return end
	local sweep = math.clamp(value2, 0, 100) / 100
	if v3.want.wah then v3.want.wah.Sweep = sweep end
	for _, group in ipairs(v3.groups) do
		if group.fx and group.fx.wah then group.fx.wah.Sweep = sweep end
	end
end)

local function onNote(value, value2, value3, value4, p, value5)
	if
		typeof(value) ~= "number"
		or value == player.UserId
		or typeof(value2) ~= "number"
		or typeof(value3) ~= "number"
	then
		return
	end
	if typeof(value4) ~= "number" then value4 = 0 end
	local oct = typeof(value5) == "number"
		and value5 == value5
		and { vol = math.clamp(value5, 0, 1), shift = 0, loopReplay = true, tag = 65 }
		or nil
	local serverTimeNow = workspace:GetServerTimeNow()
	local slot = value .. "_" .. bit32.band(bit32.rshift(value4, 3), 7)
	local v3 = VB_JamSync.playAt(value, value3, p)
	local remoteFor = Remote.remoteFor(value)
	local holdKey = not oct and "r" .. value .. ":" .. math.floor(value2) or nil
	if holdKey then v2[holdKey] = v3 end
	if v3 <= serverTimeNow then
		Audio.play(value2, value4, slot, remoteFor, oct, nil, holdKey)
	else
		entries[#entries + 1] = {
			t = v3,
			midi = value2,
			fx = value4,
			slot = slot,
			src = remoteFor,
			holdKey = holdKey,
			oct = oct,
		}
	end
end

VB_Note.OnClientEvent:Connect(function(value, midi, value2, value3, p, value4)
	if typeof(midi) == "table" then
		for _, item in ipairs(midi) do
			if type(item) == "table" then onNote(value, item[1], item[2], item[3], p, item[4]) end
		end
		return
	end
	onNote(value, midi, value2, value3, p, value4)
end)

local VB_NoteRelease = ReplicatedStorage:WaitForChild("VB_NoteRelease", 10)
if VB_NoteRelease then
	VB_NoteRelease.OnClientEvent:Connect(function(value, value2, value3, p)
		if
			typeof(value) ~= "number"
			or value == player.UserId
			or typeof(value2) ~= "number"
			or typeof(value3) ~= "number"
		then
			return
		end
		local _serverTimeNow = workspace:GetServerTimeNow()
		local release = "r" .. value .. ":" .. math.floor(value2)
		local v3 = VB_JamSync.playAt(value, value3, p)
		v3 = math.max(v3, (v2[release] or 0) + 0.01)
		entries[#entries + 1] = { t = v3, release = release }
	end)
end
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	local serverTimeNow = workspace:GetServerTimeNow()
	local index = 1
	while index <= #entries do
		local v3 = entries[index]
		if v3.t <= serverTimeNow then
			if v3.release then
				Audio.release(v3.release)
			else
				Audio.play(v3.midi, v3.fx, v3.slot, v3.src, v3.oct, nil, v3.holdKey)
			end
			table.remove(entries, index)
		else
			index += 1
		end
	end

	elapsed += dt
	if elapsed < 0.1 then return end
	elapsed = 0
	for k, v3 in pairs(valuesByKey) do
		if v3.groups[1] and os.clock() - v3.lastUsed > 30 then
			for _, group in ipairs(v3.groups) do
				group.group:Destroy()
			end
			table.clear(v3.groups)
			table.clear(v3.byTone)
		end
		local hearGain = Audio.hearGain(k)
		if math.abs(hearGain - v3.gain) > 0.004 then
			v3.gain = hearGain
			Remote.applyRemoteVolume(v3)
		end
	end
end)

return Remote