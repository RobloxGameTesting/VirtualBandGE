local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_SheetsShared = require(ReplicatedStorage:WaitForChild("VB_SheetsShared"))
local VB_Layout = require(ReplicatedStorage:WaitForChild("VB_Layout"))
local screen = require(ReplicatedStorage:WaitForChild("VB_AutoLayout")).screen
local SheetPlayer = require(script.Parent:WaitForChild("SheetPlayer"))
local SheetNotes = require(script.Parent:WaitForChild("SheetNotes"))
local new = VB_UI.new
local text = VB_UI.text
local tag = VB_UI.sheet.tag
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local LocalPlayer = Players.LocalPlayer

local SheetDock = {}
local v

local DeviceSafeInsets = Enum.ScreenInsets.DeviceSafeInsets

local function put(instance, attributeName, p)
	if instance:GetAttribute(attributeName) ~= p then
		instance:SetAttribute(attributeName, p)
		VB_UI.setButton(instance, { [attributeName] = p })
	end
end
local function topY(p) -- 4 equivalent calls inferred from this helper
	return GuiService:GetGuiInset().Y / p.UIScale.Scale + 6
end
local function wordCase(name) -- 1 equivalent call inferred from this helper
	return name:sub(1, 1):upper() .. name:sub(2):lower()
end

local screen2, v2, v3 = VB_UI.screen({ name = "VB_SheetsTransport", layer = 34, insets = DeviceSafeInsets })
local frame = new("Frame", v2, {
	Name = "Transport",
	bg = "Surface",
	radius = 12,
	line = "Line",
	Active = true,
	Visible = false,
	AnchorPoint = Vector2.new(0.5, 0),
})
local badge = VB_UI.badge(frame, "PREVIEW", "accent", "headphones", {
	Name = "Mode",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 0),
})
local frame2 = new("Frame", frame, { Name = "Info" })
local v4 = text(frame2, "", "strong", {
	Name = "Title",
	Position = fromOffset(0, 8),
	Size = UDim2.new(1, -104, 0, 22),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local v5 = text(frame2, "", "caption", {
	Name = "Time",
	tx = "Muted",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 8),
	Size = fromOffset(100, 22),
	TextXAlignment = Enum.TextXAlignment.Right,
})
local textButton = new("TextButton", frame2, {
	Name = "SeekArea",
	Position = fromOffset(0, 28),
	Size = UDim2.new(1, 0, 0, 28),
	Selectable = false,
})
textButton:SetAttribute("AccessibleName", "Position in the song")
local frame3 = new("Frame", textButton, {
	Name = "Progress",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = fromScale(0, 0.5),
	Size = UDim2.new(1, 0, 0, 6),
	bg = "Sunk",
	radius = "full",
})
local frame4 = new("Frame", frame3, { Size = fromScale(0, 1), bg = "Accent", radius = "full" })
local frame5 = new("Frame", frame3, {
	Name = "Knob",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = fromOffset(16, 16),
	bg = "Text",
	radius = "full",
})
local frame6 = new("Frame", frame, {
	Name = "Controls",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = fromOffset(0, 44),
	AutomaticSize = Enum.AutomaticSize.X,
})
VB_UI.list(frame6, 6, true)
local button = VB_UI.button(frame6, {
	name = "Loop",
	text = "A-B",
	label = "Loop a part",
	size = fromOffset(56, 44),
	props = { LayoutOrder = 0 },
})
local button2 = VB_UI.button(frame6, {
	name = "Speed",
	text = "1x",
	label = "Speed",
	size = fromOffset(56, 44),
	props = { LayoutOrder = 1 },
})
local iconButton = VB_UI.iconButton(frame6, "refresh", "Start again", nil, { props = { LayoutOrder = 2 } })
local iconButton2 = VB_UI.iconButton(frame6, "pause", "Pause", nil, { kind = "primary", props = { LayoutOrder = 3 } })
local iconButton3 = VB_UI.iconButton(frame6, "stop", "Stop", nil, { kind = "danger", props = { LayoutOrder = 4 } })

local v6 = {
	preview = { "AccentSoft", "Accent", "headphones", "PREVIEW" }, auto = { "Sunk", "Info", "play", "AUTO PLAY" },
	rec = { "BadBack", "Bad", "record", "REC" }, playing = { "Sunk", "Muted", "note", "PLAYING" },
}
local lastMode
local function setMode(mode)
	if lastMode == mode then return end
	lastMode = mode
	local playing = v6[mode] or v6.playing
	tag(badge, "Bg", playing[1])
	tag(badge.Icon, "Ic", playing[2])
	tag(badge.Label, "Tx", playing[2])
	VB_UI.setIcon(badge.Icon, playing[3])
	badge.Label.Text = playing[4]
	badge.Icon.ImageTransparency = 0
end

local v7, v8
function SheetDock.slot(p, p2)
	v7 = p
	v8 = p2
end

local lastValue = false
local lastValue2
local function layoutBar()
	local v9 = screen(screen2)
	local scale = v2.UIScale.Scale
	local v10 = lastValue
		and v7.AbsoluteSize.X
		/ (VB_UI.windows.VB_CommunitySheets and VB_UI.windows.VB_CommunitySheets.root.UIScale.Scale or 1)
		or math.min(560, v9.w / scale - 24)
	frame.Parent = lastValue and v7 or v2
	frame.Position = lastValue and fromScale(0.5, 0) or UDim2.new(0.5, 0, 0, topY(v2)) -- inferred equivalent call
	frame.Size = lastValue and UDim2.new(1, 0, 0, 58) or fromOffset(v10, 58)
	badge.Visible = v10 >= 470
	local total = 8
	for _, v11 in ipairs({ button, button2, iconButton, iconButton2, iconButton3 }) do
		if v11.Visible then total += v11.Size.X.Offset + 6 end
	end
	local v11 = if badge.Visible then (if lastValue2 == "rec" then 90 else 124) else 14
	frame2.Position, frame2.Size = fromOffset(v11, 0), UDim2.new(1, -v11 - total - 10, 1, 0)
end
v3(layoutBar)

local function shapeBar(kind) -- 1 equivalent call inferred from this helper
	local v9 = kind == "local" and v7 ~= nil
	if lastValue2 == kind and lastValue == v9 then return end
	lastValue2 = kind
	lastValue = v9
	local isLocal = kind == "local"
	local isLocal2 = kind == "local"
	local visible = kind ~= "rec"
	local visible2 = kind ~= "rec"
	button.Visible = isLocal
	button2.Visible = isLocal2
	iconButton.Visible = visible
	iconButton2.Visible = visible2
	local visible3 = kind ~= "rec"
	local isLocal3 = kind == "local"
	local isLocal4 = kind == "local"
	textButton.Visible = visible3
	textButton.Active = isLocal3
	frame5.Visible = isLocal4
	v4.Position = fromOffset(0, kind == "rec" and 18 or 8)
	v5.Position = UDim2.new(1, 0, 0, kind == "rec" and 18 or 8)
	layoutBar()
end

local v9
local function showPos(sec, dur, p)
	sec = math.clamp(sec, 0, math.max(0, dur))
	local v10 = dur > 0 and sec / dur or 0
	frame4.Size, frame5.Position = fromScale(v10, 1), fromScale(v10, 0.5)
	v5.Text = ("%s / %s"):format(VB_SheetsShared.fmtTime(sec), VB_SheetsShared.fmtTime(dur))
	put(iconButton2, "icon", p and "play" or "pause")
end

local function moveTo(x) -- 2 equivalent calls inferred from this helper
	local x2 = frame3.AbsoluteSize.X
	if not v9 or x2 <= 0 then return end
	v9.sec = math.clamp((x - frame3.AbsolutePosition.X) / x2, 0, 1) * v9.dur
	showPos(v9.sec, v9.dur, not v9.resume)
end
local function release() -- 2 equivalent calls inferred from this helper
	local v10 = v9
	if not v10 then return end
	v9 = nil
	frame5.Size = fromOffset(16, 16)
	if SheetPlayer.localSession() ~= v10.session then return end
	SheetPlayer.seekTo(v10.sec)
	if v10.resume then SheetPlayer.resume() end
end
textButton.InputBegan:Connect(function(input)
	if v9 or lastValue2 ~= "local" then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local localSession = SheetPlayer.localSession()
	local current = SheetPlayer.current()
	if not localSession or localSession.kind ~= "local" or not current then return end
	v9 = {
		input = input,
		session = localSession,
		sec = current.pos,
		dur = current.dur,
		resume = current.state == "run",
	}
	SheetPlayer.pause()
	frame5.Size = fromOffset(20, 20)
	moveTo(input.Position.X) -- inferred equivalent call
end)
local function mine(input, p) -- 2 equivalent calls inferred from this helper
	return v9
		and (
			input == v9.input
			or v9.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == p
		)
end
UserInputService.InputChanged:Connect(function(input)
	if mine(input, Enum.UserInputType.MouseMovement) then -- inferred equivalent call
		moveTo(input.Position.X) -- inferred equivalent call
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if mine(input, Enum.UserInputType.MouseButton1) then -- inferred equivalent call
		release() -- inferred equivalent call
	end
end)
UserInputService.WindowFocusReleased:Connect(release)

local screen3, v10, v11 = VB_UI.screen({ name = "VB_RecPill", layer = 35, insets = DeviceSafeInsets })
screen3.Enabled = false
local button3 = VB_UI.button(v10, {
	name = "RecPill",
	text = "REC 0:00",
	icon = "record",
	iconSize = 16,
	kind = "danger",
	size = fromOffset(122, 44),
	props = { AnchorPoint = Vector2.new(1, 0) },
})
button3:AddTag("VB_TopRightCorner")
local function placePill() -- 1 equivalent call inferred from this helper
	button3.Position = UDim2.new(1, -124, 0, math.max(4, (GuiService:GetGuiInset().Y - 44) / 2))
end
v11(placePill)
local icon = button3:FindFirstChild("Icon", true)
local function usePill() -- 1 equivalent call inferred from this helper
	return UserInputService.TouchEnabled and ReplicatedStorage:GetAttribute("VB_RecPillOff") ~= true
		or screen(screen3).touch
end

local screen4, parent, v12 = VB_UI.screen({ name = "VB_SheetsDock", layer = 34, insets = DeviceSafeInsets })
local frame7 = new("Frame", parent, { Name = "PlayAlong", bg = "Surface", radius = 12, Active = true, Visible = false })
local line = VB_UI.line(frame7, "Line", 1)
local v13 = text(frame7, "", "heading", {
	Name = "Keys",
	tx = "Accent",
	Size = UDim2.new(),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local v14 = text(frame7, "", "caption", {
	Name = "Next",
	tx = "Muted",
	Size = UDim2.new(),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local frame8 = new("Frame", frame7, { Name = "Progress", bg = "Sunk", radius = "full" })
local frame9 = new("Frame", frame8, { Size = fromScale(0, 1), bg = "Accent", radius = "full" })
local frame10 = new("Frame", frame7, { Name = "Buttons" })
VB_UI.list(frame10, 6, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
local v15 = {}
for i, v16 in ipairs({
	{ "timing", "Normal", "clock", 116 },
	{ "skip", "Skip", "next", 92 },
	{ "notes", "Notes", "sheets", 100 },
	{ "loop", "Loop", nil, 80 },
	{ "again", "Restart", "refresh", 112 },
	{ "stop", "Stop", "stop", 92, "danger" },
}) do
	v15[v16[1]] = VB_UI.button(frame10, {
		name = v16[1],
		text = v16[2],
		icon = v16[3],
		kind = v16[5],
		size = fromOffset(v16[4], 44),
		props = { LayoutOrder = i },
	})
end
local v16 = false
local visible = false
local v17 = 72
local iconButton4 = VB_UI.iconButton(frame7, "more", "More", nil, {
	kind = "quiet",
	props = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0) },
})
local function layoutTut()
	local v18 = screen(screen4)
	local scale = parent.UIScale.Scale
	local v19 = v18.w / scale
	visible = v18.touch and v18.w > v18.h
	iconButton4.Visible = visible
	if visible then
		frame7:AddTag("VB_TopRightCorner")
	else
		frame7:RemoveTag("VB_TopRightCorner")
	end
	local v20 = { notes = "sheets", timing = "clock", skip = "next", again = "refresh", stop = "stop" }
	if visible then
		local v21 = math.max(172, GuiService.TopbarInset.Min.X + 6)
		local clamped = math.clamp(v19 - v21 - 124, 120, 560)
		v17 = 46
		local vector2 = Vector2.new(1, 0)
		local udim = UDim2.new(1, -124, 0, math.max(0, (GuiService:GetGuiInset().Y - v17) / 2))
		frame7.AnchorPoint = vector2
		frame7.Position = udim
		frame7.Size = fromOffset(clamped, v17)
		v13.Position, v13.Size = fromOffset(12, 2), UDim2.new(1, -62, 0, 22)
		v14.Position, v14.Size = fromOffset(12, 22), UDim2.new(1, -62, 0, 16)
		frame8.Position, frame8.Size = UDim2.new(0, 10, 1, -5), UDim2.new(1, -20, 0, 3)
		local zero = Vector2.zero
		local udim2 = fromOffset(4, 1)
		local udim3 = UDim2.new(1, -52, 0, 44)
		frame10.AnchorPoint = zero
		frame10.Position = udim2
		frame10.Size = udim3
		for _, v22 in pairs(v15) do
			VB_UI.setButton(v22, { icon = "" })
			v22.Size = UDim2.new(1 / 6, -5, 0, 44)
		end
	else
		local v21 = v19 >= 880
		v17 = if v21 then 72 else 116
		frame7.AnchorPoint, frame7.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, topY(parent)) -- inferred equivalent call
		frame7.Size = fromOffset(math.min(900, v19 - 24), v17)
		local udim = v21 and UDim2.new(1, -658, 0, 26) or UDim2.new(1, -28, 0, 26)
		v13.Position = fromOffset(14, 7)
		v13.Size = udim
		v14.Position = fromOffset(14, 33)
		v14.Size = udim
		frame8.Position, frame8.Size = UDim2.new(0, 14, 1, -9), UDim2.new(1, -28, 0, 4)
		local vector2 = Vector2.new(1, 0)
		local udim2 = UDim2.new(1, -10, 0, if v21 then 10 else 58)
		local udim3 = UDim2.new(1, -20, 0, 44)
		frame10.AnchorPoint = vector2
		frame10.Position = udim2
		frame10.Size = udim3
		local v22 = { timing = 116, notes = 100, skip = 92, loop = 80, again = 112, stop = 92 }
		for k, v23 in pairs(v15) do
			VB_UI.setButton(v23, {
				icon = v21 and v20[k] or "",
			})
			v23.Size = v21 and fromOffset(v22[k], 44) or UDim2.new(1 / 6, -5, 0, 44)
		end
	end
	frame10.Visible = not visible or v16
	v13.Visible, v14.Visible = not frame10.Visible or not visible, not frame10.Visible or not visible
	put(iconButton4, "icon", v16 and "back" or "more")
end
v12(layoutTut)
iconButton4.Activated:Connect(function()
	v16 = not v16
	layoutTut()
end)
function SheetDock.collapse()
	if v16 then
		v16 = false
		layoutTut()
	end
end

local function refreshTutor(data)
	frame7.Visible = true
	local words = data.words or data.targets and table.concat(data.targets, " + ") or "lit key"
	local joined = data.upcoming and table.concat(data.upcoming, " + ")
	v13.Text = data.caps and "Press CAPS (" .. data.caps .. ")"
		or (if data.blocked then data.words and data.words:find("^Set TUNING") and data.words or "Out of range. Skip it" else (data.bad and data.message and "Try again:  " or "Play  ") .. words)
	tag(v13, "Tx", (data.blocked or data.bad and data.message) and "Bad" or "Accent")
	local formatted = ("%d / %d"):format(data.step, data.total)
	local v18 = { formatted }
	if joined then v18[#v18 + 1] = "next  " .. joined end
	if not visible then
		v18[#v18 + 1] = data.mistakes .. " missed"
		v18[#v18 + 1] = data.title ~= "" and data.title or nil
	end
	v14.Text = table.concat(v18, "   ·   ")
	frame9.Size = fromScale(data.total > 0 and (data.step - 1) / data.total or 0, 1)
	tag(line, "Ln", data.message and data.bad and "Bad" or "Line")
	put(v15.timing, "text", wordCase(data.window.name)) -- inferred equivalent call
end

local v18 = false
local frame11 = new("Frame", parent, {
	Name = "LoopRow",
	bg = "Surface",
	radius = 12,
	line = "Line",
	Active = true,
	Visible = false,
	ZIndex = 5,
	pad = { 4, 4 },
})
VB_UI.list(frame11, 6, true)
local v19 = {}
for i, v20 in ipairs({ { "a", "A" }, { "b", "B" }, { "on", "Loop: Off" }, { "clear", "Clear" } }) do
	v19[v20[1]] = VB_UI.button(frame11, {
		name = v20[1],
		text = v20[2],
		size = UDim2.new(0.25, -5, 0, 44),
		props = { LayoutOrder = i },
	})
end
local function mark(frame12) -- 2 equivalent calls inferred from this helper
	return new("Frame", frame12, {
		Name = "Loop",
		bg = "Good",
		BackgroundTransparency = 0.45,
		Visible = false,
		ZIndex = 2,
	})
end

local v20 = mark(frame8) -- inferred equivalent call
local v21 = mark(frame3) -- inferred equivalent call

frame5.ZIndex = 3
local function showMark(p, p2)
	p.Visible = p2 ~= nil and p2.from ~= nil
	if p.Visible then
		p.Position = UDim2.new(p2.from, 0, 0, -2)
		p.Size = UDim2.new(p2.to - p2.from, p2.to > p2.from and 0 or 4, 1, 4)
	end
end

local function showLoop(data, p)
	frame11.Visible = v18 and data ~= nil and p ~= nil
	if not frame11.Visible then return 0 end
	put(v19.a, "text", data.a)
	put(v19.b, "text", data.b)
	put(v19.on, "text", data.on and "Loop: On" or "Loop: Off")
	if p == "tut" then
		local anchorPoint = frame7.AnchorPoint
		frame11.Parent = parent
		frame11.AnchorPoint = anchorPoint
		frame11.Position = frame7.Position + fromOffset(0, v17 + 4)
		frame11.Size = fromOffset(frame7.Size.X.Offset, 52)
		return 56 * parent.UIScale.Scale
	else
		local vector2 = Vector2.new(0, if lastValue then 1 else 0)
		frame11.Parent = frame
		frame11.AnchorPoint = vector2
		frame11.Position = lastValue and fromOffset(0, -4) or UDim2.new(0, 0, 1, 4)
		frame11.Size = UDim2.new(1, 0, 0, 52)
		if lastValue then return 0 end
		return 56 * v2.UIScale.Scale
	end
end

function SheetDock.fillTop(instance, sheetId)
	VB_UI.clear(instance)
	if not instance:FindFirstChildOfClass("UIListLayout") then VB_UI.list(instance, 4) end
	local para = VB_UI.para(instance, "Loading the top 10...")
	task.spawn(function()
		local result = SheetPlayer.invoke({ action = "PlayTop", id = sheetId })
		if not para.Parent then return end
		if not result.ok then
			para.Text = result.message or "Could not load the top 10."
			return
		end
		if #result.list == 0 then
			para.Text = "No scores yet. Play along and be the first!"
			return
		end
		para:Destroy()
		for i, item in ipairs(result.list) do
			local frame12 = new("Frame", instance, {
				Name = "Rank" .. i,
				Size = UDim2.new(1, -8, 0, 34),
				LayoutOrder = i,
				bg = item.u == LocalPlayer.UserId and "AccentSoft" or "Raised",
				radius = 6,
			})
			text(frame12, tostring(i), "strong", {
				tx = "Muted",
				Position = fromOffset(10, 0),
				Size = UDim2.new(0, 26, 1, 0),
			})
			text(frame12, tostring(item.n or "?"), "strong", {
				Position = fromOffset(38, 0),
				Size = UDim2.new(1, -150, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			local v22 = text(frame12, item.g or "?", "strong", {
				Position = UDim2.new(1, -106, 0, 0),
				Size = UDim2.new(0, 24, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			local gradeColor = VB_SheetsShared.GRADE_COLORS[item.g]
			if gradeColor then v22.TextColor3 = gradeColor end
			text(frame12, tostring(item.p or 0) .. "%", "strong", {
				Position = UDim2.new(1, -76, 0, 0),
				Size = UDim2.new(0, 66, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
		end
	end)
end

local frame12 = new("Frame", parent, {
	Name = "PlayAlongResult",
	AnchorPoint = Vector2.one / 2,
	Position = fromScale(0.5, 0.52),
	Size = fromOffset(430, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	bg = "Surface",
	radius = 16,
	line = "Line",
	pad = { 18, 16 },
	Active = true,
	Visible = false,
})
VB_UI.shadow(frame12, 10, 30, 0.45)
VB_UI.list(frame12, 10)
local v22 = text(frame12, "", "heading", {
	LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, 24),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local frame13 = new("Frame", frame12, {
	Name = "Score",
	LayoutOrder = 2,
	Size = UDim2.new(1, 0, 0, 96),
})
local frame14 = new("Frame", frame13, { Size = fromOffset(96, 96), bg = "Sunk", radius = 12 })
local v23 = text(frame14, "", "huge", {
	Name = "Grade",
	Size = fromScale(1, 1),
	TextXAlignment = Enum.TextXAlignment.Center,
})
local v24 = text(frame13, "", "number", {
	Name = "Percent",
	Position = fromOffset(112, 2),
	Size = UDim2.new(1, -112, 0, 30),
})
local para = VB_UI.para(frame13, "", "body", {
	Name = "Stats",
	Position = fromOffset(112, 36),
	Size = UDim2.new(1, -112, 0, 60),
	AutomaticSize = Enum.AutomaticSize.None,
	TextYAlignment = Enum.TextYAlignment.Top,
})
local para2 = VB_UI.para(frame12, "", "strong", { Name = "Coins", LayoutOrder = 3 })
local para3 = VB_UI.para(frame12, "", "body", { Name = "Best", LayoutOrder = 4 })
local scroll = VB_UI.scroll(
	frame12,
	{ Name = "Top10", LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 190), Visible = false },
	4
)
local frame15 = new("Frame", frame12, {
	Name = "Buttons",
	LayoutOrder = 6,
	Size = UDim2.new(1, 0, 0, 46),
})
VB_UI.list(frame15, 8, true)
local function resButton(name, text2, kind, layoutOrder)
	return VB_UI.button(frame15, {
		name = name,
		text = text2,
		kind = kind,
		size = UDim2.new(1 / 3, -6, 1, 0),
		props = { LayoutOrder = layoutOrder },
	})
end
local v25 = resButton("Again", "Play again", "primary", 1)
local v26 = resButton("Top", "Top 10", nil, 2)
local v27 = resButton("Close", "Close", nil, 3)

local visible2 = false
local v28
local function showResult(data)
	frame12.Visible = true
	local result = data.result or { pending = true }
	v22.Text = data.title ~= "" and data.title or "Your recording"
	v26.Visible = data.sheetId ~= nil
	if data.sheetId ~= v28 then
		local sheetId = data.sheetId
		visible2 = false
		v28 = sheetId
	end
	local visible3 = not visible2
	local visible4 = not visible2
	scroll.Visible = visible2
	frame13.Visible = visible3
	para2.Visible = visible4
	put(v26, "text", visible2 and "Result" or "Top 10")
	v23.Text = result.grade or "..."
	if VB_SheetsShared.GRADE_COLORS[result.grade] then
		v23.TextColor3 = VB_SheetsShared.GRADE_COLORS[result.grade]
	end
	v24.Text = result.pct and ("%.1f%%"):format(result.pct * 100) or ""
	para.Text = ("Notes %d · Mistakes %d · Skipped %d\nOn rhythm %s · Best combo %d"):format(
		data.hits,
		data.mistakes,
		data.skipped,
		data.rhythm and data.rhythm .. "%" or "-",
		data.maxCombo or 0
	)
	local v29 = not result.pending and (result.coins or 0) > 0
	tag(para2, "Tx", v29 and "Coin" or "Muted")
	if result.pending then
		para2.Text = "Saving your result..."
	elseif v29 then
		para2.Text = ("+%d Greed Coins"):format(result.coins)
	elseif result.message and result.message ~= "OK" then
		para2.Text = result.message
	elseif not result.ranked then
		para2.Text = "Practice run: only other players' shared recordings pay coins."
	elseif result.alreadyPaid then
		para2.Text = "You already earned coins from this song today."
	elseif result.capped then
		para2.Text = ("You reached today's Play Along coins (%d). Come back tomorrow!"):format(VB_SheetsShared.PLAY.DAILY_CAP)
	else
		para2.Text = "Get a C or better (and don't skip half the song) to earn coins."
	end
	para3.Text = result.newBest
		and "New best!" .. (result.rank and ("   #%d in the top 10"):format(result.rank) or "")
		or type(result.best) == "table"
		and ("Your best: %s · %s%%"):format(tostring(result.best.g), tostring(result.best.p))
		or ""
	para3.Visible = not visible2 and para3.Text ~= ""
	tag(para3, "Tx", result.newBest and "Accent" or "Muted")
end
v25.Activated:Connect(function()
	visible2 = false
	SheetPlayer.control("restart")
end)
v27.Activated:Connect(function()
	visible2 = false
	frame12.Visible = false
	SheetPlayer.control("stop")
end)
v26.Activated:Connect(function()
	local tutorial = SheetPlayer.tutorial()
	if not (tutorial and tutorial.sheetId) then return end
	visible2 = not visible2
	if visible2 then SheetDock.fillTop(scroll, tutorial.sheetId) end
	showResult(tutorial)
end)

local v29 = GuiService:GetGuiInset().Y
function SheetDock.refresh()
	local y = GuiService:GetGuiInset().Y
	if y ~= v29 then
		v29 = y
		layoutBar()
		placePill() -- inferred equivalent call
		layoutTut()
	end
	local recorder = v.recorder
	if v9 and SheetPlayer.localSession() ~= v9.session then
		release() -- inferred equivalent call
	end
	local current = SheetPlayer.current()
	local tutorial = SheetPlayer.tutorial()
	local enabled = recorder.on and usePill() -- inferred equivalent call
	local flag = false
	if not (tutorial and tutorial.done) then frame12.Visible = false end
	frame7.Visible = false
	if recorder.on then
		local v30 = recorder.t0 and os.clock() - recorder.t0 or 0
		if enabled then
			put(button3, "text", "REC " .. VB_SheetsShared.fmtTime(v30))
		else
			flag = true
			shapeBar("rec") -- inferred equivalent call
			setMode("rec")
			v4.Text = recorder.t0 and "Recording" or "Recording: play now"
			v5.Text = ("%s · %d note%s"):format(
				VB_SheetsShared.fmtTime(v30),
				#recorder.events,
				#recorder.events == 1 and "" or "s"
			)
		end
	elseif tutorial and tutorial.done then
		showResult(tutorial)
	elseif tutorial then
		refreshTutor(tutorial)
	elseif current then
		flag = true
		shapeBar(current.kind)
		setMode((current.mode == "preview" or current.mode == "auto") and current.mode or "playing")
		v4.Text = current.title and current.title ~= "" and current.title or "Recording"
		showPos(
			v9 and v9.sec or current.pos,
			current.dur or 0,
			v9 and not v9.resume or not v9 and current.state == "pause"
		)
		put(button2, "text", tostring(current.speed) .. "x")
	end
	frame.Visible = flag
	if v8 then v8(flag and lastValue) end
	screen3.Enabled = enabled
	local v30 = SheetPlayer.loopInfo()
	if not SheetPlayer.localSession() then v18 = false end
	local isLocal = flag and not recorder.on and current ~= nil and current.kind == "local"
	showMark(v20, frame7.Visible and v30 or nil)
	showMark(v21, isLocal and v30 or nil)
	local v31 = showLoop(v30, frame7.Visible and "tut" or isLocal and "bar" or nil)

	local v32 = 0
	if frame7.Visible then
		v32 = if visible then 0 else (v17 + 12) * parent.UIScale.Scale
	elseif flag and not lastValue then
		v32 = 70 * v2.UIScale.Scale
	end
	VB_Layout.setTopReserve("sheets", v32 + v31)
end

function SheetNotes.anchor(p)
	local v30 = if frame11.Visible and frame11.Parent ~= frame then 56 else 0
	if frame7.Visible and not visible then
		return (topY(parent) + v17 + 6 + v30) * parent.UIScale.Scale / p -- inferred equivalent call
	end
	if frame.Visible and not lastValue then
		return (topY(v2) + 58 + 6 + (frame11.Visible and 56 or 0)) * v2.UIScale.Scale / p -- inferred equivalent call
	end
	return (GuiService:GetGuiInset().Y + 4) / p + v30
end

function SheetDock.start(p)
	v = p
	SheetPlayer.onChange = SheetDock.refresh
	local function stop()
		if v.recorder.on then
			v.stopRecording()
		else
			SheetPlayer.control("stop")
		end
		SheetDock.refresh()
	end
	iconButton3.Activated:Connect(stop)
	button3.Activated:Connect(function()
		if v.recorder.on then v.stopRecording() end
		SheetDock.refresh()
	end)
	iconButton.Activated:Connect(function() SheetPlayer.control("restart") end)
	iconButton2.Activated:Connect(function()
		local current = SheetPlayer.current()
		if current then SheetPlayer.control(current.state == "pause" and "resume" or "pause") end
	end)
	button2.Activated:Connect(function()
		local current = SheetPlayer.current()
		if not current or current.kind ~= "local" then return end
		SheetPlayer.setSpeed(SheetPlayer.SPEEDS[(table.find(SheetPlayer.SPEEDS, current.speed) or 1) % #SheetPlayer.SPEEDS + 1])
		SheetDock.refresh()
	end)
	v15.timing.Activated:Connect(function() SheetPlayer.cycleWindow() end)
	v15.notes.Activated:Connect(function() SheetNotes.toggle() end)
	v15.skip.Activated:Connect(function() SheetPlayer.skipStep() end)
	local function openLoop()
		v18 = not v18
		SheetDock.refresh()
	end
	v15.loop.Activated:Connect(openLoop)
	button.Activated:Connect(openLoop)
	v19.a.Activated:Connect(function()
		SheetPlayer.loopSet("a")
		SheetDock.refresh()
	end)
	v19.b.Activated:Connect(function()
		SheetPlayer.loopSet("b")
		SheetDock.refresh()
	end)
	v19.on.Activated:Connect(function()
		SheetPlayer.loopToggle()
		SheetDock.refresh()
	end)
	v19.clear.Activated:Connect(function()
		SheetPlayer.loopClear()
		SheetDock.refresh()
	end)
	v15.again.Activated:Connect(function() SheetPlayer.control("restart") end)
	v15.stop.Activated:Connect(function()
		SheetPlayer.control("stop")
		SheetDock.refresh()
	end)
	task.spawn(function()
		local count = 0
		while true do
			task.wait(0.25)
			count += 1
			if v.recorder.on and SheetPlayer.heldInstrument() ~= v.recorder.inst then
				v.stopRecording("Recording stopped because you put the instrument away.")
			end
			if v.recorder.on or frame.Visible or frame7.Visible or frame12.Visible or SheetPlayer.current() then
				SheetDock.refresh()
			end
			if v.recorder.on and count % 2 == 0 then
				local v30 = screen3.Enabled and icon or badge.Icon
				if not VB_UI.motion.reduced() then
					VB_UI.motion.to(v30, 0.4, {
						ImageTransparency = if count % 4 == 0 then 0.75 else 0,
					})
				end
			end
		end
	end)
end
return SheetDock