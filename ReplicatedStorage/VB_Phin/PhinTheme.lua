local function hex(p): Color3 -- 10 equivalent calls inferred from this helper
	return Color3.fromHex(p)
end

local PhinTheme = {}

PhinTheme.SkinId = "Phin"

PhinTheme.Palette = {
	Panel = hex("#3B2622"), -- inferred equivalent call
	PanelDeep = hex("#241714"), -- inferred equivalent call
	Pressed = hex("#2B1B18"), -- inferred equivalent call
	Wood = hex("#6E5A4D"), -- inferred equivalent call
	Cream = hex("#D8D0C2"), -- inferred equivalent call
	Chrome = hex("#B8BBC0"), -- inferred equivalent call
	Text = hex("#EFE9DC"), -- inferred equivalent call
	TextMuted = hex("#B5A99A"), -- inferred equivalent call
	SelectedText = hex("#241714"), -- inferred equivalent call
	Disabled = hex("#8A7C72"), -- inferred equivalent call
}

PhinTheme.Roles = {
	panelFill = "Panel",
	panelInner = "PanelDeep",
	buttonFill = "Panel",
	buttonPressed = "Pressed",
	buttonSelected = "Cream",
	border = "Cream",
	divider = "Wood",
	text = "Text",
	textMuted = "TextMuted",
	textSelected = "SelectedText",
	textDisabled = "Disabled",
	string = "Chrome",
	fretInlay = "Cream",
	neckFill = "PanelDeep",
}

function PhinTheme.color(key)
	return PhinTheme.Palette[PhinTheme.Roles[key]]
end

return PhinTheme