local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local KitState = require(script.Parent.KitState)
local Ui = require(script.Parent.Ui)
local Scene = require(script.Parent.Scene)
local Inspector = require(script.Parent.Inspector)
local C = Ui.C

local LayoutPage = {}
local v, panel, v2, v3, slider, frame

local v4 = {
	cym = Color3.fromRGB(96, 74, 32),
	kick = Color3.fromRGB(104, 38, 40),
	snare = Color3.fromRGB(38, 72, 98),
	alt = Color3.fromRGB(66, 50, 92),
	drum = Color3.fromRGB(58, 48, 46),
}

local function places()
	local slots = VB_DrumKits.slots(KitState.kit)
	local absoluteSize = panel.AbsoluteSize
	if VB_SheetsBus.drumKitLayout then
		return VB_SheetsBus.drumKitLayout(slots, absoluteSize.X, absoluteSize.Y, true)
	end
	local result = {}
	local v5 = math.max(1, math.ceil(math.sqrt(#slots * 2.7)))
	local v6 = absoluteSize.X / v5
	local v7 = absoluteSize.Y / math.max(1, math.ceil(#slots / v5))
	for i, slot in ipairs(slots) do
		local t = slot.t
		result[i] = {
			slot = slot, x = t and t[1] * absoluteSize.X or ((i - 1) % v5 + 0.5) * v6, y = t
				and t[2] * absoluteSize.Y
				or (math.floor((i - 1) / v5) + 0.5) * v7,
			w = (v6 - 6) * (t and t[3] or 1), h = (v7 - 6) * (t and t[3] or 1), label = VB_DrumKits.MODEL[slot.c.m].name,
			kind = "drum",
		}
	end

	return result
end
local function same(p, slot) -- 2 equivalent calls inferred from this helper
	return p and slot and p.u == slot.c.u and p.art == slot.art
end
local function chosenPad()
	for _, v5 in ipairs(v2 or {}) do
		if same(v3, v5.at.slot) then -- inferred equivalent call
			return v5
		end
	end
end
local function setPlace(slot, p, value, p2)
	local v5 = KitState.find(slot.c.u)
	v5.a = v5.a or {}
	for i = 1, slot.art do
		v5.a[i] = v5.a[i] or {}
	end
	local absoluteSize = panel.AbsoluteSize
	v5.a[slot.art].t = {
		math.floor(math.clamp(p / absoluteSize.X, 0, 1) * 1000 + 0.5) / 1000,
		math.floor(math.clamp(value / absoluteSize.Y, 0, 1) * 1000 + 0.5) / 1000,
		p2,
	}
end

local function paint(data)
	local at = data.at
	local v5 = same(v3, data.at.slot) -- inferred equivalent call
	local b = data.b
	local b2 = data.b
	b.Position, b2.Size = UDim2.fromOffset(at.x, at.y), UDim2.fromOffset(at.w, at.h)
	local b3 = data.b
	local b4 = data.b
	b3.Text = at.label
	b4.ZIndex = v5 and 6 or 4
	data.b.BackgroundColor3 = v4[at.kind] or v4.drum
	local edge = data.edge
	local edge2 = data.edge
	local edge3 = data.edge
	edge.Color = v5 and C.amber or at.slot.t and C.text or C.edge
	edge2.Thickness = v5 and 3 or 1.5
	edge3.Transparency = v5 and 0 or 0.25
	data.key.Text = #at.slot.keys > 0 and Inspector.keyText(at.slot.keys[1]) or ""
	data.key.Visible = not Ui.touch and at.h > 40
end
local function redraw(): boolean
	local v5 = places()
	if #v5 ~= #v2 then return false end
	for i, v6 in ipairs(v2) do
		v6.at = v5[i]
		paint(v6)
	end
	return true
end
local function draw()
	if not (v and v.Visible and KitState.kit) or panel.AbsoluteSize.X < 50 then return end
	if v2 and redraw() then
		slider()
		return
	end
	for _, v5 in ipairs(v2 or {}) do
		v5.b:Destroy()
	end
	v2 = {}
	for i, at in ipairs(places()) do
		local textButton = Ui.new("TextButton", panel, {
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 0,
			TextColor3 = C.text,
			FontFace = Ui.kit.font("body", "Bold"),
			TextSize = 12,
			TextWrapped = true,
		})
		Ui.corner(textButton, 10)
		local v5 = {
			b = textButton,
			at = at,
			edge = Ui.stroke(textButton, C.edge),
			key = Ui.text(textButton, "", "caption", "Accent", {
				Size = UDim2.new(1, -6, 0, 14),
				Position = UDim2.fromOffset(0, 3),
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
		}
		v2[i] = v5
		paint(v5)
		textButton.InputBegan:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			local slot = v5.at.slot
			v3 = { u = slot.c.u, art = slot.art }
			Scene.hit(slot)
			for _, v6 in ipairs(v2) do
				paint(v6)
			end
			slider()
			local position = input.Position
			local x = v5.at.x
			local y = v5.at.y
			local flag = false
			local inputEndedConnection
			local inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
				if not KitState.kit then return end
				if
					input2 ~= input
					and (
						input.UserInputType ~= Enum.UserInputType.MouseButton1
						or input2.UserInputType ~= Enum.UserInputType.MouseMovement
					)
				then
					return
				end
				local v6 = input2.Position - position
				if not flag and Vector2.new(v6.X, v6.Y).Magnitude < 6 then return end
				if not flag then
					flag = true
					KitState.begin()
				end
				setPlace(slot, x + v6.X, y + v6.Y, slot.t and slot.t[3] or 1)
				redraw()
			end)
			inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
				if input2 ~= input then return end
				inputChangedConnection:Disconnect()
				inputEndedConnection:Disconnect()
				if flag then KitState.commit() end
			end)
		end)
	end
	slider()
end

function LayoutPage.build(p)
	v = p
	Ui.text(v, "Drag the pads. This is what you play on the screen.", "strong", "Text", {
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -24, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	frame = Ui.frame(v, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -24, 0, 74),
	})
	Ui.new("UISizeConstraint", frame, { MaxSize = Vector2.new(760, 80) })
	local frame2 = Ui.frame(frame, { Size = UDim2.new(0.4, 0, 1, 0) })
	local isPhone = Ui.kit.device == "phone"
	if isPhone then
		local v5 = frame
		local v6 = frame
		local v7 = frame
		local zero = Vector2.zero
		local udim = UDim2.fromOffset(12, 30)
		local udim2 = UDim2.new(0, 206, 1, -38)
		v5.AnchorPoint = zero
		v6.Position = udim
		v7.Size = udim2
		frame2.Size = UDim2.new(1, 0, 0, 74)
	end
	slider = Ui.slider(frame2, {
		label = "Pad size", min = 60, max = 200, step = 5, fmt = "%d %%",
		get = function()
			local v5 = chosenPad()
			return v5 and v5.at.slot.t and v5.at.slot.t[3] * 100 or 100
		end,
		set = function(value)
			local v5 = chosenPad()
			if v5 then
				setPlace(v5.at.slot, v5.at.x, v5.at.y, value / 100)
				redraw()
			end
		end,
		begin = function()
			if chosenPad() then
				KitState.begin()
			else
				Ui.toast("Tap a pad first.")
			end
		end, commit = KitState.commit,
	})
	local function button(p2, p3, fn)
		Ui.button(frame, p3, "secondary", isPhone and UDim2.new(1, 0, 0, 48) or UDim2.new(0.3, -8, 0, 48), fn, {
			Position = isPhone and UDim2.fromOffset(0, 82 + (p2 - 1) * 54) or UDim2.new(0.4 + (p2 - 1) * 0.3, 8, 0, 13),
		})
	end
	button(1, "Auto this pad", function()
		local v5 = chosenPad()
		if not v5 then
			Ui.toast("Tap a pad first.")
			return
		end
		KitState.edit(function()
			local a = v5.at.slot.c.a
			if a and a[v5.at.slot.art] then a[v5.at.slot.art].t = nil end
		end)
	end)
	button(2, "Auto all pads", function()
		KitState.edit(function(node)
			for _, child in ipairs(node.c) do
				for _, v5 in ipairs(child.a or {}) do
					v5.t = nil
				end
			end
		end)
	end)
	local frame3 = Ui.frame(v, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 30),
		Size = UDim2.new(1, -24, 1, -118),
	})
	if isPhone then
		local vector2 = Vector2.new(1, 0)
		local udim = UDim2.new(1, -12, 0, 30)
		local udim2 = UDim2.new(1, -242, 1, -38)
		frame3.AnchorPoint = vector2
		frame3.Position = udim
		frame3.Size = udim2
	end
	panel = Ui.panel(frame3, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.sunk,
	})
	Ui.new("UIAspectRatioConstraint", panel, { AspectRatio = 2.7 })
	Ui.new("UISizeConstraint", frame3, { MaxSize = Vector2.new(1400, 1400) })
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
	KitState.on("kit", function(p2)
		if not (p2 or KitState.held) then draw() end
	end)
end
function LayoutPage.show(visible)
	v.Visible = visible
	v3 = nil
	if visible then draw() end
end

return LayoutPage