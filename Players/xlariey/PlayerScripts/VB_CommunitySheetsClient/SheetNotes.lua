local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_Layout = require(ReplicatedStorage:WaitForChild("VB_Layout"))
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local VB_SheetsShared = require(ReplicatedStorage:WaitForChild("VB_SheetsShared"))
local SheetPlayer = require(script.Parent:WaitForChild("SheetPlayer"))
local State = require(script.Parent.Parent:WaitForChild("VB_Client"):WaitForChild("State"))
local Play = require(script.Parent.Parent:WaitForChild("VB_Client"):WaitForChild("Play"))
local new = VB_UI.new
local text = VB_UI.text
local tag = VB_UI.tag
local fromOffset = UDim2.fromOffset

local SheetNotes = { hidden = false }

local v = { 0.5, 0.75, 1 }
local v2 = { "CYM", "RIDE", "HAT", "TOM", "SNR", "KICK" }

local screen, v3, v4, frame, v5, v6, frame2, textButton, frame3, v7
local valuesByKey = {}
local v8 = ({})
local v9 = ({})
local v10, v11
local v12 = ""
local v13 = 1
local v14 = 1
local v15
local v16 = {}
local v17 = false
local v18 = 3
local t0
local v19 = UserInputService.KeyboardEnabled
local v20
local v21 = {}
local v22 = { lane = 17, now = 26, tech = 14, col = 46, side = 34, h = 152, count = 12 }

local function view(item) -- 2 equivalent calls inferred from this helper
	local v23 = item.a .. "|" .. item.b .. "|" .. (item.bend or 0)
	local v24 = v16[v23]
	if not v24 then
		v24 = SheetPlayer.noteView(v10, item)
		v16[v23] = v24
	end
	return v24
end

local v23 = false
local function drawNeck()
	if not v23 then return end
	local v24 = {}
	local v25 = -1
	local lastText
	for i = v13, math.min(#v11, v13 + 11) do
		local text2 = ""
		for _, item in ipairs(v11[i].items) do
			text2 ..= item.a .. "|" .. item.b .. ","
		end
		if text2 == lastText then
			v24[#v24].times += 1
		else
			v25 += 1
			if v25 > 3 then
				break
			end
			local v26 = {
				times = 1,
				lit = v25 == 0 and SheetPlayer.now() ~= nil,
			}
			for _, item in ipairs(v11[i].items) do
				local v27 = view(item) -- inferred equivalent call
				if v27.fret then v26[#v26 + 1] = v27 end
			end
			v24[#v24 + 1] = v26
		end
		lastText = text2
	end
	State.hook("tabNext", v24)
end
local function draw()
	if not v10 then return end
	drawNeck()
	if not frame.Visible then return end
	local count = #v11
	v13 = math.clamp(v13, 1, count)
	local v24 = v11[v13]
	v5.Text = SheetPlayer.stepWords(v10, v24.items, v19)
	local v25 = v11[v13 + 1]
	v6.Text = v25 and "next  " .. SheetPlayer.stepWords(v10, v25.items, v19) or "last note"
	if v17 then return end

	if v13 < v14 or v13 > v14 + v22.count - 3 then
		v14 = math.max(1, math.min(v13 - 1, count - v22.count + 1))
	end
	frame3.Position = fromOffset((v13 - v14) * v22.col, 0)
	for i = 1, 40 do
		local v26 = valuesByKey[i]
		local v27 = i <= v22.count and v11[v14 + i - 1] or nil
		v26.f.Visible = v27 ~= nil
		if v27 then
			local v28 = {}
			local v29 = ({})
			local v30 = v14 + i - 1
			for _, item in ipairs(v27.items) do
				local v31 = view(item) -- inferred equivalent call
				local lane = v31.lane
				while v28[lane] and lane < 6 do
					lane += 1
				end
				v28[lane] = v19 and v31.key or v31.other
				if v31.need then v29.need = "TUNE" end
				if v31.caps then v29.caps = "CAPS" end
				if v31.mute then v29.mute = "MUTE" end
				if v31.harm then v29.harm = "ALT" end
				if v31.vib then v29.vib = "VIB" end
				if v31.bend then v29.bend = ("B %g"):format(v31.bend) end
			end
			v26.tech.Text = v29.need or v29.caps or v29.bend or v29.harm or v29.mute or v29.vib or ""
			for j = 1, 6 do
				local v31 = v26[j]
				v31.Visible = v28[j] ~= nil
				if v28[j] then
					v31.Text = v28[j]
					tag(v31, "Bg", v30 == v13 and "Accent" or "Raised")
					tag(v31, "Tx", v30 == v13 and "OnAccent" or v30 < v13 and "Muted" or "Text")
				end
			end
		end
	end
end

local function names()
	for i = 1, 6 do
		local text2

		if v10.instrument == 3 then
			text2 = v2[i]
		elseif v10.instrument == 4 then
			text2 = "C" .. 7 - i
		else
			local v24 = i
			if v10.instrument == 2 then
				v24 = nil

				for j = 1, 6 do
					local success, result = pcall(require(ReplicatedStorage.VB_Shared).BASS.uiFromRow, 4, j)
					if success and result == i then v24 = j end
				end
			end

			local success, result = pcall(Play.noteFor, v24 or 1, 0, true)
			text2 = v24 and success and require(ReplicatedStorage.VB_Shared).noteName(result):gsub("%-?%d", "") or ""
		end
		v8[i].Text = text2
	end
end

local function layout()
	local v24 = v3.AbsoluteSize / v3.UIScale.Scale
	local v25 = v24.Y < 520
	local v26 = v22
	local lane = if v25 then 11 else 18
	local now = if v25 then 16 else 28
	local tech3 = if v25 then 10 else 15
	local col = if v25 then 34 else 46
	v26.lane = lane
	v26.now = now
	v26.tech = tech3
	v26.col = col
	v26.side = if v25 then 28 else 38
	v26.h = if v17 then 48 else v26.now + v26.tech + v26.lane * 6 + (v25 and 4 or 8)
	local v27 = math.min(v25 and v24.X - 24 or 760, v24.X - 24)
	if v17 then v27 = math.min(v27, 460) end

	local v28 = if v17 then 2 else 3
	local v29 = v28 * 46 + 8
	local v30 = v27 - v29 - v26.side - 14
	v26.count = math.clamp(math.floor(v30 / v26.col), 4, 40)
	frame.Size = fromOffset(v27, v26.h)
	local v31 = v20 or Vector2.new((v24.X - v27) / 2, SheetNotes.anchor and SheetNotes.anchor(v3.UIScale.Scale) or 64)
	frame.Position = fromOffset(
		math.clamp(v31.X, 4 - v27 * 0.5, v24.X - v27 * 0.5),
		math.clamp(v31.Y, 0, math.max(0, v24.Y - v26.h))
	)
	local v32 = v5
	local v37 = v5
	local udim = fromOffset(10, if v17 then 4 else 2)
	local udim2 = UDim2.new(1, -v29 - 18 - (v17 and 0 or 190), 0, if v17 then 22 else v26.now)
	v32.Position = udim
	v37.Size = udim2
	frame.BackgroundTransparency = if v25 then 0 else 0.12
	VB_Layout.setCover(v25 and not v20 and frame.Visible and frame.AbsolutePosition.Y + frame.AbsoluteSize.Y or 0)
	v5.TextSize = if v25 then 14 else 18
	v6.TextXAlignment = v17 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
	v6.Position = v17 and fromOffset(10, 25) or UDim2.new(1, -v29 - 194, 0, 2)
	v6.Size = v17 and UDim2.new(1, -v29 - 18, 0, 18) or fromOffset(186, v26.now)
	v6.TextSize = if v25 then 12 else 14
	frame2.Visible = not v17
	local v38 = frame2
	local v39 = frame2
	local udim3 = fromOffset(v26.side + 6, v26.now)
	local udim4 = fromOffset(v26.count * v26.col, v26.tech + v26.lane * 6 + 2)
	v38.Position = udim3
	v39.Size = udim4
	frame3.Size = UDim2.new(0, v26.col, 1, 0)
	for i = 1, 6 do
		v8[i].Visible = not v17
		local v40 = v8[i]
		local v41 = v8[i]
		local udim5 = fromOffset(4, v26.now + v26.tech + (i - 1) * v26.lane)
		local udim6 = fromOffset(v26.side - 2, v26.lane)
		v40.Position = udim5
		v41.Size = udim6
		v8[i].TextSize = if v25 then 10 else 12
		local v42 = v9[i]
		local v43 = v9[i]
		v42.Position, v43.Size = fromOffset(0, v26.tech + (i - 0.5) * v26.lane), UDim2.new(1, 0, 0, 1)
	end
	for i, v40 in ipairs(valuesByKey) do
		local f = v40.f
		local f2 = v40.f
		f.Position, f2.Size = fromOffset((i - 1) * v26.col, 0), UDim2.new(0, v26.col, 1, 0)
		local tech = v40.tech
		local tech2 = v40.tech
		local udim5 = UDim2.new(1, 0, 0, v26.tech)
		local textSize = if v25 then 9 else 11
		tech.Size = udim5
		tech2.TextSize = textSize
		for j = 1, 6 do
			local v42 = v40[j]
			local v43 = v40[j]
			local udim6 = fromOffset(2, v26.tech + (j - 1) * v26.lane)
			local udim7 = fromOffset(v26.col - 4, v26.lane - 1)
			v42.Position = udim6
			v43.Size = udim7
			v40[j].TextSize = if v25 then 11 else 14
		end
	end
	for k, v40 in pairs(v7) do
		local v42 = ({
			view = { 3, 1 },
			play = { 2, 1 },
			mini = { if v17 then 2 else 1, 1 },
			speed = { 3, 2 },
			again = { 2, 2 },
			close = { 1, if v17 then 1 else 2 },
		})[k]
		v40.Visible = not v17 or k == "mini" or k == "close"
		local v43 = if v17 then 40 else math.floor((v26.h - 6) / 2)
		local udim5 = UDim2.new(1, -4 - v42[1] * 46, 0, 3 + (v42[2] - 1) * v43)
		local udim6 = fromOffset(44, v43 - 2)
		v40.Position = udim5
		v40.Size = udim6
	end
	VB_UI.setButton(v7.mini, {
		icon = v17 and "plus" or "minus",
	})
	v14 = math.max(1, v13 - 1)
	draw()
end

local function seekTo(value) -- 3 equivalent calls inferred from this helper
	local v24 = v11
	v13 = math.clamp(value, 1, #v24)
	v21 = {}
	if t0 then t0 = v11[v13].t0 end
	draw()
end
local function setPlaying(playing) -- 4 equivalent calls inferred from this helper
	t0 = playing and v11[v13].t0 or nil
	VB_UI.setButton(v7.play, {
		icon = playing and "pause" or "play",
	})
end

local function build()
	screen, v3, v4 = VB_UI.screen({ name = "VB_SheetNotes", layer = 24, insets = Enum.ScreenInsets.DeviceSafeInsets })
	frame = new("Frame", v3, {
		Name = "Strip",
		bg = "Surface",
		BackgroundTransparency = 0.12,
		radius = 12,
		line = "Line",
		Active = true,
		Visible = false,
	})
	v5 = text(frame, "", "strong", {
		Name = "Now",
		tx = "Accent",
		Size = fromOffset(10, 10),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	v6 = text(frame, "", "caption", {
		Name = "Next",
		tx = "Muted",
		Size = fromOffset(10, 10),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	frame2 = new("Frame", frame, { Name = "Staff", ClipsDescendants = true })
	frame3 = new("Frame", frame2, { Name = "Here", bg = "Accent", BackgroundTransparency = 0.8, radius = 6 })
	for i = 1, 6 do
		v8[i] = text(frame, "", "caption", {
			Name = "Lane" .. i,
			tx = "Muted",
			Size = fromOffset(10, 10),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		v9[i] = new("Frame", frame2, { Name = "Line", bg = "LineSoft" })
	end
	for i = 1, 40 do
		local frame4 = new("Frame", frame2, {
			Name = "Step" .. i,
			ZIndex = 2,
		})
		local v24 = {
			f = frame4,
			tech = text(frame4, "", "caption", {
				tx = "Info",
				Size = fromOffset(10, 10),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 3,
			}),
		}
		for j = 1, 6 do
			v24[j] = text(frame4, "", "strong", {
				bg = "Raised",
				radius = 4,
				Size = fromOffset(10, 10),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 3,
			})
		end
		valuesByKey[i] = v24
	end
	textButton = new("TextButton", frame2, {
		Name = "Jump",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
		Selectable = false,
	})
	textButton:SetAttribute("AccessibleName", "Jump to a note")
	textButton.Activated:Connect(function(inputObject)
		if SheetPlayer.now() then return end
		seekTo(v14 + math.floor((inputObject.Position.X - frame2.AbsolutePosition.X) / v3.UIScale.Scale / v22.col)) -- inferred equivalent call
	end)
	local function btn(p, p2, fn) -- 4 equivalent calls inferred from this helper
		return VB_UI.iconButton(frame, p, p2, fn, { iconSize = 18, kind = "quiet" })
	end
	v7 = {
		view = VB_UI.button(frame, {
			name = "View",
			text = "TAB",
			label = "Show keys or tab",
			kind = "quiet",
			on = function()
				v19 = not v19
				VB_UI.setButton(v7.view, {
					text = v19 and "TAB" or "KEY",
				})
				draw()
			end,
		}),
		play = btn("play", "Scroll by itself", function() -- inferred equivalent call
			if not SheetPlayer.now() then
				setPlaying(not t0) -- inferred equivalent call
			end
		end),
		speed = VB_UI.button(frame, {
			name = "Speed",
			text = "1x",
			label = "Speed",
			kind = "quiet",
			on = function()
				v18 = v18 % #v + 1
				VB_UI.setButton(v7.speed, { text = ("%gx"):format(v[v18]) })
			end,
		}),
		again = btn("refresh", "From the start", function() -- inferred equivalent call
			if not SheetPlayer.now() then
				local v24 = v11
				v13 = math.clamp(1, 1, #v24)
				v21 = {}
				if t0 then t0 = v11[v13].t0 end
				draw()
			end
		end),
		mini = btn("minus", "Smaller or bigger", function() -- inferred equivalent call
			v17 = not v17
			layout()
		end),
		close = btn("close", "Close the notes", function() -- inferred equivalent call
			if v23 and SheetPlayer.now() then
				frame.Visible = false
				layout()
				return
			end
			SheetNotes.hidden = true
			SheetNotes.close()
		end),
	}
	VB_UI.setButton(v7.view, {
		text = v19 and "TAB" or "KEY",
	})

	local v24
	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		v24 = {
			input = input,
			from = input.Position,
			at = Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset),
		}
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			not v24
			or input ~= v24.input
			and (
				v24.input.UserInputType ~= Enum.UserInputType.MouseButton1
				or input.UserInputType ~= Enum.UserInputType.MouseMovement
			)
		then
			return
		end
		local v25 = (input.Position - v24.from) / v3.UIScale.Scale
		if not v20 and math.abs(v25.X) + math.abs(v25.Y) < 6 then return end
		v20 = v24.at + Vector2.new(v25.X, v25.Y)
		frame.Position = fromOffset(v20.X, v20.Y)
	end)
	UserInputService.InputEnded:Connect(function(input)
		if v24 and (input == v24.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
			v24 = nil
			if v20 then layout() end
		end
	end)
	v4(layout)
end

local function load(p, value)
	local v24 = VB_SheetsShared.markBends(p, VB_SheetsShared.buildSteps(p))
	v10 = p
	v12 = value or ""
	v11 = v24
	local v25 = SheetPlayer.setupSignature(p)
	v13 = 1
	v14 = 1
	v21 = {}
	v16 = {}
	v15 = v25
	setPlaying(false) -- inferred equivalent call

	names()
end

local heartbeatConnection, lastValue
local function tick(dt)
	local now, index, v24, v25 = SheetPlayer.now()
	if v23 and not (now or frame.Visible) then
		SheetNotes.close()
		return
	end
	if now and now ~= v10 then
		load(now, v25)
		layout()
	end
	local v26 = SheetPlayer.setupSignature(v10)
	if v26 ~= v15 then
		v15 = v26
		v16 = {}
		names()
		draw()
	end
	local v27 = SheetNotes.anchor and SheetNotes.anchor(v3.UIScale.Scale)
	if v27 ~= lastValue then
		lastValue = v27
		if not v20 then layout() end
	end
	if now then
		if t0 then
			setPlaying(false) -- inferred equivalent call
		end
		if v24 then
			index = v13
			if not v11[index] or v24 < v11[index].t0 then index = 1 end
			while v11[index + 1] and v11[index + 1].t0 <= v24 do
				index += 1
			end
		end
		if index ~= v13 and v11[index] then
			v13 = index
			draw()
		end
	elseif t0 then
		t0 += dt * 1000 * v[v18]
		local v28 = v13
		while v11[v28 + 1] and v11[v28 + 1].t0 <= t0 do
			v28 += 1
		end
		if v28 ~= v13 then
			v13 = v28
			draw()
		end
		if t0 > v11[#v11].t0 + 800 then
			setPlaying(false) -- inferred equivalent call
		end
	end
end

function SheetPlayer.onPlayed(p)
	if not heartbeatConnection or t0 or SheetPlayer.now() then return end
	local function has(p2)
		for i, v24 in ipairs(p2 and p2.items or {}) do
			if v24.a == p and (p2 ~= v11[v13] or not v21[i]) then return i end
		end
	end
	local v24 = has(v11[v13])
	if v24 then
		v21[v24] = true
		for i in ipairs(v11[v13].items) do
			if not v21[i] then return end
		end
		if v13 < #v11 then
			seekTo(v13 + 1) -- inferred equivalent call
		end
	elseif has(v11[v13 + 1]) then
		seekTo(v13 + 1) -- inferred equivalent call
		SheetPlayer.onPlayed(p)
	end
end

function SheetNotes.isOpen(): boolean
	return heartbeatConnection ~= nil
end
function SheetNotes.open(now, value): boolean
	if not now or #VB_SheetsShared.buildSteps(now) == 0 then return false end
	if not screen then build() end
	SheetNotes.hidden = false
	load(now, value)
	if now.instrument == 3 and v3.AbsoluteSize.Y / v3.UIScale.Scale < 520 then v17 = true end
	v23 = now.instrument <= 2 and VB_AutoLayout.screen(screen).touch and v3.AbsoluteSize.Y / v3.UIScale.Scale < 520
	if v23 and not SheetPlayer.now() then v17 = true end
	local v24 = screen
	frame.Visible = not (v23 and SheetPlayer.now())
	v24.Enabled = true
	layout()
	if not heartbeatConnection then heartbeatConnection = RunService.Heartbeat:Connect(tick) end
	return true
end
function SheetNotes.close()
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	if frame then frame.Visible = false end
	VB_Layout.setCover(0)
	v23 = false
	State.hook("tabNext", nil)
	t0 = nil
end
function SheetNotes.toggle()
	if heartbeatConnection and v23 then
		v17 = false
		frame.Visible = not frame.Visible
		layout()
		return
	end
	if heartbeatConnection then
		SheetNotes.hidden = true
		SheetNotes.close()
		return
	end
	local now, _, _, v24 = SheetPlayer.now()
	if now then SheetNotes.open(now, v24) end
end
return SheetNotes