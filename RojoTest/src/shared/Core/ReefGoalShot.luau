--!strict
local ReefGoalShot = {
	Brake = 0.78,
	Hold = 0.38,
	Pull = 0.83,
	Cover = 0.36,
	Reveal = 0.72,
}

function ReefGoalShot.entryTime(hoverAt: number): number
	return hoverAt + ReefGoalShot.Hold + ReefGoalShot.Pull
end

function ReefGoalShot.ease(progress: number): number
	local t = math.clamp(progress, 0, 1)
	return t * t * t * (10 + t * (-15 + 6 * t))
end

-- Cubic Hermite path weights. The first tangent is the incoming velocity
-- multiplied by the brake duration. The stationary end has no tangent.
function ReefGoalShot.brakeWeights(hoverAge: number): (number, number)
	local t = math.clamp(1 + hoverAge / ReefGoalShot.Brake, 0, 1)
	return t * t * (3 - 2 * t), t * (1 - t) ^ 2
end

function ReefGoalShot.pullProgress(hoverAge: number): number
	local t = math.clamp((hoverAge - ReefGoalShot.Hold) / ReefGoalShot.Pull, 0, 1)
	return t * t * t * (3 - 2 * t)
end

-- A short shot cannot borrow the extra runway for the presentation.
function ReefGoalShot.flightDistance(scored: number, referenceLimit: number, physicalLimit: number): number
	return if scored >= math.min(referenceLimit, physicalLimit) then physicalLimit else scored
end

-- Coordinates are relative to the portal plane; +Z faces the playing field.
function ReefGoalShot.crossing(
	startX: number,
	startZ: number,
	deltaX: number,
	deltaZ: number,
	halfWidth: number,
	ballRadius: number
): (number?, number?)
	if startZ <= 0 or deltaZ >= 0 then
		return nil, nil
	end
	local alpha = -startZ / deltaZ
	local x = startX + deltaX * alpha
	if alpha > 1 or math.abs(x) + ballRadius > halfWidth then
		return nil, nil
	end
	return alpha, x
end

return ReefGoalShot
