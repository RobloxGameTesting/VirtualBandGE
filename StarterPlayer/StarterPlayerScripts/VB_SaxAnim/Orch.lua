local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_Orchestra = require(ReplicatedStorage:WaitForChild("VB_Orchestra"))
local VB_Sax = require(ReplicatedStorage:WaitForChild("VB_Sax"))

local PianoAnim = require(script.Parent.Parent:WaitForChild("VB_PianoClient"):WaitForChild("PianoAnim"))

local Orch = {}

local _ = {
	BOW_SPEED = 0.42,
	BOW_LIFT = 0.16,
	BOW_FOLLOW = 14,
	HAND_FOLLOW = 12,
	SLIDE_FOLLOW = 20,
	KEY_FOLLOW = 30,
	SWAY = math.rad(1.5),
	DIP = 0.027925268031909273,
}

local v = {
	violin = {
		open = { 55, 62, 69, 76 }, string = 0.328, neck = { 0, -0.9929, 0.1191 }, first = 0.041,
		contact = {
			{ -0.01647, 0.027, 0.02705 },
			{ -0.00551, 0.027, 0.02929 },
			{ 0.00551, 0.027, 0.02847 },
			{ 0.01647, 0.027, 0.02469 },
		},
		tilt = { -0.33, -0.11, 0.11, 0.33 }, tip = -1,
		hair = {
			{ 0.16275, -0.179, -0.02 },
			{ 0.16275, 0.476, -0.02 },
		}, grip = { 0.186, -0.2, -0.02 },
	}, cello = {
		open = { 36, 43, 50, 57 }, string = 0.695, neck = { 0, -0.985, 0.1724 }, first = 0.09,
		contact = {
			{ -0.0226, 0.05, 0.0768 },
			{ -0.0076, 0.05, 0.0799 },
			{ 0.0076, 0.05, 0.0788 },
			{ 0.0226, 0.05, 0.0743 },
		},
		tilt = { -0.36, -0.12, 0.12, 0.36 }, tip = 1,
		hair = {
			{ 0.3205, -0.2305, -0.06 },
			{ 0.3205, 0.39, -0.06 },
		}, grip = { 0.343, -0.262, -0.06 },
	},
}
local v2 = { "Bow_Stick", "Bow_Frog", "Bow_Hair" }

local v3 = { [0] = {}, { 2 }, { 1 }, { 1, 2 }, { 2, 3 }, { 1, 3 }, { 1, 2, 3 } }
local v4 = { 58, 65, 70, 74, 77, 82, 86 }
local v5 = { 46, 53, 58, 62, 65, 70 }
local v6 = { [0] = 0, 0.08, 0.165, 0.255, 0.35, 0.455, 0.565 }
local function below(list, note): number -- 2 equivalent calls inferred from this helper
	for _, item in ipairs(list) do
		if note <= item then return math.min(item - note, 6) end
	end
	return 0
end

local v7 = {
	Key_C1 = { -11.59 }, Key_Bb = { -11.59 }, Key_A = { -11.59 }, Key_G = { -11.7 }, Key_Fsharp = { -11.59 }, Key_F = { -11.59 }, Key_E = { -11.59 },
	Key_D = { -11.59 }, Key_Gsharp = { -9.81 }, Key_Thumb = { 11.68 }, Key_Eflat = { 11.89 }, Key_FootCsharp = { 12.65 }, Key_FootC = { 12.65 },
}
local v8 = {
	Key_A = { "Key_Bb" },
	Key_F = { "Key_Bb", "Key_Fsharp" },
	Key_E = { "Key_Fsharp" },
	Key_D = { "Key_Fsharp" },
	Key_FootC = { "Key_FootCsharp" },
}
local v9 = {
	[0] = "C1 Eflat", "Eflat", "Thumb C1 A G F E D", "Thumb C1 A G F E D Eflat", "Thumb C1 A G F E Eflat", "Thumb C1 A G F Eflat", "Thumb C1 A G D Eflat",
	"Thumb C1 A G Eflat", "Thumb C1 A G Gsharp Eflat", "Thumb C1 A Eflat", "Thumb C1 F Eflat", "Thumb C1 Eflat",
}
local function fluteKeys(note)
	local v10

	if note == 60 then
		v10 = "Thumb C1 A G F E D FootC"
	elseif note == 61 then
		v10 = "Thumb C1 A G F E D FootCsharp"
	else
		v10 = v9[note % 12]
	end
	local result = {}
	for k in v10:gmatch("%S+") do
		local v11 = "Key_" .. k
		result[v11] = true
		for _, v12 in ipairs(v8[v11] or {}) do
			result[v12] = true
		end
	end
	if note == 74 or note == 75 then result.Key_C1 = nil end
	return result
end

local function follow(p, p2): number -- 4 equivalent calls inferred from this helper
	return 1 - math.exp(-p * p2)
end

function Orch.new(data)
	local VB_Inst = data.model:GetAttribute("VB_Inst")
	local v10 = {
		inst = VB_Inst, hold = VB_Orchestra.HOLD[VB_Inst], origin = CFrame.new(data.body.PivotOffset.Position),
		parts = {}, amt = {},
	}
	local scale = v10.hold.scale
	function v10.pt(p)
		return VB_Orchestra.point(p, scale)
	end
	for _, part in ipairs(data.model:GetDescendants()) do
		local VB_SaxWeld = part:IsA("BasePart") and part:FindFirstChild("VB_SaxWeld")
		if VB_SaxWeld then
			v10.parts[part.Name] = {
				w = VB_SaxWeld,
				base = VB_SaxWeld.C0,
				pivot = CFrame.new(part.PivotOffset.Position),
			}
			v10.amt[part.Name] = 0
		end
	end
	local bow = v[VB_Inst]
	if bow then
		v10.bow = bow
		local pos = v10.pt(bow.hair[1])
		local v11 = v10.pt(bow.hair[2])
		v10.len = (v11 - pos).Magnitude
		local unit = (v11 - pos).Unit
		local dir = VB_Orchestra.dir({ -1, 0, 0 })
		v10.bowRest = CFrame.fromMatrix(pos, unit, dir):Inverse()
		v10.grip = v10.pt(bow.grip)
		v10.s = 0.3
		v10.way = 1
		v10.str = 2.5
		v10.lift = 1
		v10.shift = 0
	end
	v10.slide = 0
	if v10.hold.poles and data.poleL then
		local poleL = data.poleL
		local poleR = data.poleR
		poleL.Position, poleR.Position = v10.hold.poles[1], v10.hold.poles[2]
	end
	return v10
end

local function bowStep(data, orch, data2, p, p2, p3)
	local bow = orch.bow
	local once = data2 and data2.def and data2.def.once
	local strGoal = 1
	if p then
		for i, v10 in ipairs(bow.open) do
			if v10 <= data2.note then strGoal = i end
		end

		local v10 = data2.note - bow.open[strGoal]
		local v11 = bow.string * (1 - 2 ^ (-v10 / 12))
		orch.shiftGoal = math.max(0, v11 - bow.first)
		orch.strGoal = strGoal
	end

	orch.shift += ((orch.shiftGoal or 0) - orch.shift) * (1 - math.exp(-12 * p3))
	orch.str += ((orch.strGoal or 2.5) - orch.str) * (1 - math.exp(-14 * p3))
	local v10 = p and not once
	local lift = orch.lift
	local v11 = (if v10 then 0 else 1) - orch.lift
	local v12 = if v10 then 30 else 8
	orch.lift = lift + v11 * follow(v12, p3) -- inferred equivalent call
	if v10 then
		if p2 then orch.way = -orch.way end
		orch.s += orch.way * 0.42 * p3
	end
	if orch.s > 0.86 then
		orch.s = 0.86
		orch.way = -1
	elseif orch.s < 0.12 then
		orch.s = 0.12
		orch.way = 1
	end

	local str = math.clamp(math.floor(orch.str), 1, 3)
	local v13 = orch.str - str
	local lerped = orch.pt(bow.contact[str]):Lerp(orch.pt(bow.contact[str + 1]), v13)
	local v14 = bow.tilt[str] + (bow.tilt[str + 1] - bow.tilt[str]) * v13
	local dir = VB_Orchestra.dir({ math.sin(v14), 0, math.cos(v14) })
	local dir2 = VB_Orchestra.dir({ math.cos(v14) * bow.tip, 0, -math.sin(v14) * bow.tip })
	local v15 = lerped + dir * (0.16 * orch.lift)
	local cframe = CFrame.fromMatrix(v15 - dir2 * (orch.len * orch.s), dir2, -dir) * orch.bowRest
	local v16 = orch.origin * cframe * orch.origin:Inverse()
	for _, v17 in ipairs(v2) do
		local part = orch.parts[v17]
		if part then part.w.C0 = v16 * part.base end
	end
	if data.rAtt then
		data.rAtt.Position = (orch.origin * cframe * CFrame.new(orch.grip)).Position
		data.lAtt.Position = data.lBase + orch.pt(bow.neck) * orch.shift
	end
end

local function keytarStep(state, orch, p, _): boolean
	local total = 0
	local count = 0
	local total2 = 0
	for k, v10 in pairs(PianoAnim.keysOf(state.model) or {}) do
		if v10.target == 1 then
			total += orch.parts[v10.part.Name].base.X
			count += 1
			total2 += k * k
		end
	end
	if count > 0 and total2 ~= orch.sig and (orch.n or 0) <= count then state.dip = 1 end
	orch.sig = total2
	orch.n = count
	if count > 0 then orch.x = total / count end
	if state.rAtt then
		orch.push = (orch.push or 0) + ((count > 0 and 1 or 0) - (orch.push or 0)) * follow(30, p) -- inferred equivalent call
		orch.at = (orch.at or state.rBase.X) + ((orch.x or state.rBase.X) - (orch.at or state.rBase.X)) * follow(12, p) -- inferred equivalent call
		state.rAtt.Position = Vector3.new(orch.at, state.rBase.Y, state.rBase.Z + 0.07 * orch.push)
	end
	return count > 0
end

function Orch:step(data, p, p2, p3)
	local orch = self.orch
	if orch.inst == "keytar" then
		data = nil
		p = false
	end
	local v10 = p and (data.note ~= self.lastNote or data.startAt ~= self.lastStart)
	if v10 then
		self.lastNote, self.lastStart = data.note, data.startAt
		self.dip = 1
	end
	if orch.inst == "keytar" then p = keytarStep(self, orch, p2, p3) end
	self.dip = math.max(0, self.dip - p2 * 4.3)
	local playAmt = self.playAmt
	local v11 = (if p then 1 else 0) - self.playAmt
	local v12 = if p then 7 else 3
	self.playAmt = playAmt + v11 * follow(v12, p2) -- inferred equivalent call

	if orch.bow then
		bowStep(self, orch, data, p, v10, p2)
	elseif orch.inst == "trumpet" then
		local set = {}
		if p then
			for _, v13 in ipairs(v3[below(v4, data.note)]) do -- inferred equivalent call
				set[v13] = true
			end
		end
		for i = 1, 3 do
			local v13 = "Valve_" .. i
			local v14 = orch.amt[v13] + ((set[i] and 1 or 0) - orch.amt[v13]) * (1 - math.exp(-30 * p2))
			orch.amt[v13] = v14
			orch.parts[v13].w.C0 = CFrame.new(orch.pt({ 0, 0, -0.017 }) * v14) * orch.parts[v13].base
		end
	elseif orch.inst == "trombone" then
		if p then
			orch.slideGoal = v6[below(v5, data.note)] -- inferred equivalent call
		end

		orch.slide += ((orch.slideGoal or 0) - orch.slide) * (1 - math.exp(-20 * p2))
		local v13 = orch.pt({ 0, orch.slide, 0 })
		orch.parts.Slide_Outer.w.C0 = CFrame.new(v13) * orch.parts.Slide_Outer.base
		if self.rAtt then self.rAtt.Position = self.rBase + v13 end
	elseif orch.inst == "flute" then
		local v13 = p and fluteKeys(data.note) or {}
		for k, v14 in pairs(v7) do
			local part = orch.parts[k]
			local v15 = orch.amt[k] + ((v13[k] and 1 or 0) - orch.amt[k]) * (1 - math.exp(-30 * p2))
			orch.amt[k] = v15
			part.w.C0 = part.base * part.pivot * CFrame.Angles(0, 0, math.rad(v14[1]) * v15) * part.pivot:Inverse()
		end
	end

	local v13 = (math.sin(p3 * 1.35) + math.sin(p3 * 2.7 + 0.5) * 0.28) * math.rad(1.5) * self.playAmt
	local v14 = data and data.vib and p and math.sin(p3 * math.pi * 2 * VB_Sax.FEEL.VIB_HZ) * math.rad(0.5) or 0
	local v15 = math.sin((1 - self.dip) * math.pi * 1.5) * self.dip * 0.027925268031909273
	self.strap.C0 = self.base * self.frame * CFrame.Angles(v15 + v13 * 0.6 + v14, v13, 0) * self.frame:Inverse()
end

return Orch