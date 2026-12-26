local VBNeckArtwork = {}
local object = setmetatable({}, { __mode = "k" })

local v = {
	SK_Guitar = "diamond",
	Maytalica_split = "letter",
	GD_Acoustic = "star",
	Greedson_Junior = "dot",
	Greedson_Custom = "block",
	Greed_From_Hell = "diamond",
	Hell_Kitty = "dot",
	Mahtang = "dot",
	EXP = "block",
	Greedson_Flying_V = "dot",
	Glender_Ranchero = "dot",
	Greedson_Devil = "trapezoid",
	Glender_Coastline = "dot",
	Greed_Acoustic = "dot",
	REX = "offset",
	Westwood_DN_Guitar = "block",
	EXP_Arrow = "none",
	Kagune_JCustom = "vine",
	Glender_Tsunami = "dot",
	Glender_Bass = "dot",
	Kagune_Bass6 = "offset",
	Westwood_DN_Bass = "block",
	Hex_Bass5 = "offset",
}

function VBNeckArtwork.profile(instance)
	return instance and (instance:GetAttribute("VB_UIInlay") or v[instance.Name]) or nil
end
local function primitive(frame, position, size, backgroundColor, rotation, cornerRadius) -- 3 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.BackgroundColor3 = backgroundColor
	frame2.BackgroundTransparency = 0.42
	frame2.BorderSizePixel = 0
	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.Position = position
	frame2.Size = size
	frame2.Rotation = rotation or 0
	frame2.ZIndex = 2
	frame2.Active = false
	if cornerRadius then
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = cornerRadius
		uiCorner.Parent = frame2
	end
	frame2.Parent = frame
	return frame2
end
function VBNeckArtwork.paint(parent, model, textColor): boolean
	local style = VBNeckArtwork.profile(model) or "dot"
	local v2 = object[parent]
	if v2 and v2.model == model and v2.color == textColor and v2.style == style then
		return model ~= nil
	end
	if v2 then v2.art:Destroy() end
	if not model then
		object[parent] = nil
		return false
	end
	local fretAlignedInlays = Instance.new("Frame")
	fretAlignedInlays.Name = "FretAlignedInlays"
	fretAlignedInlays.BackgroundTransparency = 1
	fretAlignedInlays.Size = UDim2.fromScale(1, 1)
	fretAlignedInlays.ZIndex = 2
	fretAlignedInlays.Active = false
	fretAlignedInlays.Parent = parent
	object[parent] = { art = fretAlignedInlays, model = model, color = textColor, style = style }
	fretAlignedInlays:SetAttribute("SourceModel", model.Name)
	fretAlignedInlays:SetAttribute("InlayProfile", style)
	if style == "none" then return true end
	local v3 = { 3, 5, 7, 9, 12 }
	for i, v4 in ipairs(v3) do
		local child = parent:FindFirstChild("Fret" .. v4 - 1)
		local child2 = parent:FindFirstChild("Fret" .. v4)

		if not (child and child2) then
			continue
		end

		local scale = child.Position.X.Scale
		local scale2 = child2.Position.X.Scale
		local frame = Instance.new("Frame")
		frame.Name = "InlayFret" .. v4
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.fromScale(scale, 0)
		frame.Size = UDim2.fromScale(scale2 - scale, 1)
		frame.ZIndex = 2
		frame.Active = false
		frame.Parent = fretAlignedInlays
		frame.ClipsDescendants = true
		if style == "block" then
			primitive(frame, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.5, 0.42), textColor, 0, UDim.new(0, 1))
		elseif style == "trapezoid" then
			for j = 0, 9 do
				primitive( -- inferred equivalent call
					frame,
					UDim2.fromScale(0.5, j * 0.04 + 0.31),
					UDim2.fromScale(j * 0.022 + 0.35, 0.043),
					textColor
				)
			end
		elseif style == "star" or style == "letter" then
			local textLabel = Instance.new("TextLabel")
			textLabel.BackgroundTransparency = 1
			textLabel.Size = UDim2.fromScale(0.65, 0.55)
			textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			textLabel.Position = UDim2.fromScale(0.5, 0.5)
			textLabel.Text = style == "star" and "★" or ("MAYTA"):sub(i, i)
			textLabel.TextColor3 = textColor
			textLabel.TextTransparency = 0.42
			textLabel.TextScaled = true
			textLabel.Font = Enum.Font.GothamBold
			textLabel.ZIndex = 2
			textLabel.Parent = frame
		elseif style == "vine" then
			local udim = UDim2.fromScale(0.5, 0.5)
			local udim2 = UDim2.fromScale(0.055, 0.7)
			local v5 = if i % 2 == 0 then 10 else -10
			primitive(frame, udim, udim2, textColor, v5) -- inferred equivalent call
			for j = 1, 3 do
				primitive(
					frame,
					UDim2.fromScale(j % 2 == 0 and 0.36 or 0.64, j * 0.15 + 0.2),
					UDim2.fromScale(0.22, 0.09),
					textColor,
					if j % 2 == 0 then -30 else 30,
					UDim.new(1, 0)
				)
			end
		elseif style == "diamond" then
			primitive(frame, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(17, 17), textColor, 45) -- inferred equivalent call
		else
			local v5 = v4 == 12 and { 0.35, 0.65 }
			if not v5 then v5 = { if style == "offset" then 0.2 else 0.5 } end
			for _, yScale in ipairs(v5) do
				primitive(frame, UDim2.fromScale(0.5, yScale), UDim2.fromOffset(16, 16), textColor, 0, UDim.new(1, 0))
			end
		end
	end

	return true
end
return VBNeckArtwork