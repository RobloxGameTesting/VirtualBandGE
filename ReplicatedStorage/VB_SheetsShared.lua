local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))

local VBSheetsShared = {}

VBSheetsShared.VERSION = 2
function VBSheetsShared.drumBytes(p): number
	return if p == 2 then 2 else 1
end
VBSheetsShared.INSTRUMENT_NAMES = { "Guitar", "Bass", "Drums", "Piano" }
VBSheetsShared.INSTRUMENT_ID = { Guitar = 1, Bass = 2, Drums = 3, Piano = 4 }
VBSheetsShared.PIANO = 4
VBSheetsShared.GENRES = {
	"Rock", "Indie", "Pop", "Indie Pop", "Alternative Rock", "Metal", "Punk", "Jazz", "Blues", "Classical",
	"Electronic / EDM", "Lo-fi", "Hip-Hop / Rap", "R&B / Soul", "Acoustic", "Folk", "Country",
	"Anime / Game Music", "Soundtracks / OST", "Other",
}

VBSheetsShared.LIMITS = {
	MAX_DURATION = 600,
	MIN_DURATION = 3,
	MIN_EVENTS = 4,
	MAX_EVENTS = 8000,
	MAX_EVENTS_DRUMS = 10000,
	MAX_EVENTS_PIANO = 11500,
	MAX_RATE_PIANO = 40,
	MAX_B64 = 65536,
	MAX_RATE = 40,
	MAX_TITLE = 60,
	MAX_PENDING_PER_USER = 5,
	MAX_DRAFTS_PER_USER = 20,
	SUBMITS_PER_WINDOW = 3,
	SUBMIT_WINDOW = 600,
	MAX_PENDING_TOTAL = 200,
	PAGE_SIZE = 20,
}

local v = {}
local v2 = {}
for i = 1, 64 do
	local v3 = ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"):sub(i, i)
	v[i - 1] = v3
	v2[v3:byte()] = i - 1
end

function VBSheetsShared.b64encode(value)
	local v3 = {}
	for i = 1, #value, 3 do
		local v4, v5, v6 = value:byte(i, i + 2)
		local v7 = v4 * 65536 + (v5 or 0) * 256 + (v6 or 0)
		local v8 = #v3 + 1
		local v9 = v[bit32.rshift(v7, 18)]
		local v10 = v[bit32.band(bit32.rshift(v7, 12), 63)]
		local v11 = v5 and v[bit32.band(bit32.rshift(v7, 6), 63)] or "="
		v3[v8] = v9 .. v10 .. v11 .. (v6 and v[bit32.band(v7, 63)] or "=")
	end
	return table.concat(v3)
end

function VBSheetsShared.b64decode(value)
	if type(value) ~= "string" or #value == 0 or #value % 4 ~= 0 then return nil end
	local v3 = {}
	for i = 1, #value, 4 do
		local v4, v5, v6, v7 = value:byte(i, i + 3)
		local v8 = v2[v4]
		local v9 = v2[v5]
		if not (v8 and v9) then return nil end
		local v10 = v6 == 61
		local v11 = v7 == 61
		if (v10 or v11) and i + 3 ~= #value then return nil end
		if v10 and not v11 then return nil end
		local v12 = if v10 then 0 else v2[v6]
		local v13 = if v11 then 0 else v2[v7]
		if not (v12 and v13) then return nil end
		local v14 = v8 * 262144 + v9 * 4096 + v12 * 64 + v13
		v3[#v3 + 1] = string.char(bit32.rshift(v14, 16))
		if not v10 then v3[#v3 + 1] = string.char(bit32.band(bit32.rshift(v14, 8), 255)) end
		if not v11 then v3[#v3 + 1] = string.char(bit32.band(v14, 255)) end
	end
	return table.concat(v3)
end

function VBSheetsShared.checksum(value)
	local v3 = 1
	local v4 = 0
	for i = 1, #value do
		v3 = (v3 + value:byte(i)) % 65521
		v4 = (v4 + v3) % 65521
	end
	return v4 * 65536 + v3
end

function VBSheetsShared.encode(data)
	local v3 = { string.char(VBSheetsShared.VERSION, data.instrument, data.kit or 0) }
	local v4 = 0
	local v5 = data.instrument == 3
	for _, event in ipairs(data.events) do
		local v6 = math.max(v4, math.floor(event.t / 10 + 0.5))
		local v7 = v6 - v4
		v4 = v6
		if v7 < 255 then
			v3[#v3 + 1] = string.char(v7)
		else
			v3[#v3 + 1] = "\255" .. string.pack(">I2", math.min(v7, 65535))
		end
		if v5 then
			v3[#v3 + 1] = string.char(event.a, math.clamp(math.floor(tonumber(event.b) or 0), 0, 127))
		else
			v3[#v3 + 1] = string.char(event.a) .. string.pack(">I2", event.b)
		end
	end
	return table.concat(v3)
end

function VBSheetsShared.decode(value)
	if type(value) ~= "string" or #value < 3 then
		return nil, "The recording is empty or damaged."
	end
	local v3, instrument, kit = value:byte(1, 3)
	if v3 ~= 1 and v3 ~= 2 then
		return nil, "This recording uses a format version that is not supported."
	end
	local drumBytes = VBSheetsShared.drumBytes(v3)
	if instrument < 1 or instrument > 4 then return nil, "Unknown instrument." end
	local MAX_EVENTS_DRUMS = instrument == 3 and VBSheetsShared.LIMITS.MAX_EVENTS_DRUMS
		or instrument == 4 and VBSheetsShared.LIMITS.MAX_EVENTS_PIANO
		or VBSheetsShared.LIMITS.MAX_EVENTS
	local events = {}
	local total = 4
	local count = #value
	local total2 = 0
	while total <= count do
		local v4 = value:byte(total)
		total += 1
		if v4 == 255 then
			if count < total + 1 then return nil, "The recording is cut off." end
			v4 = string.unpack(">I2", value, total)
			total += 2
		end
		total2 += v4
		local v5
		if instrument == 3 then
			if count < total + drumBytes - 1 then return nil, "The recording is cut off." end
			v5 = {
				t = total2 * 10,
				a = value:byte(total),
				b = drumBytes == 2 and value:byte(total + 1) or 0,
			}
			total += drumBytes
		else
			if count < total + 2 then return nil, "The recording is cut off." end
			v5 = {
				t = total2 * 10,
				a = value:byte(total),
				b = string.unpack(">I2", value, total + 1),
			}
			total += 3
		end
		events[#events + 1] = v5
		if MAX_EVENTS_DRUMS < #events then return nil, "The recording has too many notes." end
	end
	return { instrument = instrument, kit = kit, events = events }
end
function VBSheetsShared.validate(data)
	local limits = VBSheetsShared.LIMITS
	if type(data) ~= "table" or type(data.events) ~= "table" then
		return false, "The recording is damaged."
	end
	local instrument = data.instrument
	if instrument ~= 1 and instrument ~= 2 and instrument ~= 3 and instrument ~= 4 then
		return false, "Unknown instrument."
	end
	local count = #data.events
	local MAX_EVENTS_DRUMS = instrument == 3 and limits.MAX_EVENTS_DRUMS
		or instrument == 4 and limits.MAX_EVENTS_PIANO
		or limits.MAX_EVENTS
	if count < limits.MIN_EVENTS then
		return false, "That recording is too short. Play at least a few notes."
	end
	if MAX_EVENTS_DRUMS < count then
		return false, ("Too many notes (%d). The limit is %d. Record a shorter part."):format(count, MAX_EVENTS_DRUMS)
	end
	local t = data.events[count].t
	if limits.MAX_DURATION * 1000 < t then
		return false, ("Too long. The limit is %d minutes."):format(limits.MAX_DURATION // 60)
	end
	if t < limits.MIN_DURATION * 1000 then
		return false, ("Too short. Record at least %d seconds."):format(limits.MIN_DURATION)
	end

	if instrument == 4 then
		if type(data.kit) ~= "number" or data.kit < 0 or data.kit > VB_Piano.MAX_TONE_NUMBER then
			return false, "The recording uses a tone that does not exist."
		end
		local ts = {}
		local index = 1
		local t2 = -1
		local count2 = 0
		for _, event in ipairs(data.events) do
			if type(event.t) ~= "number" or event.t < t2 then
				return false, "The notes are out of order."
			end
			t2 = event.t
			if type(event.a) ~= "number" or type(event.b) ~= "number" then
				return false, "A note in the recording is damaged."
			end
			if event.a == 0 then
				if event.b ~= 0 and event.b ~= 1 then
					return false, "A pedal move in the recording is damaged."
				end
			else
				if event.a < VB_Piano.LOWEST or event.a > VB_Piano.HIGHEST then
					return false, "A note is outside the keyboard's range."
				end
				if event.b < 0 or event.b > 127 then
					return false, "A note in the recording is damaged."
				end
				if event.b > 0 then
					count2 += 1
					ts[#ts + 1] = event.t
					while ts[index] < event.t - 1000 do
						index += 1
					end
					if #ts - index + 1 > limits.MAX_RATE_PIANO then
						return false, "Too many notes in one second. Slow the recording down."
					end
				end
			end
		end
		if count2 < limits.MIN_EVENTS then
			return false, "That recording is too short. Play at least a few notes."
		end
		return true
	end

	local low = VB_Shared.LOW
	local high = VB_Shared.HIGH
	local low2 = VB_Shared.BASS.LOW
	local high2 = VB_Shared.BASS.HIGH
	local v3 = #VB_Drums.PADS
	local index = 1
	local t2 = -1
	for i, event in ipairs(data.events) do
		if type(event.t) ~= "number" or event.t < t2 then
			return false, "The notes are out of order."
		end
		t2 = event.t
		while data.events[index].t < event.t - 1000 do
			index += 1
		end
		if i - index + 1 > limits.MAX_RATE then
			return false, "Too many notes in one second. Slow the recording down."
		end
		if instrument == 3 then
			if event.a < 0 or v3 < event.a then
				return false, "A drum pad in the recording does not exist."
			end
			if type(event.b) ~= "number" or event.b < 0 or event.b > 127 then
				return false, "A drum hit in the recording is damaged."
			end
		else
			local b = event.b
			if b < 0 or b > 65535 then return false, "A note in the recording is damaged." end
			if event.a == 0 then
				local v4 = bit32.rshift(b, 5)
				local v5 = bit32.band(b, 31)
				if v4 < 1 or (if instrument == 2 then 4 else 6) < v4 or v5 > 30 then
					return false, "A bend in the recording is damaged."
				end
			elseif b ~= 1024 then
				local v4 = bit32.band(bit32.rshift(b, 3), 7)
				local v5 = bit32.band(b, 32768) ~= 0
				if v4 < 1 or v4 > 6 then
					return false, "A note is on a string that does not exist."
				end
				if (instrument == 2) ~= v5 then
					return false, "The notes do not match the instrument."
				end
				if instrument == 2 and v4 > 4 then
					return false, "A bass note is on a string that does not exist."
				end
				local v6 = instrument == 2 and low2 or low
				local v7 = instrument == 2 and high2 or high
				if event.a < v6 or v7 < event.a then
					return false, "A note is outside the instrument's range."
				end
			end
		end
	end
	return true
end

function VBSheetsShared.summary(p)
	local count = #p.events
	if p.instrument == 4 then
		local count2 = 0
		for _, event in ipairs(p.events) do
			if event.a > 0 and event.b > 0 then count2 += 1 end
		end
		return { n = count2, dur = count > 0 and p.events[count].t / 1000 or 0 }
	end
	return { n = count, dur = count > 0 and p.events[count].t / 1000 or 0 }
end

VBSheetsShared.GROUP_GAP_MS = 45
VBSheetsShared.GROUP_SPAN_MS = 120
VBSheetsShared.GROUP_MAX = 6
function VBSheetsShared.buildSteps(p)
	local v3 = p.instrument == 3
	local steps = {}
	for _, event in ipairs(p.events) do
		local v4
		if v3 then
			v4 = event.a > 0
		elseif p.instrument == VBSheetsShared.PIANO then
			v4 = event.a > 0 and event.b > 0
		else
			v4 = event.a > 0 and event.b ~= 1024
		end
		if v4 then
			local step = steps[#steps]
			local v5 = step
				and #step.items < VBSheetsShared.GROUP_MAX
				and event.t - step.tl <= VBSheetsShared.GROUP_GAP_MS
				and event.t - step.t0 <= VBSheetsShared.GROUP_SPAN_MS
			local found = false
			if v5 then
				for _, item in ipairs(step.items) do
					if item.a == event.a then
						found = true
						break
					end
				end
			end

			if v5 and not found then
				step.items[#step.items + 1] = { a = event.a, b = event.b }
				step.tl = event.t
			else
				steps[#steps + 1] = {
					t0 = event.t,
					tl = event.t,
					items = {
						{ a = event.a, b = event.b },
					},
				}
			end
		end
	end
	return steps
end

VBSheetsShared.PLAY = {
	DAILY_CAP = 300, MIN_COINS = 10, MAX_COINS = 40, STEPS_PER_COIN = 8,

	GRADE_PAY = { S = 1, A = 0.8, B = 0.6, C = 0.4, D = 0 },
	WINDOW_PAY = { 0.75, 1, 1.25 },
	MIN_COMPLETE = 0.5,
	SEC_PER_STEP = 0.08,
}

function VBSheetsShared.playResult(data)
	local play = VBSheetsShared.PLAY
	local v3 = math.max(1, data.steps or 1)
	local clamped = math.clamp((v3 - (data.skipped or 0)) / v3, 0, 1)
	local v4 = (data.hits or 0) + (data.mistakes or 0)
	local accuracy = v4 > 0 and (data.hits or 0) / v4 or 0
	local v5 = data.rhythm and data.rhythm / 100 or accuracy
	local pct = clamped * (0.65 * accuracy + 0.35 * v5)
	local grade

	if pct >= 0.95 then
		grade = "S"
	elseif pct >= 0.85 then
		grade = "A"
	elseif pct >= 0.7 then
		grade = "B"
	elseif pct >= 0.5 then
		grade = "C"
	else
		grade = "D"
	end
	local v6 = play.WINDOW_PAY[data.window] or 1
	local clamped2 = 0
	if play.MIN_COMPLETE <= clamped then
		local clamped3 = math.clamp(math.floor(v3 / play.STEPS_PER_COIN + 0.5), play.MIN_COINS, play.MAX_COINS)
		clamped2 = math.clamp(math.floor(clamped3 * play.GRADE_PAY[grade] * v6 + 0.5), 0, play.MAX_COINS)
	end
	return {
		pct = pct,
		grade = grade,
		score = math.floor(pct * 100000 * v6 + 0.5),
		coins = clamped2,
		accuracy = accuracy,
		completion = clamped,
	}
end
VBSheetsShared.GRADE_COLORS = {
	S = Color3.fromRGB(255, 205, 60),
	A = Color3.fromRGB(110, 230, 140),
	B = Color3.fromRGB(110, 170, 255),
	C = Color3.fromRGB(255, 160, 70),
	D = Color3.fromRGB(255, 110, 110),
}

function VBSheetsShared.fmtTime(p): string
	p = math.max(0, math.floor(p + 0.5))
	return ("%d:%02d"):format(p // 60, p % 60)
end

VBSheetsShared.NOTES_LINE_MS = 4000
VBSheetsShared.NOTES_PAGE = 4000

function VBSheetsShared.markBends(p, list)
	if p.instrument ~= 1 and p.instrument ~= 2 then return list end
	local count = 0
	for _, event in ipairs(p.events) do
		while list[count + 1] and list[count + 1].t0 <= event.t do
			count += 1
		end
		local v3 = event.a == 0 and bit32.band(event.b, 31) or 0
		if v3 > 0 then
			local v4 = bit32.rshift(event.b, 5)
			local flag = false
			for i = count, math.max(1, count - 12), -1 do
				for _, item in ipairs(list[i].items) do
					if bit32.band(bit32.rshift(item.b, 3), 7) == v4 then
						flag = true
						item.bend = math.max(item.bend or 0, v3 / 10)
					end
				end
				if flag then
					break
				end
			end
		end
	end

	return list
end

function VBSheetsShared.sheetLines(list, callback)
	local result = {}
	local v3, lastValue
	for i, item in ipairs(list) do
		local v4 = item.t0 // VBSheetsShared.NOTES_LINE_MS
		if v4 ~= lastValue then
			if v3 then result[#result + 1] = table.concat(v3, "  ") end
			lastValue = v4
			v3 = { VBSheetsShared.fmtTime(item.t0 // 1000) .. " |" }
		end
		local entries = {}
		for j, item2 in ipairs(item.items) do
			entries[j] = callback(item2)
		end
		v3[#v3 + 1] = #entries > 1 and "[" .. table.concat(entries, "+") .. "]" or entries[1]
		if i % 1000 == 0 then task.wait() end
	end
	if v3 then result[#result + 1] = table.concat(v3, "  ") end
	return result
end
function VBSheetsShared.textPages(list, p)
	local result = {}
	local v3 = ""
	for _, item in ipairs(list) do
		if v3 ~= "" and p < #v3 + #item + 1 then
			result[#result + 1] = v3
			v3 = ""
		end
		while p < #item do
			result[#result + 1] = item:sub(1, p)
			item = item:sub(p + 1)
		end
		v3 = v3 == "" and item or v3 .. "\n" .. item
	end
	if v3 ~= "" then result[#result + 1] = v3 end
	return result
end

function VBSheetsShared.loopBounds(p, p2, p3)
	if not (p and p2) then return nil end
	local v3 = math.min(p, p2)
	local v4 = math.max(p, p2)
	return v3, math.max(v4, v3 + p3)
end

return VBSheetsShared