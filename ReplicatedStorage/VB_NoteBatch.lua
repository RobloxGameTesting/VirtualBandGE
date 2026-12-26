local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VBNoteBatch = {}
VBNoteBatch.CFG = {
	START = 20,
	EVERY = 0.05,
	MAX = 16,
}

function VBNoteBatch.off(): boolean
	return ReplicatedStorage:GetAttribute("VB_NoteBatchOff") == true
end
function VBNoteBatch.isBundle(p): boolean
	return type(p) == "table"
end

function VBNoteBatch.sender(callback, count, step)
	step = step or VBNoteBatch.CFG.MAX
	local nows = {}
	local v
	local flag = false
	local function flush()
		flag = false
		local v2 = v
		v = nil
		if not v2 then return end
		for i = 1, #v2, step do
			callback(table.move(v2, i, math.min(#v2, i + step - 1), 1, {}))
		end
	end
	return function(...)
		local now = os.clock()
		nows[#nows + 1] = now
		while nows[1] and now - nows[1] > 1 do
			table.remove(nows, 1)
		end
		if v or #nows > VBNoteBatch.CFG.START and not VBNoteBatch.off() then
			local v2 = table.create(count, false)
			for i = 1, count do
				local v3 = select(i, ...)
				if v3 ~= nil then v2[i] = v3 end
			end
			v = v or {}
			v[#v + 1] = v2
			if not flag then
				flag = true
				task.delay(VBNoteBatch.CFG.EVERY, flush)
			end
		else
			callback(...)
		end
	end
end

function VBNoteBatch.each(list, p, callback)
	for i = 1, p or VBNoteBatch.CFG.MAX do
		local item = list[i]
		if type(item) ~= "table" then
			break
		end
		callback(item)
	end
end

function VBNoteBatch.pack(count, ...)
	local result = table.create(count, false)
	for i = 1, count do
		local v = select(i, ...)
		if v ~= nil then result[i] = v end
	end
	return result
end

return VBNoteBatch