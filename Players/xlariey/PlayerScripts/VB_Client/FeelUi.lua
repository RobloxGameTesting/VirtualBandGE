local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local State = require(script.Parent.State)
local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local UiKit = require(script.Parent.UiKit)
local Theme = require(script.Parent.Theme)
local Audio = require(script.Parent.Audio)
local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))

local FeelUi = {}

FeelUi.LEGATO_NAMES = {
	[0] = "OFF",
	[1] = "HAMMER-ON",
	[2] = "SLIDE",
}

local function noiseReady(key): boolean -- 1 equivalent call inferred from this helper
	local noise = VB_Shared.NOISE or {}
	if key then return #(noise[key] or {}) > 0 end
	for _, v in pairs(noise) do
		if #v > 0 then return true end
	end
	return false
end

local function corner(parent, offset) -- 4 equivalent calls inferred from this helper
	local uiCorner = Instance.new("UICorner", parent)
	uiCorner.CornerRadius = UDim.new(0, offset)
end

local function capText(button, maxTextSize) -- 5 equivalent calls inferred from this helper
	local uiTextSizeConstraint = button.mainLabel and button.mainLabel:FindFirstChildOfClass("UITextSizeConstraint")
	if uiTextSizeConstraint then uiTextSizeConstraint.MaxTextSize = maxTextSize end
	return button
end
local function plainText(parent, text, maxTextSize, p, zIndex)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.FontFace = VB_UI.font("body", p and "Bold" or "Medium")
	textLabel.TextScaled = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.ZIndex = zIndex
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = maxTextSize
	uiTextSizeConstraint.MinTextSize = 9
	uiTextSizeConstraint.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

function FeelUi.build(data)
	local v = {}
	local function refresh() -- 2 equivalent calls inferred from this helper
		for _, v2 in ipairs(v) do
			v2()
		end
	end
	local v2 = {}
	local function paint() -- 1 equivalent call inferred from this helper
		local skin = Theme.skin()
		for _, v3 in ipairs(v2) do
			v3(skin)
		end
	end

	local playingFeel = UiKit.newModal(data.gui, "PLAYING FEEL")
	playingFeel.Name = "PlayingFeel"
	playingFeel.Position, playingFeel.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.88)
	for _, uiSizeConstraint in ipairs(playingFeel:GetChildren()) do
		if uiSizeConstraint:IsA("UISizeConstraint") then
			local vector2 = Vector2.new(520, 520)
			local vector2_2 = Vector2.new(280, 220)
			uiSizeConstraint.MaxSize = vector2
			uiSizeConstraint.MinSize = vector2_2
		end
	end
	local feelList = Instance.new("ScrollingFrame")
	feelList.Name = "FeelList"
	feelList.Position, feelList.Size = UDim2.fromOffset(10, 48), UDim2.new(1, -20, 1, -58)
	feelList.BackgroundTransparency = 1
	feelList.BorderSizePixel = 0
	feelList.ScrollBarThickness = 4
	feelList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	feelList.CanvasSize = UDim2.new()
	feelList.ZIndex = 31
	feelList.Parent = playingFeel
	local uiPadding = Instance.new("UIPadding")
	local udim = UDim.new(0, 2)
	local udim2 = UDim.new(0, 10)
	local udim3 = UDim.new(0, 2)
	local udim4 = UDim.new(0, 8)
	uiPadding.PaddingLeft = udim
	uiPadding.PaddingRight = udim2
	uiPadding.PaddingTop = udim3
	uiPadding.PaddingBottom = udim4
	uiPadding.Parent = feelList
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.Padding = UDim.new(0, 6)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = feelList

	local feelTooltip = Instance.new("Frame")
	feelTooltip.Name = "FeelTooltip"
	feelTooltip.Size = UDim2.fromOffset(270, 0)
	feelTooltip.AutomaticSize = Enum.AutomaticSize.Y
	feelTooltip.BorderSizePixel = 0
	feelTooltip.Visible = false
	feelTooltip.ZIndex = 80
	feelTooltip.Parent = data.gui
	corner(feelTooltip, 8) -- inferred equivalent call

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 1.5
	uiStroke.Parent = feelTooltip
	local uiPadding2 = Instance.new("UIPadding")
	local udim5 = UDim.new(0, 12)
	local udim6 = UDim.new(0, 12)
	local udim7 = UDim.new(0, 9)
	local udim8 = UDim.new(0, 10)
	uiPadding2.PaddingLeft = udim5
	uiPadding2.PaddingRight = udim6
	uiPadding2.PaddingTop = udim7
	uiPadding2.PaddingBottom = udim8
	uiPadding2.Parent = feelTooltip
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.new(1, 0, 0, 0)
	textLabel.AutomaticSize = Enum.AutomaticSize.Y
	textLabel.FontFace = VB_UI.font("body", "Medium")
	textLabel.TextSize = 15
	textLabel.LineHeight = 1.15
	textLabel.TextWrapped = true
	textLabel.RichText = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Top
	textLabel.ZIndex = 81
	textLabel.Parent = feelTooltip
	v2[#v2 + 1] = function(data2)
		feelTooltip.BackgroundColor3 = data2.popupBg:Lerp(Color3.new(0, 0, 0), 0.45)
		uiStroke.Color = data2.accent
		textLabel.TextColor3 = data2.text
	end
	local v3
	local function hideTip() -- 3 equivalent calls inferred from this helper
		feelTooltip.Visible = false
		v3 = nil
	end
	local function showTip(info, text)
		v3 = info
		textLabel.Text = text
		feelTooltip.Visible = true

		local absolutePosition = info.AbsolutePosition
		local absoluteSize = info.AbsoluteSize
		local absoluteSize2 = data.gui.AbsoluteSize
		local x = math.clamp(absolutePosition.X, 8, math.max(8, absoluteSize2.X - 270 - 8))
		local y = feelTooltip.AbsoluteSize.Y
		local v4 = absolutePosition.Y + absoluteSize.Y + 6
		if v4 + y > absoluteSize2.Y - 8 then v4 = absolutePosition.Y - y - 6 end
		feelTooltip.Position = UDim2.fromOffset(x, math.max(8, v4))
	end
	playingFeel:GetPropertyChangedSignal("Visible"):Connect(function()
		if not playingFeel.Visible then
			hideTip() -- inferred equivalent call
		end
	end)
	feelList:GetPropertyChangedSignal("CanvasPosition"):Connect(hideTip)

	local count = 0
	local function heading(text)
		count += 1
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, 0, 0, count == 1 and 24 or 34)
		frame.LayoutOrder = count
		frame.ZIndex = 32
		frame.Parent = feelList
		local parent = plainText(frame, text, 16, true, 33)
		parent.Position, parent.Size = UDim2.new(0, 4, 1, -20), UDim2.new(1, -8, 0, 16)
		local frame2 = Instance.new("Frame")
		frame2.BorderSizePixel = 0
		frame2.AnchorPoint = Vector2.new(0, 1)
		frame2.Position, frame2.Size = UDim2.new(0, 4, 1, 0), UDim2.new(1, -8, 0, 1)
		frame2.ZIndex = 33
		frame2.Parent = frame
		v2[#v2 + 1] = function(p)
			parent.TextColor3 = p.hint
			frame2.BackgroundColor3 = p.popupLine
			frame2.BackgroundTransparency = 0.6
		end
	end

	local function card(text, text2, p, value)
		local v4 = if value then 0 else p
		local v5 = value or 0
		count += 1
		local card2 = Instance.new("Frame")
		card2.Name = "Card"
		card2.Size = UDim2.new(1, 0, 0, 58)
		card2.BorderSizePixel = 0
		card2.LayoutOrder = count
		card2.ZIndex = 32
		card2.Parent = feelList
		corner(card2, 10) -- inferred equivalent call

		local uiStroke2 = Instance.new("UIStroke")
		uiStroke2.Thickness = 1
		uiStroke2.Transparency = 0.7
		uiStroke2.Parent = card2

		local info = Instance.new("TextButton")
		info.Name = "Info"
		info.Text = ""
		info.AutoButtonColor = false
		info.BackgroundTransparency = 1
		info.Position, info.Size = UDim2.fromOffset(0, 0), UDim2.new(1 - v5, -(v4 + 16), 1, 0)
		info.ZIndex = 33
		info.Parent = card2
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0, 0.5)
		frame.Position, frame.Size = UDim2.new(0, 12, 0.5, 0), UDim2.fromOffset(18, 18)
		frame.BackgroundTransparency = 1
		frame.ZIndex = 34
		frame.Parent = info
		corner(frame, 9) -- inferred equivalent call

		local uiStroke3 = Instance.new("UIStroke")
		uiStroke3.Thickness = 1.5
		uiStroke3.Parent = frame
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.BackgroundTransparency = 1
		textLabel2.Size = UDim2.fromScale(1, 1)
		textLabel2.FontFace = VB_UI.font("body", "Bold")
		textLabel2.Text = "i"
		textLabel2.TextSize = 14
		textLabel2.ZIndex = 35
		textLabel2.Parent = frame
		local parent = plainText(info, text, 16, true, 34)
		parent.Position, parent.Size = UDim2.new(0, 38, 0, 0), UDim2.new(1, -42, 1, 0)

		local v6 = false
		local function look(data2)
			card2.BackgroundColor3 = data2.popupBg:Lerp(Color3.new(1, 1, 1), v6 and 0.09 or 0.05)
			uiStroke2.Color = data2.popupLine
			parent.TextColor3 = data2.text
			uiStroke3.Color = v6 and data2.accent or data2.hint
			textLabel2.TextColor3 = v6 and data2.accent or data2.hint
		end
		v2[#v2 + 1] = look
		info.MouseEnter:Connect(function()
			v6 = true
			look(Theme.skin())
			showTip(info, text2)
		end)
		info.MouseLeave:Connect(function()
			v6 = false
			look(Theme.skin())
			if v3 == info then
				hideTip() -- inferred equivalent call
			end
		end)
		info.Activated:Connect(function()
			if v3 == info and feelTooltip.Visible and UserInputService.TouchEnabled then
				hideTip() -- inferred equivalent call
			else
				showTip(info, text2)
			end
		end)

		local frame2 = Instance.new("Frame")
		frame2.BackgroundTransparency = 1
		frame2.AnchorPoint = Vector2.new(1, 0.5)
		frame2.Position, frame2.Size = UDim2.new(1, -8, 0.5, 0), UDim2.new(v5, v4, 0, 44)
		frame2.ZIndex = 33
		frame2.Parent = card2
		return card2, frame2
	end

	local function choices(text, key, list, p, text2)
		local count2 = #list
		local _, parent = card(text, text2, nil, 0.56)
		local buttons = {}
		for i, item in ipairs(list) do
			local button = UiKit.button({
				parent = parent, text = item, pos = UDim2.new((i - 1) / count2, i > 1 and 2 or 0, 0, 0),
				size = UDim2.new(1 / count2, -2, 1, 0),
				z = 34,
				radius = 8,
			})
			capText(button, 15) -- inferred equivalent call

			button.btn.Activated:Connect(function() State.setFeel(key, p[i]) end)
			buttons[i] = button
		end
		v[#v + 1] = function()
			for i, v4 in ipairs(buttons) do
				v4.setOn(State.feel[key] == p[i])
			end
		end
	end

	local function stepper(p, key, p2, min, max, fn, p3, value)
		local _, parent = card(p, p3, 148 + (value or 0))
		local button = UiKit.button({
			parent = parent,
			text = "-",
			anchor = Vector2.new(1, 0),
			pos = UDim2.new(1, -112, 0, 0),
			size = UDim2.fromOffset(36, 44),
			z = 34,
			radius = 8,
		})
		capText(button, 22) -- inferred equivalent call
		local button2 = UiKit.button({
			parent = parent,
			text = "+",
			anchor = Vector2.new(1, 0),
			pos = UDim2.new(1, 0, 0, 0),
			size = UDim2.fromOffset(36, 44),
			z = 34,
			radius = 8,
		})
		capText(button2, 22) -- inferred equivalent call
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(1, 0)
		frame.Position, frame.Size = UDim2.new(1, -40, 0, 0), UDim2.fromOffset(68, 44)
		frame.BorderSizePixel = 0
		frame.ZIndex = 34
		frame.Parent = parent
		corner(frame, 8) -- inferred equivalent call

		local parent2 = plainText(frame, "", 15, true, 35)
		parent2.Size = UDim2.fromScale(1, 1)
		parent2.TextXAlignment = Enum.TextXAlignment.Center
		v2[#v2 + 1] = function(p4)
			frame.BackgroundColor3 = p4.popupBg:Lerp(Color3.new(0, 0, 0), 0.35)
			parent2.TextColor3 = p4.text
		end
		local function move(p4) -- 2 equivalent calls inferred from this helper
			local clamped = math.clamp((State.feel[key] or min) + p4, min, max)
			State.setFeel(key, math.floor(clamped * 100 + 0.5) / 100)
		end
		button.btn.Activated:Connect(function()
			move(-p2) -- inferred equivalent call
		end)
		button2.btn.Activated:Connect(function()
			move(p2) -- inferred equivalent call
		end)
		v[#v + 1] = function() parent2.Text = fn(State.feel[key]) end
		return parent
	end

	local function toggle(p, key, p2)
		local _, parent = card(p, p2, 76)
		local button = UiKit.button({ parent = parent, text = "OFF", size = UDim2.fromScale(1, 1), z = 34, radius = 8 })
		capText(button, 15) -- inferred equivalent call
		button.btn.Activated:Connect(function() State.setFeel(key, not State.feel[key]) end)
		v[#v + 1] = function()
			button.setOn(State.feel[key] == true)
			button.setText(State.feel[key] and "ON" or "OFF")
		end
	end
	local function fn(value): string
		return string.format("%d%%", math.floor((value or 0) * 100 + 0.5))
	end

	heading("TECHNIQUES")
	choices(
		"Fast notes, same string",
		"legato",
		{ "PICK", "HAMMER", "SLIDE" },
		{ 0, 1, 2 },
		[[
<b>Quick notes on the same string</b> (inside the legato window):
<b>PICK</b> - every note is picked.
<b>HAMMER</b> - smooth hammer-on / pull-off, no pick attack.
<b>SLIDE</b> - the ringing note slides to the new fret (up to 7 frets).
The LEGATO button on the guitar screen switches this too.]]
	)
	stepper(
		"Legato window",
		"gap",
		20,
		80,
		250,
		function(p): string return tostring(p) .. " ms" end,
		[[
<b>How fast the next note must come</b> to count as a hammer-on or slide.
Higher = easier to trigger. 160 ms is a good start.
Notes on another string, or the same fret again, are always picked.]]
	)
	choices(
		"Palm mute",
		"mute",
		{ "HALF", "FULL", "DEAD" },
		{ 1, 2, 3 },
		[[
<b>How hard SPACE mutes the strings.</b>
<b>HALF</b> - light mute, the note still rings.
<b>FULL</b> - the classic chug.
<b>DEAD</b> - a short click with no pitch.]]
	)
	toggle(
		"Pinch squeal on ALT",
		"pinch",
		"<b>ON</b> - holding ALT on DISTORTION, OVERDRIVE or LEAD SPICY plays a squealing pinch harmonic. On the <b>bass</b>, ALT plays a hard dig-in accent.\n<b>OFF</b> - ALT plays the soft harmonic."
	)

	choices(
		"Bass style",
		"bstyle",
		{ "FINGER", "SLAP", "TAP" },
		{ 0, 1, 2 },
		[[
<b>How you play the bass</b> (bass only):
<b>FINGER</b> - normal fingerstyle.
<b>SLAP</b> - the thumb slaps the low strings (E, A, low B), the fingers pop the high ones (D, G, high C). Hold SPACE for the dead slap / pop ghost notes.
<b>TAP</b> - tapped notes.]]
	)

	heading("GUITAR NOISES")
	stepper(
		"Finger release",
		"rel",
		0.1,
		0,
		1,
		fn,
		"<b>Finger release</b>\nA small squeak when you let go of a held note. 0% = off."
	)

	local parent = stepper(
		"Pick scrape",
		"scr",
		0.1,
		0,
		1,
		fn,
		"<b>Pick scrape</b>\nThe pick sliding down the strings. Press TRY to hear it. 0% = off.",
		62
	)
	local button = UiKit.button({
		parent = parent,
		text = "TRY",
		pos = UDim2.fromOffset(0, 0),
		size = UDim2.fromOffset(56, 44),
		z = 34,
		radius = 8,
	})
	capText(button, 15) -- inferred equivalent call
	button.btn.Activated:Connect(function() Audio.scrape() end)

	stepper(
		"Strum noise",
		"str",
		0.1,
		0,
		1,
		fn,
		"<b>Strum noise</b>\nThe pick brushing the strings when you strum 3 or more at once. 0% = off."
	)
	if noiseReady("vibrato") then -- inferred equivalent call
		stepper(
			"Vibrato noise",
			"vib",
			0.1,
			0,
			1,
			fn,
			"<b>Vibrato noise</b>\nString rub when you use vibrato (CTRL). 0% = off."
		)
	end
	stepper(
		"Muted scratch",
		"sct",
		0.1,
		0,
		1,
		fn,
		"<b>Muted scratch</b>\nThe scratchy chug when you strum while holding SPACE. 0% = off."
	)

	heading("STRUM")
	stepper(
		"Human feel",
		"human",
		0.1,
		0,
		1,
		fn,
		"<b>Human feel</b> (strum mode)\nThe strings of a chord sound a tiny bit apart, like a real hand. 0% = perfectly together."
	)
	toggle("New chord stops old one", "chordStop", [[
<b>ON</b> - a new strum cuts off the chord that is still ringing (tighter rhythm).
<b>OFF</b> - chords ring into each other.
A quick tap of SPACE also stops a ringing chord.]])
	paint() -- inferred equivalent call

	Theme.bind(paint)

	if data.settingsList then
		VB_UI.button(data.settingsList, {
			name = "FeelRow",
			text = "Playing feel",
			icon = "hand",
			size = UDim2.new(1, 0, 0, 48),
			props = { LayoutOrder = 53 },
			on = function()
				if data.closeWindows then data.closeWindows(playingFeel) end
				refresh() -- inferred equivalent call

				playingFeel.Visible = true
			end,
		})
	end

	local button2
	if data.bottomBar then
		button2 = UiKit.button({
			parent = data.bottomBar, name = "Legato", text = "LEGATO", hint = "off",
			pos = UDim2.new(0.76, 0, 0, 0), size = UDim2.new(0.24, 0, 1, -3),
			z = 2,
		})
		local inst
		for _, label in ipairs(button2.labels) do
			if label.hint then inst = label.inst end
		end
		button2.btn.Activated:Connect(function()
			State.setFeel("legato", ((State.feel.legato or 0) + 1) % 3)
		end)
		v[#v + 1] = function()
			local legato = State.feel.legato or 0
			button2.setOn(legato > 0)
			if inst then
				inst.Text = legato == 0 and "off" or legato == 1 and "hammer-on" or "slide"
			end
		end
	end

	refresh() -- inferred equivalent call

	return { win = playingFeel, legatoBtn = button2, refresh = refresh }
end

return FeelUi