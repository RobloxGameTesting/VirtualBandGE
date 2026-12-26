local PhinProfile = {}

PhinProfile.Id = "Phin"
PhinProfile.DisplayName = "Phin"
PhinProfile.StringCount = 3
PhinProfile.PositionCount = 16

PhinProfile.FretOffsets = { 0, 1, 2, 3, 5, 7, 8, 10, 12, 13, 15, 17, 19, 20, 22, 24 }

PhinProfile.Strings = {
	{ Index = 1, Name = "S1", OpenMidi = 64 },
	{ Index = 2, Name = "S2", OpenMidi = 57 },
	{ Index = 3, Name = "S3", OpenMidi = 52 },
}

PhinProfile.Tunings = {
	{
		Id = "EAE",
		Name = "E - A - E",
		Shifts = { 0, 0, 0 },
		Default = true,
	}, {
		Id = "DGD",
		Name = "D - G - D",
		Shifts = { -2, -2, -2 },
	}, {
		Id = "EBE",
		Name = "E - B - E",
		Shifts = { 0, 2, 0 },
	}, { Id = "FSBFS", Name = "F# - B - F#", Shifts = { 2, 2, 2 } },
}
PhinProfile.DefaultTuningId = "EAE"

local tuningsById = {}
for _, tuning in ipairs(PhinProfile.Tunings) do
	tuningsById[tuning.Id] = tuning
end

local v = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }

function PhinProfile.getTuning(key)
	return tuningsById[key] or tuningsById[PhinProfile.DefaultTuningId]
end

function PhinProfile.openMidi(key, p)
	local str = PhinProfile.Strings[key]
	if not str then return nil end
	return str.OpenMidi + PhinProfile.getTuning(p).Shifts[key]
end

function PhinProfile.midiAt(i, i2, y)
	local midi = PhinProfile.openMidi(i, y)
	local fretOffset = PhinProfile.FretOffsets[i2 + 1]
	if not (midi and fretOffset) then return nil end
	return midi + fretOffset
end

function PhinProfile.pitchClass(p)
	return p % 12
end

function PhinProfile.pitchClassName(p)
	return v[p % 12 + 1]
end

function PhinProfile.noteName(p)
	return v[p % 12 + 1] .. tostring(math.floor(p / 12) - 1)
end

function PhinProfile.reachableNotes(id)
	local midiAtSet = {}
	local result = {}
	for i = 1, PhinProfile.StringCount do
		for j = 0, PhinProfile.PositionCount - 1 do
			local midiAt = PhinProfile.midiAt(i, j, id)
			if not midiAtSet[midiAt] then
				midiAtSet[midiAt] = true
				table.insert(result, midiAt)
			end
		end
	end
	table.sort(result)
	return result
end

function PhinProfile.positionsOfPitchClass(size, p)
	local result = {}
	for i = 1, PhinProfile.StringCount do
		result[i] = {}
		for j = 0, PhinProfile.PositionCount - 1 do
			if PhinProfile.midiAt(i, j, p) % 12 == size % 12 then
				table.insert(result[i], j)
			end
		end
	end
	return result
end

function PhinProfile.fullRange()
	local v2 = math.huge
	local v3 = -math.huge
	for _, tuning in ipairs(PhinProfile.Tunings) do
		for _, v4 in ipairs(PhinProfile.reachableNotes(tuning.Id)) do
			if v4 < v2 then v2 = v4 end
			if v3 < v4 then v3 = v4 end
		end
	end
	return v2, v3
end

return PhinProfile