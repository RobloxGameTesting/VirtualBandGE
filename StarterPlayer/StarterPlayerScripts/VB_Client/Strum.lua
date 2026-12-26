local UserInputService = game:GetService("UserInputService")

local Strum = {}
Strum.__index = Strum

local v = {
	[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5, [Enum.KeyCode.Six] = 6, [Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8, [Enum.KeyCode.Nine] = 9, [Enum.KeyCode.Zero] = 10, [Enum.KeyCode.Minus] = 11, [Enum.KeyCode.Equals] = 12,
}

local v2 = {
	[Enum.KeyCode.S] = 1,
	[Enum.KeyCode.W] = -1,
}

local v3 = not UserInputService.TouchEnabled

function Strum.new(ctx)
	local object = setmetatable({}, Strum)
	object.ctx = ctx
	object.core = ctx.Core.new({
		chords = ctx.Chords, instrument = ctx.instrument, config = ctx.getConfig(),
		getTuning = ctx.getTuning, getRange = ctx.getRange,
	})
	object.enabled = false
	object.epoch = 0
	object.pending = 0
	object.lastPlay = {}
	object.keysDown = {}
	object.changeListeners = {}
	object.pluckListeners = {}
	return object
end

local function addListener(list, value) -- 2 equivalent calls inferred from this helper
	list[#list + 1] = value
	return function()
		for i, item in ipairs(list) do
			if item == value then
				table.remove(list, i)
				break
			end
		end
	end
end
function Strum:onChanged(p)
	return addListener(self.changeListeners, p) -- inferred equivalent call
end
function Strum:onPluck(p)
	return addListener(self.pluckListeners, p) -- inferred equivalent call
end

local function fire(list, ...)
	for _, callback in ipairs(list) do
		local success, result = pcall(callback, ...)
		if not success then warn("[Strum] listener error: " .. tostring(result)) end
	end
end

function Strum:setEnabled(enabled)
	enabled = if enabled then true else false
	if enabled == self.enabled then return end
	self.enabled = enabled
	self.epoch += 1
	self.keysDown = {}
	self.lastPlay = {}
	if not enabled then self.core:cancelPresses() end
	fire(self.changeListeners)
end

function Strum.isEnabled(p)
	return p.enabled
end

function Strum:setConfig(config)
	self.core:setConfig(config)
	fire(self.changeListeners)
end

function Strum:invalidate()
	self.core:invalidate()
	fire(self.changeListeners)
end

function Strum:pressBegin(p)
	if not self.enabled then return end
	self.core:pressBegin(p, os.clock())
	fire(self.changeListeners)
end

function Strum:pressEnd(p)
	self.core:pressEnd(p, os.clock())
	fire(self.changeListeners)
end

function Strum:pressCancel(p)
	self.core:pressCancel(p)
	fire(self.changeListeners)
end

function Strum:_gap(p)
	if not v3 then return nil end
	local strumSpeed = self.ctx.getConfig().strumSpeed
	if type(strumSpeed) ~= "number" then strumSpeed = 100 end
	strumSpeed = math.clamp(strumSpeed, 0, 100)
	if strumSpeed >= 100 and not p then return nil end
	return 0.004 + 0.066 * (1 - strumSpeed / 100) ^ 1.5
end

function Strum:handleKey(key, p): boolean
	local v4 = v2[key]
	if v4 then
		if not self.enabled then return false end
		if p and not UserInputService:GetFocusedTextBox() then self:keyStrum(v4) end
		return true
	else
		local v5 = v[key]
		if not v5 then return false end
		if p then
			if not self.enabled then return false end
			if UserInputService:GetFocusedTextBox() then return false end
			if self.keysDown[v5] then return true end
			self.keysDown[v5] = true
			self:pressBegin(v5)
			return true
		end

		if self.keysDown[v5] then
			self.keysDown[v5] = nil
			self:pressEnd(v5)
			return true
		end
		return false
	end
end

function Strum:_play(data, dir, preview)
	local ctx = self.ctx
	local v4 = {
		string = data.string, fret = data.fret, dir = dir, strum = true, preview = preview or false,
		muted = ctx.isMuted and ctx.isMuted() or false,
	}
	if ctx.stopString then pcall(ctx.stopString, data.string) end
	local success, result = pcall(ctx.playNote, data.midi, data.vel, v4)
	if not success then warn("[Strum] playNote failed: " .. tostring(result)) end
	fire(self.pluckListeners, data.string, dir, data.vel, v4.muted)
end

function Strum:_schedule(p, p2, p3)
	if self.pending >= 24 then return end
	local epoch = self.epoch
	if p.delay <= 0.0005 then
		self:_play(p, p2, p3)
		return
	end
	self.pending += 1
	task.delay(p.delay, function()
		self.pending -= 1
		if self.epoch ~= epoch then return end
		if not (p3 or self.enabled) then return end
		self:_play(p, p2, p3)
	end)
end

function Strum:_humanize(p, i)
	local v4 = self.ctx.getHuman and self.ctx.getHuman() or 0
	if i > 1 and v4 > 0 then
		p.delay = math.max(0, p.delay + v4 * 0.012 * (math.random() * 1.6 - 0.6))
	end
end
function Strum:_chordStop()
	local ctx = self.ctx
	if ctx.chordStop and ctx.chordStop() and ctx.stopAll then pcall(ctx.stopAll) end
end

function Strum:onPlucks(list)
	if not self.enabled or #list == 0 then return end
	if list[1].order == 1 then self:_chordStop() end
	local entries = {}
	for _, item in ipairs(list) do
		local pluck = self.core:pluck(item)
		if pluck then entries[#entries + 1] = { ev = pluck, dir = item.dir, order = item.order } end
	end
	if #entries == 0 then return end
	local now = os.clock()
	local gap = self:_gap(false)
	local delay = 0
	if gap then
		for _, v4 in ipairs(entries) do
			local v5 = now
			if v4.order ~= 1 and self.nextSlot and now < self.nextSlot then v5 = self.nextSlot end
			v4.ev.delay = v5 - now
			self.nextSlot = v5 + gap
		end
	else
		delay = entries[1].ev.delay
		for _, v4 in ipairs(entries) do
			if v4.ev.delay < delay then delay = v4.ev.delay end
		end
	end
	for i, v4 in ipairs(entries) do
		local ev = v4.ev
		ev.delay -= delay
		self:_humanize(ev, i)
		local v5 = self.lastPlay[ev.string]
		if not v5 or now - v5 >= 0.03 then
			self.lastPlay[ev.string] = now + ev.delay
			self:_schedule(ev, v4.dir, false)
		end
	end
end

function Strum:keyStrum(p)
	if not self.enabled then return end
	local now = os.clock()
	local gap = self:_gap(true)
	self:_chordStop()
	for i, v4 in ipairs(self.core:planWholeStrum(p, 0.6)) do
		if gap then v4.delay = (i - 1) * gap end
		self:_humanize(v4, i)
		local v5 = self.lastPlay[v4.string]
		if not v5 or now - v5 >= 0.03 then
			self.lastPlay[v4.string] = now + v4.delay
			self:_schedule(v4, p, false)
		end
	end
end

function Strum:previewChord(p, p2, p3)
	local planWholeStrum = self.core:planWholeStrum(1, 0.4, p, p2, p3)
	self.epoch += 1
	for _, v4 in ipairs(planWholeStrum) do
		self:_schedule(v4, 1, true)
	end
end

function Strum:destroy()
	self.enabled = false
	self.epoch += 1
	self.core:cancelPresses()
	self.keysDown = {}
	self.changeListeners = {}
	self.pluckListeners = {}
end

return Strum