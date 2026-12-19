--!strict
local SuperKick = require("./SuperKick")

local ShotSpin = {}
local LAUNCH_SPEED = 4.35
local CONTACT_SPEEDS = { 2.05, 1.45, 1.08, 0.76, 0.49, 0.30, 0.13, 0 } -- turns per second
local FINAL_ROLL_FRACTION = 0.65
local PI = math.pi

type Segment = { start: number, inverseSpan: number, angle: number, mean: number, wave: number }
export type Profile = {
	launch: Segment,
	launchEnd: number,
	bounces: { Segment },
	stopTime: number,
	finalAngle: number,
}

local function contactSpeed(index: number, count: number): number
	local key = 1 + index / count * (#CONTACT_SPEEDS - 1)
	local first = math.floor(key)
	local rate = CONTACT_SPEEDS[first]
	return rate + ((CONTACT_SPEEDS[first + 1] or rate) - rate) * (key - first)
end

function ShotSpin.build(duration: number, bounceCount: number, slope: number?, endAt: number?): Profile
	local angle = 0
	local function segment(start: number, finish: number, fromSpeed: number, toSpeed: number): Segment
		local span = finish - start
		local mean = PI * span * (fromSpeed + toSpeed)
		local result = {
			start = start,
			inverseSpan = if span > 0 then 1 / span else 0,
			angle = angle,
			mean = mean,
			wave = span * (fromSpeed - toSpeed),
		}
		angle += mean
		return result
	end

	local firstContact = duration * SuperKick.timeAt(1 / bounceCount, slope)
	local launchEnd = math.min(0.27, firstContact * 0.48)
	local launch = segment(0, launchEnd, LAUNCH_SPEED, contactSpeed(0, bounceCount))
	local bounces = table.create(bounceCount)
	local start = launchEnd
	local stopTime = duration
	for index = 1, bounceCount do
		local finish = duration * SuperKick.timeAt(index / bounceCount, slope)
		if index == bounceCount then
			local flightEnd = math.clamp(endAt or duration, start, duration)
			stopTime = start + (flightEnd - start) * FINAL_ROLL_FRACTION
			finish = stopTime
		end
		bounces[index] = segment(start, finish, contactSpeed(index - 1, bounceCount), contactSpeed(index, bounceCount))
		start = finish
	end
	return { launch = launch, launchEnd = launchEnd, bounces = bounces, stopTime = stopTime, finalAngle = angle }
end

-- Integrate the cosine speed ramp from the shot clock. Skipped frames cannot
-- change the angle, and a bounce blends speeds without resetting orientation.
function ShotSpin.angle(profile: Profile, elapsed: number, contactProgress: number): number
	if elapsed <= 0 then
		return 0
	end
	if elapsed >= profile.stopTime then
		return profile.finalAngle
	end
	local segment = profile.launch
	if elapsed >= profile.launchEnd then
		local count = #profile.bounces
		local index = math.clamp(math.floor(contactProgress * count) + 1, 1, count)
		segment = profile.bounces[index]
	end
	local phase = math.clamp((elapsed - segment.start) * segment.inverseSpan, 0, 1)
	return segment.angle + segment.mean * phase + segment.wave * math.sin(PI * phase)
end

return ShotSpin
