local VBHotbar = {}
local v = {}
local lastValue = true
local bindableEvent = Instance.new("BindableEvent")
VBHotbar.changed = bindableEvent.Event
function VBHotbar.get()
	return lastValue
end
function VBHotbar.set(value2, value)
	v[value or "play"] = not value2 or nil
	local v2 = next(v) == nil
	if v2 ~= lastValue then
		lastValue = v2
		bindableEvent:Fire(v2)
	end
end
return VBHotbar