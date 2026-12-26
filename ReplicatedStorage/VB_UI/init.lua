local VBUI = {}
for _, childName in ipairs({ "Core", "Button", "Inputs", "Data", "Window", "Instrument" }) do
	for k, v in pairs(require(script:WaitForChild(childName))) do
		VBUI[k] = v
	end
end
local Config = require(script.Config)
local Sheet = require(script.Sheet)
local Motion = require(script.Motion)
VBUI.config = Config
VBUI.sheet = Sheet
VBUI.motion = Motion
VBUI.color, VBUI.tag = VBUI.sheet.color, VBUI.sheet.tag
VBUI.setAccent = VBUI.sheet.accent
VBUI.device = nil
setmetatable(VBUI, {
	__index = function(_, key)
		if key == "device" then return require(script.Core).device end
		return nil
	end,
})
function VBUI.gallery()
	return require(script:WaitForChild("Gallery"))(VBUI)
end
return VBUI