local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local Window = require(ReplicatedStorage.VB_UI:WaitForChild("Window"))

local Ui = { touch = false, kit = VB_UI }
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

local v = {
	bg = "Back",
	panel = "Surface",
	raised = "Raised",
	sunk = "Sunk",
	edge = "LineSoft",
	text = "Text",
	muted = "Muted",
	amber = "Accent",
	live = "Bad",
	scrim = "Scrim",
}
Ui.C = setmetatable({}, {
	__index = function(_, key) return VB_UI.color(v[key]) end,
})
local radius = VB_UI.config.RADIUS

function Ui.rowH(): number
	return if Ui.touch then 44 else 38
end

function Ui.new(className, parent, options)
	local instance = Instance.new(className)
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
		if className ~= "TextBox" then instance.BackgroundTransparency = 1 end
	end
	for k, v2 in pairs(options or {}) do
		instance[k] = v2
	end
	if options and options.BackgroundColor3 and options.BackgroundTransparency == nil then
		instance.BackgroundTransparency = 0
	end
	instance.Parent = parent
	return instance
end
local new = Ui.new
function Ui.frame(p, p2)
	return new("Frame", p, p2)
end
Ui.corner = VB_UI.corner
function Ui.stroke(p, color, transparency, thickness)
	return new("UIStroke", p, {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color,
		Transparency = transparency or 0,
		Thickness = thickness or 1,
	})
end

function Ui.panel(p, p2, p3)
	local frame = new("Frame", p, p2)
	if frame.BackgroundTransparency == 1 then
		frame:AddTag("BgSurface")
		frame.BackgroundTransparency = 0
	end
	VB_UI.corner(frame, p3 or radius.card)
	VB_UI.line(frame, "LineSoft")
	return frame
end

function Ui.list(path, value, p, p2)
	return VB_UI.list(path, value or 6, p, p2)
end
function Ui.pad(p, p2, p3, p4, p5)
	return VB_UI.pad(p, { p2, p3 or p2, p4 or p2, p5 or p3 or p2 })
end
function Ui.scroll(p, options, p2)
	local result = VB_UI.scroll(p, {
		ScrollBarThickness = if Ui.touch then 3 else 6,
		Size = UDim2.new(),
	}, nil, p2)
	for k, v2 in pairs(options or {}) do
		result[k] = v2
	end
	return result
end

function Ui.block(p, layoutOrder, value)
	local frame = Ui.frame(p, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = layoutOrder or 0,
	})
	Ui.list(frame, value or 6)
	return frame
end

function Ui.text(p, p2, p3, tx, options)
	options = options or {}
	options.tx = tx
	return VB_UI.text(p, p2, p3, options)
end
function Ui.words(value)
	return value == value:upper() and value:sub(1, 1) .. value:sub(2):lower() or value
end
function Ui.heading(p, p2, layoutOrder)
	return VB_UI.text(p, Ui.words(p2), "strong", {
		Size = UDim2.new(1, 0, 0, 24),
		LayoutOrder = layoutOrder or 0,
		TextYAlignment = Enum.TextYAlignment.Bottom,
	})
end
function Ui.note(p, p2, layoutOrder)
	return VB_UI.para(p, p2, "body", {
		LayoutOrder = layoutOrder or 0,
	})
end
Ui.icon = VB_UI.icon

function Ui.button(p, text, kind, p2, on, props, icon)
	return VB_UI.button(p, {
		text = text,
		icon = icon,
		kind = kind,
		size = p2 or fromOffset(100, Ui.rowH()),
		props = props,
		on = on,
	})
end
function Ui.setKind(p, p2, text)
	VB_UI.setButton(p, { kind = p2 ~= "disabled" and p2 or nil, disabled = p2 == "disabled", text = text })
end
function Ui.iconButton(frame, icon, label, rowH, on, props)
	return VB_UI.button(frame, { icon = icon, label = label, size = fromOffset(rowH, rowH), props = props, on = on })
end
function Ui.card(p, label, on, props)
	return VB_UI.card(p, { on = on, label = label, props = props })
end

function Ui.tabs(p, p2, p3, p4)
	return VB_UI.segment(p, p2, p4, p3)
end
Ui.toggle = VB_UI.toggle

function Ui.stepper(p, data)
	local rowH = Ui.rowH()
	local frame = Ui.frame(p, {
		Size = UDim2.new(1, 0, 0, rowH),
		LayoutOrder = data.order or 0,
	})
	VB_UI.text(frame, data.label, "body", {
		Size = UDim2.new(1, -(rowH * 2 + 74), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local fmt = data.fmt or "%.1f"
	local fn
	local input = VB_UI.input(frame, {
		size = fromOffset(62, rowH),
		props = {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -rowH - 4, 0, 0),
		},
		on = function(value)
			local v2 = tonumber((value:gsub(",", "."):gsub("°", "")))
			if v2 and v2 == v2 then
				data.begin()
				data.set(math.clamp(v2, data.min, data.max))
				data.commit()
			end
			fn()
		end,
	})
	local udim = UDim2.new()
	local udim2 = fromScale(1, 1)
	local center = Enum.TextXAlignment.Center
	input.Position = udim
	input.Size = udim2
	input.TextXAlignment = center
	fn = function()
		if not input:IsFocused() then
			input.Text = fmt:format(data.get()):gsub("^%-(0[%.0]*)$", "%1")
		end
	end
	for i, v2 in ipairs({
		-1,
		1,
	}) do
		local iconButton = Ui.iconButton(
			frame,
			i == 1 and "minus" or "plus",
			data.label .. (i == 1 and " less" or " more"),
			rowH,
			nil,
			{
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, i == 1 and -(rowH + 70) or 0, 0, 0),
			}
		)
		VB_UI.holdRepeat(iconButton, data.begin, function()
			data.set(math.clamp(data.get() + v2 * data.step, data.min, data.max))
			fn()
		end, data.commit)
	end
	fn()
	return fn
end

function Ui.slider(p, p2)
	return (VB_UI.slider(p, p2))
end

function Ui.toast(text, level)
	VB_UI.toast(text, level and "bad" or nil)
end

function Ui.dialog(data)
	return VB_UI.dialog({
		title = data.title,
		text = data.message,
		input = data.input,
		hint = "Kit name",
		stack = data.stack,
		buttons = data.buttons,
	})
end
Ui.closeDialog = VB_UI.closeDialog
function Ui.dialogOpen(): boolean
	return Window.dialogFrame ~= nil
end

return Ui