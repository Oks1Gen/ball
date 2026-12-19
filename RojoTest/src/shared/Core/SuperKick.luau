--!strict
local KickSequence = require("./KickSequence")

local SuperKick = {
	-- The order here is also the order of the preview picker in DEV.
	Scenes = {
		{ id = "Striker10", title = "Striker 10", subtitle = "Алая луна" },
	},
	Odds = 100,
	Boost = 5,
	-- Striker10: sample 402 is the first boot/ball contact at 60 Hz.
	Windup = 402 / 60,
	-- End of the baked poses. The live camera continues through the moon shot.
	FlightCut = 582 / 60,
	RevealDuration = 0.82,
	RevealLock = 0.12,
	PortraitStart = 2.50,
	PortraitEnd = 4.50,
	InsertStart = 6.10,
	InsertEnd = 6.50,
	PoseContact = 7.65,
	FlightDuration = 6.47,
	ScarletCut = 0.15,
	LandingHold = 1.75,
	BeamFade = 0.39,
}

function SuperKick.scene(id: unknown): { id: string, title: string, subtitle: string }?
	for _, scene in SuperKick.Scenes do
		if scene.id == id then
			return scene
		end
	end
	return nil
end

function SuperKick.winsRoll(roll: number): boolean
	return roll == 1
end

function SuperKick.flight(distance: number, duration: number, limit: number): (number, number)
	local boosted = math.min(distance * SuperKick.Boost, limit)
	-- Horizontal launch speed scales by Boost even when the course caps distance.
	local slope = if boosted > 0
		then (distance / duration) * SuperKick.Boost * SuperKick.FlightDuration / boosted
		else 1
	return boosted, slope
end

function SuperKick.progress(time: number, slope: number?): number
	local t = math.clamp(time, 0, 1)
	return if slope then slope * t / (1 + (slope - 1) * t) else t
end

-- Warp only the interior of a bounce. The zeroes, apex and contact
-- indices remain exact even when the frame rate varies.
function SuperKick.slowBounce(alpha: number, count: number, cutAlpha: number): number
	if alpha <= cutAlpha or alpha >= 1 then
		return alpha
	end
	local u = alpha * count
	local index = math.floor(u)
	local first = math.max(index, cutAlpha * count)
	local span = index + 1 - first
	local phase = (u - first) / span
	local slow = phase * phase * phase * (10 + phase * (6 * phase - 15))
	return (first + span * (0.12 * phase + 0.88 * slow)) / count
end

function SuperKick.timeAt(progress: number, slope: number?): number
	return if slope then progress / (slope - (slope - 1) * progress) else progress
end

function SuperKick.beamSize(range: number): (number, number)
	return math.clamp(range * 0.011, 1.5, 32), math.clamp(range * 0.16, 17, 420)
end

function SuperKick.beamPulse(age: number): (number, number)
	local rise = KickSequence.ease(age / 0.10)
	local fade = 1 - KickSequence.ease((age - SuperKick.LandingHold) / SuperKick.BeamFade)
	local strength = rise * fade * (0.95 + 0.05 * math.sin(11 * age))
	local height = math.max(0.12, strength) * (0.91 + 0.09 * math.sin(age * 13.2 + 0.40))
	return strength, height
end

-- Keep the rendered pose and effects on the authored timing while the server
-- uses the actual launch time for flight, bounce contact and rewards.
function SuperKick.presentationTime(age: number): number
	if age < SuperKick.RevealDuration then
		return 2.40 * KickSequence.ease(age / SuperKick.RevealDuration)
	elseif age < SuperKick.PortraitStart then
		return 2.40 + 3.30 * (age - SuperKick.RevealDuration) / (SuperKick.PortraitStart - SuperKick.RevealDuration)
	elseif age < SuperKick.PortraitEnd then
		return 5.70 + 0.67 * (age - SuperKick.PortraitStart) / (SuperKick.PortraitEnd - SuperKick.PortraitStart)
	elseif age < SuperKick.InsertStart then
		return 6.37
			+ 1.08
				* KickSequence.ease((age - SuperKick.PortraitEnd) / (SuperKick.InsertStart - SuperKick.PortraitEnd))
	elseif age < SuperKick.InsertEnd then
		return 7.45 + 0.085 * (age - SuperKick.InsertStart) / (SuperKick.InsertEnd - SuperKick.InsertStart)
	elseif age < SuperKick.Windup then
		return 7.535 + 0.115 * (age - SuperKick.InsertEnd) / (SuperKick.Windup - SuperKick.InsertEnd)
	end
	return SuperKick.PoseContact + (age - SuperKick.Windup)
end

function SuperKick.pose(age: number, from: number): number
	local release = age - SuperKick.Windup
	if release >= 0 then
		-- Keep the extended foot legible in the low side shot, then release to idle.
		return 0.472 + math.min(release, 0.066) * 1.55 + math.max(0, release - 0.28) * 1.55
	end
	age = SuperKick.presentationTime(age)
	if age < 2.8 then
		return from + (0.295 - from) * KickSequence.ease(age / 2.8)
	elseif age < 7.12 then
		return 0.295 + 0.017 * math.sin((age - 2.8) * 2.9)
	end
	return 0.3 + 0.172 * KickSequence.ease((age - 7.12) / 0.53)
end

return SuperKick
