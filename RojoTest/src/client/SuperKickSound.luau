--!strict
-- Local soundtrack for a confirmed rare kick.
local Shared = game.ReplicatedStorage.Shared
local SuperKick = require(Shared.Core.SuperKick)
local Sequence = require(Shared.Core.KickSequence)
local Motion = require(Shared.ShotMotion)
local Level = require(Shared.LevelUpSound)
local Whoosh = require(Shared.ZoneTransitionSound)

local Soundtrack = {}
local TICK = "rbxasset://sounds/volume_slider.ogg"
local CRACK = "rbxasset://sounds/impact_explosion_03.mp3"
local TURF = "rbxasset://sounds/action_jump_land.mp3"
local THUMP = "rbxassetid://12222005" -- already used by the rare hatch reveal
Soundtrack.Assets = { TICK, CRACK, TURF, THUMP, Whoosh.id, Level.id }

type Play = (string, number, number) -> Sound?
type Cue = { age: number, id: string, gain: number, speed: number, window: number }

-- A single preloaded file contains separate regions for action, score,
-- two turf hits and dialogue. Keep the two volume controls independent.
local mix: { source: Sound, music: SoundGroup }? = nil
function Soundtrack.prepare(parent: Folder, effects: SoundGroup, music: SoundGroup): Sound
	local source = Instance.new("Sound")
	source.Name = "Striker10Preload"
	source.SoundId = "rbxassetid://112082221340522"
	source.SoundGroup = effects
	source.Volume = 0
	source.PlaybackRegionsEnabled = true
	source.Parent = parent
	mix = { source = source, music = music }
	return source
end

local function cinematic(
	source: Sound,
	music: SoundGroup,
	duck: (number) -> (),
	windup: number,
	duration: number,
	slope: number
)
	local landing = windup + duration
	local channels: { [string]: Sound } = {}
	local listening = false
	local function stop()
		for _, sound in channels do
			sound:Destroy()
		end
		table.clear(channels)
		if listening then
			duck(1)
			listening = false
		end
	end
	local function region(key: string, offset: number, length: number, t: number, gain: number)
		if t < 0 or t >= length or channels[key] then
			return
		end
		local sound = source:Clone()
		sound.Name = "Striker10" .. key
		if key == "Score" then
			sound.SoundGroup = music
		end
		-- Seek once at entry. Repeated seeks during frame drops can interrupt
		-- the decoder. Keep the attack of a turf hit even on a late frame.
		local start = if length < 1 and t < 0.10 then offset else offset + t
		sound.PlaybackRegion = NumberRange.new(start, offset + length)
		sound.Volume = gain
		sound.Parent = game:GetService("SoundService")
		sound:Play()
		channels[key] = sound
	end
	local contacts = {}
	for i = 1, Motion.BounceCount - 1 do
		local at = Motion.contactTime(i, duration, windup, slope)
		if at >= SuperKick.FlightCut then
			table.insert(contacts, { key = "Turf" .. i, at = at, offset = if i % 2 == 1 then 34 else 34.5 })
		end
	end
	return {
		update = function(age: number, enabled: boolean)
			if not enabled then
				stop()
				return
			end
			listening = true
			duck(1 - 0.95 * Sequence.ease(age / 0.18) * (1 - Sequence.ease((age - landing - 2.67) / 0.39)))
			region("Action", 0, 16.32, age, 0.79)
			region("Score", 17, 16.32, age, 0.79)
			region("Line", 35, 2.87, age - landing - 0.28, 0.92)
			for _, cue in contacts do
				region(cue.key, cue.offset, 0.43, age - cue.at + 0.006, 0.8)
			end
		end,
		destroy = stop,
	}
end

function Soundtrack.new(
	play: Play,
	duck: (number) -> (),
	windup: number,
	duration: number,
	slope: number,
	returnDuration: number
)
	-- Commit to one soundtrack for the whole shot, even on a slow download.
	local bank = mix
	if bank and bank.source.Parent and bank.source.IsLoaded and bank.source.TimeLength >= 37.86 then
		return cinematic(bank.source, bank.music, duck, windup, duration, slope)
	end
	local cues: { Cue } = {}
	local landing = windup + duration
	local home = landing + SuperKick.LandingHold
	local function add(age: number, id: string, gain: number, speed: number, window: number?)
		table.insert(cues, { age = age, id = id, gain = gain, speed = speed, window = window or 0.19 })
	end
	add(SuperKick.RevealLock, THUMP, 0.24, 1.19, 0.1)
	add(SuperKick.RevealLock + 0.01, Level.id, 0.24, 1.30, 0.1)
	add(SuperKick.RevealDuration - 0.20, Whoosh.id, 0.21, 1.52)
	add(1.11, TURF, 0.23, 0.83)
	add(SuperKick.PortraitStart, Whoosh.id, 0.17, 0.89)
	add(3.08, Level.id, 0.25, 1.24)
	add(3.14, THUMP, 0.29, 0.85)
	add(SuperKick.PortraitEnd, Whoosh.id, 0.32, 0.68)
	add(4.79, THUMP, 0.36, 0.61)
	add(5.36, CRACK, 0.17, 0.72)
	add(windup - 0.72, Whoosh.id, 0.24, 1.18)
	add(windup - 0.28, TICK, 0.14, 0.66, 0.11)
	add(windup, CRACK, 0.58, 1.28)
	add(windup + 0.026, THUMP, 0.34, 0.68)
	add(windup + 0.085, Whoosh.id, 0.47, 1.69)
	add(windup + 0.64, Whoosh.id, 0.34, 1.05)
	add(SuperKick.FlightCut, Whoosh.id, 0.29, 1.37)
	add(SuperKick.FlightCut + 0.84, Whoosh.id, 0.24, 1.78)
	add(SuperKick.FlightCut + 1.66, THUMP, 0.34, 0.60)
	add(landing - 0.84, Whoosh.id, 0.26, 0.69)
	add(landing - 0.16, TICK, 0.13, 0.71)
	for i = 1, Motion.BounceCount - 1 do
		local when = Motion.contactTime(i, duration, windup, slope)
		local strength = 1 - (i - 1) * 0.095
		add(when, CRACK, 0.27 * strength, 0.72 + (i % 3) * 0.10)
		add(when + 0.035, TURF, 0.18 * strength, 0.70 + i * 0.057)
		add(when + 0.060, Whoosh.id, 0.16 * strength, 1.10 + i * 0.08)
	end
	add(landing, CRACK, 0.61, 0.54)
	add(landing + 0.052, THUMP, 0.42, 0.66)
	for i = 0, 1 do
		local wave = landing + 0.11 + i * 0.36
		add(wave, Whoosh.id, 0.33 - i * 0.062, 0.56 + i * 0.11)
		add(wave + 0.060, Level.id, 0.22 - i * 0.046, 0.64 + i * 0.11)
	end
	-- The distant impact rolls across the pitch as the sky changes.
	add(landing + 0.22, CRACK, 0.38, 0.43)
	add(landing + 0.29, Whoosh.id, 0.31, 0.49)
	add(home + 0.03, THUMP, 0.28, 0.52)
	add(home + returnDuration * 0.38, Whoosh.id, 0.18, 0.66)
	table.sort(cues, function(a, b)
		return a.age < b.age
	end)

	local index = 1
	local playing: { Sound } = {}
	local wasEnabled = false
	local function silence()
		for _, sound in playing do
			if sound.Parent then
				sound:Destroy()
			end
		end
		table.clear(playing)
		if wasEnabled then
			duck(1)
		end
		wasEnabled = false
	end
	return {
		update = function(age: number, enabled: boolean)
			if not enabled then
				silence()
			else
				wasEnabled = true
				local quiet = Sequence.ease(age / 0.22) * (1 - Sequence.ease((age - home) / 1.05))
				duck(1 - quiet * 0.66)
			end
			local cue = cues[index]
			while cue and age >= cue.age do
				if enabled and age - cue.age < cue.window then
					local sound = play(cue.id, cue.gain, cue.speed)
					if sound then
						table.insert(playing, sound)
					end
				end
				index += 1
				cue = cues[index]
			end
		end,
		destroy = silence,
	}
end

return Soundtrack
