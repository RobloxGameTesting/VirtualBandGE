local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local ShopState = require(script.Parent.ShopState)
local VB_RewardsConfig = require(ReplicatedStorage:WaitForChild("VB_RewardsConfig"))

local RewardsUI = {}
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local v = {
	playtime = "timer",
	guitar = "guitar",
	bass = "guitar",
	drums = "drums",
	pedal = "sliders",
	notes = "note",
	marathon = "timer",
	piano = "piano",
	shredder = "note",
	riffs = "guitar",
	groove = "guitar",
	beats = "drums",
	keys = "piano",
	jam = "users",
}

local requestRewards, rewardsActive
local window, v2
local v3 = { login = nil, quests = nil }
local v4 = 0
local v5 = 0
local v6 = "login"
local flag = false
local flag2 = false
local count = 0
local v7 = false
local function isOpen() -- 7 equivalent calls inferred from this helper
	return window ~= nil and window.isOpen()
end

local callbacks = {}
local lastClaimable = -1
function RewardsUI.claimable()
	local count2 = 0
	local login = v3.login
	local quests = v3.quests
	if login and login.canClaim and not login.done then count2 += 1 end
	if quests and quests.quests then
		for _, quest in ipairs(quests.quests) do
			if not quest.claimed and quest.prog >= quest.goal then count2 += 1 end
		end
	end
	return count2
end
function RewardsUI.onClaimable(callback)
	callbacks[#callbacks + 1] = callback
	task.spawn(callback, RewardsUI.claimable())
end
local function badgeChanged()
	local claimable = RewardsUI.claimable()
	if claimable == lastClaimable then return end
	lastClaimable = claimable
	for _, callback in ipairs(callbacks) do
		task.spawn(callback, claimable)
	end
end

local function clock(seconds): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
end
local function mmss(p): string -- 2 equivalent calls inferred from this helper
	p = math.max(0, math.floor(p))
	return string.format("%d:%02d", p // 60, p % 60)
end
local function loginLeft() -- 2 equivalent calls inferred from this helper
	return clock(v3.login.resetIn - (os.clock() - v4))
end
local function questsLeft() -- 1 equivalent call inferred from this helper
	return clock(v3.quests.resetIn - (os.clock() - v5))
end

local function ask(p, p2)
	local success, result = pcall(function() return requestRewards:InvokeServer(p, p2) end)
	if success and type(result) == "table" then return result end
	return { ok = false, message = "Could not reach the server. Try again." }
end
local function setBadge(badge, now, value, p)
	if badge:GetAttribute("Now") == now then return end
	badge:SetAttribute("Now", now)
	VB_UI.clear(badge)
	VB_UI.badge(badge, now, value, p, {
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
	})
end

local function renderLogin()
	local login = v3.login
	local login2 = v2.login
	if login.done then
		local open = login2.open
		local done = login2.done
		open.Visible = false
		done.Visible = true
		local doneText = login2.doneText
		local text

		if login.pending then
			text = "The Exclusive Guitar Skin is reserved for you. It will be added to your skins as soon as it is released."
		else
			text = "Thank you for playing every day."
		end

		doneText.Text = text

		return
	end
	local open = login2.open
	local done = login2.done
	open.Visible = true
	done.Visible = false
	local current = login.current
	for i, day in ipairs(login2.days) do
		local v8 = i < current or i == current and not login.canClaim
		local canClaim = i == current and login.canClaim
		if day.today ~= canClaim then
			day.today = canClaim
			VB_UI.selectCard(day.card, canClaim)
		end
		VB_UI.tag(day.icon, "Ic", (canClaim or i == #login2.days) and "Accent" or v8 and "Good" or "Muted")
		VB_UI.tag(day.amount, "Tx", (canClaim or v8) and "Text" or "Muted")
		if v8 then
			setBadge(day.badge, "Claimed", "good", "check")
		elseif canClaim then
			setBadge(day.badge, "Today", "accent", "sparkle")
		elseif i <= login.best then
			setBadge(day.badge, "Paid", "muted", "check")
		else
			setBadge(day.badge, "Locked", "muted", "lock")
		end
	end
	local v8 = login.canClaim and current - 1 or current
	login2.progress(v8 / #VB_RewardsConfig.LOGIN)
	login2.count.Text = ("%d of %d days"):format(v8, #VB_RewardsConfig.LOGIN)
	if flag then
		VB_UI.setButton(login2.claim, { text = "Claiming...", disabled = true })
	elseif login.canClaim then
		local v9 = VB_RewardsConfig.LOGIN[current]
		local v10 = if current <= login.best
			then ""
			else v9.coins and (": %d coins"):format(v9.coins) or ": exclusive skin"
		VB_UI.setButton(login2.claim, {
			text = ("Claim day %d%s"):format(current, v10),
			disabled = false,
		})
	else
		VB_UI.setButton(login2.claim, {
			text = "Next reward in " .. loginLeft(), -- inferred equivalent call
			disabled = true,
		})
	end
	local note = login2.note
	local text

	if login.canClaim and login.missed then
		text = "You missed a day, so the streak starts again at Day 1. Days you already received do not pay again."
	elseif login.canClaim and current <= login.best then
		text = "You already received this day's reward before, so it pays no coins this time. Keep going to reach new days!"
	else
		text = "Claim once a day (days change at midnight Thai time). Miss a day and the streak starts again at Day 1. Day 7: Exclusive Guitar Skin."
	end

	note.Text = text
end

local function claimLogin()
	if flag or not (v3.login and v3.login.canClaim) then return end
	flag = true
	renderLogin()
	local result = ask("claimLogin")
	flag = false
	if result.ok then
		v3.login, v4 = result.status, os.clock()
		if result.status and result.status.done then v7 = true end
		badgeChanged()
		renderLogin()
		if (result.coins or 0) > 0 then
			VB_UI.toast("Day " .. result.day .. " claimed: +" .. result.coins .. " Greed Coins!", "good", "reward")
			return
		end
		if result.day == #VB_RewardsConfig.LOGIN then
			VB_UI.toast("Day 7 claimed: Exclusive Guitar Skin!", "good", "reward")
			return
		end
		VB_UI.toast("Day " .. result.day .. " claimed (already received before).")
	else
		renderLogin()
		VB_UI.toast(result.message or "Could not claim.", "bad")
		RewardsUI.refresh()
	end
end

local function buildLogin(loginPage)
	local login = { days = {} }
	v2.login = login
	local box = VB_UI.box(loginPage, { LayoutOrder = 1 })
	VB_UI.list(box, 14)
	login.open = box
	local box2 = VB_UI.box(box, { LayoutOrder = 1 })
	VB_UI.list(box2, 8)
	login.count = VB_UI.text(box2, "", "heading", { LayoutOrder = 1 })
	login.progress = VB_UI.progress(box2, 0, { LayoutOrder = 2 })
	local box3 = VB_UI.box(box, { LayoutOrder = 2 })
	login.grid = VB_UI.grid(box3, { 100, 150 }, 8)
	for i, v8 in ipairs(VB_RewardsConfig.LOGIN) do
		local card = VB_UI.card(box3, {
			name = "Day" .. i,
			props = { LayoutOrder = i },
		})
		VB_UI.text(card, "Day " .. i, "strong", {
			Position = fromOffset(0, 10),
			Size = UDim2.new(1, 0, 0, 20),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		local icon = VB_UI.icon(card, v8.coins and "coin" or "guitar", 34, "Muted", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = fromScale(0.5, 0.42),
		})
		local text = VB_UI.text(card, v8.coins and VB_UI.commas(v8.coins) or "Skin", "number", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = fromScale(0.5, 0.64),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		local frame = VB_UI.new("Frame", card, {
			Name = "Status",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, -9),
			Size = UDim2.new(1, 0, 0, 24),
		})
		login.days[i] = { card = card, icon = icon, amount = text, badge = frame }
	end
	login.claim = VB_UI.button(box, {
		name = "ClaimLogin",
		text = "Claim",
		icon = "gift",
		kind = "primary",
		size = fromOffset(320, VB_UI.rowH() + 8),
		props = { LayoutOrder = 3 },
		on = claimLogin,
	})
	login.note = VB_UI.para(box, "", "body", { LayoutOrder = 4 })

	login.done = VB_UI.empty(loginPage, "trophy", "You claimed all 7 days!", " ")
	login.done.Visible = false
	for _, label in ipairs(login.done:GetChildren()) do
		if label:IsA("TextLabel") and label.LayoutOrder == 3 then login.doneText = label end
	end
end

local function claimQuest(quest)
	if flag or not quest or quest.claimed or quest.prog < quest.goal then return end
	flag = true
	RewardsUI.renderQuests()
	local result = ask("claimQuest", quest.id)
	flag = false
	if result.ok then
		v3.quests, v5 = result.status, os.clock()
		badgeChanged()
		RewardsUI.renderQuests()
		VB_UI.toast(quest.title .. ": +" .. (result.coins or 0) .. " Greed Coins!", "good", "reward")
	else
		RewardsUI.renderQuests()
		VB_UI.toast(result.message or "Could not claim.", "bad")
		RewardsUI.refresh()
	end
end

function RewardsUI.renderQuests()
	local quests = v3.quests
	if not (quests and v2) then return end
	local quests2 = v2.quests
	local count2 = 0
	local total = 0
	for i, card in ipairs(quests2.cards) do
		local quest = quests.quests[i]
		card.row.Visible = quest ~= nil
		card.quest = quest
		if quest then
			local v8 = quest.prog >= quest.goal
			if v8 then count2 += 1 end
			if quest.claimed then total += quest.reward end
			local title = card.title
			local desc = card.desc
			title.Text, desc.Text = quest.title, quest.text
			card.count.Text = quest.kind == "time"
				and mmss(math.min(quest.prog, quest.goal)) .. " / " .. mmss(quest.goal) -- inferred equivalent call
				or math.min(quest.prog, quest.goal) .. " / " .. quest.goal
			VB_UI.setIcon(card.icon, v[quest.id] or "star")
			VB_UI.tag(card.icon, "Ic", quest.claimed and "Good" or v8 and "Accent" or "Muted")
			card.bar(quest.prog / quest.goal, quest.claimed and "Good" or "Accent")
			card.reward.Label.Text = "+" .. quest.reward
			local claim = card.claim
			local badge = card.badge
			claim.Visible, badge.Visible = v8 and not quest.claimed, not v8 or quest.claimed
			if card.claim.Visible then
				VB_UI.setButton(card.claim, { disabled = flag })
			elseif quest.claimed then
				setBadge(card.badge, "Claimed", "good", "check")
			else
				setBadge(card.badge, "In progress", "muted", "clock")
			end
		end
	end
	quests2.score.Text = ("%d of %d done"):format(count2, #quests.quests)
	quests2.progress(count2 / math.max(1, #quests.quests))
	quests2.earned.Text = total > 0 and ("%d coins collected today"):format(total) or ""
end

local function buildQuests(questPage)
	local quests = { cards = {} }
	v2.quests = quests
	local box = VB_UI.box(questPage, { LayoutOrder = 1, pad = { 0, 0, 0, 6 } })
	quests.score = VB_UI.text(box, "", "heading", { Size = UDim2.new(0.5, 0, 0, 24) })
	quests.timer = VB_UI.text(box, "", "body", {
		AnchorPoint = Vector2.new(1, 0),
		Position = fromScale(1, 0),
		Size = UDim2.new(0.5, 0, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Right,
		tx = "Muted",
	})
	quests.progress = VB_UI.progress(box, 0, { Position = fromOffset(0, 32) })
	for i = 1, VB_RewardsConfig.QUESTS_PER_DAY do
		local frame = VB_UI.new("Frame", questPage, {
			Name = "Quest" .. i,
			Size = UDim2.new(1, 0, 0, 84),
			LayoutOrder = i + 10,
			bg = "Raised",
			radius = 12,
			line = "LineSoft",
			pad = { 16, 10 },
		})
		local icon = VB_UI.icon(frame, "note", 32, "Muted", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = fromScale(0, 0.5),
		})
		local frame2 = VB_UI.new("Frame", frame, {
			Position = fromOffset(50, 0),
			Size = UDim2.new(1, -200, 1, 0),
		})
		local text = VB_UI.text(frame2, "", "strong", {
			Size = UDim2.new(1, -90, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local text2 = VB_UI.text(frame2, "", "body", {
			Position = fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, 20),
			tx = "Muted",
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local coins = VB_UI.coins(frame2, 0, "strong", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, -3),
		})
		local progress = VB_UI.progress(frame2, 0, {
			Position = UDim2.new(0, 0, 1, -14),
			Size = UDim2.new(1, -110, 0, 10),
		})
		local text3 = VB_UI.text(frame2, "", "caption", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, 0, 1, 0),
			Size = fromOffset(104, 18),
			TextXAlignment = Enum.TextXAlignment.Right,
			tx = "Muted",
		})
		local props = { AnchorPoint = Vector2.new(1, 0.5), Position = fromScale(1, 0.5) }
		local v8 = {
			row = frame,
			icon = icon,
			title = text,
			desc = text2,
			reward = coins,
			bar = progress,
			count = text3,
		}
		v8.claim = VB_UI.button(frame, {
			name = "Claim",
			text = "Claim",
			icon = "gift",
			kind = "primary",
			size = fromOffset(128, 46),
			props = props,
			on = function() claimQuest(v8.quest) end,
		})
		v8.badge = VB_UI.new("Frame", frame, {
			Name = "Status",
			AnchorPoint = props.AnchorPoint,
			Position = props.Position,
			Size = fromOffset(128, 24),
		})
		quests.cards[i] = v8
	end
	quests.earned = VB_UI.text(questPage, "", "strong", { LayoutOrder = 40, tx = "Good" })
	VB_UI.para(questPage, "Quests only count real playing. Standing still (AFK) does not count.", "caption", {
		LayoutOrder = 50,
	})
end

local function selectTab(p, p2) -- 1 equivalent call inferred from this helper
	if p == "login" and not v2.tabs.login.Visible then p = "quests" end
	v6 = p
	v2.mark(p, p2)
	local loginPage = v2.loginPage
	local questPage = v2.questPage
	loginPage.Visible, questPage.Visible = p == "login", p == "quests"
end

local function tick()
	if not (isOpen() and v2 and v3.login) then -- inferred equivalent call
		return
	end
	local login = v3.login
	local quests = v3.quests
	if not (login.done or login.canClaim) then
		VB_UI.setButton(v2.login.claim, {
			text = "Next reward in " .. loginLeft(), -- inferred equivalent call
		})
	end
	if quests then
		v2.quests.timer.Text = "New quests in " .. questsLeft() -- inferred equivalent call
		local v8 = quests.resetIn - (os.clock() - v5)
		local v9 = login.resetIn - (os.clock() - v4)
		if (v8 <= 0 or v9 <= 0) and not flag2 then
			flag2 = true
			task.delay(1.5, function()
				RewardsUI.refresh()
				flag2 = false
			end)
		end
	end
end

local function render()
	if not v2 then return end
	local visible = v3.login ~= nil
	local wait = v2.wait
	local tabRow = v2.tabRow
	wait.Visible = not visible
	tabRow.Visible = visible
	if not visible then
		local loginPage = v2.loginPage
		local questPage = v2.questPage
		loginPage.Visible = false
		questPage.Visible = false
		return
	end
	local visible2 = not v3.login.done or v7
	local login = v2.tabs.login
	local tabRow2 = v2.tabRow
	login.Visible = visible2
	tabRow2.Visible = visible2
	local v8 = visible2 and v2.tabRow.Size.Y.Offset + 8 or 0
	for _, v9 in ipairs({ v2.loginPage, v2.questPage }) do
		v9.Position, v9.Size = fromOffset(0, v8), UDim2.new(1, 0, 1, -v8)
	end
	renderLogin()
	RewardsUI.renderQuests()
	selectTab(v6, true) -- inferred equivalent call
	tick()
end

local function build(data)
	v2 = {}
	v2.mark, v2.tabRow, v2.tabs = VB_UI.tabs(data.body, {
		{ "login", "Login week", "calendar" },
		{ "quests", "Daily quests", "quest" },
	}, selectTab)
	local function page(name)
		return VB_UI.scroll(data.body, { Name = name, Visible = false, pad = { 2, 4, 12, 12 } }, 10)
	end
	local v8 = v2
	local v9 = v2
	v8.loginPage, v9.questPage = page("LoginPage"), page("QuestPage")
	buildLogin(v2.loginPage)
	buildQuests(v2.questPage)
	v2.wait = VB_UI.text(data.body, "Loading rewards...", "heading", {
		Size = fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		tx = "Muted",
	})
	data.onLayout(function(p)
		local v10 = if data.size.X >= 740 then 7 else 4
		v2.login.grid.CellSize = UDim2.new(1 / v10, -math.ceil((v10 - 1) * 8 / v10), 0, p == "phone" and 128 or 196)
	end)
end

function RewardsUI.refresh()
	local result = ask("status")
	if result.ok then
		v3.login, v3.quests = result.login, result.quests
		v4, v5 = os.clock(), os.clock()
		badgeChanged()
		render()
	elseif v2 and not v3.login then
		v2.wait.Text = "Rewards unavailable. Close and open this page to try again."
	end
	return result.ok and result or nil
end

function RewardsUI.open()
	if window then window.toggle() end
end
function RewardsUI.close()
	if window then window.close() end
end

local function onOpen()
	local login = v3.login
	local quests = v3.quests
	if login and login.canClaim and not login.done then
		v6 = "login"
	elseif quests and quests.quests then
		for _, quest in ipairs(quests.quests) do
			if not quest.claimed and quest.prog >= quest.goal then
				v6 = "quests"
				break
			end
		end
	end

	v2.wait.Text = "Loading rewards..."
	render()
	count += 1
	local previousCount = count
	task.delay(5, function()
		if isOpen() and previousCount == count and not v3.login then -- inferred equivalent call
			v2.wait.Text = RunService:IsStudio() and "Reward data unavailable in this Studio test."
				or "Rewards are taking longer than usual. Close and open this page to try again."
		end
	end)
	task.spawn(RewardsUI.refresh)
	task.spawn(function()
		while isOpen() do -- inferred equivalent call
			if previousCount ~= count then
				break
			end
			tick()
			task.wait(0.5)
		end
	end)
end

function RewardsUI.init(instance): boolean
	requestRewards = instance:WaitForChild("RequestRewards", 20)
	rewardsActive = instance:WaitForChild("RewardsActive", 20)
	local rewardsUpdate = instance:WaitForChild("RewardsUpdate", 20)
	if not (requestRewards and rewardsActive and rewardsUpdate) then return false end
	window = VB_UI.window({
		name = "VB_Rewards", title = "Rewards", icon = "gift", kind = "page", room = "rewards", size = Vector2.new(920, 600), coins = function()
			return ShopState.balance
		end,
		build = build, onOpen = onOpen, onClose = function() v7 = false end,
	})
	ShopState.on("balance", function(p) window.setCoins(p) end)
	GuiService.MenuOpened:Connect(function() window.close() end)

	rewardsUpdate.OnClientEvent:Connect(function(p, quests, p2)
		if p ~= "quests" or type(quests) ~= "table" then return end
		local now = os.clock()
		v3.quests = quests
		v5 = now
		badgeChanged()
		if isOpen() then -- inferred equivalent call
			RewardsUI.renderQuests()
		end
		if p2 and not isOpen() then -- inferred equivalent call
			VB_UI.toast("Quest complete! Claim it in Menu > Rewards.", "good")
		end
	end)

	local flag3 = false
	UserInputService.InputBegan:Connect(function() flag3 = true end)
	UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag3 = true
		end
	end)
	task.spawn(function()
		while true do
			task.wait(20)
			if flag3 then
				flag3 = false
				rewardsActive:FireServer()
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(30)
			local login = v3.login
			local quests = v3.quests
			local v8 = login and not login.done and not login.canClaim and login.resetIn - (os.clock() - v4) <= 0
				or quests and quests.resetIn and quests.resetIn - (os.clock() - v5) <= 0
			if v8 and not (isOpen() or flag2) then -- inferred equivalent call
				flag2 = true
				RewardsUI.refresh()
				flag2 = false
			end
		end
	end)

	task.delay(8, function()
		local v8 = RewardsUI.refresh()
		if v8 and v8.login and v8.login.canClaim and not (v8.login.done or isOpen()) then -- inferred equivalent call
			VB_UI.toast("Your daily reward is ready! Open Menu > Rewards.")
		end
	end)
	return true
end

return RewardsUI