local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumShopLooks = require(ReplicatedStorage:WaitForChild("VB_DrumShopLooks"))
local VBDrumKitBuilder = {}

local function lib() -- 14 equivalent calls inferred from this helper
	return ReplicatedStorage:FindFirstChild("VB_DrumParts")
end

local rad = math.rad
local max = math.max
local min = math.min
local abs = math.abs
function VBDrumKitBuilder.cframe(p)
	return CFrame.new(p.p[1], p.p[2], p.p[3]) * CFrame.fromOrientation(rad(p.r[1]), rad(p.r[2]), rad(p.r[3]))
end

local v = {
	kick = { 1.6, 2.2 }, snare = { 1.13, 0.9 }, tom = { 1, 1.2 }, floortom = { 1.35, 2.2 }, hihat = { 1.05, 0.12 }, crash = {
		1.3,
		0.08,
	}, ride = { 1.45, 0.08 },
	splash = { 0.75, 0.06 }, china = { 1.3, 0.08 }, fx = { 1.2, 0.08 }, percussion = { 0.3, 0.4 }, throne = { 1.1, 2.4 }, pedal = {
		0.4,
		0.3,
	}, stand = { 0.1, 2 },
}
local function still(part) -- 4 equivalent calls inferred from this helper
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
end
local function rough(key)
	local stand = v[key] or v.stand
	local model = Instance.new("Model")
	local part = Instance.new("Part")
	local cylinder = Enum.PartType.Cylinder
	local name = if VB_DrumKits.CYMBALS[key] then "Plate" else "Shell"
	part.Shape = cylinder
	part.Name = name
	part.Size = Vector3.new(stand[2], stand[1] * 2, stand[1] * 2)
	part.CFrame = CFrame.Angles(0, 0, math.rad(90))
	if key == "kick" then part.CFrame = CFrame.Angles(0, math.rad(90), 0) end
	if key == "throne" or key == "pedal" then part.CFrame += Vector3.new(0, stand[2] / 2, 0) end
	part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(150, 150, 155)
	still(part) -- inferred equivalent call

	part.Parent = model
	model:SetAttribute("Radius", stand[1])
	model:SetAttribute("Depth", stand[2])
	model:SetAttribute("Rough", true)
	model.WorldPivot = CFrame.new()
	return model
end
local function piece(childName, p)
	local model = lib() and lib():FindFirstChild(childName) -- inferred equivalent call
	if not (model and model:IsA("Model")) then return p and rough(p) or nil end
	local clone = model:Clone()
	for _, part in ipairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then
			still(part) -- inferred equivalent call
		end
	end
	clone:PivotTo(CFrame.new())
	return clone
end
VBDrumKitBuilder.piece = piece

function VBDrumKitBuilder.size(data)
	local v2 = VB_DrumKits.MODEL[data.m]
	local child = lib() and lib():FindFirstChild(data.m) -- inferred equivalent call
	local v3 = v2 and v[v2.cat] or v.stand
	return
		(child and child:GetAttribute("Radius") or v3[1]) * data.s,
		(child and child:GetAttribute("Depth") or v3[2]) * data.s * (v2 and VB_DrumKits.DRUMS[v2.cat] and data.d or 1)
end

local color = Color3.fromRGB(196, 200, 208)
local v2 = {
	Hoops = true,
	Legs = true,
	Base = true,
	Tube = true,
	Top = true,
	Frame = true,
	Board = true,
	BoardL = true,
	Wires = true,
	Grip = true,
}
local function rgb(p) -- 18 equivalent calls inferred from this helper
	return p and Color3.fromHex(p) or nil
end
local function keep(instance) -- 3 equivalent calls inferred from this helper
	if instance:GetAttribute("C0") == nil then
		instance:SetAttribute("C0", instance.Color)
		instance:SetAttribute("M0", instance.Material.Name)
		instance:SetAttribute("R0", instance.Reflectance)
	end
end
local function material(instance, p, p2) -- 3 equivalent calls inferred from this helper
	local material2 = p or Enum.Material[instance:GetAttribute("M0")]
	local reflectance = p2 or p and 0 or instance:GetAttribute("R0")
	instance.Material = material2
	instance.Reflectance = reflectance
end

local function skin(parent, childName, skin2)
	if parent:GetAttribute("Skin") == skin2 then return end
	parent:SetAttribute("Skin", skin2)
	local surfaceAppearance = parent:FindFirstChildOfClass("SurfaceAppearance")
	if surfaceAppearance then surfaceAppearance:Destroy() end
	local child = lib() and lib():FindFirstChild(childName) -- inferred equivalent call
	local child2 = child and child:FindFirstChild(skin2)
	if child2 then
		local clone = child2:Clone()
		clone.Parent = parent
	end
end

local color2 = Color3.new()
local color3 = Color3.new(1, 1, 1)
local function finish(part, f, color4, p)
	local plain = VB_DrumShopLooks.FINISH[f] or VB_DrumShopLooks.FINISH.plain
	color4 = rgb(plain.col) or color4 -- inferred equivalent call
	local at = part:GetAttribute("At")
	if at then
		if p then color4 = color4:Lerp(p, part:GetAttribute("Mix")) end
		local v3 = plain.ramp and plain.ramp[math.ceil(at * #plain.ramp)] or 0.5
		color4 = v3 < 0.5 and color4:Lerp(color2, (0.5 - v3) * 1.7) or color4:Lerp(color3, (v3 - 0.5) * 1.5)
	end
	if plain.mat == Enum.Material.Neon then color4 = color4:Lerp(color2, 0.4) end
	part.Color = color4
	material(part, plain.mat, plain.refl) -- inferred equivalent call
	part.Transparency = plain.clear or 0
	skin(part, "Finishes", plain.tex or "plain")
end
local function paint(parent, data, cat)
	local child = lib() and lib():FindFirstChild(data.m) -- inferred equivalent call
	local drum = VB_DrumKits.DRUMS[cat]
	local function default(attributeName) -- 3 equivalent calls inferred from this helper
		return child and child:GetAttribute(attributeName) or "plain"
	end
	for _, part in ipairs(parent:GetDescendants()) do
		if part:IsA("BasePart") then
			keep(part) -- inferred equivalent call

			local name = part.Name
			local c0 = part:GetAttribute("C0")
			if name == "Plate" or name == "PlateLow" then
				local v3 = rgb(data.sc) -- inferred equivalent call
				if part:GetAttribute("T0") == nil then part:SetAttribute("T0", part.TextureID) end

				if part:GetAttribute("T0") ~= "" then
					part.TextureID = v3 and "" or part:GetAttribute("T0")
					local metal = v3 and Enum.Material.Metal
					material(part, metal, v3 and 0.12) -- inferred equivalent call
				end
				part.Color = v3 or c0
			elseif drum and name == "Shell" then
				finish(part, data.f or default("DefaultFinish"), rgb(data.sc) or c0) -- inferred equivalent call

				if part.Parent:GetAttribute("Cut") then
					skin(part, "Finishes", "plain")
					if part.Transparency > 0 then part.Transparency = 1 end
				end
			elseif name == "ShellBand" then
				finish(
					part,
					data.f or default("DefaultFinish"), -- inferred equivalent call
					rgb(data.sc) or c0, -- inferred equivalent call
					data.tm and (rgb(data.s2) or rgb("151518")) -- inferred equivalent call
				)
			elseif name == "Art" then
				local ink = part:GetAttribute("Ink")
				local v3 = VB_DrumShopLooks.HEAD[data.h]
				local color4 = ink == 0 and (rgb(data.hc) or part:GetAttribute("Base")) -- inferred equivalent call
				if not color4 then
					local a1 = ink == 1 and (data.a1 or v3.a1) or data.a2 or v3.a2
					color4 = rgb(a1) -- inferred equivalent call
				end
				part.Color = color4
			elseif drum and (name == "Head" or name == "ResoHead") then
				local h = (cat == "kick") == (name == "ResoHead") and data.h or nil
				local v3 = VB_DrumShopLooks.HEAD[h or ""]
				part.Color = rgb(data.hc) or c0 -- inferred equivalent call
				skin(part, "Heads", if v3 then v3.tex or "none" else h or default("Default" .. name)) -- inferred equivalent call
			elseif name == "Hoops" or name == "Inlay" then
				local v3 = data.nt == 1
				if name == "Hoops" then
					part.Color = rgb(data.rc) or (v3 or cat == "kick") and rgb(data.sc) or rgb(data.hw) or c0 -- inferred equivalent call
					if cat == "kick" and data.sc and not (data.rc or v3) then
						part.Color = rgb(data.hw) or rgb(data.sc):Lerp(Color3.new(), 0.35) -- inferred equivalent call
					end
				end
				local neon = v3 and name == "Hoops" and Enum.Material.Neon
				material(part, neon) -- inferred equivalent call
			elseif name == "Hardware" then
				local lc = data.lc or data.hw
				part.Color = rgb(lc) or c0 -- inferred equivalent call
			elseif name == "Cushion" then
				part.Color = rgb(data.sc) or c0 -- inferred equivalent call
			elseif cat == "percussion" and name ~= "Tube" and name ~= "Base" and name ~= "Top" and data.sc then
				part.Color = rgb(data.sc) -- inferred equivalent call
			elseif v2[name] then
				part.Color = rgb(data.hw) or c0 -- inferred equivalent call
			end
		end
	end
end

local function tube(parent, name, p, p2)
	local magnitude = (p2 - p).Magnitude
	local parent2 = parent:FindFirstChild(name)
	if magnitude < 0.05 then
		if parent2 then parent2:Destroy() end
		return
	end
	if not parent2 then
		parent2 = piece("stand_tube") or Instance.new("Model")
		parent2.Name = name
		if not parent2:FindFirstChildWhichIsA("BasePart") then
			local tube2 = Instance.new("Part")
			local metal = Enum.Material.Metal
			tube2.Name = "Tube"
			tube2.Size = Vector3.new(0.14, 1, 0.14)
			tube2.Color = color
			tube2.Material = metal
			still(tube2) -- inferred equivalent call
			tube2.Parent = parent2
		end
		parent2.Parent = parent
	end
	local vector = (p2 - p) / magnitude
	local v3 = if abs(vector.Y) > 0.95 then Vector3.new(0, 0, 1) else Vector3.new(0, 1, 0)
	local cframe = CFrame.fromMatrix((p + p2) / 2, vector:Cross(v3).Unit, vector)
	for _, part in ipairs(parent2:GetChildren()) do
		if part:IsA("BasePart") then
			part.Size = Vector3.new(part.Size.X, magnitude, part.Size.Z)
			part.CFrame = cframe
		end
	end
end
local function put(parent, name, cframe, p) -- 4 equivalent calls inferred from this helper
	local v3 = parent:FindFirstChild(name)
	if not v3 then
		v3 = piece(name)
		if not v3 then return nil end
		v3.Name = name
		v3.Parent = parent
	end
	if p and abs(v3:GetScale() - p) > 0.001 then v3:ScaleTo(p) end
	v3:PivotTo(cframe)
	return v3
end
local function kickUnder(node, vector3)
	for _, v3 in ipairs(node and node.c or {}) do
		local v4 = VB_DrumKits.MODEL[v3.m]
		if v4 and v4.cat == "kick" then
			local size, v5 = VBDrumKitBuilder.size(v3)
			local pointToObjectSpace = VBDrumKitBuilder.cframe(v3):PointToObjectSpace(Vector3.new(vector3.X, v3.p[2], vector3.Z))
			if abs(pointToObjectSpace.X) < size * 0.75 and abs(pointToObjectSpace.Z) < v5 / 2 then
				return v3.p[2] + math.sqrt(max(0, size * size - pointToObjectSpace.X * pointToObjectSpace.X))
			end
		end
	end
	return nil
end

local function pole(instance, x, z, y, value, p) -- 2 equivalent calls inferred from this helper
	local v3 = p and kickUnder(p, Vector3.new(x, 0, z))
	if v3 and v3 < y then
		local stand_base = instance:FindFirstChild("stand_base")
		if stand_base then stand_base:Destroy() end
		tube(instance, "TubeA", Vector3.new(x, v3 - 0.1, z), Vector3.new(x, y, z))
		return
	end
	put(instance, "stand_base", CFrame.new(x, 0, z) * CFrame.Angles(0, value or 0, 0)) -- inferred equivalent call
	if y > 1.2 then
		tube(instance, "TubeA", Vector3.new(x, 0.84, z), Vector3.new(x, y, z))
	else
		tube(instance, "TubeA", Vector3.new(0, 0, 0), Vector3.new(0, 0, 0))
	end
end
local function hardware(stand, data, hold, node) -- 1 equivalent call inferred from this helper
	local cframe = VBDrumKitBuilder.cframe(data)
	local x = data.p[1]
	local v3 = data.p[2]
	local z = data.p[3]
	local v4 = rad(data.r[2])
	local size = VBDrumKitBuilder.size(data)
	if hold == "hihat" then
		put(stand, "hat_base", CFrame.new(x, 0, z) * CFrame.Angles(0, v4, 0)) -- inferred equivalent call
		tube(stand, "TubeA", Vector3.new(x, 1.08, z), Vector3.new(x, v3 - 0.3, z))
		put(stand, "stand_top", cframe) -- inferred equivalent call
	elseif hold == "snare" then
		local child = lib() and lib():FindFirstChild(data.m) -- inferred equivalent call
		local v5 = cframe * CFrame.new(0, -(child and child:GetAttribute("Bottom") or 0.5) * data.s * data.d, 0)
		put(stand, "snare_basket", v5, data.s)
		local v6 = v5 * CFrame.new(0, -0.9 * data.s, 0)
		pole(stand, v6.X, v6.Z, v6.Y, v4) -- inferred equivalent call
	elseif hold == "tom" then
		local v5
		for _, v6 in ipairs(node and node.c or {}) do
			local v7 = VB_DrumKits.MODEL[v6.m]
			if
				v7
				and v7.cat == "kick"
				and abs(v6.p[1] - x) < 2.4
				and abs(v6.p[3] - z) < 1.8
				and v6.p[2] < v3
				and (not v5 or abs(v6.p[1] - x) < abs(v5.p[1] - x))
			then
				v5 = v6
			end
		end
		local v6 = cframe.Rotation * Vector3.new(0, 0, -1)
		local v7 = Vector3.new(x, v3 - 0.36, z) + Vector3.new(v6.X, 0, v6.Z).Unit * (size + 0.45)
		local v8
		if v5 then
			local v9 = x - v5.p[1]
			local vector3 = abs(v9) < 0.5 and Vector3.new(x, v7.Y, z - size - 0.25)
				or Vector3.new(v5.p[1] + (v9 > 0 and 0.17 or -0.17), v7.Y, z - 0.8)
			if (Vector3.new(x, v7.Y, z) - vector3).Magnitude > size + 0.05 then
				v8 = kickUnder(node, vector3)
			end
			if v8 then v7 = vector3 end
		end
		put(stand, "tom_mount", CFrame.lookAt(v7, v7 - (Vector3.new(x, v7.Y, z) - v7)))
		if v8 then
			local stand_base = stand:FindFirstChild("stand_base")
			if stand_base then stand_base:Destroy() end
			tube(stand, "TubeA", Vector3.new(v7.X, v8 - 0.1, v7.Z), v7 + Vector3.new(0, 0.15, 0))
		else
			pole(stand, v7.X, v7.Z, v7.Y + 0.15, v4) -- inferred equivalent call
		end
	elseif hold == "percussion" then
		pole(stand, x, z, v3 + 0.1, v4, node)
	else
		pole(stand, x, z, v3 - 0.3, v4, node)
		put(stand, "stand_top", cframe) -- inferred equivalent call
	end
end
local v3 = {
	hihat = true,
	snare = true,
	tom = true,
	crash = true,
	ride = true,
	splash = true,
	china = true,
	fx = true,
	percussion = true,
}

local function rest(instance, instance2)
	if not instance:GetAttribute("S0") then
		instance:SetAttribute("S0", instance.Size)
		instance:SetAttribute("P0", instance2:GetPivot():ToObjectSpace(instance.CFrame))
	end
	return instance:GetAttribute("S0"), instance:GetAttribute("P0")
end
local function drop(parent, name)
	for _, child in ipairs(parent:GetChildren()) do
		if child.Name == name then child:Destroy() end
	end
end
local function slices(child, data, cat)
	local shell = child:FindFirstChild("Shell")
	local child2 = lib() and lib():FindFirstChild(data.m) -- inferred equivalent call
	local v4 = shell and VB_DrumShopLooks.MODE[data.tm or ""]
	local v5 = shell and VB_DrumShopLooks.FINISH[data.f or child2 and child2:GetAttribute("DefaultFinish") or ""]
	local n = if v4 and v5 and v5.ramp then 9 else v4 and v4.n or v5 and v5.ramp and #v5.ramp
	local v6 = n and (v4 and v4.id or "") .. n or nil
	if child:GetAttribute("Cut") == v6 then return end
	child:SetAttribute("Cut", v6)
	drop(child, "ShellBand")
	if not n then return end
	keep(shell) -- inferred equivalent call
	local v7 = if cat == "kick" then Vector3.new(0, 0, 1) else Vector3.new(0, 1, 0)
	local vector, v8 = rest(shell, child)
	local dot = vector:Dot(v7)
	local v9 = (Vector3.new(1, 1, 1) - v7) * 1.006 + v7 / n
	for i = 1, n do
		local v10 = (i - 0.5) / n
		local shellBand = shell:Clone()
		shellBand.Name = "ShellBand"
		shellBand:SetAttribute("S0", vector * v9)
		shellBand:SetAttribute("P0", v8 + v7 * dot * (v10 - 0.5))
		shellBand:SetAttribute("At", v10)
		shellBand:SetAttribute("Mix", v4 and v4.at(v10) or 0)
		shellBand.Parent = child
	end
end

local function art(child, data, cat)
	local child2 = child:FindFirstChild(cat == "kick" and "ResoHead" or "Head")
	local v4 = child2 and VB_DrumShopLooks.HEAD[data.h or ""]
	if v4 and (not v4.draw or cat ~= "kick" and ReplicatedStorage:GetAttribute("VB_KitFxOff")) then
		v4 = nil
	end
	if child:GetAttribute("Art") == (v4 and v4.id) then return end
	child:SetAttribute("Art", v4 and v4.id)
	drop(child, "Art")
	if not v4 then return end
	keep(child2) -- inferred equivalent call

	local v5, v6 = rest(child2, child)

	local v7 = Vector3.new(1, 0, 0)
	local v8 = -Vector3.new(0, 0, 1)
	local v9 = Vector3.new(0, 1, 0)
	if cat == "kick" then
		v7 = -Vector3.new(1, 0, 0)
		v8 = Vector3.new(0, 1, 0)
		v9 = -Vector3.new(0, 0, 1)
	end
	local v10 = v5.X / 2 * 0.94
	local v11 = v6.Position + v9 * (math.min(v5.X, v5.Y, v5.Z) / 2)
	local count = 0
	local v12
	local function at(p, p2) -- 6 equivalent calls inferred from this helper
		return v11 + (v7 * p + v8 * p2) * v10 + v9 * (count * 0.012)
	end
	local function shape(className, s0, p0)
		local art2 = Instance.new(className)
		local smoothPlastic = Enum.Material.SmoothPlastic
		art2.Name = "Art"
		art2.Material = smoothPlastic
		art2.CastShadow = false
		still(art2) -- inferred equivalent call

		art2:SetAttribute("S0", s0)
		art2:SetAttribute("P0", p0)
		art2:SetAttribute("Straight", false)
		art2:SetAttribute("Ink", v12)
		art2:SetAttribute("Base", child2:GetAttribute("C0"))
		art2.Parent = child
		return art2
	end
	local function corner(p, p2, p3)
		local v13 = p2 - p
		local v14 = p - p3
		if v13.Magnitude < 0.004 or v14.Magnitude < 0.004 then return end
		shape(
			"WedgePart",
			Vector3.new(0.02, v13.Magnitude, v14.Magnitude),
			CFrame.fromMatrix((p2 + p3) / 2, v13.Unit:Cross(v14.Unit), v13.Unit, v14.Unit)
		)
	end
	for _, v13 in ipairs(v4.draw) do
		if v13[#v13] ~= v12 then
			v12 = v13[#v13]
			count += 1
		end
		if v13[1] == "o" then
			local shape_2 = shape(
				"Part",
				Vector3.new(0.02, v13[4] * 2 * v10, v13[4] * 2 * v10),
				CFrame.fromMatrix(at(v13[2], v13[3]), v9, v8) -- inferred equivalent call
			)
			shape_2.Shape = Enum.PartType.Cylinder
		elseif v13[1] == "b" then
			local v14 = at(v13[2], v13[3]) -- inferred equivalent call
			local v15 = at(v13[4], v13[5]) -- inferred equivalent call
			shape(
				"Part",
				Vector3.new(v13[6] * v10, (v15 - v14).Magnitude, 0.02),
				CFrame.fromMatrix((v14 + v15) / 2, (v15 - v14).Unit:Cross(v9), (v15 - v14).Unit)
			)
		else
			local v14 = { at(v13[2], v13[3]), at(v13[4], v13[5]), at(v13[6], v13[7]) } -- inferred equivalent call
			local v15 = 1
			if (v14[3] - v14[1]).Magnitude > (v14[v15 % 3 + 1] - v14[(v15 + 1) % 3 + 1]).Magnitude then
				v15 = 2
			end
			if (v14[1] - v14[2]).Magnitude > (v14[v15 % 3 + 1] - v14[(v15 + 1) % 3 + 1]).Magnitude then
				v15 = 3
			end
			local v16 = v14[v15]
			local v17 = v14[v15 % 3 + 1]
			local v18 = v14[(v15 + 1) % 3 + 1]
			local unit = (v18 - v17).Unit
			local v19 = v17 + unit * (v16 - v17):Dot(unit)
			corner(v19, v16, v17)
			corner(v19, v16, v18)
		end
	end
end

local v4 = { hihat = "Hi Hat", crash = "Plate", ride = "Plate", splash = "Plate", china = "Plate", fx = "Plate" }
local function sizeBody(child, data, cat)
	local v5 = if cat == "kick" then Vector3.new(0, 0, 1) else Vector3.new(0, 1, 0)
	local d = VB_DrumKits.DRUMS[cat] and data.d or 1
	local v6 = Vector3.new(1, 1, 1) + v5 * (d - 1)
	local cframe = VBDrumKitBuilder.cframe(data)
	for _, part in ipairs(child:GetDescendants()) do
		if part:IsA("BasePart") then
			local v7, v8 = rest(part, child)
			local v9 = if part.Name == "Legs" then Vector3.new(1, 1, 1) else v6
			local v10 = v8.Rotation:Inverse() * v9
			v10 = Vector3.new(abs(v10.X), abs(v10.Y), abs(v10.Z))
			part.Size = (part:GetAttribute("Straight") == false and v7 or v7 * v10) * data.s
			local v11 = v8.Position * v9 * data.s
			if part.Name == "Legs" then
				local v12 = v11.Y + v7.Y * data.s / 2
				local v13 = max(0.3, data.p[2] + v12)
				part.Size = Vector3.new(part.Size.X, v13, part.Size.Z)
				v11 = Vector3.new(v11.X, v12 - v13 / 2, v11.Z)
			end
			part.CFrame = cframe * CFrame.new(v11) * v8.Rotation
		end
	end
	child.WorldPivot = cframe
end

local function strikePoint(child, data, cat)
	if cat == "kick" or not VB_DrumKits.ARTS[cat] or #VB_DrumKits.ARTS[cat] == 0 then return end
	local plate = child:FindFirstChild("Plate", true)
		or child:FindFirstChild("Head", true)
		or child:FindFirstChildWhichIsA("BasePart", true)
	if not plate then return end
	local VB_Strike = plate:FindFirstChild("VB_Strike") or Instance.new("Attachment")
	VB_Strike.Name = "VB_Strike"
	local size, v5 = VBDrumKitBuilder.size(data)
	local cymbal = VB_DrumKits.CYMBALS[cat]
	VB_Strike.WorldPosition = Vector3.new(0, 0, 0)
	VB_Strike.Parent = plate
	local child2 = lib() and lib():FindFirstChild(data.m) -- inferred equivalent call
	local headOffset = child2 and child2:GetAttribute("HeadOffset")
	local hitY = child2 and child2:GetAttribute("HitY")
	local y

	if cymbal then
		y = 0.05
	else
		y = cat == "percussion" and (hitY or 0.3) * data.s
			or headOffset and headOffset * data.s * data.d
			or v5 / 2 + 0.03
	end
	VB_Strike.WorldCFrame = VBDrumKitBuilder.cframe(data)
		* CFrame.new(0, y, cat == "percussion" and 0 or size * (cymbal and 0.72 or 0.25))
end

function VBDrumKitBuilder.component(p, p2)
	local v5 = VB_DrumKits.MODEL[p.m]
	if not v5 then return nil end
	local model = Instance.new("Model")
	model.Name = "u" .. p.u
	model:SetAttribute("U", p.u)
	model:SetAttribute("M", p.m)

	local v6 = if p.m == "stand_cymbal" then Instance.new("Model") else piece(p.m, v5.cat)
	v6.Name = v4[v5.cat] or "Body"
	v6.Parent = model
	return VBDrumKitBuilder.refresh(model, p, p2)
end

function VBDrumKitBuilder.refresh(parent, data, p)
	local v5 = VB_DrumKits.MODEL[data.m]
	if parent:GetAttribute("M") ~= data.m then
		local component = VBDrumKitBuilder.component(data, p)
		local parent2 = parent.Parent
		if component then component.Parent = parent2 end
		parent:Destroy()
		return component
	else
		local child = parent:FindFirstChild(v4[v5.cat] or "Body")
		if VB_DrumKits.DRUMS[v5.cat] then
			slices(child, data, v5.cat)
			art(child, data, v5.cat)
		end
		sizeBody(child, data, v5.cat)
		strikePoint(child, data, v5.cat)
		local stand = parent:FindFirstChild("Stand")
		local v6 = data.st == 1 and v3[v5.hold or v5.cat] or data.m == "stand_cymbal"
		if v6 then
			if not stand then
				stand = Instance.new("Model")
				stand.Name = "Stand"
				stand.Parent = parent
			end
			if data.m == "stand_cymbal" then
				hardware(stand, data, nil, p) -- inferred equivalent call
			else
				hardware(stand, data, v5.hold or v5.cat, p)
			end
		elseif stand then
			stand:Destroy()
		end
		paint(parent, data, v5.cat)
		return parent
	end
end
function VBDrumKitBuilder.build(node)
	local VB_Kit = Instance.new("Model")
	VB_Kit.Name = "VB_Kit"
	for _, child in ipairs(node.c) do
		local component = VBDrumKitBuilder.component(child, node)
		if component then component.Parent = VB_Kit end
	end
	VB_Kit.WorldPivot = CFrame.new()
	return VB_Kit
end

return VBDrumKitBuilder