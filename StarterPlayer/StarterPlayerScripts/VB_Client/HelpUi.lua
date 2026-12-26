local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))

local HelpUi = {}

local v = {
	{
		tab = "Play",
		text = table.concat({
			"<b>1. Hold the guitar</b>",
			"Pick the Guitar from your hotbar (press 1 or tap it). The guitar neck appears at the bottom of the screen. While you hold it, the hotbar and the chat are hidden, and your keyboard plays notes instead of walking.",
			"",
			"<b>2. Read the neck</b>",
			"The neck is a real guitar. Each of the 6 rows is a string: the thin e string is at the top and the thick E string is at the bottom. The left column is the open string (nothing pressed). Every spot to the right is one fret higher, up to fret 12. Each spot shows the key that plays it.",
			"",
			"<b>3. Play a note</b>",
			"Press a key on your keyboard, or click / tap a spot on the neck. The string flashes when it plays. Try the bottom row: z x c v b n m plays the thick E string, going up one fret at a time.",
			"",
			"<b>4. Strum a chord</b>",
			"Press keys quickly one after another, from the thick string to the thin string. Try a power chord: press z, then d, then e (open E string, A string fret 2, D string fret 2).",
			"",
			"<b>5. The symbol keys</b>",
			"The top two rows (the symbols, and the capital letters) are the thin strings. Type them like normal typing: hold Shift and press the key. Shift + 1 is the first fret of the thin e string, and Shift + q is the open B string.",
			"",
			"<b>6. Add style</b>",
			"Hold SPACE for palm mute, ALT for a pinch harmonic, CTRL for vibrato. Press CAPS LOCK to jump an octave up. Bend the string you just played with the ARROW keys. See the KEYS page.",
			"",
			"<b>7. Change the sound</b>",
			"TONE picks the guitar sound (clean or chorus clean), PEDALS adds effects (drag the knobs), TUNING changes the tuning, and the gear button has this help, the capo, the volume and the size (the metronome is in MENU > Metronome).",
			"",
			"<b>8. Put the guitar away</b>",
			"Press BACKSPACE, or EXIT (top right). Then you can walk and use the chat again.",
		}, "\n"),
	}, {
		tab = "Keys",
		text = table.concat({
			"<b>Controls</b>",
			"- Right click any key to toggle automatic palm muting on that key (it turns blue).",
			"- RING toggles whether or not notes ring out between strings. OFF means a new note on a string cuts the old note on that string.",
			"- String layout: E A D G B e. The keys z, a, q, ` (the key above Tab), Q and ~ are fret 0. Each key to the right is 1 fret higher on the same string.",
			"- SPACE: hold for palm mute. Pressing it also stops the notes that are still ringing, and every note you play while holding it is muted.",
			"- ALT: hold for pinch harmonic.",
			"- CTRL: hold for vibrato.",
			"- CAPS LOCK: toggle for octave up. With the SLIDE neck (Settings) it jumps between frets 0-12 and 13-24.",
			"- ARROW keys: bend the string you just played. Hold UP for a whole step, RIGHT for a half step, DOWN for 1 and a half, LEFT for a small curl. Hold two to add them up: UP + RIGHT bends 3. A quick tap only bends part way, like a real finger. Let go and it glides back. Hold one before you play a note for a pre-bend. While you HOLD a note key, the MOUSE WHEEL bends it in small steps.",
			"- SHIFT: hold it to type the symbol keys and capital letters, same as on a keyboard.",
			"",
			"<b>Which row is which string</b>",
			"z x c v b n m , . /  = thick E string",
			"a s d f g h j k l ;  = A string",
			"q w e r t y u i o p  = D string",
			"` 1 2 3 4 5 6 7 8 9  = G string",
			"Q W E R T Y U I O P  = B string (with Shift)",
			"~ ! @ # $ % ^  = thin e string (with Shift)",
			"",
			"On a phone or tablet: tap the keys on the neck, and hold the ALT, CTRL and SPACE buttons for their effects. To bend, turn on BEND, then press a key and slide your finger UP (lift it to let go), or hold the 1/2 or 1 button while a note rings.",
		}, "\n"),
	}, {
		tab = "Buttons",
		text = table.concat({
			"<b>Top bar</b>",
			"- TUNING: click it to open a list, then click the tuning you want. The list closes by itself.",
			"- TONE: click it to open a list of guitar sounds (CLEAN and CHORUS CLEAN), then click one.",
			"- GEAR (next to RING): opens the settings: volume, capo, amps, size, playing feel, scales, chords and strum mode. The metronome is in MENU > Metronome.",
			"- RING: ON or OFF, see the KEYS page.",
			"",
			"<b>Left side</b>",
			"- PEDALS: opens the pedalboard. Press a pedal's switch to turn it ON (the light turns red). Drag a knob up to turn it up and down to turn it down.",
			"- Double-tap a knob to reset it. Hold it still a moment (or hold SHIFT), then drag, for fine control. Tap the number under it to type a value.",
			"- Drag a pedal by its name to change the order of the sound chain (RESET puts it back). WAH, WHAMMY and STUTTER can be set to LATCH or HOLD.",
			"- CAPS: octave up on or off.",
			"- BEND: bend mode on or off. When it is on, press a key and slide up to bend that string.",
			"- 1/2 and 1 (bottom left): hold one to bend the string you just played by a half step or a whole step.",
			"",
			"<b>Bottom</b>",
			"- ALT: hold for pinch harmonic.",
			"- SPACE (MUTE): hold for palm mute. It stops the notes still ringing, and notes you play while holding it are muted.",
			"",
			"<b>Top right</b>",
			"- BACKSPACE / EXIT: puts the guitar away.",
			"- The eye (top right): hides the guitar screen; the keys still play. Press it again to show it. The red X next to it is EXIT.",
		}, "\n"),
	}, {
		tab = "Tips",
		text = table.concat({
			"- No sound? Wait a few seconds after joining, because the guitar sounds need to download first.",
			"- Notes cutting off when you play fast? Make sure RING says ON. With RING OFF, a new note on a string stops the note before it, like a real guitar.",
			"- Cannot walk? The keyboard plays notes while you hold the guitar. Press EXIT to walk.",
			"- Other players only hear you while you are holding the guitar.",
			"- Your tuning, tone, volume and pedals are saved and come back next time you join. Your capo is not saved.",
			"- Your capo is your own setting. Your volume, pedals, tone, tuning, palm mutes and vibrato are heard by other players.",
			"- The closer another player is, the louder their guitar. Walk away and they fade out.",
			"- Click another player to open their card: turn their volume up or down, switch their pedals off just for you, see and copy their pedal settings, or give them a like.",
			"- Start slow. Play one string at a time, then try two notes together, then strum.",
			"- A few keys to try for a simple riff: z, c, v, then a, d, f.",
		}, "\n"),
	},
}

function HelpUi:tab(callback)
	local para
	local segment = VB_UI.segment(self, {
		{ 1, v[1].tab },
		{ 2, v[2].tab },
		{ 3, v[3].tab },
		{ 4, v[4].tab },
	}, function(key)
		para.Text = v[key].text
		self.CanvasPosition = Vector2.zero
	end, { LayoutOrder = 1 })
	para = VB_UI.para(self, v[1].text, "body", { LayoutOrder = 3, RichText = true, tx = "Text", LineHeight = 1.1 })
	segment(1)
	VB_UI.button(self, {
		name = "ReplayTutorial",
		text = "Show me again, step by step",
		icon = "tutorial",
		size = UDim2.new(1, 0, 0, 44),
		props = { LayoutOrder = 2 },
		on = function()
			local VB_TutorialStart = ReplicatedStorage:FindFirstChild("VB_TutorialStart")
			if VB_TutorialStart then
				callback()
				VB_TutorialStart:Fire()
			end
		end,
	})
end

return HelpUi