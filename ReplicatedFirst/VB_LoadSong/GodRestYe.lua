local GodRestYe = {
	title = "God Rest Ye Merry, Gentlemen", composer = "Traditional carol", year = "18th century", bpm = 176, xmas = true,
	sections = {}, drums = {}, lead = {}, rhythm = {}, bass = {}, keys = {},
}

local v = { C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11 }
local function midi(value) -- 4 equivalent calls inferred from this helper
	local match, v2, v3 = value:match("^(%a)(#?)(%d)$")
	return v[match] + (v2 == "#" and 1 or 0) + (tonumber(v3) + 1) * 12
end
local function at(p, value) -- 15 equivalent calls inferred from this helper
	return (p - 1) * (15 / 11) + (value or 0) * (15 / 44)
end
local function line(count, value, fn)
	for k in value:gmatch("[^|]+") do
		local total = 0
		for k2, v2, v3 in k:gmatch("([%a#%d%-]+)(%^?):([%d%.]+)") do
			local v4 = tonumber(v3)
			if k2 ~= "-" then
				fn(at(count, total), v4 * (15 / 44), midi(k2), total, if v2 == "^" then 2 else nil) -- inferred equivalent call
			end
			total += v4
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
local function chord(p, p2) -- 8 equivalent calls inferred from this helper
	return v2[(p - 1) * 2 + (p2 >= 2 and 2 or 1)]
end

local v3 = {
	E = {
		{ 1, 0 },
		{ 2, 2 },
		{ 3, 2 },
	}, G = {
		{ 1, 3 },
		{ 2, 5 },
		{ 3, 5 },
	}, A = {
		{ 1, 5 },
		{ 2, 7 },
		{ 3, 7 },
	}, B = { { 1, 7 }, { 2, 9 }, { 3, 9 } },
	C = {
		{ 2, 3 },
		{ 3, 5 },
		{ 4, 5 },
	}, D = {
		{ 2, 5 },
		{ 3, 7 },
		{ 4, 7 },
	},
}
local v4 = {
	E = {
		{ 1, 0 },
		{ 4, 0 },
		{ 5, 0 },
		{ 6, 0 },
	}, C = {
		{ 2, 3 },
		{ 4, 0 },
		{ 5, 1 },
		{ 6, 0 },
	}, G = { { 1, 3 }, { 4, 0 }, { 5, 3 }, { 6, 3 } },
	A = {
		{ 2, 0 },
		{ 4, 2 },
		{ 5, 1 },
		{ 6, 0 },
	}, B = {
		{ 2, 2 },
		{ 4, 4 },
		{ 5, 3 },
		{ 6, 2 },
	}, D = {
		{ 3, 0 },
		{ 4, 2 },
		{ 5, 3 },
		{ 6, 2 },
	},
}
local v5 = { E = { 1, 0 }, G = { 1, 3 }, A = { 1, 5 }, B = { 1, 7 }, C = { 1, 8 }, D = { 2, 5 } }
local v6 = { E = { 3, 2 }, G = { 3, 5 }, A = { 3, 7 }, B = { 3, 9 }, C = { 2, 10 }, D = { 3, 7 } }
local v7 = { E = { 40, 47 }, G = { 43, 50 }, A = { 45, 52 }, B = { 47, 54 }, C = { 48, 55 }, D = { 38, 45 } }
local v8 = {
	E = { 64, 67, 71 },
	G = { 62, 67, 71 },
	A = { 64, 69, 72 },
	B = { 62, 66, 71 },
	C = { 64, 67, 72 },
	D = { 62, 66, 69 },
}
local v9 = { 40, 45, 50, 55, 59, 64 }
local v10 = { 28, 33, 38, 43 }

local function pick(p, p2, p3, p4, list, list2, p5, p6)
	local v11 = {}
	for i, item in ipairs(list) do
		v11[i] = { item[1], item[2], p5[item[1]] + item[2] }
	end
	local v12 = #list2 + 1
	list2[v12] = { p, p2, p3, p4, v11, p6 }
end
local v11 = 7
local function places(p)
	local result = {}

	for i = 1, 6 do
		local v12 = p - v9[i]
		if v12 >= 0 and v12 <= 15 then result[#result + 1] = { i, v12 } end
	end

	return result
end
local function lead(p, p2, p3, p4, p5)
	local v12, v13
	for _, v14 in ipairs(places(p3)) do
		local v15 = math.abs(v14[2] - v11) + math.abs(v14[2] - 8) * 0.35 + (if v14[2] == 0 then 4 else 0)
		if not v13 or v15 < v13 then
			v12 = v14
			v13 = v15
		end
	end
	if v12[2] > 0 then v11 = v12[2] end
	pick(p, p2 * 0.95, p4, "lead", { v12 }, GodRestYe.lead, v9, p5)
end
local v12 = { 4, 6, 7, 9, 11, 12, 14 }
local function third(p)
	local v13, v14
	for i, v15 in ipairs(v12) do
		if (p - v15) % 12 == 0 then
			v13 = i
			v14 = p - v15
		end
	end
	local function voice(p2) -- 3 equivalent calls inferred from this helper
		return v12[(p2 - 1) % 7 + 1] + v14 + math.floor((p2 - 1) / 7) * 12
	end
	return voice(v13 + 2) <= 76 and voice(v13 + 2) or voice(v13 - 2) -- inferred equivalent call
end
local function duo(p, p2, p3, p4)
	local v13 = math.min(p3, third(p3))
	local v14 = math.max(p3, third(p3))
	local v15, v16
	for _, v17 in ipairs(places(v13)) do
		for _, v18 in ipairs(places(v14)) do
			if v18[1] == v17[1] + 1 then
				local v19 = math.abs(v17[2] - v18[2]) * 1.5 + math.abs((v17[2] + v18[2]) / 2 - v11)
				if not v16 or v19 < v16 then
					v15 = { v17, v18 }
					v16 = v19
				end
			end
		end
	end
	if not v15 then return lead(p, p2, p3, p4) end
	v11 = (v15[1][2] + v15[2][2]) / 2
	pick(p, p2 * 0.95, p4, "lead", v15, GodRestYe.lead, v9)
end

local random = Random.new(1757)
local function drum(p, p2, p3, value) -- 1 equivalent call inferred from this helper
	local v13 = at(p, p2 / 4) -- inferred equivalent call
	if p3 ~= "Kick" then v13 = math.max(0, v13 + random:NextNumber(-0.004, 0.004)) end
	GodRestYe.drums[#GodRestYe.drums + 1] = { v13, p3, (value or 90) * random:NextNumber(0.93, 1.06) }
end
local function grid(p, p2, value, value2)
	for i = 1, #value do
		local v13 = value:sub(i, i)
		if v13 ~= "." then
			drum(p, i - 1, p2, (value2 or 90) * (v13 == "o" and 0.62 or v13 == "X" and 1.25 or 1))
		end
	end
end
local function key(p, key2, cx, p2, p3) -- 6 equivalent calls inferred from this helper
	GodRestYe.keys[#GodRestYe.keys + 1] = { p, key2, cx, p2, p3 }
end

local function riff(p, value, value2)
	for i = 1, 16 do
		local v13 = value:sub(i, i)
		if v13 ~= "." then
			local v14 = (i - 1) / 4
			local v15 = ((value:find("[xX]", i + 1) or 17) - i) / 4
			local v16 = chord(p, v14) -- inferred equivalent call
			local v17 = v3[v16]
			pick(
				at(p, v14), -- inferred equivalent call
				v15 * 0.92 * (15 / 44),
				(v13 == "X" and 98 or 84) * (value2 or 1),
				v13 == "X" and "crunch" or "mute",
				v13 == "X" and v17 or { v17[1] },
				GodRestYe.rhythm,
				v9
			)
			if (i - 1) % 2 == 0 then
				pick(
					at(p, v14), -- inferred equivalent call
					0.15,
					(v13 == "X" and 100 or 86) * (value2 or 1),
					"bass",
					{ v5[v16] },
					GodRestYe.bass,
					v10
				)
			end
		end
	end
end
local function strum(p)
	for _, v13 in ipairs({ 0, 1, 1.5, 2, 3, 3.5 }) do
		pick(
			at(p, v13), -- inferred equivalent call
			(v13 % 2 == 0 and 0.95 or 0.47) * (15 / 44),
			if v13 % 2 == 0 then 104 else 88,
			"crunch",
			v3[chord(p, v13)], -- inferred equivalent call
			GodRestYe.rhythm,
			v9
		)
	end
	for i = 0, 7 do
		local v13 = chord(p, i / 2) -- inferred equivalent call
		pick(
			at(p, i / 2), -- inferred equivalent call
			0.1568181818181818,
			if i % 2 == 0 then 100 else 84,
			"bass",
			{ (i == 3 or i == 7) and v6[v13] or v5[v13] },
			GodRestYe.bass,
			v10
		)
	end
end
local function long(p, p2)
	for i = 0, 2, 2 do
		pick(at(p, i), 0.6477272727272726, p2, "crunch", v3[chord(p, i)], GodRestYe.rhythm, v9) -- inferred equivalent call
		pick(at(p, i), 0.6477272727272726, p2, "bass", { v5[chord(p, i)] }, GodRestYe.bass, v10) -- inferred equivalent call
	end
end
local v13 = { 1, 2, 3, 4, 3, 2, 3, 4 }
local function arp(p, p2)
	for i = 0, 7 do
		pick(
			at(p, i / 2), -- inferred equivalent call
			0.3238636363636363,
			i % 4 == 0 and p2 or p2 * 0.85,
			"clean",
			{ v4[chord(p, i / 2)][v13[i + 1]] }, -- inferred equivalent call
			GodRestYe.lead,
			v9
		)
	end
end
local function low(p, p2)
	for i = 0, 2, 2 do
		key( -- inferred equivalent call
			at(p, i), -- inferred equivalent call
			0.6306818181818181,
			p2,
			"L",
			v7[chord(p, i)] -- inferred equivalent call
		)
	end
end
local function pump(p, p2, value)
	low(p, p2)
	for i = 0, 3 do
		local v14 = {}
		for j, v15 in ipairs(v8[chord(p, i)]) do -- inferred equivalent call
			v14[j] = v15 + (value or 0)
		end
		key(at(p, i), 3 / 11, i % 2 == 0 and p2 or p2 * 0.85, "R", v14) -- inferred equivalent call
	end
end
local values = {}
local function beat(p, value)
	local v14

	if value:find("!", 1, true) then
		v14 = "CrashLeft"
	elseif value:find("?", 1, true) then
		v14 = "CrashRight"
	end
	if v14 and values[p - 1] then v14 = "CrashRight" end
	value = value:match("%a+")
	if v14 then drum(p, 0, v14, 108) end

	local v15 = if v14 then "." else "X"

	if value == "riff" then
		grid(p, "HiHatOpen", v15 .. "...X...X...X...", 92)
		grid(p, "Snare", "....X.......X...")
		grid(p, "Kick", p % 2 == 0 and "x.xx..xxx.xx..x." or "x.xx..xxx.xx..xx")
	elseif value == "fast" then
		grid(p, "HiHatClosed", v15 .. ".o.x.o.x.o.x.o.", 100)
		grid(p, "Snare", "..x...X...x...X.")
		grid(p, "Kick", p % 2 == 0 and "x...x..xx...x..." or "x...x...x..xx...")
	elseif value == "ride" then
		grid(p, "Ride", v15 .. ".o.X.o.X.o.X.o.", 96)
		grid(p, "Snare", p % 2 == 0 and "....X..o....X.o." or "....X.......X..o")
		grid(p, "Kick", "x.x...x.x.x...x.")
	elseif value == "blast" then
		grid(p, "Ride", v15 .. "...X...X...X...", 104)
		grid(p, "Snare", "..X...X...X...X.")
		grid(p, "Kick", "xxxxxxxxxxxxxxxx", 82)
	elseif value == "half" then
		grid(p, "HiHatOpen", v15 .. "...x...X...x...", 90)
		grid(p, "Snare", p % 2 == 0 and "........X.....o." or "........X.......", 104)
		grid(p, "Kick", "x.....x...x.....")
	end
end
local v14 = {
	down = {
		Snare = "XxxX............",
		Tom1 = "....Xxxx........",
		Tom2 = "........Xx......",
		Tom3 = "............XxxX",
		Kick = "x...x...x...x...",
	},
	half = {
		HiHatClosed = "..o.X.o.........",
		Snare = "....X...Xx......",
		Tom1 = "..........xx....",
		Tom2 = "............Xx..",
		Tom3 = "..............xX",
		Kick = "x.......x...x...",
	},
	around = {
		Snare = "X.xx....X.......",
		Tom1 = "....X.x.........",
		Tom2 = "..........X.xx..",
		Kick = "x.....x.x...x...",
	},
	roll = { Snare = "ooooxxxxxxxxXXXX", Kick = "x...x...x...x..." },
}
local function fill(key2, key3) -- 14 equivalent calls inferred from this helper
	values[key2] = key3 == "down" or key3 == "half"
	for k, v15 in pairs(v14[key3]) do
		grid(key2, k, v15)
	end
end

local function section(p, children, p2, p3) -- 9 equivalent calls inferred from this helper
	GodRestYe.sections[#GodRestYe.sections + 1] = { at(p), children, p2, p3 } -- inferred equivalent call
end
local function each(p, limit, fn)
	for i = p, limit do
		fn(i)
	end
end
section(1, "Snow", "keys", 0.4) -- inferred equivalent call
chords(1, "E E C G A A E E") -- inferred equivalent call
chords(5, "E E C G A A B B") -- inferred equivalent call
line(
	1,
	"E4:1 B4:1 B4:1 A4:1 | G4:1 F#4:1 E4:1 D4:1 | E4:1 F#4:1 G4:1 A4:1 | B4:3 E4:1|E4:1 B4:1 B4:1 A4:1 | G4:1 F#4:1 E4:1 D4:1 | E4:1 F#4:1 G4:1 A4:1 | B4:3 B4:1",
	function(p, p2, p3)
		key(p, p2 * 0.92, 78, "R", { p3, p3 + 12 }) -- inferred equivalent call
	end
)
each(1, 8, function(p) low(p, 62) end)
each(3, 7, function(p)
	arp(p, 74)
	grid(p, "HiHatClosed", p < 5 and "x.......x......." or "x...x...x...x...", 56)
end)
fill(8, "roll") -- inferred equivalent call
section(9, "Riff", "wide", 1.1) -- inferred equivalent call
chords(9, "E E E E C C D D E E E E C D E E") -- inferred equivalent call
each(9, 16, function(p)
	if p == 16 then
		fill(p, "down") -- inferred equivalent call
	else
		beat(p, p == 9 and "riff!" or p == 13 and "riff?" or "riff")
	end
	riff(p, "X.xxX.xxX.xxX.X.")
	pump(p, 80)
end)
local function fn(p) -- 2 equivalent calls inferred from this helper
	for i = 0, 1 do
		local v15 = at(p, i * 2) -- inferred equivalent call
		local v16 = if p == 11 then "G4" else "A4"
		duo(v15, 0.6477272727272726, midi(v16), 92) -- inferred equivalent call
	end
end
fn(11) -- inferred equivalent call
fn(12) -- inferred equivalent call
line(15, "E5:1 D5:1 B4:1 A4:1 | G4:.5 A4:.5 B4:.5 D5:.5 E5^:2", function(p, p2, p3, _, p4)
	lead(p, p2, p3, 98, p4)
end)
section(17, "Theme", "player", 0.95) -- inferred equivalent call
chords(17, "E E C G A A E E") -- inferred equivalent call
chords(21, "E E C G A A B B") -- inferred equivalent call
line(
	17,
	"E4:1 B4:1 B4:1 A4:1 | G4:1 F#4:1 E4:1 D4:1 | E4:1 F#4:1 G4:1 A4:1 | B4:3 E4:1|E4:1 B4:1 B4:1 A4:1 | G4:1 F#4:1 E4:1 D4:1 | E4:1 F#4:1 G4:1 A4:1 | B4:3 B4:1",
	function(p, p2, p3) lead(p, p2, p3, 102) end
)
each(17, 24, function(p)
	if p == 24 then
		fill(p, "half") -- inferred equivalent call
	else
		beat(p, p == 17 and "fast!" or p == 21 and "fast?" or "fast")
	end
	riff(p, "X.x.x.x.X.x.x.x.")
	low(p, 74)
end)
section(25, "Theme in two", "left", 1) -- inferred equivalent call
chords(25, "A A G G C C D D") -- inferred equivalent call
chords(29, "G G A B E E A D G C A B E E E E") -- inferred equivalent call
line(
	25,
	"C5:1 A4:1 B4:1 C5:1 | D5:1 E5:1 B4:1 A4:1 | G4:1 E4:1 F#4:1 G4:1 | A4:2 G4:1 A4:1|B4:2 C5:1 B4:1 | B4:1 A4:1 G4:1 F#4:1 | E4:2 G4:1 F#4:.5 E4:.5 | A4:2 G4:1 A4:1 | B4:1 C5:1 D5:1 E5:1 | B4:1 A4:1 G4:1 F#4:1 | E4:4 | -:4",
	function(p, p2, p3) duo(p, p2, p3, 104) end
)
each(25, 36, function(p)
	if p == 28 then
		fill(p, "half") -- inferred equivalent call
	elseif p == 36 then
		fill(p, "down") -- inferred equivalent call
	else
		beat(p, (p == 25 or p == 33) and "fast!" or p == 29 and "fast?" or "fast")
	end
	if p < 29 then
		riff(p, "X.x.x.x.X.x.x.x.")
	else
		strum(p)
	end
	pump(p, 82, 12)
end)
section(37, "Double time", "wide", 1.15) -- inferred equivalent call
chords(37, "A A G G C C D D") -- inferred equivalent call
chords(41, "G G A B E E A D G C A B E E E E") -- inferred equivalent call
line(
	37,
	"C5:1 A4:1 B4:1 C5:1 | D5:1 E5:1 B4:1 A4:1 | G4:1 E4:1 F#4:1 G4:1 | A4:2 G4:1 A4:1|B4:2 C5:1 B4:1 | B4:1 A4:1 G4:1 F#4:1 | E4:2 G4:1 F#4:.5 E4:.5 | A4:2 G4:1 A4:1 | B4:1 C5:1 D5:1 E5:1 | B4:1 A4:1 G4:1 F#4:1 | E4:4 | -:4",
	function(p, p2, p3) duo(p, p2, p3, 108) end
)
each(37, 48, function(p)
	if p == 40 then
		fill(p, "around") -- inferred equivalent call
	elseif p == 48 then
		fill(p, "down") -- inferred equivalent call
	else
		beat(p, (p == 37 or p == 45) and "riff!" or p == 41 and "riff?" or "riff")
	end
	if p % 2 == 1 then
		riff(p, "X.xxxxxxX.xxxxxx")
	else
		strum(p)
	end
	pump(p, 88, 12)
end)
section(49, "Half time", "drums", 0.75) -- inferred equivalent call
chords(49, "E E C C A A B B E E C C A A B B") -- inferred equivalent call
line(
	49,
	"E4:1 B4:1 B4:1 A4:1 | G4:1 F#4:1 E4:1 D4:1 | E4:1 F#4:1 G4:1 A4:1 | B4:3 E4:1| B4:2 A4:2 | G4:2 E4:2 | C5:2 A4:2 | B4:4",
	function(p, p2, p3)
		key(p, p2 * 0.92, 90, "R", { p3, p3 + 12 }) -- inferred equivalent call
	end
)
each(49, 56, function(p)
	if p == 56 then
		fill(p, "roll") -- inferred equivalent call
	else
		beat(p, p == 49 and "half!" or p == 53 and "half?" or "half")
	end
	long(p, 100)
	low(p, 78)
end)
line(53, "B4^:3 A4:1 | G4:2 E4:2 | E4:1 A4:1 C5:2 | B4:4", function(p, p2, p3, _, p4)
	lead(p, p2, p3, 92, p4)
end)
section(57, "Solo", "solo", 1.1) -- inferred equivalent call
chords(57, "E E E E C C D D E E G G A A B B") -- inferred equivalent call
chords(65, "E E E E C C D D") -- inferred equivalent call
chords(69, "G G G G G D G G") -- inferred equivalent call
chords(73, "E E C C G G D D") -- inferred equivalent call
chords(77, "E G C C D D B E") -- inferred equivalent call
line(
	57,
	"B4:1 D5^:1.5 B4:.5 A4:.5 G4:.5 | E4:.5 G4:.5 A4:.5 B4:.5 D5:1 E5^:1 | E5:.5 D5:.5 C5:.5 B4:.5 C5:1 G4:1 | A4:.5 B4:.5 A4:.5 F#4:.5 D4:1 F#4^:1| E4:.25 F#4:.25 G4:.25 A4:.25 B4:.25 A4:.25 G4:.25 F#4:.25 E4:.25 G4:.25 B4:.25 G4:.25 E5:1 | D5:.25 B4:.25 G4:.25 B4:.25 D5:.25 B4:.25 G4:.25 B4:.25 D5:1 B4:1| C5:.25 A4:.25 E4:.25 A4:.25 C5:.25 A4:.25 E4:.25 A4:.25 C5:.5 B4:.5 A4:1 | B4:.5 D5:.5 F#4:.5 B4:.5 D5:.5 B4:.5 E5^:1| E5:1.5 D5:.5 B4:1 G4:1 | B4:.25 C5:.25 B4:.25 A4:.25 G4:.25 A4:.25 B4:.25 D5:.25 E5:1 D5:.5 B4:.5 | C5:.5 E5:.5 G4:.5 C5:.5 E5:1 D5:1 | D5:.25 C5:.25 B4:.25 A4:.25 F#4:.25 A4:.25 B4:.25 A4:.25 D5^:2| B4:1 B4:1 B4:2 | B4:1 B4:1 B4:2 | B4:1 D5:1 G4:1.5 A4:.5 | B4:3 D5:1| E5:.25 B4:.25 G4:.25 B4:.25 E5:.25 B4:.25 G4:.25 B4:.25 E5:.25 B4:.25 G4:.25 B4:.25 E5:.25 B4:.25 G4:.25 B4:.25| E5:.25 C5:.25 G4:.25 C5:.25 E5:.25 C5:.25 G4:.25 C5:.25 E5:.25 C5:.25 G4:.25 C5:.25 E5:.25 C5:.25 G4:.25 C5:.25| D5:.25 B4:.25 G4:.25 B4:.25 D5:.25 B4:.25 G4:.25 B4:.25 D5:.25 B4:.25 G4:.25 B4:.25 D5:.25 B4:.25 G4:.25 B4:.25| D5:.25 A4:.25 F#4:.25 A4:.25 D5:.25 A4:.25 F#4:.25 A4:.25 D5:.25 A4:.25 F#4:.25 A4:.25 D5:.25 A4:.25 F#4:.25 A4:.25",
	function(p, p2, p3, p4, p5) lead(p, p2, p3, if p4 % 1 == 0 then 110 else 98, p5) end
)
local v15 = { "E4", "F#4", "G4", "A4", "B4", "C5", "B4", "C5", "D5", "D5", "C5", "D5" }
for i, v16 in ipairs(v15) do
	for j = 0, 3 do
		lead(at(77, i - 1 + j / 4), 15 / 176, midi(v16), (j == 0 and 104 or 92) + i) -- inferred equivalent call
	end
end

line(
	80,
	"D5:.25 D5:.25 D5:.25 D5:.25 D5:.25 D5:.25 D5:.25 D5:.25 E5^:2",
	function(p, p2, p3, _, p4) lead(p, p2, p3, 112, p4) end
)
each(57, 80, function(p)
	if p == 64 or p == 72 then
		fill(p, "half") -- inferred equivalent call
	elseif p == 68 then
		fill(p, "around") -- inferred equivalent call
	elseif p == 80 then
		fill(p, "down") -- inferred equivalent call
	else
		beat(
			p,
			if p < 69 then p == 57 and "riff!" or p == 65 and "riff?" or "riff" elseif p < 73 then p == 69 and "ride?" or "ride" elseif p < 77 then p == 73 and "fast?" or "fast" else p == 77 and "blast!" or "blast"
		)
	end
	if p < 69 then
		riff(p, p % 2 == 0 and "X.x.x.x.X.x.x.x." or "X.xxX.xxX.xxX.X.")
	elseif p < 73 then
		strum(p)
	elseif p < 77 then
		riff(p, "X.x.x.x.X.x.x.x.")
	else
		riff(p, "X.xxxxxxX.xxxxxx")
	end
	pump(p, if p < 69 then 76 else 88, if p >= 73 then 12 else 0)
end)
section(81, "Last chorus", "wide", 1.25) -- inferred equivalent call
chords(81, "E E C G A A E E") -- inferred equivalent call
chords(85, "E E C G A A B B") -- inferred equivalent call
chords(89, "A A G G C C D D") -- inferred equivalent call
chords(93, "G G A B E E A D G C A B E E E E") -- inferred equivalent call
line(
	81,
	"E4:1 B4:1 B4:1 A4:1 | G4:1 F#4:1 E4:1 D4:1 | E4:1 F#4:1 G4:1 A4:1 | B4:3 E4:1"
		.. "|"
		.. "E4:1 B4:1 B4:1 A4:1 | G4:1 F#4:1 E4:1 D4:1 | E4:1 F#4:1 G4:1 A4:1 | B4:3 B4:1"
		.. "|"
		.. "C5:1 A4:1 B4:1 C5:1 | D5:1 E5:1 B4:1 A4:1 | G4:1 E4:1 F#4:1 G4:1 | A4:2 G4:1 A4:1"
		.. "|"
		.. ("B4:2 C5:1 B4:1 | B4:1 A4:1 G4:1 F#4:1 | E4:2 G4:1 F#4:.5 E4:.5 | A4:2 G4:1 A4:1 | B4:1 C5:1 D5:1 E5:1 | B4:1 A4:1 G4:1 F#4:1 | E4:4 | -:4"):gsub(
			"E4:4 | %-:4",
			"E5:4 | -:4"
		),
	function(p, p2, p3) duo(p, p2, p3, 112) end
)
each(81, 100, function(p)
	if p == 84 or p == 92 then
		fill(p, "half") -- inferred equivalent call
	elseif p == 88 then
		fill(p, "around") -- inferred equivalent call
	elseif p == 100 then
		fill(p, "down") -- inferred equivalent call
	else
		beat(
			p,
			(p == 81 or p == 89) and "fast!"
				or (p == 85 or p == 93) and "fast?"
				or p == 97 and "blast?"
				or p > 96 and "blast"
				or "fast"
		)
	end
	if p % 2 == 0 or p > 96 then
		riff(p, "X.xxxxxxX.xxxxxx")
	else
		strum(p)
	end
	pump(p, 96, 12)
end)
section(101, "Ending", "wide", 1.2) -- inferred equivalent call
chords(101, "C C D D E E E E") -- inferred equivalent call

local function hit(p, value, key2, p2, value2)
	local v16 = at(p, value) -- inferred equivalent call
	local v17 = p2 * (15 / 44)
	pick(v16, v17, 108, "crunch", v3[key2], GodRestYe.rhythm, v9)
	pick(v16, v17, 104, "bass", { v5[key2] }, GodRestYe.bass, v10)
	key(v16, v17, 104, "L", v7[key2]) -- inferred equivalent call
	key(v16, v17, 104, "R", v8[key2]) -- inferred equivalent call
	lead(v16, v17, midi(value2), 112) -- inferred equivalent call
	drum(p, value * 4, "Kick", 108) -- inferred equivalent call
end
hit(101, 0, "C", 0.9, "E5")
hit(101, 1.5, "C", 0.45, "E5")
hit(101, 2, "C", 1.8, "G4")
hit(102, 0, "D", 0.9, "F#4")
hit(102, 1.5, "D", 0.45, "A4")
hit(102, 2, "D", 1.8, "D5")
for i = 101, 102 do
	drum(i, 0, "CrashLeft", 110)
	drum(i, 6, "Snare", 105)
	drum(i, 8, "CrashRight", 108)
	grid(i, "Tom1", "............Xx..")
	grid(i, "Tom3", "..............xX")
end
hit(103, 0, "E", 7.5, "E5")
drum(103, 0, "CrashLeft", 116)
drum(103, 0, "CrashRight", 112)
GodRestYe.seconds = 1560 / 11

for _, v16 in ipairs(table.clone(GodRestYe.drums)) do
	if v16[2]:find("Crash") then
		for i = #GodRestYe.drums, 1, -1 do
			local drum2 = GodRestYe.drums[i]
			local v17 = v16[1] - drum2[1]
			if
				drum2[2] ~= "Kick"
				and not drum2[2]:find("Crash")
				and (
					v17 > 0.02 and v17 < 0.2
					or v17 < -0.02 and v17 > -0.2 and (v16[2] == "CrashLeft" or drum2[2] ~= "Snare")
				)
			then
				table.remove(GodRestYe.drums, i)
			end
		end
	end
end

for _, list in ipairs({ GodRestYe.drums, GodRestYe.lead, GodRestYe.rhythm, GodRestYe.bass, GodRestYe.keys }) do
	local v16 = {}
	for i, item in ipairs(list) do
		v16[item] = i
	end
	table.sort(list, function(a, b): boolean
		return if a[1] ~= b[1] then a[1] < b[1] else v16[a] < v16[b]
	end)
end
GodRestYe.sounds = require(script.Parent:WaitForChild("Sounds"))
return GodRestYe