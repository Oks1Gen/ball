--!strict
local SoundService = game:GetService("SoundService")
local Media = require(script.Parent.HatchMedia)
local Score = require(script.Parent.HatchScore)

local HAPTICS = {
	Land = Enum.HapticEffectType.GameplayCollision,
	Upgrade = Enum.HapticEffectType.UINotification,
	Burst = Enum.HapticEffectType.GameplayExplosion,
}
local Sound = {}

-- A quick repeat cracks at 0.05 s. Even cached assets take longer to load
-- into fresh Sound instances, so keep one ready set in the DataModel.
local standby = Instance.new("Folder")
standby.Name = "HatchSoundStandby"
standby.Parent = SoundService

local function createVoice(name: string): Sound
	local voice = Instance.new("Sound")
	voice.Name = name
	voice.SoundId = Media.HatchAudio
	return voice
end

if Media.HatchAudio ~= "" then
	for name in Score.regions do
		createVoice(name).Parent = standby
	end
end

function Sound.new()
	local folder = Instance.new("Folder")
	folder.Name = "HatchCinematicsSound"
	folder.Parent = SoundService
	local group = SoundService:FindFirstChild("SkippingSounds")
	local voices: { [string]: Sound } = {}
	local haptics: { [string]: any } = {}
	if Media.HatchAudio ~= "" then
		for name in Score.regions do
			local cached = standby:FindFirstChild(name)
			local voice = if cached and cached:IsA("Sound") then cached else createVoice(name)
			if group and group:IsA("SoundGroup") then
				voice.SoundGroup = group
			end
			voice.Parent = folder
			voices[name] = voice
		end
	end
	local active = true
	local function play(name: string, speed: number?, haptic: string?)
		if not active then
			return
		end
		local source, region = voices[name], Score.regions[name]
		if source and region and source.IsLoaded and source.TimeLength >= region.last then
			source:Stop()
			source.PlaybackRegionsEnabled = true
			source.PlaybackRegion = NumberRange.new(region.first, region.last)
			source.TimePosition = region.first
			source.Volume = region.volume
			source.PlaybackSpeed = speed or 1
			source:Play()
		end
		if haptic then
			pcall(function()
				local effect = haptics[haptic]
				if not effect then
					effect = Instance.new("HapticEffect")
					effect.Type = HAPTICS[haptic]
					effect.Parent = folder
					haptics[haptic] = effect
				end
				effect:Play()
			end)
		end
	end
	local function destroy()
		if not active then
			return
		end
		active = false
		for name, voice in voices do
			voice:Stop()
			if not standby:FindFirstChild(name) then
				voice.Parent = standby
			end
		end
		folder:Destroy()
	end
	return { play = play, destroy = destroy }
end

return Sound
