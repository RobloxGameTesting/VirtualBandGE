local VBPedalCatalog = {}

VBPedalCatalog.GAME_PASS_ID = 2037404316
VBPedalCatalog.PASS_NAME = "All Pedals"

VBPedalCatalog.PACK = {
	PassId = 2123975687,
	Name = "Studio Pedals Pack",
	RobuxFallback = 199,
	Pedals = { "phaser", "swell", "gate", "freeze", "looper" },
}
VBPedalCatalog.TRIAL_SECONDS = 15

VBPedalCatalog.RARITIES = { "Common", "Uncommon", "Rare", "Limited" }
VBPedalCatalog.RARITY_COLOR = {
	Common = Color3.fromRGB(170, 170, 185),
	Uncommon = Color3.fromRGB(70, 190, 110),
	Rare = Color3.fromRGB(90, 150, 255),
	Limited = Color3.fromRGB(235, 70, 130),
}

local v = {
	{
		PedalId = "whammy", DisplayName = "Whammy", Description = "A real pitch-shift pedal: rock the treadle and every note glides up or down to the MODE interval (+2 octaves to a 3-octave dive) and stays there. The treadle appears beside the neck (drag it, or the mouse wheel).",
		ProductId = 2036846316, Price = 600, RobuxFallback = 79, Rarity = "Rare",

		Color = Color3.fromRGB(190, 45, 60),
		IsFeatured = true,
		SortOrder = 1,
		Enabled = true,
	}, {
		PedalId = "wah", DisplayName = "Wah", Description = "The classic \"wow\": rock the treadle from a dark heel through the nasal quack to a bright toe. The treadle appears beside the neck (drag it, or the mouse wheel), or turn AUTO up and let it rock by itself.",
		ProductId = 2036522309, Price = 250, RobuxFallback = 49, Rarity = "Uncommon",

		Color = Color3.fromRGB(150, 104, 30),
		SortOrder = 2,
		Enabled = true,
	}, {
		PedalId = "octave", DisplayName = "Octaver", Description = "Adds a deeper note one octave below everything you play. Blend it under your tone for a huge sound.",
		ProductId = 2036714299, Price = 350, RobuxFallback = 59, Rarity = "Uncommon",

		Color = Color3.fromRGB(70, 70, 170),
		SortOrder = 3,
		Enabled = true,
	}, {
		PedalId = "fuzz", DisplayName = "Boost Fuzz", Description = "Thick, fizzy, in-your-face fuzz. FUZZ sets how wild it gets and TONE how bright.",
		ProductId = 2037146300, Price = 250, RobuxFallback = 49, Rarity = "Uncommon",

		Color = Color3.fromRGB(86, 92, 100),
		SortOrder = 4,
		Enabled = true,
	}, {
		PedalId = "comp", DisplayName = "Compressor", Description = "Evens out your playing and makes every note ring longer. SUSTAIN sets how hard it squeezes, LEVEL the make-up volume.",
		ProductId = 2040398608, Price = 300, RobuxFallback = 49, Rarity = "Uncommon",

		Color = Color3.fromRGB(196, 74, 52),
		SortOrder = 5,
		Enabled = true,
	}, {
		PedalId = "eq", DisplayName = "Tone Shaper", Description = "A three-band equaliser: shape the LOW, MID and HIGH of your tone. Boosts stop at +3 dB so it can never get harsh or too loud.",
		ProductId = 2037387036, Price = 300, RobuxFallback = 49, Rarity = "Uncommon",

		Color = Color3.fromRGB(46, 128, 150),
		SortOrder = 6,
		Enabled = true,
	}, {
		PedalId = "drive", DisplayName = "Blues Drive", Description = "A soft, warm overdrive that bites when you play hard. Gentler and rounder than Distortion.",
		ProductId = 2038107076, Price = 200, RobuxFallback = 39, Rarity = "Common",

		Color = Color3.fromRGB(70, 140, 80),
		SortOrder = 7,
		Enabled = true,
	}, {
		PedalId = "stutter", DisplayName = "Stutter", Description = "Chops your sound on and off like a machine gun. RATE is how fast, CHOP how long each burst is.",
		ProductId = 2039798844, Price = 350, RobuxFallback = 59, Rarity = "Uncommon",

		Color = Color3.fromRGB(222, 170, 40),
		SortOrder = 8,
		Enabled = true,
	}, {
		PedalId = "harmony", DisplayName = "Harmonizer", Description = "Every note also plays a second note above it: a third, a fourth, a fifth or an octave. Instant two-part harmony.",
		ProductId = 2039894843, Price = 700, RobuxFallback = 89, Rarity = "Rare",

		Color = Color3.fromRGB(150, 70, 150),
		IsFeatured = true,
		SortOrder = 9,
		Enabled = true,
	}, {
		PedalId = "shimmer", DisplayName = "Shimmer Reverb", Description = "A huge, long reverb with a glowing octave-up note floating in the tail. Perfect for slow, open chords.",
		ProductId = 2040272630, Price = 700, RobuxFallback = 89, Rarity = "Rare",

		Color = Color3.fromRGB(110, 90, 200),
		SortOrder = 10,
		Enabled = true,
	}, {
		PedalId = "phaser", DisplayName = "Phaser", Description = "A slow, swirling sweep that moves through your tone. Softer and smoother than the Flanger.",
		ProductId = 3747107575, Price = 300, RobuxFallback = 49, Rarity = "Uncommon",

		Color = Color3.fromRGB(200, 90, 140),
		SortOrder = 11,
		Enabled = true,
	}, {
		PedalId = "swell", DisplayName = "Volume Swell", Description = "Every note fades in with no pick attack, like a violin. ATTACK sets how slowly.",
		ProductId = 3747107627, Price = 250, RobuxFallback = 39, Rarity = "Common",

		Color = Color3.fromRGB(90, 160, 190),
		SortOrder = 12,
		Enabled = true,
	}, {
		PedalId = "gate", DisplayName = "Noise Gate", Description = "Stop playing and your sound cuts off clean: tight, punchy chugs. HOLD is how long it waits, RELEASE how fast it cuts.",
		ProductId = 3747107629, Price = 200, RobuxFallback = 39, Rarity = "Common",

		Color = Color3.fromRGB(70, 74, 82),
		SortOrder = 13,
		Enabled = true,
	}, {
		PedalId = "freeze", DisplayName = "Freeze", Description = "Stomp it and whatever is ringing freezes into an endless drone. Play over it. LEVEL, ATTACK, DECAY, TIME / HOLD, latch or momentary.",
		ProductId = 3747107633, Price = 600, RobuxFallback = 79, Rarity = "Rare",

		Color = Color3.fromRGB(120, 190, 230),
		IsFeatured = true,
		SortOrder = 14,
		Enabled = true,
	}, {
		PedalId = "looper", DisplayName = "Looper", Description = "A real looper: tap to record, tap to play, tap again to overdub, double tap to stop, hold to undo. Everyone hears your loop.",
		ProductId = 3747107639, Price = 900, RobuxFallback = 99, Rarity = "Rare",

		Color = Color3.fromRGB(40, 160, 110),
		IsFeatured = true,
		SortOrder = 15,
		Enabled = true,
	},
}
table.sort(v, function(a, b): boolean return a.SortOrder < b.SortOrder end)

local v2 = {}
local v3 = {}
for _, v4 in ipairs(v) do
	v2[v4.PedalId] = v4
	if v4.ProductId then v3[v4.ProductId] = v4 end
end
local pedalSet = {}
for _, pedal in ipairs(VBPedalCatalog.PACK.Pedals) do
	pedalSet[pedal] = true
end
function VBPedalCatalog.inPack(key): boolean
	return pedalSet[key] == true
end

function VBPedalCatalog.list()
	return v
end
function VBPedalCatalog.get(value)
	return type(value) == "string" and v2[value] or nil
end
function VBPedalCatalog.byProduct(key)
	return v3[key]
end
function VBPedalCatalog.isPaid(key): boolean
	return v2[key] ~= nil
end

function VBPedalCatalog.enabled()
	local result = {}
	for _, v4 in ipairs(v) do
		if v4.Enabled ~= false then result[#result + 1] = v4 end
	end
	return result
end

return VBPedalCatalog