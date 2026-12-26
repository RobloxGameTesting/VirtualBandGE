local PhinProfile = require(script.Parent:WaitForChild("PhinProfile"))

local PhinSamples = {}

PhinSamples.CorrectTuning = true

PhinSamples.Anchors = {
	{
		Name = "E3",
		Midi = 52,
		File = "Phin_E3",
		TuneCents = -17.5,
		Core = true,
		AssetId = "rbxassetid://87495342261589",
	},
	{
		Name = "G3",
		Midi = 55,
		File = "Phin_G3",
		TuneCents = -11.5,
		Core = true,
		AssetId = "rbxassetid://91704640322006",
	},
	{ Name = "A3", Midi = 57, File = "Phin_A3", TuneCents = 0.5, Core = true, AssetId = "rbxassetid://135485748693689" },
	{ Name = "B3", Midi = 59, File = "Phin_B3", TuneCents = 10, Core = false, AssetId = "rbxassetid://71573902014044" },
	{ Name = "C4", Midi = 60, File = "Phin_C4", TuneCents = 10.5, Core = true, AssetId = "rbxassetid://89951053035412" },
	{ Name = "D4", Midi = 62, File = "Phin_D4", TuneCents = 9, Core = false, AssetId = "rbxassetid://71236433872613" },
	{ Name = "E4", Midi = 64, File = "Phin_E4", TuneCents = 4, Core = false, AssetId = "rbxassetid://71593549516557" },
	{ Name = "F4", Midi = 65, File = "Phin_F4", TuneCents = 14.5, Core = true, AssetId = "rbxassetid://80467339582928" },
	{ Name = "G4", Midi = 67, File = "Phin_G4", TuneCents = 9, Core = false, AssetId = "rbxassetid://119408487824498" },
	{ Name = "A4", Midi = 69, File = "Phin_A4", TuneCents = 13, Core = false, AssetId = "rbxassetid://90396870868480" },
	{
		Name = "B4",
		Midi = 71,
		File = "Phin_B4",
		TuneCents = 15.5,
		Core = true,
		AssetId = "rbxassetid://117778363888296",
	},
	{
		Name = "C5",
		Midi = 72,
		File = "Phin_C5",
		TuneCents = 3.5,
		Core = false,
		AssetId = "rbxassetid://132200262906959",
	},
	{
		Name = "D5",
		Midi = 74,
		File = "Phin_D5",
		TuneCents = 7.5,
		Core = false,
		AssetId = "rbxassetid://109529374823035",
	},
	{ Name = "E5", Midi = 76, File = "Phin_E5", TuneCents = 10.5, Core = true, AssetId = "rbxassetid://73694833964542" },
	{ Name = "G5", Midi = 79, File = "Phin_G5", TuneCents = 9, Core = false, AssetId = "rbxassetid://76905673623915" },
	{ Name = "A5", Midi = 81, File = "Phin_A5", TuneCents = 13, Core = true, AssetId = "rbxassetid://97792656270302" },
}

local function validId(assetId): boolean -- 3 equivalent calls inferred from this helper
	if type(assetId) ~= "string" then return false end
	local match = assetId:match("^rbxassetid://(%d+)$")
	return match ~= nil and tonumber(match) ~= 0
end

function PhinSamples.setAssetIds(assetIds)
	for _, anchor in ipairs(PhinSamples.Anchors) do
		if assetIds[anchor.File] ~= nil then
			anchor.AssetId = assetIds[anchor.File]
		end
	end
end

function PhinSamples.isReady(): boolean
	for _, anchor in ipairs(PhinSamples.Anchors) do
		if anchor.Core and not validId(anchor.AssetId) then -- inferred equivalent call
			return false
		end
	end
	return true
end

function PhinSamples.missing()
	local v = {}
	local v2 = {}
	for _, anchor in ipairs(PhinSamples.Anchors) do
		if not validId(anchor.AssetId) then -- inferred equivalent call
			table.insert(anchor.Core and v or v2, anchor.File)
		end
	end
	return v, v2
end

local function nearest(p, callback)
	local v, v2
	for _, anchor in ipairs(PhinSamples.Anchors) do
		if callback(anchor) then
			local v3 = math.abs(p - anchor.Midi)
			if v == nil or v3 < v2 then
				v = anchor
				v2 = v3
			end
		end
	end
	return v
end

local function isUploaded(p)
	return validId(p.AssetId) -- inferred equivalent call
end

function PhinSamples.resolve(p)
	local v = nearest(p, isUploaded)
	if not v then
		return nil
	end
	local v2 = p - v.Midi
	local v3 = if PhinSamples.CorrectTuning then v.TuneCents or 0 else 0
	return v, 2 ^ ((v2 - v3 / 100) / 12), v2
end

function PhinSamples.report(p)
	local midi = 0
	for _, anchor in ipairs(PhinSamples.Anchors) do
		if midi < anchor.Midi then midi = anchor.Midi end
	end
	local maxShift = 0
	local noteName
	local maxShiftInRange = 0
	local topNotesAbove = {}
	for _, v in ipairs(PhinProfile.reachableNotes(p)) do
		local v2 = nearest(v, function(p2) return p2.Core end)
		local v3 = math.abs(v - v2.Midi)
		if maxShift < v3 then
			maxShift = v3
			noteName = PhinProfile.noteName(v)
		end
		if midi + 2 < v then
			table.insert(topNotesAbove, PhinProfile.noteName(v))
		elseif maxShiftInRange < v3 then
			maxShiftInRange = v3
		end
	end
	return {
		MaxShift = maxShift,
		WorstNote = noteName,
		MaxShiftInRange = maxShiftInRange,
		TopNotesAbove = topNotesAbove,
	}
end

return PhinSamples