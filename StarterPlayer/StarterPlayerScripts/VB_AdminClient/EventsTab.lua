local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))
local VB_Limited = require(ReplicatedStorage:WaitForChild("VB_Limited"))
local tag = VB_UI.sheet.tag

return function(data)
	local page = data.page
	local status = data.status
	local function left(p): string -- 1 equivalent call inferred from this helper
		p = math.max(0, math.floor(p))
		return ("%dd %dh %dm"):format(p // 86400, p % 86400 // 3600, p % 3600 // 60)
	end
	local function ask(title, text, p, p2, fn)
		VB_UI.dialog({
			title = title,
			text = text,
			buttons = {
				{ "Cancel", "normal" },
				{ p, p2, fn },
			},
		})
	end
	local function block(layoutOrder, p)
		local box = VB_UI.box(page, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, -8, 0, 0),
			bg = "Raised",
			radius = 12,
			pad = { 16, 14 },
		})
		box.BackgroundTransparency = 0
		VB_UI.list(box, 8)
		VB_UI.text(box, p, "heading", { LayoutOrder = 1 })
		local para = VB_UI.para(box, "", "body", { LayoutOrder = 2 })
		local para2 = VB_UI.para(box, "", "strong", { LayoutOrder = 3 })
		local frame = VB_UI.new("Frame", box, {
			LayoutOrder = 4,
			Size = UDim2.new(1, 0, 0, VB_UI.rowH() + 2),
		})
		VB_UI.list(frame, 8, true)
		local function add(text, icon, kind, layoutOrder2, on)
			return VB_UI.button(frame, {
				text = text,
				icon = icon,
				kind = kind,
				size = UDim2.new(0.5, -4, 1, 0),
				props = { LayoutOrder = layoutOrder2 },
				on = on,
			})
		end
		return para, para2, add
	end
	local function answer(success, result) -- 2 equivalent calls inferred from this helper
		status(
			success and type(result) == "table" and result.message or "Failed.",
			success and type(result) == "table" and result.ok == true
		)
	end

	local days = 14
	local box = VB_UI.box(page, { LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 0) })
	VB_UI.list(box, 6)
	VB_UI.text(box, "When you switch one on, it runs for", "strong", { LayoutOrder = 1 })
	VB_UI.segment(box, {
		{ 3, "3 days" },
		{ 7, "7 days" },
		{ 14, "14 days" },
		{ 30, "30 days" },
		{ 0, "Until I stop it" },
	}, function(p) days = p end, { LayoutOrder = 2 })(days)
	local v = {}
	local entries = {}
	for _, v2 in ipairs(VB_SkinCatalog.list()) do
		if v2.LimitedSale and not (v2.LimitedSale.Of or v2.LimitedSale.Always) then
			v[#v + 1] = v2
			if v2.LimitedSale.Cap then entries[#entries + 1] = v2 end
		end
	end
	table.sort(
		v,
		function(a, b): boolean
			return if a.LimitedSale.Free ~= b.LimitedSale.Free
				then a.LimitedSale.Free == true
				else a.DisplayName < b.DisplayName
		end
	)
	local v2 = {}
	local function paintLim() -- 2 equivalent calls inferred from this helper
		for _, v3 in ipairs(v2) do
			v3()
		end
	end
	local function limCall(p, skinId, p2) -- 3 equivalent calls inferred from this helper
		local VB_LimitedSale = ReplicatedStorage:FindFirstChild("VB_LimitedSale")
		local success, result = pcall(function()
			return VB_LimitedSale and VB_LimitedSale:InvokeServer(p, skinId, p2)
		end)
		if p ~= "list" or not success or type(result) ~= "table" or not result.ok then
			answer(success, result) -- inferred equivalent call
		end
		return success and result
	end
	for i, name in ipairs(v) do
		local limitedSale = name.LimitedSale
		local v3, v4, add = block(2 + i, (limitedSale.Free and "Free event: " or "Limited sale: ") .. name.DisplayName)
		v3.Text = (if limitedSale.Free then limitedSale.Steps and "Free for everyone who favorites and likes the game" or "Free for everyone" else ("%d R$%s · %s"):format(
				limitedSale.Robux,
				limitedSale.Coins and " or " .. VB_UI.commas(limitedSale.Coins) .. " coins" or "",
				limitedSale.Cap and limitedSale.Cap .. " numbered copies" or "no copy limit"
			))
			.. (limitedSale.AllFinishes and " · with every finish." or ".")
		local v5 = add(
			"Turn on",
			"play",
			"normal",
			1,
			function()
				ask(
					"Turn it on?",
					name.DisplayName
						.. (days == 0 and " stays on until you turn it off" or (" runs for %d days"):format(days))
						.. ", on ALL servers.",
					"Turn on",
					"primary",
					function()
						limCall("start", name.SkinId, days) -- inferred equivalent call
					end
				)
			end
		)
		local v6 = add(
			"Turn off",
			"stop",
			"danger",
			2,
			function()
				ask(
					"Turn it off?",
					name.DisplayName .. " stops on ALL servers. You can turn it on again at any time.",
					"Turn off",
					"danger",
					function()
						limCall("stop", name.SkinId) -- inferred equivalent call
					end
				)
			end
		)
		v2[#v2 + 1] = function()
			local disabled = VB_Limited.on(name)
			local v7 = VB_Limited.left(name) == 0
			v4.Text = (disabled and "On, " .. VB_Limited.endText(name, left) or "Off")
				.. (limitedSale.Cap and (" · sold %d / %d"):format(VB_Limited.sold(name), limitedSale.Cap) or "")
				.. (v7 and " · SOLD OUT" or "")
			tag(v4, "Tx", v7 and "Bad" or disabled and "Good" or "Muted")
			VB_UI.setButton(v5, { disabled = disabled })
			VB_UI.setButton(v6, { disabled = not disabled })
		end
	end

	local VB_Xmas = VB_Limited.folder:WaitForChild("VB_Xmas", 10)
	local v3, v4, add = block(2, "Map event: Christmas")
	v3.Text = "Snow, a big tree, lights and decorations, and a sleigh that flies over the yard every 3 minutes."
	local function send(on) -- 2 equivalent calls inferred from this helper
		local success, result = pcall(function()
			return ReplicatedStorage.VB_AdminRemotes.Action:InvokeServer({ command = "xmas", on = on, days = days })
		end)
		answer(success, result) -- inferred equivalent call
	end
	local v5 = add(
		"Turn on",
		"play",
		"normal",
		1,
		function()
			ask(
				"Turn it on?",
				"Christmas"
					.. (days == 0 and " stays on until you turn it off" or (" runs for %d days"):format(days))
					.. ", on ALL servers.",
				"Turn on",
				"primary",
				function()
					send(true) -- inferred equivalent call
				end
			)
		end
	)
	local v6 = add(
		"Turn off",
		"stop",
		"danger",
		2,
		function()
			ask(
				"Turn it off?",
				"The decorations disappear on ALL servers. You can turn it on again at any time.",
				"Turn off",
				"danger",
				function()
					send(false) -- inferred equivalent call
				end
			)
		end
	)
	v2[#v2 + 1] = function()
		local v7 = (VB_Xmas and VB_Xmas:GetAttribute("Ends") or 0) - workspace:GetServerTimeNow()
		local disabled = v7 > 0
		v4.Text = not disabled and "Off" or v7 > 94608000 and "On, no end date" or "On, ends in " .. left(v7) -- inferred equivalent call
		tag(v4, "Tx", disabled and "Good" or "Muted")
		VB_UI.setButton(v5, { disabled = disabled })
		VB_UI.setButton(v6, { disabled = not disabled })
	end

	VB_Limited.changed(paintLim)

	local v7 = entries[1]
	local load
	local frame = VB_UI.new("Frame", page, {
		LayoutOrder = 100,
		Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
	})
	VB_UI.text(frame, "Limited copies", "heading", { Size = UDim2.new(1, -140, 1, 0) })
	local v8 = {}
	for i, v9 in ipairs(entries) do
		v8[i] = { v9.SkinId, v9.DisplayName }
	end
	VB_UI.segment(page, v8, function(p)
		v7 = VB_SkinCatalog.get(p)
		load()
	end, {
		LayoutOrder = 101,
		Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
	})(v7.SkinId)
	local box2 = VB_UI.box(page, { LayoutOrder = 102, Size = UDim2.new(1, -8, 0, 0) })
	VB_UI.list(box2, 6)
	local function row(layoutOrder, p, formatted, tx, p2)
		local frame2 = VB_UI.new("Frame", box2, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 56),
			bg = "Raised",
			radius = 9,
		})
		VB_UI.text(frame2, p, "strong", {
			tx = tx,
			Position = UDim2.fromOffset(12, 7),
			Size = UDim2.new(1, -140, 0, 22),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		VB_UI.text(frame2, formatted, "caption", {
			tx = "Muted",
			Position = UDim2.fromOffset(12, 29),
			Size = UDim2.new(1, -140, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		if p2 then
			local skinId = v7.SkinId
			VB_UI.button(frame2, {
				text = "Give",
				icon = "gift",
				size = UDim2.fromOffset(110, 44),
				props = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0) },
				on = function()
					ask("Give a copy?", p .. " gets a numbered copy past the cap.", "Give", "primary", function()
						limCall("give", skinId, p2) -- inferred equivalent call
						task.delay(1.5, load)
					end)
				end,
			})
		end
	end
	function load()
		local previousValue = v7
		local result = limCall("list", previousValue.SkinId)
		if previousValue ~= v7 then return end
		VB_UI.clear(box2)
		if type(result) ~= "table" or not result.ok then
			VB_UI.empty(box2, "warn", "Could not load the list", "Owner only. Press Refresh to try again.")
			return
		end
		if #result.rows == 0 then VB_UI.empty(box2, "tag", "No copies yet") end
		for i, row2 in ipairs(result.rows) do
			row(
				i,
				("#%02d  %s"):format(row2.serial, tostring(row2.name)),
				("%d · %s UTC · %s%s"):format(
					row2.userId,
					os.date("!%Y-%m-%d %H:%M", row2.at or 0),
					row2.how == "given" and "GIVEN" or "BOUGHT",
					row2.online and " · ONLINE" or ""
				),
				row2.online and "Good" or "Text"
			)
		end
		if #result.waiting > 0 then
			VB_UI.para(box2, "Paid but no copy left. Decide: give a copy past the cap, or refund them.", "strong", {
				tx = "Bad",
				LayoutOrder = 1000,
			})
			for i, v9 in ipairs(result.waiting) do
				row(
					1000 + i,
					tostring(v9.name),
					("%d · %s UTC"):format(v9.userId, os.date("!%Y-%m-%d %H:%M", v9.at or 0)),
					"Text",
					v9.userId
				)
			end
		end
	end
	VB_UI.button(frame, {
		text = "Refresh",
		icon = "refresh",
		size = UDim2.new(0, 130, 1, 0),
		props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
		on = function() load() end,
	})
	paintLim() -- inferred equivalent call

	data.onShow(function()
		paintLim() -- inferred equivalent call
		task.spawn(load)
	end)
end