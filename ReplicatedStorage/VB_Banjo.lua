local VBBanjo = {}
VBBanjo.DisplayName = "Banjo"
VBBanjo.StringCount = 5
VBBanjo.PositionCount = 13
VBBanjo.Strings = { 62, 59, 55, 50, 67 }
VBBanjo.Tunings = { { Id = "OPEN_G", Name = "g D G B D" } }

function VBBanjo.midiAt(key, p)
	local str = VBBanjo.Strings[key]
	if not str or p < 0 or VBBanjo.PositionCount <= p then return nil end
	return str + (key == 5 and math.max(p - 5, 0) or p)
end

return VBBanjo