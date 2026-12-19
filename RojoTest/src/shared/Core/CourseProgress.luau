--!strict
local Economy = require("./Economy")

local Course = {}
Course.Worlds = {
	[1] = { key = "football", seconds = 25 * 60, oldSeconds = 19 * 60, entryPower = 0, requiredPower = 1000000 },
	[2] = { key = "ocean", seconds = 40 * 60, oldSeconds = 39 * 60, entryPower = 250000, requiredPower = 100000000 },
}

Course.Version = 2

function Course.fraction(data: any, world: number): number?
	local config = Course.Worlds[world]
	if not config then
		return nil
	end
	return math.clamp((data.courseTime[config.key] or 0) / config.seconds, 0, 1)
end

function Course.power(data: any): number
	local config = Course.Worlds[data.world]
	if not config then
		return data.skill
	end
	local progress = Course.fraction(data, data.world) or 0
	if progress == 1 then
		return config.requiredPower
	end
	local exponent = Economy.ShotDistanceExponent
	local entry = (config.entryPower / config.requiredPower) ^ exponent
	-- Interpolate on the distance curve so each section takes similar practice.
	return config.requiredPower * (entry + (1 - entry) * progress) ^ (1 / exponent)
end

function Course.timeFromPower(world: number, power: number): number
	local config = Course.Worlds[world]
	local exponent = Economy.ShotDistanceExponent
	local entry = (config.entryPower / config.requiredPower) ^ exponent
	local distance = Economy.shotRatio(power, 1, config.requiredPower) ^ exponent
	return math.clamp((distance - entry) / (1 - entry), 0, 1) * config.seconds
end

function Course.add(data: any, seconds: number)
	local config = Course.Worlds[data.world]
	if not config then
		return
	end
	data.courseVersion = Course.Version
	local current = data.courseTime[config.key] or 0
	if current < config.seconds then
		local total = current + seconds
		data.courseTime[config.key] = if total >= config.seconds - 1e-6 then config.seconds else total
	end
end

function Course.canTravel(data: any, destination: number): boolean
	if destination == 1 then
		return true
	elseif destination == 2 then
		return data.oceanUnlocked == true or Course.fraction(data, 1) == 1
	elseif destination == 3 then
		return data.orbitalUnlocked == true or Course.fraction(data, 2) == 1
	end
	return false
end

return Course
