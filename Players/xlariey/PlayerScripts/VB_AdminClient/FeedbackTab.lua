local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))

local function ago(time) -- 1 equivalent call inferred from this helper
	local v = math.max(0, os.time() - (time or 0))
	if v < 3600 then return v // 60 .. "m ago" end
	if v < 86400 then return v // 3600 .. "h ago" end
	return v // 86400 .. "d ago"
end

return function(data)
	local page = data.page
	local status = data.status
	local status2 = "open"
	local kind = "all"
	local count = 0
	local flag = false
	local box, button, load

	local function call(p)
		local success, result = pcall(function()
			return ReplicatedStorage.VB_AdminRemotes.Action:InvokeServer(p)
		end)
		if success and type(result) == "table" then return result end
		return { ok = false, message = "No answer from the server." }
	end
	local function act(p) -- 2 equivalent calls inferred from this helper
		if flag then
			status("Still working on your last request.", false)
			return
		end
		flag = true
		task.spawn(function()
			local result = call(p)
			flag = false
			status(result.message or "Request failed.", result.ok == true)
			if result.ok then
				task.wait(0.6)
				load()
			end
		end)
	end

	local function card(i, entry)
		local box2 = VB_UI.box(box, { LayoutOrder = i, bg = "Raised", radius = 9, pad = { 12, 10 } })
		box2.BackgroundTransparency = 0
		VB_UI.list(box2, 6)
		VB_UI.para(
			box2,
			("%s · %s · %s"):format(
				entry.kind == "bug" and "BUG" or "SUGGESTION",
				entry.status == "done" and "DONE" or "OPEN",
				tostring(entry.name)
			),
			"strong",
			{ LayoutOrder = 1, tx = "Text" }
		)
		VB_UI.para(
			box2,
			("%s · %s · version %s · ID %s"):format(
				ago(entry.time), -- inferred equivalent call
				tostring(entry.device),
				tostring(entry.version),
				tostring(entry.userId)
			),
			"caption",
			{ LayoutOrder = 2 }
		)
		VB_UI.para(box2, tostring(entry.text), "body", { LayoutOrder = 3, tx = "Text" })
		local frame = VB_UI.new("Frame", box2, {
			LayoutOrder = 4,
			Size = UDim2.new(1, 0, 0, VB_UI.rowH() + 2),
		})
		VB_UI.list(frame, 8, true)
		local isDone = entry.status == "done"
		VB_UI.button(frame, {
			text = isDone and "Reopen" or "Mark done",
			icon = isDone and "undo" or "check",
			size = UDim2.new(0.5, -4, 1, 0),
			props = { LayoutOrder = 1 },
			on = function()
				act({ command = "fbstatus", id = entry.id, done = not isDone }) -- inferred equivalent call
			end,
		})
		VB_UI.button(frame, {
			text = "Delete",
			icon = "trash",
			kind = "danger",
			size = UDim2.new(0.5, -4, 1, 0),
			props = { LayoutOrder = 2 },
			on = function()
				VB_UI.dialog({
					title = "Delete this message?",
					text = "From " .. tostring(entry.name) .. ". It can not be undone.",
					buttons = {
						{ "Cancel", "normal" },
						{
							"Delete",
							"danger",
							function()
								act({ command = "fbdelete", id = entry.id, confirmed = true }) -- inferred equivalent call
							end,
						},
					},
				})
			end,
		})
	end

	function load(p)
		count += 1
		local previousCount = count
		VB_UI.clear(box)
		VB_UI.empty(box, "clipboard", "Loading...")
		VB_UI.setButton(button, { disabled = true })
		task.spawn(function()
			local result
			for _ = 1, 10 do
				result = call({ command = "fblist", status = status2, kind = kind, more = p == true })
				if
					result.ok
					or previousCount ~= count
					or not (
						tostring(result.message):find("Slow down", 1, true)
						or tostring(result.message):find("Still working", 1, true)
					)
				then
					break
				end
				task.wait(0.7)
			end
			if previousCount ~= count then return end
			VB_UI.clear(box)
			if not result.ok then
				VB_UI.empty(box, "warn", "Could not load", result.message)
				return
			end
			for i, entry in ipairs(result.entries) do
				card(i, entry)
			end
			if #result.entries == 0 then
				VB_UI.empty(
					box,
					"clipboard",
					"Nothing here",
					result.more and "Press Next to look at older messages." or nil
				)
			end
			VB_UI.setButton(button, { disabled = not result.more })
			page.CanvasPosition = Vector2.zero
		end)
	end

	local function segment(layoutOrder, p, p2, fn)
		VB_UI.segment(page, p, function(p3)
			fn(p3)
			load()
		end, { LayoutOrder = layoutOrder, Size = UDim2.new(1, -8, 0, VB_UI.rowH()) })(p2)
	end
	segment(1, {
		{ "open", "Open" },
		{ "done", "Done" },
		{ "all", "All" },
	}, status2, function(p) status2 = p end)
	segment(2, {
		{ "all", "All" },
		{ "bug", "Bugs" },
		{ "suggestion", "Suggestions" },
	}, kind, function(p) kind = p end)
	box = VB_UI.box(page, { LayoutOrder = 3, Size = UDim2.new(1, -8, 0, 0) })
	VB_UI.list(box, 8)
	local frame = VB_UI.new("Frame", page, {
		LayoutOrder = 4,
		Size = UDim2.new(1, -8, 0, VB_UI.rowH() + 2),
	})
	VB_UI.list(frame, 8, true)
	VB_UI.button(frame, {
		text = "Newest",
		icon = "refresh",
		size = UDim2.new(0.5, -4, 1, 0),
		props = { LayoutOrder = 1 },
		on = function() load() end,
	})
	button = VB_UI.button(frame, {
		text = "Next",
		icon = "right",
		size = UDim2.new(0.5, -4, 1, 0),
		props = { LayoutOrder = 2 },
		on = function() load(true) end,
	})
	data.onShow(function() load() end)
end