local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local KitState = require(script.Parent.KitState)
local Ui = require(script.Parent.Ui)
local Thumbs = require(script.Parent.Thumbs)
local Locks = require(script.Parent.Locks)
local C = Ui.C

local KitsPage = {}
local v, v2, scroll, v3, v4, v5, note, button, v6
local valuesByKey = {}

local function report(result, p) -- 4 equivalent calls inferred from this helper
	if result.ok then
		if p then Ui.toast(p) end
	else
		Ui.toast(result.message or "Something went wrong. Try again.", true)
	end
	return result.ok
end
KitsPage.report = report

local function more(id)
	local saved = KitState.saved(id)
	if not saved then return end
	local match = KitState.default == id
	local other = { "Open it", function() task.defer(v2.edit, id) end }
	Ui.dialog({
		title = saved.name,
		stack = true,
		buttons = {
			{
				"Rename",
				"secondary",
				function()
					Ui.dialog({
						title = "Rename kit",
						input = saved.name,
						buttons = {
							{ "Cancel", "ghost" },
							{
								"Rename",
								"primary",
								function(p, callback)
									local rename = KitState.rename(id, p)
									if not rename.ok then
										callback(rename.message)
										return false
									end
								end,
							},
						},
					})
				end,
			},
			{
				"Duplicate",
				"secondary",
				function()
					task.defer(Locks.ask, saved.kit, {
						buy = "Buy all",
						other = other,
						after = function()
							report(KitState.duplicate(id), "Kit duplicated") -- inferred equivalent call
						end,
					})
				end,
			},
			{
				match and "Stop using as default" or "Make default (when you join)",
				"secondary",
				function()
					if match then
						report(KitState.setDefault(nil), "No default kit now") -- inferred equivalent call
						return
					end
					task.defer(Locks.ask, saved.kit, {
						buy = "Buy all",
						other = other,
						after = function()
							report(KitState.setDefault(id), saved.name .. " is your default kit") -- inferred equivalent call
						end,
					})
				end,
			},
			{
				"Delete",
				"danger",
				function()
					Ui.dialog({
						title = "Delete " .. saved.name:upper() .. "?",
						message = "Are you sure? This can not be undone.",
						buttons = {
							{ "Keep it", "ghost" },
							{ "Delete", "danger", function()
									report(KitState.delete(id), "Kit deleted") -- inferred equivalent call
								end },
						},
					})
				end,
			},
			{ "Close", "ghost" },
		},
	})
end

local function card(p, data)
	local panel = Ui.panel(p, { BackgroundColor3 = C.raised })
	local viewportFrame = Ui.new("ViewportFrame", panel, {
		Position = UDim2.fromOffset(6, 4),
		Size = UDim2.new(1, -12, 1, -106),
	})
	if data.kit then Thumbs.kit(viewportFrame, data.kit) end
	local icon = Ui.icon(panel, "star", 20, "Accent", {
		Position = UDim2.fromOffset(10, 10),
		ZIndex = 3,
		Visible = false,
	})
	Ui.text(panel, data.name, "strong", "Text", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -76),
		Size = UDim2.new(1, -20, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Ui.text(panel, data.sub, "caption", "Muted", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -58),
		Size = UDim2.new(1, -20, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local frame = Ui.frame(panel, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -8),
		Size = UDim2.new(1, -16, 0, 44),
	})
	local v7 = if data.id then 50 else 0
	local button2 = Ui.button(
		frame,
		"Use",
		"secondary",
		UDim2.new(0.5, -v7 / 2 - 3, 1, 0),
		function() v2.use(data.ref, data.name) end
	)
	Ui.button(frame, data.editLabel or "Edit", "secondary", UDim2.new(0.5, -v7 / 2 - 3, 1, 0), data.onEdit, {
		Position = UDim2.new(0.5, -v7 / 2 + 3, 0, 0),
	})
	if data.id then
		Ui.iconButton(frame, "menu", "More for " .. data.name, 44, function() more(data.id) end, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
		})
	end
	return {
		frame = panel,
		update = function()
			local v8 = KitState.active == data.ref
			local v9 = {}
			local v10 = 0
			if data.ref and not v8 then v9, v10 = Locks.of(data.kit) end
			local v11 = #v9 > 0 and not data.id
			Ui.setKind(
				button2,
				v8 and "success" or v11 and "primary" or "secondary",
				v8 and "In use" or v11 and Ui.kit.commas(v10) or #v9 > 0 and "Unlock" or "Use"
			)
			Ui.kit.setButton(button2, {
				icon = v11 and "coin" or "",
			})
			icon.Visible = data.id ~= nil and KitState.default == data.id
		end,
	}
end

function KitsPage.draw()
	if not (v and v.Visible) then return end
	local set = {}
	local function want(key, layoutOrder, _, fn) -- 3 equivalent calls inferred from this helper
		set[key] = true
		if not valuesByKey[key] then valuesByKey[key] = fn() end
		valuesByKey[key].frame.LayoutOrder = layoutOrder
		valuesByKey[key].update()
	end
	for i, kit in ipairs(KitState.kits) do
		local v7 = kit.id .. ":" .. kit.rev .. ":" .. kit.name
		want(v7, i, nil, function() -- inferred equivalent call
			return card(v3, {
				name = kit.name,
				sub = #kit.kit.c .. " parts",
				kit = kit.kit,
				ref = kit.id,
				id = kit.id,
				onEdit = function() v2.edit(kit.id) end,
			})
		end)
	end
	want("standard", 0, nil, function() -- inferred equivalent call
		return card(v4, {
			name = "Standard Kit",
			sub = "The normal kit of the stage",
			kit = VB_DrumKits.PRESET.stage.kit,
			ref = nil,
			editLabel = "Edit copy",
			onEdit = function() v2.edit("preset:stage") end,
		})
	end)
	for i, preset in ipairs(VB_DrumKits.PRESETS) do
		local v7 = "preset:" .. preset.id
		want(v7, i, nil, function() -- inferred equivalent call
			return card(v4, {
				name = preset.name,
				sub = preset.text,
				kit = preset.kit,
				ref = "preset:" .. preset.id,
				editLabel = "Edit copy",
				onEdit = function() v2.edit("preset:" .. preset.id) end,
			})
		end)
	end
	for k, v7 in pairs(valuesByKey) do
		if not set[k] then
			v7.frame:Destroy()
			valuesByKey[k] = nil
		end
	end
	v5.Text = ("My kits   %d of %d"):format(#KitState.kits, VB_DrumKits.MAX_KITS)
	button.Visible = #KitState.kits < VB_DrumKits.MAX_KITS
	v6()
	local v7 = KitState.default and KitState.saved(KitState.default)
	local v8 = v7 and #Locks.of(v7.kit) > 0
	note.Visible = not KitState.loaded or KitState.readOnly == true or v8 == true
	note.Text = KitState.readOnly and "Your saved kits can not be changed on this server. Try another server."
		or KitState.loaded
		and v8
		and ("\"%s\" is your default kit, but parts of it are locked. You play Stage Standard until you buy them or change the kit."):format(v7.name)
		or v2.loading and "Loading your kits ..."
		or "Your saved kits could not be loaded. Close and open this screen to try again."
end

function KitsPage.build(p, p2)
	v = p
	v2 = p2
	scroll = Ui.scroll(v, { Size = UDim2.fromScale(1, 1) })
	Ui.list(scroll, 8, false, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	Ui.pad(scroll, 14, 6, 14, 24)
	local function section(p3, children)
		local heading = Ui.heading(scroll, children, p3)
		Ui.kit.style(heading, "heading")
		heading.Size = UDim2.new(1, 0, 0, 30)
		local frame = Ui.frame(scroll, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = p3 + 1,
		})
		local uiGridLayout = Ui.new("UIGridLayout", frame, {
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
		local function fit()
			local x = frame.AbsoluteSize.X
			if x < 100 then return end
			local v7 = math.max(1, math.floor((x + 10) / (Ui.touch and 210 or 250)))
			uiGridLayout.CellSize = UDim2.fromOffset(
				math.floor((x - (v7 - 1) * 10) / v7) - 1,
				frame == v3 and #KitState.kits == 0 and 56 or Ui.touch and 188 or 250
			)
		end
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		return frame, heading, fit
	end
	v3, v5, v6 = section(1, "My kits")
	note = Ui.note(scroll, "", 3)
	v4 = section(5, "Ready kits")
	button = Ui.button(v3, "New kit", "secondary", nil, function() v2.newKit() end, {
		LayoutOrder = 99,
	}, "plus")
	KitState.on("kits", KitsPage.draw)
	Locks.wallet.on("drums", KitsPage.draw)
end
function KitsPage.clear()
	for _, v7 in pairs(valuesByKey) do
		v7.frame:Destroy()
	end
	table.clear(valuesByKey)
	Thumbs.clear()
end

return KitsPage