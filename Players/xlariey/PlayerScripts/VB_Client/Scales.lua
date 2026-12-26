local State = require(script.Parent.State)
local Play = require(script.Parent.Play)
local VB_Shared = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Shared"))
local Theme = require(script.Parent.Theme)

local Scales = {}

Scales.ROOTS = {
	{ sharp = "C", flat = "C", name = "C" },
	{ sharp = "C#", flat = "Db", name = "Db" },
	{ sharp = "D", flat = "D", name = "D" },
	{ sharp = "D#", flat = "Eb", name = "Eb" },
	{ sharp = "E", flat = "E", name = "E" },
	{ sharp = "F", flat = "F", name = "F" },
	{ sharp = "F#", flat = "Gb", name = "F#" },
	{ sharp = "G", flat = "G", name = "G" },
	{ sharp = "G#", flat = "Ab", name = "Ab" },
	{ sharp = "A", flat = "A", name = "A" },
	{ sharp = "A#", flat = "Bb", name = "Bb" },
	{ sharp = "B", flat = "B", name = "B" },
}

Scales.GROUPS = {
	{
		name = "BASIC",
		scales = {
			{
				id = "major",
				name = "Major",
				iv = { 0, 2, 4, 5, 7, 9, 11 },
			}, {
				id = "natminor",
				name = "Natural Minor",
				iv = { 0, 2, 3, 5, 7, 8, 10 },
			}, {
				id = "harmminor",
				name = "Harmonic Minor",
				iv = { 0, 2, 3, 5, 7, 8, 11 },
			}, {
				id = "melminor",
				name = "Melodic Minor",
				iv = { 0, 2, 3, 5, 7, 9, 11 },
			},
		},
	}, {
		name = "PENTATONIC",
		scales = {
			{
				id = "majpent",
				name = "Major Pentatonic",
				iv = { 0, 2, 4, 7, 9 },
			}, {
				id = "minpent",
				name = "Minor Pentatonic",
				iv = { 0, 3, 5, 7, 10 },
			}, {
				id = "blues",
				name = "Blues",
				iv = { 0, 3, 5, 6, 7, 10 },
			}, {
				id = "majblues",
				name = "Major Blues",
				iv = { 0, 2, 3, 4, 7, 9 },
			},
		},
	}, {
		name = "MODES",
		scales = {
			{
				id = "dorian",
				name = "Dorian",
				iv = { 0, 2, 3, 5, 7, 9, 10 },
			}, {
				id = "phrygian",
				name = "Phrygian",
				iv = { 0, 1, 3, 5, 7, 8, 10 },
			}, {
				id = "lydian",
				name = "Lydian",
				iv = { 0, 2, 4, 6, 7, 9, 11 },
			}, {
				id = "mixolydian",
				name = "Mixolydian",
				iv = { 0, 2, 4, 5, 7, 9, 10 },
			}, {
				id = "aeolian",
				name = "Aeolian",
				iv = { 0, 2, 3, 5, 7, 8, 10 },
			}, {
				id = "locrian",
				name = "Locrian",
				iv = { 0, 1, 3, 5, 6, 8, 10 },
			},
		},
	}, {
		name = "SYMMETRIC",
		scales = {
			{
				id = "wholetone",
				name = "Whole Tone",
				iv = { 0, 2, 4, 6, 8, 10 },
			}, {
				id = "chromatic",
				name = "Chromatic",
				iv = {
					0,
					1,
					2,
					3,
					4,
					5,
					6,
					7,
					8,
					9,
					10,
					11,
				},
			}, {
				id = "dimwh",
				name = "Diminished W-H",
				iv = { 0, 2, 3, 5, 6, 8, 9, 11 },
			}, {
				id = "dimhw",
				name = "Diminished H-W",
				iv = { 0, 1, 3, 4, 6, 7, 9, 10 },
			},
		},
	}, {
		name = "EXOTIC",
		scales = {
			{
				id = "harmmajor",
				name = "Harmonic Major",
				iv = { 0, 2, 4, 5, 7, 8, 11 },
			}, {
				id = "phrygdom",
				name = "Phrygian Dominant",
				iv = { 0, 1, 4, 5, 7, 8, 10 },
			}, {
				id = "hungminor",
				name = "Hungarian Minor",
				iv = { 0, 2, 3, 6, 7, 8, 11 },
			}, { id = "bebopdom", name = "Bebop Dominant", iv = { 0, 2, 4, 5, 7, 9, 10, 11 } },
		},
	},
}

local scalesById = {}
local v = {}
for i, group in ipairs(Scales.GROUPS) do
	for _, scale in ipairs(group.scales) do
		scalesById[scale.id] = scale
		v[scale.id] = i
	end
end

Scales.enabled = false
Scales.root = 0
Scales.id = "major"

local set = {}
local v2 = {}

local function rebuild()
	set = {}
	for _, v3 in ipairs(scalesById[Scales.id].iv) do
		set[(Scales.root + v3) % 12] = true
	end
end
rebuild()

function Scales.get(key)
	return scalesById[key]
end
function Scales.groupIndexOf(key)
	return v[key] or 1
end

function Scales.classify(key): nil | string
	if not Scales.enabled then return nil end
	key %= 12
	return if key == Scales.root then "root" elseif set[key] then "in" else "out"
end

function Scales.noteList()
	local names = {}
	for _, v3 in ipairs(scalesById[Scales.id].iv) do
		names[#names + 1] = Scales.ROOTS[(Scales.root + v3) % 12 + 1].name
	end
	return names
end

function Scales.label(): string
	if not Scales.enabled then return "OFF" end
	return string.upper(Scales.ROOTS[Scales.root + 1].name .. " " .. scalesById[Scales.id].name)
end

function Scales.onChange(p)
	v2[#v2 + 1] = p
end

function Scales.set(value, id)
	if value ~= nil then Scales.root = value % 12 end
	if id ~= nil and scalesById[id] then Scales.id = id end
	Scales.enabled = true
	rebuild()
	Scales.refresh()
	for _, v3 in ipairs(v2) do
		v3()
	end
end

function Scales.disable()
	if not Scales.enabled then return end
	Scales.enabled = false
	Scales.refresh()
	for _, v3 in ipairs(v2) do
		v3()
	end
end

function Scales.pitchClass(k, k2)
	local v3 = k
	if State.instrument == "bass" then
		v3 = VB_Shared.BASS.rowFromUi(State.bassStrings or 4, k)
		if not v3 then return nil end
	end
	local noteFor = Play.noteFor(v3, k2 + State.fretShift)
	if State.held and State.held.harm and not State.phin then noteFor -= 19 end
	return noteFor % 12
end

local v3 = {}

local function paintMark(data, p)
	local ring = data.ring or p.keyGlow
	local rootColor = data.rootColor or p.accent
	for _, cell in pairs(data.cells) do
		for _, v4 in pairs(cell) do
			v4.stroke.Color = v4.state == "root" and rootColor or ring
			v4.mark.BackgroundColor3 = rootColor
		end
	end
end

local function applyState(state, state2)
	state.state = state2
	if state2 == "root" then
		state.mark.Visible = true
		state.mark.BackgroundTransparency = 0.5
		state.stroke.Thickness = 3.5
		state.stroke.Transparency = 0
	elseif state2 == "in" then
		state.mark.Visible = true
		state.mark.BackgroundTransparency = 1
		state.stroke.Thickness = 2
		state.stroke.Transparency = 0.1
	else
		state.mark.Visible = false
	end
	if state.label then
		if state2 == "out" then
			state.label.TextTransparency = 0.55
			state.label.TextStrokeTransparency = 0.75
		else
			state.label.TextTransparency = state.labelT
			state.label.TextStrokeTransparency = state.labelS
		end
	end
end

function Scales.attach(items, options)
	options = options or {}
	local v4 = {
		cells = {},
		instrument = options.instrument or "guitar",
		ring = options.ring,
		rootColor = options.root,
	}
	for k, item in pairs(items) do
		v4.cells[k] = {}
		for k2, v5 in pairs(item) do
			local parent = v5.glow and v5.glow.Parent or v5.btn
			if parent then
				local scaleMark = Instance.new("Frame")
				scaleMark.Name = "ScaleMark"
				scaleMark.AnchorPoint = Vector2.new(0.5, 0.5)
				scaleMark.Position = UDim2.fromScale(0.5, 0.5)
				scaleMark.Size = UDim2.fromScale(0.78, 0.78)
				scaleMark.BackgroundTransparency = 1
				scaleMark.BorderSizePixel = 0
				scaleMark.Active = false
				scaleMark.Visible = false
				scaleMark.ZIndex = 2
				scaleMark.Parent = parent
				local uiCorner = Instance.new("UICorner", scaleMark)
				uiCorner.CornerRadius = UDim.new(0.5, 0)
				local uiStroke = Instance.new("UIStroke")
				uiStroke.Thickness = 2
				uiStroke.Parent = scaleMark
				if v5.glow then v5.glow.ZIndex = 3 end
				local textLabel = parent:FindFirstChildOfClass("TextLabel")
				v4.cells[k][k2] = {
					mark = scaleMark, stroke = uiStroke, label = textLabel, state = "off",
					labelT = textLabel and textLabel.TextTransparency or 0,
					labelS = textLabel and textLabel.TextStrokeTransparency or 0,
				}
			end
		end
	end
	v3[#v3 + 1] = v4
	Theme.bind(function(p) paintMark(v4, p) end)
	Scales.refresh()
	return v4
end

function Scales.refresh()
	for _, v4 in ipairs(v3) do
		if Play.neckKind() == v4.instrument then
			local flag = false
			for k, cell in pairs(v4.cells) do
				for k2, v5 in pairs(cell) do
					local classify = "off"
					if Scales.enabled then classify = Scales.classify(Scales.pitchClass(k, k2)) end
					if v5.state ~= classify then
						applyState(v5, classify)
						flag = true
					end
				end
			end
			if flag then paintMark(v4, Theme.skin()) end
		end
	end
end

return Scales