local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_Settings = require(ReplicatedStorage:WaitForChild("VB_Settings"))
local State = require(script.Parent.Parent.State)
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))

local v = {
	{ "CLEAN ROOM", { reverb = { 0.15, 0.75, 0 } } },
	{ "DREAMY", { chorus = { 0.25, 0.45, 0.05 }, delay = { 0.35, 0.4, 0.7 }, reverb = { 0.45, 0.85, 1 } } },
	{ "CLASSIC ROCK", { dist = { 0.35, 0.65, 0.9 }, reverb = { 0.15, 0.78, 0.5 } } },
	{ "METAL", { dist = { 0.6, 0.6, 0.95 }, reverb = { 0.08, 0.6, 0 } } },
	{ "SOLO LEAD", { dist = { 0.5, 0.7, 1 }, delay = { 0.3, 0.35, 0.72 }, reverb = { 0.3, 0.82, 1 } } },
	{ "SURF", { trem = { 0.6, 0.3, 0.5 }, reverb = { 0.35, 0.92, 0.5 } } },
	{ "JET ENGINE", { dist = { 0.4, 0.6, 0.9 }, flange = { 0.65, 0.6, 0.03 }, reverb = { 0.15, 0.75, 0.5 } } },
	{ "80s POP", { chorus = { 0.33, 0.6, 0.08 }, delay = { 0.22, 0.25, 0.65 }, reverb = { 0.25, 0.82, 0.5 } } },
	{ "BLUES CLUB", { drive = { 0.35, 0.55, 1 }, reverb = { 0.18, 0.8, 0.5 } } },
	{ "FUNKY WAH", { wah = { 0.5, 0.45 }, comp = { 0.5, 0.3 } } },
	{ "SPACE PAD", { swell = { 0.35 }, delay = { 0.45, 0.5, 0.75 }, shimmer = { 0.7, 0.75, 0.4 } } },
	{ "FUZZ BOMB", { fuzz = { 0.33, 0.5 }, octave = { 0.5, 1 } } },
}
local Presets = {}
local pedalsById = {}
for _, pedal in ipairs(State.PEDALS) do
	pedalsById[pedal.id] = pedal
end

local function toText(p, p2)
	local parts = p2.snapshot():split(";")
	for i, pedal in ipairs(State.PEDALS) do
		local v2 = p[pedal.id]
		if v2 then
			local values = { "1" }
			for j = 1, #pedal.params do
				values[j + 1] = ("%.2f"):format(v2[j] or pedal.params[j].v)
			end
			parts[i] = table.concat(values, ",")
		else
			parts[i] = "0" .. parts[i]:sub(2)
		end
	end
	parts[#State.PEDALS + 1] = VB_Settings.orderText(nil)
	return table.concat(parts, ";")
end
local function onNames(pedalSet)
	local names = {}
	for i, v2 in ipairs(pedalSet:split(";")) do
		if v2:sub(1, 2) == "1," and State.PEDALS[i] then
			names[#names + 1] = State.PEDALS[i].name
		end
	end
	return #names > 0 and table.concat(names, " + ") or "All pedals off"
end

function Presets.build(p, yOffset, p2, callback, p3)
	local scroll = VB_UI.scroll(p, {
		Name = "Presets",
		Position = UDim2.fromOffset(12, yOffset),
		Size = UDim2.new(1, -20, 1, -yOffset - 8),
		Visible = false,
		ZIndex = 21,
	}, 8)
	local function section(layoutOrder, name, p4)
		VB_UI.text(scroll, p4, "strong", { LayoutOrder = layoutOrder, Size = UDim2.new(1, -10, 0, 22) })
		local box = VB_UI.box(scroll, { Name = name, LayoutOrder = layoutOrder + 1, Size = UDim2.new(1, -14, 0, 0) })
		local grid = VB_UI.grid(box, { 100, 60 }, 8)
		local function fit()
			local v2 = box.AbsoluteSize.X / math.max(p.AbsoluteSize.Y / p.Size.Y.Offset, 0.01)
			if v2 < 100 then return end
			local v3 = math.max(1, math.floor((v2 + 8) / 200))
			grid.CellSize = UDim2.fromOffset(math.floor((v2 - (v3 - 1) * 8) / v3) - 1, 60)
		end
		box:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		return box
	end
	local snapshot
	local function load(p4) -- 2 equivalent calls inferred from this helper
		snapshot = p2.snapshot()
		p2.applyText(p4)
		p3.Visible = true
		Presets.refresh()
	end
	local function card(p4, i, name, fn)
		local card2 = VB_UI.card(p4, { name = name, on = fn, label = name, props = { LayoutOrder = i } })
		return
			card2,
			VB_UI.text(card2, "", "strong", {
				Position = UDim2.fromOffset(12, 8),
				Size = UDim2.new(1, -20, 0, 22),
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			VB_UI.text(card2, "", "caption", {
				Position = UDim2.fromOffset(12, 31),
				Size = UDim2.new(1, -20, 0, 18),
				tx = "Muted",
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
	end

	local v2 = section(1, "Mine", "My sounds: Save keeps the pedals and knobs you have now")
	local v3 = {}
	for i = 1, VB_Settings.PEDAL_SETS do
		local key = tostring(i)
		local lastTime = 0
		local v4, title, sub = card(v2, i, "Mine" .. i, function()
			local pedalSet = State.pedalSets[key]
			if pedalSet and pedalSet ~= "" then
				load(pedalSet) -- inferred equivalent call
			end
		end)
		title.Size, sub.Size = UDim2.new(1, -92, 0, 22), UDim2.new(1, -92, 0, 18)
		local button
		button = VB_UI.button(v4, {
			name = "Save",
			text = "Save",
			size = UDim2.fromOffset(72, 44),
			props = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0) },
			on = function()
				local pedalSet = State.pedalSets[key]
				if pedalSet and pedalSet ~= "" and os.clock() - lastTime > 2.5 then
					lastTime = os.clock()
					VB_UI.setButton(button, { text = "Sure?", kind = "danger" })
					task.delay(2.5, function()
						VB_UI.setButton(button, { text = "Save", kind = "normal" })
					end)
					return
				end
				lastTime = 0
				State.pedalSets[key] = p2.snapshot()
				State.changed()
				Presets.refresh()
				VB_UI.setButton(button, { text = "Saved", kind = "good" })
				task.delay(1.2, function()
					VB_UI.setButton(button, { text = "Save", kind = "normal" })
				end)
			end,
		})
		v3[i] = { title = title, sub = sub, key = key }
	end
	local v4 = section(3, "Ready", "Ready sounds")
	local v5 = {}
	for i, v6 in ipairs(v) do
		local v7, title, sub = card(v4, i, "Ready" .. i, function()
			for k in pairs(v6[2]) do
				if not State.usable(pedalsById[k]) then
					callback()
					return
				end
			end
			load(toText(v6[2], p2)) -- inferred equivalent call
		end)
		title.Text = v6[1]:sub(1, 1) .. v6[1]:sub(2):lower()
		v5[i] = { b = v7, title = title, sub = sub, sound = v6[2] }
	end
	p3.Activated:Connect(function()
		if snapshot then p2.applyText(snapshot) end
		snapshot = nil
		p3.Visible = false
		Presets.refresh()
	end)

	function Presets.refresh()
		for i, v6 in ipairs(v3) do
			local pedalSet = State.pedalSets[v6.key]
			local v7 = pedalSet ~= nil and pedalSet ~= ""
			v6.title.Text = "Sound " .. i
			VB_UI.sheet.tag(v6.title, "Tx", v7 and "Accent" or "Muted")
			v6.sub.Text = v7 and onNames(pedalSet) or "Empty"
		end
		for _, v6 in ipairs(v5) do
			local names = {}
			local v7
			for _, pedal in ipairs(State.PEDALS) do
				if v6.sound[pedal.id] then
					names[#names + 1] = pedal.name
					if not State.usable(pedal) then v7 = v7 or pedal.name end
				end
			end
			v6.sub.Text = v7 and "Needs " .. v7 or table.concat(names, " + ")
			VB_UI.sheet.tag(v6.title, "Tx", v7 and "Muted" or "Text")
		end
	end
	return { pane = scroll, refresh = function() Presets.refresh() end }
end

return Presets