local VB_Stage = require(script.Parent:WaitForChild("VB_Stage"))

local VBConcert = {}

VBConcert.REQUEST = "VB_ConcertRequest"
VBConcert.ACTIVITY = "VB_ConcertActivity"
VBConcert.ATTR = "VB_Concert"

VBConcert.CODE_NOTE = 1
VBConcert.CODE_DRUM = 2
VBConcert.CODE_PIANO = 3

VBConcert.EXIT_MARGIN = 8
VBConcert.HALL_EXIT_MARGIN = 1.5
VBConcert.CHECK_INTERVAL = 0.5
VBConcert.REQUEST_COOLDOWN = 0.4

VBConcert.FLUSH_INTERVAL = 0.05
VBConcert.MAX_EVENTS_PER_FLUSH = 24
VBConcert.MAX_EVENTS_PER_SEC = 24
VBConcert.BURST = 12

function VBConcert.radius()
	return VB_Stage.outputPart() and VB_Stage.FAR or nil
end

function VBConcert.inRange(p, value)
	local nearest = VB_Stage.nearest(p)
	if nearest and nearest:GetAttribute("VB_NoConcert") then return false end
	local outputPart = VB_Stage.outputPart(nearest)
	if not outputPart then return false end
	local v = VB_Stage.inHall(p, math.min(value or 0, VBConcert.HALL_EXIT_MARGIN))
	if v ~= nil then return v end
	return (p - outputPart.Position).Magnitude <= VB_Stage.FAR + (value or 0)
end

function VBConcert.decodeNote(p)
	local v = bit32.band(bit32.rshift(p, 3), 7)
	local v2 = bit32.band(bit32.rshift(p, 11), 15)
	return v, v2, bit32.band(p, 32768) ~= 0, bit32.band(p, 1) ~= 0, bit32.band(p, 512) ~= 0
end

return VBConcert