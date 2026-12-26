local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local VB_BandLayout = require(ReplicatedStorage:WaitForChild("VB_BandLayout"))
local VB_Stage = require(ReplicatedStorage:WaitForChild("VB_Stage"))

local cfg = {
	SHOT_SECONDS = 7, CAM_EASE = 3, BED_MIN = 0.03, BED_MAX = 0.16, CHEER_VOL = 0.45, BIG_CHEER_VOL = 0.6, BOO_VOL = 0.5, CHEER_GAP = 2.5, BOO_GAP = 8,
	COMBO_CHEER = 50, BIG_CHEER_ACCURACY = 70,

	SOUNDS = {
		bed = "rbxassetid://9119562311",
		cheer = "rbxassetid://95419260268767",
		big = "rbxassetid://6167954153",
		boo = "rbxassetid://9120974911",
	},
}

local Show = { CFG = cfg }
local function v()
	return {}
end
local VB_RhythmCrowd, result
local function sounds()
	if VB_RhythmCrowd and VB_RhythmCrowd.Parent then return result end
	VB_RhythmCrowd = Instance.new("Folder")
	VB_RhythmCrowd.Name = "VB_RhythmCrowd"
	VB_RhythmCrowd.Parent = SoundService
	result = {}
	for k, sound in pairs(cfg.SOUNDS) do
		local sound2 = Instance.new("Sound")
		sound2.Name = k
		sound2.SoundId = sound
		sound2.Volume = 0
		sound2.Looped = k == "bed"
		sound2.Parent = VB_RhythmCrowd
		result[k] = sound2
	end
	return result
end
local v2 = 0
local v3 = 0
local function burst(instance, volume, duration, timePosition)
	if not instance then return end
	instance.TimePosition = timePosition or 0
	instance.Volume = volume
	instance:Play()
	local v4 = {}
	instance:SetAttribute("Token", tostring(v4))
	task.delay(duration, function()
		if instance:GetAttribute("Token") ~= tostring(v4) then return end
		local tween = TweenService:Create(instance, TweenInfo.new(0.8), { Volume = 0 })
		tween:Play()
		tween.Completed:Wait()
		if instance:GetAttribute("Token") == tostring(v4) then instance:Stop() end
	end)
end

local rhythmLight = { stage = nil, at = 0, hype = 0.5, driveUntil = 0, burstAt = 0, calm = false }
VB_SheetsBus.rhythmLight = rhythmLight

function Show.init(p)
	v = p
end

local flag, cframe, v4, v5, v6
local v7 = false
local fieldOfView
local function release()
	if v7 then
		v7 = false
		if VB_SheetsBus.concertCam then VB_SheetsBus.concertCam.stop() end
		local currentCamera = workspace.CurrentCamera
		if currentCamera and fieldOfView then currentCamera.FieldOfView = fieldOfView end
		fieldOfView = nil
	end
	if not flag then return end
	flag = false
	local currentCamera = workspace.CurrentCamera
	local humanoid = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if currentCamera then
		currentCamera.CameraType = Enum.CameraType.Custom
		if humanoid then currentCamera.CameraSubject = humanoid end
	end
end
local function spotOf(data) -- 1 equivalent call inferred from this helper
	local frame = data.frame
	if not frame then return nil end
	local inst = data.chart.inst
	if inst == 3 and frame.kitSeat then return frame.kitSeat.Position - Vector3.new(0, 1, 0) end
	if inst == 4 and frame.pianoSeat then return frame.pianoSeat.Position - Vector3.new(0, 1, 0) end
	return frame.spots and frame.spots[data.part] or frame.centre
end

local function targetCF(data, p, now): CFrame
	local frame = data.frame
	local forward = frame.forward
	local right = frame.right
	local centre = frame.centre
	local v8 = spotOf(data) or centre -- inferred equivalent call

	if p == "BEHIND" then
		return CFrame.lookAt(
			v8 - forward * 8 + Vector3.new(0, 6.5, 0) + right * 1.5,
			v8 + forward * 30 + Vector3.new(0, 2, 0)
		)
	end
	local v9 = math.sin(now * 0.15)
	if v4 == 1 then return CFrame.lookAt(frame.wideFrom + right * v9 * 6, frame.wideAt) end
	if v4 == 2 then
		return CFrame.lookAt(
			v8 + forward * 12 + Vector3.new(0, 3.2, 0) + right * (v9 * 2 + 3),
			v8 + Vector3.new(0, 3.5, 0)
		)
	end
	if v4 == 3 then
		return CFrame.lookAt(
			centre + right * (frame.halfW + 8) + forward * 10 + Vector3.new(0, 1, 0) * (v9 + 8),
			centre + Vector3.new(0, 4, 0)
		)
	end
	return CFrame.lookAt(
		centre - forward * 4 + Vector3.new(0, 14, 0) + right * v9 * 4,
		centre + forward * 40 + Vector3.new(0, 2, 0)
	)
end
local function stepCamera(data, camera)
	local currentCamera = workspace.CurrentCamera
	if not (currentCamera and data.frame) then return end
	local now = os.clock()
	local v8 = math.min(0.1, now - (v6 or now))
	v6 = now
	local flag2 = false
	if camera == "CONCERT" and (not v4 or now - v5 >= cfg.SHOT_SECONDS) then
		v4 = v4 and v4 % 4 + 1 or 1
		v5 = now
		flag2 = true
	end
	local v9 = targetCF(data, camera, now)

	if data.stage and VB_Stage.hallBox(data.stage) then
		local v10 = v9.Position + v9.LookVector * 20
		local hallClamp = VB_Stage.hallClamp(v9.Position, 2.5, 2, data.stage)
		if (hallClamp - v9.Position).Magnitude > 0.05 then v9 = CFrame.lookAt(hallClamp, v10) end
	end
	if not flag then
		flag = true
		currentCamera.CameraType = Enum.CameraType.Scriptable
		cframe = flag2 and v9 or currentCamera.CFrame
	end
	if flag2 then
		cframe = v9
	else
		cframe = cframe:Lerp(v9, math.min(1, v8 * cfg.CAM_EASE))
	end
	if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
		currentCamera.CameraType = Enum.CameraType.Scriptable
	end
	currentCamera.CFrame = cframe
end

function Show:begin()
	local resolved = self.stage and VB_Stage.resolve(self.stage)
	local success, result2 = pcall(VB_BandLayout.frame, resolved, {})
	self.frame = success and result2 or nil
	v4 = nil
	v5 = 0
	v6 = nil
	local v8 = sounds()
	v8.bed.Volume = 0
	v8.bed.TimePosition = math.random() * 20
	v8.bed:Play()
	rhythmLight.stage, rhythmLight.at, rhythmLight.hype = self.stage, os.clock(), self.hype or 0.5
	rhythmLight.driveUntil = 0
	rhythmLight.burstAt = 0
end

function Show.step(data, p)
	local v8 = v()
	local bandVol = v8.bandVol or 0.8

	rhythmLight.stage, rhythmLight.at, rhythmLight.hype, rhythmLight.calm = data.stage, os.clock(), data.hype, v8.calm == true
	if p and data.driveUntil then
		rhythmLight.driveUntil = math.max(rhythmLight.driveUntil, data.driveUntil)
	end

	local v9 = sounds()
	local v10 = (cfg.BED_MIN + (cfg.BED_MAX - cfg.BED_MIN) * data.hype) * bandVol
	v9.bed.Volume += (v10 - v9.bed.Volume) * 0.05

	local camera = v8.camera

	if camera ~= "BEHIND" and VB_SheetsBus.concertCam then
		local currentCamera = workspace.CurrentCamera
		if currentCamera and not v7 then
			fieldOfView = currentCamera.FieldOfView
			v7 = VB_SheetsBus.concertCam.start() == true
		end
		if currentCamera and v7 then
			local now = os.clock()
			local v11 = math.min(0.1, now - (v6 or now))
			v6 = now
			local cframe2, fieldOfView2 = VB_SheetsBus.concertCam.step(v11)
			if cframe2 then
				flag = true
				if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
					currentCamera.CameraType = Enum.CameraType.Scriptable
				end
				currentCamera.CFrame = cframe2
				if fieldOfView2 then currentCamera.FieldOfView = fieldOfView2 end
				return
			end
		end
	end

	if data.resting and camera ~= "BEHIND" then camera = "CONCERT" end
	if camera == "CONCERT" or camera == "BEHIND" then
		stepCamera(data, camera)
	else
		release()
	end
end

function Show.cheer(p)
	local now = os.clock()
	if now - v2 < cfg.CHEER_GAP then return end
	v2 = now
	local bandVol = v().bandVol or 0.8
	burst(sounds().cheer, cfg.CHEER_VOL * bandVol, 2.6)
	if p == "combo" then rhythmLight.burstAt = now end
end

function Show.boo()
	local now = os.clock()
	if now - v3 < cfg.BOO_GAP then return end
	v3 = now
	burst(sounds().boo, cfg.BOO_VOL * (v().bandVol or 0.8), 3.8)
end

function Show:stop(p, p2, value)
	release()
	local v8 = sounds()
	TweenService:Create(v8.bed, TweenInfo.new(2.5), { Volume = 0 }):Play()
	task.delay(2.6, function()
		if v8.bed.Volume < 0.005 then v8.bed:Stop() end
	end)
	local bandVol = v().bandVol or 0.8
	if p2 then
		v3 = 0
		Show.boo()
	elseif not p and cfg.BIG_CHEER_ACCURACY <= (value or 0) then
		burst(v8.big, cfg.BIG_CHEER_VOL * bandVol, 6)
	end
	rhythmLight.at = 0
	self.frame = nil
end

function Show.otherDrive(stage)
	local now = os.clock()
	rhythmLight.stage = stage
	rhythmLight.at = now
	rhythmLight.driveUntil = math.max(rhythmLight.driveUntil, os.clock() + 6)
end
function Show.otherHype(stage, hype, p)
	local now = os.clock()
	local calm = v().calm == true
	rhythmLight.stage = stage
	rhythmLight.at = now
	rhythmLight.calm = calm
	if not p then rhythmLight.hype = hype end
end

return Show