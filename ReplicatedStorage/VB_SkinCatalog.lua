local VBSkinCatalog = {}

VBSkinCatalog.MODEL_FOLDER = "VB_SkinModels"

function VBSkinCatalog.findModel(p)
	local model = type(p) == "table" and p.Model or p
	if type(model) ~= "string" then return nil end
	local child = game:GetService("ReplicatedStorage"):FindFirstChild(VBSkinCatalog.MODEL_FOLDER)
	if not child then return nil end
	local v = child:FindFirstChild(model)
	if v then return v end
	for _, folder in ipairs(child:GetChildren()) do
		if folder:IsA("Folder") then
			v = folder:FindFirstChild(model)
			if v then return v end
		end
	end
	local VB_OrchestraModels = game:GetService("ReplicatedStorage"):FindFirstChild("VB_OrchestraModels")
	return VB_OrchestraModels and VB_OrchestraModels:FindFirstChild(model) or nil
end
VBSkinCatalog.RARITIES = { "Common", "Uncommon", "Rare", "Limited" }
VBSkinCatalog.RARITY_COLOR = {
	Common = Color3.fromRGB(170, 170, 185),
	Uncommon = Color3.fromRGB(70, 190, 110),
	Rare = Color3.fromRGB(90, 150, 255),
	Limited = Color3.fromRGB(235, 70, 130),
}

local color = Color3.fromRGB(16, 16, 18)
local color2 = Color3.fromRGB(214, 172, 70)
local paint = {}

do
	local v = { "Body", "Body_Cover", "Neck", "Headstock", "Headstock_Flag", "Knobs", "Pickups_Inserts" }
	local v2 = {
		"Body_Binding", "Body_Pickguard", "Body_Pickguard2", "Pickups", "Bridge", "Tuners", "Tuners_Housing", "Tuners_Posts",
		"Hardware_Vibrato", "Hardware_ArmTip", "Hardware_BridgeCover", "Hardware_NeckPlates", "Hardware_Screws", "Hardware_StrapButtons",
		"Hardware_Jack", "Knobs_Caps", "Switch", "Headstock_Logo", "Inlay", "Inlay_SideDots", "Nut",
	}
	for _, v3 in ipairs({
		"",
		"_B",
		"_G",
	}) do
		for _, v4 in ipairs(v) do
			paint[v4 .. v3] = { Color = color, Material = Enum.Material.SmoothPlastic }
		end
		for _, v4 in ipairs(v2) do
			paint[v4 .. v3] = { Color = color2, Material = Enum.Material.Foil }
		end
	end
end

local v = {
	{
		SkinId = "guitar_classic_sunburst",
		DisplayName = "Starter Guitar",
		Description = "The guitar everyone starts with. A sleek black body, white pickguard and a bright, clean tone.",
		InstrumentType = "guitar",
		UseBuiltInModel = true,
		ModelGroup = "guitar_starter",
		FinishName = "Classic Black",
		FinishOrder = 1,
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Common",
		IsDefault = true,
		SortOrder = 1,
	},

	{
		SkinId = "guitar_sk",
		DisplayName = "SK Guitar Limited Skin",
		Description = "The SK Guitar pairs striking pink and blue with the pride and spirit of Suankularb. Its bold design celebrates courage, unity, and the confidence to stand tall.",
		DescriptionTH = "กีตาร์ SK สีชมพู–ฟ้าสะดุดตา ผสานความงดงามเข้ากับพลังใจและความภาคภูมิใจในสวนกุหลาบ ดีไซน์โดดเด่น ชวนให้นึกถึงความกล้าหาญ ความสามัคคี และจิตวิญญาณที่ไม่ยอมแพ้",
		InstrumentType = "guitar",
		Model = "SK_Guitar",
		ModelGroup = "sk_guitar",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Limited",
		IsLimited = true,
		Exclusive = true,
		Giftable = true,
		SortOrder = 20,
		HideUnlessOwned = true,
	},

	{
		SkinId = "guitar_glender_tsunami", DisplayName = "Glender Tsunami", Description = "The Glender Tsunami is a limited single-cutaway six-string with a great breaking wave painted across its cream top. A wood-coloured back, a maple neck with a dark rosewood board, one slanted bridge pickup and three brass saddles give it a bright, punchy twang.",
		DescriptionTH = "Glender Tsunami กีตาร์หกสายรุ่นลิมิเต็ด ทรงคัตอะเวย์เดี่ยว ลายคลื่นยักษ์บนท็อปสีครีม ด้านหลังสีไม้ คอเมเปิลกับฟิงเกอร์บอร์ดโรสวูดสีเข้ม ปิกอัพบริดจ์เอียงหนึ่งตัว และแซดเดิลทองเหลืองสามชิ้น ให้เสียงใส คม และมีพลัง",
		InstrumentType = "guitar", Model = "Glender_Tsunami", ModelGroup = "glender_tsunami", FinishName = "Standard", FinishOrder = 1,

		Paint = {
			Body = { Color = Color3.new(1, 1, 1), Texture = "rbxassetid://137810058529500" },
		},
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Limited",
		IsLimited = true,
		Exclusive = true,
		Giftable = true,
		SortOrder = 179,
		HideUnlessOwned = true,
	}, {
		SkinId = "guitar_maytallica",
		DisplayName = "Maytallica",
		Description = "One guitar. One owner. Maytallica is a custom-built headless guitar made for Mayta alone: a matte black body licked by orange flames, a maple neck with MAYTA inlaid in glowing ember-orange, and black hardware from headstock to bridge. There is only one in the whole game.",
		DescriptionTH = "Maytallica กีตาร์ไร้หัวสั่งทำพิเศษสำหรับ Mayta คนเดียว ตัวสีดำด้านลุกโชนด้วยเปลวไฟสีส้ม คอเมเปิลฝังตัวอักษร MAYTA สีส้มเรืองแสง พร้อมอุปกรณ์สีดำทั้งตัว มีเพียงตัวเดียวในเกมทั้งเกม",
		InstrumentType = "guitar",
		Model = "Maytalica_split",
		ModelGroup = "maytallica",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Limited",
		IsLimited = true,
		Exclusive = true,
		Giftable = true,
		SortOrder = 22,
		SizeScale = 0.9,
		RealStringOrder = true,
		HideUnlessOwned = true,
	},

	{
		SkinId = "guitar_phin",
		DisplayName = "Phin",
		Description = "The phin is a traditional three-string Thai lute from Isan, the north-east of Thailand. It is played with a plectrum and its warm, bright, singing tone has made it a favourite in folk music. GD stands for Greed's Song Bird: a little songbird that sings for Greed's stage. Play it with its own diatonic neck, its own tunings, and clean or chorus tones.",
		DescriptionTH = "พิณเป็นเครื่องดนตรีพื้นบ้านของชาวอีสานในประเทศไทย มีสามสาย ดีดด้วยปิ๊ก เสียงใสอบอุ่นกังวาน ชวนให้นึกถึงดนตรีพื้นบ้าน GD ย่อมาจาก Greed's Song Bird นกขับขานแห่งเวทีของ Greed มาพร้อมคอเฉพาะแบบไดอะโทนิก ระบบจูนของตัวเอง และโทนเสียง Clean กับ Chorus",
		InstrumentType = "guitar",
		Model = "PhinModel",
		Instrument = "phin",
		ModelGroup = "phin",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 300,
		CurrencyType = "GreedCoins",
		Rarity = "Uncommon",
		IsFeatured = true,
		Giftable = true,
		SortOrder = 21,
	},

	{
		SkinId = "sax_standard",
		DisplayName = "Saxophone",
		Description = "Switch between alto and tenor. Hold a key to sustain a note and watch the keys move with your fingering. Buying the saxophone adds it to your hotbar.",
		DescriptionTH = "สลับเสียงแซกโซโฟนอัลโตและเทเนอร์ได้ กดค้างเพื่อลากเสียง คีย์บนเครื่องจะขยับตามโน้ตที่เล่น เมื่อซื้อแล้วจะอยู่ในแถบเครื่องมือ",
		InstrumentType = "sax",
		Model = "Saxophone",
		ModelGroup = "saxophone",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 5000,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = false,
		SortOrder = 1,
	},

	{
		SkinId = "guitar_gd_acoustic",
		DisplayName = "GD Acoustic",
		Description = "A classic six-string acoustic with a warm spruce top, a deep rosewood-brown body and creamy ivory binding. A black-and-ivory rosette rings the sound hole, and the treble-side cutaway lets your fretting hand reach the high notes. GD stands for Greed's Song Bird: unplugged, honest and made for singing along.",
		DescriptionTH = "กีตาร์อะคูสติกหกสายสไตล์คลาสสิก หน้าไม้สปรูซโทนอบอุ่น ตัวสีน้ำตาลเข้มแบบโรสวูด ขอบสีงาช้างนุ่มตา มีวงโรเซ็ตต์ขาว–ดำล้อมรอบปากกีตาร์ และคัตอะเวย์ฝั่งสายเสียงแหลมช่วยให้มือกดเอื้อมถึงโน้ตสูงได้ง่าย GD ย่อมาจาก Greed's Song Bird เสียงใสไร้ไฟฟ้า จริงใจ เหมาะกับการร้องคลอไปด้วย",
		InstrumentType = "acoustic",
		Model = "GD_Acoustic",
		ModelGroup = "gd_acoustic",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 300,
		CurrencyType = "GreedCoins",
		Rarity = "Uncommon",
		Giftable = true,
		SortOrder = 23,
	},

	{
		SkinId = "acoustic_kagune_electric",
		DisplayName = "Kagune Electric Acoustic",
		Description = "A black six-string electric acoustic with a bound body, vine fretboard inlay and recessed rear tuning keys. Plays the existing acoustic and nylon tones.",
		DescriptionTH = "กีตาร์โปร่งไฟฟ้าหกสายสีดำ ขอบบอดี้ประณีต ลายเถาวัลย์บนฟิงเกอร์บอร์ด และลูกบิดฝังด้านหลัง เล่นโทนอะคูสติกและไนลอนได้",
		InstrumentType = "acoustic",
		Model = "Kagune_ElectricAcoustic",
		ModelGroup = "kagune_electric_acoustic",
		FinishName = "Black",
		FinishOrder = 1,
		Price = 300,
		CurrencyType = "GreedCoins",
		Rarity = "Uncommon",
		Giftable = true,
		SortOrder = 23.25,
	},

	{
		SkinId = "acoustic_greed_parlor",
		DisplayName = "Greed Acoustic",
		Description = "A small-bodied parlor acoustic with a cream top, a dark mahogany back and neck, a slotted headstock and a tortoise pickguard with the gold G. Light, sweet and close to the ear, it is the reward for seven days on Greed's stage. Plays the ACOUSTIC and NYLON tones.",
		DescriptionTH = "กีตาร์โปร่งทรงพาร์เลอร์ตัวเล็ก หน้าไม้สีครีม หลังและคอไม้มะฮอกกานีสีเข้ม หัวกีตาร์แบบเจาะช่อง และปิกการ์ดลายกระดองเต่าพร้อมโลโก้ G สีทอง เสียงใสหวานและใกล้หู เป็นรางวัลสำหรับผู้ที่มาเล่นบนเวทีของ Greed ครบเจ็ดวัน เล่นได้ทั้งโทน ACOUSTIC และ NYLON",
		InstrumentType = "acoustic",
		Model = "Greed_Acoustic",
		ModelGroup = "greed_acoustic",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Limited",
		IsLimited = true,
		Exclusive = true,
		Giftable = true,
		HideUnlessOwned = true,
		SortOrder = 23.5,
	},

	{
		SkinId = "guitar_greedson_junior",
		DisplayName = "Greedson Junior",
		Description = "The Greedson Junior is a lean, no-nonsense single-cutaway six-string in metallic steel blue. One bold single-coil pickup, a wrap-around chrome bridge and just two knobs keep it simple, loud and punchy. A black pickguard and headstock with a gold logo, a dark fretboard and a slim, comfortable neck make it a favourite for raw, gritty rock and fast garage jams.",
		DescriptionTH = "Greedson Junior คือกีตาร์หกสายทรงคัตอะเวย์เดี่ยวสีน้ำเงินเหล็กเมทัลลิก เรียบง่าย ตรงไปตรงมา มีปิกอัพซิงเกิลคอยล์ตัวเดียว บริดจ์โครเมียมแบบพันรอบ และลูกบิดแค่สองตัว ให้เสียงดัง พุ่ง และกระชับ ปิกการ์ดกับหัวกีตาร์สีดำโลโก้ทอง ฟิงเกอร์บอร์ดสีเข้ม และคอบางจับถนัดมือ เป็นที่รักของสายร็อกดิบ ๆ และการแจมในโรงรถ",
		InstrumentType = "guitar",
		Model = "Greedson_Junior",
		ModelGroup = "greedson_junior",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1000,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 24,
	},

	{
		SkinId = "guitar_greedson_custom",
		DisplayName = "Greedson Custom",
		Description = "The flagship of the Greedson line: a single-cutaway six-string with a glossy ebony-black body, creamy ivory binding around the body and neck, and gold hardware from the bridge to the tuners. Two humbucking pickups, a black pickguard with white trim and a rosewood fretboard with pearl block inlays give it a thick, warm, singing tone made for big stages. Finished by hand for players who want to look as good as they sound.",
		DescriptionTH = "ไอคอนของตระกูล Greedson กีตาร์หกสายทรงคัตอะเวย์เดี่ยว ตัวสีดำเงาแบบไม้มะเฮอกานีขัดเงา ขอบสีงาช้างรอบตัวและคอ ฮาร์ดแวร์สีทองตั้งแต่บริดจ์ถึงลูกบิด ปิกอัพฮัมบักเกอร์สองตัว ปิกการ์ดดำขอบขาว และฟิงเกอร์บอร์ดโรสวูดฝังมุกทรงบล็อก ให้เสียงหนา อุ่น และกังวาน เหมาะกับเวทีใหญ่ ตกแต่งด้วยมือสำหรับคนที่อยากดูดีพอ ๆ กับเสียงที่เล่น",
		InstrumentType = "guitar",
		Model = "Greedson_Custom",
		ModelGroup = "greedson_custom",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1300,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 25,
	},

	{
		SkinId = "guitar_greed_from_hell",
		DisplayName = "Greed from Hell",
		Description = "A razor-edged, lightning-bolt-shaped six-string with a metallic electric-blue body streaked with white lightning across a black fade. The swept-back pointed headstock carries a winged Greed logo, the fretboard is dark rosewood, and a locking tremolo lets you dive and squeal without losing tune. Hot humbuckers, black hardware and an aggressive silhouette make it a stage weapon for fast, heavy, loud playing.",
		DescriptionTH = "กีตาร์หกสายทรงสายฟ้าคมกริบ ตัวสีน้ำเงินอิเล็กทริกเมทัลลิก มีลายสายฟ้าสีขาวพาดบนพื้นดำไล่เฉด หัวกีตาร์แหลมเฉียงไปด้านหลังพร้อมโลโก้ปีก Greed ฟิงเกอร์บอร์ดโรสวูดสีเข้ม และบริดจ์ล็อกทรีโมโลที่ให้โยกไดฟ์หรือกรีดเสียงโดยจูนไม่เพี้ยน ปิกอัพฮัมบักเกอร์พลังสูง ฮาร์ดแวร์สีดำ และรูปทรงดุดัน เป็นอาวุธประจำเวทีสำหรับการเล่นเร็ว หนัก และดัง",
		InstrumentType = "guitar",
		Model = "Greed_From_Hell",
		ModelGroup = "greed_from_hell",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1500,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 26,
	},

	{
		SkinId = "guitar_hell_kitty",
		DisplayName = "Hell Kitty",
		Description = "Sweet on the outside, savage on the stage. The Hell Kitty is a glossy bubblegum-pink six-string with a creamy white pickguard drawn as a kitty face: black eyes and whiskers, a tiny golden nose and a blood-red pentagram that gives the game away. A honey-maple neck with a lighter maple fretboard and red inlays, white knobs and pickups, shiny chrome hardware and a pink headstock carrying the Hell Kitty logo finish the look. Bring the sparkle, bring the scream, and play it loud.",
		DescriptionTH = "หวานนอก ดุในบนเวที Hell Kitty คือกีตาร์หกสายสีชมพูบับเบิลกัมเงาวับ ปิกการ์ดสีขาวครีมวาดเป็นหน้าแมว มีตาและหนวดสีดำ จมูกสีทองจิ๋ว และดาวห้าแฉกสีแดงเลือดที่บอกทุกอย่าง คอเมเปิลสีน้ำผึ้งพร้อมฟิงเกอร์บอร์ดเมเปิลสีอ่อนและจุดฝังสีแดง ลูกบิดกับปิกอัพสีขาว ฮาร์ดแวร์โครเมียมวาว และหัวกีตาร์สีชมพูพร้อมโลโก้ Hell Kitty ใส่ความระยิบระยับ ใส่เสียงกรีด แล้วเล่นให้ดังสุดเสียง",
		InstrumentType = "guitar",
		Model = "Hell_Kitty",
		ModelGroup = "hell_kitty",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1500,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 27,
	},

	{
		SkinId = "guitar_mahtang",
		DisplayName = "Mahtang",
		Description = "A short-scale, offset-waist six-string in sky turquoise with white racing stripes and a deep red tortoiseshell pickguard. A honey-maple neck with a rosewood fretboard, a chrome vibrato and bridge, and a row of tiny switches make it a quirky, jangly favourite with a bright, snappy bite for punk and indie.",
		DescriptionTH = "กีตาร์หกสายสเกลสั้นทรงเอวเยื้องสีฟ้าเทอร์ควอยซ์ คาดแถบแข่งสีขาว ปิกการ์ดลายกระดองเต่าสีแดงเข้ม คอเมเปิลสีน้ำผึ้งพร้อมฟิงเกอร์บอร์ดโรสวูด คันโยกและบริดจ์โครเมียม กับสวิตช์ตัวจิ๋วเรียงแถว ให้เสียงสดใส กรอบ และมีเอกลักษณ์ เหมาะกับสายพังก์และอินดี้",
		InstrumentType = "guitar",
		Model = "Mahtang",
		ModelGroup = "mahtang",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1200,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 30,
	},

	{
		SkinId = "guitar_exp",
		DisplayName = "EXP",
		Description = "A sharp, angular six-string in arctic white with black hardware, two black humbuckers and a rosewood fretboard with pearl dot inlays. The gold EXP logo on the headstock and the boldly pointed body make it a stage-ready machine for heavy riffs, fast leads and loud nights.",
		DescriptionTH = "กีตาร์หกสายทรงเหลี่ยมคมสีขาวอาร์กติก ฮาร์ดแวร์สีดำ ปิกอัพฮัมบักเกอร์สีดำสองตัว และฟิงเกอร์บอร์ดโรสวูดฝังจุดมุก โลโก้ EXP สีทองบนหัวกีตาร์กับตัวทรงแหลมโดดเด่น เป็นเครื่องจักรบนเวทีสำหรับริฟฟ์หนัก ๆ โซโล่เร็ว ๆ และค่ำคืนที่ดังสนั่น",
		InstrumentType = "guitar",
		Model = "EXP",
		ModelGroup = "exp",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1200,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 31,
	},

	{
		SkinId = "guitar_greedson_flying_v",
		DisplayName = "Greedson Flying V",
		Description = "The Greedson Flying V is a bold V-shaped six-string in creamy ivory with a white pickguard, two humbuckers, chrome hardware and a rosewood fretboard. Its wing-shaped body and the Greedson script on the headstock give it a loud, full-of-attitude look and a thick, cutting rock tone.",
		DescriptionTH = "Greedson Flying V คือกีตาร์หกสายทรงตัววีสีงาช้างครีม ปิกการ์ดสีขาว ปิกอัพฮัมบักเกอร์สองตัว ฮาร์ดแวร์โครเมียม และฟิงเกอร์บอร์ดโรสวูด ตัวทรงปีกกับลายเซ็น Greedson บนหัวกีตาร์ให้ลุคที่ดัง เต็มไปด้วยออร่า และเสียงร็อกหนาคมกริบ",
		InstrumentType = "guitar",
		Model = "Greedson_Flying_V",
		ModelGroup = "greedson_flying_v",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1200,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 32,
	},

	{
		SkinId = "guitar_glender_ranchero",
		DisplayName = "Glender Ranchero",
		Description = "The Glender Ranchero is a bright, twangy single-cutaway six-string in warm butterscotch with a black pickguard, a golden maple neck and a maple fretboard with black dot inlays. Chrome hardware, a brass bridge and two single-coil pickups give it a crisp, snappy bite that cuts through any band. Simple, honest and always ready to play.",
		DescriptionTH = "Glender Ranchero คือกีตาร์หกสายทรงคัตอะเวย์เดี่ยวสีบัตเตอร์สก็อตอบอุ่น ปิกการ์ดสีดำ คอเมเปิลสีทองพร้อมฟิงเกอร์บอร์ดเมเปิลฝังจุดดำ ฮาร์ดแวร์โครเมียม บริดจ์ทองเหลือง และปิกอัพซิงเกิลคอยล์สองตัว ให้เสียงใส กรอบ และพุ่งทะลุวงได้ทุกแนวเพลง เรียบง่าย ตรงไปตรงมา พร้อมเล่นเสมอ",
		InstrumentType = "guitar",
		Model = "Glender_Ranchero",
		ModelGroup = "glender_ranchero",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1200,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 28,
	},

	{
		SkinId = "guitar_greedson_devil",
		DisplayName = "Greedson Devil",
		Description = "The Greedson Devil is a double-horn six-string in deep cherry red with a black pickguard edged in white and a black headstock carrying the white Greedson logo. A rosewood fretboard with pearl inlays and cream binding, chrome tune-o-matic hardware and a rhythm / treble switch give it a thick, snarling tone for loud, fast and dirty rock.",
		DescriptionTH = "Greedson Devil คือกีตาร์หกสายทรงสองเขาสีแดงเชอร์รีเข้ม ปิกการ์ดสีดำขอบขาว และหัวกีตาร์สีดำพร้อมโลโก้ Greedson สีขาว ฟิงเกอร์บอร์ดโรสวูดฝังมุกพร้อมขอบสีครีม ฮาร์ดแวร์โครเมียมแบบทูนโอแมติก และสวิตช์ Rhythm / Treble ให้เสียงหนา ดุ และกร้าว เหมาะกับร็อกที่ดัง เร็ว และสกปรก",
		InstrumentType = "guitar",
		Model = "Greedson_Devil",
		ModelGroup = "greedson_devil",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1200,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 29,
	},

	{
		SkinId = "guitar_glender_coastline",
		DisplayName = "Glender Coastline",
		Description = "The Glender Coastline is a big offset-waist six-string in cool sonic blue with a dark tortoiseshell pickguard, a golden maple neck and a rosewood fretboard with pearl dots. Two wide soapbar pickups, a floating bridge and a vibrato arm give it a lush, shimmering surf tone that can also get loud and wild. Made for surf, indie and dreamy reverb-soaked chords.",
		DescriptionTH = "Glender Coastline คือกีตาร์หกสายทรงเอวเยื้องตัวใหญ่ สีฟ้าโซนิกเย็นตา ปิกการ์ดลายกระดองเต่าสีเข้ม คอเมเปิลสีทอง และฟิงเกอร์บอร์ดโรสวูดฝังจุดมุก ปิกอัพโซปบาร์ตัวกว้างสองตัว บริดจ์ลอย และคันโยกวิบราโต ให้เสียงเซิร์ฟใสระยิบระยับ และดังจัดจ้านได้เมื่อต้องการ เหมาะกับเซิร์ฟ อินดี้ และคอร์ดฟุ้งๆ ที่เต็มไปด้วยรีเวิร์บ",
		InstrumentType = "guitar",
		Model = "Glender_Coastline",
		ModelGroup = "glender_coastline",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 1200,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 30,
	},

	{
		SkinId = "guitar_rex",
		DisplayName = "REX",
		Description = "The REX is a headless six-string with a sharp, faceted body in gunmetal grey and a darker treble-side panel. Two black humbuckers, a headless bridge with tuners at the tail and a slim 24-fret neck make it light, perfectly balanced and fast. Built for modern metal, prog and shred.",
		DescriptionTH = "REX คือกีตาร์หกสายไร้หัว ตัวกีตาร์เหลี่ยมคมกริบสีเทาเหล็ก มีแผ่นสีเข้มกว่าฝั่งสายเสียงแหลม ปิกอัพฮัมบักเกอร์สีดำสองตัว บริดจ์ไร้หัวพร้อมลูกบิดที่ปลายตัว และคอบาง 24 เฟร็ต เบา สมดุล และเล่นได้เร็ว สร้างมาเพื่อเมทัลสมัยใหม่ โปรเกรสซีฟ และการโซโลเร็ว",
		InstrumentType = "guitar",
		Model = "REX",
		ModelGroup = "rex",
		FinishName = "Gunmetal",
		FinishOrder = 1,
		Price = 2500,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 31,
	},

	{
		SkinId = "guitar_exp_arrow",
		DisplayName = "EXP Arrow",
		Description = "The EXP Arrow is a razor-sharp arrow guitar in satin black. Faceted bevels run along both wings, a pointed six-in-line headstock is tilted back, and a locking tremolo with one hot humbucker keeps every dive bomb in tune. Made for black metal, thrash and screaming solos.",
		DescriptionTH = "EXP Arrow กีตาร์ทรงลูกศรคมกริบสีดำด้าน ขอบตัดเป็นเหลี่ยมตลอดทั้งสองปีก หัวกีตาร์แหลมลูกบิดเรียงหกตัวเอียงไปด้านหลัง คันโยกแบบล็อกสายกับปิกอัพฮัมบักเกอร์เสียงแรงหนึ่งตัว กดคันโยกแค่ไหนสายก็ไม่เพี้ยน เหมาะกับแบล็กเมทัล แทรช และโซโลเสียงกรีดร้อง",
		InstrumentType = "guitar",
		Model = "EXP_Arrow",
		ModelGroup = "exp_arrow",
		FinishName = "Satin Black",
		FinishOrder = 1,
		Price = 1500,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 32,
	},

	{
		SkinId = "guitar_kagune_jcustom",
		DisplayName = "Kagune J-Custom",
		Description = "The Kagune J-Custom is a hand-finished superstrat with an amber quilted top, a slim maple neck and a rosewood board inlaid with a tree-of-life vine in abalone and pearl. Gold hardware, a locking tremolo and an HSH pickup set give it every sound from glassy cleans to soaring leads.",
		DescriptionTH = "Kagune J-Custom กีตาร์ซูเปอร์สแตรตงานประณีต ท็อปไม้ลายควิลท์สีอำพัน คอเมเปิลบาง ฟิงเกอร์บอร์ดโรสวูดฝังลายเถาวัลย์ต้นไม้แห่งชีวิตด้วยเปลือกหอยอบาโลนและมุก ฮาร์ดแวร์สีทอง คันโยกแบบล็อกสาย และปิกอัพ HSH ได้ทุกเสียงตั้งแต่คลีนใสกริ๊งจนถึงลีดพุ่งทะยาน",
		InstrumentType = "guitar",
		Model = "Kagune_JCustom",
		ModelGroup = "kagune_jcustom",
		FinishName = "Amber Quilt",
		FinishOrder = 1,
		Price = 2500,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 33,
	},

	{
		SkinId = "bass_kagune_6",
		DisplayName = "Kagune 6",
		Description = "The Kagune 6 is a six-string bass with a sculpted satin-black body, a rosewood board and a low B to high C range. Two soapbar pickups and an active preamp give a deep, tight low end and bright, singing highs for chords and solos.",
		DescriptionTH = "Kagune 6 เบสหกสาย ตัวสีดำด้านเซาะโค้งรับตัวผู้เล่น ฟิงเกอร์บอร์ดโรสวูด เล่นได้ตั้งแต่สาย B ต่ำถึงสาย C สูง ปิกอัพโซปบาร์สองตัวกับปรีแอมป์แบบแอคทีฟ ให้เสียงต่ำลึกแน่น และเสียงสูงใสพอจะเล่นคอร์ดหรือโซโลได้",
		InstrumentType = "bass",
		Model = "Kagune_Bass6",
		BassStrings = 6,
		ModelGroup = "kagune_bass6",
		FinishName = "Satin Black",
		FinishOrder = 1,
		TweakZDeg = 180,
		Price = 2000,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 34,
	},

	{
		SkinId = "bass_hex_5",
		DisplayName = "HEX 5",
		Description = "The HEX 5 is a headless five-string bass with an angular black body, a roasted maple neck and tuners at the tail. Light, perfectly balanced and fast, with two soapbars for a modern, punchy tone.",
		DescriptionTH = "HEX 5 เบสห้าสายไร้หัว ตัวสีดำเหลี่ยมคม คอเมเปิลอบ ลูกบิดอยู่ที่ปลายตัว เบา สมดุล เล่นได้เร็ว ปิกอัพโซปบาร์สองตัวให้เสียงทันสมัยและกระชับ",
		InstrumentType = "bass",
		Model = "Hex_Bass5",
		BassStrings = 5,
		ModelGroup = "hex_bass5",
		FinishName = "Black",
		FinishOrder = 1,
		TweakZDeg = 180,
		Price = 2500,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 35,
	},

	{
		SkinId = "guitar_westwood_dn",
		DisplayName = "Westwood Double Neck",
		Description = "A sixties double neck in candy red with cream binding: a six-string guitar neck and a four-string short-scale bass neck on one body, chrome pickups, a vibrato and a bass bridge cover. One item: press BASS NECK on the guitar screen to play the bass neck, GUITAR NECK to go back.",
		DescriptionTH = "กีตาร์สองคอสไตล์ยุค 60 สีแดงแคนดี้ ขอบบายดิ้งสีครีม คอกีตาร์หกสายกับคอเบสสี่สายสเกลสั้นอยู่บนตัวเดียวกัน ปิกอัพโครเมียม คันโยกวิบราโต และฝาครอบบริดจ์เบส ใส่บนกีตาร์จะเล่นคอกีตาร์ ใส่บนเบสจะเล่นคอเบส",
		InstrumentType = "guitar",
		Model = "Westwood_DN_Guitar",
		CenterOnStrings = true,
		Companion = "bass_westwood_dn",
		ModelGroup = "westwood_dn",
		FinishName = "Candy Red",
		FinishOrder = 1,
		Price = 25000,
		CurrencyType = "GreedCoins",
		Rarity = "Legendary",
		Giftable = true,
		SortOrder = 36,
	},

	{
		SkinId = "bass_westwood_dn",
		DisplayName = "Westwood Double Neck",
		Description = "The Westwood double neck, played on its four-string short-scale bass neck.",
		DescriptionTH = "กีตาร์สองคอ Westwood เล่นด้วยคอเบสสี่สายสเกลสั้น",
		InstrumentType = "bass",
		Model = "Westwood_DN_Bass",
		CenterOnStrings = true,
		ModelGroup = "westwood_dn_bass",
		FinishName = "Candy Red",
		FinishOrder = 1,
		TweakZDeg = 180,
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Legendary",
		Exclusive = true,
		Giftable = false,
		Hidden = true,
		SortOrder = 37,
	},

	{
		SkinId = "guitar_westwood_dn_bg", DisplayName = "Westwood Double Neck Black & Gold", Description = "LIMITED EDITION: only 5 numbered copies. The Westwood double neck in gloss black with gold binding, gold pickguards and gold hardware, with a golden aura while you hold it. One item: press BASS NECK on the guitar screen to play the bass neck.",
		DescriptionTH = "รุ่นลิมิเต็ด มีเพียง 15 ตัว พร้อมหมายเลขประจำตัว กีตาร์สองคอ Westwood สีดำเงา ขอบบายดิ้งสีทอง ปิกการ์ดและฮาร์ดแวร์สีทอง มีออร่าสีทองขณะถือ ใส่บนกีตาร์เล่นคอกีตาร์ กด BASS NECK เพื่อเล่นคอเบส",
		InstrumentType = "guitar", Model = "Westwood_DN_Guitar", CenterOnStrings = true, Companion = "bass_westwood_dn_bg",

		Paint = paint, FamilyColor = Color3.fromRGB(16, 16, 18), LookBase = "guitar_westwood_dn", ModelGroup = "westwood_dn_bg", FinishName = "Black & Gold",
		FinishOrder = 1, Price = 0, CurrencyType = "GreedCoins", Rarity = "Limited", IsLimited = true, Exclusive = true, Giftable = false, HideUnlessOwned = true,
		SortOrder = 36.5,

		LimitedSale = { ProductId = 3741104784, Cap = 5, Robux = 500, Days = 7 },
		Aura = "gold",
	}, {
		SkinId = "bass_westwood_dn_bg", DisplayName = "Westwood Double Neck Black & Gold", Description = "The limited Black & Gold Westwood double neck, played on its four-string short-scale bass neck.",
		DescriptionTH = "กีตาร์สองคอ Westwood รุ่นลิมิเต็ดสีดำทอง เล่นด้วยคอเบสสี่สายสเกลสั้น", InstrumentType = "bass", Model = "Westwood_DN_Bass",
		CenterOnStrings = true,

		Paint = paint, FamilyColor = Color3.fromRGB(16, 16, 18),
		LookBase = "bass_westwood_dn",
		ModelGroup = "westwood_dn_bg_bass",
		FinishName = "Black & Gold",
		FinishOrder = 1,
		TweakZDeg = 180,
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Limited",
		IsLimited = true,
		Exclusive = true,
		Giftable = false,
		Hidden = true,
		SortOrder = 37.5,
		Aura = "gold",
	}, {
		SkinId = "bass_glender_supabass",
		DisplayName = "Glender Supabass",
		Description = "The Glender Supabass is a four-string bass built for a deep, round and steady low end. It has a glossy olympic-white body, a mint-green pickguard, a golden maple neck with black dot inlays, a split-coil pickup and shiny chrome hardware. Warm, punchy and easy to play, it is the bass that holds the whole band together.",
		DescriptionTH = "Glender Supabass คือเบสสี่สายที่สร้างมาเพื่อเสียงต่ำที่ลึก กลม และมั่นคง ตัวสีขาวโอลิมปิกเงา ปิกการ์ดสีเขียวมิ้นต์ คอเมเปิลสีทองฝังจุดดำ ปิกอัพแบบสปลิตคอยล์ และฮาร์ดแวร์โครเมียมวาว ให้เสียงอุ่น กระชับ เล่นง่าย เป็นเบสที่ช่วยยึดทั้งวงให้อยู่ด้วยกัน",
		InstrumentType = "bass",
		Model = "Glender_Bass",
		ModelGroup = "glender_supabass",
		FinishName = "Standard",
		FinishOrder = 1,
		TweakZDeg = 180,
		Price = 1200,
		CurrencyType = "GreedCoins",
		Rarity = "Rare",
		Giftable = true,
		SortOrder = 20,
	},

	{
		SkinId = "bass_default",
		DisplayName = "Standard Bass",
		Description = "The bass everyone starts with. Solid low end.",
		InstrumentType = "bass",
		UseBuiltInModel = true,
		ModelGroup = "standard_bass",
		FinishName = "Standard",
		FinishOrder = 1,
		Price = 0,
		CurrencyType = "GreedCoins",
		Rarity = "Common",
		IsDefault = true,
		SortOrder = 1,
	},
}

VBSkinCatalog.FAMILIES = {
	guitar_starter = {
		Title = "Starter Guitar", InstrumentType = "guitar", Base = "guitar_classic_sunburst", IdPrefix = "guitar_color_", Price = 250, Rarity = "Common",
		FirstSortOrder = 2, DescriptionEN = "The Starter Guitar in %s. The same sleek build, white pickguard and bright, clean tone as the guitar everyone starts with. Only the body color is different.",
		DescriptionTH = "กีตาร์สตาร์ทเตอร์สี%s ทรงเดิม ปิกการ์ดสีขาว เสียงใสสะอาดเหมือนกีตาร์ที่ทุกคนได้ตอนเริ่ม ต่างกันที่สีตัวกีตาร์เท่านั้น",

		Colors = {
			{
				Key = "candy_red",
				Name = "Candy Apple Red",
				NameTH = "แดงแอปเปิลแคนดี้",
				Color = Color3.fromRGB(190, 24, 40),
			}, {
				Key = "ocean_blue",
				Name = "Ocean Blue",
				NameTH = "น้ำเงินมหาสมุทร",
				Color = Color3.fromRGB(20, 104, 190),
			}, {
				Key = "seafoam_green",
				Name = "Seafoam Green",
				NameTH = "เขียวซีฟอม",
				Color = Color3.fromRGB(96, 205, 170),
			}, {
				Key = "sunset_orange",
				Name = "Sunset Orange",
				NameTH = "ส้มพระอาทิตย์ตก",
				Color = Color3.fromRGB(245, 120, 30),
			}, {
				Key = "royal_purple",
				Name = "Royal Purple",
				NameTH = "ม่วงรอยัล",
				Color = Color3.fromRGB(96, 40, 170),
			}, {
				Key = "olympic_white",
				Name = "Olympic White",
				NameTH = "ขาวโอลิมปิก",
				Color = Color3.fromRGB(244, 244, 240),
			}, {
				Key = "bubblegum_pink",
				Name = "Bubblegum Pink",
				NameTH = "ชมพูบับเบิลกัม",
				Color = Color3.fromRGB(250, 140, 190),
			}, {
				Key = "daphne_blue",
				Name = "Daphne Blue",
				NameTH = "ฟ้าแดฟนี",
				Color = Color3.fromRGB(120, 190, 220),
			}, {
				Key = "butterscotch",
				Name = "Butterscotch",
				NameTH = "เหลืองบัตเตอร์สก็อต",
				Color = Color3.fromRGB(232, 190, 90),
			}, {
				Key = "silver_sparkle",
				Name = "Silver Sparkle",
				NameTH = "เงินประกาย",
				Color = Color3.fromRGB(176, 180, 188),
			},
		},
	},

	standard_bass = {
		Title = "Standard Bass", InstrumentType = "bass", Base = "bass_default", IdPrefix = "bass_color_", Price = 250, Rarity = "Common", FirstSortOrder = 2,
		DescriptionEN = "The Standard Bass in %s. The same solid, steady low end as the bass everyone starts with. Only the body color is different.",
		DescriptionTH = "เบสสแตนดาร์ดสี%s ทรงเดิม เสียงต่ำหนักแน่นมั่นคงเหมือนเบสที่ทุกคนได้ตอนเริ่ม ต่างกันที่สีตัวเบสเท่านั้น",

		Colors = {
			{
				Key = "candy_red",
				Name = "Candy Apple Red",
				NameTH = "แดงแอปเปิลแคนดี้",
				Color = Color3.fromRGB(190, 24, 40),
			}, {
				Key = "ocean_blue",
				Name = "Ocean Blue",
				NameTH = "น้ำเงินมหาสมุทร",
				Color = Color3.fromRGB(20, 104, 190),
			}, {
				Key = "seafoam_green",
				Name = "Seafoam Green",
				NameTH = "เขียวซีฟอม",
				Color = Color3.fromRGB(96, 205, 170),
			}, {
				Key = "sunset_orange",
				Name = "Sunset Orange",
				NameTH = "ส้มพระอาทิตย์ตก",
				Color = Color3.fromRGB(245, 120, 30),
			}, {
				Key = "royal_purple",
				Name = "Royal Purple",
				NameTH = "ม่วงรอยัล",
				Color = Color3.fromRGB(96, 40, 170),
			}, {
				Key = "olympic_white",
				Name = "Olympic White",
				NameTH = "ขาวโอลิมปิก",
				Color = Color3.fromRGB(244, 244, 240),
			}, {
				Key = "bubblegum_pink",
				Name = "Bubblegum Pink",
				NameTH = "ชมพูบับเบิลกัม",
				Color = Color3.fromRGB(250, 140, 190),
			}, {
				Key = "daphne_blue",
				Name = "Daphne Blue",
				NameTH = "ฟ้าแดฟนี",
				Color = Color3.fromRGB(120, 190, 220),
			}, {
				Key = "butterscotch",
				Name = "Butterscotch",
				NameTH = "เหลืองบัตเตอร์สก็อต",
				Color = Color3.fromRGB(232, 190, 90),
			}, {
				Key = "silver_sparkle",
				Name = "Silver Sparkle",
				NameTH = "เงินประกาย",
				Color = Color3.fromRGB(176, 180, 188),
			},
		},
	},
}

for k, family in pairs(VBSkinCatalog.FAMILIES) do
	for i, color3 in ipairs(family.Colors) do
		v[#v + 1] = {
			SkinId = family.IdPrefix .. color3.Key, DisplayName = color3.Name,
			Description = string.format(family.DescriptionEN, color3.Name),
			DescriptionTH = string.format(family.DescriptionTH, color3.NameTH),
			InstrumentType = family.InstrumentType, UseBuiltInModel = true,
			Paint = {
				Body = { Color = color3.Color },
			},
			Family = k, FamilyColor = color3.Color,
			ModelGroup = k, FinishName = color3.Name, FinishOrder = i + 1,
			Price = family.Price, CurrencyType = "GreedCoins", Rarity = family.Rarity, Giftable = true,
			SortOrder = family.FirstSortOrder + i - 1,
		}
	end
end

local function c(red, green, blue): Color3 -- 175 equivalent calls inferred from this helper
	return Color3.fromRGB(red, green, blue)
end

local body2 = c(150, 20, 32) -- inferred equivalent call
local v2 = c(26, 26, 28) -- inferred equivalent call

local function set(title, model, modelGroup, base, idPrefix, firstSortOrder, price, instrumentType) -- 17 equivalent calls inferred from this helper
	return {
		Title = title, InstrumentType = instrumentType or "guitar", Model = model, ModelGroup = modelGroup,
		Base = base, IdPrefix = idPrefix, FirstSortOrder = firstSortOrder,
		Price = price, Rarity = "Rare", Exclusive = false, HideUnlessOwned = false,
		DescriptionEN = "The " .. title .. " in %s. The same model and hardware, with a different finish.",
		DescriptionTH = title .. " สี%s รุ่นและฮาร์ดแวร์เดิม เปลี่ยนเฉพาะสีของตัวกีตาร์",
	}
end
local function same(p, ...)
	local result = {}
	for _, v3 in ipairs({ ... }) do
		result[v3] = p
	end
	return result
end

local v3 = c(240, 238, 230) -- inferred equivalent call
local body_Pickguard = c(237, 229, 199) -- inferred equivalent call
local body3 = c(176, 180, 188) -- inferred equivalent call

VBSkinCatalog.FINISH_SETS = {}
local FINISH_SETS = VBSkinCatalog.FINISH_SETS

FINISH_SETS.mahtang = set("Mahtang", "Mahtang", "mahtang", "guitar_mahtang", "guitar_mahtang_", 33, 1000) -- inferred equivalent call
FINISH_SETS.mahtang.Finishes = {
	{
		Key = "lagoon_teal", Name = "Lagoon Teal", NameTH = "เขียวน้ำทะเลลากูน", Body = c(24, 108, 116), -- inferred equivalent call
		Parts = {
			Body_Stripes = c(156, 206, 220), -- inferred equivalent call
			Body_Pickguard = c(234, 226, 194), -- inferred equivalent call
			Headstock_Logo = c(232, 214, 150), -- inferred equivalent call
			Tuners_Buttons = c(236, 228, 200), -- inferred equivalent call
		},
	}, {
		Key = "fiesta_red",
		Name = "Fiesta Red",
		NameTH = "แดงเฟียสต้า",
		Body = c(186, 38, 40), -- inferred equivalent call
		Parts = { Body_Pickguard = c(234, 226, 194) }, -- inferred equivalent call
	}, {
		Key = "olympic_white",
		Name = "Olympic White",
		NameTH = "ขาวโอลิมปิก",
		Body = c(244, 244, 240), -- inferred equivalent call
		Parts = { Body_Stripes = c(70, 150, 210) }, -- inferred equivalent call
	}, {
		Key = "shell_pink",
		Name = "Shell Pink",
		NameTH = "ชมพูเปลือกหอย",
		Body = c(240, 170, 180), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	}, {
		Key = "jet_black",
		Name = "Jet Black",
		NameTH = "ดำสนิท",
		Body = c(22, 22, 24), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	},
}

FINISH_SETS.exp = set("EXP", "EXP", "exp", "guitar_exp", "guitar_exp_", 40, 1000) -- inferred equivalent call
FINISH_SETS.exp.Finishes = {
	{ Key = "ebony_black", Name = "Ebony Black", NameTH = "ดำอีโบนี", Body = v2, Parts = same(v2, "Neck", "Headstock") }, {
		Key = "cherry_red",
		Name = "Cherry Red",
		NameTH = "แดงเชอร์รี",
		Body = body2,
		Parts = same(body2, "Neck", "Headstock"),
	}, {
		Key = "electric_blue",
		Name = "Electric Blue",
		NameTH = "น้ำเงินอิเล็กทริก",
		Body = c(20, 92, 200), -- inferred equivalent call
		Parts = same(c(20, 92, 200), "Neck", "Headstock"), -- inferred equivalent call
	}, {
		Key = "gold",
		Name = "Gold",
		NameTH = "ทอง",
		Body = c(206, 164, 62), -- inferred equivalent call
		Parts = same(c(206, 164, 62), "Neck", "Headstock"), -- inferred equivalent call
	}, {
		Key = "korina_natural",
		Name = "Korina Natural",
		NameTH = "ไม้โคริน่าธรรมชาติ",
		Body = c(214, 168, 104), -- inferred equivalent call
		Parts = same(c(214, 168, 104), "Neck", "Headstock"), -- inferred equivalent call
	},
}

FINISH_SETS.greedson_flying_v = set( -- inferred equivalent call
	"Greedson Flying V",
	"Greedson_Flying_V",
	"greedson_flying_v",
	"guitar_greedson_flying_v",
	"guitar_greedson_flying_v_",
	47,
	1000
)
FINISH_SETS.greedson_flying_v.Finishes = {
	{
		Key = "cherry_red",
		Name = "Cherry Red",
		NameTH = "แดงเชอร์รี",
		Body = body2,
		Parts = same(body2, "Neck", "Headstock"),
	}, {
		Key = "ebony_black",
		Name = "Ebony Black",
		NameTH = "ดำอีโบนี",
		Body = v2,
		Parts = same(v2, "Neck", "Headstock"),
	}, {
		Key = "korina_natural", Name = "Korina Natural", NameTH = "ไม้โคริน่าธรรมชาติ", Body = c(214, 168, 104), -- inferred equivalent call
		Parts = { Neck = c(214, 168, 104), Headstock = c(214, 168, 104), Body_Pickguard = v2 }, -- inferred equivalent call
	}, {
		Key = "pelham_blue",
		Name = "Pelham Blue",
		NameTH = "ฟ้าเพลแฮม",
		Body = c(70, 122, 160), -- inferred equivalent call
		Parts = same(c(70, 122, 160), "Neck", "Headstock"), -- inferred equivalent call
	}, { Key = "silver", Name = "Silver", NameTH = "เงิน", Body = body3, Parts = same(body3, "Neck", "Headstock") },
}

FINISH_SETS.greedson_junior = set( -- inferred equivalent call
	"Greedson Junior",
	"Greedson_Junior",
	"greedson_junior",
	"guitar_greedson_junior",
	"guitar_greedson_junior_",
	54,
	900
)
FINISH_SETS.greedson_junior.Finishes = {
	{
		Key = "tv_yellow",
		Name = "TV Yellow",
		NameTH = "เหลืองทีวี",
		Body = c(226, 196, 92), -- inferred equivalent call
		Parts = same(c(226, 196, 92), "Neck"), -- inferred equivalent call
	}, { Key = "cherry_red", Name = "Cherry Red", NameTH = "แดงเชอร์รี", Body = body2, Parts = same(body2, "Neck") }, {
		Key = "ebony_black",
		Name = "Ebony Black",
		NameTH = "ดำอีโบนี",
		Body = v2,
		Parts = { Neck = v2, Body_Pickguard = body_Pickguard },
	},
}

FINISH_SETS.greedson_custom = set( -- inferred equivalent call
	"Greedson Custom",
	"Greedson_Custom",
	"greedson_custom",
	"guitar_greedson_custom",
	"guitar_greedson_custom_",
	61,
	1100
)
FINISH_SETS.greedson_custom.Finishes = {
	{
		Key = "alpine_white",
		Name = "Alpine White",
		NameTH = "ขาวอัลไพน์",
		Body = v3,
		Parts = same(v3, "Neck", "Headstock"),
	}, {
		Key = "wine_red",
		Name = "Wine Red",
		NameTH = "แดงไวน์",
		Body = c(110, 18, 30), -- inferred equivalent call
		Parts = same(c(110, 18, 30), "Neck", "Headstock"), -- inferred equivalent call
	}, {
		Key = "silverburst",
		Name = "Silverburst",
		NameTH = "ซิลเวอร์เบิร์สต์",
		Body = body3,
		Parts = same(body3, "Neck", "Headstock"),
	},
}

do
	local function bolts(p, body_Lightning_LightBlue, body_Lightning_White) -- 3 equivalent calls inferred from this helper
		return {
			Body_Blue = p,
			Neck_Blue = p,
			Body_Lightning_LightBlue = body_Lightning_LightBlue,
			Body_Lightning_White = body_Lightning_White,
		}
	end
	FINISH_SETS.greed_from_hell = set( -- inferred equivalent call
		"Greed from Hell",
		"Greed_From_Hell",
		"greed_from_hell",
		"guitar_greed_from_hell",
		"guitar_greed_from_hell_",
		68,
		1300
	)
	FINISH_SETS.greed_from_hell.Finishes = {
		{
			Key = "inferno_red",
			Name = "Inferno Red",
			NameTH = "แดงนรก",
			Body = c(190, 28, 28), -- inferred equivalent call
			Parts = bolts(c(190, 28, 28), c(255, 150, 60), c(255, 236, 170)), -- inferred equivalent call
		}, {
			Key = "toxic_green",
			Name = "Toxic Green",
			NameTH = "เขียวพิษ",
			Body = c(36, 160, 66), -- inferred equivalent call
			Parts = bolts(c(36, 160, 66), c(160, 255, 120), c(236, 255, 222)), -- inferred equivalent call
		}, {
			Key = "void_purple",
			Name = "Void Purple",
			NameTH = "ม่วงสุญญตา",
			Body = c(104, 40, 184), -- inferred equivalent call
			Parts = bolts(c(104, 40, 184), c(200, 150, 255), c(246, 236, 255)), -- inferred equivalent call
		},
	}
end

FINISH_SETS.hell_kitty = set( -- inferred equivalent call
	"Hell Kitty",
	"Hell_Kitty",
	"hell_kitty",
	"guitar_hell_kitty",
	"guitar_hell_kitty_",
	75,
	1300
)
FINISH_SETS.hell_kitty.Finishes = {
	{
		Key = "midnight",
		Name = "Midnight Kitty",
		NameTH = "แมวเที่ยงคืน",
		Body = c(22, 22, 26), -- inferred equivalent call
		Parts = same(c(22, 22, 26), "Body_Pink", "Headstock_Pink"), -- inferred equivalent call
	}, {
		Key = "mint",
		Name = "Mint Kitty",
		NameTH = "แมวมินต์",
		Body = c(150, 224, 200), -- inferred equivalent call
		Parts = same(c(150, 224, 200), "Body_Pink", "Headstock_Pink"), -- inferred equivalent call
	}, {
		Key = "lavender",
		Name = "Lavender Kitty",
		NameTH = "แมวลาเวนเดอร์",
		Body = c(190, 160, 230), -- inferred equivalent call
		Parts = same(c(190, 160, 230), "Body_Pink", "Headstock_Pink"), -- inferred equivalent call
	},
}

FINISH_SETS.glender_ranchero = set( -- inferred equivalent call
	"Glender Ranchero",
	"Glender_Ranchero",
	"glender_ranchero",
	"guitar_glender_ranchero",
	"guitar_glender_ranchero_",
	89,
	1000
)
FINISH_SETS.glender_ranchero.Finishes = {
	{
		Key = "olympic_white",
		Name = "Olympic White",
		NameTH = "ขาวโอลิมปิก",
		Body = c(244, 244, 240), -- inferred equivalent call
		Parts = { Body_Pickguard = v2 },
	}, {
		Key = "candy_apple_red",
		Name = "Candy Apple Red",
		NameTH = "แดงแอปเปิลแคนดี้",
		Body = c(190, 24, 40), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	}, {
		Key = "sonic_blue",
		Name = "Sonic Blue",
		NameTH = "น้ำเงินโซนิก",
		Body = c(92, 150, 200), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	}, {
		Key = "jet_black",
		Name = "Jet Black",
		NameTH = "ดำสนิท",
		Body = c(22, 22, 24), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	},
}

FINISH_SETS.greedson_devil = set( -- inferred equivalent call
	"Greedson Devil",
	"Greedson_Devil",
	"greedson_devil",
	"guitar_greedson_devil",
	"guitar_greedson_devil_",
	96,
	1000
)
FINISH_SETS.greedson_devil.Finishes = {
	{
		Key = "ebony_black", Name = "Ebony Black", NameTH = "ดำอีโบนี", Body = v2,
		Parts = { Neck = v2, Headstock = v2, Body_Pickguard = v3, Body_PickguardEdge = v2 },
	}, {
		Key = "alpine_white",
		Name = "Alpine White",
		NameTH = "ขาวอัลไพน์",
		Body = v3,
		Parts = same(v3, "Neck", "Headstock"),
	}, {
		Key = "pelham_blue",
		Name = "Pelham Blue",
		NameTH = "ฟ้าเพลแฮม",
		Body = c(70, 122, 160), -- inferred equivalent call
		Parts = same(c(70, 122, 160), "Neck", "Headstock"), -- inferred equivalent call
	}, {
		Key = "inferno_orange",
		Name = "Inferno Orange",
		NameTH = "ส้มนรก",
		Body = c(222, 92, 26), -- inferred equivalent call
		Parts = same(c(222, 92, 26), "Neck", "Headstock"), -- inferred equivalent call
	},
}

FINISH_SETS.glender_coastline = set( -- inferred equivalent call
	"Glender Coastline",
	"Glender_Coastline",
	"glender_coastline",
	"guitar_glender_coastline",
	"guitar_glender_coastline_",
	103,
	1000
)
FINISH_SETS.glender_coastline.Finishes = {
	{
		Key = "olympic_white",
		Name = "Olympic White",
		NameTH = "ขาวโอลิมปิก",
		Body = c(244, 244, 240), -- inferred equivalent call
	}, {
		Key = "candy_apple_red",
		Name = "Candy Apple Red",
		NameTH = "แดงแอปเปิลแคนดี้",
		Body = c(190, 24, 40), -- inferred equivalent call
	}, { Key = "surf_green", Name = "Surf Green", NameTH = "เขียวเซิร์ฟ", Body = c(128, 190, 162) }, { -- inferred equivalent call
		Key = "ice_blue_metallic",
		Name = "Ice Blue Metallic",
		NameTH = "ฟ้าน้ำแข็งเมทัลลิก",
		Body = c(168, 196, 214), -- inferred equivalent call
	}, {
		Key = "jet_black",
		Name = "Jet Black",
		NameTH = "ดำสนิท",
		Body = c(22, 22, 24), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	},
}

FINISH_SETS.rex = set("REX", "REX", "rex", "guitar_rex", "guitar_rex_", 110, 2500) -- inferred equivalent call
do
	local function rex(key, name, nameTH, p, body_Panel) -- 8 equivalent calls inferred from this helper
		return { Key = key, Name = name, NameTH = nameTH, Body = p, Parts = {
				Headstock = p,
				Body_Panel = body_Panel,
			} }
	end
	FINISH_SETS.rex.Finishes = {
		rex("stealth_black", "Stealth Black", "ดำสตีลธ์", c(30, 31, 34), c(14, 14, 16)), -- inferred equivalent call
		rex("arctic_white", "Arctic White", "ขาวอาร์กติก", c(226, 228, 230), c(150, 154, 160)), -- inferred equivalent call
		rex("blood_red", "Blood Red", "แดงเลือด", c(150, 18, 26), c(70, 10, 14)), -- inferred equivalent call
		rex("cobalt_blue", "Cobalt Blue", "น้ำเงินโคบอลต์", c(28, 70, 170), c(14, 32, 84)), -- inferred equivalent call
		rex("toxic_green", "Toxic Green", "เขียวพิษ", c(110, 200, 40), c(40, 80, 20)), -- inferred equivalent call
		rex("inferno_orange", "Inferno Orange", "ส้มนรก", c(226, 96, 22), c(90, 34, 10)), -- inferred equivalent call
		rex("royal_purple", "Royal Purple", "ม่วงรอยัล", c(92, 40, 160), c(42, 18, 76)), -- inferred equivalent call
		rex("desert_sand", "Desert Sand", "ทรายทะเลทราย", c(196, 170, 124), c(110, 92, 64)), -- inferred equivalent call
	}
end

do
	local function rexTex(key, name, nameTH, p, p2)
		return {
			Key = key, Name = name, NameTH = nameTH, Body = p, Parts = { Headstock = p, Body_Panel = c(20, 20, 22) }, -- inferred equivalent call
			Texture = "rbxassetid://" .. p2, TextureParts = { "Body", "Headstock" },
		}
	end
	for _, v4 in ipairs({
		rexTex("burl_natural", "Natural Burl", "เบิร์ลไม้ธรรมชาติ", c(180, 132, 80), "132328088192168"), -- inferred equivalent call
		rexTex("burl_blue", "Blue Burl", "เบิร์ลน้ำเงิน", c(30, 84, 188), "100923609518067"), -- inferred equivalent call
		rexTex("burl_teal", "Teal Burl", "เบิร์ลเขียวหัวเป็ด", c(22, 110, 100), "103319554030169"), -- inferred equivalent call
		rexTex("burl_inferno", "Inferno Burl", "เบิร์ลส้มนรก", c(200, 70, 14), "75353513340250"), -- inferred equivalent call
		rexTex("quilt_blue", "Blue Quilt", "ควิลท์น้ำเงิน", c(30, 74, 180), "128535992452608"), -- inferred equivalent call
		rexTex("quilt_purple", "Purple Quilt", "ควิลท์ม่วง", c(100, 50, 170), "101511125601742"), -- inferred equivalent call
		rexTex("flame_amber", "Amber Flame", "เฟลมอำพัน", c(220, 146, 36), "135991604147602"), -- inferred equivalent call
		rexTex("flame_cherry", "Cherry Flame", "เฟลมเชอร์รี", c(160, 28, 32), "124056648033295"), -- inferred equivalent call
		rexTex("rosewood", "Rosewood", "โรสวูด", c(88, 44, 26), "120492589493638"), -- inferred equivalent call
		rexTex("carbon_fiber", "Carbon Fiber", "คาร์บอนไฟเบอร์", c(40, 42, 46), "120691830469667"), -- inferred equivalent call
	}) do
		table.insert(FINISH_SETS.rex.Finishes, v4)
	end
end
FINISH_SETS.glender_supabass = set( -- inferred equivalent call
	"Glender Supabass",
	"Glender_Bass",
	"glender_supabass",
	"bass_glender_supabass",
	"bass_glender_supabass_",
	82,
	1000,
	"bass"
)
FINISH_SETS.glender_supabass.Finishes = {
	{
		Key = "fiesta_red",
		Name = "Fiesta Red",
		NameTH = "แดงเฟียสต้า",
		Body = c(186, 38, 40), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	}, {
		Key = "lake_placid_blue",
		Name = "Lake Placid Blue",
		NameTH = "น้ำเงินเลคพลาซิด",
		Body = c(40, 80, 150), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	}, {
		Key = "jet_black",
		Name = "Jet Black",
		NameTH = "ดำสนิท",
		Body = c(22, 22, 24), -- inferred equivalent call
		Parts = { Body_Pickguard = c(246, 246, 244) }, -- inferred equivalent call
	},
}

local v4 = {
	galaxy = "137076634383885",
	acid_swirl = "123275151129106",
	spalted = "136491657064079",
	zebrawood = "84599757920369",
	sparkle_silver = "90901402152068",
	sparkle_pink = "130656143871367",
	sparkle_blue = "130752683823735",
	camo_urban = "95333280230938",
	abalone = "95536049667914",
	lava = "119347803992960",
	flame_ocean = "72451093527373",
	flame_toxic = "122987576600237",
	quilt_crimson = "131549213218915",
	burl_violet = "130517289388573",
}

local function tex(key2, name, nameTH, body, parts, key, textureParts) -- 20 equivalent calls inferred from this helper
	return {
		Key = key2,
		Name = name,
		NameTH = nameTH,
		Body = body,
		Parts = parts,
		Texture = "rbxassetid://" .. v4[key],
		TextureParts = textureParts,
	}
end

do
	local exp_arrow = set("EXP Arrow", "EXP_Arrow", "exp_arrow", "guitar_exp_arrow", "guitar_exp_arrow_", 140, 1500) -- inferred equivalent call

	FINISH_SETS.exp_arrow = exp_arrow
end

do
	local function arrow(from) -- 10 equivalent calls inferred from this helper
		return same(from, "Neck", "Headstock", "Neck_Heel", "Neck_Volute")
	end
	local exp_arrow = FINISH_SETS.exp_arrow
	exp_arrow.Finishes = {
		{
			Key = "blood_red",
			Name = "Blood Red",
			NameTH = "แดงเลือด",
			Body = c(150, 18, 26), -- inferred equivalent call
			Parts = arrow(c(150, 18, 26)), -- inferred equivalent call
		}, {
			Key = "arctic_white",
			Name = "Arctic White",
			NameTH = "ขาวอาร์กติก",
			Body = c(226, 228, 230), -- inferred equivalent call
			Parts = arrow(c(226, 228, 230)), -- inferred equivalent call
		}, {
			Key = "cobalt_blue",
			Name = "Cobalt Blue",
			NameTH = "น้ำเงินโคบอลต์",
			Body = c(28, 70, 170), -- inferred equivalent call
			Parts = arrow(c(28, 70, 170)), -- inferred equivalent call
		}, {
			Key = "toxic_green",
			Name = "Toxic Green",
			NameTH = "เขียวพิษ",
			Body = c(110, 200, 40), -- inferred equivalent call
			Parts = arrow(c(110, 200, 40)), -- inferred equivalent call
		}, {
			Key = "gold",
			Name = "Gold",
			NameTH = "ทอง",
			Body = c(206, 164, 62), -- inferred equivalent call
			Parts = arrow(c(206, 164, 62)), -- inferred equivalent call
		}, tex("galaxy", "Galaxy", "กาแล็กซี", c(40, 30, 90), arrow(c(24, 20, 48)), "galaxy", { "Body", "Headstock" }), -- inferred equivalent call
		tex("lava", "Lava", "ลาวา", c(200, 60, 14), arrow(c(30, 18, 14)), "lava", { "Body", "Headstock" }), -- inferred equivalent call
		tex("urban_camo", "Urban Camo", "ลายพรางเมือง", c(120, 122, 126), arrow(c(40, 42, 46)), "camo_urban", { -- inferred equivalent call
			"Body",
			"Headstock",
		}),
		tex("toxic_flame", "Toxic Flame", "เปลวพิษ", c(90, 200, 40), arrow(c(20, 30, 18)), "flame_toxic", { -- inferred equivalent call
			"Body",
			"Headstock",
		}),
		tex( -- inferred equivalent call
			"silver_sparkle",
			"Silver Sparkle",
			"เงินกากเพชร",
			c(190, 192, 198), -- inferred equivalent call
			arrow(c(60, 62, 66)), -- inferred equivalent call
			"sparkle_silver",
			{ "Body", "Headstock" }
		),
	}
end
FINISH_SETS.kagune_jcustom = set( -- inferred equivalent call
	"Kagune J-Custom",
	"Kagune_JCustom",
	"kagune_jcustom",
	"guitar_kagune_jcustom",
	"guitar_kagune_jcustom_",
	150,
	2500
)
do
	local kagune_jcustom = FINISH_SETS.kagune_jcustom
	kagune_jcustom.Finishes = {
		{
			Key = "cherry_burst",
			Name = "Cherry Burst",
			NameTH = "เชอร์รีเบิร์สต์",
			Body = c(80, 20, 16), -- inferred equivalent call
			Parts = { Body_Top = c(170, 24, 34) }, -- inferred equivalent call
		}, {
			Key = "sapphire_blue",
			Name = "Sapphire Blue",
			NameTH = "น้ำเงินไพลิน",
			Body = c(30, 40, 70), -- inferred equivalent call
			Parts = { Body_Top = c(30, 80, 170) }, -- inferred equivalent call
		}, {
			Key = "emerald_green",
			Name = "Emerald Green",
			NameTH = "เขียวมรกต",
			Body = c(30, 60, 40), -- inferred equivalent call
			Parts = { Body_Top = c(20, 130, 80) }, -- inferred equivalent call
		}, {
			Key = "jet_black",
			Name = "Jet Black",
			NameTH = "ดำสนิท",
			Body = c(24, 24, 26), -- inferred equivalent call
			Parts = { Body_Top = c(24, 24, 26) }, -- inferred equivalent call
		}, {
			Key = "pearl_white",
			Name = "Pearl White",
			NameTH = "ขาวมุก",
			Body = c(200, 190, 170), -- inferred equivalent call
			Parts = { Body_Top = c(236, 232, 222) }, -- inferred equivalent call
		}, tex("crimson_quilt", "Crimson Quilt", "ควิลท์แดงเข้ม", c(90, 22, 22), nil, "quilt_crimson", { "Body_Top" }), -- inferred equivalent call
		tex("violet_burl", "Violet Burl", "เบิร์ลม่วง", c(60, 30, 80), nil, "burl_violet", { "Body_Top" }), -- inferred equivalent call
		tex("ocean_flame", "Ocean Flame", "เฟลมมหาสมุทร", c(20, 50, 90), nil, "flame_ocean", { "Body_Top" }), -- inferred equivalent call
		tex("spalted_maple", "Spalted Maple", "เมเปิลลายเส้น", c(120, 92, 60), nil, "spalted", { "Body_Top" }), -- inferred equivalent call
		tex("zebrawood", "Zebrawood", "ไม้ม้าลาย", c(110, 80, 46), nil, "zebrawood", { "Body_Top" }), -- inferred equivalent call
		tex("acid_swirl", "Acid Swirl", "เกลียวสีสด", c(40, 30, 60), nil, "acid_swirl", { "Body_Top" }), -- inferred equivalent call
	}
end
FINISH_SETS.kagune_bass6 = set( -- inferred equivalent call
	"Kagune 6",
	"Kagune_Bass6",
	"kagune_bass6",
	"bass_kagune_6",
	"bass_kagune_6_",
	160,
	2000,
	"bass"
)
FINISH_SETS.kagune_bass6.Finishes = {
	{ Key = "wine_red", Name = "Wine Red", NameTH = "แดงไวน์", Body = c(110, 18, 30) }, { -- inferred equivalent call
		Key = "deep_blue",
		Name = "Deep Blue",
		NameTH = "น้ำเงินเข้ม",
		Body = c(24, 46, 110), -- inferred equivalent call
	}, { Key = "pearl_white", Name = "Pearl White", NameTH = "ขาวมุก", Body = c(230, 228, 222) }, { -- inferred equivalent call
		Key = "mint",
		Name = "Mint",
		NameTH = "เขียวมินต์",
		Body = c(150, 214, 190), -- inferred equivalent call
	}, {
		Key = "sunset_orange",
		Name = "Sunset Orange",
		NameTH = "ส้มพระอาทิตย์ตก",
		Body = c(220, 100, 30), -- inferred equivalent call
	}, tex("blue_sparkle", "Blue Sparkle", "น้ำเงินกากเพชร", c(40, 80, 190), nil, "sparkle_blue"), tex( -- inferred equivalent call
		"pink_sparkle",
		"Pink Sparkle",
		"ชมพูกากเพชร",
		c(220, 90, 160), -- inferred equivalent call
		nil,
		"sparkle_pink"
	), tex("galaxy", "Galaxy", "กาแล็กซี", c(40, 30, 90), nil, "galaxy"), tex( -- inferred equivalent call
		"abalone",
		"Abalone",
		"เปลือกหอยอบาโลน",
		c(70, 150, 150), -- inferred equivalent call
		nil,
		"abalone"
	),
}

FINISH_SETS.hex_bass5 = set("HEX 5", "Hex_Bass5", "hex_bass5", "bass_hex_5", "bass_hex_5_", 170, 2500, "bass") -- inferred equivalent call
FINISH_SETS.hex_bass5.Finishes = {
	{ Key = "arctic_white", Name = "Arctic White", NameTH = "ขาวอาร์กติก", Body = c(228, 228, 230) }, { -- inferred equivalent call
		Key = "toxic_green",
		Name = "Toxic Green",
		NameTH = "เขียวพิษ",
		Body = c(110, 200, 40), -- inferred equivalent call
	}, { Key = "blood_red", Name = "Blood Red", NameTH = "แดงเลือด", Body = c(150, 18, 26) }, { -- inferred equivalent call
		Key = "cobalt_blue",
		Name = "Cobalt Blue",
		NameTH = "น้ำเงินโคบอลต์",
		Body = c(28, 70, 170), -- inferred equivalent call
	}, tex("acid_swirl", "Acid Swirl", "เกลียวสีสด", c(120, 60, 180), nil, "acid_swirl"), tex( -- inferred equivalent call
		"urban_camo",
		"Urban Camo",
		"ลายพรางเมือง",
		c(120, 122, 126), -- inferred equivalent call
		nil,
		"camo_urban"
	), tex("lava", "Lava", "ลาวา", c(200, 60, 14), nil, "lava"), tex( -- inferred equivalent call
		"toxic_flame",
		"Toxic Flame",
		"เปลวพิษ",
		c(90, 200, 40), -- inferred equivalent call
		nil,
		"flame_toxic"
	), tex("silver_sparkle", "Silver Sparkle", "เงินกากเพชร", c(190, 192, 198), nil, "sparkle_silver"), -- inferred equivalent call
}

FINISH_SETS.gd_acoustic = set( -- inferred equivalent call
	"GD Acoustic",
	"GD_Acoustic",
	"gd_acoustic",
	"guitar_gd_acoustic",
	"acoustic_gd_",
	24,
	300,
	"acoustic"
)
FINISH_SETS.gd_acoustic.Finishes = {
	{
		Key = "natural",
		Name = "Natural",
		NameTH = "สีไม้ธรรมชาติ",
		Body = c(150, 92, 52), -- inferred equivalent call
		Parts = { Body_Top = c(236, 206, 150) }, -- inferred equivalent call
	}, {
		Key = "vintage_sunburst",
		Name = "Vintage Sunburst",
		NameTH = "ซันเบิร์สต์วินเทจ",
		Body = c(60, 30, 15), -- inferred equivalent call
		Parts = { Body_Top = c(200, 124, 50) }, -- inferred equivalent call
	}, {
		Key = "tobacco_burst",
		Name = "Tobacco Burst",
		NameTH = "โทแบคโคเบิร์สต์",
		Body = c(46, 24, 12), -- inferred equivalent call
		Parts = { Body_Top = c(140, 74, 28) }, -- inferred equivalent call
	}, {
		Key = "honey_amber",
		Name = "Honey Amber",
		NameTH = "น้ำผึ้งอำพัน",
		Body = c(110, 60, 28), -- inferred equivalent call
		Parts = { Body_Top = c(220, 156, 72) }, -- inferred equivalent call
	}, {
		Key = "mahogany",
		Name = "Mahogany",
		NameTH = "มะฮอกกานี",
		Body = c(92, 48, 28), -- inferred equivalent call
		Parts = { Body_Top = c(128, 70, 40) }, -- inferred equivalent call
	}, {
		Key = "cherry_red",
		Name = "Cherry Red",
		NameTH = "แดงเชอร์รี",
		Body = c(90, 18, 22), -- inferred equivalent call
		Parts = { Body_Top = c(158, 30, 38) }, -- inferred equivalent call
	}, {
		Key = "jet_black",
		Name = "Jet Black",
		NameTH = "ดำสนิท",
		Body = c(24, 24, 26), -- inferred equivalent call
		Parts = { Body_Top = c(26, 26, 28) }, -- inferred equivalent call
	}, {
		Key = "arctic_white",
		Name = "Arctic White",
		NameTH = "ขาวอาร์กติก",
		Body = c(42, 42, 44), -- inferred equivalent call
		Parts = { Body_Top = c(238, 234, 224) }, -- inferred equivalent call
	}, {
		Key = "denim_blue",
		Name = "Denim Blue",
		NameTH = "น้ำเงินเดนิม",
		Body = c(36, 54, 86), -- inferred equivalent call
		Parts = { Body_Top = c(70, 110, 160) }, -- inferred equivalent call
	}, {
		Key = "forest_green",
		Name = "Forest Green",
		NameTH = "เขียวป่า",
		Body = c(26, 54, 40), -- inferred equivalent call
		Parts = { Body_Top = c(58, 118, 86) }, -- inferred equivalent call
	},
}

do
	local v5 = {}
	local v6 = { "BassStrings", "CenterOnStrings", "RealStringOrder", "SizeScale", "TweakZDeg" }

	for _, v7 in ipairs(v) do
		v5[v7.SkinId] = v7
	end
	for _, finishSet in pairs(VBSkinCatalog.FINISH_SETS) do
		local v7 = v5[finishSet.Base]
		if not v7 then
			warn("[VB SkinCatalog] finish set base not found: " .. tostring(finishSet.Base))
		end
		for i, finish in ipairs(finishSet.Finishes) do
			local paint2 = {
				Body = { Color = finish.Body },
			}
			for k, color3 in pairs(finish.Parts or {}) do
				paint2[k] = { Color = color3 }
			end

			if finish.Texture then
				for _, v8 in ipairs(finish.TextureParts or { "Body" }) do
					paint2[v8] = paint2[v8] or {}
					paint2[v8].Texture = finish.Texture
				end
			end
			local v8 = {
				SkinId = finishSet.IdPrefix .. finish.Key, DisplayName = finish.Name,
				Description = string.format(finishSet.DescriptionEN, finish.Name),
				DescriptionTH = string.format(finishSet.DescriptionTH, finish.NameTH),
				InstrumentType = finishSet.InstrumentType, Model = finishSet.Model,
				Paint = paint2, FamilyColor = finish.Body, LookBase = finishSet.Base,
				ModelGroup = finishSet.ModelGroup, FinishName = finish.Name, FinishOrder = i + 1,
				Price = finishSet.Price, CurrencyType = "GreedCoins", Rarity = finishSet.Rarity,
				Exclusive = finishSet.Exclusive, HideUnlessOwned = finishSet.HideUnlessOwned, Giftable = true,
				SortOrder = finishSet.FirstSortOrder + i - 1,
			}
			if v7 then
				for _, v9 in ipairs(v6) do
					if v8[v9] == nil then v8[v9] = v7[v9] end
				end
			end
			v[#v + 1] = v8
		end
	end
end

VBSkinCatalog.RARITIES[#VBSkinCatalog.RARITIES + 1] = "Legendary"
VBSkinCatalog.RARITY_COLOR.Legendary = Color3.fromRGB(255, 170, 40)

local function c2(red, green, blue): Color3 -- 66 equivalent calls inferred from this helper
	return Color3.fromRGB(red, green, blue)
end
local Material = Enum.Material
local function p(color3, material) -- 59 equivalent calls inferred from this helper
	return { Color = color3, Material = material }
end
local color3 = c2(214, 176, 120) -- inferred equivalent call

local count = 0
local function stick(
	p2,
	displayName,
	description,
	model,
	modelGroup,
	finishName,
	finishOrder,
	price,
	rarity,
	paint2,
	stickFx
)
	count += 1
	local shaft = paint2.Shaft or paint2.Blade or paint2.Hilt
	v[#v + 1] = {
		SkinId = "sticks_" .. p2, DisplayName = displayName, Description = description, InstrumentType = "sticks",
		Model = model, Paint = paint2, FamilyColor = shaft and shaft.Color,
		ModelGroup = modelGroup, FinishName = finishName, FinishOrder = finishOrder,
		Price = price, CurrencyType = "GreedCoins", Rarity = rarity,
		IsDefault = price == 0 or nil, Giftable = true, SortOrder = count, StickFx = stickFx,
	}
end

local function classic(p2, p3, value, p4, color4, material, value2)
	stick(
		p2,
		p3,
		"Classic " .. value:lower() .. " sticks with an acorn tip. Light, balanced and made for every style.",
		"Stick_Classic",
		"sticks_classic",
		value,
		p4,
		value2 or 150,
		"Common",
		{ Shaft = p(color4, material), Tip = p(color4, material) } -- inferred equivalent call
	)
end
classic("hickory", "Hickory Classic", "Hickory", 1, color3, Material.Wood, 0)
classic("midnight", "Midnight Classic", "Midnight Black", 2, c2(26, 26, 28), Material.SmoothPlastic) -- inferred equivalent call
classic("snow", "Snow Classic", "Snow White", 3, c2(240, 240, 236), Material.SmoothPlastic) -- inferred equivalent call
classic("cherry", "Cherry Classic", "Cherry Red", 4, c2(176, 24, 36), Material.SmoothPlastic) -- inferred equivalent call
classic("ocean", "Ocean Classic", "Ocean Blue", 5, c2(24, 96, 190), Material.SmoothPlastic) -- inferred equivalent call
classic("bubblegum", "Bubblegum Classic", "Bubblegum Pink", 6, c2(246, 140, 190), Material.SmoothPlastic) -- inferred equivalent call
classic("lime", "Lime Classic", "Lime", 7, c2(140, 210, 60), Material.SmoothPlastic) -- inferred equivalent call
classic("sunset", "Sunset Classic", "Sunset Orange", 8, c2(245, 120, 30), Material.SmoothPlastic) -- inferred equivalent call

do
	local function grip(p2, p3, p4, p5, shaft, color4, color5)
		stick(
			p2,
			p3,
			"Sticks with a taped grip that never slips, and a bright nylon tip. " .. p4 .. ".",
			"Stick_Grip",
			"sticks_grip",
			p4,
			p5,
			400,
			"Uncommon",
			{ Shaft = shaft, Grip = p(color4, Material.Fabric), Tip = p(color5, Material.SmoothPlastic) } -- inferred equivalent call
		)
	end
	grip("tape_black", "Black Tape Grip", "Black Tape", 1, p(color3, Material.Wood), c2(28, 28, 30), c2(244, 241, 234)) -- inferred equivalent call
	grip(
		"tape_red",
		"Red Tape Grip",
		"Red Tape on Black",
		2,
		p(c2(30, 30, 32), Material.SmoothPlastic), -- inferred equivalent call
		c2(190, 30, 40), -- inferred equivalent call
		c2(190, 30, 40)
	)
	grip(
		"tape_blue",
		"Blue Tape Grip",
		"Blue Tape on White",
		3,
		p(c2(238, 238, 234), Material.SmoothPlastic), -- inferred equivalent call
		c2(30, 100, 210), -- inferred equivalent call
		c2(30, 100, 210)
	)
end
do
	local function metal(p2, p3, p4, p5, color4, color5, color6)
		stick(
			p2,
			p3,
			"Aluminium rock sticks with a grooved rubber sleeve and a metal cap. Built to hit hard. " .. p4 .. ".",
			"Stick_Metal",
			"sticks_metal",
			p4,
			p5,
			600,
			"Uncommon",
			{
				Shaft = p(color4, Material.Metal), -- inferred equivalent call
				Grip = p(color5, Material.Rubber), -- inferred equivalent call
				Cap = p(color6, Material.Metal), -- inferred equivalent call
				Tip = p(c2(240, 238, 232), Material.SmoothPlastic), -- inferred equivalent call
			}
		)
	end
	metal("silver", "Silver Rock", "Silver", 1, c2(190, 195, 202), c2(36, 36, 40), c2(130, 135, 142)) -- inferred equivalent call
	metal("gunmetal", "Gunmetal Rock", "Gunmetal", 2, c2(70, 74, 80), c2(20, 20, 22), c2(40, 42, 46)) -- inferred equivalent call
	metal("copper", "Copper Rock", "Copper", 3, c2(196, 112, 64), c2(40, 26, 20), c2(150, 80, 44)) -- inferred equivalent call
end
do
	local function crystal(p2, p3, p4, p5, color4, color5)
		stick(
			p2,
			p3,
			"Six-sided crystal sticks with cut-gem ends that catch the stage lights. " .. p4 .. ".",
			"Stick_Crystal",
			"sticks_crystal",
			p4,
			p5,
			1200,
			"Rare",
			{
				Shaft = p(color4, Material.Glass), -- inferred equivalent call
				Tip = p(color5, Material.Glass), -- inferred equivalent call
				Cap = p(color5, Material.Glass), -- inferred equivalent call
			}
		)
	end
	crystal("amethyst", "Amethyst Crystal", "Amethyst", 1, c2(150, 100, 220), c2(200, 150, 255)) -- inferred equivalent call
	crystal("emerald", "Emerald Crystal", "Emerald", 2, c2(40, 170, 110), c2(120, 240, 170)) -- inferred equivalent call
	crystal("ruby", "Ruby Crystal", "Ruby", 3, c2(180, 30, 50), c2(255, 90, 110)) -- inferred equivalent call
end
do
	local function spike(p2, p3, p4, p5, shaft, color4)
		stick(
			p2,
			p3,
			"Heavy sticks with a spiked collar, a spiked pommel and a steel point. " .. p4 .. ".",
			"Stick_Spike",
			"sticks_spike",
			p4,
			p5,
			1000,
			"Rare",
			{ Shaft = shaft, Spikes = p(color4, Material.Metal), Tip = p(color4, Material.Metal) } -- inferred equivalent call
		)
	end
	spike("steel", "Steel Spike", "Black and Steel", 1, p(c2(24, 24, 26), Material.SmoothPlastic), c2(160, 165, 172)) -- inferred equivalent call
	spike("bone", "Bone Spike", "Bone", 2, p(c2(232, 224, 200), Material.Marble), c2(60, 58, 56)) -- inferred equivalent call
end
do
	local function katana(p2, p3, p4, p5, color4, color5, color6)
		stick(
			p2,
			p3,
			"Sticks with a silk-wrapped handle and a round guard, like a sword for the kit. " .. p4 .. ".",
			"Stick_Katana",
			"sticks_katana",
			p4,
			p5,
			1500,
			"Rare",
			{
				Shaft = p(color4, Material.SmoothPlastic), -- inferred equivalent call
				Wrap = p(color5, Material.Fabric), -- inferred equivalent call
				Guard = p(color6, Material.Metal), -- inferred equivalent call
				Cap = p(color6, Material.Metal), -- inferred equivalent call
				Tip = p(c2(170, 175, 182), Material.Metal), -- inferred equivalent call
			}
		)
	end
	katana("lacquer", "Black Lacquer Katana", "Black Lacquer", 1, c2(20, 20, 22), c2(34, 34, 40), c2(210, 170, 70)) -- inferred equivalent call
	katana("crimson", "Crimson Katana", "Crimson", 2, c2(120, 16, 24), c2(20, 20, 22), c2(170, 175, 182)) -- inferred equivalent call
end

local function legend(p2, displayName, description, model, price, paint2, stickFx) -- 10 equivalent calls inferred from this helper
	stick(p2, displayName, description, model, "sticks_" .. p2, "Legendary", 1, price, "Legendary", paint2, stickFx)
end

legend( -- inferred equivalent call
	"inferno",
	"Inferno",
	"Molten sticks that burst into flame on every hit, with embers flying off the drums.",
	"Stick_Spike",
	5000,
	{
		Shaft = p(c2(60, 20, 10), Material.CrackedLava), -- inferred equivalent call
		Spikes = p(c2(40, 38, 40), Material.Metal), -- inferred equivalent call
		Tip = p(c2(255, 120, 20), Material.Neon), -- inferred equivalent call
	},
	"fire"
)

legend( -- inferred equivalent call
	"thunder",
	"Thunder God",
	"Charged metal sticks: every hit cracks with lightning.",
	"Stick_Metal",
	4500,
	{
		Shaft = p(c2(40, 90, 200), Material.Metal), -- inferred equivalent call
		Grip = p(c2(16, 18, 26), Material.Rubber), -- inferred equivalent call
		Cap = p(c2(120, 220, 255), Material.Neon), -- inferred equivalent call
		Tip = p(c2(200, 240, 255), Material.Neon), -- inferred equivalent call
	},
	"lightning"
)

legend( -- inferred equivalent call
	"frostbite",
	"Frostbite",
	"Ice crystal sticks that shatter into frost and snow on every hit.",
	"Stick_Crystal",
	4000,
	{
		Shaft = p(c2(170, 220, 255), Material.Ice), -- inferred equivalent call
		Tip = p(c2(230, 248, 255), Material.Glass), -- inferred equivalent call
		Cap = p(c2(230, 248, 255), Material.Glass), -- inferred equivalent call
	},
	"frost"
)

legend( -- inferred equivalent call
	"neon_saber",
	"Neon Saber",
	"Energy-blade sticks: every hit sends out a ring of cyan light.",
	"Stick_Saber",
	4500,
	{
		Hilt = p(c2(170, 175, 182), Material.Metal), -- inferred equivalent call
		Emitter = p(c2(24, 24, 28), Material.Metal), -- inferred equivalent call
		Blade = p(c2(60, 240, 255), Material.Neon), -- inferred equivalent call
	},
	"saber"
)

legend( -- inferred equivalent call
	"prism",
	"Prism Saber",
	"A white-hot blade that splits every hit into a rainbow.",
	"Stick_Saber",
	5000,
	{
		Hilt = p(c2(235, 235, 240), Material.Metal), -- inferred equivalent call
		Emitter = p(c2(210, 170, 70), Material.Metal), -- inferred equivalent call
		Blade = p(c2(255, 255, 255), Material.Neon), -- inferred equivalent call
	},
	"prism"
)

legend( -- inferred equivalent call
	"galaxy",
	"Galaxy",
	"Crystal sticks full of night sky. Every hit scatters stars.",
	"Stick_Crystal",
	4000,
	{
		Shaft = p(c2(50, 24, 110), Material.Glass), -- inferred equivalent call
		Tip = p(c2(255, 120, 230), Material.Neon), -- inferred equivalent call
		Cap = p(c2(110, 160, 255), Material.Neon), -- inferred equivalent call
	},
	"galaxy"
)

legend( -- inferred equivalent call
	"royal_gold",
	"Royal Gold",
	"Ebony sticks with gold bands and a ruby. Every hit rains gold sparkles.",
	"Stick_Royal",
	3500,
	{
		Shaft = p(c2(40, 24, 14), Material.Wood), -- inferred equivalent call
		Rings = p(c2(232, 180, 58), Material.Foil), -- inferred equivalent call
		Tip = p(c2(232, 180, 58), Material.Foil), -- inferred equivalent call
		Jewel = p(c2(220, 20, 40), Material.Neon), -- inferred equivalent call
	},
	"gold"
)

legend( -- inferred equivalent call
	"demon",
	"Demon Blade",
	"Cursed blades wrapped in red silk. Every hit leaves black smoke and red embers.",
	"Stick_Katana",
	5000,
	{
		Shaft = p(c2(14, 12, 14), Material.SmoothPlastic), -- inferred equivalent call
		Wrap = p(c2(150, 10, 20), Material.Fabric), -- inferred equivalent call
		Guard = p(c2(30, 28, 30), Material.Metal), -- inferred equivalent call
		Cap = p(c2(30, 28, 30), Material.Metal), -- inferred equivalent call
		Tip = p(c2(255, 30, 40), Material.Neon), -- inferred equivalent call
	},
	"shadow"
)

legend("sakura", "Sakura", "Blossom-pink blades: every hit lets loose a flurry of petals.", "Stick_Katana", 3500, { -- inferred equivalent call
	Shaft = p(c2(250, 222, 232), Material.SmoothPlastic), -- inferred equivalent call
	Wrap = p(c2(240, 120, 170), Material.Fabric), -- inferred equivalent call
	Guard = p(c2(220, 180, 80), Material.Metal), -- inferred equivalent call
	Cap = p(c2(220, 180, 80), Material.Metal), -- inferred equivalent call
	Tip = p(c2(255, 170, 210), Material.Neon), -- inferred equivalent call
}, "sakura")

legend( -- inferred equivalent call
	"toxic",
	"Toxic",
	"Radioactive sticks with a glowing grip. Every hit bubbles green.",
	"Stick_Grip",
	3000,
	{
		Shaft = p(c2(30, 34, 30), Material.SmoothPlastic), -- inferred equivalent call
		Grip = p(c2(120, 255, 60), Material.Neon), -- inferred equivalent call
		Tip = p(c2(160, 255, 90), Material.Neon), -- inferred equivalent call
	},
	"toxic"
)

do
	local function surfaceVariantKey(instance, p2)
		local VB_SurfaceKey = instance:GetAttribute("VB_SurfaceKey")
		return VB_SurfaceKey and table.concat({ VB_SurfaceKey, p2.Texture or "", tostring(p2.Color or "") }, "|")
	end
	local surfaceAppearancesByVB_VariantKey
	local function preparedSurface(surfaceAppearance, body)
		if not surfaceAppearancesByVB_VariantKey then
			local VB_PaintSurfaceVariants = game:GetService("ReplicatedStorage")
				:FindFirstChild("VB_PaintSurfaceVariants")
			if not VB_PaintSurfaceVariants then return nil end
			surfaceAppearancesByVB_VariantKey = {}
			for _, surfaceAppearance2 in VB_PaintSurfaceVariants:GetChildren() do
				local VB_VariantKey = surfaceAppearance2:GetAttribute("VB_VariantKey")
				if surfaceAppearance2:IsA("SurfaceAppearance") and VB_VariantKey then
					surfaceAppearancesByVB_VariantKey[VB_VariantKey] = surfaceAppearance2
				end
			end
		end
		return surfaceAppearancesByVB_VariantKey[surfaceVariantKey(surfaceAppearance, body)]
	end

	function VBSkinCatalog:paintPart(part)
		if not (part and self:IsA("BasePart")) then return end
		local VB_PaintKey = self:GetAttribute("VB_PaintKey") or self.Name
		local body = part[VB_PaintKey] or VB_PaintKey:match("^Body_Fidelity_") and part.Body
		if not body then return end
		if body.Hide then
			self.Transparency = 1
			self.CastShadow = false
			return
		end
		if body.Color then self.Color = body.Color end
		if body.Material then self.Material = body.Material end
		if not (self:IsA("MeshPart") and (body.Texture or body.Color)) then return end

		local surfaceAppearance = self:FindFirstChildOfClass("SurfaceAppearance")
		local v5 = surfaceAppearance and preparedSurface(surfaceAppearance, body)
		if v5 then
			local clone = v5:Clone()
			clone:SetAttribute("VB_VariantKey", nil)
			surfaceAppearance:Destroy()
			clone.Parent = self

			self.TextureID = clone.ColorMapContent.Uri or ""
		elseif body.Texture then
			if surfaceAppearance then surfaceAppearance:Destroy() end
			self.TextureID = body.Texture
		elseif not (surfaceAppearance and surfaceAppearance:GetAttribute("VB_TransparentMask")) then
			if surfaceAppearance then surfaceAppearance:Destroy() end
			self.TextureID = ""
		end
		if body.Texture then self.Color = Color3.new(1, 1, 1) end
	end
end

VBSkinCatalog.BRANDS = {
	glender = {
		Name = "Glender",
		Accent = Color3.fromRGB(255, 165, 60),
		Tagline = "Classic shapes, bright colours.",
		Hero = "guitar_classic_sunburst",
		SortOrder = 1,
	},
	greedson = {
		Name = "Greedson",
		Accent = Color3.fromRGB(225, 185, 70),
		Tagline = "Single-cutaway tone for big stages.",
		Hero = "guitar_greedson_custom",
		SortOrder = 2,
	},
	hellwire = {
		Name = "Hellwire",
		Accent = Color3.fromRGB(235, 70, 70),
		Tagline = "Sharp, fast and heavy.",
		Hero = "guitar_greed_from_hell",
		SortOrder = 3,
	},
	gd_songbird = {
		Name = "GD Songbird",
		Accent = Color3.fromRGB(90, 205, 160),
		Tagline = "Greed's Song Bird: folk and acoustic voices.",
		Hero = "guitar_phin",
		SortOrder = 4,
	},
	kagune = {
		Name = "Kagune",
		Accent = Color3.fromRGB(230, 160, 60),
		Tagline = "Hand-finished tops and fast necks.",
		Hero = "guitar_kagune_jcustom",
		SortOrder = 4.5,
	},
	custom_limited = {
		Name = "Custom & Limited",
		Accent = Color3.fromRGB(235, 70, 130),
		Tagline = "One-of-one and limited builds.",
		Hero = "guitar_maytallica",
		SortOrder = 5,
		Special = true,
	},

	greedrum = {
		Name = "GREEDRUM",
		Accent = Color3.fromRGB(214, 176, 120),
		Tagline = "Sticks for every drummer.",
		Hero = "sticks_hickory",
		SortOrder = 6,
	},
	greedrum_legends = {
		Name = "GREEDRUM Legends",
		Accent = Color3.fromRGB(255, 170, 40),
		Tagline = "Legendary sticks with hit effects.",
		Hero = "sticks_inferno",
		SortOrder = 7,
	},
}
VBSkinCatalog.MODELS = {
	guitar_starter = { Name = "Starter Guitar", Brand = "glender" },
	hell_kitty = { Name = "Hell Kitty", Brand = "glender" },
	glender_supabass = { Name = "Glender Supabass", Brand = "glender" },
	standard_bass = { Name = "Standard Bass", Brand = "glender" },
	greedson_junior = { Name = "Greedson Junior", Brand = "greedson" },
	greedson_custom = { Name = "Greedson Custom", Brand = "greedson" },
	greed_from_hell = { Name = "Greed from Hell", Brand = "hellwire" },
	phin = { Name = "Phin", Brand = "gd_songbird" },
	saxophone = { Name = "Saxophone", Brand = "gd_songbird" },
	gd_acoustic = { Name = "GD Acoustic", Brand = "gd_songbird" },
	kagune_electric_acoustic = { Name = "Kagune Electric Acoustic", Brand = "kagune" },
	greed_acoustic = { Name = "Greed Acoustic", Brand = "gd_songbird" },
	maytallica = { Name = "Maytallica", Brand = "custom_limited" },
	sk_guitar = { Name = "SK Guitar", Brand = "custom_limited" },

	mahtang = { Name = "Mahtang", Brand = "glender" },
	exp = { Name = "EXP", Brand = "hellwire" },
	greedson_flying_v = { Name = "Greedson Flying V", Brand = "greedson" },

	glender_ranchero = { Name = "Glender Ranchero", Brand = "glender" },
	greedson_devil = { Name = "Greedson Devil", Brand = "greedson" },
	glender_coastline = { Name = "Glender Coastline", Brand = "glender" },
	glender_tsunami = { Name = "Glender Tsunami", Brand = "glender" },
	rex = { Name = "REX", Brand = "hellwire" },

	exp_arrow = { Name = "EXP Arrow", Brand = "hellwire" },
	hex_bass5 = { Name = "HEX 5", Brand = "hellwire" },
	kagune_jcustom = { Name = "Kagune J-Custom", Brand = "kagune" },
	kagune_bass6 = { Name = "Kagune 6", Brand = "kagune" },
	westwood_dn = { Name = "Westwood Double Neck", Brand = "custom_limited" },
	westwood_dn_bass = { Name = "Westwood Double Neck", Brand = "custom_limited" },
	westwood_dn_bg = { Name = "Westwood Double Neck Black & Gold", Brand = "custom_limited" },
	westwood_dn_bg_bass = { Name = "Westwood Double Neck Black & Gold", Brand = "custom_limited" },

	sticks_classic = { Name = "Classic Sticks", Brand = "greedrum" },
	sticks_grip = { Name = "Tape Grip Sticks", Brand = "greedrum" },
	sticks_metal = { Name = "Rock Sticks", Brand = "greedrum" },
	sticks_crystal = { Name = "Crystal Sticks", Brand = "greedrum" },
	sticks_spike = { Name = "Spike Sticks", Brand = "greedrum" },
	sticks_katana = { Name = "Katana Sticks", Brand = "greedrum" },
	sticks_inferno = { Name = "Inferno", Brand = "greedrum_legends" },
	sticks_thunder = { Name = "Thunder God", Brand = "greedrum_legends" },
	sticks_frostbite = { Name = "Frostbite", Brand = "greedrum_legends" },
	sticks_neon_saber = { Name = "Neon Saber", Brand = "greedrum_legends" },
	sticks_prism = { Name = "Prism Saber", Brand = "greedrum_legends" },
	sticks_galaxy = { Name = "Galaxy", Brand = "greedrum_legends" },
	sticks_royal_gold = { Name = "Royal Gold", Brand = "greedrum_legends" },
	sticks_demon = { Name = "Demon Blade", Brand = "greedrum_legends" },
	sticks_sakura = { Name = "Sakura", Brand = "greedrum_legends" },
	sticks_toxic = { Name = "Toxic", Brand = "greedrum_legends" },
}

VBSkinCatalog.MODELS.gd_timberline = { Name = "GD Timberline 634", Brand = "gd_songbird" }
table.insert(v, {
	SkinId = "acoustic_gd_timberline",
	DisplayName = "GD Timberline 634",
	Description = "Original instrument, available for shop preview.",
	InstrumentType = "acoustic",
	Model = "GD_Timberline_634",
	ModelGroup = "gd_timberline",
	FinishName = "Honey Spruce",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 201,
})
VBSkinCatalog.MODELS.kagune_hardtail7 = { Name = "KAGUNE Hardtail 7", Brand = "kagune" }
table.insert(v, {
	SkinId = "guitar_kagune_hardtail7",
	StringCount = 7,
	DisplayName = "KAGUNE Hardtail 7",
	Description = "Original instrument, available for shop preview.",
	InstrumentType = "guitar",
	Model = "Kagune_Hardtail7",
	ModelGroup = "kagune_hardtail7",
	FinishName = "Graphite Ash",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 202,
})
VBSkinCatalog.MODELS.kagune_switchback6 = { Name = "KAGUNE Switchback 6", Brand = "kagune" }
table.insert(v, {
	SkinId = "guitar_kagune_switchback6",
	DisplayName = "KAGUNE Switchback 6",
	Description = "Original instrument, available for shop preview.",
	InstrumentType = "guitar",
	Model = "Kagune_Switchback6",
	ModelGroup = "kagune_switchback6",
	FinishName = "Bone White",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 203,
})
VBSkinCatalog.MODELS.kagune_undertow6 = { Name = "KAGUNE Undertow 6", Brand = "kagune" }
table.insert(v, {
	SkinId = "guitar_kagune_undertow6",
	DisplayName = "KAGUNE Undertow 6",
	Description = "Original instrument, available for shop preview.",
	InstrumentType = "guitar",
	Model = "Kagune_Undertow6",
	ModelGroup = "kagune_undertow6",
	FinishName = "Meranti Oil",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 204,
})
VBSkinCatalog.MODELS.kagune_meridian5 = { Name = "KAGUNE Meridian 5", Brand = "kagune" }
table.insert(v, {
	SkinId = "bass_kagune_meridian5",
	StringCount = 5,
	DisplayName = "KAGUNE Meridian 5",
	Description = "Original instrument, available for shop preview.",
	InstrumentType = "bass",
	Model = "Kagune_Meridian5",
	ModelGroup = "kagune_meridian5",
	FinishName = "Original Lacquer",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 205,
})
VBSkinCatalog.MODELS.kagune_nightglass4 = { Name = "KAGUNE Nightglass 4", Brand = "kagune" }
table.insert(v, {
	SkinId = "bass_kagune_nightglass4",
	DisplayName = "KAGUNE Nightglass 4",
	Description = "Original instrument, available for shop preview.",
	InstrumentType = "bass",
	Model = "Kagune_Nightglass4",
	ModelGroup = "kagune_nightglass4",
	FinishName = "Original Lacquer",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 206,
})

VBSkinCatalog.BRANDS.gd_atelier = {
	Name = "GD Atelier Events",
	Accent = Color3.fromRGB(224, 182, 98),
	Tagline = "Seasonal guitar previews.",
	Hero = "guitar_gd_candlelight_noel",
	SortOrder = 8,
}
VBSkinCatalog.MODELS.gd_candlelight_noel = { Name = "Candlelight Noel Atelier", Brand = "gd_atelier" }
table.insert(v, {
	SkinId = "guitar_gd_candlelight_noel",
	DisplayName = "Candlelight Noel Atelier",
	Description = "Seasonal event guitar preview with original Atelier texture artwork.",
	InstrumentType = "guitar",
	Model = "Candlelight_Noel_Atelier",
	ModelGroup = "gd_candlelight_noel",
	FinishName = "Candlelight Noel",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Limited",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 210,
})
VBSkinCatalog.MODELS.gd_midnight_overture = { Name = "Midnight Overture Atelier", Brand = "gd_atelier" }
table.insert(v, {
	SkinId = "guitar_gd_midnight_overture",
	DisplayName = "Midnight Overture Atelier",
	Description = "Seasonal event guitar preview with original Atelier texture artwork.",
	InstrumentType = "guitar",
	Model = "Midnight_Overture_Atelier",
	ModelGroup = "gd_midnight_overture",
	FinishName = "Midnight Overture",
	FinishOrder = 1,
	Price = 1500,
	CurrencyType = "GreedCoins",
	Rarity = "Limited",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 211,
})

VBSkinCatalog.MODELS.silverhand = { Name = "Silverhand", Brand = "custom_limited" }
table.insert(v, {
	SkinId = "guitar_silverhand",
	DisplayName = "Silverhand",
	StringCount = 6,
	Description = "A battered black six-string with a scarred metal pickguard and a steel spine down its neck. Built for a rocker who never backed down.",
	InstrumentType = "guitar",
	Model = "Silverhand",
	ModelGroup = "silverhand",
	FinishName = "Standard",
	FinishOrder = 1,
	FamilyColor = Color3.fromRGB(200, 40, 44),
	Price = 0,
	CurrencyType = "GreedCoins",
	Rarity = "Limited",
	IsLimited = true,
	Exclusive = true,
	AdminOnly = true,
	SortOrder = 212,
})
VBSkinCatalog.MODELS.exp_screaming_skull = { Name = "EXP Screaming Skull", Brand = "hellwire" }
table.insert(v, {
	SkinId = "guitar_exp_screaming_skull", DisplayName = "EXP Screaming Skull", StringCount = 6, Description = "A burning skull screams across the whole body, its jaw cut into the wood. Orange flames run up to the headstock, over a maple neck and black hardware.",
	InstrumentType = "guitar", Model = "EXP_Screaming_Skull", ModelGroup = "exp_screaming_skull", FinishName = "Standard", FinishOrder = 1, FamilyColor = Color3.fromRGB(232, 130, 40),
	Price = 0, CurrencyType = "GreedCoins", Rarity = "Limited", IsLimited = true, Exclusive = true, AdminHas = true, SortOrder = 213,
	LimitedSale = { ProductId = 3750577830, Robux = 300, Cap = 25, Days = 7 },
})
VBSkinCatalog.MODELS.takamoto_surfboard = { Name = "Takamoto Surfboard", Brand = "custom_limited" }
table.insert(v, {
	SkinId = "guitar_takamoto_surfboard", DisplayName = "Takamoto Surfboard", StringCount = 6, Description = "A full-size orange surfboard, fin and all, with a playable six-string neck set into its deck.",
	InstrumentType = "guitar", Model = "Takamoto_Surfboard", ModelGroup = "takamoto_surfboard", FinishName = "Standard", FinishOrder = 1, FamilyColor = Color3.fromRGB(249, 90, 24),
	Price = 0, CurrencyType = "GreedCoins", Rarity = "Limited", IsLimited = true, Exclusive = true, AdminHas = true, SortOrder = 214,
	LimitedSale = { ProductId = 3750577840, Robux = 250, Coins = 15000, Days = 14 },
	SizeScale = 1.846,
	HoldOffset = Vector3.new(1.42, 0, 0.29),
})
VBSkinCatalog.MODELS.banjo = { Name = "Paranoid Banjo", Brand = "gd_songbird" }
table.insert(v, {
	SkinId = "guitar_banjo",
	DisplayName = "Paranoid Banjo",
	StringCount = 5,
	Description = "A five-string resonator banjo in open G, with the short drone string on top. It has its own neck, keys and sound. ALT plays the drone. Sounds: Fluid (R3) SoundFont, Copyright (c) 2000-2002, 2008 Frank Wen; mono version Copyright (c) 2014-16 Michael Cowgill. MIT License.",
	InstrumentType = "guitar",
	Instrument = "banjo",
	Model = "Paranoid_Banjo",
	ModelGroup = "banjo",
	FinishName = "Standard",
	FinishOrder = 1,
	FamilyColor = Color3.fromRGB(190, 96, 44),
	Price = 1800,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Giftable = true,
	AdminHas = true,
	SortOrder = 215,
	SizeScale = 0.957,
	HoldOffset = Vector3.new(0, 0, -0.17),
})

VBSkinCatalog.BRANDS.roman = {
	Name = "Roman",
	Accent = Color3.fromRGB(230, 60, 70),
	Tagline = "Keys you can wear.",
	Hero = "item_keytar",
	SortOrder = 4.7,
}

local cframe = CFrame.fromMatrix(Vector3.new(0, 0, 0), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0))
local cframe2 = CFrame.fromMatrix(
	Vector3.new(0, 0, 0),
	Vector3.new(0, 0, 1),
	Vector3.new(0, 1, 0),
	-Vector3.new(1, 0, 0)
)
local function add(modelGroup, className, brand, model, facing, kindName, voices, stringCount, sortOrder, p2, p3)
	VBSkinCatalog.MODELS[modelGroup] = { Name = className, Brand = brand }
	table.insert(v, {
		SkinId = "item_" .. modelGroup, DisplayName = className, Description = p2
			.. " Buying it adds it to your hotbar.", DescriptionTH = p3 .. " เมื่อซื้อแล้วจะอยู่ในแถบเครื่องมือ", InstrumentType = "sax",
		Model = model, Facing = facing, KindName = kindName, Voices = voices, StringCount = stringCount,
		ModelGroup = modelGroup, FinishName = "Standard", FinishOrder = 1, Price = 2500, CurrencyType = "GreedCoins", Rarity = "Rare", Giftable = false,
		SortOrder = sortOrder,
	})
end
add(
	"violin",
	"Violin",
	"gd_songbird",
	"Violin",
	cframe,
	"Violin",
	"Bowed / Plucked",
	4,
	2,
	"A four-string violin with its own bow. Hold a key to draw the bow, or switch to plucked strings.",
	"ไวโอลินสี่สายพร้อมคันชัก กดค้างเพื่อสีเสียงยาว หรือสลับเป็นเสียงดีดสาย"
)
add(
	"cello",
	"Cello",
	"gd_songbird",
	"Cello",
	cframe,
	"Cello",
	"Bowed / Plucked",
	4,
	3,
	"A deep, warm cello with its own bow. Hold a key to draw the bow, or switch to plucked strings.",
	"เชลโลเสียงทุ้มอบอุ่นพร้อมคันชัก กดค้างเพื่อสีเสียงยาว หรือสลับเป็นเสียงดีดสาย"
)
add(
	"keytar",
	"Roman AX-RAGE Keytar",
	"roman",
	"Keytar",
	CFrame.Angles(0, math.pi, 0),
	"Keytar",
	"Synth",
	nil,
	4,
	"A synth you wear like a guitar: 49 keys, loud synth sounds and its own effects.",
	"ซินธ์สะพายแบบกีตาร์ 49 คีย์ เสียงซินธ์ดุดัน พร้อมเอฟเฟกต์ในตัว"
)
add(
	"flute",
	"Flute",
	"gd_songbird",
	"Flute",
	cframe,
	"Flute",
	"Normal / Soft",
	nil,
	5,
	"A silver concert flute. Bright when you play normal, breathy when you play soft, and every key moves.",
	"ฟลูตสีเงิน เสียงใสในโหมดปกติ นุ่มนวลในโหมดเบา และคีย์ขยับจริงทุกตัว"
)
add(
	"trumpet",
	"Trumpet",
	"gd_songbird",
	"Trumpet",
	cframe2,
	"Trumpet",
	"Normal / Soft",
	nil,
	6,
	"A brass trumpet with three valves that move with every note. Loud and proud, or soft for ballads.",
	"ทรัมเป็ตทองเหลือง วาล์วสามตัวขยับตามโน้ต เป่าดังสะใจ หรือเบานุ่มสำหรับเพลงช้า"
)
add(
	"trombone",
	"Trombone",
	"gd_songbird",
	"Trombone",
	cframe2,
	"Trombone",
	"Normal / Soft",
	nil,
	7,
	"A brass trombone with a real sliding slide. Deep and powerful, or soft and round.",
	"ทรอมโบนทองเหลือง สไลด์เลื่อนได้จริง เสียงทุ้มทรงพลัง หรือนุ่มกลม"
)

table.insert(v, {
	SkinId = "guitar_glender_coastline_violet_nebula",
	DisplayName = "Violet Nebula",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Coastline",
	ModelGroup = "glender_coastline",
	FinishName = "Violet Nebula",
	FinishOrder = 7,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 221,
	Paint = {
		Body = { Texture = "rbxassetid://124225569183606" },
	},
})
table.insert(v, {
	SkinId = "guitar_glender_coastline_lunar_craters",
	DisplayName = "Lunar Craters",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Coastline",
	ModelGroup = "glender_coastline",
	FinishName = "Lunar Craters",
	FinishOrder = 8,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 222,
	Paint = {
		Body = { Texture = "rbxassetid://121403165941055" },
	},
})
table.insert(v, {
	SkinId = "guitar_glender_coastline_neon_circuit",
	DisplayName = "Neon Circuit",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Coastline",
	ModelGroup = "glender_coastline",
	FinishName = "Neon Circuit",
	FinishOrder = 9,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 223,
	Paint = {
		Body = { Texture = "rbxassetid://107296624869888" },
	},
})
table.insert(v, {
	SkinId = "guitar_glender_coastline_oil_slick",
	DisplayName = "Oil Slick",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Coastline",
	ModelGroup = "glender_coastline",
	FinishName = "Oil Slick",
	FinishOrder = 10,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 224,
	Paint = {
		Body = { Texture = "rbxassetid://110089626657554" },
	},
})
table.insert(v, {
	SkinId = "guitar_glender_coastline_sapphire_frost",
	DisplayName = "Sapphire Frost",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Coastline",
	ModelGroup = "glender_coastline",
	FinishName = "Sapphire Frost",
	FinishOrder = 11,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 225,
	Paint = {
		Body = { Texture = "rbxassetid://102474974410983" },
	},
})
table.insert(v, {
	SkinId = "guitar_glender_ranchero_nightwave_check",
	DisplayName = "Nightwave Check",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Ranchero",
	ModelGroup = "glender_ranchero",
	FinishName = "Nightwave Check",
	FinishOrder = 6,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 226,
	Paint = {
		Body = { Texture = "rbxassetid://139051146016852" },
	},
})
table.insert(v, {
	SkinId = "guitar_glender_ranchero_torn_gig_poster",
	DisplayName = "Torn Gig Poster",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Ranchero",
	ModelGroup = "glender_ranchero",
	FinishName = "Torn Gig Poster",
	FinishOrder = 7,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 227,
	Paint = {
		Body = { Texture = "rbxassetid://120720254046409" },
	},
})
table.insert(v, {
	SkinId = "guitar_glender_ranchero_tarnished_brass_etching",
	DisplayName = "Tarnished Brass Etching",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Glender_Ranchero",
	ModelGroup = "glender_ranchero",
	FinishName = "Tarnished Brass Etching",
	FinishOrder = 8,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 228,
	Paint = {
		Body = { Texture = "rbxassetid://118474873965311" },
	},
})
table.insert(v, {
	SkinId = "bass_glender_supabass_inked_bone_flash",
	DisplayName = "Inked Bone Flash",
	Description = "Original body artwork finish preview.",
	InstrumentType = "bass",
	Model = "Glender_Bass",
	ModelGroup = "glender_supabass",
	FinishName = "Inked Bone Flash",
	FinishOrder = 5,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 229,
	Paint = {
		Body = { Texture = "rbxassetid://126294284813242" },
	},
})
table.insert(v, {
	SkinId = "bass_glender_supabass_lava_veins",
	DisplayName = "Lava Veins",
	Description = "Original body artwork finish preview.",
	InstrumentType = "bass",
	Model = "Glender_Bass",
	ModelGroup = "glender_supabass",
	FinishName = "Lava Veins",
	FinishOrder = 6,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 230,
	Paint = {
		Body = { Texture = "rbxassetid://124099989686702" },
	},
})
table.insert(v, {
	SkinId = "bass_glender_supabass_tiger_tape",
	DisplayName = "Tiger Tape",
	Description = "Original body artwork finish preview.",
	InstrumentType = "bass",
	Model = "Glender_Bass",
	ModelGroup = "glender_supabass",
	FinishName = "Tiger Tape",
	FinishOrder = 7,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 231,
	Paint = {
		Body = { Texture = "rbxassetid://114298288683748" },
	},
})
table.insert(v, {
	SkinId = "bass_glender_supabass_abalone_mosaic",
	DisplayName = "Abalone Mosaic",
	Description = "Original body artwork finish preview.",
	InstrumentType = "bass",
	Model = "Glender_Bass",
	ModelGroup = "glender_supabass",
	FinishName = "Abalone Mosaic",
	FinishOrder = 8,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 232,
	Paint = {
		Body = { Texture = "rbxassetid://102944076676663" },
	},
})
table.insert(v, {
	SkinId = "bass_glender_supabass_dark_flamed_maple",
	DisplayName = "Dark Flamed Maple",
	Description = "Original body artwork finish preview.",
	InstrumentType = "bass",
	Model = "Glender_Bass",
	ModelGroup = "glender_supabass",
	FinishName = "Dark Flamed Maple",
	FinishOrder = 9,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 233,
	Paint = {
		Body = { Texture = "rbxassetid://119230488790013" },
	},
})
table.insert(v, {
	SkinId = "guitar_greed_from_hell_violet_nebula",
	DisplayName = "Violet Nebula",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Greed_From_Hell",
	ModelGroup = "greed_from_hell",
	FinishName = "Violet Nebula",
	FinishOrder = 5,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 234,
	Paint = {
		Body_Blue = { Texture = "rbxassetid://124225569183606" },
		Neck_Blue = { Color = Color3.fromRGB(42, 42, 46) },
		Body_Lightning_LightBlue = { Hide = true },
		Body_Lightning_White = { Hide = true },
	},
})
table.insert(v, {
	SkinId = "guitar_greed_from_hell_oil_slick",
	DisplayName = "Oil Slick",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Greed_From_Hell",
	ModelGroup = "greed_from_hell",
	FinishName = "Oil Slick",
	FinishOrder = 6,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 235,
	Paint = {
		Body_Blue = { Texture = "rbxassetid://110089626657554" },
		Neck_Blue = { Color = Color3.fromRGB(42, 42, 46) },
		Body_Lightning_LightBlue = { Hide = true },
		Body_Lightning_White = { Hide = true },
	},
})
table.insert(v, {
	SkinId = "guitar_greed_from_hell_torn_gig_poster",
	DisplayName = "Torn Gig Poster",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Greed_From_Hell",
	ModelGroup = "greed_from_hell",
	FinishName = "Torn Gig Poster",
	FinishOrder = 7,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 236,
	Paint = {
		Body_Blue = { Texture = "rbxassetid://120720254046409" },
		Neck_Blue = { Color = Color3.fromRGB(42, 42, 46) },
		Body_Lightning_LightBlue = { Hide = true },
		Body_Lightning_White = { Hide = true },
	},
})
table.insert(v, {
	SkinId = "guitar_greed_from_hell_koi_ink",
	DisplayName = "Koi Ink",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Greed_From_Hell",
	ModelGroup = "greed_from_hell",
	FinishName = "Koi Ink",
	FinishOrder = 8,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 237,
	Paint = {
		Body_Blue = { Texture = "rbxassetid://130849056681922" },
		Neck_Blue = { Color = Color3.fromRGB(42, 42, 46) },
		Body_Lightning_LightBlue = { Hide = true },
		Body_Lightning_White = { Hide = true },
	},
})
table.insert(v, {
	SkinId = "guitar_greed_from_hell_broken_halo_skull",
	DisplayName = "Broken Halo Skull",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Greed_From_Hell",
	ModelGroup = "greed_from_hell",
	FinishName = "Broken Halo Skull",
	FinishOrder = 9,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 238,
	Paint = {
		Body_Blue = { Texture = "rbxassetid://120201098916473" },
		Neck_Blue = { Color = Color3.fromRGB(42, 42, 46) },
		Body_Lightning_LightBlue = { Hide = true },
		Body_Lightning_White = { Hide = true },
	},
})
table.insert(v, {
	SkinId = "guitar_greed_from_hell_moonlit_river",
	DisplayName = "Moonlit River",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Greed_From_Hell",
	ModelGroup = "greed_from_hell",
	FinishName = "Moonlit River",
	FinishOrder = 10,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 239,
	Paint = {
		Body_Blue = { Texture = "rbxassetid://111452580818077" },
		Neck_Blue = { Color = Color3.fromRGB(42, 42, 46) },
		Body_Lightning_LightBlue = { Hide = true },
		Body_Lightning_White = { Hide = true },
	},
})
table.insert(v, {
	SkinId = "guitar_greed_from_hell_copper_ink",
	DisplayName = "Copper Ink",
	Description = "Original body artwork finish preview.",
	InstrumentType = "guitar",
	Model = "Greed_From_Hell",
	ModelGroup = "greed_from_hell",
	FinishName = "Copper Ink",
	FinishOrder = 11,
	Price = 1300,
	CurrencyType = "GreedCoins",
	Rarity = "Rare",
	Exclusive = true,
	Giftable = false,
	PreviewOnly = true,
	SortOrder = 240,
	Paint = {
		Body_Blue = { Texture = "rbxassetid://89372423340373" },
		Neck_Blue = { Color = Color3.fromRGB(42, 42, 46) },
		Body_Lightning_LightBlue = { Hide = true },
		Body_Lightning_White = { Hide = true },
	},
})
for _, v5 in ipairs(v) do
	if v5.SkinId == "guitar_greed_from_hell_inferno_red" then
		v5.Paint.Body_Blue.Texture = "rbxassetid://85372618010856"
		v5.Paint.Neck_Blue.Texture = "rbxassetid://85372618010856"
	end
end
for _, v5 in ipairs(v) do
	if v5.SkinId == "guitar_greed_from_hell_toxic_green" then
		v5.Paint.Body_Blue.Texture = "rbxassetid://72945657812485"
		v5.Paint.Neck_Blue.Texture = "rbxassetid://72945657812485"
	end
end
for _, v5 in ipairs(v) do
	if v5.SkinId == "guitar_greed_from_hell_void_purple" then
		v5.Paint.Body_Blue.Texture = "rbxassetid://72164469819032"
		v5.Paint.Neck_Blue.Texture = "rbxassetid://72164469819032"
	end
end

local v5 = {}
for _, v6 in ipairs(v) do
	local v7 = v5[v6.ModelGroup]
	if not v7 or (v6.FinishOrder or v6.SortOrder) < (v7.FinishOrder or v7.SortOrder) then
		v5[v6.ModelGroup] = v6
	end
end
local function finish(key, p2, p3, finishOrder, p4)
	local v6 = assert(v5[key], key)
	local clone = table.clone(v6)
	clone.SkinId = v6.InstrumentType .. "_" .. key .. "_" .. p2
	clone.DisplayName = p3
	clone.FinishName = p3
	clone.FinishOrder = finishOrder
	clone.Description = (v6.Description or "") .. " / " .. p3 .. " finish preview."
	clone.Paint = table.clone(v6.Paint or {})
	for k, v7 in p4 do
		clone.Paint[k] = v7
	end
	if key == "rex" and p4.Body then
		clone.Paint.Headstock = p4.Body
		clone.Paint.Body_Panel = { Color = Color3.fromRGB(20, 20, 22) }
	end
	clone.IsDefault = nil
	clone.IsFeatured = nil
	clone.IsLimited = nil
	clone.Family = nil
	clone.ReleaseTime = nil
	clone.ExpireTime = nil
	clone.LimitedSale = nil
	clone.StockLimit = nil
	clone.Exclusive = true
	clone.PreviewOnly = true
	clone.Giftable = false
	clone.HideUnlessOwned = false
	clone.Enabled = true
	clone.SortOrder = #v + 300
	if key == "westwood_dn" or key == "westwood_dn_bg" then
		clone.Companion = "bass_" .. key .. "_bass_" .. p2
	else
		clone.Companion = nil
	end
	table.insert(v, clone)
end
do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://135991604147602" }
	finish("guitar_starter", "amber_flame", "Amber Flame", 12, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://124225569183606" }
	finish("guitar_starter", "violet_nebula", "Violet Nebula", 13, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://120691830469667" }
	finish("guitar_starter", "carbon_fiber", "Carbon Fiber", 14, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(206, 150, 167) }
	finish("guitar_starter", "shell_pink", "Shell Pink", 15, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://132328088192168" }
	finish("standard_bass", "natural_burl", "Natural Burl", 12, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://139051146016852" }
	finish("standard_bass", "nightwave_check", "Nightwave Check", 13, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://119230488790013" }
	finish("standard_bass", "dark_flamed_maple", "Dark Flamed Maple", 14, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(30, 105, 78) }
	finish("standard_bass", "emerald_metallic", "Emerald Metallic", 15, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(211, 157, 178) }
	finish("glender_coastline", "shell_pink", "Shell Pink", 12, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://128535992452608" }
	finish("glender_coastline", "blue_quilt", "Blue Quilt", 13, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(112, 29, 40) }
	finish("glender_ranchero", "deep_burgundy", "Deep Burgundy", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://136491657064079" }
	finish("glender_ranchero", "spalted_maple", "Spalted Maple", 10, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(106, 177, 152) }
	finish("glender_supabass", "surf_green", "Surf Green", 10, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://90901402152068" }
	finish("glender_supabass", "silver_sparkle", "Silver Sparkle", 11, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(24, 36, 66) }
	finish("greedson_custom", "midnight_navy", "Midnight Navy", 5, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(30, 105, 78) }
	finish("greedson_custom", "emerald_metallic", "Emerald Metallic", 6, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://124056648033295" }
	finish("greedson_custom", "cherry_flame", "Cherry Flame", 7, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://132328088192168" }
	finish("greedson_custom", "natural_burl", "Natural Burl", 8, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://119230488790013" }
	finish("greedson_custom", "dark_flamed_maple", "Dark Flamed Maple", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(231, 224, 202) }
	finish("greedson_junior", "pearl_ivory", "Pearl Ivory", 5, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(24, 36, 66) }
	finish("greedson_junior", "midnight_navy", "Midnight Navy", 6, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://135991604147602" }
	finish("greedson_junior", "amber_flame", "Amber Flame", 7, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://136491657064079" }
	finish("greedson_junior", "spalted_maple", "Spalted Maple", 8, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://120691830469667" }
	finish("greedson_junior", "carbon_fiber", "Carbon Fiber", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(24, 36, 66) }
	finish("greedson_devil", "midnight_navy", "Midnight Navy", 6, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(30, 105, 78) }
	finish("greedson_devil", "emerald_metallic", "Emerald Metallic", 7, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://75353513340250" }
	finish("greedson_devil", "inferno_burl", "Inferno Burl", 8, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://124099989686702" }
	finish("greedson_devil", "lava_veins", "Lava Veins", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://90901402152068" }
	finish("greedson_devil", "silver_sparkle", "Silver Sparkle", 10, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(24, 36, 66) }
	finish("greedson_flying_v", "midnight_navy", "Midnight Navy", 7, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(30, 105, 78) }
	finish("greedson_flying_v", "emerald_metallic", "Emerald Metallic", 8, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://120691830469667" }
	finish("greedson_flying_v", "carbon_fiber", "Carbon Fiber", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://118474873965311" }
	finish("greedson_flying_v", "tarnished_brass", "Tarnished Brass", 10, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://119230488790013" }
	finish("greedson_flying_v", "dark_flamed_maple", "Dark Flamed Maple", 11, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(24, 36, 66) }
	finish("exp", "midnight_navy", "Midnight Navy", 7, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(30, 105, 78) }
	finish("exp", "emerald_metallic", "Emerald Metallic", 8, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://120691830469667" }
	finish("exp", "carbon_fiber", "Carbon Fiber", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://124225569183606" }
	finish("exp", "violet_nebula", "Violet Nebula", 10, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://139051146016852" }
	finish("exp", "nightwave_check", "Nightwave Check", 11, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(26, 32, 62) }
	finish("exp_arrow", "midnight_navy", "Midnight Navy", 12, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://120691830469667" }
	finish("exp_arrow", "carbon_fiber", "Carbon Fiber", 13, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://107296624869888" }
	finish("exp_arrow", "neon_circuit", "Neon Circuit", 14, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://136491657064079" }
	finish("rex", "spalted_maple", "Spalted Maple", 20, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://84599757920369" }
	finish("rex", "zebrawood", "Zebrawood", 21, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(79, 113, 146) }
	finish("rex", "titanium_blue", "Titanium Blue", 22, v6)
end

do
	local v6 = {}
	v6.Body_Pink = { Color = Color3.fromRGB(195, 125, 147) }
	v6.Headstock_Pink = { Color = Color3.fromRGB(195, 125, 147) }
	finish("hell_kitty", "dusty_rose", "Dusty Rose", 5, v6)
end

do
	local v6 = {}
	v6.Body_Pink = { Color = Color3.fromRGB(184, 47, 71) }
	v6.Headstock_Pink = { Color = Color3.fromRGB(184, 47, 71) }
	finish("hell_kitty", "candy_red_kitty", "Candy Red Kitty", 6, v6)
end

do
	local v6 = {}
	v6.Body_Pink = { Texture = "rbxassetid://130656143871367" }
	v6.Headstock_Pink = { Color = Color3.fromRGB(58, 37, 74) }
	finish("hell_kitty", "pink_sparkle_kitty", "Pink Sparkle Kitty", 7, v6)
end

do
	local v6 = {}
	v6.Body_Pink = { Texture = "rbxassetid://124225569183606" }
	v6.Headstock_Pink = { Color = Color3.fromRGB(58, 37, 74) }
	finish("hell_kitty", "violet_nebula_kitty", "Violet Nebula Kitty", 8, v6)
end

do
	local v6 = {}
	v6.Body_Pink = { Texture = "rbxassetid://102474974410983" }
	v6.Headstock_Pink = { Color = Color3.fromRGB(58, 37, 74) }
	finish("hell_kitty", "sapphire_frost_kitty", "Sapphire Frost Kitty", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(221, 112, 64) }
	finish("mahtang", "sunset_orange", "Sunset Orange", 7, v6)
end

do
	local v6 = {}
	v6.Body = { Color = Color3.fromRGB(30, 105, 78) }
	finish("mahtang", "emerald_metallic", "Emerald Metallic", 8, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://139051146016852" }
	finish("mahtang", "nightwave_check", "Nightwave Check", 9, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://120720254046409" }
	finish("mahtang", "torn_gig_poster", "Torn Gig Poster", 10, v6)
end

do
	local v6 = {}
	v6.Body = { Texture = "rbxassetid://114298288683748" }
	finish("mahtang", "tiger_tape", "Tiger Tape", 11, v6)
end
local v6 = {}
v6.Body_Blue = { Texture = "rbxassetid://124099989686702" }
v6.Body_Lightning_LightBlue = { Hide = true }
v6.Body_Lightning_White = { Hide = true }
v6.Neck_Blue = { Color = Color3.fromRGB(32, 35, 40) }
finish("greed_from_hell", "lava_veins", "Lava Veins", 12, v6)
local v7 = {}
v7.Body_Blue = { Texture = "rbxassetid://107296624869888" }
v7.Body_Lightning_LightBlue = { Hide = true }
v7.Body_Lightning_White = { Hide = true }
v7.Neck_Blue = { Color = Color3.fromRGB(32, 35, 40) }
finish("greed_from_hell", "neon_circuit", "Neon Circuit", 13, v7)
do
	local v8 = {}
	v8.Body = { Color = Color3.fromRGB(57, 38, 31) }
	v8.Body_Top = { Texture = "rbxassetid://132328088192168" }
	finish("kagune_jcustom", "natural_burl", "Natural Burl", 13, v8)
end

do
	local v8 = {}
	v8.Body = { Color = Color3.fromRGB(57, 38, 31) }
	v8.Body_Top = { Texture = "rbxassetid://119230488790013" }
	finish("kagune_jcustom", "dark_flamed_maple", "Dark Flamed Maple", 14, v8)
end

do
	local v8 = {}
	v8.Body = { Color = Color3.fromRGB(57, 38, 31) }
	v8.Body_Top = { Texture = "rbxassetid://128535992452608" }
	finish("kagune_jcustom", "blue_quilt", "Blue Quilt", 15, v8)
end

do
	local v8 = {}
	v8.Body = { Texture = "rbxassetid://132328088192168" }
	finish("kagune_bass6", "natural_burl", "Natural Burl", 11, v8)
end

do
	local v8 = {}
	v8.Body = { Texture = "rbxassetid://72451093527373" }
	finish("kagune_bass6", "ocean_flame", "Ocean Flame", 12, v8)
end

do
	local v8 = {}
	v8.Body = { Texture = "rbxassetid://120691830469667" }
	finish("kagune_bass6", "carbon_fiber", "Carbon Fiber", 13, v8)
end

do
	local v8 = {}
	v8.Body = { Texture = "rbxassetid://120691830469667" }
	finish("hex_bass5", "carbon_fiber", "Carbon Fiber", 11, v8)
end

do
	local v8 = {}
	v8.Body = { Texture = "rbxassetid://124225569183606" }
	finish("hex_bass5", "violet_nebula", "Violet Nebula", 12, v8)
end

do
	local v8 = {}
	v8.Body = { Color = Color3.fromRGB(22, 91, 109) }
	finish("hex_bass5", "petrol_blue", "Petrol Blue", 13, v8)
end
local v8 = {}
v8.Body_Edge = { Color = Color3.fromRGB(64, 11, 21) }
v8.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v8.Body_Top = { Color = Color3.fromRGB(128, 22, 42) }
finish("kagune_hardtail7", "wine_red", "Wine Red", 2, v8)
local v9 = {}
v9.Body_Edge = { Color = Color3.fromRGB(116, 112, 101) }
v9.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v9.Body_Top = { Color = Color3.fromRGB(231, 224, 202) }
finish("kagune_hardtail7", "pearl_ivory", "Pearl Ivory", 3, v9)
local v10 = {}
v10.Body_Edge = { Color = Color3.fromRGB(15, 53, 39) }
v10.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v10.Body_Top = { Color = Color3.fromRGB(30, 105, 78) }
finish("kagune_hardtail7", "emerald_metallic", "Emerald Metallic", 4, v10)
local v11 = {}
v11.Body_Edge = { Color = Color3.fromRGB(23, 40, 75) }
v11.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v11.Body_Top = { Color = Color3.fromRGB(46, 79, 149) }
finish("kagune_hardtail7", "sapphire_metallic", "Sapphire Metallic", 5, v11)
local v12 = {}
v12.Body_Edge = { Color = Color3.fromRGB(29, 33, 36) }
v12.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v12.Body_Top = { Texture = "rbxassetid://135991604147602" }
finish("kagune_hardtail7", "roasted_flame", "Roasted Flame", 6, v12)
local v13 = {}
v13.Body_Edge = { Color = Color3.fromRGB(29, 33, 36) }
v13.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v13.Body_Top = { Texture = "rbxassetid://120691830469667" }
finish("kagune_hardtail7", "carbon_fiber", "Carbon Fiber", 7, v13)
local v14 = {}
v14.Body_Edge = { Color = Color3.fromRGB(29, 33, 36) }
v14.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v14.Body_Top = { Texture = "rbxassetid://100923609518067" }
finish("kagune_hardtail7", "blue_burl", "Blue Burl", 8, v14)
local v15 = {}
v15.Body_Edge = { Color = Color3.fromRGB(29, 33, 36) }
v15.Body_Laminates = { Color = Color3.fromRGB(74, 60, 52) }
v15.Body_Top = { Texture = "rbxassetid://111425919629438" }
finish("kagune_hardtail7", "cobalt_ash", "Cobalt Ash", 9, v15)
local v16 = {}
v16.Body_Edge = { Color = Color3.fromRGB(221, 134, 154) }
v16.Body_Top = { Texture = "rbxassetid://139228550740638" }
v16.Headstock_Face = { Color = Color3.fromRGB(221, 134, 154) }
finish("kagune_switchback6", "rose_quartz", "Rose Quartz", 2, v16)
local v17 = {}
v17.Body_Edge = { Color = Color3.fromRGB(97, 166, 216) }
v17.Body_Top = { Texture = "rbxassetid://116795364492642" }
v17.Headstock_Face = { Color = Color3.fromRGB(97, 166, 216) }
finish("kagune_switchback6", "olympic_blue", "Olympic Blue", 3, v17)
local v18 = {}
v18.Body_Edge = { Color = Color3.fromRGB(47, 112, 76) }
v18.Body_Top = { Texture = "rbxassetid://134440369399819" }
v18.Headstock_Face = { Color = Color3.fromRGB(47, 112, 76) }
finish("kagune_switchback6", "british_racing_green", "British Racing Green", 4, v18)
local v19 = {}
v19.Body_Edge = { Color = Color3.fromRGB(238, 212, 151) }
v19.Body_Top = { Texture = "rbxassetid://119732452629607" }
v19.Headstock_Face = { Color = Color3.fromRGB(238, 212, 151) }
finish("kagune_switchback6", "vintage_cream", "Vintage Cream", 5, v19)
local v20 = {}
v20.Body_Edge = { Color = Color3.fromRGB(48, 43, 50) }
v20.Body_Top = { Texture = "rbxassetid://128535992452608" }
v20.Headstock_Face = { Color = Color3.fromRGB(38, 34, 42) }
finish("kagune_switchback6", "sapphire_quilt", "Sapphire Quilt", 6, v20)
local v21 = {}
v21.Body_Edge = { Color = Color3.fromRGB(48, 43, 50) }
v21.Body_Top = { Texture = "rbxassetid://132328088192168" }
v21.Headstock_Face = { Color = Color3.fromRGB(38, 34, 42) }
finish("kagune_switchback6", "natural_burl", "Natural Burl", 7, v21)
local v22 = {}
v22.Body_Edge = { Color = Color3.fromRGB(48, 43, 50) }
v22.Body_Top = { Texture = "rbxassetid://139051146016852" }
v22.Headstock_Face = { Color = Color3.fromRGB(38, 34, 42) }
finish("kagune_switchback6", "pearloid_nightwave", "Pearloid Nightwave", 8, v22)
do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(24, 36, 66) }
	finish("kagune_undertow6", "midnight_navy", "Midnight Navy", 2, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(128, 22, 42) }
	finish("kagune_undertow6", "wine_red", "Wine Red", 3, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(231, 224, 202) }
	finish("kagune_undertow6", "pearl_ivory", "Pearl Ivory", 4, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(30, 105, 78) }
	finish("kagune_undertow6", "emerald_metallic", "Emerald Metallic", 5, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://123010864954320" }
	finish("kagune_undertow6", "smoked_meranti", "Smoked Meranti", 6, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://124056648033295" }
	finish("kagune_undertow6", "flame_cherry", "Flame Cherry", 7, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://136491657064079" }
	finish("kagune_undertow6", "spalted_maple", "Spalted Maple", 8, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://72451093527373" }
	finish("kagune_undertow6", "ocean_flame", "Ocean Flame", 9, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(24, 36, 66) }
	finish("kagune_meridian5", "midnight_navy", "Midnight Navy", 2, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(128, 22, 42) }
	finish("kagune_meridian5", "wine_red", "Wine Red", 3, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(231, 224, 202) }
	finish("kagune_meridian5", "pearl_ivory", "Pearl Ivory", 4, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(30, 105, 78) }
	finish("kagune_meridian5", "emerald_metallic", "Emerald Metallic", 5, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://132328088192168" }
	finish("kagune_meridian5", "natural_burl", "Natural Burl", 6, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://103319554030169" }
	finish("kagune_meridian5", "teal_burl", "Teal Burl", 7, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://120691830469667" }
	finish("kagune_meridian5", "carbon_fiber", "Carbon Fiber", 8, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://130517289388573" }
	finish("kagune_meridian5", "violet_burl", "Violet Burl", 9, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(24, 36, 66) }
	finish("kagune_nightglass4", "midnight_navy", "Midnight Navy", 2, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(128, 22, 42) }
	finish("kagune_nightglass4", "wine_red", "Wine Red", 3, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(231, 224, 202) }
	finish("kagune_nightglass4", "pearl_ivory", "Pearl Ivory", 4, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Color = Color3.fromRGB(30, 105, 78) }
	finish("kagune_nightglass4", "emerald_metallic", "Emerald Metallic", 5, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://130752683823735" }
	finish("kagune_nightglass4", "blue_sparkle", "Blue Sparkle", 6, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://102944076676663" }
	finish("kagune_nightglass4", "abalone_mosaic", "Abalone Mosaic", 7, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://119230488790013" }
	finish("kagune_nightglass4", "dark_flamed_maple", "Dark Flamed Maple", 8, v23)
end

do
	local v23 = {}
	v23.Body_Top = { Texture = "rbxassetid://84599757920369" }
	finish("kagune_nightglass4", "zebrawood", "Zebrawood", 9, v23)
end
local v23 = {}
v23.Body = { Color = Color3.fromRGB(117, 25, 44) }
v23.Body_Back = { Color = Color3.fromRGB(117, 25, 44) }
v23.Body_Top = { Color = Color3.fromRGB(117, 25, 44) }
finish("kagune_electric_acoustic", "wine_lacquer", "Wine Lacquer", 2, v23)
local v24 = {}
v24.Body = { Color = Color3.fromRGB(32, 68, 108) }
v24.Body_Back = { Color = Color3.fromRGB(32, 68, 108) }
v24.Body_Top = { Color = Color3.fromRGB(32, 68, 108) }
finish("kagune_electric_acoustic", "deep_ocean", "Deep Ocean", 3, v24)
local v25 = {}
v25.Body = { Color = Color3.fromRGB(45, 84, 54) }
v25.Body_Back = { Color = Color3.fromRGB(45, 84, 54) }
v25.Body_Top = { Color = Color3.fromRGB(45, 84, 54) }
finish("kagune_electric_acoustic", "forest_lacquer", "Forest Lacquer", 4, v25)
local v26 = {}
v26.Body = { Texture = "rbxassetid://95114187221634" }
v26.Body_Back = { Texture = "rbxassetid://95114187221634" }
v26.Body_Top = { Texture = "rbxassetid://95114187221634" }
finish("kagune_electric_acoustic", "walnut_natural", "Walnut Natural", 5, v26)
local v27 = {}
v27.Body = { Texture = "rbxassetid://95114187221634" }
v27.Body_Back = { Texture = "rbxassetid://95114187221634" }
v27.Body_Top = { Texture = "rbxassetid://114433444964396" }
finish("kagune_electric_acoustic", "vintage_amber", "Vintage Amber", 6, v27)
local v28 = {}
v28.Body = { Texture = "rbxassetid://95114187221634" }
v28.Body_Back = { Texture = "rbxassetid://95114187221634" }
v28.Body_Top = { Texture = "rbxassetid://120492589493638" }
finish("kagune_electric_acoustic", "smoked_rosewood", "Smoked Rosewood", 7, v28)
do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(103, 68, 43) }
	v29.Body_Top = { Texture = "rbxassetid://132328088192168" }
	finish("gd_acoustic", "natural_burl", "Natural Burl", 12, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(103, 68, 43) }
	v29.Body_Top = { Texture = "rbxassetid://72985606236004" }
	finish("gd_acoustic", "tobacco_flame", "Tobacco Flame", 13, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(103, 68, 43) }
	v29.Body_Top = { Texture = "rbxassetid://120492589493638" }
	finish("gd_acoustic", "rosewood_grain", "Rosewood Grain", 14, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(81, 14, 26) }
	v29.Body_Top = { Color = Color3.fromRGB(128, 22, 42) }
	finish("greed_acoustic", "wine_red", "Wine Red", 2, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(146, 141, 127) }
	v29.Body_Top = { Color = Color3.fromRGB(231, 224, 202) }
	finish("greed_acoustic", "pearl_ivory", "Pearl Ivory", 3, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(15, 23, 42) }
	v29.Body_Top = { Color = Color3.fromRGB(24, 36, 66) }
	finish("greed_acoustic", "midnight_navy", "Midnight Navy", 4, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(19, 66, 49) }
	v29.Body_Top = { Color = Color3.fromRGB(30, 105, 78) }
	finish("greed_acoustic", "emerald_metallic", "Emerald Metallic", 5, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(77, 47, 31) }
	v29.Body_Top = { Texture = "rbxassetid://135991604147602" }
	finish("greed_acoustic", "vintage_amber", "Vintage Amber", 6, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(77, 47, 31) }
	v29.Body_Top = { Texture = "rbxassetid://120492589493638" }
	finish("greed_acoustic", "rosewood_grain", "Rosewood Grain", 7, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(77, 47, 31) }
	v29.Body_Top = { Texture = "rbxassetid://132328088192168" }
	finish("greed_acoustic", "natural_burl", "Natural Burl", 8, v29)
end

do
	local v29 = {}
	v29.Body_Back = { Texture = "rbxassetid://89563210960032" }
	v29.Body_Top = { Texture = "rbxassetid://119102304782114" }
	finish("gd_timberline", "vintage_amber", "Vintage Amber", 2, v29)
end

do
	local v29 = {}
	v29.Body_Back = { Texture = "rbxassetid://82675170369239" }
	v29.Body_Top = { Texture = "rbxassetid://127187032925107" }
	finish("gd_timberline", "smoked_spruce", "Smoked Spruce", 3, v29)
end

do
	local v29 = {}
	v29.Body_Back = { Texture = "rbxassetid://130210949938944" }
	v29.Body_Top = { Texture = "rbxassetid://120529976118492" }
	finish("gd_timberline", "wine_stain", "Wine Stain", 4, v29)
end

do
	local v29 = {}
	v29.Body_Back = { Texture = "rbxassetid://119820981860913" }
	v29.Body_Top = { Texture = "rbxassetid://72135949336759" }
	finish("gd_timberline", "forest_stain", "Forest Stain", 5, v29)
end

do
	local v29 = {}
	v29.Body_Back = { Texture = "rbxassetid://133888150741928" }
	v29.Body_Top = { Texture = "rbxassetid://104439079561337" }
	finish("gd_timberline", "pearl_spruce", "Pearl Spruce", 6, v29)
end

do
	local v29 = {}
	v29.Body_Back = { Texture = "rbxassetid://81730759380793" }
	v29.Body_Top = { Texture = "rbxassetid://103092881508795" }
	finish("gd_timberline", "midnight_spruce", "Midnight Spruce", 7, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(184, 49, 43) }
	finish("phin", "festival_red", "Festival Red", 2, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(30, 105, 78) }
	finish("phin", "emerald_metallic", "Emerald Metallic", 3, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(231, 224, 202) }
	finish("phin", "pearl_ivory", "Pearl Ivory", 4, v29)
end

do
	local v29 = {}
	v29.Body = { Color = Color3.fromRGB(24, 36, 66) }
	finish("phin", "midnight_navy", "Midnight Navy", 5, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://132328088192168" }
	finish("phin", "natural_burl", "Natural Burl", 6, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://135991604147602" }
	finish("phin", "golden_flame", "Golden Flame", 7, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://118474873965311" }
	finish("phin", "tarnished_brass", "Tarnished Brass", 8, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://103789443005530" }
	finish("glender_tsunami", "storm_indigo", "Storm Indigo", 2, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://81740486982339" }
	finish("glender_tsunami", "sunset_wave", "Sunset Wave", 3, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://128073745239782" }
	finish("glender_tsunami", "seafoam_wave", "Seafoam Wave", 4, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://96907783315719" }
	finish("glender_tsunami", "midnight_wave", "Midnight Wave", 5, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://139051146016852" }
	finish("glender_tsunami", "nightwave_check", "Nightwave Check", 6, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://110089626657554" }
	finish("glender_tsunami", "oil_slick", "Oil Slick", 7, v29)
end

do
	local v29 = {}
	v29.Body = { Texture = "rbxassetid://102474974410983" }
	finish("glender_tsunami", "sapphire_frost", "Sapphire Frost", 8, v29)
end
local v29 = {}
v29.Body_L = { Color = Color3.fromRGB(103, 207, 232) }
v29.Body_R = { Color = Color3.fromRGB(54, 169, 154) }
v29.Headstock_L = { Color = Color3.fromRGB(103, 207, 232) }
v29.Headstock_R = { Color = Color3.fromRGB(54, 169, 154) }
finish("sk_guitar", "aqua_prism", "Aqua Prism", 2, v29)
local v30 = {}
v30.Body_L = { Color = Color3.fromRGB(232, 114, 63) }
v30.Body_R = { Color = Color3.fromRGB(219, 76, 141) }
v30.Headstock_L = { Color = Color3.fromRGB(232, 114, 63) }
v30.Headstock_R = { Color = Color3.fromRGB(219, 76, 141) }
finish("sk_guitar", "sunset_prism", "Sunset Prism", 3, v30)
local v31 = {}
v31.Body_L = { Texture = "rbxassetid://124225569183606" }
v31.Body_R = { Texture = "rbxassetid://101511125601742" }
v31.Headstock_L = { Texture = "rbxassetid://124225569183606" }
v31.Headstock_R = { Texture = "rbxassetid://101511125601742" }
finish("sk_guitar", "violet_prism", "Violet Prism", 4, v31)
local v32 = {}
v32.Body_L = { Color = Color3.fromRGB(221, 236, 246) }
v32.Body_R = { Color = Color3.fromRGB(147, 194, 227) }
v32.Headstock_L = { Color = Color3.fromRGB(221, 236, 246) }
v32.Headstock_R = { Color = Color3.fromRGB(147, 194, 227) }
finish("sk_guitar", "ice_prism", "Ice Prism", 5, v32)
local v196 = {}
v196.Body_L = { Texture = "rbxassetid://120691830469667" }
v196.Body_R = { Texture = "rbxassetid://119230488790013" }
v196.Headstock_L = { Texture = "rbxassetid://120691830469667" }
v196.Headstock_R = { Texture = "rbxassetid://119230488790013" }
finish("sk_guitar", "dark_prism", "Dark Prism", 6, v196)
local v197 = {}
v197.Body_L = { Texture = "rbxassetid://118474873965311" }
v197.Body_R = { Texture = "rbxassetid://135991604147602" }
v197.Headstock_L = { Texture = "rbxassetid://118474873965311" }
v197.Headstock_R = { Texture = "rbxassetid://135991604147602" }
finish("sk_guitar", "gold_prism", "Gold Prism", 7, v197)
do
	local v198 = {}
	v198.Body = { Color = Color3.fromRGB(24, 36, 66) }
	v198.Body_Belly = { Color = Color3.fromRGB(24, 36, 66) }
	finish("maytallica", "midnight_navy", "Midnight Navy", 2, v198)
end

do
	local v199 = {}
	v199.Body = { Color = Color3.fromRGB(128, 22, 42) }
	v199.Body_Belly = { Color = Color3.fromRGB(128, 22, 42) }
	finish("maytallica", "wine_red", "Wine Red", 3, v199)
end

do
	local v200 = {}
	v200.Body = { Color = Color3.fromRGB(231, 224, 202) }
	v200.Body_Belly = { Color = Color3.fromRGB(231, 224, 202) }
	finish("maytallica", "pearl_ivory", "Pearl Ivory", 4, v200)
end

do
	local v201 = {}
	v201.Body = { Color = Color3.fromRGB(30, 105, 78) }
	v201.Body_Belly = { Color = Color3.fromRGB(30, 105, 78) }
	finish("maytallica", "emerald_metallic", "Emerald Metallic", 5, v201)
end

do
	local v202 = {}
	v202.Body = { Texture = "rbxassetid://120691830469667" }
	v202.Body_Belly = { Texture = "rbxassetid://120691830469667" }
	finish("maytallica", "carbon_fiber", "Carbon Fiber", 6, v202)
end

do
	local v203 = {}
	v203.Body = { Texture = "rbxassetid://124099989686702" }
	v203.Body_Belly = { Texture = "rbxassetid://124099989686702" }
	finish("maytallica", "lava_veins", "Lava Veins", 7, v203)
end

do
	local v204 = {}
	v204.Body = { Texture = "rbxassetid://118474873965311" }
	v204.Body_Belly = { Texture = "rbxassetid://118474873965311" }
	finish("maytallica", "tarnished_brass", "Tarnished Brass", 8, v204)
end

do
	local v205 = {}
	v205.Body = { Color = Color3.fromRGB(24, 36, 66) }
	v205.Headstock = { Color = Color3.fromRGB(24, 36, 66) }
	finish("westwood_dn", "midnight_navy", "Midnight Navy", 2, v205)
end

do
	local v206 = {}
	v206.Body = { Color = Color3.fromRGB(231, 224, 202) }
	v206.Headstock = { Color = Color3.fromRGB(231, 224, 202) }
	finish("westwood_dn", "pearl_ivory", "Pearl Ivory", 3, v206)
end

do
	local v207 = {}
	v207.Body = { Color = Color3.fromRGB(30, 105, 78) }
	v207.Headstock = { Color = Color3.fromRGB(30, 105, 78) }
	finish("westwood_dn", "emerald_metallic", "Emerald Metallic", 4, v207)
end

do
	local v208 = {}
	v208.Body = { Color = Color3.fromRGB(25, 28, 32) }
	v208.Headstock = { Color = Color3.fromRGB(25, 28, 32) }
	finish("westwood_dn", "obsidian", "Obsidian", 5, v208)
end

do
	local v209 = {}
	v209.Body = { Texture = "rbxassetid://135991604147602" }
	v209.Headstock = { Color = Color3.fromRGB(36, 31, 30) }
	finish("westwood_dn", "flame_maple", "Flame Maple", 6, v209)
end

do
	local v210 = {}
	v210.Body = { Texture = "rbxassetid://128535992452608" }
	v210.Headstock = { Color = Color3.fromRGB(36, 31, 30) }
	finish("westwood_dn", "blue_quilt", "Blue Quilt", 7, v210)
end

do
	local v211 = {}
	v211.Body = { Texture = "rbxassetid://119230488790013" }
	v211.Headstock = { Color = Color3.fromRGB(36, 31, 30) }
	finish("westwood_dn", "dark_flamed_maple", "Dark Flamed Maple", 8, v211)
end

do
	local v212 = {}
	v212.Body = { Color = Color3.fromRGB(24, 36, 66) }
	v212.Headstock = { Color = Color3.fromRGB(24, 36, 66) }
	finish("westwood_dn_bass", "midnight_navy", "Midnight Navy", 2, v212)
end

do
	local v213 = {}
	v213.Body = { Color = Color3.fromRGB(231, 224, 202) }
	v213.Headstock = { Color = Color3.fromRGB(231, 224, 202) }
	finish("westwood_dn_bass", "pearl_ivory", "Pearl Ivory", 3, v213)
end

do
	local v214 = {}
	v214.Body = { Color = Color3.fromRGB(30, 105, 78) }
	v214.Headstock = { Color = Color3.fromRGB(30, 105, 78) }
	finish("westwood_dn_bass", "emerald_metallic", "Emerald Metallic", 4, v214)
end

do
	local v215 = {}
	v215.Body = { Color = Color3.fromRGB(25, 28, 32) }
	v215.Headstock = { Color = Color3.fromRGB(25, 28, 32) }
	finish("westwood_dn_bass", "obsidian", "Obsidian", 5, v215)
end

do
	local v216 = {}
	v216.Body = { Texture = "rbxassetid://135991604147602" }
	v216.Headstock = { Color = Color3.fromRGB(36, 31, 30) }
	finish("westwood_dn_bass", "flame_maple", "Flame Maple", 6, v216)
end

do
	local v217 = {}
	v217.Body = { Texture = "rbxassetid://128535992452608" }
	v217.Headstock = { Color = Color3.fromRGB(36, 31, 30) }
	finish("westwood_dn_bass", "blue_quilt", "Blue Quilt", 7, v217)
end

do
	local v218 = {}
	v218.Body = { Texture = "rbxassetid://119230488790013" }
	v218.Headstock = { Color = Color3.fromRGB(36, 31, 30) }
	finish("westwood_dn_bass", "dark_flamed_maple", "Dark Flamed Maple", 8, v218)
end

do
	local v219 = {}
	v219.Body = { Color = Color3.fromRGB(110, 24, 43) }
	finish("westwood_dn_bg", "burgundy_gold", "Burgundy & Gold", 2, v219)
end

do
	local v220 = {}
	v220.Body = { Color = Color3.fromRGB(24, 86, 61) }
	finish("westwood_dn_bg", "emerald_gold", "Emerald & Gold", 3, v220)
end

do
	local v221 = {}
	v221.Body = { Color = Color3.fromRGB(230, 219, 183) }
	finish("westwood_dn_bg", "ivory_gold", "Ivory & Gold", 4, v221)
end

do
	local v222 = {}
	v222.Body = { Color = Color3.fromRGB(25, 45, 85) }
	finish("westwood_dn_bg", "navy_gold", "Navy & Gold", 5, v222)
end

do
	local v223 = {}
	v223.Body = { Texture = "rbxassetid://132328088192168" }
	finish("westwood_dn_bg", "amber_burl_gold", "Amber Burl & Gold", 6, v223)
end

do
	local v224 = {}
	v224.Body = { Texture = "rbxassetid://130517289388573" }
	finish("westwood_dn_bg", "violet_burl_gold", "Violet Burl & Gold", 7, v224)
end

do
	local v225 = {}
	v225.Body = { Texture = "rbxassetid://120691830469667" }
	finish("westwood_dn_bg", "carbon_gold", "Carbon & Gold", 8, v225)
end

do
	local v226 = {}
	v226.Body = { Color = Color3.fromRGB(110, 24, 43) }
	finish("westwood_dn_bg_bass", "burgundy_gold", "Burgundy & Gold", 2, v226)
end

do
	local v227 = {}
	v227.Body = { Color = Color3.fromRGB(24, 86, 61) }
	finish("westwood_dn_bg_bass", "emerald_gold", "Emerald & Gold", 3, v227)
end

do
	local v228 = {}
	v228.Body = { Color = Color3.fromRGB(230, 219, 183) }
	finish("westwood_dn_bg_bass", "ivory_gold", "Ivory & Gold", 4, v228)
end

do
	local v229 = {}
	v229.Body = { Color = Color3.fromRGB(25, 45, 85) }
	finish("westwood_dn_bg_bass", "navy_gold", "Navy & Gold", 5, v229)
end

do
	local v230 = {}
	v230.Body = { Texture = "rbxassetid://132328088192168" }
	finish("westwood_dn_bg_bass", "amber_burl_gold", "Amber Burl & Gold", 6, v230)
end

do
	local v231 = {}
	v231.Body = { Texture = "rbxassetid://130517289388573" }
	finish("westwood_dn_bg_bass", "violet_burl_gold", "Violet Burl & Gold", 7, v231)
end

do
	local v232 = {}
	v232.Body = { Texture = "rbxassetid://120691830469667" }
	finish("westwood_dn_bg_bass", "carbon_gold", "Carbon & Gold", 8, v232)
end
local v233 = {}
v233.AtelierGuard2 = { Texture = "rbxassetid://138219918687646" }
v233.AtelierNeck3 = { Texture = "rbxassetid://138219918687646" }
v233.Body = { Texture = "rbxassetid://138219918687646" }
finish("gd_candlelight_noel", "rose_noel", "Rose Noel", 2, v233)
local v234 = {}
v234.AtelierGuard2 = { Texture = "rbxassetid://84941066811839" }
v234.AtelierNeck3 = { Texture = "rbxassetid://84941066811839" }
v234.Body = { Texture = "rbxassetid://84941066811839" }
finish("gd_candlelight_noel", "golden_noel", "Golden Noel", 3, v234)
local v235 = {}
v235.AtelierGuard2 = { Texture = "rbxassetid://95462648426403" }
v235.AtelierNeck3 = { Texture = "rbxassetid://95462648426403" }
v235.Body = { Texture = "rbxassetid://95462648426403" }
finish("gd_candlelight_noel", "winter_noel", "Winter Noel", 4, v235)
local v236 = {}
v236.AtelierGuard2 = { Texture = "rbxassetid://108295302718717" }
v236.AtelierNeck3 = { Texture = "rbxassetid://108295302718717" }
v236.Body = { Texture = "rbxassetid://108295302718717" }
finish("gd_candlelight_noel", "evergreen_noel", "Evergreen Noel", 5, v236)
local v237 = {}
v237.AtelierGuard2 = { Texture = "rbxassetid://136193253238761" }
v237.AtelierNeck3 = { Texture = "rbxassetid://136193253238761" }
v237.Body = { Texture = "rbxassetid://136193253238761" }
finish("gd_candlelight_noel", "midnight_noel", "Midnight Noel", 6, v237)
local v238 = {}
v238.AtelierGuard2 = { Texture = "rbxassetid://92545837097611" }
v238.AtelierNeck3 = { Texture = "rbxassetid://92545837097611" }
v238.Body = { Texture = "rbxassetid://92545837097611" }
finish("gd_midnight_overture", "amethyst_overture", "Amethyst Overture", 2, v238)
local v239 = {}
v239.AtelierGuard2 = { Texture = "rbxassetid://109017692583765" }
v239.AtelierNeck3 = { Texture = "rbxassetid://109017692583765" }
v239.Body = { Texture = "rbxassetid://109017692583765" }
finish("gd_midnight_overture", "sapphire_overture", "Sapphire Overture", 3, v239)
local v240 = {}
v240.AtelierGuard2 = { Texture = "rbxassetid://90262966180415" }
v240.AtelierNeck3 = { Texture = "rbxassetid://90262966180415" }
v240.Body = { Texture = "rbxassetid://90262966180415" }
finish("gd_midnight_overture", "crimson_overture", "Crimson Overture", 4, v240)
local v241 = {}
v241.AtelierGuard2 = { Texture = "rbxassetid://116219216946345" }
v241.AtelierNeck3 = { Texture = "rbxassetid://116219216946345" }
v241.Body = { Texture = "rbxassetid://116219216946345" }
finish("gd_midnight_overture", "emerald_overture", "Emerald Overture", 5, v241)
local v242 = {}
v242.AtelierGuard2 = { Texture = "rbxassetid://108488989778732" }
v242.AtelierNeck3 = { Texture = "rbxassetid://108488989778732" }
v242.Body = { Texture = "rbxassetid://108488989778732" }
finish("gd_midnight_overture", "golden_overture", "Golden Overture", 6, v242)
do
	local v243 = {
		guitar_kagune_jcustom_cherry_burst = "rbxassetid://124056648033295",
		guitar_kagune_jcustom_sapphire_blue = "rbxassetid://128535992452608",
		guitar_kagune_jcustom_emerald_green = "rbxassetid://103319554030169",
	}
	for _, v244 in ipairs(v) do
		local texture = v243[v244.SkinId]
		if texture and v244.Paint then v244.Paint.Body_Top = { Texture = texture } end
	end
end

do
	local v244 = {
		guitar_starter = 250,
		standard_bass = 250,
		greed_acoustic = 300,
		glender_tsunami = 1500,
		sk_guitar = 2500,
		maytallica = 2500,
		westwood_dn = 2500,
		westwood_dn_bg = 3000,
	}

	local v245 = {
		Kagune_Hardtail7 = 7,
		Kagune_Switchback6 = 6,
		Kagune_Undertow6 = 6,
		Kagune_Meridian5 = 5,
		Kagune_Nightglass4 = 4,
		GD_Timberline_634 = 6,
		Candlelight_Noel_Atelier = 6,
		Midnight_Overture_Atelier = 6,
	}

	for _, v246 in ipairs(v) do
		local v247 = v245[v246.Model]
		if v247 then
			v246.StringCount = v247
			v246.RealStringOrder = false
			if v246.InstrumentType == "bass" then
				v246.BassStrings = v247
			elseif v247 == 7 then
				v246.GuitarStrings = v247
			end
		end
		if v246.Model == "PhinModel" then v246.Instrument = "phin" end
		if v246.Model == "Maytalica_split" then
			v246.RealStringOrder = false
			v246.StringCount = 6
		end
		if
			v246.PreviewOnly
			and (
				v246.InstrumentType == "guitar"
				or v246.InstrumentType == "bass"
				or v246.InstrumentType == "acoustic"
			)
		then
			v246.PreviewOnly = nil
			v246.Description = (v246.Description or ""):gsub("available for shop preview", "available in the shop")
				:gsub("finish preview%.", "finish.")
				:gsub("guitar preview with", "guitar with")
				:gsub("artwork finish preview%.", "artwork finish.")

			if v246.Hidden then
				v246.Exclusive = true
			else
				v246.Exclusive = false
				v246.HideUnlessOwned = false
				v246.Price = v246.Price > 0 and v246.Price or assert(v244[v246.ModelGroup], v246.ModelGroup)
				v246.CurrencyType = "GreedCoins"
			end
		end
	end
end

do
	local v246 = {
		guitar_starter = 250, standard_bass = 250, phin = 500, gd_acoustic = 500, kagune_electric_acoustic = 700, greed_acoustic = 800,

		greedson_junior = 900, glender_coastline = 1200, glender_ranchero = 1200, mahtang = 1200, exp = 1200, greedson_flying_v = 1200,
		greedson_devil = 1200, glender_supabass = 1200, gd_timberline = 1200, greedson_custom = 1400,

		exp_arrow = 1500, greed_from_hell = 1500, hell_kitty = 1500, kagune_switchback6 = 1500, kagune_undertow6 = 1500, kagune_nightglass4 = 1500,
		kagune_hardtail7 = 1800, kagune_meridian5 = 1800,

		hex_bass5 = 2200, kagune_bass6 = 2400, rex = 2500, kagune_jcustom = 2500, saxophone = 2500,
		banjo = 1800, flute = 1800, trumpet = 2000, trombone = 2200, violin = 2500, cello = 3000, keytar = 3500, westwood_dn = 25000,

		sticks_classic = 100, sticks_grip = 250, sticks_metal = 400, sticks_spike = 600, sticks_crystal = 700, sticks_katana = 800,
		sticks_toxic = 1500, sticks_sakura = 1700, sticks_royal_gold = 1700, sticks_galaxy = 2000, sticks_frostbite = 2000,
		sticks_thunder = 2200, sticks_neon_saber = 2200, sticks_inferno = 2400, sticks_prism = 2400, sticks_demon = 2400,
	}
	for _, v247 in ipairs(v) do
		local price = v246[v247.ModelGroup]
		if price and v247.Price > 0 and not v247.Exclusive then v247.Price = price end
	end
end

local v247 = { sk_guitar = true, maytallica = true }
do
	local v248 = {
		glender_tsunami = { "guitar_glender_tsunami", { Free = true, Steps = true, AllFinishes = true, Days = 14 } },
		gd_midnight_overture = {
			"guitar_gd_midnight_overture",
			{
				ProductId = 3750624882,
				Robux = 128,
				Cap = 28,
				AllFinishes = true,
				Days = 14,
			},
		},
	}
	local v249 = { gd_candlelight_noel = true }
	local v250 = {
		guitar_westwood_dn = 3750624890,
		guitar_westwood_dn_midnight_navy = 3750624902,
		guitar_westwood_dn_pearl_ivory = 3750624913,
		guitar_westwood_dn_emerald_metallic = 3750624921,
		guitar_westwood_dn_obsidian = 3750624933,
		guitar_westwood_dn_flame_maple = 3750624941,
		guitar_westwood_dn_blue_quilt = 3750624949,
		guitar_westwood_dn_dark_flamed_maple = 3750624956,
	}

	for _, v251 in ipairs(v) do
		local modelGroup = v251.ModelGroup
		local v252 = v248[v251.ModelGroup]
		if v247[modelGroup] or v252 or modelGroup == "westwood_dn_bg" then
			local giftOnly = v247[modelGroup]
			v251.Exclusive = true
			v251.IsLimited = true
			v251.Rarity = "Limited"
			v251.GiftOnly = giftOnly
			if v252 then
				v251.LimitedSale = v251.SkinId == v252[1] and v252[2] or { Of = v252[1] }
			end
			if modelGroup == "westwood_dn_bg" then v251.SoldOut = 500 end
		elseif v249[modelGroup] then
			v251.Exclusive = true
			v251.IsLimited = true
			v251.Rarity = "Limited"
			v251.SantaGift = true
			v251.Giftable = false
			v251.Price = 0
			v251.Description = "From Santa: check in on 7 days."
		elseif modelGroup == "greed_acoustic" and not v251.Exclusive then
			v251.Rarity = "Uncommon"
		end

		if (modelGroup == "westwood_dn_bg" or modelGroup == "westwood_dn_bg_bass") and v251.FinishOrder > 1 then
			v251.Giftable = false
		end
		if v250[v251.SkinId] then
			v251.LimitedSale = { ProductId = v250[v251.SkinId], Robux = 100, Coins = v251.Price, Always = true }
		end
		if v251.LimitedSale and v251.LimitedSale.Coins then v251.Price = v251.LimitedSale.Coins end
	end
end

for k, brand in pairs(VBSkinCatalog.BRANDS) do
	brand.Id = k
end
for k, model in pairs(VBSkinCatalog.MODELS) do
	model.Id = k
end

local v251 = {}
local v252 = {}
for _, v253 in ipairs(v) do
	assert(v251[v253.SkinId] == nil, "VB_SkinCatalog: duplicate SkinId " .. v253.SkinId)
	assert(
		v253.InstrumentType == "guitar"
			or v253.InstrumentType == "bass"
			or v253.InstrumentType == "acoustic"
			or v253.InstrumentType == "sticks"
			or v253.InstrumentType == "sax",
		"VB_SkinCatalog: bad InstrumentType on " .. v253.SkinId
	)
	local model = VBSkinCatalog.MODELS[v253.ModelGroup]
	assert(model, "VB_SkinCatalog: skin " .. v253.SkinId .. " needs a ModelGroup that exists in Catalog.MODELS")
	assert(VBSkinCatalog.BRANDS[model.Brand], "VB_SkinCatalog: model " .. v253.ModelGroup .. " has an unknown Brand")
	v253.Brand = model.Brand
	v251[v253.SkinId] = v253
	if v253.IsDefault then
		assert(v252[v253.InstrumentType] == nil, "VB_SkinCatalog: two default " .. v253.InstrumentType .. " skins")
		v252[v253.InstrumentType] = v253
	end
end
assert(v252.guitar and v252.bass, "VB_SkinCatalog: needs one default skin for guitar and bass")

function VBSkinCatalog.get(value)
	if type(value) ~= "string" then return nil end
	return v251[value]
end

function VBSkinCatalog.familyMembers(key: string)
	local result = {}
	local family = VBSkinCatalog.FAMILIES[key]
	if not family then return result end
	local v253 = v251[family.Base]
	if v253 and v253.Enabled ~= false then result[1] = v253 end
	for _, v254 in ipairs(VBSkinCatalog.list()) do
		if v254.Family == key then result[#result + 1] = v254 end
	end
	return result
end

function VBSkinCatalog.brandList()
	local brands = {}
	for _, brand in pairs(VBSkinCatalog.BRANDS) do
		brands[#brands + 1] = brand
	end
	table.sort(brands, function(a, b): boolean return a.SortOrder < b.SortOrder end)
	return brands
end

function VBSkinCatalog.finishesOf(p2: string)
	local result = {}
	for _, v253 in ipairs(VBSkinCatalog.list()) do
		if v253.ModelGroup == p2 then result[#result + 1] = v253 end
	end
	table.sort(
		result,
		function(a, b): boolean
			return (a.FinishOrder or a.SortOrder) < (b.FinishOrder or b.SortOrder)
		end
	)
	return result
end

function VBSkinCatalog.defaultFor(key: string)
	return v252[key]
end

function VBSkinCatalog.list()
	local result = {}
	for _, v253 in ipairs(v) do
		if v253.Enabled ~= false then result[#result + 1] = v253 end
	end
	local v253 = { guitar = 1, bass = 2, acoustic = 3, sticks = 4, sax = 5 }
	table.sort(result, function(a, b): boolean
		if a.InstrumentType ~= b.InstrumentType then
			return v253[a.InstrumentType] < v253[b.InstrumentType]
		end
		return a.SortOrder < b.SortOrder
	end)
	return result
end

function VBSkinCatalog.inSaleWindow(p2, p3: number): boolean
	if p2.ReleaseTime and p3 < p2.ReleaseTime then return false end
	if p2.ExpireTime and p2.ExpireTime <= p3 then return false end
	return true
end

function VBSkinCatalog.descriptionFor(p2, value: string?)
	if p2.DescriptionTH and type(value) == "string" and value:sub(1, 2):lower() == "th" then
		return p2.DescriptionTH
	end
	return p2.Description
end

function VBSkinCatalog.giftable()
	local result = {}
	for _, v253 in ipairs(VBSkinCatalog.list()) do
		if v253.Giftable then result[#result + 1] = v253 end
	end
	return result
end

for _, v253 in ipairs(v) do
	if v253.InstrumentType == "guitar" or v253.InstrumentType == "bass" or v253.InstrumentType == "acoustic" then
		v253.HideUnlessOwned = v253.AdminOnly == true or v253.AdminHas == true and v253.Exclusive == true
	end
end

return VBSkinCatalog