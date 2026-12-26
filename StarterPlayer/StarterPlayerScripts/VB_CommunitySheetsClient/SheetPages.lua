local ReplicatedStorage = game:GetService("ReplicatedStorage")
local localPlayer = game:GetService("Players").LocalPlayer
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_SheetsShared = require(ReplicatedStorage:WaitForChild("VB_SheetsShared"))
local SheetPlayer = require(script.Parent:WaitForChild("SheetPlayer"))
local SheetDock = require(script.Parent:WaitForChild("SheetDock"))
local SheetNotes = require(script.Parent:WaitForChild("SheetNotes"))
local LIMITS = VB_SheetsShared.LIMITS
local new = VB_UI.new
local text = VB_UI.text
local para = VB_UI.para
local button = VB_UI.button
local iconButton = VB_UI.iconButton
local tag = VB_UI.sheet.tag
local fromOffset = UDim2.fromOffset

local SheetPages = {}
local v, v2, v3, v4, nav
local v5 = 0
local v6 = { "guitar", "bass", "drums", "piano" }
local v7 = { "Newest", "Top", "Oldest", "A-Z", "Longest" }

local function ago(ts)
	if type(ts) ~= "number" then return nil end
	local v8 = os.time() - ts
	if v8 < 60 then return "just now" end
	for _, v9 in ipairs({
		{ 31536000, "year" },
		{ 2592000, "month" },
		{ 86400, "day" },
		{ 3600, "hour" },
		{ 60, "min" },
	}) do
		local v10 = v8 // v9[1]
		if v10 >= 1 then
			return ("%d %s%s ago"):format(v10, v9[2], v10 > 1 and v9[2] ~= "min" and "s" or "")
		end
	end
end
local function level(data): string -- 2 equivalent calls inferred from this helper
	local v8 = (data.n or 0) / math.max(1, data.dur or 1)
	return if v8 < 2.5 then "Easy" elseif v8 < 6 then "Medium" else "Hard"
end
local function score(sc) -- 2 equivalent calls inferred from this helper
	if math.abs(sc) < 1000 then return tostring(sc) end
	return (("%.1f"):format(sc / 1000)):gsub("%.0$", "") .. "k"
end
local v8 = {
	Draft = { "DRAFT", "muted", "edit" }, Pending = { "IN REVIEW", "info", "clock" },
	Approved = { "SHARED", "good", "check" }, Rejected = { "REJECTED", "bad", "warn" },
}

local function confirmRemove(p)
	VB_UI.dialog({
		title = "Remove this song?", text = ("\"%s\" will be removed. This can't be undone."):format(
			p.title or "Untitled"
		),
		buttons = {
			{ "Cancel", "normal" },
			{ "Remove", "danger", function() task.spawn(v.remove, p) end },
		},
	})
end
local function openTop(p)
	VB_UI.dialog({
		title = "Top 10: " .. (p.title or "Untitled"),
		build = function(p2)
			SheetDock.fillTop(VB_UI.scroll(p2, {
				Size = UDim2.new(1, 0, 0, VB_UI.device == "phone" and 200 or 380),
			}, 4), p.id)
		end,
		buttons = {
			{ "Close", "normal" },
		},
	})
end

local function cast(state, p, paintLike)
	if state._voting then return end
	local my = state.my or 0
	local sc = state.sc or 0
	local v9 = if my == p then 0 else p
	state._voting = true
	local sc2 = sc + (v9 - my)
	state.my = v9
	state.sc = sc2
	paintLike()
	task.spawn(function()
		local result = SheetPlayer.invoke({ action = "Vote", id = state.id, dir = v9 })
		state._voting = nil
		if result.ok then
			state.my, state.sc = result.my, result.score
		else
			state.my = my
			state.sc = sc
			v.toast(result.message, true)
			if result.gone then v.gone(state.id) end
		end
		paintLike()
	end)
end

local function showNotes(p, list)
	local isPhone = VB_UI.device == "phone"
	local keyboardEnabled = game:GetService("UserInputService").KeyboardEnabled
	local v9 = 1
	local textBox, v10, scroll
	local function show() -- 3 equivalent calls inferred from this helper
		textBox.Text = list[v9] or ""
		v10.Text = ("Page %d / %d"):format(v9, #list)
			.. (keyboardEnabled and "   ·   Select all, then press CTRL + C" or "")
		scroll.CanvasPosition = Vector2.zero
	end
	local buttons = {
		{
			"Back",
			"normal",
			function(): boolean
				v9 = math.max(1, v9 - 1)
				show() -- inferred equivalent call
				return false
			end,
		},
		{
			"Next",
			"normal",
			function(): boolean
				v9 = math.min(#list, v9 + 1)
				show() -- inferred equivalent call
				return false
			end,
		},
		{
			"Select all",
			"primary",
			function(): boolean
				textBox:CaptureFocus()
				textBox.CursorPosition = #textBox.Text + 1
				textBox.SelectionStart = 1
				return false
			end,
		},
		{ "Close", "normal" },
	}
	if not keyboardEnabled then table.remove(buttons, 3) end
	VB_UI.dialog({
		title = "Notes: " .. (p.title or "Untitled"),
		width = 640,
		buttons = buttons,
		build = function(p2)
			VB_UI.list(p2, 6)
			v10 = text(p2, "", "caption", {
				tx = "Muted",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 18),
			})
			scroll = VB_UI.scroll(p2, {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, isPhone and 150 or 380),
			})
			textBox = new("TextBox", scroll, {
				Name = "Notes", Size = UDim2.new(1, -12, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, MultiLine = true,
				TextWrapped = true, TextEditable = false, ClearTextOnFocus = false,
				Interactable = keyboardEnabled, tx = "Text",
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			})
			VB_UI.style(textBox, "body")
			show() -- inferred equivalent call
		end,
	})
end
local flag = false
local function openNotes(p) -- 1 equivalent call inferred from this helper
	if flag then return end
	flag = true
	task.spawn(function()
		local success, result = pcall(function()
			v.toast("Loading...")
			local result = SheetPlayer.invoke({ action = "Notes", id = p.id })
			if not result.ok then
				v.toast(result.message, true)
				if result.gone then v.gone(p.id) end
				return
			end
			local decoded = VB_SheetsShared.decode(VB_SheetsShared.b64decode(result.data))
			if not (decoded and VB_SheetsShared.validate(decoded)) then
				v.toast("That recording is damaged.", true)
				return
			end
			local textPages = VB_SheetsShared.textPages(SheetPlayer.sheetLines(decoded), VB_SheetsShared.NOTES_PAGE)
			if v3.isOpen() then showNotes(p, textPages) end
		end)
		flag = false
		if not success then
			warn("[VB Sheets] notes failed: " .. tostring(result))
			v.toast("Could not show the notes.", true)
		end
	end)
end

local function openStrip(p) -- 1 equivalent call inferred from this helper
	task.spawn(function()
		v.toast("Loading...")
		local fetched, v9, v10 = SheetPlayer.fetch(p.id)
		if not fetched then
			v.toast(v9 or "Could not load that song.", true)
			if v10 then v.gone(p.id) end
			return
		end
		if SheetPlayer.localSession() then SheetPlayer.stop() end
		if SheetNotes.open(fetched.rec, p.title) then v.close() end
	end)
end
local function addNotes(list, p, p2)
	table.insert(list, p, {
		"Open notes",
		"sheets",
		nil,
		function()
			openStrip(p2) -- inferred equivalent call
		end,
	})
	table.insert(list, p + 1, {
		"Copy notes",
		"copy",
		nil,
		function()
			openNotes(p2) -- inferred equivalent call
		end,
	})
end

local function row(p, layoutOrder, data, data2)
	local v9 = v5 >= 780
	local v10 = v5 < 560
	local frame = new("Frame", p, {
		Name = "Song_" .. tostring(data.id),
		Size = UDim2.new(1, -8, 0, v10 and 116 or 64),
		LayoutOrder = layoutOrder,
		bg = "Raised",
		radius = 12,
	})
	local total = 10
	if data2.pick then
		local textButton = new("TextButton", frame, {
			Name = "Pick",
			Position = fromOffset(total - 4, 10),
			Size = fromOffset(44, 44),
		})
		textButton:SetAttribute("AccessibleName", "Select " .. (data.title or "song"))
		local frame2 = new("Frame", textButton, {
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = fromOffset(26, 26),
			bg = "Sunk",
			radius = 6,
			line = "Line",
		})
		local icon = VB_UI.icon(frame2, "check", 20, "OnAccent", {
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.fromScale(0.5, 0.5),
		})
		function data2.pick.paint()
			local visible = v2.sel[data.id] == true
			icon.Visible = visible
			tag(frame2, "Bg", visible and "Accent" or "Sunk")
		end
		data2.pick.paint()
		textButton.Activated:Connect(function()
			if v2.batch then return end
			v2.sel[data.id] = not v2.sel[data.id] or nil
			data2.pick.paint()
			data2.pick.changed()
		end)
		total += 44
	end
	iconButton(frame, "play", "Listen to " .. (data.title or "song"), function()
		v.begin(data, "preview")
	end, {
		name = "Preview",
		props = { Position = fromOffset(total, 10) },
	})
	total += 56

	local frame2 = new("Frame", frame, {
		Name = "Right",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, v10 and 64 or 10),
		Size = fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	VB_UI.list(frame2, 6, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	local total2 = 8
	local count = 0
	local function place(p2) -- 5 equivalent calls inferred from this helper
		count += 1
		total2 += p2 + 6
		return count
	end
	if v9 then
		local function cell(p2, xOffset, p3)
			local frame3 = new("Frame", frame2, {
				Size = fromOffset(xOffset, 44),
				LayoutOrder = place(xOffset), -- inferred equivalent call
			})
			if p3 then
				VB_UI.icon(frame3, p3, 18, "Muted", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromScale(0, 0.5),
				})
			end
			text(frame3, p2, "body", {
				tx = "Muted",
				Position = fromOffset(p3 and 26 or 0, 0),
				Size = UDim2.new(1, p3 and -26 or 0, 1, 0),
			})
		end
		cell(VB_SheetsShared.INSTRUMENT_NAMES[data.inst] or "?", 82, v6[data.inst])
		cell(VB_SheetsShared.fmtTime(data.dur or 0), 44)
		cell(level(data), 62) -- inferred equivalent call
	end
	if data2.status and v8[data.st] then
		local v11 = v8[data.st]
		local frame3 = new("Frame", frame2, {
			Name = "Status",
			Size = fromOffset(112, 24),
			LayoutOrder = place(112), -- inferred equivalent call
		})
		VB_UI.badge(frame3, v11[1], v11[2], v11[3])
	end
	local v11
	local function paintLike()
		if not (v11 and v11.Parent) then return end
		VB_UI.setButton(v11, {
			text = score(data.sc or 0), -- inferred equivalent call
		})
		v11:SetAttribute(
			"AccessibleName",
			(data.my == 1 and "Take back your like, " or "Like, ") .. score(data.sc or 0) -- inferred equivalent call
		)
		local v12 = data.my == 1
		tag(v11:FindFirstChild("Icon", true), "Ic", v12 and "Accent" or "Muted")
		tag(v11:FindFirstChild("Label", true), "Tx", v12 and "Accent" or "Text")
	end
	if data.sc ~= nil then
		v11 = button(frame2, {
			name = "Like",
			text = "0",
			icon = "like",
			kind = "quiet",
			size = fromOffset(74, 44),
			props = { LayoutOrder = place(74) }, -- inferred equivalent call
			on = function() cast(data, 1, paintLike) end,
		})
		paintLike()
	end
	for _, action in ipairs(data2.actions) do
		button(frame2, {
			name = "Action",
			text = action[1],
			icon = action[2],
			kind = action[3],
			size = fromOffset(action[5] or 132, 44),
			props = {
				LayoutOrder = place(action[5] or 132), -- inferred equivalent call
			},
			on = action[4],
		})
	end
	local v12 = data2.menu
	if data.sc ~= nil then
		local menu = data2.menu
		v12 = function()
			local clone = table.clone(menu)
			table.insert(clone, math.min(#clone + 1, 3), {
				data.my == -1 and "Take back dislike" or "Dislike",
				"dislike",
				nil,
				function() cast(data, -1, paintLike) end,
			})
			return clone
		end
	end
	local v13
	v13 = iconButton(frame2, "more", "More", function()
		VB_UI.menu(v13, type(v12) == "function" and v12() or v12)
	end, {
		name = "MoreButton",
		kind = "quiet",
		props = { LayoutOrder = place(44) }, -- inferred equivalent call
	})

	local v14 = {}
	if data.cn and v2.sub ~= "My Recordings" then v14[#v14 + 1] = "by " .. data.cn end
	if not v9 then
		v14[#v14 + 1] = ("%s · %s · %s"):format(
			VB_SheetsShared.INSTRUMENT_NAMES[data.inst] or "?",
			VB_SheetsShared.fmtTime(data.dur or 0),
			level(data) -- inferred equivalent call
		)
	end
	v14[#v14 + 1] = ago(data.ts)
	local v15 = data.sc ~= nil and v2.bests and v2.bests[data.id]
	if type(v15) == "table" then
		table.insert(v14, math.min(2, #v14 + 1), ("your best %s, %s%%"):format(tostring(v15.g), tostring(v15.p)))
	end
	if data2.status and data.st == "Rejected" and data.rr then v14 = { "Reason: " .. data.rr } end
	local udim = UDim2.new(1, -total - (v10 and 10 or total2 + 4), 0, 22)
	text(frame, data.title or "Untitled", "strong", {
		Name = "Title",
		Position = fromOffset(total, 9),
		Size = udim,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	text(frame, table.concat(v14, " · "), "caption", {
		Name = "Facts",
		tx = "Muted",
		Position = fromOffset(total, 32),
		Size = udim,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	return frame
end

local function canRemove(p) -- 2 equivalent calls inferred from this helper
	return p.by == localPlayer.UserId or v.isAdmin()
end
local function songList(yOffset)
	return VB_UI.scroll(v4, {
		Name = "List",
		Position = fromOffset(0, yOffset),
		Size = UDim2.new(1, 0, 1, -yOffset),
		pad = { 2, 2 },
	}, 6)
end
local function still(p) -- 4 equivalent calls inferred from this helper
	return v3.isOpen() and v2.sub == p
end
local function loading(p) -- 3 equivalent calls inferred from this helper
	VB_UI.empty(p, "clock", "Loading...")
end

local v9 = {}
local function fetch(key, p, fn) -- 3 equivalent calls inferred from this helper
	if v9[key] then return end
	v9[key] = true
	task.spawn(function()
		local result = SheetPlayer.invoke(p)
		if not result.ok and result.message == "Please wait a moment." then
			task.wait(1.1)
			result = SheetPlayer.invoke(p)
		end
		v9[key] = nil
		fn(result)
	end)
end
local function failed(p, message)
	local empty = VB_UI.empty(p, "warn", "Could not load the songs", message or "Try again in a moment.")
	button(empty, {
		text = "Try again",
		icon = "refresh",
		props = { LayoutOrder = 5 },
		on = function()
			local v10 = v2
			local v11 = v2
			v2.lib = nil
			v10.mine = nil
			v11.pend = nil
			SheetPages.render()
		end,
	})
end

local function libKey(): string -- 2 equivalent calls inferred from this helper
	return ("%d|%d|%s"):format(v2.page, v2.inst, v2.query)
end
local function reload() -- 5 equivalent calls inferred from this helper
	v2.lib = nil
	SheetPages.render()
end
local function clearFilters()
	local v10 = v2
	local v11 = v2
	v2.query = ""
	v10.inst = 1
	v11.page = 1
	reload() -- inferred equivalent call
end
local v10 = {
	Newest = function(p, p2): boolean
		local ts = p.ts or 0
		return (p2.ts or 0) < ts
	end, Oldest = function(p, p2): boolean return (p.ts or 0) < (p2.ts or 0) end,
	Top = function(p, p2): boolean
		if (p.sc or 0) ~= (p2.sc or 0) then
			local sc = p.sc or 0
			return (p2.sc or 0) < sc
		end
		local ts = p.ts or 0
		return (p2.ts or 0) < ts
	end,
	["A-Z"] = function(p, p2): boolean
		return tostring(p.title or ""):lower() < tostring(p2.title or ""):lower()
	end,
	Longest = function(p, p2): boolean
		local dur = p.dur or 0
		return (p2.dur or 0) < dur
	end,
}
local function browse()
	local rowH = VB_UI.rowH()
	local v11 = v5 >= 660
	local v12 = v11 and math.min(400, v5 * 0.46) or v5
	local function search(query) -- 2 equivalent calls inferred from this helper
		if query ~= v2.query then
			local v13 = v2
			v2.query = query
			v13.page = 1
			reload() -- inferred equivalent call
		end
	end
	local input, v13 = VB_UI.input(v4, {
		text = v2.query,
		hint = "Search songs",
		icon = "search",
		size = UDim2.new(1, -(v11 and v12 + 8 or 0) - 124 - 8, 0, rowH),
		on = function(query, fn)
			if fn then
				search(query) -- inferred equivalent call
			end
		end,
	})
	if v2.query == "" then
		input.Size -= fromOffset(36, 0)
		iconButton(v13, "right", "Search", function()
			search(input.Text) -- inferred equivalent call
		end, {
			kind = "quiet",
			px = rowH,
			props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
		})
	else
		input.Size -= fromOffset(36, 0)
		iconButton(v13, "close", "Clear the search", function()
			if v2.query ~= "" then
				local v14 = v2
				v2.query = ""
				v14.page = 1
				reload() -- inferred equivalent call
			end
		end, {
			kind = "quiet",
			px = rowH,
			props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
		})
	end
	local v14
	v14 = button(v4, {
		name = "Sort",
		text = v7[v2.sortIdx],
		label = "Sort: " .. v7[v2.sortIdx],
		icon = "down",
		size = fromOffset(124, rowH),
		props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
		on = function()
			local v15 = {}
			for i, v16 in ipairs(v7) do
				v15[i] = {
					v16,
					i == v2.sortIdx and "check" or nil,
					nil,
					function()
						v2.sortIdx = i
						SheetPages.render()
					end,
				}
			end
			VB_UI.menu(v14, v15)
		end,
	})
	local segment = VB_UI.segment(v4, {
		{ 1, "All" },
		{ 2, "Guitar" },
		{ 3, "Bass" },
		{ 4, "Drums" },
		{ 5, "Piano" },
	}, function(inst)
		if inst ~= v2.inst then
			local v15 = v2
			v2.inst = inst
			v15.page = 1
			reload() -- inferred equivalent call
		end
	end, {
		Size = fromOffset(v12, rowH),
		AnchorPoint = Vector2.new(v11 and 1 or 0, 0),
		Position = v11 and UDim2.new(1, -132, 0, 0) or fromOffset(0, rowH + 8),
	})
	segment(v2.inst)
	local v15 = v11 and rowH + 10 or rowH * 2 + 18
	local key = libKey() -- inferred equivalent call

	local lib = v2.lib
	local v16 = lib and lib.key == key and os.clock() - lib.at < 60
	local v17 = v2.query ~= "" or v2.inst > 1
	if v16 and lib.res.ok and v17 and #lib.res.cards > 0 then
		text(
			v4,
			("%d song%s found"):format(lib.res.total or #lib.res.cards, (lib.res.total or 0) == 1 and "" or "s"),
			"body",
			{ tx = "Muted", Position = fromOffset(2, v15), Size = fromOffset(220, rowH) }
		)
		button(v4, {
			text = "Clear filters",
			icon = "close",
			kind = "quiet",
			size = fromOffset(140, rowH),
			props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, v15) },
			on = clearFilters,
		})
		v15 += rowH + 4
	end
	local v18 = songList(v15)
	if not v16 then
		loading(v18) -- inferred equivalent call

		fetch( -- inferred equivalent call
			"Catalog " .. key,
			{ action = "Catalog", page = v2.page, inst = v2.inst > 1 and v2.inst - 1 or nil, query = v2.query },
			function(res)
				if libKey() ~= key then -- inferred equivalent call
					return
				end
				v2.lib = { key = key, res = res, at = os.clock() }
				if still("Browse") then -- inferred equivalent call
					SheetPages.render()
				end
			end
		)
	elseif not lib.res.ok then
		failed(v18, lib.res.message)
	elseif #lib.res.cards == 0 then
		local empty = VB_UI.empty(
			v18,
			"search",
			v17 and "No songs found" or "No shared songs yet",
			v17 and "Try another word or another instrument." or "Record one and send it for review."
		)
		if v17 then
			button(empty, {
				text = "Clear filters",
				icon = "close",
				size = fromOffset(160, rowH),
				props = { LayoutOrder = 5 },
				on = clearFilters,
			})
		else
			button(empty, {
				text = "Record",
				icon = "record",
				kind = "primary",
				props = { LayoutOrder = 5 },
				on = function() SheetPages.go("Record") end,
			})
		end
	else
		if v2.bests == nil and not v2.bestsLoading then
			v2.bestsLoading = true
			task.spawn(function()
				local result = SheetPlayer.invoke({ action = "PlayBests" })
				v2.bestsLoading = nil
				v2.bests = result.ok and result.best or {}
				if
					next(v2.bests)
					and still("Browse") -- inferred equivalent call
					and not game:GetService("UserInputService"):GetFocusedTextBox()
				then
					SheetPages.render()
				end
			end)
		end
		local clone = table.clone(lib.res.cards)
		table.sort(clone, v10[v7[v2.sortIdx]])
		for i, v19 in ipairs(clone) do
			local menu = {
				{
					"Play it for me",
					"wand",
					nil,
					function() v.begin(v19, "auto") end,
				},
				{
					"Top 10",
					"trophy",
					nil,
					function() openTop(v19) end,
				},
			}
			if canRemove(v19) then -- inferred equivalent call
				menu[3] = {
					"Remove",
					"trash",
					"danger",
					function() confirmRemove(v19) end,
				}
			end
			addNotes(menu, 1, v19)
			row(v18, i, v19, {
				actions = {
					{
						"Play along",
						"note",
						nil,
						function() v.begin(v19, "guide") end,
					},
				},
				menu = menu,
			})
		end
		if v2.page > 1 or lib.res.hasMore then
			local frame = new("Frame", v18, {
				Name = "Pager",
				Size = UDim2.new(1, -8, 0, 52),
				LayoutOrder = #clone + 1,
			})
			VB_UI.list(frame, 12, true, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
			local function turn(p) -- 2 equivalent calls inferred from this helper
				v2.page += p
				reload() -- inferred equivalent call
			end
			button(frame, {
				text = "Previous",
				icon = "back",
				disabled = v2.page <= 1,
				props = { LayoutOrder = 1 },
				on = function()
					turn(-1) -- inferred equivalent call
				end,
			})
			text(frame, "Page " .. v2.page, "strong", { LayoutOrder = 2 })
			button(frame, {
				text = "Next",
				icon = "next",
				disabled = not lib.res.hasMore,
				props = { LayoutOrder = 3 },
				on = function()
					turn(1) -- inferred equivalent call
				end,
			})
		end
	end
end

local function mySongs()
	local v11 = songList(0)
	local mine = v2.mine
	if not mine or os.clock() - mine.at > 30 then
		loading(v11) -- inferred equivalent call

		fetch("Mine", { action = "Mine" }, function(res) -- inferred equivalent call
			v2.mine = { res = res, at = os.clock() }
			if still("My Recordings") then -- inferred equivalent call
				SheetPages.render()
			end
		end)
		return
	end
	if not mine.res.ok then
		failed(v11, mine.res.message)
		return
	end
	local cards = mine.res.cards
	if #cards == 0 then
		local empty = VB_UI.empty(
			v11,
			"mic",
			"You have no songs yet",
			"Record what you play, then keep it or share it."
		)
		button(empty, {
			text = "Record",
			icon = "record",
			kind = "primary",
			props = { LayoutOrder = 5 },
			on = function() SheetPages.go("Record") end,
		})
		return
	end
	for i = #cards, 1, -1 do
		local card = cards[i]
		local v12 = {
			"Play along",
			"note",
			nil,
			function() v.begin(card, "guide") end,
		}
		local menu = ({})
		local v13 = v12
		if card.st == "Draft" then
			menu[1] = v12
			v13 = {
				"Send for review",
				"upload",
				nil,
				function()
					local result = SheetPlayer.invoke({ action = "SubmitDraft", id = card.id })
					v.toast(result.message, not result.ok)
					v2.mine = nil
					SheetPages.render()
				end,
				180,
			}
		elseif card.st == "Approved" then
			menu[1] = {
				"Play it for me",
				"wand",
				nil,
				function() v.begin(card, "auto") end,
			}
		end
		addNotes(menu, #menu + 1, card)
		menu[#menu + 1] = {
			"Remove",
			"trash",
			"danger",
			function() confirmRemove(card) end,
		}
		row(v11, #cards - i + 1, card, { actions = { v13 }, menu = menu, status = true })
	end
end

local function startAgain() -- 1 equivalent call inferred from this helper
	v2.creating = nil
	local v11, v12 = v.startRecording()
	if not v11 then
		v.toast(v12, true)
		SheetPages.render()
		return
	end
	v.close()
	v.toast("Recording! Play now.")
end
local function record()
	local scroll = VB_UI.scroll(v4, {
		pad = { 2, 2 },
	}, 12)
	if v.recorder.on then
		VB_UI.empty(scroll, "record", "Recording", "Use the red button at the top of the screen to stop.")
		return
	end
	local creating = v2.creating
	if not creating then
		local heldInstrument = SheetPlayer.heldInstrument()
		local v11 = v5 >= 640
		local box = VB_UI.box(scroll, { Name = "Steps", LayoutOrder = 1 })
		VB_UI.list(box, 10, v11, v11 and { VerticalAlignment = Enum.VerticalAlignment.Top } or nil)
		for i, v12 in ipairs({
			{
				"Take an instrument",
				v6[heldInstrument or 1],
				"Hold a guitar or bass, or sit at a drum kit or keyboard.",
			},
			{ "Press start and play", "record", "The recording begins with your first note." },
			{
				"Stop, name it, save it",
				"save",
				"Press the red button at the top of the screen to stop.",
			},
		}) do
			local v13 = v11 and VB_UI.device ~= "phone"
			local frame = new("Frame", box, {
				Name = "Step" .. i,
				LayoutOrder = i,
				Size = v11 and UDim2.new(1 / 3, -7, 0, v13 and 190 or 116) or UDim2.new(1, -8, 0, 92),
				bg = "Raised",
				radius = 12,
				pad = { 16, if v13 then 18 else 12 },
			})
			if v13 then VB_UI.icon(frame, v12[2], 44, "Muted") end

			local v14 = if v13 then 62 else 0
			text(frame, tostring(i), "number", {
				tx = "Accent",
				Position = fromOffset(0, v14),
				Size = fromOffset(24, 26),
			})
			text(frame, v12[1], v13 and "heading" or "strong", {
				Position = fromOffset(24, v14),
				Size = UDim2.new(1, -24, 0, 26),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			para(frame, v12[3], "body", {
				Position = fromOffset(0, v14 + 32),
				TextYAlignment = Enum.TextYAlignment.Top,
			})
		end
		local box2 = VB_UI.box(scroll, { Name = "Start", LayoutOrder = 2 })
		VB_UI.list(box2, 14, true)
		button(box2, {
			text = "Start recording",
			icon = "record",
			kind = "primary",
			disabled = heldInstrument == nil,
			size = fromOffset(210, VB_UI.rowH() + 8),
			props = { LayoutOrder = 1 },
			on = startAgain,
		})
		if heldInstrument then
			VB_UI.icon(box2, v6[heldInstrument], 24, "Good", { LayoutOrder = 2 })
			text(box2, VB_SheetsShared.INSTRUMENT_NAMES[heldInstrument] .. " is ready", "strong", { LayoutOrder = 3 })
		else
			VB_UI.icon(box2, "info", 22, "Muted", { LayoutOrder = 2 })
			text(box2, "Take an instrument first", "strong", { LayoutOrder = 3, tx = "Muted" })
		end
		para(
			scroll,
			("Save a draft anytime. You can send songs for review after over 3 hours of active play.\nUp to %d minutes and %d notes (drums %d, piano about %d)."):format(
				LIMITS.MAX_DURATION // 60,
				LIMITS.MAX_EVENTS,
				LIMITS.MAX_EVENTS_DRUMS,
				LIMITS.MAX_EVENTS_PIANO // 2
			),
			"caption",
			{ LayoutOrder = 3 }
		)
		return
	end
	local rec = creating.rec
	local summary = VB_SheetsShared.summary(creating.rec)
	local box = VB_UI.box(scroll, { LayoutOrder = 1 })
	VB_UI.list(box, 10, true)
	VB_UI.icon(box, v6[rec.instrument], 24, "Accent", { LayoutOrder = 1 })
	text(
		box,
		("%s · %s · %d notes"):format(
			VB_SheetsShared.INSTRUMENT_NAMES[rec.instrument],
			VB_SheetsShared.fmtTime(summary.dur),
			summary.n
		),
		"heading",
		{ LayoutOrder = 2 }
	)
	if creating.reason then para(scroll, creating.reason, "body", { LayoutOrder = 2 }) end
	if not creating.ok then
		para(scroll, creating.msg or "This recording can not be saved.", "strong", { LayoutOrder = 3, tx = "Bad" })
	else
		local frame = new("Frame", scroll, {
			LayoutOrder = 3,
			Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
		})
		local input = VB_UI.input(frame, {
			text = v2.title,
			hint = "Name your song",
			icon = "edit",
			size = UDim2.new(1, -198, 1, 0),
			live = function(title) v2.title = title end,
		})
		input:SetAttribute("AccessibleName", "Name of the song")
		local v11
		v11 = button(frame, {
			name = "Genre",
			text = VB_SheetsShared.GENRES[v2.genreIdx],
			icon = "tag",
			size = UDim2.new(0, 190, 1, 0),
			props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
			on = function()
				local v12 = {}
				for i, genre in ipairs(VB_SheetsShared.GENRES) do
					v12[i] = {
						genre,
						i == v2.genreIdx and "check" or nil,
						nil,
						function()
							v2.genreIdx = i
							VB_UI.setButton(v11, { text = genre })
						end,
					}
				end
				VB_UI.menu(v11, v12)
			end,
		})
		local box2 = VB_UI.box(scroll, { LayoutOrder = 5 })
		VB_UI.list(box2, 8, true, { Wraps = true })
		local flag2 = false
		local function save(submit)
			if flag2 then return end
			if #v2.title < 2 then
				v.toast("Please give the recording a name first.", true)
				return
			end
			flag2 = true
			v.toast("Saving...")
			local result = SheetPlayer.invoke({
				action = "Save",
				title = v2.title,
				genre = VB_SheetsShared.GENRES[v2.genreIdx],
				data = VB_SheetsShared.b64encode(VB_SheetsShared.encode(rec)),
				submit = submit,
			})
			flag2 = false
			v.toast(result.message, not result.ok)
			if result.ok then
				local v12 = v2
				local v13 = v2
				v2.creating = nil
				v12.title = ""
				v13.mine = nil
				SheetPages.go("My Recordings")
			end
		end
		button(box2, {
			text = "Save draft",
			icon = "save",
			kind = "primary",
			size = fromOffset(150, VB_UI.rowH() + 4),
			props = { LayoutOrder = 1 },
			on = function() save(false) end,
		})
		button(box2, {
			text = "Send for review",
			icon = "upload",
			size = fromOffset(190, VB_UI.rowH() + 4),
			props = { LayoutOrder = 2 },
			on = function() save(true) end,
		})
		button(box2, {
			text = "Listen",
			icon = "play",
			size = fromOffset(120, VB_UI.rowH() + 4),
			props = { LayoutOrder = 3 },
			on = function()
				local v12, v13 = SheetPlayer.startPreview({ rec = rec }, { title = "Your recording", speed = 1 })
				if not v12 then v.toast(v13, true) end
			end,
		})
		para(
			scroll,
			"A draft is only for you. Admins check songs you send for review; approved songs show in Browse.",
			"caption",
			{ LayoutOrder = 5 }
		)
	end
	local box2 = VB_UI.box(scroll, { LayoutOrder = 6 })
	VB_UI.list(box2, 8, true, { Wraps = true })
	local function lose(title, p, fn)
		if not creating.ok then
			fn()
			return
		end
		VB_UI.dialog({
			title = title,
			text = "The recording you just made is not saved. It will be gone.",
			buttons = {
				{ "Cancel", "normal" },
				{ p, "danger", fn },
			},
		})
	end
	button(box2, {
		text = "Record again",
		icon = "refresh",
		size = fromOffset(170, VB_UI.rowH()),
		props = { LayoutOrder = 1 },
		on = function()
			lose("Record again?", "Record again", function()
				SheetPlayer.stop()
				startAgain() -- inferred equivalent call
			end)
		end,
	})
	button(box2, {
		text = "Discard",
		icon = "trash",
		kind = "danger",
		size = fromOffset(130, VB_UI.rowH()),
		props = { LayoutOrder = 2 },
		on = function()
			lose("Discard this recording?", "Discard", function()
				SheetPlayer.stop()
				v2.creating = nil
				SheetPages.render()
			end)
		end,
	})
end

local function review()
	local rowH = VB_UI.rowH()
	VB_UI.input(v4, {
		text = v2.reason,
		hint = "Reason when you reject (optional, the player sees it)",
		icon = "edit",
		live = function(reason) v2.reason = reason end,
	})
	local v11 = songList(rowH * 2 + 18)
	local pend = v2.pend
	if not pend or os.clock() - pend.at > 20 and not v2.batch then
		loading(v11) -- inferred equivalent call

		fetch("Pending", { action = "Pending" }, function(res) -- inferred equivalent call
			v2.pend = { res = res, at = os.clock() }
			if still("Review") then -- inferred equivalent call
				SheetPages.render()
			end
		end)
		return
	end
	if not pend.res.ok then
		failed(v11, pend.res.message)
		return
	end
	local cards = pend.res.cards
	local idSet = {}
	if #cards == 0 then
		VB_UI.empty(v11, "check", "Nothing to review", "New songs show here when players send them.")
		return
	end
	for _, card in ipairs(cards) do
		idSet[card.id] = true
	end
	for k in pairs(v2.sel) do
		if not idSet[k] then v2.sel[k] = nil end
	end
	local function picked()
		local cards2 = {}
		for _, card in ipairs(cards) do
			if v2.sel[card.id] then cards2[#cards2 + 1] = card end
		end
		return cards2
	end

	local frame = new("Frame", v4, {
		Name = "Selection",
		Position = fromOffset(0, rowH + 8),
		Size = UDim2.new(1, 0, 0, rowH),
	})
	local v12 = {}
	local v13 = {}
	local v14
	local function paintBar()
		local count = #picked()
		VB_UI.setButton(v14, {
			text = count == #cards and "Clear" or "Select all",
		})
		for k, v15 in pairs(v13) do
			local v16 = if k == "Delete" then "Remove" else k
			VB_UI.setButton(v15, {
				text = count > 0 and ("%s (%d)"):format(v16, count) or k ~= "Delete" and v16 .. " all" or v16,
				disabled = v2.batch or count == 0 and k == "Delete",
			})
		end
	end
	local function place(p) -- 1 equivalent call inferred from this helper
		return UDim2.new(0.25, -6, 1, 0), {
			Position = UDim2.new((p - 1) * 0.25, p > 1 and 2 or 0, 0, 0),
		}
	end

	local size, props = place(1) -- inferred equivalent call
	v14 = button(frame, {
		text = "Select all",
		size = size,
		props = props,
		on = function()
			if v2.batch then return end
			local v15 = #picked() == #cards
			for _, card in ipairs(cards) do
				v2.sel[card.id] = not v15 or nil
			end
			for _, v16 in ipairs(v12) do
				v16.paint()
			end
			paintBar()
		end,
	})
	for i, v15 in ipairs({
		{ "Approve", "good" },
		{ "Reject", "normal" },
		{
			"Delete",
			"danger",
		},
	}) do
		local size2, props2 = place(i + 1)
		v13[v15[1]] = button(frame, {
			text = v15[1],
			kind = v15[2],
			size = size2,
			props = props2,
			on = function()
				local v16 = picked()
				if #v16 == 0 and v15[1] ~= "Delete" then v16 = table.clone(cards) end
				if #v16 == 0 then return end
				local v17 = v.BATCH[v15[1]]
				local v18 = if v15[1] == "Delete" then "Remove" else v15[1]
				VB_UI.dialog({
					title = ("%s %d song%s?"):format(v18, #v16, #v16 == 1 and "" or "s"), text = v17.note,
					buttons = {
						{ "Cancel", "normal" },
						{
							v18,
							v15[1] == "Approve" and "primary" or "danger",
							function()
								v.batch(v16, v15[1])
								SheetPages.render()
							end,
						},
					},
				})
			end,
		})
	end
	local v15 = 0
	local function decide(card, decision)
		if v2.batch then return end
		local result = SheetPlayer.invoke({
			action = "Review",
			id = card.id,
			decision = decision,
			reason = decision == "Reject" and v2.reason or nil,
		})
		v.toast(result.message, not result.ok)
		v2.pend = nil
		v2.lib = nil
		SheetPages.render()
	end
	local v16
	local function draw()
		if v16 then
			v16:Destroy()
			v16 = nil
		end
		for i = v15 + 1, math.min(#cards, v15 + 30) do
			local card = cards[i]
			local pick = { changed = paintBar }
			v12[#v12 + 1] = pick
			local menu = {
				{
					"Play along",
					"note",
					nil,
					function() v.begin(card, "guide") end,
				},
			}
			if canRemove(card) then -- inferred equivalent call
				menu[2] = {
					"Remove",
					"trash",
					"danger",
					function() confirmRemove(card) end,
				}
			end
			row(v11, i, card, {
				pick = pick, status = card.st == "Approved", menu = menu,
				actions = {
					{
						"Approve",
						nil,
						"good",
						function() decide(card, "Approve") end,
						96,
					},
					{
						"Reject",
						nil,
						nil,
						function() decide(card, "Reject") end,
						86,
					},
				},
			})
		end
		v15 = math.min(#cards, v15 + 30)
		if v15 < #cards then
			v16 = button(v11, {
				text = ("Show more (%d left)"):format(#cards - v15),
				size = UDim2.new(1, -8, 0, rowH),
				props = {
					LayoutOrder = #cards + 1,
				},
				on = draw,
			})
		end
	end
	draw()
	paintBar()
end

function SheetPages.render()
	if not v4 then return end
	VB_UI.closeMenu()
	if v2.sub == "Review" and not v.isAdmin() then v2.sub = "Browse" end
	v3.body.Nav.Nav_Review.Visible = v.isAdmin()
	nav(v2.sub)
	VB_UI.clear(v4)
	if v2.sub == "Browse" then
		browse()
	elseif v2.sub == "My Recordings" then
		mySongs()
	elseif v2.sub == "Record" then
		record()
	else
		review()
	end
end
function SheetPages.go(sub)
	v2.sub = sub
	SheetPages.render()
end
function SheetPages.build(p, p2)
	local ui = p2.ui
	v3 = p
	v = p2
	v2 = ui
	local v11
	nav, v11 = v3.nav({
		{ "Browse", "Browse", "search" },
		{ "My Recordings", "My songs", "sheets" },
		{ "Record", "Record", "record" },
		{ "Review", "Review", "shield" },
	}, function(p3)
		if p3 == "My Recordings" then
			v2.mine = nil
		elseif p3 == "Review" then
			v2.pend = nil
		end
		SheetPages.go(p3)
	end)
	local frame = new("Frame", v11, { Name = "Page", Size = UDim2.fromScale(1, 1) })
	local frame2 = new("Frame", v11, {
		Name = "Player",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 58),
		Visible = false,
	})
	SheetDock.slot(frame2, function(visible)
		if frame2.Visible == visible then return end
		frame2.Visible = visible
		frame.Size = UDim2.new(1, 0, 1, visible and -66 or 0)
	end)
	local lastValue
	v3.onLayout(function(p3)
		local v12 = if p3 == "phone" then 20 else 32
		local v13 = if p3 == "phone" then 76 elseif p3 == "tablet" then 150 else 190
		v5 = v3.size.X - v12 - v13 - 12
		if v4 and lastValue ~= v5 and v3.isOpen() then task.defer(SheetPages.render) end
		lastValue = v5
	end)
	v4 = frame
end
return SheetPages