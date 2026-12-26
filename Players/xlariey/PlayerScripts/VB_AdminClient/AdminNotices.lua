local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local new = VB_UI.new
local text = VB_UI.text
local para = VB_UI.para
local tag = VB_UI.sheet.tag
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

return function(instance)
	local _, v = VB_UI.screen({ name = "VB_AdminNotice", layer = 40 })
	local frame = new("Frame", v, {
		Name = "Notice",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.new(0.9, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		bg = "Surface",
		radius = 12,
		pad = { 16, 12 },
		Visible = false,
	})
	new("UISizeConstraint", frame, { MaxSize = Vector2.new(500, math.huge) })
	local line = VB_UI.line(frame, "Line", 1)
	VB_UI.shadow(frame, 6, 18, 0.5)
	local icon = VB_UI.icon(frame, "megaphone", 26, "Accent")
	local box = VB_UI.box(frame, { Position = fromOffset(40, 0), Size = UDim2.new(1, -40, 0, 0) })
	VB_UI.list(box, 2)
	local v2 = text(box, "", "strong", { tx = "Accent", LayoutOrder = 1 })
	local v3 = para(box, "", "body", { tx = "Text", LayoutOrder = 2 })
	local count = 0
	instance:WaitForChild("Notice").OnClientEvent:Connect(function(p, text2)
		if type(text2) ~= "string" then return end
		count += 1
		local previousCount = count
		local isWarning = p == "warning"
		v2.Text = isWarning and "WARNING FROM AN ADMINISTRATOR" or "ANNOUNCEMENT"
		tag(v2, "Tx", isWarning and "Bad" or "Accent")
		tag(icon, "Ic", isWarning and "Bad" or "Accent")
		tag(line, "Ln", isWarning and "Bad" or "Line")
		VB_UI.setIcon(icon, isWarning and "warn" or "megaphone")
		v3.Text = text2
		frame.Position = UDim2.new(0.5, 0, 0, -160)
		frame.Visible = true
		VB_UI.motion.to(frame, 0.3, { Position = UDim2.new(0.5, 0, 0, 12) })
		task.delay(if isWarning then 9 else 7, function()
			if previousCount ~= count then return end
			VB_UI.motion.to(frame, 0.2, { Position = UDim2.new(0.5, 0, 0, -160) })
			task.wait(0.22)
			if previousCount == count then frame.Visible = false end
		end)
	end)

	local poll = instance:WaitForChild("Poll", 10)
	if not poll then return end
	local _, v4 = VB_UI.screen({ name = "VB_AdminPoll", layer = 41 })
	local frame2 = new("Frame", v4, {
		Name = "Poll",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.45, 0),
		Size = fromOffset(290, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		bg = "Surface",
		radius = 12,
		line = "Line",
		pad = 14,
		Active = true,
		Visible = false,
	})
	VB_UI.shadow(frame2, 6, 18, 0.5)
	VB_UI.list(frame2, 8)
	local v5 = text(frame2, "", "caption", { tx = "Muted", LayoutOrder = 1 })
	local v6 = para(frame2, "", "heading", { tx = "Text", LayoutOrder = 2 })
	local box2 = VB_UI.box(frame2, { LayoutOrder = 3 })
	VB_UI.list(box2, 6)
	local v7 = para(frame2, "", "caption", { LayoutOrder = 4 })
	VB_UI.button(frame2, {
		text = "Hide",
		kind = "normal",
		size = UDim2.new(1, 0, 0, 44),
		props = { LayoutOrder = 5 },
		on = function() frame2.Visible = false end,
	})

	local v8
	local v9 = {}
	local count2 = 0
	local function paint()
		local total = 0
		local set = {}
		for _, count3 in ipairs(v8.counts) do
			total += count3
		end
		for _, v10 in ipairs(v8.winners or {}) do
			set[v10] = true
		end
		for i, v10 in ipairs(v9) do
			local v11 = v8.counts[i] or 0
			local v12 = total > 0 and v11 / total or 0
			VB_UI.motion.to(v10.fill, 0.2, { Size = fromScale(v12, 1) })
			VB_UI.selectCard(v10.card, v8.myVote == i)
			VB_UI.setIcon(v10.icon, v8.ended and set[i] and "trophy" or v8.myVote == i and "check" or "")
			v10.count.Text = total > 0 and ("%d · %d%%"):format(v11, math.floor(v12 * 100 + 0.5)) or "0"
		end
		v7.Text = v8.ended and ("Final result · %d vote%s"):format(total, total == 1 and "" or "s")
			or v8.myVote and "Your vote is in. Tap another option to change it."
			or "Tap an option to vote."
	end
	local function paintTime() -- 3 equivalent calls inferred from this helper
		local v10 = math.max(0, math.ceil(v8.endsAt - workspace:GetServerTimeNow()))
		v5.Text = v8.ended and "POLL ENDED" or ("POLL · %d:%02d left"):format(v10 // 60, v10 % 60)
	end
	local function build(data)
		count2 += 1
		local previousCount = count2
		VB_UI.clear(box2)
		v9 = {}
		v8 = { id = data.id, options = data.options, counts = data.counts, endsAt = data.endsAt, myVote = data.myVote }
		v6.Text = tostring(data.question)
		for i, option in ipairs(data.options) do
			local card = VB_UI.card(box2, {
				name = "Option" .. i,
				label = option,
				size = UDim2.new(1, 0, 0, 44),
				props = { LayoutOrder = i, ClipsDescendants = true },
				on = function()
					if v8.ended or v8.id ~= data.id then return end
					v8.myVote = i
					paint()
					poll:FireServer("vote", data.id, i)
				end,
			})
			local frame3 = new("Frame", card, {
				Size = fromScale(0, 1),
				bg = "AccentSoft",
				radius = 12,
			})
			local icon2 = VB_UI.icon(card, "", 18, "Accent", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				ZIndex = 2,
			})
			text(card, tostring(option), "strong", {
				Position = fromOffset(34, 0),
				Size = UDim2.new(1, -126, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 2,
			})
			local count3 = text(card, "0", "caption", {
				tx = "Muted",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 0),
				Size = UDim2.new(0, 80, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 2,
			})
			v9[i] = { card = card, fill = frame3, count = count3, icon = icon2 }
		end
		frame2.Visible = true
		paint()
		paintTime() -- inferred equivalent call
		task.spawn(function()
			while previousCount == count2 and not v8.ended do
				paintTime() -- inferred equivalent call
				task.wait(0.5)
			end
		end)
	end
	poll.OnClientEvent:Connect(function(p, data)
		if type(data) ~= "table" then return end
		if p == "start" then
			if type(data.options) == "table" and type(data.counts) == "table" then build(data) end
		else
			if not v8 or v8.id ~= data.id then return end
			if p == "update" and type(data.counts) == "table" then
				v8.counts = data.counts
				paint()
			elseif p == "end" then
				v8.counts = type(data.counts) == "table" and data.counts or v8.counts
				local v10 = v8
				v8.winners = data.winners
				v10.ended = true
				paint()
				paintTime() -- inferred equivalent call
				local previousCount = count2
				frame2.Visible = true
				task.delay(12, function()
					if previousCount == count2 then frame2.Visible = false end
				end)
			end
		end
	end)
	poll:FireServer("sync")
end