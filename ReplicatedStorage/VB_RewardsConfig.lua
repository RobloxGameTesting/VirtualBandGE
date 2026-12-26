local VBRewardsConfig = {}

VBRewardsConfig.DAY_OFFSET = 25200
function VBRewardsConfig.dayNumber(value): number
	return math.floor(((value or os.time()) + VBRewardsConfig.DAY_OFFSET) / 86400)
end
function VBRewardsConfig.secondsToNextDay(seconds)
	seconds = seconds or os.time()
	return 86400 - (seconds + VBRewardsConfig.DAY_OFFSET) % 86400
end

VBRewardsConfig.LOGIN = {
	{ coins = 50 },
	{ coins = 100 },
	{ coins = 300 },
	{ coins = 400 },
	{ coins = 500 },
	{ coins = 500 },
	{ kind = "GuitarSkin", skinId = "acoustic_greed_parlor", name = "Greed Acoustic" },
}

VBRewardsConfig.SANTA = {
	DAYS = {
		{ coins = 100 },
		{ coins = 150 },
		{ coins = 250 },
		{ coins = 300 },
		{ coins = 400 },
		{ coins = 500 },

		{ skinId = "guitar_gd_candlelight_noel", name = "Candlelight Noel", ownedCoins = 1500 },
	},
	RANGE = 20,
}

function VBRewardsConfig.santaSeason(p)
	return tonumber(os.date("!%Y", (p or os.time()) + VBRewardsConfig.DAY_OFFSET - 15724800))
end

VBRewardsConfig.QUESTS = {
	{
		id = "playtime",
		title = "Playtime",
		text = "Play for 15 minutes",
		goal = 900,
		kind = "time",
		reward = 150,
		always = true,
	},
	{ id = "guitar", title = "Guitarist", text = "Play guitar for 5 minutes", goal = 300, kind = "time", reward = 100 },
	{ id = "bass", title = "Bass Player", text = "Play bass for 5 minutes", goal = 300, kind = "time", reward = 100 },
	{ id = "drums", title = "Drummer", text = "Play drums for 5 minutes", goal = 300, kind = "time", reward = 100 },
	{
		id = "pedal",
		title = "Tone Explorer",
		text = "Play a note with an effect pedal on",
		goal = 1,
		kind = "count",
		reward = 75,
	},
	{
		id = "notes",
		title = "Practice Makes Perfect",
		text = "Play 20 notes (any instrument)",
		goal = 20,
		kind = "count",
		reward = 100,
	},

	{
		id = "marathon",
		title = "Marathon",
		text = "Play for 45 minutes",
		goal = 2700,
		kind = "time",
		reward = 250,
		always = true,
	},
	{ id = "piano", title = "Pianist", text = "Play piano for 5 minutes", goal = 300, kind = "time", reward = 100 },
	{
		id = "shredder",
		title = "Shredder",
		text = "Play 500 notes (any instrument)",
		goal = 500,
		kind = "count",
		reward = 150,
	},
	{ id = "riffs", title = "Riff Machine", text = "Play 200 guitar notes", goal = 200, kind = "count", reward = 125 },
	{ id = "groove", title = "Low End", text = "Play 200 bass notes", goal = 200, kind = "count", reward = 125 },
	{ id = "beats", title = "Beat Keeper", text = "Hit the drums 200 times", goal = 200, kind = "count", reward = 125 },
	{ id = "keys", title = "Key Collector", text = "Play 200 piano notes", goal = 200, kind = "count", reward = 125 },
	{
		id = "jam",
		title = "Jam Session",
		text = "Play near another musician for 3 minutes",
		goal = 180,
		kind = "time",
		reward = 150,
	},
}
VBRewardsConfig.QUESTS_PER_DAY = 6
VBRewardsConfig.QUEST_BY_ID = {}
for _, quest in ipairs(VBRewardsConfig.QUESTS) do
	VBRewardsConfig.QUEST_BY_ID[quest.id] = quest
end

function VBRewardsConfig.pickQuests(p, p2)
	local quests = {}
	local entries = {}
	for _, quest in ipairs(VBRewardsConfig.QUESTS) do
		if quest.always then
			quests[#quests + 1] = quest.id
		else
			entries[#entries + 1] = quest.id
		end
	end
	local random = Random.new(p % 1000000007 * 37 + p2)
	for i = #entries, 2, -1 do
		local integer = random:NextInteger(1, i)
		entries[i], entries[integer] = entries[integer], entries[i]
	end
	for _, v in ipairs(entries) do
		if #quests >= VBRewardsConfig.QUESTS_PER_DAY then
			break
		end
		quests[#quests + 1] = v
	end
	return quests
end

VBRewardsConfig.NOTES_PER_SEC = 10
VBRewardsConfig.JAM_RANGE = 80
VBRewardsConfig.PLAYING_GRACE = 6
VBRewardsConfig.ACTIVE_GRACE = 60

VBRewardsConfig.BAND = {
	NAME_MIN = 3,
	NAME_MAX = 20,
	MAX_MEMBERS = 6,
	INVITE_SECONDS = 60,
	RANGE = 80,
	PLAYING = 30,
	PER_MINUTE = 10,
	DAILY_CAP = 300,
	XP_STEP = 30,
}

VBRewardsConfig.GUIDE_COINS = 500

return VBRewardsConfig