local VRCameraTeleportDetector = {
	JUMP_STUDS = 4,

	SETTLED_STUDS = 1,

	DEBOUNCE_SECONDS = 0.25,
}

function VRCameraTeleportDetector.shouldRecenter(p: number?, p2: number, p3: number?, p4: number): boolean
	if p2 <= VRCameraTeleportDetector.JUMP_STUDS then
		return false
	end

	if p ~= nil and VRCameraTeleportDetector.SETTLED_STUDS <= p then
		return false
	end

	if p3 ~= nil and p4 - p3 < VRCameraTeleportDetector.DEBOUNCE_SECONDS then
		return false
	end

	return true
end

return VRCameraTeleportDetector