--!strict
local Audio = {}

-- The MP3 is 4.493 s, but its final click is at 3.955 s. Leave its decay,
-- not the silent tail, before locking the pointer.
local startAt = 0.025
local stopAt = 3.99
local cues: { [string]: { id: string, gain: number } } = {
	wheel = { id = "132045262484574", gain = 0.44 },
	win = { id = "135722463991437", gain = 0.64 },
	miss = { id = "102709091293086", gain = 0.12 },
}

-- Smoothed click rates measured from the recording. Integrating the linearly
-- interpolated rate keeps both angle and velocity continuous between samples.
local beats = {
	{ startAt, 24.5 },
	{ 0.5, 20.5 },
	{ 1, 18.5 },
	{ 1.5, 15.8 },
	{ 2, 13.3 },
	{ 2.5, 11 },
	{ 3, 8.5 },
	{ 3.46, 6 },
	{ 3.61, 4.8 },
	{ stopAt, 0 },
}
local function distance(t: number): number
	local sum = 0
	for i = 2, #beats do
		local a, b = beats[i - 1], beats[i]
		local dt = math.clamp(t - a[1], 0, b[1] - a[1])
		local rate = a[2] + (b[2] - a[2]) * dt / (b[1] - a[1])
		sum += dt * (a[2] + rate) / 2
		if t <= b[1] then
			break
		end
	end
	return sum
end
local total = distance(stopAt)

function Audio.position(elapsed: number, duration: number): number
	return startAt + math.clamp(elapsed / duration, 0, 1) * (stopAt - startAt)
end

function Audio.progress(elapsed: number, duration: number): number
	if elapsed >= duration then
		return 1
	end
	return distance(Audio.position(elapsed, duration)) / total
end

function Audio.outcome(kind: string, outcome: string): string
	return if kind == "Fusion" and outcome == "Fail" then "miss" else "win"
end

function Audio.mount(parent: Instance)
	local sounds: { [string]: Sound } = {}
	local preload: { Instance } = {}
	for key, cue in cues do
		local sound = Instance.new("Sound")
		sound.Name = "Workshop_" .. key
		sound.SoundId = "rbxassetid://" .. cue.id
		sound.Parent = parent
		sounds[key] = sound
		table.insert(preload, sound)
	end
	task.spawn(function()
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(preload)
		end)
	end)
	local spinning = false
	local function stop()
		if spinning then
			sounds.wheel:Stop()
			spinning = false
		end
	end
	local function spin(elapsed: number, duration: number, volume: number)
		local sound = sounds.wheel
		if elapsed >= duration or volume <= 0 then
			stop()
			return
		end
		if not sound or not sound.IsLoaded then
			return
		end
		local target = Audio.position(elapsed, duration)
		sound.Volume = cues.wheel.gain * volume
		if not spinning then
			for _, s in sounds do
				s:Stop()
			end
			sound.PlaybackSpeed = (stopAt - startAt) / duration
			sound.TimePosition = target
			sound:Play()
			spinning = true
		elseif math.abs(sound.TimePosition - target) > 0.09 then
			sound.TimePosition = target
		end
	end
	local function reveal(kind: string, outcome: string, volume: number): boolean
		stop()
		local key = Audio.outcome(kind, outcome)
		local sound = sounds[key]
		if not sound or not sound.IsLoaded then
			return false
		end
		for _, s in sounds do
			s:Stop()
		end
		if volume > 0 then
			sound.Volume = cues[key].gain * volume
			sound:Play()
		end
		return true
	end
	return { spin = spin, stop = stop, reveal = reveal }
end
return Audio
