--!strict
local Timing = require("../src/shared/Core/KickTiming")
local Sequence = require("../src/shared/Core/KickSequence")
local function near(a: number, b: number)
	assert(math.abs(a - b) < 1e-8, string.format("%f ~= %f", a, b))
end
return {
	["only double perfect compresses flight time"] = function()
		for _, duration in { 2, 6.75, 14 } do
			near(Sequence.flightDuration(duration, 0), duration)
			near(Sequence.flightDuration(duration, 1), duration)
			near(Sequence.flightDuration(duration, 2) * 1.65, duration)
		end
	end,
	["return preserves approach speed and gives the catch time to read"] = function()
		for _, studs in { 0, 900, 10000 } do
			local duration = Sequence.returnDuration(studs)
			local approachTime = math.clamp(1.04 + math.sqrt(studs / 180) * 0.20, 1.18, 2.05) - 0.28
			local arrival = duration - 0.41
			near(arrival, approachTime)
			local approach, reach, absorb, release = Sequence.catchPose(arrival - 0.10, duration)
			assert(approach < 1 and reach > 0 and reach < 1)
			near(absorb, 0)
			near(release, 0)
			approach, reach, absorb, release = Sequence.catchPose(arrival, duration)
			near(approach, 1)
			near(reach, 1)
			near(absorb, 0)
			near(release, 0)
			_, reach, absorb, release = Sequence.catchPose(arrival + 0.105, duration)
			near(reach, 1)
			assert(absorb > 0 and absorb < 0.55)
			near(release, 0)
			_, reach, absorb, release = Sequence.catchPose(arrival + 0.235, duration)
			near(reach, 1)
			near(absorb, 1)
			near(release, 0)
			_, reach, absorb, release = Sequence.catchPose(duration, duration)
			near(reach, 0)
			near(absorb, 1)
			near(release, 1)
		end
	end,
	["manual kick keeps the contact pose through the hold on the shared clock"] = function()
		for perfect = 0, 2 do
			local windup = Sequence.windup(perfect)
			local contact = windup - Sequence.ContactHold
			local posed = Sequence.accuracyPose(0.78, Sequence.powerPose(1))
			near(Sequence.strikePose(0, windup, posed), posed)
			near(Sequence.strikePose(contact, windup, posed), 0.42)
			near(Sequence.strikePose(windup, windup, posed), 0.42)
			assert(Sequence.strikePose(windup + 0.06, windup, posed) > 0.42)
		end
		near(Sequence.ease(0), 0)
		near(Sequence.ease(1), 1)
		assert(Sequence.returnDuration(180) < Sequence.returnDuration(1800))
	end,
	["accuracy ring contracts and expands with a reachable perfect window"] = function()
		near(Timing.accuracyHeight(-1), 0)
		near(Timing.accuracyHeight(0), 0)
		near(Timing.accuracyHeight(1), 1)
		near(Timing.accuracyHeight(2), 0)
		assert(Timing.accuracyHeight(0.9) == 1, "Perfect is a window, not a single frame")
		assert(Timing.accuracyHeight(1.1) == 1)
		for i = 0, 2000 do
			local t = i / 1000
			local h = Timing.accuracyHeight(t)
			assert(h >= 0 and h <= 1)
			near(h, Timing.accuracyHeight(t + Timing.AccuracyCycle * 100))
			near(h, Timing.accuracyHeight(Timing.AccuracyCycle - t))
			assert(math.abs(Timing.accuracyHeight(t + 0.0001) - h) < 0.001)
		end
	end,
	["two stages normalize into bounded shot power"] = function()
		near(Timing.accuracyMultiplier(0), 0.5)
		near(Timing.accuracyMultiplier(1), 3)
		near(Timing.accuracyMultiplier(-1), 0.5)
		near(Timing.accuracyMultiplier(2), 3)
		near(Timing.combined(1.85, 3), 1.325)
		near(Timing.combined(0.5, 0.5), Timing.MinCombined)
		near(Timing.combined(2, 3), Timing.MaxCombined)
		near(Timing.combined(100, 100), Timing.MaxCombined)
		near(Timing.combined(-1, -1), Timing.MinCombined)
	end,
	["kick scale has exact endpoints and neutral midpoint"] = function()
		near(Timing.multiplier(0), 0.5)
		near(Timing.multiplier(0.5), 1)
		near(Timing.multiplier(1), 2)
		near(Timing.multiplier(-1), 0.5)
		near(Timing.multiplier(2), 2)
		local previous = 0
		for i = 0, 1000 do
			local value = Timing.multiplier(i / 1000)
			assert(value > previous, "Every distinct height increases power")
			previous = value
		end
	end,
	["kick clock repeats and reverses without discontinuities"] = function()
		near(Timing.height(-1), 0)
		near(Timing.height(0), 0)
		near(Timing.height(0.4), 0.5)
		near(Timing.height(0.8), 1)
		near(Timing.height(1.2), 0.5)
		near(Timing.height(1.6), 0)
		for i = 0, 1600 do
			local t = i / 1000
			local h = Timing.height(t)
			assert(h >= 0 and h <= 1)
			near(h, Timing.height(t + Timing.Cycle * 100))
			near(h, Timing.height(Timing.Cycle - t))
			assert(math.abs(Timing.height(t + 0.0001) - h) < 0.001)
		end
	end,
	["kick release accepts latency but rejects fabricated clocks"] = function()
		assert(Timing.validRelease(10, 10.8, 10.9, 0.2))
		assert(not Timing.validRelease(10, 9.99, 10.1, 0.2), "Cannot hit before start")
		assert(not Timing.validRelease(10, 11.1, 10.9, 0.2), "Cannot hit in future")
		assert(not Timing.validRelease(10, 10.1, 10.9, 0.2), "Cannot backdate an entire cycle")
		assert(not Timing.validRelease(10, 0 / 0, 10.9, 0.2))
		assert(not Timing.validRelease(10, math.huge, 10.9, 0.2))
	end,
	["timing effects grow only above neutral power"] = function()
		near(Timing.quality(0.5), 0)
		near(Timing.quality(1), 0)
		near(Timing.quality(1.5), 0.5)
		near(Timing.quality(2), 1)
	end,
}
