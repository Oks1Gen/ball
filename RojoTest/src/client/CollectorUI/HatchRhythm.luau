--!strict
local Rhythm = {}
Rhythm.rate = 1
local lengths = { 3.6, 4.8, 6, 7.2, 9.6 }
local bursts = { 2.08, 2.97, 3.98, 5.15, 5.48 }
local upgrades = { 0, 1.35, 2.40, 3.35, 3.86, 4.04, 4.21 }

export type Track = {
	rank: number,
	burst: number,
	order: { number },
	feature: boolean,
	finish: number,
	ready: number,
	introEnd: number,
	peak: number,
	leadBurst: number,
}

function Rhythm.track(rank: number, lead: number, side: number): Track
	local level = math.min(lead, 5)
	local feature = level == 5
	local leadBurst = bursts[level]
	local finish = lengths[level]
	local burst = leadBurst
	if side ~= 0 then
		-- Less rare pets hatch earlier and turn to watch. Ties still land separately.
		local offset = if side == -1 then 0.62 else 0.30
		if feature then
			burst = ({ 1.55, 2.18, 2.69, 3.07, 3.42 })[math.min(rank, 5)] + (if side == -1 then -0.23 else 0)
		else
			burst = math.min(bursts[rank] - (if side == -1 then 0.34 else 0.04), leadBurst - offset)
		end
	end
	local order = { 0 }
	-- Reserve the final beat for the lid. Only compress the side eggs' build-up.
	local window = if rank >= 5 and side ~= 0 then 0.95 else 0.5
	local factor = if rank > 1 then math.min(1, (burst - window - 0.5) / (upgrades[rank] - 0.5)) else 1
	for n = 2, rank do
		order[n] = if not feature
			then 0.5 + (burst - 1.52) * (n - 1) / (rank - 1)
			else 0.5 + (upgrades[n] - 0.5) * factor
	end
	return {
		rank = rank,
		burst = burst,
		order = order,
		feature = feature,
		finish = finish,
		ready = if feature then 8.56 else finish - 0.18,
		introEnd = if feature then 3.8 else math.max(0, leadBurst - 1.25),
		peak = level,
		leadBurst = leadBurst,
	}
end
-- Stretch the first part of the flight and ease back to normal speed.
-- Sample absolute time so skipped frames cannot accumulate cue drift.
function Rhythm.sample(track: Track, elapsed: number): number
	local age = elapsed - track.burst
	if age <= 0 then
		return elapsed
	end
	local extra = if track.rank >= 5 then 0.62 elseif track.rank == 4 then 0.44 else 0.24
	local progress = math.min(age / (extra * 2.8), 1)
	return elapsed - extra * progress * (2 - progress)
end
local durations = { 0, 0.4, 0.8, 1.6, 3.3, 4.5, 6 }

-- Only stretch the silhouette. Resume normal motion just before the color hit.
function Rhythm.count(track: Track, elapsed: number, beat: number): (number, number)
	local duration = durations[track.rank]
	local age = elapsed - track.burst
	if age < 0 or duration == 0 then
		return Rhythm.sample(track, elapsed), -1
	end
	local progress = age / duration
	local release = math.min(0.13, duration * 0.25)
	local hold = duration - release
	local enter = math.min(hold * 0.5, 0.22)
	if age >= hold then
		return track.burst + beat + (age - duration), progress
	end
	local span = beat - release
	local start = math.min(enter, span * 0.45)
	local pose = if age < enter then start * age / enter else start + (span - start) * (age - enter) / (hold - enter)
	return track.burst + pose, progress
end
return Rhythm
