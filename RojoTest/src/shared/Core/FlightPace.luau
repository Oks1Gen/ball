--!strict
-- Speed affects presentation only. Contacts use the server clock.
local Pace = {}

-- Average ball speed (studs/s) where speed effects start and where they peak. Scaled with World1
-- (0.6 since 2026-11-03), so a shot of the same length in metres gets the same effects.
Pace.Slow = 42
Pace.Fast = 120

-- 0 for a slow shot, 1 for the fastest ones.
function Pace.factor(studsPerSecond: number): number
	return math.clamp((studsPerSecond - Pace.Slow) / (Pace.Fast - Pace.Slow), 0, 1)
end

-- Preserve uniform forward speed through every bounce, including portal approach.
function Pace.progress(alpha: number): number
	return math.clamp(alpha, 0, 1)
end
return Pace
