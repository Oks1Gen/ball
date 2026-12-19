--!strict
local ShotSpin = require("../src/shared/Core/ShotSpin")
local SuperKick = require("../src/shared/Core/SuperKick")

local COUNT = 7
local TAU = 2 * math.pi

local function sample(profile: ShotSpin.Profile, duration: number, time: number, slope: number?): number
	return ShotSpin.angle(profile, time, SuperKick.progress(time / duration, slope))
end

local function speed(profile: ShotSpin.Profile, duration: number, time: number, slope: number?): number
	local dt = 1e-5
	return (sample(profile, duration, time + dt, slope) - sample(profile, duration, time, slope)) / (TAU * dt)
end

return {
	["the kick starts fast and each contact carries less spin"] = function()
		local duration = 7.8
		local profile = ShotSpin.build(duration, COUNT)
		assert(sample(profile, duration, -0.5) == 0)
		assert(math.abs(speed(profile, duration, 0) - 4.35) < 0.001)
		assert(math.abs(speed(profile, duration, 0.27) - 2.05) < 0.001)
		for contact, expected in { 1.45, 1.08, 0.76, 0.49, 0.30, 0.13 } do
			assert(math.abs(speed(profile, duration, duration * contact / COUNT) - expected) < 0.001)
		end
		assert(profile.stopTime < duration)
		assert(sample(profile, duration, profile.stopTime) == sample(profile, duration, duration + 2))
	end,
	["short and super kicks spin forward smoothly through irregular contacts"] = function()
		for _, shot in { { duration = 2.1, slope = nil }, { duration = 6.47, slope = 8 } } do
			local duration, slope = shot.duration, shot.slope
			local profile = ShotSpin.build(duration, COUNT, slope)
			local priorSpeed = 4.35
			local priorAngle = 0
			for tick = 0, 2500 do
				local time = duration * tick / 2500
				local angle = sample(profile, duration, time, slope)
				local rate = speed(profile, duration, time, slope)
				assert(angle >= priorAngle - 1e-9)
				assert(rate <= priorSpeed + 1e-6 and rate >= -1e-6)
				priorAngle, priorSpeed = angle, rate
			end
			for contact = 1, COUNT - 1 do
				local time = duration * SuperKick.timeAt(contact / COUNT, slope)
				local before = speed(profile, duration, time - 1e-5, slope)
				assert(math.abs(before - speed(profile, duration, time, slope)) < 0.001)
			end
		end
	end,
	["portal approach stops the last roll before the hover"] = function()
		local duration = 8
		for _, secondsAfterContact in { 0, 0.01, 0.5 } do
			local hover = duration * (COUNT - 1) / COUNT + secondsAfterContact
			local profile = ShotSpin.build(duration, COUNT, nil, hover)
			assert(profile.stopTime <= hover)
			assert(sample(profile, duration, hover) == profile.finalAngle)
			assert(sample(profile, duration, hover + 0.8) == profile.finalAngle)
		end
	end,
}
