local VBStrumGesture = {}
VBStrumGesture.__index = VBStrumGesture

local function clamp(value, low, high) -- 1 equivalent call inferred from this helper
	if value < low then
		return low
	elseif high < value then
		return high
	end
	return value
end

function VBStrumGesture.new(options)
	options = options or {}
	local object = setmetatable({}, VBStrumGesture)
	object.stringCount = options.stringCount or 6
	object.lowOnTop = options.lowOnTop ~= false
	object.height = options.height or 100
	object.minTravelFrac = options.minTravelFrac or 0.07
	object.reverseFrac = options.reverseFrac or 0.05
	object.fullSpeed = options.fullSpeed or 6
	object.staggerSlow = options.staggerSlow or 0.012
	object.staggerFast = options.staggerFast or 0.004
	object.touches = {}
	return object
end

function VBStrumGesture:setGeometry(height, stringCount)
	if height and height > 0 then self.height = height end
	if stringCount and stringCount > 0 then self.stringCount = stringCount end
end

function VBStrumGesture:rowY(i)
	return self.height * (i - 0.5) / self.stringCount
end

function VBStrumGesture:stringOfRow(p)
	if self.lowOnTop then return p end
	return self.stringCount + 1 - p
end

function VBStrumGesture:_minTravel(): number
	return math.max(10, self.height * self.minTravelFrac)
end
function VBStrumGesture:_reverseTravel(): number
	return math.max(6, self.height * self.reverseFrac)
end

function VBStrumGesture:began(key, _, p, lastT, key2)
	local set = {}
	if key2 then set[key2] = true end
	local touches = self.touches
	touches[key] = {
		lastY = p, lastT = lastT, dir = 0, anchorY = p, extremeY = p, scanY = nil,
		crossed = set, count = if key2 then 1 else 0,
		speed = nil,
	}
end

function VBStrumGesture:rowAt(p)
	local v = self.height / self.stringCount
	local v2 = math.floor(p / v) + 1
	if p < 0 or v2 < 1 or self.stringCount < v2 then return nil end
	return v2
end

function VBStrumGesture:ended(key)
	self.touches[key] = nil
end
function VBStrumGesture:cancel()
	self.touches = {}
end
function VBStrumGesture.isActive(p): boolean
	return next(p.touches) ~= nil
end

function VBStrumGesture:moved(key, _, p, lastT)
	local touch = self.touches[key]
	if not touch then return {} end
	local v = p - touch.lastY
	if v == 0 then return {} end

	local dir = if v > 0 then 1 else -1
	local v2 = math.max(lastT - touch.lastT, 1 / 120)
	local v3 = math.abs(v) / v2 / self.height
	touch.speed = touch.speed and touch.speed * 0.5 + v3 * 0.5 or v3
	local lastY = touch.lastY
	touch.lastY = p
	touch.lastT = lastT

	if touch.dir == 0 then
		touch.dir = dir
		touch.anchorY = lastY
		touch.extremeY = p
	elseif dir ~= touch.dir then
		if math.abs(p - touch.extremeY) >= self:_reverseTravel() then
			local extremeY = touch.extremeY
			touch.dir = dir
			touch.anchorY = extremeY
			touch.extremeY = p
			touch.scanY = nil
			touch.crossed = {}
			touch.count = 0
		else
			return {}
		end
	elseif dir > 0 then
		touch.extremeY = math.max(touch.extremeY, p)
	else
		touch.extremeY = math.min(touch.extremeY, p)
	end

	if not touch.scanY then
		if math.abs(p - touch.anchorY) < self:_minTravel() then return {} end
		touch.scanY = touch.anchorY
	end
	local scanY = touch.scanY
	if touch.dir > 0 and p <= scanY or touch.dir < 0 and scanY <= p then return {} end

	local speed = clamp((touch.speed or 0) / self.fullSpeed, 0, 1) -- inferred equivalent call
	local v4 = {}
	for i = 1, self.stringCount do
		local rowY = self:rowY(i)

		local v5 = if touch.dir > 0 then scanY < rowY and rowY <= p else rowY < scanY and p <= rowY
		if v5 and not touch.crossed[i] then v4[#v4 + 1] = i end
	end
	touch.scanY = p
	if touch.dir < 0 then
		table.sort(v4, function(a, b): boolean return b < a end)
	end
	local v5 = self.staggerSlow + (self.staggerFast - self.staggerSlow) * speed
	local result = {}
	for i, row in ipairs(v4) do
		touch.crossed[row] = true
		touch.count += 1
		result[i] = {
			string = self:stringOfRow(row), row = row, dir = touch.dir, speed01 = speed,
			order = touch.count,
			offset = (i - 1) * v5,
		}
	end
	return result
end

return VBStrumGesture