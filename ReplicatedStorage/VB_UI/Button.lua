local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Config = require(script.Parent.Config)
local Core = require(script.Parent.Core)
local Sheet = require(script.Parent.Sheet)
local Motion = require(script.Parent.Motion)
local VB_ReactiveUI = require(ReplicatedStorage:WaitForChild("VB_ReactiveUI"))
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local Button = {}

local v = {
	primary = { "Accent", "AccentSide", "OnAccent" }, normal = {
		"Raised",
		"RaisedSide",
		"Text",
		"LineSoft",
	}, quiet = { "Surface", nil, "Text" },
	good = { "GoodBack", "RaisedSide", "Good", "Good" }, danger = {
		"BadBack",
		"BadSide",
		"Bad",
		"Bad",
	}, disabled = { "Sunk", nil, "Muted", "LineSoft" },
}
v.secondary, v.ghost, v.success = v.normal, v.quiet, v.good
local object = setmetatable({}, { __mode = "k" })

local function place(data) -- 5 equivalent calls inferred from this helper
	data.face.Position = fromOffset(data.tx or 0, data.lift - data.z + (data.ty or 0))
	if data.label.Parent then
		data.content.Position = fromOffset((data.tx or 0) * 0.5, (data.ty or 0) * 0.5)
	end
end
local function paint(instance, hot, down, p)
	local v2 = object[instance]
	if not v2 then return end
	local disabled = instance:GetAttribute("Disabled")
	local v3 = disabled and v2.lift * 0.4 or (if down then 1 else hot and v2.lift + (v2.flat and 0 or 2) or v2.lift)
	if v2.flat then v3 = 0 end
	local z = v2.z
	if p or Motion.reduced() then
		Motion.unfollow(instance)
		v2.z = v3
		v2.tx = 0
		v2.ty = 0
		place(v2) -- inferred equivalent call
	elseif z ~= v3 then
		if down then
			Motion.follow(instance, function(p2): boolean
				v2.z += (v3 - v2.z) * (1 - math.exp(-45 * p2))
				if math.abs(v2.z - v3) < 0.1 then v2.z = v3 end
				place(v2) -- inferred equivalent call
				return v2.z == v3
			end)
		else
			Motion.spring(instance, z, v3, function(p2)
				v2.z = p2
				place(v2) -- inferred equivalent call
			end)
		end
	end
	v2.shine.BackgroundTransparency = if disabled then 1 elseif down then 0.94 elseif hot then 0.88 else 1
	v2.ring.Transparency = if GuiService.SelectedObject == instance then 0 else 1

	if
		hot
		and not down
		and not disabled
		and not v2.flat
		and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		and not Motion.reduced()
	then
		v2.lean = v2.lean or {}
		Motion.follow(v2.lean, function(p2): boolean
			local v4 = instance.Parent and object[instance]
			if not v4 then return true end
			local v5 = 0
			local v6 = 0
			if v4.hot and not v4.down then
				local v7 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
				local absolutePosition = instance.AbsolutePosition
				local absoluteSize = instance.AbsoluteSize
				v5 = math.clamp((v7.X - absolutePosition.X) / math.max(1, absoluteSize.X) * 2 - 1, -1, 1)
					* Config.MOTION.tilt
				v6 = math.clamp((v7.Y - absolutePosition.Y) / math.max(1, absoluteSize.Y) * 2 - 1, -1, 1)
					* Config.MOTION.tilt
					* 0.6
			end
			local v7 = 1 - math.exp(-14 * p2)
			local tx = v4.tx or 0
			v4.tx, v4.ty = tx + (v5 - (v4.tx or 0)) * v7, (v4.ty or 0) + (v6 - (v4.ty or 0)) * v7
			place(v4) -- inferred equivalent call

			if not v4.hot and math.abs(v4.tx) + math.abs(v4.ty) < 0.05 then
				v4.tx = 0
				v4.ty = 0
				place(v4) -- inferred equivalent call
				return true
			end
			return false
		end)
	end
	v2.hot = hot
	v2.down = down
end

local function dress(instance)
	local v2 = object[instance]
	local disabled = instance:GetAttribute("Disabled") and v.disabled or v[v2.kind] or v.normal
	v2.flat = disabled[2] == nil and v2.kind == "quiet"
	v2.side.Visible = not v2.flat
	if v2.color then
		local face = v2.face
		local side = v2.side
		face.BackgroundColor3, side.BackgroundColor3 = v2.color, v2.color:Lerp(Color3.new(), 0.5)
	else
		Sheet.tag(v2.face, "Bg", disabled[1])
		Sheet.tag(v2.side, "Bg", disabled[2] or "Surface")
	end
	v2.face.BackgroundTransparency = if v2.kind == "quiet" and not instance:GetAttribute("Disabled") then 1 else 0
	local v3

	if v2.color then
		if v2.color.R * 0.3 + v2.color.G * 0.59 + v2.color.B * 0.11 > 0.5 then
			v3 = "OnAccent"
		else
			v3 = "Text"
		end
	else
		v3 = disabled[3]
	end
	Sheet.tag(v2.label, "Tx", v3)
	Sheet.tag(v2.icon, "Ic", v3)
	v2.edge.Transparency = if disabled[4] then 0.35 else 1
	if disabled[4] then Sheet.tag(v2.edge, "Ln", disabled[4]) end
	paint(instance, v2.hot or false, false, true)
end

function Button.setButton(instance, data)
	local v2 = object[instance]
	if data.text ~= nil then
		v2.label.Text = data.text
		v2.label.Visible = data.text ~= ""
		if data.text ~= "" then instance:SetAttribute("AccessibleName", data.text) end
	end
	if data.icon ~= nil then Core.setIcon(v2.icon, data.icon) end
	if data.kind then
		v2.kind = data.kind
		instance:SetAttribute("Kind", data.kind)
	end
	if data.color ~= nil then v2.color = data.color or nil end
	if data.disabled ~= nil then instance:SetAttribute("Disabled", data.disabled) end
	dress(instance)
end
function Button.isButton(key): boolean
	return object[key] ~= nil
end

function Button.button(parent, data)
	local rowH = Core.rowH()
	local result = data.into or Core.new("TextButton", nil, {
		Name = data.name or "Button",
		Size = data.size or fromOffset(140, rowH),
	})
	local v2 = { kind = data.kind or "normal", color = data.color, lift = data.lift or Config.LIFT[Core.device], z = 0 }
	if result.Size.Y.Scale == 0 and result.Size.Y.Offset < 36 then
		v2.lift = math.min(v2.lift, 3)
	end
	v2.z = v2.lift
	object[result] = v2
	local radius = data.radius or Config.RADIUS.button
	v2.side = Core.new("Frame", result, {
		Name = "Side",
		Position = fromOffset(0, v2.lift),
		Size = UDim2.new(1, 0, 1, -v2.lift),
		bg = "RaisedSide",
		radius = radius,
	})
	v2.face = Core.new("Frame", result, {
		Name = "Face",
		Size = UDim2.new(1, 0, 1, -v2.lift),
		bg = "Raised",
		radius = radius,
		ZIndex = 2,
	})
	v2.edge = Core.line(v2.face, "LineSoft", 1, 0.35)
	v2.shine = Core.new("Frame", v2.face, {
		Name = "Shine",
		Size = fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		radius = radius,
		ZIndex = 2,
	})
	local uiGradient = Instance.new("UIGradient")
	local numberSequence = NumberSequence.new(0, 0.75)
	uiGradient.Rotation = 90
	uiGradient.Transparency = numberSequence
	uiGradient.Parent = v2.shine
	v2.ring = Instance.new("UIStroke")
	local ring = v2.ring
	local ring2 = v2.ring
	local ring3 = v2.ring
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ring2.Thickness = 3
	ring3.Transparency = 1
	v2.ring:AddTag("LnText")
	v2.ring.Name = "Focus"
	local frame = Core.new("Frame", v2.face, {
		Name = "Ring",
		Position = fromOffset(-3, -3),
		Size = UDim2.new(1, 6, 1, 6),
		radius = radius + 3,
		ZIndex = 3,
	})
	v2.ring.Parent = frame
	v2.content = Core.new("Frame", v2.face, {
		Name = "Content",
		Size = fromScale(1, 1),
		ZIndex = 4,
		pad = { if data.align then 14 else 8, 0 },
	})
	local list = Core.list(v2.content, 8, true, {
		HorizontalAlignment = data.align or Enum.HorizontalAlignment.Center,
	})
	if data.stack then
		local uiPadding = v2.content.UIPadding
		local uiPadding2 = v2.content.UIPadding
		local vertical = Enum.FillDirection.Vertical
		local udim = UDim.new()
		local udim2 = UDim.new(0, 2)
		local udim3 = UDim.new(0, 2)
		list.FillDirection = vertical
		list.Padding = udim
		uiPadding.PaddingLeft = udim2
		uiPadding2.PaddingRight = udim3
	end
	v2.icon = Core.icon(v2.content, data.icon or "", data.iconSize or 20, "Text", { LayoutOrder = 1, ZIndex = 4 })
	v2.label = Core.text(v2.content, data.text or "", data.style or "button", {
		Name = "Label",
		LayoutOrder = 2,
		ZIndex = 4,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	v2.label.Visible = (data.text or "") ~= ""

	v2.label.AutomaticSize = Enum.AutomaticSize.XY
	Core.new("UISizeConstraint", v2.label, {})
	local function room()
		local x = v2.content.AbsoluteSize.X
			- (v2.icon.Visible and not data.stack and (data.iconSize or 20) + 8 or 0)
			- (if data.align then 28 elseif data.stack then 4 else 16)
		if x <= 4 then return end
		v2.label.UISizeConstraint.MaxSize = Vector2.new(x, math.huge)

		v2.label.TextTruncate = Enum.TextTruncate.None
		if x < v2.label.TextBounds.X then v2.label.TextTruncate = Enum.TextTruncate.AtEnd end
	end
	v2.content:GetPropertyChangedSignal("AbsoluteSize"):Connect(room)
	v2.icon:GetPropertyChangedSignal("Visible"):Connect(room)
	for _, propertyName in ipairs({ "Text", "TextSize" }) do
		v2.label:GetPropertyChangedSignal(propertyName):Connect(function() task.defer(room) end)
	end
	result:SetAttribute("AccessibleName", data.label or data.text or data.icon or "")
	result:SetAttribute("Kind", v2.kind)
	if data.disabled then result:SetAttribute("Disabled", true) end
	for k, v3 in pairs(data.props or {}) do
		result[k] = v3
	end
	result.SelectionImageObject = Button.noImage
	VB_ReactiveUI.bind(result, paint)
	dress(result)
	result:GetAttributeChangedSignal("Disabled"):Connect(function() dress(result) end)
	if data.on then
		result.Activated:Connect(function()
			if not result:GetAttribute("Disabled") then data.on(result) end
		end)
	end
	result.Parent = parent
	task.defer(room)
	return result
end

function Button:skin(p)
	for _, child in ipairs(self:GetChildren()) do
		if child:IsA("UIStroke") then
			child.Enabled = false
		elseif child:IsA("UIPadding") or child:IsA("UIGradient") then
			child:Destroy()
		elseif child:IsA("GuiObject") and not (p.keep and p.keep[child.Name]) then
			child.Visible = false
		end
	end
	self.BackgroundTransparency = 1
	self.TextTransparency = 1
	self.TextStrokeTransparency = 1
	self.AutoButtonColor = false
	p.into = self
	return Button.button(self.Parent, p)
end
Button.noImage = Instance.new("Frame")
Button.noImage.BackgroundTransparency = 1

function Button.iconButton(p, icon, label, on, options)
	options = options or {}
	local px = options.px or math.max(Config.TOUCH, 0)
	return Button.button(p, {
		name = options.name or label,
		icon = icon,
		label = label,
		kind = options.kind or "normal",
		size = fromOffset(px, px),
		iconSize = options.iconSize or math.floor(px * 0.48),
		on = on,
		props = options.props,
		radius = options.radius,
	})
end
return Button