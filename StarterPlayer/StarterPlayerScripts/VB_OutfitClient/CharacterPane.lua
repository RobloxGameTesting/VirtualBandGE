local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_OutfitBody = require(ReplicatedStorage:WaitForChild("VB_OutfitBody"))
local VB_OutfitConfig = require(ReplicatedStorage:WaitForChild("VB_OutfitConfig"))
local VB_OutfitCompose = require(ReplicatedStorage:WaitForChild("VB_OutfitCompose"))
local OutfitState = require(script.Parent.OutfitState)
local CatalogPane = require(script.Parent.CatalogPane)
local UiParts = require(script.Parent.UiParts)
local fromOffset = UDim2.fromOffset

local color = Color3.fromRGB(234, 184, 146)

local CharacterPane = {}
function CharacterPane.build(p, data)
	local rowH = VB_UI.rowH()
	local frame = VB_UI.new("Frame", p, {
		Name = "CharacterPane",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	local scroll = VB_UI.scroll(frame, {
		Name = "Scroll",
		Size = UDim2.new(1, 0, 1, -rowH - 14),
		pad = { 2, 2 },
	}, 10)
	local count = 0
	local function nextOrder() -- 4 equivalent calls inferred from this helper
		count += 1
		return count
	end
	local function heading(p2) -- 3 equivalent calls inferred from this helper
		return VB_UI.text(scroll, p2, "heading", { LayoutOrder = nextOrder() }) -- inferred equivalent call
	end
	local function hint(p2, p3)
		return VB_UI.para(p3 or scroll, p2, "caption", {
			LayoutOrder = nextOrder(), -- inferred equivalent call
			Size = UDim2.new(1, -8, 0, 0),
		})
	end
	local function block()
		local box = VB_UI.box(scroll, { LayoutOrder = nextOrder(), Size = UDim2.new(1, -8, 0, 0) }) -- inferred equivalent call
		VB_UI.list(box, 8)
		return box
	end

	local v = VB_OutfitBody.clean(data.getBody()) or { colors = {}, scales = {} }
	local v2 = "all"
	local hue = 0
	local saturation = 0
	local value = 1
	local v3
	local flag = false
	local flag2 = false

	local function readBase() -- 1 equivalent call inferred from this helper
		local success, result = pcall(data.getBaseDescription)
		if success and result then v3 = VB_OutfitBody.read(result) end
	end
	local function colorOfPart(key) -- 1 equivalent call inferred from this helper
		local color2 = v.colors[key]
		if color2 then return VB_OutfitBody.colorOf(color2) end
		return v3 and v3.colors[key] or color
	end
	local function colorOfTarget()
		return colorOfPart(v2 == "all" and "torso" or v2)
	end
	local function scaleOf(scale) -- 1 equivalent call inferred from this helper
		local scale2 = v.scales[scale.id]
		if scale2 ~= nil then return scale2 end
		local v4 = v3 and v3.scales[scale.id]
		return math.clamp(v4 or scale.default, scale.min, scale.max)
	end

	local count2 = 0
	local refreshButtons
	local function commit(p2) -- 4 equivalent calls inferred from this helper
		count2 += 1
		local previousCount = count2
		local function push() -- 2 equivalent calls inferred from this helper
			if data.setBody then data.setBody(v) end
			if refreshButtons then refreshButtons() end
		end
		if p2 then
			push() -- inferred equivalent call
			return
		end
		task.delay(0.2, function()
			if previousCount == count2 then
				push() -- inferred equivalent call
			end
		end)
	end

	heading("Body bundles") -- inferred equivalent call

	hint("Pick a bundle to try that body on, then press Apply to wear it. Colours and sizes below go on top.")
	local frame2 = VB_UI.new("Frame", scroll, {
		Name = "Bundles",
		LayoutOrder = nextOrder(), -- inferred equivalent call
		Size = UDim2.new(1, -8, 0, 400),
		bg = "Sunk",
		radius = 12,
		pad = 10,
	})
	local catalogPane = CatalogPane.new(frame2, { onPick = data.onPickBundle, onInfo = data.onInfoBundle, inset = 28 })
	if VB_OutfitConfig.BodyTab then catalogPane:setTab(VB_OutfitConfig.BodyTab) end

	local v4 = {
		Head = "Head",
		Torso = "Torso",
		LeftArm = "Left arm",
		RightArm = "Right arm",
		LeftLeg = "Left leg",
		RightLeg = "Right leg",
	}
	local v5 = block()
	VB_UI.text(v5, "Parts of this bundle", "heading", { LayoutOrder = 1 })
	VB_UI.para(
		v5,
		"Tap a part to keep only that part of the bundle, then tap more parts to add them back. The parts you leave out stay as your own body.",
		"caption",
		{ LayoutOrder = 2 }
	)
	local function refreshParts()
		local bodyBundle = OutfitState.bodyBundle()
		v5.Visible = bodyBundle ~= nil
		local choices = v5:FindFirstChild("Choices")
		if choices then choices:Destroy() end
		if not bodyBundle then return end
		local v6 = {}
		local bodyParts = {}
		local v7 = { { "all", "All parts" } }
		for _, bodyPart in ipairs(VB_OutfitCompose.BODY_PARTS) do
			if bodyBundle.fields[bodyPart] then
				bodyParts[#bodyParts + 1] = bodyPart
				v6[bodyPart] = bodyBundle.parts == nil or nil
				v7[#v7 + 1] = { bodyPart, v4[bodyPart] }
			end
		end
		for _, v8 in ipairs(bodyBundle.parts or {}) do
			v6[v8] = true
		end
		UiParts.choices(
			v5,
			v7,
			function(key): boolean
				return key == "all" and bodyBundle.parts == nil
					or key ~= "all" and bodyBundle.parts ~= nil and v6[key] == true
			end,
			function(p2)
				if p2 == "all" then
					OutfitState.setBodyParts(nil)
					return
				end
				if bodyBundle.parts == nil then
					OutfitState.setBodyParts({ p2 })
					return
				end
				local v8 = {}
				for _, v9 in ipairs(bodyParts) do
					local v10 = v6[v9] == true
					if v9 == p2 then v10 = not v10 end
					if v10 then v8[#v8 + 1] = v9 end
				end
				if #v8 == 0 then
					UiParts.toast("Keep at least one part of the bundle.", true)
					return
				end
				OutfitState.setBodyParts(v8)
			end,
			{ Name = "Choices", LayoutOrder = 3 }
		)
	end
	refreshParts()
	heading("Skin colour") -- inferred equivalent call

	local v6 = block()
	local v7 = { { "all", "Whole body" } }
	for _, part in ipairs(VB_OutfitBody.PARTS) do
		v7[#v7 + 1] = { part.id, part.label }
	end
	local v8
	local loadColorFromTarget
	local choices = UiParts.choices(v6, v7, function(p2): boolean return p2 == v2 end, function(p2)
		v2 = p2
		v8()
		loadColorFromTarget()
	end, { LayoutOrder = 1 })
	v8 = choices
	local colourSlider = VB_UI.new("Frame", v6, { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, rowH) })
	local frame3 = VB_UI.new("Frame", colourSlider, {
		Name = "Sample",
		Size = fromOffset(64, rowH),
		BackgroundTransparency = 0,
		radius = 9,
		line = "Line",
	})
	local input
	local v9 = {}
	local function paintColour()
		local color2 = Color3.fromHSV(hue, saturation, value)
		frame3.BackgroundColor3 = color2
		input.Text = VB_OutfitBody.toHex(color2)
		if v9.sat then
			v9.sat.g.Color = ColorSequence.new(Color3.fromHSV(hue, 0, value), Color3.fromHSV(hue, 1, value))
			v9.val.g.Color = ColorSequence.new(Color3.fromHSV(hue, saturation, 0), Color3.fromHSV(hue, saturation, 1))
			for _, v10 in pairs(v9) do
				v10.show()
			end
		end
	end
	local function paintTarget(p2)
		local rgb = VB_OutfitBody.rgbOf(Color3.fromHSV(hue, saturation, value))
		if v2 == "all" then
			for _, part in ipairs(VB_OutfitBody.PARTS) do
				v.colors[part.id] = { rgb[1], rgb[2], rgb[3] }
			end
		else
			v.colors[v2] = rgb
		end
		commit(p2)
	end
	local function setColour(colour) -- 2 equivalent calls inferred from this helper
		hue, saturation, value = colour:ToHSV()
		paintColour()
		paintTarget(true)
	end
	input = VB_UI.input(colourSlider, {
		hint = "#RRGGBB",
		size = fromOffset(150, rowH),
		props = { Position = fromOffset(74, 0) },
		on = function(p2)
			local v10 = VB_OutfitBody.fromHex(p2)
			if v10 then
				setColour(v10) -- inferred equivalent call
				return
			end
			paintColour()
			UiParts.toast("That is not a colour code. Use something like #E6B98A.", true)
		end,
	})
	function colourSlider(key, label, order, get, callback, fmt, p2)
		local slider, v10 = VB_UI.slider(v6, {
			label = label, order = order, min = 0, max = 1, step = 0.01, fmt = fmt, get = get, set = function(value2)
				callback(value2)
				paintColour()
				paintTarget(false)
			end,
			begin = function() flag = true end, commit = function()
				flag = false
				paintTarget(true)
			end,
		})
		local frame4 = v10.Hit:FindFirstChildOfClass("Frame")
		frame4.BackgroundColor3 = Color3.new(1, 1, 1)
		local frame = frame4:FindFirstChildOfClass("Frame")
		frame.Visible = false
		v9[key] = {
			show = slider,
			g = VB_UI.new("UIGradient", frame4, {
				Color = p2 or ColorSequence.new(Color3.new()),
			}),
		}
	end
	local colorSequenceKeypoints = {}
	for i = 0, 6 do
		colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i % 6 / 6, 1, 1))
	end
	colourSlider(
		"hue",
		"Hue",
		3,
		function() return hue end,
		function(p2) hue = p2 end,
		function(p2): string return ("%d"):format(p2 * 360) end,
		ColorSequence.new(colorSequenceKeypoints)
	)
	colourSlider(
		"sat",
		"Strength",
		4,
		function() return saturation end,
		function(p2) saturation = p2 end,
		function(p2): string return ("%d%%"):format(p2 * 100) end
	)
	colourSlider(
		"val",
		"Brightness",
		5,
		function() return value end,
		function(p2) value = p2 end,
		function(p2): string return ("%d%%"):format(p2 * 100) end
	)
	function loadColorFromTarget()
		hue, saturation, value = colorOfPart(v2 == "all" and "torso" or v2) -- inferred equivalent call
			:ToHSV()
		paintColour()
	end
	local v10 = {}
	for i, swatch in ipairs(VB_OutfitBody.SWATCHES) do
		colourSlider = VB_OutfitBody.fromHex(swatch)
		if colourSlider then v10[#v10 + 1] = { i, colourSlider, swatch } end
	end
	VB_UI.swatches(v6, v10, function(key)
		setColour(VB_OutfitBody.fromHex(VB_OutfitBody.SWATCHES[key])) -- inferred equivalent call
	end, {
		LayoutOrder = 6,
	})
	heading("Size") -- inferred equivalent call

	local v11 = block()
	local v12 = {}
	for i, scale in ipairs(VB_OutfitBody.SCALES) do
		v12[i] = VB_UI.slider(v11, {
			label = scale.label, order = i, min = scale.min, max = scale.max, step = 0.01, fmt = "%.2f", get = function()
				return scaleOf(scale) -- inferred equivalent call
			end, set = function(value2)
				v.scales[scale.id] = value2
				commit(false) -- inferred equivalent call
			end,
			begin = function() flag = true end, commit = function()
				flag = false
				commit(true) -- inferred equivalent call
			end,
		})
	end
	hint("Limits follow Roblox's avatar rules; the game may pull a value back when it is worn. This game only supports R15 avatars (R6 is not available).")

	local frame4 = VB_UI.new("Frame", frame, {
		Name = "Bar",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, rowH + 4),
	})
	VB_UI.list(frame4, 8, true)
	local function barButton(name, layoutOrder, kind, fn)
		return VB_UI.button(frame4, {
			name = name,
			text = name,
			kind = kind,
			size = UDim2.new(1 / 3, -6, 1, 0),
			props = { LayoutOrder = layoutOrder },
			on = fn,
		})
	end
	local v13, v14, v15
	local function dirty() -- 1 equivalent call inferred from this helper
		return not VB_OutfitBody.equal(v, data.getApplied()) or OutfitState.bodyBundleDirty()
	end
	function refreshButtons()
		local v16 = dirty() -- inferred equivalent call
		VB_UI.setButton(v13, {
			disabled = VB_OutfitBody.isEmpty(v) and not OutfitState.hasBodyBundle(),
		})
		VB_UI.setButton(v14, { disabled = not v16 })
		VB_UI.setButton(v15, {
			text = flag2 and "Applying..." or v16 and "Apply" or "Applied",
			disabled = flag2 or not v16,
		})
	end
	local function sync() -- 4 equivalent calls inferred from this helper
		for _, v16 in ipairs(v12) do
			v16()
		end
		loadColorFromTarget()
		refreshButtons()
	end
	v13 = barButton("Reset", 1, "normal", function()
		if flag2 then return end
		v = { colors = {}, scales = {} }
		OutfitState.removeBodyBundles()
		commit(true) -- inferred equivalent call
		sync() -- inferred equivalent call

		UiParts.toast("Body edits and bundle cleared. Press Apply to wear your own body again.")
	end)
	v14 = barButton("Cancel", 2, "normal", function()
		if flag2 then return end
		v = VB_OutfitBody.clean(data.getApplied()) or { colors = {}, scales = {} }
		commit(true) -- inferred equivalent call
		sync() -- inferred equivalent call

		task.spawn(OutfitState.cancelBodyBundles)
	end)
	v15 = barButton("Apply", 3, "primary", function()
		if flag2 then return end
		flag2 = true
		refreshButtons()
		local v16 = VB_OutfitBody.clean(v)
		task.spawn(function()
			local success, result, v17 = pcall(data.apply, v16)
			flag2 = false
			if not success or result ~= true then
				UiParts.toast(tostring(success and v17 or "Could not apply your body edits. Try again."), true)
			end
			refreshButtons()
		end)
	end)

	OutfitState.on("items", function()
		catalogPane:refreshMarks()
		refreshParts()
		refreshButtons()
	end)
	OutfitState.on("outfits", function() refreshButtons() end)

	local v16 = { root = frame }
	function v16.refresh()
		v = VB_OutfitBody.clean(data.getBody()) or { colors = {}, scales = {} }
		sync() -- inferred equivalent call

		task.spawn(function()
			if v3 then return end
			readBase() -- inferred equivalent call

			if v3 and not flag then
				sync() -- inferred equivalent call
			end
		end)
	end
	function v16.show()
		frame.Visible = true
		catalogPane:show()
		catalogPane:refreshMarks()
		v16.refresh()
	end
	function v16.hide()
		frame.Visible = false
	end
	return v16
end

return CharacterPane