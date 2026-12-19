--!strict
local Sky = {}

-- Depth is measured in lengths of one sector. Centre the fade on the seam
-- and give fast shots most of a sector to show both planets.
local halfTransition = 0.38

local function smoothstep(value: number): number
	local t = math.clamp(value, 0, 1)
	return t * t * (3 - 2 * t)
end

function Sky.transition(depth: number, sectorCount: number): (number, number, number)
	local first = math.clamp(math.floor(depth + 0.5), 1, sectorCount - 1)
	local blend = smoothstep((depth - first + halfTransition) / (2 * halfTransition))
	return first, first + 1, blend
end

function Sky.mercuryOpacity(depth: number): number
	return 1 - smoothstep((depth - 7.33) / 0.36)
end

function Sky.sunOpacity(depth: number): number
	return smoothstep((depth - 6.9) / 0.85)
end

return Sky
