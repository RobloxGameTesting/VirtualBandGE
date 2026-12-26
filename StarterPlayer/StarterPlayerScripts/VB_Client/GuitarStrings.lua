local RunService = game:GetService("RunService")

local GuitarStrings = {}
GuitarStrings.__index = GuitarStrings

GuitarStrings.DOWN = { 6, 5, 4, 3, 2, 1 }
GuitarStrings.UP = { 1, 2, 3, 4, 5, 6 }

local v = {
	StringsMeshName = "Strings",
	AmplitudeFraction = 0.008,
	Direction = Vector3.new(0, 1, 0),
	StringAxis = Vector3.new(0, 0, -1),
	SideMix = 0.8,

	Freq = { 15, 14, 12.5, 11, 9.5, 8, 7 },

	Decay = { 3.2, 2.9, 2.5, 2.1, 1.8, 1.5, 1.3 },
}

local v2 = { A = 0.7071, B = 1, C = 0.7071 }
local v3 = { A = 1, B = 0, C = -1 }
local v4 = { "A", "B", "C" }

function GuitarStrings.new(part, items)
	local object = setmetatable({}, GuitarStrings)

	local options = {}
	for k, v5 in pairs(v) do
		options[k] = v5
	end
	if items then
		for k, item in pairs(items) do
			options[k] = item
		end
	end
	object.Options = options

	local part2 = part:FindFirstChild(options.StringsMeshName, true)
	if part:IsA("MeshPart") and part.Name == options.StringsMeshName then
		part2 = part
	end
	assert(
		part2 and part2:IsA("MeshPart"),
		"GuitarStrings: could not find a MeshPart named '" .. options.StringsMeshName .. "'"
	)
	object.Mesh = part2

	object.Bones = {}
	object.Count = 0
	object.Offset = options.Offset or 0
	object.RowShift = 0
	for i = 1, 6 do
		local bones = {}
		for _, v5 in ipairs(v4) do
			local bone = part:FindFirstChild("S" .. i .. "_" .. v5, true)
			if bone and bone:IsA("Bone") then
				bones[v5] = bone
			else
				bones = nil
				break
			end
		end
		if not bones then
			break
		end
		object.Bones[i] = bones
		object.Count = i
	end
	assert(object.Count >= 1, "GuitarStrings: no bones named S1_A, S1_B, S1_C ... found")

	if object.Count == 3 then
		local v5 = {}
		for i = 1, 3 do
			v5[i] = { set = object.Bones[i], x = part2.CFrame:PointToObjectSpace(object.Bones[i].B.WorldPosition).X }
		end
		table.sort(v5, function(a, b): boolean return a.x < b.x end)
		object.Bones[1] = v5[1].set
		object.Bones[2] = v5[2].set
		object.Bones[3] = v5[3].set
	end

	local size = part2.Size
	if size.Y > size.Z then
		options.StringAxis = Vector3.new(0, 1, 0)
		options.Direction = Vector3.new(0, 0, 1)
	end
	object.Amplitude = options.AmplitudeFraction * math.max(size.X, size.Y, size.Z)

	object.State = {}
	object.Connection = RunService.Heartbeat:Connect(function(dt)
		object:_step(dt)
	end)

	return object
end

function GuitarStrings:Pluck(key: number, value: number?)
	if not self.Bones[key] then
		return
	end
	local clamped = math.clamp(value or 1, 0, 1.5)
	self.State[key] = {
		t = 0,
		amp = clamped,
		sideSign = if math.random() < 0.5 then -1 else 1,
	}
end

function GuitarStrings:Strum(p, value: number?, value2: number?)
	local v5 = p or GuitarStrings.DOWN
	local v6 = value2 or 0.025
	local v7 = value or 1
	for i, v8 in ipairs(v5) do
		task.delay((i - 1) * v6, function()
			if self.Connection then
				self:Pluck(v8, v7 * (0.85 + 0.15 * math.random()))
			end
		end)
	end
end

function GuitarStrings:_reset(key: number)
	for _, v5 in ipairs(v4) do
		local v6 = self.Bones[key][v5]
		if v6.Parent then
			v6.Transform = CFrame.new()
		end
	end
	self.State[key] = nil
end

function GuitarStrings:Mute(key: number)
	if self.Bones[key] then
		self:_reset(key)
	end
end

function GuitarStrings:MuteAll()
	for i = 1, self.Count do
		self:_reset(i)
	end
end

function GuitarStrings:_step(dt: number)
	if next(self.State) == nil then
		return
	end

	local options = self.Options
	local cframe = self.Mesh.CFrame
	local unit = options.Direction.Unit
	local unit2 = unit:Cross(options.StringAxis).Unit
	local vectorToWorldSpace = cframe:VectorToWorldSpace(unit)
	local vectorToWorldSpace2 = cframe:VectorToWorldSpace(unit2)

	for k, state in pairs(self.State) do
		state.t += dt
		local clamped = math.clamp(k + self.Offset, 1, 6)
		local v5 = state.amp * math.exp(-options.Decay[clamped] * state.t)
		if v5 < 0.01 then
			self:_reset(k)
		else
			local v6 = 2 * math.pi * options.Freq[clamped]
			local v7 = v5 * math.sin(v6 * state.t)
			local v8 = v5 * 0.22 * math.exp(-options.Decay[clamped] * state.t) * math.sin(2.01 * v6 * state.t)
			for _, v9 in ipairs(v4) do
				local v10 = self.Amplitude * (v2[v9] * v7 + v3[v9] * v8)
				local v11 = vectorToWorldSpace * v10 + vectorToWorldSpace2 * (v10 * options.SideMix * state.sideSign)
				local v12 = self.Bones[k][v9]

				v12.Transform = CFrame.new(v12.WorldCFrame:VectorToObjectSpace(v11))
			end
		end
	end
end

function GuitarStrings:IsAlive(): boolean
	local b = self.Bones[1] and self.Bones[1].B
	return self.Connection ~= nil and self.Mesh.Parent ~= nil and b ~= nil and b.Parent ~= nil
end

function GuitarStrings:Destroy()
	if self.Connection then
		self.Connection:Disconnect()
		self.Connection = nil
	end
	self:MuteAll()
end

local class = {}
class.__index = class

function GuitarStrings.newRigid(instance)
	local strings = instance:FindFirstChild("Strings")
	if not (strings and strings:IsA("BasePart")) then return nil end
	local weld = strings:FindFirstChildOfClass("Weld") or strings:FindFirstChildOfClass("Motor6D")
	if not (weld and weld.Part0) then return nil end
	local object = setmetatable({}, class)
	local c0 = weld.C0
	object.Part = strings
	object.Weld = weld
	object.Base = c0
	object.Handle = instance:FindFirstChild("Handle")
	local size = strings.Size
	object.Amplitude = 0.003 * (weld:IsA("Motor6D") and 2.4 or 1) * math.max(size.X, size.Y, size.Z)
	object.State = nil
	object.Connection = RunService.Heartbeat:Connect(function(dt) object:_step(dt) end)
	return object
end

function class:Pluck(_: number?, value: number?)
	local clamped = math.clamp(value or 1, 0, 1.5)
	local state = self.State
	if state then clamped = math.max(clamped, state.amp * math.exp(-3.2 * state.t) * 0.8) end
	self.State = { t = 0, amp = clamped, side = if math.random() < 0.5 then -1 else 1 }
end

function class:Mute(_: number?)
	self:MuteAll()
end

function class:MuteAll()
	self.State = nil
	if self.Weld.Parent then self.Weld.C0 = self.Base end
end

function class:_step(dt: number)
	local state = self.State
	if not state then return end
	state.t += dt
	local v5 = state.amp * math.exp(-3.2 * state.t)
	if v5 < 0.02 or not self.Weld.Parent then
		self:MuteAll()
		return
	end
	local v6 = self.Amplitude * v5 * math.sin(26 * math.pi * state.t)

	local v7 = Vector3.new(0, v6 * 0.7 * state.side, v6)
	local weld = self.Weld
	local handle = self.Handle
	if handle and weld.Part0 and weld.Part0 ~= handle then
		v7 = weld.Part0.CFrame:VectorToObjectSpace(handle.CFrame:VectorToWorldSpace(v7))
	end
	weld.C0 = CFrame.new(v7) * self.Base
end

function class:IsAlive(): boolean
	return self.Connection ~= nil and self.Part.Parent ~= nil and self.Weld.Parent ~= nil
end

function class:Destroy()
	if self.Connection then
		self.Connection:Disconnect()
		self.Connection = nil
	end
	self:MuteAll()
end

local class2 = {}
class2.__index = class2

function GuitarStrings.newPerPart(instance, flag: boolean?)
	local list = {}
	for i = 1, 7 do
		local part = instance:FindFirstChild("BStr" .. i)
		local weld = part
			and part:IsA("BasePart")
			and (part:FindFirstChildOfClass("Weld") or part:FindFirstChildOfClass("Motor6D"))
		if not (weld and weld.Part0) then
			break
		end
		list[i] = {
			Part = part, Weld = weld, Base = weld.C0,
			Amp = 0.003 * (weld:IsA("Motor6D") and 1.8 or 1) * math.max(part.Size.X, part.Size.Y, part.Size.Z),
		}
	end
	if #list == 0 then return nil end
	local object = setmetatable({}, class2)
	object.Handle = instance:FindFirstChild("Handle")
	local count = #list
	object.List = list
	object.Count = count
	object.State = {}
	object.Offset = 0
	object.RowShift = 0
	if flag then
		local v5 = math.max(0, 6 - object.Count)
		object.Offset = v5
		object.RowShift = v5
	end
	object.Connection = RunService.Heartbeat:Connect(function(dt) object:_step(dt) end)
	return object
end

function class2:Pluck(key: number, value: number?)
	if not self.List[key] then return end
	self.State[key] = {
		t = 0,
		amp = math.clamp(value or 1, 0, 1.5),
		side = if math.random() < 0.5 then -1 else 1,
	}
end

function class2:_reset(key: number)
	local item = self.List[key]
	if item and item.Weld.Parent then item.Weld.C0 = item.Base end
	self.State[key] = nil
end

function class2:Mute(key: number)
	if self.List[key] then self:_reset(key) end
end

function class2:MuteAll()
	for i = 1, self.Count do
		self:_reset(i)
	end
end

function class2:_step(dt: number)
	if next(self.State) == nil then return end
	for k, state in pairs(self.State) do
		local item = self.List[k]
		state.t += dt
		local clamped = math.clamp(k + self.Offset, 1, 7)
		local v5 = state.amp * math.exp(-v.Decay[clamped] * state.t)
		if v5 < 0.02 or not item.Weld.Parent then
			self:_reset(k)
		else
			local v6 = item.Amp * v5 * math.sin(2 * math.pi * v.Freq[clamped] * state.t)

			local v7 = Vector3.new(0, v6 * 0.5 * state.side, v6)
			local weld = item.Weld
			local handle = self.Handle
			if handle and weld.Part0 and weld.Part0 ~= handle then
				v7 = weld.Part0.CFrame:VectorToObjectSpace(handle.CFrame:VectorToWorldSpace(v7))
			end
			weld.C0 = CFrame.new(v7) * item.Base
		end
	end
end

function class2:IsAlive(): boolean
	local item = self.List[1]
	return self.Connection ~= nil and item ~= nil and item.Part.Parent ~= nil and item.Weld.Parent ~= nil
end

function class2:Destroy()
	if self.Connection then
		self.Connection:Disconnect()
		self.Connection = nil
	end
	self:MuteAll()
end

function GuitarStrings.create(instance, flag: boolean?)
	if instance:FindFirstChild("S1_A", true) then
		local success, result = pcall(GuitarStrings.new, instance)
		if success then
			if flag and result.Count <= 5 then
				local v5 = 6 - math.max(result.Count, 4)
				result.Offset = v5
				result.RowShift = v5
			end
			return result
		end
		warn("[VB] strings can not move: " .. tostring(result))
		return nil
	end
	if instance:FindFirstChild("BStr1") then
		local perPart = GuitarStrings.newPerPart(instance, flag)
		if perPart then return perPart end
	end
	return GuitarStrings.newRigid(instance)
end

return GuitarStrings