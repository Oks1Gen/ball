--!strict
-- Timeline of the clicked egg reveal. The pet is rolled by the server before
-- the stage opens: the upgrades only reveal its rarity step by step, they never
-- roll again, so the last light always matches the pet that was granted.
local Sequence = {}

Sequence.Clicks = 5
Sequence.Tiers = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
-- One click: wind up, jump with a spin, land. Seconds from the click.
Sequence.Windup = 0.07
Sequence.Jump = 0.394
Sequence.TapTime = 0.54
-- Jumps of a triple hatch are slightly out of step.
Sequence.EggDelay = 0.05
Sequence.QuickBurst = 0.68
Sequence.QuickSpin = 0.18
-- After the fifth landing the egg shakes, grows and glows white.
Sequence.FinaleDelay = Sequence.TapTime - Sequence.Jump
Sequence.Charge = 1.20
-- At its biggest the egg holds still for a moment, then bursts.
Sequence.Freeze = 0.105
Sequence.EpicTier = 5
Sequence.SolarPause = 1.09
Sequence.SolarPullback = 2.41
Sequence.SolarLift = 2.56
Sequence.SolarBurst = 3.32
Sequence.OceanPause = 1.04
Sequence.OceanLift = 2.16
Sequence.OceanBurst = 3.14
-- Screen knocks: every landing, harder with an upgrade, hardest at the burst.
Sequence.Shake = { Land = 0.25, Upgrade = 0.45, PerTier = 0.1, Burst = 1, Decay = 0.32, BurstDecay = 0.55 }
-- Silhouettes start after the burst and slow down for Spin seconds.
Sequence.RouletteDelay = 0.02
Sequence.Spin = 1.673
Sequence.RouletteTimes = { 0, 0.067, 0.139, 0.22, 0.314, 0.425, 0.555, 0.713, 0.899, 1.12, 1.382, 1.673 }
Sequence.Land = 0.95
Sequence.OceanLand = 1.16
Sequence.OceanStop = 1.49
-- The last silhouette stays black, then fills with colour.
Sequence.Hold = 0.237
Sequence.Fill = 0.18
-- Synthetic clicks of the offline capture and of the verification script.
Sequence.PreviewClicks = { 0.5, 1.1, 1.7, 2.3, 2.9 }

export type Frame = { at: number, index: number }
export type Ceremony = "quick" | "standard" | "solar" | "ocean"
export type Shot = { near: number, retreat: number, lift: number, spin: number, pan: number, rock: number }

local function clamp(n: number): number
	return math.clamp(n, 0, 1)
end

local function smooth(n: number): number
	local q = clamp(n)
	return q * q * (3 - 2 * q)
end

-- Advance in real time even on 15 Hz clients. Bound only a genuine stall.
function Sequence.visualDelta(delta: number): number
	return math.clamp(delta, 0, 1 / 12)
end

function Sequence.tierOf(rarity: string?): number
	return table.find(Sequence.Tiers, rarity or "") or 1
end

-- The tier after every click landing (1..Clicks) and after the shaking
-- (Clicks + 1). Each slot raises the tier by at most one step, the light
-- never goes down and the last slot is always the final tier.
function Sequence.plan(finalTier: number, roll: () -> number): { number }
	local steps = math.clamp(math.floor(finalTier) - 1, 0, Sequence.Clicks)
	local chosen: { [number]: boolean } = {}
	chosen[Sequence.Clicks] = steps > 0
	local free = {}
	for slot = 1, Sequence.Clicks - 1 do
		table.insert(free, slot)
	end
	-- A partial shuffle picks distinct click slots.
	for i = 1, steps - 1 do
		local j = i + math.min(#free - i, math.floor(roll() * (#free - i + 1)))
		free[i], free[j] = free[j], free[i]
		chosen[free[i]] = true
	end
	local tiers = {}
	-- The highest tier has six predecessors and only five clicks.
	local tier = 1
	for slot = 1, Sequence.Clicks do
		if chosen[slot] then
			tier += 1
		end
		if slot == Sequence.Clicks then
			tier = math.clamp(finalTier, 1, #Sequence.Tiers)
		end
		tiers[slot] = tier
	end
	tiers[Sequence.Clicks + 1] = tier
	return tiers
end

-- When a click pressed at `now` starts its jump, or nil when it is ignored:
-- all five clicks are used. Fast inputs queue at the cadence of the animation.
function Sequence.accept(clicks: { number }, now: number): number?
	local count = #clicks
	if count >= Sequence.Clicks then
		return nil
	end
	local last = clicks[count]
	if last == nil then
		return now
	end
	return math.max(now, last + Sequence.TapTime)
end

-- Landings an egg made by `t`, and the time of the latest one.
function Sequence.landed(clicks: { number }, t: number, delay: number): (number, number?)
	local count, latest = 0, nil
	for k = 1, math.min(#clicks, Sequence.Clicks) do
		local at = clicks[k] + delay + Sequence.Jump
		if at <= t then
			count, latest = k, at
		end
	end
	return count, latest
end

-- The start of the shaking, once all clicks were made.
function Sequence.finale(clicks: { number }, delay: number): number?
	local last = clicks[Sequence.Clicks]
	if last == nil then
		return nil
	end
	return last + delay + Sequence.Jump + Sequence.FinaleDelay
end

-- The burst: after the shaking and the still moment.
function Sequence.burst(clicks: { number }, delay: number, ceremony: Ceremony?): number?
	if ceremony == "quick" then
		return clicks[1] and clicks[1] + delay + Sequence.QuickBurst
	end
	local finale = Sequence.finale(clicks, delay)
	local duration = if ceremony == "ocean"
		then Sequence.OceanBurst
		elseif ceremony == "solar" then Sequence.SolarBurst
		else Sequence.Charge + Sequence.Freeze
	return finale and finale + duration
end

function Sequence.shot(age: number, ceremony: Ceremony): Shot
	local ocean = ceremony == "ocean"
	local pause = if ocean then Sequence.OceanPause else Sequence.SolarPause
	local lift = if ocean then Sequence.OceanLift else Sequence.SolarLift
	local finish = if ocean then Sequence.OceanBurst else Sequence.SolarBurst
	if ceremony == "standard" or ceremony == "quick" then
		return { near = 0, retreat = 0, lift = 0, spin = 0, pan = 0, rock = 0 }
	end
	local u = clamp((age - lift) / (finish - lift))
	local beat = smooth((u - 0.14) / 0.14) - 2 * smooth((u - 0.36) / 0.14) + smooth((u - 0.64) / 0.22)
	local buzz = math.sin(u * math.pi * 4) * math.sin(math.pi * u) * u
	local holdEnd = if ocean then lift else Sequence.SolarPullback
	return {
		near = smooth((age - pause) / (holdEnd - pause)),
		retreat = if ocean then smooth(u / 0.54) else smooth((age - holdEnd) / (lift - holdEnd)),
		lift = smooth(u),
		spin = math.pi * 2 * smooth(u),
		pan = 0.073 * beat + 0.005 * buzz,
		rock = 0.021 * beat + 0.010 * buzz,
	}
end

-- The moment the light first shows `tier` or a stronger one, or nil.
function Sequence.reached(plan: { number }, clicks: { number }, delay: number, tier: number): number?
	for k = 1, math.min(#clicks, Sequence.Clicks) do
		if (plan[k] or 1) >= tier then
			return clicks[k] + delay + Sequence.Jump
		end
	end
	return nil
end

-- Strength (0..1) and elapsed time of the strongest screen knock still fading.
function Sequence.shake(
	plan: { number },
	clicks: { number },
	t: number,
	delay: number,
	ceremony: Ceremony?
): (number, number)
	local shake = Sequence.Shake
	local strength, age = 0, 0
	local function knock(at: number?, power: number, decay: number)
		if at and t >= at and t - at < decay then
			local elapsed = t - at
			local q = 1 - elapsed / decay
			local impulse = power * q * q
			if impulse > strength then
				strength, age = impulse, elapsed
			end
		end
	end
	local previous = 1
	for k = 1, math.min(#clicks, Sequence.Clicks) do
		local tier = plan[k] or previous
		local power = if tier > previous then shake.Upgrade + tier * shake.PerTier else shake.Land
		knock(clicks[k] + delay + Sequence.Jump, power, shake.Decay)
		previous = math.max(previous, tier)
	end
	knock(Sequence.burst(clicks, delay, ceremony), shake.Burst, shake.BurstDecay)
	return math.min(1, strength), age
end

-- The tier shown at `t`, the time of the latest upgrade and the tier before it.
function Sequence.tierAt(plan: { number }, clicks: { number }, t: number, delay: number): (number, number?, number)
	local tier, changed, previous = 1, nil, 1
	local function event(at: number, value: number)
		if at <= t and value > tier then
			previous, tier, changed = tier, value, at
		end
	end
	for k = 1, math.min(#clicks, Sequence.Clicks) do
		event(clicks[k] + delay + Sequence.Jump, plan[k] or 1)
	end
	return tier, changed, previous
end

-- Silhouette frames from the start of the roulette. They slow down and the
-- last one is the granted pet; neighbouring frames never repeat a pet.
-- Returns the frames and the start of the last frame.
function Sequence.roulette(size: number, final: number, spin: number, roll: () -> number): ({ Frame }, number)
	local frames: { Frame } = {}
	if size == 1 then
		return { { at = 0, index = final } }, spin
	end
	local previous = 0
	local function pick(avoid: number): number
		if size <= 1 then
			return 1
		end
		local options = {}
		for index = 1, size do
			if index ~= previous and index ~= avoid then
				table.insert(options, index)
			end
		end
		if #options == 0 then
			-- Two pets: repeating a pet is better than showing the result early.
			return if avoid == 1 then 2 else 1
		end
		return options[math.min(#options, math.floor(roll() * #options) + 1)]
	end
	local timing = Sequence.RouletteTimes
	for i = 1, #timing - 1 do
		local index = pick(if i == #timing - 1 then final else 0)
		table.insert(frames, { at = timing[i] * spin / Sequence.Spin, index = index })
		previous = index
	end
	table.insert(frames, { at = spin, index = final })
	return frames, spin
end

-- The frame shown at `elapsed` seconds of the roulette, or nil before it.
function Sequence.frameAt(frames: { Frame }, elapsed: number): (Frame?, number)
	local current, number = nil, 0
	for i, frame in frames do
		if frame.at <= elapsed then
			current, number = frame, i
		else
			break
		end
	end
	return current, number
end

return Sequence
