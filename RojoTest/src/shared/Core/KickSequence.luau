--!strict
-- Shared timings for a manual kick and its client presentation.
local Perfect = require("./PerfectKick")

local catchAbsorbTime = 0.235
local catchSettleTime = 0.175

local Sequence = {
	PlaceDuration = 0.52,
	ContactHold = 0.065,
	LandingHold = 0.22,
}

function Sequence.ease(value: number): number
	local t = math.clamp(value, 0, 1)
	return t * t * (3 - 2 * t)
end

function Sequence.powerPose(age: number): number
	return 0.035 + 0.19 * Sequence.ease(age / 0.85)
end

function Sequence.accuracyPose(age: number, from: number): number
	local settleAge = math.max(0, age - 0.39)
	local settle = 0.024 * Sequence.ease(settleAge / 0.4) * math.sin(settleAge * 3.5) * math.exp(-settleAge * 1.1)
	return from + (0.303 - from) * Sequence.ease(age / 0.85) + settle
end

function Sequence.windup(perfect: number): number
	return math.max(0.65, Perfect.windup(perfect))
end

function Sequence.flightDuration(duration: number, perfect: number): number
	return if perfect >= 2 then duration / 1.65 else duration
end

function Sequence.strikePose(age: number, windup: number, from: number): number
	local contact = windup - Sequence.ContactHold
	if age < contact then
		local t = math.clamp(age / contact, 0, 1)
		return from + (Perfect.Contact - from) * t * t * (0.35 + 0.65 * t)
	end
	return Perfect.Contact + math.max(0, age - windup) * 1.35
end

function Sequence.returnDuration(studs: number): number
	local travelTime = math.clamp(0.76 + math.sqrt(math.max(0, studs) / 180) * 0.20, 0.90, 1.77)
	return travelTime + catchAbsorbTime + catchSettleTime
end

function Sequence.catchPose(age: number, duration: number): (number, number, number, number, number)
	local arrival = duration - catchAbsorbTime - catchSettleTime
	local sinceCatch = age - arrival
	local release = Sequence.ease((sinceCatch - catchAbsorbTime) / catchSettleTime)
	local reach = Sequence.ease((sinceCatch + 0.19) / 0.17) * (1 - release)
	local absorb = Sequence.ease(sinceCatch / catchAbsorbTime)
	return math.clamp(age / arrival, 0, 1), reach, absorb, release, sinceCatch
end

return Sequence
