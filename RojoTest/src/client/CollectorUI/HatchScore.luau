--!strict
-- Seconds in the six-second mono bank. The gaps isolate neighbouring cues after transcoding.
local Score = {}
type Track = { rank: number, burst: number, order: { number }, feature: boolean }
export type Region = { first: number, last: number, volume: number }
Score.regions = {
	Impact = { first = 0.10, last = 0.50, volume = 0.50 },
	Press = { first = 0.10, last = 0.27, volume = 0.21 },
	Crack1 = { first = 0.70, last = 1.02, volume = 0.58 },
	Crack2 = { first = 1.20, last = 1.51, volume = 0.65 },
	Crack3 = { first = 1.70, last = 1.95, volume = 0.60 },
	Split = { first = 2.20, last = 2.93, volume = 0.69 },
	SideSplit = { first = 2.20, last = 2.93, volume = 0.30 },
	Spin = { first = 3.20, last = 4.96, volume = 0.38 },
	Reward = { first = 5.10, last = 5.92, volume = 0.64 },
	CountTick = { first = 5.10, last = 5.205, volume = 0.21 },
	CountHit = { first = 0.10, last = 0.31, volume = 0.33 },
} :: { [string]: Region }

local cracks = { "Crack1", "Crack2", "Crack3" }
Score.spinDuration = Score.regions.Spin.last - Score.regions.Spin.first
function Score.crack(index: number): string
	return cracks[(index - 1) % #cracks + 1]
end

-- One timeline for shell motion, crack growth and the recorded cues.
function Score.crackTimes(track: Track, hero: boolean): { number }
	local times = {}
	local last = 0
	for index, at in track.order do
		if index > 1 and at - last >= 0.32 and at < track.burst then
			table.insert(times, at)
			last = at
		end
	end
	local shake = if hero and track.feature then 5.26 else track.burst - 0.48
	if shake - last >= 0.30 then
		table.insert(times, shake)
	end
	return times
end

-- Keep growing between knocks, with the last branches reaching the rim
-- just before the shell separates. Short hatches use the same profile.
function Score.growth(times: { number }, t: number, burst: number): number
	local first = math.min(times[1] or burst - 0.43, burst - 1.03)
	local span = math.max(0.01, burst - first)
	local progress = math.clamp((t - first) / span, 0, 1) * 0.52
	for _, at in times do
		progress += 0.48 / #times * math.clamp((t - at) / math.min(0.29, burst - at), 0, 1)
	end
	if #times == 0 then
		return math.clamp((t - first) / span, 0, 1)
	end
	return math.min(1, progress)
end

-- The flash marks contact immediately. The shell moves into the knock and
-- rebounds over several frames, including when two cracks are close together.
function Score.shake(times: { number }, t: number, burst: number): (number, number, number)
	if t >= burst then
		return 0, 0, 0
	end
	local stage, tilt, flash = 0, 0, 0
	for i = #times, 1, -1 do
		local age = t - times[i]
		if age >= 0 then
			if stage == 0 then
				stage = i
				flash = math.max(0, 1 - age / 0.42) ^ 2
			end
			if age >= 0.44 then
				break
			end
			local direction = if i % 2 == 0 then -1 else 1
			local wave = math.sin(age * math.pi / 0.22)
			tilt += direction * wave * math.abs(wave) * (1 - age / 0.44)
		end
	end
	local release = math.clamp((burst - t) / 0.14, 0, 1)
	return stage, tilt * release * release * (3 - 2 * release), flash * release
end

-- Color, sound and the first readable name share this marker.
function Score.revealDelay(rank: number): number
	return if rank == 5 then 0.98 elseif rank == 4 then 0.70 else 0.64
end

-- Cinematic time advances at Rhythm.rate. One voice follows the lead egg.
function Score.cinema(main: Track, left: Track?, right: Track?, rate: number)
	local events: { { any } } = { { 0.49, "Impact", 1, "Land" } }
	local function cue(at: number, name: string, speed: number, haptic: string?)
		events[#events + 1] = { at, name, speed, haptic }
	end
	for i, at in Score.crackTimes(main, true) do
		cue(at, Score.crack(i), 1, "Upgrade")
	end
	if main.feature then
		cue(main.burst - Score.spinDuration * rate, "Spin", 1)
	end
	local previous = -math.huge
	for _, track in { left, right } do
		if track and track.burst - previous >= 0.36 and main.burst - track.burst >= 0.36 then
			-- A side impact on the same beat would mask the main shell crack.
			local clear = true
			for _, event in events do
				if math.abs(track.burst - event[1]) < 0.24 then
					clear = false
					break
				end
			end
			if clear then
				cue(track.burst, "SideSplit", 1, "Land")
				previous = track.burst
			end
		end
	end
	cue(main.burst, "Split", 1, "Burst")
	cue(main.burst + Score.revealDelay(main.rank), "Reward", 1, "Upgrade")
	table.sort(events, function(a, b)
		return a[1] < b[1]
	end)
	return events
end

return Score
