local Config = {}
local fromHex = Color3.fromHex

Config.COLOR = {
	Back = fromHex("14110F"),
	Surface = fromHex("1F1A17"),
	Raised = fromHex("2B2420"),
	RaisedHi = fromHex("3A312B"),
	RaisedSide = fromHex("120E0C"),
	Sunk = fromHex("161210"),
	Line = fromHex("7D6C5C"),
	LineSoft = fromHex("4A4038"),
	Text = fromHex("F4EDE2"),
	Muted = fromHex("B9AB9A"),
	OnAccent = fromHex("1A1208"),
	Good = fromHex("6CC08B"), GoodBack = fromHex("1F3829"),
	Bad = fromHex("F07A6A"), BadBack = fromHex("4A2320"), BadSide = fromHex("26100E"),
	Info = fromHex("7FB4E6"),
	Focus = fromHex("F4EDE2"),
	Scrim = fromHex("080605"),
	Coin = fromHex("F2C25B"),
}

Config.ACCENTS = {
	{ "AMBER", fromHex("E0A340") }, { "RED", fromHex("FF7A6B") }, { "PINK", fromHex("FF8EC6") }, {
		"VIOLET",
		fromHex("BC98FF"),
	},
	{ "BLUE", fromHex("72B8FF") }, { "TEAL", fromHex("56DECE") }, { "LIME", fromHex("ACE662") }, {
		"SILVER",
		fromHex("E2E6EE"),
	},
}
Config.RARITY = {
	Common = fromHex("B9AB9A"),
	Uncommon = fromHex("6CC08B"),
	Rare = fromHex("7FB4E6"),
	Limited = fromHex("FF8EC6"),
	Legendary = fromHex("F2C25B"),
}

Config.FONT = { title = "Oswald", body = "BuilderSans" }

Config.TYPE = {
	caption = { 14, 14, 14, "body", "Medium" }, body = { 16, 16, 16, "body", "Medium" }, strong = {
		16,
		16,
		16,
		"body",
		"Bold",
	},
	button = { 16, 17, 17, "body", "Bold" }, heading = { 18, 20, 20, "body", "ExtraBold" }, title = {
		24,
		28,
		30,
		"title",
		"Bold",
	},
	number = { 20, 24, 24, "title", "Bold" }, huge = { 34, 42, 48, "title", "Bold" },
}
Config.SPACE = { xs = 4, s = 8, m = 12, l = 16, xl = 24 }
Config.RADIUS = { small = 6, button = 9, card = 12, window = 16 }
Config.TOUCH = 44
Config.HEIGHT = { phone = 44, tablet = 48, pc = 42 }
Config.LIFT = { phone = 4, tablet = 5, pc = 5 }
Config.MOTION = {
	press = 0.06,
	fast = 0.12,
	base = 0.2,
	slow = 0.32,
	stagger = 0.025,
	spring = 5,
	damping = 0.7,
	tilt = 2,
}
Config.LAYER = { hud = 5, play = 10, page = 25, window = 30, dialog = 60, toast = 70, tutorial = 65, admin = 35 }

Config.ICON_IMAGE = "rbxassetid://114008120416059"
Config.ICON_CELL = 102
Config.ICONS = "menu shop shirt gift shield sheets timer settings travel coin guitar drums piano mic note back next close check plus minus play pause stop record lock help volume mute star heart wave headphones quest calendar trophy tag palette tutorial users search light pin amp eye eyeoff bolt home more left right down up undo redo copy trash edit save rotate move sliders keyboard gamepad phone user exit warn info download upload share refresh flame sparkle crown camera map grid list like dislike flag door disc radio monitor hand loop mirror layers wrench power clock megaphone cart gem bookmark clipboard wand"
Config.ART = { stage = "rbxassetid://77338311301986", rose = "rbxassetid://119273198792799" }

Config.ROOM = {
	AT = Vector3.new(0, 5000, 0), FOV = 45, MOVE = 0.6, DRIFT = 1.5, READY = 1, KEEP = 20, SLOW_FPS = 40, SLOW_SECONDS = 3,

	SPOTS = {
		hub = {
			from = Vector3.new(0.8, 4.6, 10.4),
			at = Vector3.new(-2.5, 3.1, -1.2),
			who = Vector3.new(-2.5, 0, -1.2),
			turn = 14,
		},
		outfits = {
			from = Vector3.new(-2.6, 4.3, -2.4),
			at = Vector3.new(8.6, 3, -4.6),
			who = Vector3.new(8.6, 0, -4.6),
			turn = 10,
		},
		shop = { from = Vector3.new(3.2, 5.6, 6), at = Vector3.new(5.2, 4.9, -11.5) },
		drums = { from = Vector3.new(-1.6, 5.6, 4.2), at = Vector3.new(-10.6, 3.6, -6.6) },
		rewards = { from = Vector3.new(2.4, 5, 3.4), at = Vector3.new(14.6, 4.4, 5.6) },
	},
}

return Config