local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumKitBuilder = require(ReplicatedStorage:WaitForChild("VB_DrumKitBuilder"))

local Thumbs = {}
local entries = {}
local heartbeatConnection

function Thumbs:light()
	self.Ambient = Color3.fromRGB(150, 145, 155)
	self.LightColor = Color3.fromRGB(255, 240, 220)
	self.LightDirection = Vector3.new(0.5, -0.9, 0.7)
end

local function onScreen(vp): boolean
	if not vp:IsDescendantOf(game) then return false end
	local absolutePosition = vp.AbsolutePosition
	local v = vp.AbsolutePosition + vp.AbsoluteSize
	local parent = vp.Parent
	while parent and not parent:IsA("LayerCollector") do
		if parent:IsA("GuiObject") then
			if not parent.Visible then return false end
			if parent:IsA("ScrollingFrame") then
				local absolutePosition2 = parent.AbsolutePosition
				local v2 = parent.AbsolutePosition + parent.AbsoluteSize
				if
					v.Y < absolutePosition2.Y
					or absolutePosition.Y > v2.Y
					or v.X < absolutePosition2.X
					or absolutePosition.X > v2.X
				then
					return false
				end
			end
		end
		parent = parent.Parent
	end
	return parent ~= nil
end

local function frame(parent, instance, p, value)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local cframe, size = instance:GetBoundingBox()
	local v = math.max(0.5, parent.AbsoluteSize.X / math.max(1, parent.AbsoluteSize.Y))
	local v2 = math.max(size.Y / 2 + size.Z * 0.15, math.max(size.X, size.Z) / 2 / v)
	local v3 = v2 / 0.2679491924311227 * (value or 1.15) + size.Z * 0.3
	local cframe2 = CFrame.lookAt(cframe.Position + p.Unit * v3, cframe.Position)
	local cframe3 = CFrame.new(cframe.Position)
	camera.CFrame = cframe2
	camera.Focus = cframe3
	camera.Parent = parent
	parent.CurrentCamera = camera
end

local function pump()
	local v = 0
	for i = 1, #entries do
		local v2 = entries[i]
		if not v2.vp.Parent then
			v2.gone = true
		elseif onScreen(v2.vp) then
			v2.gone = true
			local success, result = pcall(v2.build, v2.vp)
			if not success then warn("[VB Drum Kits] thumbnail: " .. tostring(result)) end
			v = 1
		end
		if v > 0 then
			break
		end
	end
	for i = #entries, 1, -1 do
		if entries[i].gone then table.remove(entries, i) end
	end
	if #entries == 0 and heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end
local function push(parent, fn)
	Thumbs.light(parent)
	entries[#entries + 1] = { vp = parent, build = fn }
	if not heartbeatConnection then heartbeatConnection = RunService.Heartbeat:Connect(pump) end
end

function Thumbs.model(parent, key)
	push(parent, function()
		local part = VB_DrumKits.newPart({ c = {} }, key, 0, 0)
		local st = if key == "stand_cymbal" then 1 else 0
		part.p = { 0, 0, 0 }
		part.r = { 0, 0, 0 }
		part.st = st
		if key == "stand_cymbal" then part.p[2] = 5.5 end
		if key == "tom_floor" then part.p[2] = 2.5 end
		local component = VB_DrumKitBuilder.component(part, {
			c = { part },
			mix = { vol = 100 },
		})
		if not component then return end
		component.Parent = parent
		frame(
			parent,
			component,
			if VB_DrumKits.MODEL[key].cat == "kick" then Vector3.new(0.6, 0.25, -1) else Vector3.new(
				0.35,
				VB_DrumKits.CYMBALS[VB_DrumKits.MODEL[key].cat] and 0.8 or 0.45,
				1
			)
		)
	end)
end
function Thumbs.kit(parent, p)
	push(parent, function()
		local v = VB_DrumKitBuilder.build(p)
		v.Parent = parent
		frame(parent, v, Vector3.new(0.45, 0.42, -1), 0.86)
	end)
end
function Thumbs.look(parent, p, items, p2)
	push(parent, function()
		local part = VB_DrumKits.newPart({ c = {} }, p, 0, 0)
		part.p = { 0, 0, 0 }
		part.r = { 0, 0, 0 }
		part.st = 0
		for k, item in pairs(items) do
			part[k] = item
		end
		local component = VB_DrumKitBuilder.component(part, {
			c = { part },
			mix = { vol = 100 },
		})
		component.Parent = parent
		frame(parent, component, p2 or Vector3.new(0.35, 0.45, 1), 1)
	end)
end
function Thumbs.resume()
	if #entries > 0 and not heartbeatConnection then
		heartbeatConnection = RunService.Heartbeat:Connect(pump)
	end
end
function Thumbs.clear()
	for i = #entries, 1, -1 do
		if not entries[i].vp.Parent then table.remove(entries, i) end
	end
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

return Thumbs