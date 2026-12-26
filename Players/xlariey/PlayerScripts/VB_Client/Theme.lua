local Theme = {}

local function c(red, green, blue): Color3 -- 638 equivalent calls inferred from this helper
	return Color3.fromRGB(red, green, blue)
end

Theme.SKINS = {
	warm = {
		name = "Warm guitar",

		woodTop = c(122, 72, 42), woodBottom = c(64, 34, 22), openZone = c(40, 24, 18), -- inferred equivalent call
		nut = c(235, 228, 205), fret = c(205, 200, 196), inlay = c(230, 222, 190), -- inferred equivalent call
		stringPlain = c(216, 216, 224), stringWound = c(206, 168, 96), stringBass = c(214, 190, 150), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(120, 200, 255), keyGlow = c(255, 190, 60), -- inferred equivalent call

		buttonTop = c(104, 82, 70), buttonBottom = c(62, 46, 40), -- inferred equivalent call
		accentTop = c(255, 196, 84), accentBottom = c(232, 140, 30), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(22, 14, 12), accent = c(255, 176, 56), -- inferred equivalent call
		text = c(255, 246, 232), hint = c(206, 184, 158), accentText = c(48, 26, 8), -- inferred equivalent call

		popupBg = c(38, 29, 25), popupLine = c(22, 14, 12), switchOff = c(36, 26, 22), badge = c(232, 140, 30), -- inferred equivalent call

		padCymbal = c(227, 165, 59), padDrum = c(74, 61, 56), padSnare = c(241, 232, 216), padKick = c(154, 144, 135), -- inferred equivalent call
		padAlt = c(207, 109, 50), padDark = c(46, 30, 8), padLight = c(255, 243, 224), -- inferred equivalent call
	},

	teal = {
		name = "Teal bass",
		woodTop = c(70, 94, 100), woodBottom = c(32, 48, 54), openZone = c(22, 34, 38), -- inferred equivalent call
		nut = c(226, 238, 236), fret = c(196, 206, 210), inlay = c(214, 236, 232), -- inferred equivalent call
		stringPlain = c(200, 210, 216), stringWound = c(190, 200, 206), stringBass = c(196, 208, 212), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 190, 90), keyGlow = c(60, 230, 210), -- inferred equivalent call
		buttonTop = c(70, 100, 108), buttonBottom = c(36, 56, 62), -- inferred equivalent call
		accentTop = c(80, 232, 214), accentBottom = c(24, 168, 156), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(10, 22, 26), accent = c(46, 214, 196), -- inferred equivalent call
		text = c(232, 250, 247), hint = c(150, 200, 198), accentText = c(4, 32, 30), -- inferred equivalent call
		popupBg = c(24, 38, 42), popupLine = c(10, 22, 26), switchOff = c(18, 30, 34), badge = c(24, 168, 156), -- inferred equivalent call

		padCymbal = c(127, 209, 201), padDrum = c(52, 72, 78), padSnare = c(230, 243, 241), padKick = c(143, 162, 168), -- inferred equivalent call
		padAlt = c(79, 155, 216), padDark = c(6, 49, 45), padLight = c(232, 250, 247), -- inferred equivalent call
	},

	squier = {
		name = "Squier matte black",
		woodTop = c(84, 54, 40), woodBottom = c(52, 32, 24), openZone = c(26, 20, 18), -- inferred equivalent call
		nut = c(232, 224, 206), fret = c(201, 205, 210), inlay = c(237, 227, 207), -- inferred equivalent call
		stringPlain = c(214, 218, 224), stringWound = c(190, 194, 200), stringBass = c(200, 204, 210), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(120, 200, 255), keyGlow = c(226, 185, 138), -- inferred equivalent call
		buttonTop = c(58, 58, 62), buttonBottom = c(30, 30, 33), -- inferred equivalent call
		accentTop = c(236, 204, 162), accentBottom = c(214, 170, 112), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(176, 181, 188), accent = c(226, 185, 138), -- inferred equivalent call
		text = c(245, 245, 242), hint = c(168, 170, 176), accentText = c(42, 26, 14), -- inferred equivalent call
		popupBg = c(28, 28, 31), popupLine = c(90, 92, 98), switchOff = c(26, 26, 29), badge = c(214, 170, 112), -- inferred equivalent call
		padCymbal = c(226, 185, 138), padDrum = c(58, 58, 62), padSnare = c(245, 245, 242), padKick = c(150, 154, 160), -- inferred equivalent call
		padAlt = c(201, 205, 210), padDark = c(28, 28, 31), padLight = c(245, 245, 242), -- inferred equivalent call
	},

	redmarble = {
		name = "Red marble bass",
		woodTop = c(92, 20, 26), woodBottom = c(52, 10, 14), openZone = c(30, 8, 10), -- inferred equivalent call
		nut = c(233, 199, 182), fret = c(214, 214, 218), inlay = c(242, 230, 224), -- inferred equivalent call
		stringPlain = c(242, 242, 242), stringWound = c(235, 235, 235), stringBass = c(240, 240, 240), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 190, 90), keyGlow = c(255, 112, 104), -- inferred equivalent call
		buttonTop = c(132, 22, 30), buttonBottom = c(74, 10, 16), -- inferred equivalent call
		accentTop = c(244, 214, 200), accentBottom = c(226, 175, 154), -- inferred equivalent call
		dangerTop = c(240, 110, 48), dangerBottom = c(190, 60, 20), -- inferred equivalent call
		outline = c(196, 22, 28), accent = c(233, 199, 182), -- inferred equivalent call
		text = c(251, 233, 228), hint = c(214, 160, 150), accentText = c(58, 5, 9), -- inferred equivalent call
		popupBg = c(31, 7, 9), popupLine = c(120, 20, 26), switchOff = c(26, 6, 8), badge = c(196, 22, 28), -- inferred equivalent call
		padCymbal = c(233, 199, 182), padDrum = c(74, 10, 16), padSnare = c(242, 238, 236), padKick = c(150, 100, 100), -- inferred equivalent call
		padAlt = c(196, 22, 28), padDark = c(31, 7, 9), padLight = c(251, 233, 228), -- inferred equivalent call
	},

	sk = {
		name = "SK Guitar pink and blue",
		woodTop = c(112, 70, 52), woodBottom = c(64, 38, 30), openZone = c(34, 22, 20), -- inferred equivalent call
		nut = c(240, 230, 224), fret = c(217, 220, 224), inlay = c(244, 182, 208), -- inferred equivalent call
		stringPlain = c(226, 230, 236), stringWound = c(210, 214, 220), stringBass = c(214, 218, 224), -- inferred equivalent call
		keyText = c(255, 244, 248), keyMuted = c(142, 216, 238), keyGlow = c(59, 179, 217), -- inferred equivalent call
		buttonTop = c(222, 112, 156), buttonBottom = c(176, 68, 111), -- inferred equivalent call
		accentTop = c(96, 206, 236), accentBottom = c(40, 150, 190), -- inferred equivalent call
		dangerTop = c(240, 96, 72), dangerBottom = c(176, 40, 32), -- inferred equivalent call
		outline = c(244, 182, 208), accent = c(59, 179, 217), -- inferred equivalent call
		text = c(255, 244, 248), hint = c(255, 214, 232), accentText = c(4, 36, 50), -- inferred equivalent call
		popupBg = c(43, 31, 56), popupLine = c(222, 112, 156), switchOff = c(33, 24, 44), badge = c(59, 179, 217), -- inferred equivalent call
		padCymbal = c(244, 182, 208), padDrum = c(60, 44, 76), padSnare = c(255, 244, 248), padKick = c(142, 216, 238), -- inferred equivalent call
		padAlt = c(59, 179, 217), padDark = c(43, 31, 56), padLight = c(255, 244, 248), -- inferred equivalent call
	},

	maytallica = {
		name = "Maytallica black and flames",
		woodTop = c(190, 122, 58), woodBottom = c(128, 72, 32), openZone = c(28, 20, 18), -- inferred equivalent call
		nut = c(38, 40, 40), fret = c(60, 42, 30), inlay = c(240, 112, 26), -- inferred equivalent call
		stringPlain = c(214, 218, 224), stringWound = c(207, 211, 218), stringBass = c(207, 211, 218), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(120, 200, 255), keyGlow = c(255, 150, 40), -- inferred equivalent call
		buttonTop = c(54, 48, 46), buttonBottom = c(18, 16, 16), -- inferred equivalent call
		accentTop = c(255, 176, 56), accentBottom = c(226, 84, 20), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(236, 110, 30), accent = c(255, 140, 36), -- inferred equivalent call
		text = c(255, 244, 232), hint = c(214, 170, 128), accentText = c(34, 12, 2), -- inferred equivalent call
		popupBg = c(18, 16, 16), popupLine = c(226, 100, 28), switchOff = c(26, 22, 22), badge = c(232, 100, 24), -- inferred equivalent call
		padCymbal = c(246, 188, 52), padDrum = c(36, 32, 32), padSnare = c(255, 244, 232), padKick = c(120, 110, 104), -- inferred equivalent call
		padAlt = c(232, 100, 24), padDark = c(18, 16, 16), padLight = c(255, 244, 232), -- inferred equivalent call
	},

	acoustic = {
		name = "GD Acoustic spruce and rosewood",
		woodTop = c(150, 104, 62), woodBottom = c(88, 54, 34), openZone = c(44, 28, 20), -- inferred equivalent call
		nut = c(244, 236, 214), fret = c(206, 202, 194), inlay = c(246, 238, 216), -- inferred equivalent call
		stringPlain = c(226, 220, 208), stringWound = c(206, 176, 112), stringBass = c(206, 180, 128), -- inferred equivalent call
		keyText = c(255, 250, 240), keyMuted = c(130, 204, 255), keyGlow = c(244, 196, 104), -- inferred equivalent call
		buttonTop = c(110, 74, 54), buttonBottom = c(64, 40, 30), -- inferred equivalent call
		accentTop = c(240, 200, 128), accentBottom = c(206, 152, 78), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(240, 228, 198), accent = c(232, 184, 100), -- inferred equivalent call
		text = c(255, 248, 234), hint = c(214, 190, 160), accentText = c(52, 30, 12), -- inferred equivalent call
		popupBg = c(40, 28, 22), popupLine = c(184, 150, 104), switchOff = c(34, 24, 20), badge = c(206, 152, 78), -- inferred equivalent call
		padCymbal = c(240, 200, 128), padDrum = c(76, 52, 40), padSnare = c(250, 242, 224), padKick = c(160, 130, 100), -- inferred equivalent call
		padAlt = c(206, 152, 78), padDark = c(40, 28, 22), padLight = c(255, 248, 234), -- inferred equivalent call
	},

	greedsoncustom = {
		name = "Greedson Custom black and gold",
		woodTop = c(88, 56, 44), woodBottom = c(46, 28, 22), openZone = c(22, 16, 14), -- inferred equivalent call
		nut = c(246, 240, 218), fret = c(228, 228, 232), inlay = c(240, 244, 246), -- inferred equivalent call
		stringPlain = c(226, 226, 230), stringWound = c(222, 196, 120), stringBass = c(216, 198, 150), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(120, 200, 255), keyGlow = c(240, 200, 100), -- inferred equivalent call
		buttonTop = c(52, 50, 48), buttonBottom = c(20, 20, 22), -- inferred equivalent call
		accentTop = c(242, 212, 132), accentBottom = c(202, 158, 66), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(214, 176, 92), accent = c(228, 188, 98), -- inferred equivalent call
		text = c(250, 246, 234), hint = c(200, 184, 148), accentText = c(34, 22, 6), -- inferred equivalent call
		popupBg = c(18, 18, 20), popupLine = c(184, 148, 74), switchOff = c(26, 26, 28), badge = c(214, 170, 82), -- inferred equivalent call
		padCymbal = c(235, 206, 118), padDrum = c(40, 40, 42), padSnare = c(250, 246, 232), padKick = c(122, 116, 106), -- inferred equivalent call
		padAlt = c(202, 158, 66), padDark = c(18, 18, 20), padLight = c(250, 246, 232), -- inferred equivalent call
	},

	greedsonjunior = {
		name = "Greedson Junior steel blue",
		woodTop = c(88, 56, 40), woodBottom = c(48, 30, 22), openZone = c(20, 16, 16), -- inferred equivalent call
		nut = c(237, 229, 199), fret = c(204, 204, 209), inlay = c(242, 242, 237), -- inferred equivalent call
		stringPlain = c(214, 216, 224), stringWound = c(196, 198, 206), stringBass = c(204, 206, 212), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(244, 198, 96), -- inferred equivalent call
		buttonTop = c(98, 142, 174), buttonBottom = c(52, 86, 116), -- inferred equivalent call
		accentTop = c(238, 202, 120), accentBottom = c(196, 146, 44), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(196, 208, 220), accent = c(224, 180, 84), -- inferred equivalent call
		text = c(240, 246, 252), hint = c(160, 184, 206), accentText = c(40, 26, 6), -- inferred equivalent call
		popupBg = c(18, 28, 40), popupLine = c(82, 125, 158), switchOff = c(20, 32, 46), badge = c(212, 166, 64), -- inferred equivalent call
		padCymbal = c(212, 166, 64), padDrum = c(40, 66, 92), padSnare = c(240, 246, 252), padKick = c(150, 170, 190), -- inferred equivalent call
		padAlt = c(82, 125, 158), padDark = c(18, 28, 40), padLight = c(240, 246, 252), -- inferred equivalent call
	},

	glendersupabass = {
		name = "Glender Supabass white and mint",
		woodTop = c(214, 168, 104), woodBottom = c(158, 114, 62), openZone = c(40, 30, 20), -- inferred equivalent call
		nut = c(239, 230, 204), fret = c(212, 215, 219), inlay = c(30, 30, 32), -- inferred equivalent call
		stringPlain = c(214, 218, 224), stringWound = c(206, 210, 216), stringBass = c(210, 214, 220), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(150, 220, 186), -- inferred equivalent call
		buttonTop = c(92, 120, 106), buttonBottom = c(50, 72, 62), -- inferred equivalent call
		accentTop = c(208, 240, 224), accentBottom = c(150, 206, 178), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(238, 234, 224), accent = c(170, 222, 196), -- inferred equivalent call
		text = c(246, 248, 244), hint = c(190, 206, 198), accentText = c(14, 40, 30), -- inferred equivalent call
		popupBg = c(30, 38, 36), popupLine = c(191, 224, 205), switchOff = c(26, 34, 32), badge = c(150, 206, 178), -- inferred equivalent call
		padCymbal = c(191, 224, 205), padDrum = c(56, 72, 66), padSnare = c(246, 246, 240), padKick = c(170, 176, 172), -- inferred equivalent call
		padAlt = c(214, 168, 104), padDark = c(30, 38, 36), padLight = c(250, 250, 246), -- inferred equivalent call
	},

	greedfromhell = {
		name = "Greed from Hell electric blue",
		woodTop = c(70, 44, 40), woodBottom = c(36, 22, 22), openZone = c(14, 12, 14), -- inferred equivalent call
		nut = c(236, 236, 226), fret = c(210, 214, 220), inlay = c(236, 236, 230), -- inferred equivalent call
		stringPlain = c(220, 224, 232), stringWound = c(200, 206, 216), stringBass = c(208, 212, 222), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(120, 190, 255), -- inferred equivalent call
		buttonTop = c(56, 124, 216), buttonBottom = c(22, 60, 130), -- inferred equivalent call
		accentTop = c(214, 236, 255), accentBottom = c(110, 176, 240), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(150, 200, 255), accent = c(150, 204, 255), -- inferred equivalent call
		text = c(238, 246, 255), hint = c(150, 176, 208), accentText = c(6, 20, 44), -- inferred equivalent call
		popupBg = c(10, 14, 24), popupLine = c(52, 120, 210), switchOff = c(14, 20, 34), badge = c(70, 150, 240), -- inferred equivalent call
		padCymbal = c(170, 214, 255), padDrum = c(24, 40, 72), padSnare = c(238, 246, 255), padKick = c(120, 140, 170), -- inferred equivalent call
		padAlt = c(56, 124, 216), padDark = c(10, 14, 24), padLight = c(238, 246, 255), -- inferred equivalent call
	},

	hellkitty = {
		name = "Hell Kitty pink and blood red",
		woodTop = c(206, 150, 98), woodBottom = c(142, 92, 56), openZone = c(36, 16, 24), -- inferred equivalent call
		nut = c(236, 228, 208), fret = c(205, 205, 210), inlay = c(200, 30, 42), -- inferred equivalent call
		stringPlain = c(226, 226, 232), stringWound = c(206, 206, 212), stringBass = c(214, 214, 220), -- inferred equivalent call
		keyText = c(255, 244, 248), keyMuted = c(120, 200, 255), keyGlow = c(255, 150, 190), -- inferred equivalent call
		buttonTop = c(92, 32, 58), buttonBottom = c(48, 14, 30), -- inferred equivalent call
		accentTop = c(255, 198, 218), accentBottom = c(240, 140, 176), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(240, 160, 186), accent = c(246, 150, 184), -- inferred equivalent call
		text = c(255, 244, 248), hint = c(240, 178, 202), accentText = c(72, 8, 30), -- inferred equivalent call
		popupBg = c(26, 10, 18), popupLine = c(240, 130, 168), switchOff = c(34, 14, 24), badge = c(200, 30, 60), -- inferred equivalent call
		padCymbal = c(240, 160, 186), padDrum = c(56, 22, 38), padSnare = c(255, 244, 246), padKick = c(204, 118, 146), -- inferred equivalent call
		padAlt = c(196, 31, 44), padDark = c(26, 10, 18), padLight = c(255, 244, 246), -- inferred equivalent call
	},

	mahtang = {
		name = "Mahtang turquoise",
		woodTop = c(102, 60, 46), woodBottom = c(58, 32, 26), openZone = c(22, 12, 10), -- inferred equivalent call
		nut = c(240, 232, 210), fret = c(214, 214, 220), inlay = c(240, 236, 220), -- inferred equivalent call
		stringPlain = c(220, 222, 228), stringWound = c(200, 202, 210), stringBass = c(208, 210, 216), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(120, 214, 240), -- inferred equivalent call
		buttonTop = c(40, 106, 136), buttonBottom = c(20, 62, 86), -- inferred equivalent call
		accentTop = c(206, 240, 250), accentBottom = c(122, 200, 228), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(160, 218, 240), accent = c(134, 208, 234), -- inferred equivalent call
		text = c(240, 248, 252), hint = c(150, 192, 208), accentText = c(6, 32, 46), -- inferred equivalent call
		popupBg = c(16, 28, 34), popupLine = c(70, 150, 180), switchOff = c(20, 34, 42), badge = c(206, 142, 58), -- inferred equivalent call
		padCymbal = c(160, 218, 240), padDrum = c(30, 66, 84), padSnare = c(240, 248, 252), padKick = c(150, 176, 190), -- inferred equivalent call
		padAlt = c(206, 142, 58), padDark = c(16, 28, 34), padLight = c(240, 248, 252), -- inferred equivalent call
	},

	exp = {
		name = "EXP white and black",
		woodTop = c(86, 50, 42), woodBottom = c(46, 28, 24), openZone = c(16, 12, 12), -- inferred equivalent call
		nut = c(238, 232, 214), fret = c(214, 214, 220), inlay = c(240, 236, 220), -- inferred equivalent call
		stringPlain = c(220, 222, 228), stringWound = c(200, 202, 210), stringBass = c(208, 210, 216), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(244, 208, 100), -- inferred equivalent call
		buttonTop = c(72, 72, 78), buttonBottom = c(34, 34, 38), -- inferred equivalent call
		accentTop = c(255, 255, 252), accentBottom = c(222, 222, 218), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(232, 232, 228), accent = c(240, 240, 236), -- inferred equivalent call
		text = c(246, 246, 244), hint = c(170, 170, 176), accentText = c(20, 20, 22), -- inferred equivalent call
		popupBg = c(18, 18, 20), popupLine = c(116, 116, 122), switchOff = c(26, 26, 28), badge = c(228, 186, 68), -- inferred equivalent call
		padCymbal = c(228, 186, 68), padDrum = c(44, 44, 48), padSnare = c(246, 246, 242), padKick = c(130, 130, 136), -- inferred equivalent call
		padAlt = c(200, 160, 50), padDark = c(18, 18, 20), padLight = c(246, 246, 242), -- inferred equivalent call
	},

	greedsonflyingv = {
		name = "Greedson Flying V ivory",
		woodTop = c(90, 52, 42), woodBottom = c(48, 28, 24), openZone = c(18, 12, 10), -- inferred equivalent call
		nut = c(240, 232, 210), fret = c(214, 214, 220), inlay = c(240, 236, 220), -- inferred equivalent call
		stringPlain = c(220, 222, 228), stringWound = c(200, 202, 210), stringBass = c(208, 210, 216), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(244, 230, 176), -- inferred equivalent call
		buttonTop = c(96, 88, 72), buttonBottom = c(52, 46, 36), -- inferred equivalent call
		accentTop = c(254, 248, 230), accentBottom = c(226, 214, 180), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(236, 228, 204), accent = c(240, 230, 200), -- inferred equivalent call
		text = c(250, 246, 234), hint = c(190, 180, 156), accentText = c(40, 32, 14), -- inferred equivalent call
		popupBg = c(24, 22, 18), popupLine = c(150, 138, 110), switchOff = c(30, 28, 22), badge = c(206, 190, 140), -- inferred equivalent call
		padCymbal = c(236, 228, 204), padDrum = c(60, 54, 42), padSnare = c(252, 248, 236), padKick = c(160, 150, 130), -- inferred equivalent call
		padAlt = c(190, 176, 132), padDark = c(24, 22, 18), padLight = c(252, 248, 236), -- inferred equivalent call
	},

	glenderranchero = {
		name = "Glender Ranchero butterscotch",
		woodTop = c(216, 172, 106), woodBottom = c(158, 114, 62), openZone = c(40, 30, 20), -- inferred equivalent call
		nut = c(236, 226, 200), fret = c(207, 207, 202), inlay = c(24, 24, 26), -- inferred equivalent call
		stringPlain = c(220, 222, 228), stringWound = c(200, 202, 210), stringBass = c(208, 210, 216), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(120, 200, 255), keyGlow = c(244, 200, 110), -- inferred equivalent call
		buttonTop = c(92, 72, 50), buttonBottom = c(48, 36, 24), -- inferred equivalent call
		accentTop = c(244, 208, 138), accentBottom = c(211, 154, 69), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(220, 176, 104), accent = c(226, 172, 84), -- inferred equivalent call
		text = c(252, 246, 232), hint = c(210, 186, 150), accentText = c(44, 26, 6), -- inferred equivalent call
		popupBg = c(30, 24, 18), popupLine = c(168, 124, 66), switchOff = c(28, 22, 16), badge = c(211, 154, 69), -- inferred equivalent call
		padCymbal = c(226, 180, 96), padDrum = c(66, 52, 38), padSnare = c(250, 244, 228), padKick = c(160, 140, 110), -- inferred equivalent call
		padAlt = c(211, 154, 69), padDark = c(30, 24, 18), padLight = c(252, 246, 232), -- inferred equivalent call
	},

	greedsondevil = {
		name = "Greedson Devil cherry",
		woodTop = c(60, 34, 26), woodBottom = c(30, 16, 12), openZone = c(16, 8, 8), -- inferred equivalent call
		nut = c(236, 228, 206), fret = c(210, 212, 216), inlay = c(239, 233, 219), -- inferred equivalent call
		stringPlain = c(220, 222, 228), stringWound = c(200, 204, 212), stringBass = c(208, 212, 218), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(255, 120, 110), -- inferred equivalent call
		buttonTop = c(126, 30, 34), buttonBottom = c(70, 14, 18), -- inferred equivalent call
		accentTop = c(248, 240, 222), accentBottom = c(222, 206, 176), -- inferred equivalent call
		dangerTop = c(240, 110, 48), dangerBottom = c(190, 60, 20), -- inferred equivalent call
		outline = c(232, 224, 204), accent = c(238, 228, 202), -- inferred equivalent call
		text = c(252, 240, 236), hint = c(210, 164, 156), accentText = c(44, 10, 10), -- inferred equivalent call
		popupBg = c(26, 8, 10), popupLine = c(150, 40, 44), switchOff = c(22, 8, 10), badge = c(200, 40, 48), -- inferred equivalent call
		padCymbal = c(232, 222, 196), padDrum = c(66, 16, 20), padSnare = c(246, 240, 232), padKick = c(160, 110, 106), -- inferred equivalent call
		padAlt = c(200, 40, 48), padDark = c(26, 8, 10), padLight = c(252, 240, 236), -- inferred equivalent call
	},

	glendercoastline = {
		name = "Glender Coastline sonic blue",
		woodTop = c(84, 50, 36), woodBottom = c(44, 26, 18), openZone = c(18, 12, 10), -- inferred equivalent call
		nut = c(239, 230, 207), fret = c(207, 207, 202), inlay = c(239, 233, 219), -- inferred equivalent call
		stringPlain = c(220, 222, 228), stringWound = c(200, 204, 212), stringBass = c(208, 212, 218), -- inferred equivalent call
		keyText = c(255, 255, 255), keyMuted = c(255, 196, 120), keyGlow = c(160, 222, 232), -- inferred equivalent call
		buttonTop = c(52, 96, 108), buttonBottom = c(26, 54, 64), -- inferred equivalent call
		accentTop = c(200, 238, 244), accentBottom = c(127, 191, 203), -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = c(150, 210, 222), accent = c(148, 208, 220), -- inferred equivalent call
		text = c(240, 250, 252), hint = c(160, 196, 204), accentText = c(8, 36, 44), -- inferred equivalent call
		popupBg = c(16, 28, 32), popupLine = c(90, 156, 170), switchOff = c(18, 32, 38), badge = c(176, 108, 48), -- inferred equivalent call
		padCymbal = c(150, 210, 222), padDrum = c(34, 62, 72), padSnare = c(240, 250, 252), padKick = c(150, 176, 184), -- inferred equivalent call
		padAlt = c(176, 108, 48), padDark = c(16, 28, 32), padLight = c(240, 250, 252), -- inferred equivalent call
	},
}

local VB_Phin = game:GetService("ReplicatedStorage"):FindFirstChild("VB_Phin")
local phinTheme = VB_Phin and VB_Phin:FindFirstChild("PhinTheme")
local success, result = pcall(function() return phinTheme and require(phinTheme).Palette end)
if success and result then
	local function lighter(p, alpha) -- 2 equivalent calls inferred from this helper
		return p:Lerp(Color3.new(1, 1, 1), alpha)
	end
	local function darker(panelDeep, alpha) -- 1 equivalent call inferred from this helper
		return panelDeep:Lerp(Color3.new(0, 0, 0), alpha)
	end
	Theme.SKINS.phin = {
		name = "Phin",
		woodTop = result.Panel, woodBottom = result.PanelDeep, openZone = darker(result.PanelDeep, 0.35), -- inferred equivalent call
		nut = result.Cream, fret = result.Chrome, inlay = result.Cream,
		stringPlain = result.Chrome, stringWound = result.Chrome, stringBass = result.Chrome,
		keyText = result.Text, keyMuted = Color3.fromRGB(120, 200, 255), keyGlow = result.Cream,
		buttonTop = lighter(result.Panel, 0.08), buttonBottom = result.Pressed, -- inferred equivalent call
		accentTop = lighter(result.Cream, 0.15), accentBottom = result.Cream, -- inferred equivalent call
		dangerTop = c(226, 78, 70), dangerBottom = c(158, 34, 34), -- inferred equivalent call
		outline = result.Cream, accent = result.Cream,
		text = result.Text, hint = result.TextMuted, accentText = result.SelectedText,
		popupBg = result.PanelDeep, popupLine = result.Cream, switchOff = result.Pressed, badge = result.Cream,
		padCymbal = result.Cream, padDrum = result.Panel, padSnare = result.Text, padKick = result.Wood,
		padAlt = result.Chrome, padDark = result.PanelDeep, padLight = result.Text,
	}
end

Theme.RING = {
	on = {
		top = c(74, 214, 128), bottom = c(40, 168, 90), outline = c(155, 240, 184), glow = c(54, 194, 107), -- inferred equivalent call
		text = c(6, 42, 22), track = c(24, 120, 62), trackLine = c(155, 240, 184), knob = c(255, 255, 255), -- inferred equivalent call
	}, off = {
		top = c(88, 96, 108), bottom = c(66, 72, 82), outline = c(140, 147, 156), -- inferred equivalent call
		text = c(236, 238, 242), track = c(40, 45, 52), trackLine = c(140, 147, 156), knob = c(160, 166, 174), -- inferred equivalent call
	},
}

Theme.forShopSkin = {
	guitar_sk = "sk",
	guitar_phin = "phin",
	guitar_maytallica = "maytallica",
	guitar_gd_acoustic = "acoustic",
	guitar_greed_from_hell = "greedfromhell",
	guitar_greedson_custom = "greedsoncustom",
	guitar_greedson_junior = "greedsonjunior",
	bass_glender_supabass = "glendersupabass",
	guitar_hell_kitty = "hellkitty",
	guitar_mahtang = "mahtang",
	guitar_exp = "exp",
	guitar_greedson_flying_v = "greedsonflyingv",
	guitar_glender_ranchero = "glenderranchero",
	guitar_greedson_devil = "greedsondevil",
	guitar_glender_coastline = "glendercoastline",
	acoustic_greed_parlor = "acoustic",
}

local success2, result2 = pcall(function()
	local VB_SkinCatalog = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_SkinCatalog", 10))
	local squier = Theme.SKINS.squier
	local function lighter(p, alpha) -- 3 equivalent calls inferred from this helper
		return p:Lerp(Color3.new(1, 1, 1), alpha)
	end
	local function darker(p, alpha) -- 2 equivalent calls inferred from this helper
		return p:Lerp(Color3.new(0, 0, 0), alpha)
	end
	local function lin(p) -- 3 equivalent calls inferred from this helper
		return p <= 0.04045 and p / 12.92 or ((p + 0.055) / 1.055) ^ 2.4
	end
	local function lum(data) -- 2 equivalent calls inferred from this helper
		return 0.2126 * lin(data.R) + 0.7152 * lin(data.G) + 0.0722 * lin(data.B) -- inferred equivalent call
	end
	local function contrast(data, data2) -- 5 equivalent calls inferred from this helper
		local v = lum(data) -- inferred equivalent call
		local v2 = lum(data2) -- inferred equivalent call
		if v < v2 then v2, v = v, v2 end
		return (v + 0.05) / (v2 + 0.05)
	end

	local function readable(p, popupBg, p2)
		local hue, saturation, value = p:ToHSV()
		local v = p
		for _ = 1, 24 do
			if p2 <= contrast(v, popupBg) then -- inferred equivalent call
				break
			end

			if value < 1 then
				value = math.min(1, value + 0.05)
			else
				saturation = math.max(0, saturation - 0.05)
			end
			v = Color3.fromHSV(hue, saturation, value)
		end
		return v
	end
	local function hsv(hue, value, value2): Color3 -- 8 equivalent calls inferred from this helper
		return Color3.fromHSV(hue, math.clamp(value, 0, 1), ((math.clamp)(value2, 0, 1)))
	end
	local function pickText(p, p2, p3)
		local v = darker(p3, 0.9) -- inferred equivalent call
		local color = Color3.fromRGB(255, 255, 255)
		local v2 = math.min(contrast(v, p), contrast(v, p2)) -- inferred equivalent call
		local v3 = math.min(contrast(color, p), contrast(color, p2)) -- inferred equivalent call
		return v3 <= v2 and v or color
	end

	function Theme.makeVariantLook(name, p, p2, p3)
		local v = p2 or squier
		local hue, saturation = p:ToHSV()
		local clone = table.clone(v)
		clone.name = name
		if p3 == "bass" or p3 == "guitar" then
			local v2 = math.clamp(saturation, 0, 0.85)

			local clamped = 1
			local _, _, value = p:ToHSV()
			if value < 0.42 and (saturation < 0.25 or value < 0.16) then
				clamped = math.clamp(value * 1.6, 0.24, 0.7)
				v2 = saturation < 0.25 and v2 * 0.5 or v2
			end
			local woodTop = hsv(hue, v2 * 0.9, clamped * 0.4) -- inferred equivalent call
			local woodBottom = hsv(hue, v2 * 0.9, clamped * 0.23) -- inferred equivalent call
			local openZone = hsv(hue, v2 * 0.9, clamped * 0.12) -- inferred equivalent call
			clone.woodTop = woodTop
			clone.woodBottom = woodBottom
			clone.openZone = openZone
			clone.buttonTop, clone.buttonBottom = hsv(hue, v2, clamped * 0.56), hsv(hue, v2, clamped * 0.3) -- inferred equivalent call
			local v3 = v2 * 0.9
			local v4 = if clamped < 1 then 0.075 else 0.12
			local popupBg2 = hsv(hue, v3, v4) -- inferred equivalent call
			local v5 = if clamped < 1 then 0.34 else 0.46
			local popupLine = hsv(hue, v2, v5) -- inferred equivalent call
			local v6 = v2 * 0.9
			local v7 = if clamped < 1 then 0.06 else 0.1
			local switchOff = hsv(hue, v6, v7) -- inferred equivalent call
			clone.popupBg = popupBg2
			clone.popupLine = popupLine
			clone.switchOff = switchOff
			local color = Color3.fromHSV(hue, 0.07, 0.98)

			local v8 = math.min(0.4, v2)
			local color2 = Color3.fromHSV(hue, math.clamp(v8, 0, 1), 0.84)

			clone.text = color
			clone.hint = color2
			local v9 = math.max(v2, 0.55) * (if saturation < 0.15 then 0 else 1)
			local v10 = readable(Color3.fromHSV(hue, math.clamp(v9, 0, 1), 0.85), clone.popupBg, 4.5)
			local keyGlow = lighter(v10, 0.12) -- inferred equivalent call
			clone.outline = v10
			clone.keyGlow = keyGlow
			local v11 = v2 * 0.18
			local color3 = Color3.fromHSV(hue, math.clamp(v11, 0, 1), 0.98)

			local v12 = v2 * 0.4
			local color4 = Color3.fromHSV(hue, math.clamp(v12, 0, 1), 0.86)

			local v13 = v2 * 0.28
			local color5 = Color3.fromHSV(hue, math.clamp(v13, 0, 1), 0.93)

			clone.accentTop = color3
			clone.accentBottom = color4
			clone.accent = color5
			clone.accentText = pickText(clone.accentTop, clone.accentBottom, hsv(hue, math.max(v2, 0.5), 0.5))
			clone.badge = v10
			local v14 = hue < 0.08 or hue > 0.93
			if v14 then
				clone.dangerTop, clone.dangerBottom = Color3.fromRGB(240, 110, 48), Color3.fromRGB(190, 60, 20)
			else
				clone.dangerTop, clone.dangerBottom = Color3.fromRGB(226, 78, 70), Color3.fromRGB(158, 34, 34)
			end
			local accent = clone.accent
			local buttonBottom = clone.buttonBottom
			local color6 = Color3.fromHSV(hue, 0.05, 0.96)

			clone.padCymbal = accent
			clone.padDrum = buttonBottom
			clone.padSnare = color6
			local v15 = v2 * 0.3
			local color7 = Color3.fromHSV(hue, math.clamp(v15, 0, 1), 0.62)

			local popupBg = clone.popupBg
			local text = clone.text
			clone.padKick = color7
			clone.padAlt = v10
			clone.padDark = popupBg
			clone.padLight = text
			return clone
		else
			clone.popupBg = v.popupBg:Lerp(Color3.fromHSV(hue, math.clamp(saturation, 0, 1), 0.28), 0.16)
			local v2 = readable(p, clone.popupBg, 4.5)
			local accentTop = lighter(v2, 0.14) -- inferred equivalent call
			local v3 = darker(v2, 0.14) -- inferred equivalent call
			local lerped = v.buttonTop:Lerp(Color3.fromHSV(hue, math.clamp(saturation, 0, 1), 0.5), 0.22)
			local lerped2 = v.buttonBottom:Lerp(Color3.fromHSV(hue, math.clamp(saturation, 0, 1), 0.28), 0.22)
			clone.buttonTop = lerped
			clone.buttonBottom = lerped2
			clone.accentTop = accentTop
			clone.accentBottom = v3
			clone.accent = v2
			clone.accentText = pickText(accentTop, v3, p)
			clone.outline = v2
			clone.keyGlow = lighter(v2, 0.1) -- inferred equivalent call
			clone.badge = v3
			clone.popupLine = v.popupLine:Lerp(v2, 0.45)
			clone.padCymbal = v2
			clone.padDrum = v.padDrum:Lerp(p, 0.2)
			clone.padAlt = v3
			return clone
		end
	end
	Theme.contrast = contrast
	for _, v in ipairs(VB_SkinCatalog.list()) do
		local paint = v.Paint or {}
		local v2 = v.FamilyColor
			or paint.Body_Top and paint.Body_Top.Color
			or paint.Body and paint.Body.Color
			or paint.Body_G and paint.Body_G.Color
		if v.SkinId == "guitar_westwood_dn" or v.SkinId == "bass_westwood_dn" then
			v2 = Color3.fromRGB(170, 24, 32)
		end
		if v2 then
			local v3 = "variant_" .. v.SkinId
			local v4 = v.LookBase and Theme.SKINS[Theme.forShopSkin[v.LookBase] or ""]
				or v.InstrumentType == "bass" and Theme.SKINS.redmarble
				or squier
			Theme.SKINS[v3] = Theme.makeVariantLook(
				(VB_SkinCatalog.FAMILIES[v.Family] and VB_SkinCatalog.FAMILIES[v.Family].Title or "Variant")
					.. " "
					.. v.DisplayName,
				v2,
				v4,
				v.InstrumentType
			)
			Theme.forShopSkin[v.SkinId] = v3
		end
	end
end)
if not success2 then warn("[VB] color variant looks failed: " .. tostring(result2)) end

Theme.DEFAULT_FOR = {
	guitar = "squier",
	bass = "redmarble",
}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_SkinCatalog = require(ReplicatedStorage.VB_SkinCatalog)
local VB_SkinModels = ReplicatedStorage:FindFirstChild("VB_SkinModels")
local function part(child, childName) -- 10 equivalent calls inferred from this helper
	local part2 = child and child:FindFirstChild(childName, true)
	return part2 and part2:IsA("BasePart") and part2 or nil
end
for _, v in ipairs(VB_SkinCatalog.list()) do
	if v.InstrumentType == "guitar" or v.InstrumentType == "bass" then
		local child = VB_SkinModels
			and VB_SkinModels:FindFirstChild(
				v.InstrumentType == "bass" and "Bass"
					or v.Model == "PhinModel" and "Phin"
					or v.Instrument == "banjo" and "Banjo"
					or "Guitar"
			)
		local child2 = child and v.Model and child:FindFirstChild(v.Model)
		local v2 = part(child2, "Fretboard") or part(child2, "Fretboard_Dark") -- inferred equivalent call
		local v3 = part(child2, "Body") or part(child2, "Body_G") -- inferred equivalent call

		local v4 = Theme.forShopSkin[v.SkinId]
		if not v4 and v3 and Theme.makeVariantLook then
			v4 = "model_" .. v.SkinId
			Theme.SKINS[v4] = Theme.makeVariantLook(v.DisplayName, v3.Color, Theme.SKINS.squier, v.InstrumentType)
			Theme.forShopSkin[v.SkinId] = v4
		end
		if v4 then
			local clone = table.clone(Theme.SKINS[v4])
			Theme.SKINS[v4] = clone
			local paint = v.Paint or {}
			local function col(key, p, p2) -- 3 equivalent calls inferred from this helper
				return paint[key] and paint[key].Color or p and p.Color or p2
			end
			if v2 then
				local color = paint.Fretboard and paint.Fretboard.Color or v2:GetAttribute("VB_WoodColor") or v2.Color
				clone.woodTop = color:Lerp(Color3.new(1, 1, 1), 0.045)
				clone.woodBottom = color:Lerp(Color3.new(), 0.12)
				clone.openZone = color:Lerp(Color3.new(), 0.35)
				clone.fret = col("Frets", part(child2, "Frets"), clone.fret) -- inferred equivalent call
				clone.nut = col("Nut", part(child2, "Nut"), clone.nut) -- inferred equivalent call
				local v5 = part(child2, "Inlay") -- inferred equivalent call
					or part(child2, "Inlay_Red") -- inferred equivalent call
					or part(child2, "Inlay_Pearl") -- inferred equivalent call
					or part(child2, "Inlay_Blue") -- inferred equivalent call
				clone.inlay = col("Inlay", v5, clone.inlay) -- inferred equivalent call
				clone.neckModel = child2
			elseif v.Family then
				local squier = Theme.SKINS.squier
				local woodTop = squier.woodTop
				local woodBottom = squier.woodBottom
				local openZone = squier.openZone
				clone.woodTop = woodTop
				clone.woodBottom = woodBottom
				clone.openZone = openZone
				clone.fret, clone.nut, clone.inlay = squier.fret, squier.nut, squier.inlay
			end
		end
	end
end

local lastId = "squier"
local v = Theme.SKINS.squier
local callbacks = {}

local function resolveId(key, key2) -- 1 equivalent call inferred from this helper
	if key and Theme.forShopSkin[key] then
		return Theme.forShopSkin[key]
	elseif key and key ~= "auto" and Theme.SKINS[key] then
		return key
	end
	return Theme.DEFAULT_FOR[key2] or "squier"
end

function Theme.skin()
	return v
end
function Theme.skinId()
	return lastId
end

function Theme.use(p, p2): boolean
	local id = resolveId(p, p2) -- inferred equivalent call
	if id == lastId then return false end
	local skin = Theme.SKINS[id]
	lastId = id
	v = skin
	for _, callback in ipairs(callbacks) do
		local success3, result3 = pcall(callback, v)
		if not success3 then warn("[VB] Theme repaint failed: " .. tostring(result3)) end
	end
	return true
end

function Theme.bind(callback)
	callbacks[#callbacks + 1] = callback
	local success3, result3 = pcall(callback, v)
	if not success3 then warn("[VB] Theme paint failed: " .. tostring(result3)) end
end

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local VB_SkinModels2 = ReplicatedStorage2:WaitForChild("VB_SkinModels")
local VB_SkinCatalog2 = require(ReplicatedStorage2.VB_SkinCatalog)
local v2 = {}
local v3 = {}
for _, v4 in ipairs(VB_SkinCatalog2.list()) do
	v2[v4.SkinId] = v4
	if v4.Model and not (v4.LookBase or v3[v4.Model]) then v3[v4.Model] = v4 end
end
local object = setmetatable({}, { __mode = "k" })
local count = 0
local function part2(instance, ...)
	if not instance then return nil end
	for _, childName in ipairs({ ... }) do
		local part3 = instance:FindFirstChild(childName, true)
		if part3 and part3:IsA("BasePart") then return part3 end
	end
end
local function textured(part3) -- 4 equivalent calls inferred from this helper
	if not part3 then return false end
	local surfaceAppearance = part3:FindFirstChildOfClass("SurfaceAppearance")
	return part3:IsA("MeshPart") and part3.TextureID ~= ""
		or surfaceAppearance and (surfaceAppearance.ColorMapContent.Uri or "") ~= ""
end
local function mesh(part3) -- 13 equivalent calls inferred from this helper
	return part3 and part3:IsA("MeshPart") and part3.MeshId or nil
end
local function boardOf(instance) -- 4 equivalent calls inferred from this helper
	return part2(instance, "Fretboard", "Fretboard_Dark")
end
local function bodyOf(instance) -- 4 equivalent calls inferred from this helper
	return part2(instance, "Body_Top", "Body", "Body_G", "Body_Blue", "Body_Pink", "Body_L", "Body_R")
end
local function modelFor(instance, key, VB_SkinId)
	local v4 = boardOf(instance) -- inferred equivalent call
	local v5 = bodyOf(instance) -- inferred equivalent call

	local v6 = v2[VB_SkinId]
	local child = VB_SkinModels2:FindFirstChild(
		key == "bass" and "Bass"
			or v6 and v6.Model == "PhinModel" and "Phin"
			or v6 and v6.Instrument == "banjo" and "Banjo"
			or "Guitar"
	)
	local child2 = child and v6 and v6.Model and child:FindFirstChild(v6.Model)

	if
		child2
		and (
			mesh(v4) and mesh(boardOf(child2)) == mesh(v4) -- inferred equivalent call
			or not v4 and mesh(v5) and mesh(bodyOf(child2)) == mesh(v5) -- inferred equivalent call
		)
	then
		return child2
	end
	for _, v7 in ipairs(child and child:GetChildren() or {}) do
		if mesh(v4) and mesh(boardOf(v7)) == mesh(v4) then -- inferred equivalent call
			return v7
		elseif not v4 then
			if mesh(v5) and mesh(bodyOf(v7)) == mesh(v5) then -- inferred equivalent call
				return v7
			end
		end
	end

	return nil
end
function Theme.fromTool(instance, key)
	local VB_SkinId = instance:GetAttribute("VB_SkinId")
	local neckModel = modelFor(instance, key, VB_SkinId)
	local v4 = v2[VB_SkinId]
	local v5 = neckModel and v4 and v4.Model == neckModel.Name and v4 or neckModel and v3[neckModel.Name]
	local v6 = v5 and Theme.forShopSkin[v5.SkinId]
	local squier = Theme.SKINS[v6 or Theme.DEFAULT_FOR[key] or "squier"] or Theme.SKINS.squier
	local v7 = bodyOf(instance) -- inferred equivalent call
	local v8 = boardOf(instance) -- inferred equivalent call

	local joined = { tostring(VB_SkinId), tostring(neckModel) }
	for _, descendant in ipairs(instance:GetDescendants()) do
		if
			descendant:IsA("BasePart")
			and (
				descendant.Name:find("Body") == 1
				or descendant.Name:find("Fret") == 1
				or descendant.Name:find("Inlay") == 1
				or descendant.Name == "Strings"
				or descendant.Name == "Nut"
			)
		then
			table.insert(
				joined,
				descendant.Name
					.. tostring(descendant.Color)
					.. tostring(mesh(descendant)) -- inferred equivalent call
					.. (descendant:IsA("MeshPart") and descendant.TextureID or "")
			)
		elseif descendant:IsA("SurfaceAppearance") then
			table.insert(joined, descendant.ColorMapContent.Uri or "")
		end
	end
	joined = table.concat(joined, "|")
	local v9 = object[instance]
	if v9 and v9.signature == joined then return v9.id end
	local colors = v7 and not textured(v7) and Theme.makeVariantLook(instance.Name, v7.Color, squier, key) -- inferred equivalent call
		or table.clone(squier)

	local VB_WoodColor = v8 and (textured(v8) and v8:GetAttribute("VB_WoodColor") or not textured(v8) and v8.Color) -- inferred equivalent call
		or nil
	if VB_WoodColor then
		colors.woodTop = VB_WoodColor:Lerp(Color3.new(1, 1, 1), 0.035)
		colors.woodBottom = VB_WoodColor:Lerp(Color3.new(), 0.08)
		colors.openZone = VB_WoodColor:Lerp(Color3.new(), 0.3)
	elseif neckModel and neckModel.Name == "SK_Guitar" then
		colors.woodTop = c(112, 70, 52) -- inferred equivalent call
		colors.woodBottom = c(64, 38, 30) -- inferred equivalent call
		colors.openZone = c(34, 22, 20) -- inferred equivalent call
		colors.nut = c(240, 230, 224) -- inferred equivalent call
		colors.fret = c(217, 220, 224) -- inferred equivalent call
		colors.inlay = c(244, 182, 208) -- inferred equivalent call
		colors.stringPlain = c(226, 230, 236) -- inferred equivalent call
		colors.stringWound = c(210, 214, 220) -- inferred equivalent call
		colors.stringBass = c(214, 218, 224) -- inferred equivalent call
	end
	local v10 = {
		fret = { "Frets", "Frets_G", "Frets_B" },
		nut = { "Nut", "Nut_G", "Nut_B" },
		inlay = { "Inlay", "Inlay_Red", "Inlay_Pearl", "Inlay_Blue", "Inlay_Pink" },
		stringPlain = { "Strings", "Strings_G", "Strings_B" },
		stringWound = { "Strings", "Strings_G", "Strings_B" },
		stringBass = { "Strings", "Strings_G", "Strings_B" },
	}
	for k, list in pairs(v10) do
		local v11 = part2(instance, table.unpack(list))
		if v11 and not textured(v11) then -- inferred equivalent call
			colors[k] = v11.Color
		end
	end
	colors.neckModel = neckModel
	colors.sourceModelName = neckModel and neckModel.Name or nil
	colors.sourceBodyColor = v7 and v7.Color or nil
	count += 1
	local id = "equipped_material_" .. count
	Theme.SKINS[id] = colors
	object[instance] = { id = id, signature = joined }
	return id
end

return Theme