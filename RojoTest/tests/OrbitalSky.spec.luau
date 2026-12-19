--!strict
local Sky = require("../src/shared/Core/OrbitalSky")

local function opacity(depth: number, index: number): number
	local first, second, blend = Sky.transition(depth, 8)
	return if index == first then 1 - blend elseif index == second then blend else 0
end

return {
	["planetary fades are balanced at every seam and continuous between blends"] = function()
		for seam = 1, 7 do
			assert(math.abs(opacity(seam, seam) - 0.5) < 1e-8)
			assert(math.abs(opacity(seam, seam + 1) - 0.5) < 1e-8)
			assert(opacity(seam - 0.4, seam) == 1)
			assert(opacity(seam + 0.4, seam + 1) == 1)
			for index = 1, 8 do
				assert(opacity(seam + 0.5 - 1e-5, index) == opacity(seam + 0.5 + 1e-5, index))
			end
		end
	end,
	["a fast fly-through still samples several intermediate frames in each fade"] = function()
		local depthPerFrame = 1600 / 324 / 30
		for seam = 1, 7 do
			local previous, intermediate = 0, 0
			for frame = -3, 3 do
				local weight = opacity(seam + frame * depthPerFrame, seam + 1)
				assert(weight >= previous and weight - previous < 0.35)
				if weight > 0 and weight < 1 then
					intermediate += 1
				end
				previous = weight
			end
			assert(intermediate >= 4 and previous == 1)
		end
	end,
	["the lobby and solar finish clamp without fading to a different planet"] = function()
		assert(opacity(-0.2, 1) == 1 and opacity(0, 1) == 1)
		assert(opacity(8.7, 8) == 1)
		assert(Sky.sunOpacity(6.9) == 0 and Sky.sunOpacity(7.8) == 1)
		assert(Sky.mercuryOpacity(7.3) == 1 and Sky.mercuryOpacity(7.7) == 0)
	end,
}
