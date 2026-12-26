local Config = require(script.Parent.Config)
local Core = require(script.Parent.Core)
local Sheet = require(script.Parent.Sheet)
local Motion = require(script.Parent.Motion)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local Data = {}

function Data.card(parent, options)
	options = options or {}
	local core = Core.new(options.on and "TextButton" or "Frame", nil, {
		Name = options.name or "Card",
		Size = options.size or fromScale(1, 1),
		bg = "Raised",
		radius = Config.RADIUS.card,
	})
	Core.line(core, "LineSoft", 1)
	for k, v in pairs(options.props or {}) do
		core[k] = v
	end
	if options.on then
		core:SetAttribute("AccessibleName", options.label or "")
		require(game.ReplicatedStorage.VB_ReactiveUI).bind(
			core,
			function(_, p, p2) Sheet.tag(core, "Bg", p2 and "Sunk" or p and "RaisedHi" or "Raised") end
		)
		core.Activated:Connect(function() options.on(core) end)
	end
	core.Parent = parent
	if options.selected then Data.selectCard(core, true) end
	return core
end
function Data.selectCard(instance, p)
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")
	uiStroke.Thickness = if p then 3 else 1
	Sheet.tag(uiStroke, "Ln", p and "Accent" or "LineSoft")
	instance:SetAttribute("Selected", p or nil)
end

local v = {
	good = { "GoodBack", "Good" },
	bad = { "BadBack", "Bad" },
	info = { "Sunk", "Info" },
	accent = { "AccentSoft", "Accent" },
	muted = { "Sunk", "Muted" },
}
function Data.badge(parent, p, key, value, options)
	local muted = v[key] or v.muted
	local frame = Core.new("Frame", nil, {
		Name = "Badge",
		Size = fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		bg = muted[1],
		radius = "full",
		pad = { 9, 0 },
	})
	Core.list(frame, 5, true)
	local icon = Core.icon(frame, value or "", 14, muted[2], { LayoutOrder = 1 })
	local text = Core.text(frame, p, "caption", { Name = "Label", tx = muted[2], LayoutOrder = 2 })
	text.FontFace = Core.font("body", "Bold")
	local v2 = Config.RARITY[key]
	if v2 then
		text.TextColor3 = v2
		icon.ImageColor3 = v2
	end
	for k, v3 in pairs(options or {}) do
		frame[k] = v3
	end
	frame.Parent = parent
	return frame
end

function Data.commas(p)
	local v2 = tostring(math.floor(p))

	while true do
		local replaced, count = v2:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		v2 = replaced
		if count == 0 then return v2 end
	end
end
function Data.coins(parent, value, value2, options)
	local frame = Core.new("Frame", nil, {
		Name = "Coins",
		Size = fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	Core.list(frame, 6, true)
	Core.icon(frame, "coin", 20, "Coin", { LayoutOrder = 1 })
	local text = Core.text(frame, "", value2 or "strong", { Name = "Label", LayoutOrder = 2 })
	local v2 = value or 0
	local function set(value3, value4) -- 1 equivalent call inferred from this helper
		if value4 or Motion.reduced() or math.abs(value3 - v2) < 2 then
			v2 = value3
			text.Text = Data.commas(value3)
			return
		end
		local v3 = v2
		local total = 0
		Motion.follow(frame, function(p): boolean
			total += p / 0.5
			local v4 = 1 - (1 - math.min(total, 1)) ^ 2
			v2 = total >= 1 and value3 or v3 + (value3 - v3) * v4
			text.Text = Data.commas(v2)
			return total >= 1
		end)
	end

	set(v2, true) -- inferred equivalent call

	for k, v3 in pairs(options or {}) do
		frame[k] = v3
	end
	frame.Parent = parent
	return frame, set
end

function Data.progress(p, value, options)
	local frame = Core.new("Frame", p, {
		Name = "Progress",
		Size = UDim2.new(1, 0, 0, 10),
		bg = "Sunk",
		radius = "full",
		line = "LineSoft",
	})
	for k, v2 in pairs(options or {}) do
		frame[k] = v2
	end
	local frame2 = Core.new("Frame", frame, {
		Size = fromScale(math.clamp(value, 0, 1), 1),
		bg = "Accent",
		radius = "full",
	})
	return function(value2, p2)
		Motion.to(frame2, 0.3, {
			Size = fromScale(math.clamp(value2, 0, 1), 1),
		})
		if p2 then Sheet.tag(frame2, "Bg", p2) end
	end, frame
end

function Data.empty(p, p2, p3, p4)
	local box = Core.box(p, { Name = "Empty", pad = { 24, 32 } })
	Core.list(box, 6, false, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	Core.icon(box, p2, 44, "Muted", { LayoutOrder = 1 })
	Core.text(box, p3, "heading", { LayoutOrder = 2 })
	if p4 then
		Core.para(box, p4, "body", { LayoutOrder = 3, TextXAlignment = Enum.TextXAlignment.Center })
	end
	return box
end
return Data