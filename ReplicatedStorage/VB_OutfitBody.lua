local VBOutfitBody = {}

VBOutfitBody.PARTS = {
	{ id = "head", label = "Head", prop = "HeadColor" },
	{ id = "torso", label = "Torso", prop = "TorsoColor" },
	{ id = "leftArm", label = "Left Arm", prop = "LeftArmColor" },
	{ id = "rightArm", label = "Right Arm", prop = "RightArmColor" },
	{ id = "leftLeg", label = "Left Leg", prop = "LeftLegColor" },
	{ id = "rightLeg", label = "Right Leg", prop = "RightLegColor" },
}

VBOutfitBody.SCALES = {
	{ id = "height", label = "Height", prop = "HeightScale", min = 0.9, max = 1.05, default = 1 },
	{ id = "width", label = "Width", prop = "WidthScale", min = 0.7, max = 1, default = 1 },
	{ id = "depth", label = "Depth", prop = "DepthScale", min = 0.7, max = 1, default = 1 },
	{ id = "head", label = "Head size", prop = "HeadScale", min = 0.95, max = 1, default = 1 },
	{ id = "bodyType", label = "Body type", prop = "BodyTypeScale", min = 0, max = 1, default = 0 },
	{ id = "proportion", label = "Proportions", prop = "ProportionScale", min = 0, max = 1, default = 0 },
}

VBOutfitBody.SWATCHES = {
	"#FFE5CC", "#F5CDA6", "#E6B98A", "#D19A6C", "#B07A52", "#8A5A3C", "#5E3B28", "#3B2417",
	"#F7F7F7", "#9A9A9A", "#2B2B2B", "#E04848", "#F28C28", "#F2D335", "#4CB35E", "#3BA7E0",
	"#4F6BE0", "#8B5CF6", "#E056C0", "#52D6C8",
}

local partsById = {}
local scalesById = {}
for _, part in ipairs(VBOutfitBody.PARTS) do
	partsById[part.id] = part
end
for _, scale in ipairs(VBOutfitBody.SCALES) do
	scalesById[scale.id] = scale
end
VBOutfitBody.partById = partsById
VBOutfitBody.scaleById = scalesById

local function round2(p): number -- 1 equivalent call inferred from this helper
	return math.floor(p * 100 + 0.5) / 100
end

function VBOutfitBody.toHex(data): string
	return ("#%02X%02X%02X"):format(
		math.floor(data.R * 255 + 0.5),
		math.floor(data.G * 255 + 0.5),
		math.floor(data.B * 255 + 0.5)
	)
end

function VBOutfitBody.fromHex(hex): nil | Color3
	if type(hex) ~= "string" then return nil end
	local v = hex:gsub("%s", ""):gsub("^#", "")
	if #v == 3 then v = v:sub(1, 1):rep(2) .. v:sub(2, 2):rep(2) .. v:sub(3, 3):rep(2) end
	if not v:match("^%x%x%x%x%x%x$") then return nil end
	return Color3.fromRGB(tonumber(v:sub(1, 2), 16), tonumber(v:sub(3, 4), 16), tonumber(v:sub(5, 6), 16))
end

function VBOutfitBody.rgbOf(data)
	return { math.floor(data.R * 255 + 0.5), math.floor(data.G * 255 + 0.5), math.floor(data.B * 255 + 0.5) }
end
function VBOutfitBody.colorOf(list): Color3
	return Color3.fromRGB(list[1], list[2], list[3])
end

local function cleanColor(list)
	if type(list) ~= "table" then return nil end
	local v = tonumber(list[1])
	local v2 = tonumber(list[2])
	local v3 = tonumber(list[3])
	if not v or not v2 or not v3 or v ~= v or v2 ~= v2 or v3 ~= v3 then return nil end
	return {
		math.clamp(math.floor(v + 0.5), 0, 255),
		math.clamp(math.floor(v2 + 0.5), 0, 255),
		math.clamp(math.floor(v3 + 0.5), 0, 255),
	}
end

function VBOutfitBody.clean(value)
	if type(value) ~= "table" then return nil end
	local v = { colors = {}, scales = {} }
	local v2 = false
	if type(value.colors) == "table" then
		for _, part in ipairs(VBOutfitBody.PARTS) do
			local v3 = cleanColor(value.colors[part.id])
			if v3 then
				v.colors[part.id] = v3
				v2 = true
			end
		end
	end
	if type(value.scales) == "table" then
		for _, scale in ipairs(VBOutfitBody.SCALES) do
			local v3 = tonumber(value.scales[scale.id])

			if not (v3 and v3 == v3) then
				continue
			end

			v.scales[scale.id] = round2(math.clamp(v3, scale.min, scale.max)) -- inferred equivalent call
			v2 = true
		end
	end
	return v2 and v or nil
end

function VBOutfitBody.isEmpty(p): boolean
	return VBOutfitBody.clean(p) == nil
end

function VBOutfitBody.equal(expected, p): boolean
	expected = VBOutfitBody.clean(expected)
	p = VBOutfitBody.clean(p)
	if expected == nil or p == nil then return expected == nil and p == nil end
	for _, part in ipairs(VBOutfitBody.PARTS) do
		local color = expected.colors[part.id]
		local color2 = p.colors[part.id]
		if (color == nil) ~= (color2 == nil) then return false end
		if color and (color[1] ~= color2[1] or color[2] ~= color2[2] or color[3] ~= color2[3]) then
			return false
		end
	end
	for _, scale in ipairs(VBOutfitBody.SCALES) do
		if expected.scales[scale.id] ~= p.scales[scale.id] then return false end
	end
	return true
end

function VBOutfitBody.applyCopy(humanoidDescription, p)
	local v = VBOutfitBody.clean(p)
	if not v or typeof(humanoidDescription) ~= "Instance" or not humanoidDescription:IsA("HumanoidDescription") then
		return humanoidDescription
	end
	local clone = humanoidDescription:Clone()
	for _, part in ipairs(VBOutfitBody.PARTS) do
		local color = v.colors[part.id]
		if color then clone[part.prop] = Color3.fromRGB(color[1], color[2], color[3]) end
	end
	for _, scale in ipairs(VBOutfitBody.SCALES) do
		local scale2 = v.scales[scale.id]
		if scale2 then clone[scale.prop] = scale2 end
	end
	return clone
end

function VBOutfitBody.read(humanoidDescription)
	local v = { colors = {}, scales = {} }
	if typeof(humanoidDescription) ~= "Instance" or not humanoidDescription:IsA("HumanoidDescription") then
		return v
	end
	for _, part in ipairs(VBOutfitBody.PARTS) do
		v.colors[part.id] = humanoidDescription[part.prop]
	end
	for _, scale in ipairs(VBOutfitBody.SCALES) do
		v.scales[scale.id] = humanoidDescription[scale.prop]
	end
	return v
end

function VBOutfitBody.full(p, p2)
	local v = VBOutfitBody.clean(p2) or { colors = {}, scales = {} }
	local v2 = VBOutfitBody.read(p)
	local v3 = { colors = {}, scales = {} }
	for _, part in ipairs(VBOutfitBody.PARTS) do
		local color = v2.colors[part.id]
		v3.colors[part.id] = v.colors[part.id] or color and VBOutfitBody.rgbOf(color) or nil
	end
	for _, scale in ipairs(VBOutfitBody.SCALES) do
		v3.scales[scale.id] = v.scales[scale.id] or v2.scales[scale.id]
	end
	return VBOutfitBody.clean(v3)
end

return VBOutfitBody