--!strict
local Audio = require("../src/client/Modules/WorkshopAudio")

return {
	["workshop audio uses the fanfare for every mutation and only misses on failed fusion"] = function()
		for _, mutation in { "Wind", "Frost", "Flame", "Cosmic", "Storm" } do
			assert(Audio.outcome("Mutation", mutation) == "win")
		end
		for _, form in { "Golden", "Diamond", "Rainbow" } do
			assert(Audio.outcome("Fusion", form) == "win")
		end
		assert(Audio.outcome("Fusion", "Fail") == "miss")
	end,
	["roulette follows the recorded clicks and coasts to rest at all spin durations"] = function()
		for _, duration in { 5.65, 5.92, 6.25 } do
			assert(Audio.progress(0, duration) == 0 and Audio.progress(duration, duration) == 1)
			assert(Audio.progress(duration + 2, duration) == 1)
			local previous, velocity = 0, math.huge
			for i = 1, 600 do
				local t = duration * i / 600
				local x = Audio.progress(t, duration)
				assert(x > previous and x - previous <= velocity + 1e-8)
				velocity = x - previous
				previous = x
			end
			assert(velocity < 0.00001)
			assert(math.abs(Audio.position(duration, duration) - 3.955) < 0.04)
			assert(Audio.position(0, duration) < 0.04)
		end
	end,
}
