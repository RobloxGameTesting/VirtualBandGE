local VBDrumShopLooks = {}
local Material = Enum.Material

VBDrumShopLooks.FINISHES = {
	{ id = "plain", name = "Gloss", text = "Shiny paint in your colour", tex = "gloss" },
	{ id = "wood", name = "Stain", text = "The stained wood of the stage kit", tex = "wood" },
	{ id = "matte", name = "Matte", text = "Soft paint without shine", mat = Material.Rubber }, {
		id = "oak",
		name = "Oak",
		text = "Open wood grain",
		tex = "oak",
	},
	{ id = "rust", name = "Rust", text = "Old steel, rusting from the edges", tex = "rust" },
	{ id = "stripe", name = "Racing", text = "One wide stripe, two thin ones", tex = "stripe" },
	{ id = "leather", name = "Leather", text = "Stitched leather wrap", tex = "leather" },
	{ id = "satin", name = "Satin metal", text = "Your colour on metal, with a soft shine", tex = "satin" },
	{ id = "brushed", name = "Brushed", text = "Brushed metal", tex = "brushed" },
	{ id = "flame", name = "Flame maple", text = "Tiger stripes in the wood", tex = "flame" },
	{ id = "burl", name = "Burl", text = "Rare knotted wood", tex = "burl" },
	{ id = "pearl", name = "Pearl", text = "Pearl wrap of the sixties", tex = "pearl" },
	{ id = "diamond", name = "Diamond plate", text = "Truck floor steel", tex = "diamond" },
	{ id = "copper", name = "Hammered copper", text = "Every dent made by hand", tex = "copper" },
	{ id = "brass", name = "Brass", text = "Polished, with two rolled beads", tex = "brass" },
	{ id = "marble", name = "Marble", text = "Stone in your colour, white veins", tex = "marble" },
	{ id = "burst", name = "Dark burst", text = "Your colour, dark at the edges", tex = "burst" },
	{ id = "carbon", name = "Carbon", text = "Carbon weave", tex = "carbon" },
	{
		id = "acrylic",
		name = "Clear acrylic",
		text = "See-through shell with a tint",
		mat = Material.Glass,
		refl = 0.05,
		clear = 0.55,
	}, { id = "ice", name = "Ice", text = "Frozen shell", mat = Material.Ice, refl = 0.1, clear = 0.15 }, {
		id = "sparkle",
		name = "Sparkle",
		text = "Big glitter flakes",
		tex = "sparkle",
	},
	{ id = "lava", name = "Lava", text = "Cracks full of fire", tex = "lava" },
	{ id = "glow", name = "Glow", text = "The whole shell shines", mat = Material.Neon }, {
		id = "candy",
		name = "Candy chrome",
		text = "A mirror in your colour",
		tex = "mirror",
	},
	{ id = "chrome", name = "Chrome", text = "A mirror", tex = "chrome", col = "C8CED6" },
	{ id = "blackchrome", name = "Black chrome", text = "A dark mirror", tex = "mirror", col = "1C1D24" },
	{ id = "gold", name = "Real gold", text = "The top prize", tex = "gold", col = "D9A032" },
}

VBDrumShopLooks.TWO = {
	{
		id = "stripes",
		name = "Hoop stripes",
		text = "Bands in two colours",
		n = 5,
		at = function(p): number return math.floor(p * 5) % 2 end,
	}, {
		id = "split",
		name = "Split",
		text = "Half and half",
		n = 2,
		at = function(p): number
			return if p > 0.5 then 1 else 0
		end,
	}, {
		id = "fade",
		name = "Fade",
		text = "One colour runs into the other",
		n = 8,
		at = function(p): number return math.clamp((p - 0.06) / 0.88, 0, 1) end,
	}, {
		id = "duo",
		name = "Burst",
		text = "The second colour at both ends",
		n = 9,
		at = function(p): number return math.abs(p * 2 - 1) end,
	},
}

VBDrumShopLooks.HEADS = {
	{ id = "coated", name = "Coated", text = "The classic white head", tex = "coated" },
	{ id = "greedrum", name = "GREEDRUM", text = "The house brand", tex = "greedrum" },
	{ id = "clearline", name = "Clearline", text = "A clear head with a ring", tex = "clearline" },
	{ id = "ebony", name = "Ebony", text = "A black head", tex = "ebony" },
	{ id = "port_white", name = "Studio White", text = "Coated white, mic hole, ready", tex = "port_white" },
	{ id = "port_black", name = "Ebony Chrome", text = "Black head, chrome port, loud", tex = "port_black" },
	{ id = "fiber", name = "Fiberskin", text = "Warm old calfskin look", tex = "fiber" },
	{ id = "jazz", name = "Jazz Club", text = "Small shield, late night swing", tex = "jazz" },
	{ id = "felt", name = "Felt Strip", text = "Sixties thump, felt strip inside", tex = "felt" },
	{ id = "worn", name = "Well Played", text = "Ten thousand hits, still going", tex = "worn" },
	{ id = "stencil", name = "Road Stencil", text = "Sprayed backstage, scratched on tour", tex = "stencil" },
	{ id = "script", name = "Beat Script", text = "Big script from the beat years", tex = "script" },
	{ id = "marching", name = "Parade Drum", text = "Lead the parade in gold", tex = "marching" },
	{ id = "crest", name = "Band Crest", text = "Royal arms of loud music", tex = "crest" },
}

VBDrumShopLooks.SWAPPED = { skull = "crest", real_wolf = "crest", checker = "port_black" }

VBDrumShopLooks.FINISH = {}
VBDrumShopLooks.MODE = {}
VBDrumShopLooks.HEAD = {}
for _, finish in ipairs(VBDrumShopLooks.FINISHES) do
	VBDrumShopLooks.FINISH[finish.id] = finish
end
for _, v in ipairs(VBDrumShopLooks.TWO) do
	VBDrumShopLooks.MODE[v.id] = v
end
for _, head in ipairs(VBDrumShopLooks.HEADS) do
	VBDrumShopLooks.HEAD[head.id] = head
end

return VBDrumShopLooks