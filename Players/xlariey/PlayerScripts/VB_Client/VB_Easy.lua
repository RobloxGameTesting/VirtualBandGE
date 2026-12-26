local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local State = require(script.Parent.State)
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))

local VBEasy = {}
local v = { mode = "pro", strum = "pro", touch = 1, key = 0, scale = "major" }
local v2 = {}
local v3 = ""
local flag = false
local v4 = false
local flag2 = false

local function saved() -- 8 equivalent calls inferred from this helper
	if type(State.easy) ~= "table" then State.easy = {} end
	return State.easy
end
function VBEasy.off(): boolean
	return ReplicatedStorage:GetAttribute("VB_EasyOff") == true
end
function VBEasy.touch()
	return VB_AutoLayout.screen({ AbsoluteSize = Vector2.zero }).touch
end
function VBEasy.get(key)
	local v5 = saved()[key] -- inferred equivalent call

	if v5 == nil then return v[key] end
	return v5
end

local module
local function playingAlong(): boolean
	if not module then
		local VB_CommunitySheetsClient = script.Parent.Parent:FindFirstChild("VB_CommunitySheetsClient")
		local sheetPlayer = VB_CommunitySheetsClient and VB_CommunitySheetsClient:FindFirstChild("SheetPlayer")
		if sheetPlayer then module = require(sheetPlayer) end
	end
	local v5 = module and module.tutorial()
	return v5 ~= nil and not v5.done
end
local function free(): boolean -- 2 equivalent calls inferred from this helper
	return not VBEasy.off() and not VB_SheetsBus.rhythmSeat and not playingAlong()
end
function VBEasy.on()
	return VBEasy.get("mode") == "easy" and VBEasy.touch() and free() -- inferred equivalent call
end
function VBEasy.chords()
	return VBEasy.on() or State.strum and VBEasy.get("strum") == "easy" and free() -- inferred equivalent call
end

function VBEasy.busy(): boolean
	return if VB_SheetsBus.rhythmSeat or playingAlong() or module and module.isPlayback() then true else false
end
local function now(): string -- 2 equivalent calls inferred from this helper
	return tostring(VBEasy.on()) .. tostring(VBEasy.chords()) .. tostring(VBEasy.busy())
end

local function tell() -- 3 equivalent calls inferred from this helper
	v3 = now() -- inferred equivalent call
	for _, v5 in ipairs(v2) do
		v5()
	end
end
function VBEasy.onChanged(fn)
	v2[#v2 + 1] = fn
end
function VBEasy.set(key, value)
	local saved_2 = saved() -- inferred equivalent call
	saved_2[key] = value
	if key == "mode" then
		local saved_3 = saved() -- inferred equivalent call
		saved_3.seen = true
	end
	State.changed()
	tell() -- inferred equivalent call
end

function VB_SheetsBus.easyMode(value)
	if VBEasy.off() or not VBEasy.touch() then return nil end
	if value then VBEasy.set("mode", value) end
	return VBEasy.get("mode")
end

local function picture(p, p2, p3, p4, yOffset, p5)
	local frame = VB_UI.new("Frame", p, {
		Size = UDim2.new(0.5, -6, 0, yOffset + 24),
		Position = UDim2.new(p2 and 0.5 or 0, p2 and 6 or 0, 0, 0),
	})
	local frame2 = VB_UI.new("Frame", frame, {
		Size = UDim2.new(1, 0, 0, yOffset),
		bg = "Sunk",
		radius = 12,
		line = "LineSoft",
		pad = 8,
	})
	for i = 0, p3 * p4 - 1 do
		local frame3 = VB_UI.new("Frame", frame2, {
			Size = UDim2.new(1 / p3, -4, 1 / p4, -4),
			Position = UDim2.new(i % p3 / p3, 2, i // p3 / p4, 2),
		})
		VB_UI.new("Frame", frame3, {
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			bg = p5 and "Accent" or "Line",
			radius = p5 and "full" or 2,
		})
	end
	VB_UI.text(frame, p2 and "Every key and setting" or "Big buttons, right notes", "caption", {
		Position = UDim2.fromOffset(0, yOffset + 4),
		Size = UDim2.new(1, 0, 0, 20),
		tx = "Muted",
		TextXAlignment = Enum.TextXAlignment.Center,
	})
end
local flag3 = false
local function card()
	flag3 = true
	local h = VB_AutoLayout.screen(Players.LocalPlayer.PlayerGui:FindFirstChildWhichIsA("ScreenGui")).h
	local dialog = VB_UI.dialog({
		title = "How do you want to play?", text = "You can change it later in Settings.", width = 560,

		build = function(p)
			local clamped = math.clamp(h - 240, 40, 120)
			picture(p, false, 5, 2, clamped, true)
			picture(p, true, 13, 6, clamped, false)
		end,
		buttons = {
			{ "EASY", "primary", function() VBEasy.set("mode", "easy") end },
			{ "PRO", "normal", function() VBEasy.set("mode", "pro") end },
		},
	})

	local VB_Tutorial = Players.LocalPlayer.PlayerGui:FindFirstChild("VB_Tutorial")
	local flag4 = false
	while not saved().seen and dialog.Parent do -- inferred equivalent call
		if VB_Tutorial and VB_Tutorial.Enabled then
			flag4 = true
			VB_Tutorial.Enabled = false
		end
		task.wait(0.1)
	end
	if flag4 then VB_Tutorial.Enabled = true end
	flag3 = false
end

local function decide()
	local v5 = v4
	if not v5 then
		local VB_Tutorial = ReplicatedStorage:WaitForChild("VB_Tutorial", 30)
		local success, result = pcall(function() return VB_Tutorial:InvokeServer("Status") end)
		v5 = not success or type(result) ~= "table" or not result.ok or result.done ~= false
	end
	if not v5 and saved().mode == nil then -- inferred equivalent call
		local saved_2 = saved() -- inferred equivalent call
		saved_2.mode = "easy"
		State.changed()
		tell() -- inferred equivalent call
	end
end
function State.hooks.applyEasy(p)
	flag = true
	v4 = p
	task.defer(tell)
end
task.spawn(function()
	while true do
		task.wait(0.25)
		if flag and not flag2 and saved().mode == nil and not VBEasy.off() and VBEasy.touch() then -- inferred equivalent call
			flag2 = true
			task.spawn(decide)
		end
		if now() ~= v3 then -- inferred equivalent call
			tell() -- inferred equivalent call
		end
		if not VBEasy.on() or (saved().seen or flag3) then -- inferred equivalent call
			continue
		end
		if not (State.active and not State.phin or VB_SheetsBus.drumKit and VB_SheetsBus.drumKit()) then
			continue
		end
		task.spawn(card)
	end
end)

local function record()
	local VB_CommunitySheetsClient = script.Parent.Parent.VB_CommunitySheetsClient
	local Recordings = require(VB_CommunitySheetsClient.Recordings)
	local SheetDock = require(VB_CommunitySheetsClient.SheetDock)
	local VB_RecPill = Players.LocalPlayer.PlayerGui:FindFirstChild("VB_RecPill")
	if VB_RecPill and VB_RecPill.Enabled then
		Recordings.stopRecording()
		SheetDock.refresh()
		return
	end
	local v5, v6 = Recordings.startRecording()
	SheetDock.refresh()
	VB_UI.toast(v5 and "Recording! Play now." or v6, not v5 and "bad" or nil)
end

function VBEasy.bar(p, data)
	local v5 = VB_UI.playBar(p, {})
	local easyBar = v5.frame
	local frame = v5.frame
	local frame2 = v5.frame
	local vector2 = Vector2.new(0.5, 0)
	local udim = UDim2.new(0.5, 0, 0, 2)
	easyBar.Name = "EasyBar"
	frame.AnchorPoint = vector2
	frame2.Position = udim
	if VB_UI.device == "phone" then
		local frame3 = v5.frame
		local frame4 = v5.frame
		frame3.AnchorPoint, frame4.Position = Vector2.new(1, 0), UDim2.new(1, -8, 0, 2)
	end
	if data.exit then
		v5.button({
			id = "Exit",
			text = "Leave",
			icon = "exit",
			iconOnly = true,
			kind = "danger",
			order = 1,
			on = data.exit,
		})
	end
	local segment, v6 = VB_UI.segment(v5.frame, {
		{ "easy", "EASY" },
		{ "pro", "PRO" },
	}, function(p2)
		if p2 == "easy" then return end
		if data.pro then
			data.pro()
			return
		end
		VBEasy.set("mode", "pro")
		VB_UI.toast("PRO screen. EASY is in the settings.")
	end, {
		Name = "Mode",
		Size = UDim2.fromOffset(132, VB_UI.config.TOUCH),
		LayoutOrder = 2,
	})
	v6.UIPadding:Destroy()
	segment("easy")
	VBEasy.onChanged(function() segment("easy") end)
	if data.own then
		data.own.order = 3
		v5.own = v5.button(data.own)
	end
	local button = v5.button({ id = "Record", text = "Record", icon = "record", w = 118, order = 4, on = record })
	v5.button({ id = "Settings", text = "Settings", icon = "settings", order = 5, on = data.settings })
	task.spawn(function()
		local VB_RecPill = Players.LocalPlayer.PlayerGui:WaitForChild("VB_RecPill", 60)
		if not VB_RecPill then return end
		local function show() -- 1 equivalent call inferred from this helper
			button.setOn(VB_RecPill.Enabled)
			button.setText(VB_RecPill.Enabled and "Stop" or "Record")
			button.setIcon(VB_RecPill.Enabled and "stop" or "record")
		end
		VB_RecPill:GetPropertyChangedSignal("Enabled"):Connect(show)
		show() -- inferred equivalent call
	end)
	return v5
end
VBEasy.BAR_H = VB_UI.config.TOUCH + 12 + 6

return VBEasy