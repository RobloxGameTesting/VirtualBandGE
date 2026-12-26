local VBStrumCore = {}
VBStrumCore.__index = VBStrumCore

function VBStrumCore.new(data)
	local object = setmetatable({}, VBStrumCore)
	object.chords = data.chords
	object.instrument = data.instrument
	object.cfg = data.config
	object.getTuning = data.getTuning
	object.getRange = data.getRange or function(): (nil, nil) return nil, nil end
	object.selected = 1
	object.held = {}
	object.cache = {}
	object.cacheSig = nil
	return object
end

function VBStrumCore:slots()
	return self.cfg[self.instrument].slots
end

function VBStrumCore:style()
	if self.instrument == "bass" then return self.cfg.bass.style or "root" end
	return "full"
end

function VBStrumCore:holdSec()
	return self.cfg.holdSec or 0.25
end

function VBStrumCore:setConfig(cfg)
	self.cfg = cfg
	self:invalidate()
end

function VBStrumCore:invalidate()
	self.cache = {}
	self.cacheSig = nil
end

function VBStrumCore:activeSlot()
	local v = self.held[#self.held]
	return v and v.slot or self.selected
end

function VBStrumCore.isHeld(p, p2): boolean
	for _, v in ipairs(p.held) do
		if v.slot == p2 then return true end
	end
	return false
end

function VBStrumCore:pressBegin(slot, p)
	if slot < 1 or #self:slots() < slot then return end
	for i = #self.held, 1, -1 do
		if self.held[i].slot == slot then table.remove(self.held, i) end
	end
	self.held[#self.held + 1] = { slot = slot, t = p }
end
function VBStrumCore:pressEnd(selected, p): nil | string
	for i = #self.held, 1, -1 do
		local v = self.held[i]
		if v.slot == selected then
			table.remove(self.held, i)
			if p - v.t < self:holdSec() then
				self.selected = selected
				return "tap"
			end
			return "hold"
		end
	end
	return nil
end

function VBStrumCore:cancelPresses()
	self.held = {}
end

function VBStrumCore:pressCancel(p)
	for i = #self.held, 1, -1 do
		if self.held[i].slot == p then table.remove(self.held, i) end
	end
end

function VBStrumCore:notesFor(key)
	key = key or self:activeSlot()
	local tuning = self.getTuning()
	local range, hi = self.getRange()
	local cacheSig = table.concat(tuning, ",") .. "|" .. tostring(range) .. "|" .. tostring(hi) .. "|" .. self:style()
	if cacheSig ~= self.cacheSig then
		self.cache = {}
		self.cacheSig = cacheSig
	end
	local v = self.cache[key]
	if v then return v end
	local v2 = self:slots()[key]
	local styleNotes = self.chords.styleNotes(v2.r, v2.t, tuning, self.instrument, self:style(), {
		lo = range,
		hi = hi,
		bass = v2.b,
	})
	self.cache[key] = styleNotes
	return styleNotes
end

function VBStrumCore:notesForChord(p, p2, bass)
	local tuning = self.getTuning()
	local range, hi = self.getRange()
	return self.chords.styleNotes(p, p2, tuning, self.instrument, self:style(), { lo = range, hi = hi, bass = bass })
end
function VBStrumCore:pluck(data)
	local notesFor = self:notesFor()
	if #notesFor == 0 then return nil end
	local sens = self.cfg.sens or 1
	local v, v2
	if self.instrument == "bass" and self:style() ~= "full" then
		local entries = {}
		if data.dir >= 0 then
			for i = 1, #notesFor do
				entries[i] = notesFor[i]
			end
		else
			for i = #notesFor, 1, -1 do
				entries[#entries + 1] = notesFor[i]
			end
		end
		v = entries[data.order]
		if not v then return nil end
		v2 = #entries > 1 and (data.order - 1) / (#entries - 1) or 0
	else
		local found
		for i, v3 in ipairs(notesFor) do
			if v3.string == data.string then
				v = v3
				found = i
				break
			end
		end
		if not v then return nil end
		local v3 = data.dir >= 0 and found or #notesFor + 1 - found
		v2 = #notesFor > 1 and (v3 - 1) / (#notesFor - 1) or 0
	end
	return {
		midi = v.midi, string = v.string, fret = v.fret, delay = data.offset or 0,
		vel = self.chords.velocity(data.speed01, v2, sens),
	}
end

function VBStrumCore:planWholeStrum(value, value2, p, p2, p3)
	local v = p and self:notesForChord(p, p2, p3) or self:notesFor()
	return self.chords.planStrum(v, value or 1, value2 or 0.4, self.cfg.sens or 1)
end

return VBStrumCore