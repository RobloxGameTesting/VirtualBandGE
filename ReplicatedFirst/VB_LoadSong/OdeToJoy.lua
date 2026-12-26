local OdeToJoy = {
	title = "Ode to Joy",
	composer = "Ludwig van Beethoven",
	year = 1824,
	bpm = 132,
	sections = {},
	drums = {},
	lead = {},
	rhythm = {},
	bass = {},
	keys = {},
}

local v = { C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11 }
local function midi(value) -- 1 equivalent call inferred from this helper
	local match, v2, v3 = value:match("^(%a)(#?)(%d)$")
	return v[match] + (v2 == "#" and 1 or 0) + (tonumber(v3) + 1) * 12
end
local function at(p, value) -- 18 equivalent calls inferred from this helper
	return (p - 1) * (20 / 11) + (value or 0) * (5 / 11)
end
local function line(count, value, fn)
	for k in value:gmatch("[^|]+") do
		local total = 0
		for k2, v2 in k:gmatch("(%S+):([%d%.]+)") do
			local v3 = tonumber(v2)
			if k2 ~= "-" then
				fn(at(count, total), v3 * (5 / 11), midi(k2), total) -- inferred equivalent call
			end
			total += v3
		end
		assert(math.abs(total - 4) < 1e-6, "bar " .. count .. " is not 4 beats: " .. k)
		count += 1
	end
end

local v2 = {}
local function chords(p, value) -- 20 equivalent calls inferred from this helper
	local index = (p - 1) * 2
	for k in value:gmatch("%S+") do
		index += 1
		v2[index] = k
	end
end
local function chord(p, p2) -- 13 equivalent calls inferred from this helper
	return v2[(p - 1) * 2 + (p2 >= 2 and 2 or 1)]
end

local v3 = {
	D = {
		{ 2, 5 },
		{ 3, 7 },
		{ 4, 7 },
	}, A = {
		{ 1, 5 },
		{ 2, 7 },
		{ 3, 7 },
	}, Bm = { { 1, 7 }, { 2, 9 }, { 3, 9 } },
	G = {
		{ 1, 3 },
		{ 2, 5 },
		{ 3, 5 },
	}, ["F#m"] = {
		{ 1, 2 },
		{ 2, 4 },
		{ 3, 4 },
	},
}
local v4 = {
	D = {
		{ 3, 0 },
		{ 4, 2 },
		{ 5, 3 },
		{ 6, 2 },
	}, A = {
		{ 2, 0 },
		{ 4, 2 },
		{ 5, 2 },
		{ 6, 0 },
	}, Bm = { { 2, 2 }, { 4, 4 }, { 5, 3 }, { 6, 2 } },
	G = {
		{ 1, 3 },
		{ 4, 0 },
		{ 5, 3 },
		{ 6, 3 },
	}, ["F#m"] = {
		{ 1, 2 },
		{ 4, 2 },
		{ 5, 2 },
		{ 6, 2 },
	},
}
local v5 = { D = { 2, 5 }, A = { 1, 5 }, Bm = { 1, 7 }, G = { 1, 3 }, ["F#m"] = { 1, 2 } }
local v6 = { D = { 3, 7 }, A = { 2, 7 }, Bm = { 2, 9 }, G = { 2, 5 }, ["F#m"] = { 2, 4 } }
local v7 = { D = { 38, 45 }, A = { 45, 52 }, Bm = { 47, 54 }, G = { 43, 50 }, ["F#m"] = { 42, 49 } }
local v8 = { D = { 62, 66, 69 }, A = { 61, 64, 69 }, Bm = { 62, 66, 71 }, G = { 62, 67, 71 }, ["F#m"] = {
		61,
		66,
		69,
	} }
local v9 = { 40, 45, 50, 55, 59, 64 }
local v10 = { 28, 33, 38, 43 }

local function pick(p, p2, p3, p4, list, list2, p5)
	local v11 = {}
	for i, item in ipairs(list) do
		v11[i] = { item[1], item[2], p5[item[1]] + item[2] }
	end
	local v12 = #list2 + 1
	list2[v12] = { p, p2, p3, p4, v11 }
end
local v11 = 7
local function leadNote(p, p2, p3, p4, value)
	local v12, v13
	for i = 1, 6 do
		local v14 = p3 - v9[i]

		if not (v14 >= 0 and v14 <= 15) then
			continue
		end

		local v15 = math.abs(v14 - v11) + math.abs(v14 - 7) * 0.35 + (if v14 == 0 then 3 else 0)
		if not v13 or v15 < v13 then
			v12 = { i, v14 }
			v13 = v15
		end
	end

	if v12[2] > 0 then v11 = v12[2] end
	pick(p, p2 * 0.94, p4, value or "lead", { v12 }, OdeToJoy.lead, v9)
end
local function drum(p, p2, p3, value) -- 4 equivalent calls inferred from this helper
	OdeToJoy.drums[#OdeToJoy.drums + 1] = { at(p, p2 / 4), p3, value or 90 } -- inferred equivalent call
end
local function grid(p, p2, value, value2)
	for i = 1, #value do
		local v12 = value:sub(i, i)
		if v12 ~= "." then
			drum(p, i - 1, p2, (value2 or 90) * (v12 == "o" and 0.6 or v12 == "X" and 1.3 or 1)) -- inferred equivalent call
		end
	end
end
local function key(p, key2, cx, p2, p3) -- 11 equivalent calls inferred from this helper
	OdeToJoy.keys[#OdeToJoy.keys + 1] = { p, key2, cx, p2, p3 }
end

local function chug(p, value)
	for i = 0, 7 do
		local v12 = v3[chord(p, i / 2)] -- inferred equivalent call
		local v13 = i % 4 == 0
		pick(
			at(p, i / 2), -- inferred equivalent call
			(v13 and 0.9 or 0.45) * (5 / 11),
			(v13 and 92 or 78) * (value or 1),
			v13 and "crunch" or "mute",
			v13 and v12 or { v12[1], v12[2] },
			OdeToJoy.rhythm,
			v9
		)
	end
end
local function strum(p)
	for _, v12 in ipairs({ 0, 1, 1.5, 2, 3, 3.5 }) do
		pick(
			at(p, v12), -- inferred equivalent call
			(v12 % 2 == 0 and 0.95 or 0.47) * (5 / 11),
			if v12 % 2 == 0 then 100 else 84,
			"crunch",
			v3[chord(p, v12)], -- inferred equivalent call
			OdeToJoy.rhythm,
			v9
		)
	end
end
local function hold(p, list, p2, p3, p4, value)
	local v12 = chord(p, 1) == chord(p, 3) -- inferred equivalent call

	for i = 0, if v12 then 0 else 2, 2 do
		local v13 = p2[chord(p, i)] -- inferred equivalent call

		pick(
			at(p, i), -- inferred equivalent call
			(v12 and 3.9 or 1.9) * (5 / 11),
			value or 90,
			p4,
			list == OdeToJoy.bass and { v13 } or v13,
			list,
			p3
		)
	end
end

local v12 = { 1, 2, 3, 4, 3, 2, 3, 4 }
local function arp(p, value)
	value = value or 80
	for i = 0, 7 do
		local v13 = v4[chord(p, i / 2)] -- inferred equivalent call
		pick(
			at(p, i / 2), -- inferred equivalent call
			0.43181818181818177,
			i % 4 == 0 and value or value * 0.85,
			"clean",
			{ v13[v12[i + 1]] },
			OdeToJoy.lead,
			v9
		)
	end
end
local function bassEighths(p, p2)
	for i = 0, 7 do
		local v13 = chord(p, i / 2) -- inferred equivalent call
		local v14 = p2 and (i == 3 or i == 7) and v6[v13] or v5[v13]
		pick(at(p, i / 2), 0.2090909090909091, if i % 2 == 0 then 96 else 80, "bass", { v14 }, OdeToJoy.bass, v10) -- inferred equivalent call
	end
end

local function bassPulse(p)
	for _, v13 in ipairs({ 0, 1.5, 2, 3.5 }) do
		pick(
			at(p, v13), -- inferred equivalent call
			(v13 % 2 == 0 and 1.4 or 0.45) * (5 / 11),
			if v13 % 2 == 0 then 94 else 78,
			"bass",
			{ v5[chord(p, v13)] }, -- inferred equivalent call
			OdeToJoy.bass,
			v10
		)
	end
end
local function pad(p, p2, value)
	for i = 0, 2, 2 do
		local v13 = chord(p, i) -- inferred equivalent call
		local v14 = {}
		for j, v15 in ipairs(v8[v13]) do
			v14[j] = v15 + (value or 0)
		end
		key(at(p, i), 37 / 44, p2, "L", v7[v13]) -- inferred equivalent call
		key(at(p, i), 37 / 44, p2, "R", v14) -- inferred equivalent call
	end
end
local function low(p, p2)
	for i = 0, 2, 2 do
		key( -- inferred equivalent call
			at(p, i), -- inferred equivalent call
			37 / 44,
			p2,
			"L",
			v7[chord(p, i)] -- inferred equivalent call
		)
	end
end
local function pump(p, p2)
	low(p, p2)
	for i = 0, 3 do
		local v13 = {}
		for j, v14 in ipairs(v8[chord(p, i)]) do -- inferred equivalent call
			v13[j] = v14 + 12
		end
		key(at(p, i), 4 / 11, i % 2 == 0 and p2 or p2 * 0.85, "R", v13) -- inferred equivalent call
	end
end
local function roll(p, p2)
	low(p, p2)
	for i = 0, 7 do
		local v13 = v8[chord(p, i / 2)] -- inferred equivalent call
		key(at(p, i / 2), 0.40909090909090906, p2 * (if i % 4 == 0 then 1 else 0.85), "R", { -- inferred equivalent call
			({ v13[1], v13[2], v13[3], v13[2] + 12 })[i % 4 + 1],
		})
	end
end
local function beat(p, value)
	local v13

	if value:find("!", 1, true) then
		v13 = "CrashLeft"
	elseif value:find("?", 1, true) then
		v13 = "CrashRight"
	end
	value = value:match("%a+")
	if v13 then
		drum(p, 0, v13, 100) -- inferred equivalent call
	end
	if value == "verse" then
		grid(p, "HiHatClosed", (v13 and "." or "x") .. ".o.x.o.x.o.x.o.")
		grid(p, "Snare", "....x.......x...")
		grid(p, "Kick", p % 2 == 0 and "x.....x.x......." or "x.......x.x.....")
	elseif value == "drive" then
		grid(p, "HiHatOpen", v13 and "....x...x...x..." or "x...x...x...x...", 96)
		grid(p, "Snare", "....X.......X...")
		grid(p, "Kick", p % 2 == 0 and "x..x..x.x.x....." or "x.....x.x.x.....")
	elseif value == "ride" then
		grid(p, "Ride", (v13 and "." or "x") .. ".o.x.o.x.o.x.o.", 96)
		grid(p, "Snare", "....X..o....X...")
		grid(p, "Kick", p % 2 == 0 and "x.x...x.x.x....." or "x.....x.x..x....")
	elseif value == "half" then
		grid(p, "HiHatClosed", (v13 and "." or "x") .. "...x...x...x...")
		grid(p, "SnareSide", "........x.......")
		grid(p, "Kick", "x.........x.....")
	elseif value == "fill" then
		grid(p, "HiHatClosed", "x.o.x.o.........")
		grid(p, "Snare", "....x...xx......")
		grid(p, "Kick", "x.......x...x...")
		grid(p, "Tom1", "..........xx....")
		grid(p, "Tom2", "............xx..")
		grid(p, "Tom3", "..............xX")
	end
end

local function section(p, children, p2) -- 10 equivalent calls inferred from this helper
	OdeToJoy.sections[#OdeToJoy.sections + 1] = { at(p), children, p2 } -- inferred equivalent call
end
local function each(p, limit, fn)
	for i = p, limit do
		fn(i)
	end
end
section(1, "Intro", "keys") -- inferred equivalent call
chords(1, "D D Bm Bm G G A A") -- inferred equivalent call
chords(5, "D D Bm Bm G G A A") -- inferred equivalent call
each(1, 8, function(p) roll(p, if p < 5 then 66 else 80) end)
local function fn(p) -- 2 equivalent calls inferred from this helper
	grid(p, "HiHatClosed", "x...x...x...x...", 60)
end

fn(3) -- inferred equivalent call
fn(4) -- inferred equivalent call
grid(4, "Snare", "............ooxx", 85)
section(5, "Band in", "wide") -- inferred equivalent call

beat(5, "verse!")
chug(5, 0.9)
bassEighths(5)
arp(5)
beat(6, "verse")
chug(6, 0.9)
bassEighths(6)
arp(6)
beat(7, "verse")
chug(7, 0.9)
bassEighths(7)
arp(7)
beat(8, "fill")
chug(8, 0.9)
bassEighths(8)
arp(8)
section(9, "Verse 1", "left") -- inferred equivalent call
chords(9, "D D A A Bm Bm A A") -- inferred equivalent call
chords(13, "D D A A G G A D") -- inferred equivalent call
line(
	9,
	"F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | F#4:1.5 E4:.5 E4:2|F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | E4:1.5 D4:.5 D4:2",
	function(p, p2, p3)
		key(p, p2 * 0.92, 92, "R", { p3, p3 + 12 }) -- inferred equivalent call
	end
)
each(9, 16, function(p)
	low(p, 74)
	beat(p, p == 9 and "verse?" or p == 16 and "fill" or "verse")
	chug(p, 0.9)
	bassPulse(p)
	arp(p, 70)
end)
section(17, "Verse 2", "right") -- inferred equivalent call
chords(17, "A D A Bm A F#m G A") -- inferred equivalent call
chords(21, "D D A A G G A D") -- inferred equivalent call
line(
	17,
	"E4:1 E4:1 F#4:1 D4:1 | E4:1 F#4:.5 G4:.5 F#4:1 D4:1 | E4:1 F#4:.5 G4:.5 F#4:1 E4:1 | D4:1 E4:1 A3:2|F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | E4:1.5 D4:.5 D4:2",
	function(p, p2, p3) leadNote(p, p2, p3, 90) end
)
each(17, 24, function(p)
	beat(p, p == 17 and "verse!" or p == 24 and "fill" or "verse")
	chug(p)
	bassEighths(p)
	pad(p, 72)
end)
section(25, "Build", "drums") -- inferred equivalent call
chords(25, "A A A A A A A A") -- inferred equivalent call

local function fn2(p) -- 4 equivalent calls inferred from this helper
	local v13 = p - 25
	bassEighths(p)
	chug(p, 0.8 + v13 * 0.08)
	pump(p, 66 + v13 * 8)
	grid(p, "Kick", "x...x...x...x...", 80 + v13 * 5)
	grid(
		p,
		"Snare",
		p < 27 and "x...x...x...x..." or p == 27 and "x.x.x.x.x.x.x.x." or "xxxxxxxxxxxxxxxx",
		58 + v13 * 12
	)
end

fn2(25) -- inferred equivalent call
fn2(26) -- inferred equivalent call
fn2(27) -- inferred equivalent call
fn2(28) -- inferred equivalent call

line(
	25,
	"A3:1 B3:1 C#4:2 | C#4:1 D4:1 E4:2 | E4:1 F#4:1 G4:2 | A4:1 B4:1 C#5:2",
	function(p, p2, p3) leadNote(p, p2, p3, 88) end
)
section(29, "Chorus", "wide") -- inferred equivalent call
chords(29, "D D A A Bm Bm A A") -- inferred equivalent call
chords(33, "D D A A G G A D") -- inferred equivalent call
chords(37, "A D A Bm A F#m G A") -- inferred equivalent call
chords(41, "D D A A G G A D") -- inferred equivalent call
line(
	29,
	"F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | F#4:1.5 E4:.5 E4:2|F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | E4:1.5 D4:.5 D4:2|E4:1 E4:1 F#4:1 D4:1 | E4:1 F#4:.5 G4:.5 F#4:1 D4:1 | E4:1 F#4:.5 G4:.5 F#4:1 E4:1 | D4:1 E4:1 A3:2|F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | E4:1.5 D4:.5 D4:2",
	function(p, p2, p3) leadNote(p, p2, p3, 104) end
)
each(29, 44, function(p)
	beat(
		p,
		(p == 29 or p == 37) and "drive!"
			or (p == 33 or p == 41) and "drive?"
			or (p == 36 or p == 44) and "fill"
			or "drive"
	)
	strum(p)
	bassEighths(p, true)
	pump(p, 88)
end)
section(45, "Break", "keys") -- inferred equivalent call
chords(45, "Bm Bm G G D D A A") -- inferred equivalent call
line(
	45,
	"D4:1 E4:1 F#4:2 | G4:2 B4:2 | A4:1 F#4:1 D4:2 | E4:2 A4:2",
	function(p, p2, p3)
		key(p, p2 * 0.92, 84, "R", { p3, p3 + 12 }) -- inferred equivalent call
	end
)
local function fn3(p)
	low(p, 70)
	beat(p, p == 45 and "half!" or "half")
	hold(p, OdeToJoy.bass, v5, v10, "bass", 88)
	arp(p, 76)
	hold(p, OdeToJoy.rhythm, v3, v9, "crunch", 70)
end

fn3(45)
fn3(46)
fn3(47)
fn3(48)

grid(48, "Snare", "............ooxX", 90)
section(49, "Solo", "solo") -- inferred equivalent call
chords(49, "D D A A Bm Bm G G") -- inferred equivalent call
chords(53, "D D A A Bm Bm G G") -- inferred equivalent call
chords(57, "D D A A Bm Bm G G") -- inferred equivalent call
chords(61, "D D A A G G A A") -- inferred equivalent call
line(
	49,
	"A4:.5 B4:.5 D5:1 F#4:.5 A4:.5 B4:.5 A4:.5 | E4:.5 F#4:.5 A4:1 C#5:.5 B4:.5 A4:1 | B4:.5 D5:.5 E5:1 D5:.5 B4:.5 A4:.5 F#4:.5 | G4:.5 B4:.5 D5:1 B4:1 A4:1| D4:.25 E4:.25 F#4:.25 A4:.25 B4:.25 A4:.25 F#4:.25 E4:.25 F#4:1 A4:1 | C#5:.25 B4:.25 A4:.25 E4:.25 C#5:.25 B4:.25 A4:.25 E4:.25 A4:1 B4:.5 C#5:.5| D5:1.5 C#5:.5 B4:1 F#4:1 | B4:.25 D5:.25 B4:.25 G4:.25 B4:.25 D5:.25 B4:.25 G4:.25 A4:.5 B4:.5 D5:1| E5:.5 D5:.5 B4:.5 A4:.5 D5:.5 A4:.5 F#4:.5 A4:.5 | E5:1.5 C#5:.5 A4:1 E4:1 | F#4:.25 B4:.25 D5:.25 F#4:.25 B4:.25 D5:.25 F#4:.25 B4:.25 D5:1 E5:1 | D5:.5 B4:.5 G4:.5 B4:.5 D5:1 B4:1| F#4:1 F#4:1 G4:1 A4:1 | A4:.5 B4:.5 A4:.5 G4:.5 F#4:1 E4:1 | D4:.25 G4:.25 B4:.25 D5:.25 E5:.5 D5:.5 B4:1 G4:1 | A4:.25 C#5:.25 E5:.25 C#5:.25 A4:.25 C#5:.25 E5:.25 C#5:.25 E5:2",
	function(p, p2, p3, p4) leadNote(p, p2, p3, if p4 % 1 == 0 then 108 else 96) end
)
each(49, 64, function(p)
	beat(p, p == 49 and "ride!" or p == 57 and "ride?" or (p == 56 or p == 64) and "fill" or "ride")
	if p < 57 then
		chug(p)
	else
		strum(p)
	end
	bassEighths(p, true)
	pad(p, 80, if p >= 57 then 12 else 0)
end)
section(65, "Last chorus", "wide") -- inferred equivalent call
chords(65, "D D A A G G A D") -- inferred equivalent call
chords(69, "A D A Bm A F#m G A") -- inferred equivalent call
chords(73, "D D A A G G A D") -- inferred equivalent call
line(
	65,
	"F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | E4:1.5 D4:.5 D4:2|E4:1 E4:1 F#4:1 D4:1 | E4:1 F#4:.5 G4:.5 F#4:1 D4:1 | E4:1 F#4:.5 G4:.5 F#4:1 E4:1 | D4:1 E4:1 A3:2|F#4:1 F#4:1 G4:1 A4:1 | A4:1 G4:1 F#4:1 E4:1 | D4:1 D4:1 E4:1 F#4:1 | E4:1.5 D4:.5 D4:2",
	function(p, p2, p3) leadNote(p, p2, p3, 110) end
)
each(65, 76, function(p)
	beat(p, (p == 65 or p == 73) and "drive!" or p == 69 and "drive?" or (p == 68 or p == 76) and "fill" or "drive")
	strum(p)
	bassEighths(p, true)
	pump(p, 94)
end)
section(77, "Ending", "wide") -- inferred equivalent call
chords(77, "G G A A D D D D") -- inferred equivalent call
line(77, "D5:1 B4:1 G4:2 | E5:1 C#5:1 A4:2", function(p, p2, p3) leadNote(p, p2, p3, 108) end)
local function fn4(p)
	for i = 0, 2 do
		local v13 = chord(p, i) -- inferred equivalent call
		local v14 = (if i == 2 then 1.9 else 0.8) * (5 / 11)
		pick(at(p, i), v14, 104, "crunch", v3[v13], OdeToJoy.rhythm, v9) -- inferred equivalent call
		pick(at(p, i), v14, 100, "bass", { v5[v13] }, OdeToJoy.bass, v10) -- inferred equivalent call
		key(at(p, i), v14, 96, "L", v7[v13]) -- inferred equivalent call
		key(at(p, i), v14, 96, "R", v8[v13]) -- inferred equivalent call
		drum(p, i * 4, "Kick", 100) -- inferred equivalent call
		local v15 = if i == 0 then "CrashLeft" elseif i == 2 then "CrashRight" else "Snare"
		drum(p, i * 4, v15, 100) -- inferred equivalent call
	end
	grid(p, "Tom1", "............xx..")
	grid(p, "Tom3", "..............xx")
end

fn4(77)
fn4(78)

leadNote(1560 / 11, 35 / 11, 74, 110)
pick(1560 / 11, 35 / 11, 108, "crunch", v3.D, OdeToJoy.rhythm, v9)
pick(1560 / 11, 35 / 11, 100, "bass", { v5.D }, OdeToJoy.bass, v10)
key(1560 / 11, 35 / 11, 100, "L", v7.D) -- inferred equivalent call
key(1560 / 11, 35 / 11, 100, "R", { 74, 78, 81 }) -- inferred equivalent call
OdeToJoy.drums[#OdeToJoy.drums + 1] = { 1560 / 11, "Kick", 110 }
OdeToJoy.drums[#OdeToJoy.drums + 1] = { 1560 / 11, "CrashLeft", 110 }
OdeToJoy.drums[#OdeToJoy.drums + 1] = { 1560 / 11, "CrashRight", 105 }

OdeToJoy.seconds = 145.45454545454544

for _, list in ipairs({ OdeToJoy.drums, OdeToJoy.lead, OdeToJoy.rhythm, OdeToJoy.bass, OdeToJoy.keys }) do
	local v13 = {}
	for i, item in ipairs(list) do
		v13[item] = i
	end
	table.sort(list, function(a, b): boolean
		return if a[1] ~= b[1] then a[1] < b[1] else v13[a] < v13[b]
	end)
end

OdeToJoy.sounds = require(script.Parent:WaitForChild("Sounds"))
return OdeToJoy