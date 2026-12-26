local CollectionService = game:GetService("CollectionService")

local VBPushConfig = {}

VBPushConfig.OFF_ATTR = "VB_PushOff"
VBPushConfig.SEAT_OFF_ATTR = "VB_NoPush"
VBPushConfig.PIANO_TAG = "VB_Piano"

VBPushConfig.RANGE = 14
VBPushConfig.FREE_COOLDOWN = 3600
VBPushConfig.REQUEST_GAP = 0.8
VBPushConfig.PENDING_SECONDS = 45
VBPushConfig.MAX_CREDITS = 20
VBPushConfig.RAGDOLL_SECONDS = 3
VBPushConfig.IMMUNE_SECONDS = 5

VBPushConfig.PRICES = { 10, 15, 20, 25, 30 }
VBPushConfig.PRODUCT_IDS = { 3738335847, 3738335958, 3738336056, 3738336122, 3738336195 }

VBPushConfig.T_SLAP = 0.25
VBPushConfig.T_SCREAM_AFTER_SLAP = 0.05

VBPushConfig.FLING_SPEED = 34
VBPushConfig.FLING_UP = 20
VBPushConfig.SPIN = 6

VBPushConfig.SOUNDS = {
	voice = 91181238129588,
	whoosh = 127183292018512,
	slap = 511340819,
	screams = { 9125652432, 140729021718836, 129084748747846, 113666008755344 },
}
VBPushConfig.VOLUME = { voice = 1, whoosh = 0.8, slap = 1, scream = 1 }
VBPushConfig.SOUND_RANGE = { min = 10, max = 90 }

function VBPushConfig.soundId(p): string
	return "rbxassetid://" .. tostring(p)
end

function VBPushConfig.allSoundIds()
	local screams = { VBPushConfig.SOUNDS.voice, VBPushConfig.SOUNDS.whoosh, VBPushConfig.SOUNDS.slap }
	for _, scream in ipairs(VBPushConfig.SOUNDS.screams) do
		screams[#screams + 1] = scream
	end
	return screams
end

function VBPushConfig.productsReady(): boolean
	for i = 1, #VBPushConfig.PRICES do
		local productId = VBPushConfig.PRODUCT_IDS[i]
		if type(productId) ~= "number" or productId <= 0 then return false end
	end
	return true
end

function VBPushConfig.tierOfProduct(player)
	for i, productId in ipairs(VBPushConfig.PRODUCT_IDS) do
		if productId > 0 and productId == player then return i end
	end
	return nil
end

function VBPushConfig.seatKind(seat): nil | string
	if not (seat and seat:IsA("Seat")) then return nil end
	if seat:GetAttribute(VBPushConfig.SEAT_OFF_ATTR) == true then return nil end
	local parent = seat.Parent
	if parent and parent:IsA("Model") and parent.Name == "Throne" and parent.Parent and parent.Parent:IsA("Model") then
		return "drums"
	end
	local model = seat:FindFirstAncestorWhichIsA("Model")
	while model and not CollectionService:HasTag(model, VBPushConfig.PIANO_TAG) do
		model = model.Parent and model.Parent:FindFirstAncestorWhichIsA("Model")
	end
	if model then return "piano" end
	return nil
end

function VBPushConfig.holdsInstrument(instance): boolean
	if not instance then return false end
	for _, tool in ipairs(instance:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("VB_Guitar") then return true end
	end
	return false
end

VBPushConfig.MESSAGES = {
	OFF = "Pushing is switched off right now.",
	SELF = "You can't push yourself.",
	NOT_SEATED = "You can only push a drummer or pianist who is sitting down.",
	TOO_FAR = "Get closer to push them.",
	IMMUNE = "They were just pushed. Give them a moment.",
	STAND_UP = "Stand up first to push someone.",
	PUT_AWAY = "Put your instrument away to push someone.",
	NO_DATA = "Your data is still loading. Try again in a moment.",
	TOO_FAST = "Slow down a little.",
	BUSY = "Wait for your last push to finish.",
	NO_TARGET = "That player can't be pushed.",
	TARGET_MOVED = "They got up before you could push. Your push was kept.",
	PROMPT_FAILED = "The purchase window could not open. Try again.",
	BUY_FIRST = "Finish the purchase and the push happens right away.",
}

return VBPushConfig