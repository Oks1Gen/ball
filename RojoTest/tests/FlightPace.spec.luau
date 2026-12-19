--!strict
local Pace = require("../src/shared/Core/FlightPace")

return {
	["pace is zero for slow shots and one for the fastest"] = function()
		assert(Pace.factor(0) == 0)
		assert(Pace.factor(Pace.Slow) == 0)
		assert(Pace.factor(Pace.Fast) == 1)
		assert(Pace.factor(1000) == 1)
		local middle = Pace.factor((Pace.Slow + Pace.Fast) / 2)
		assert(math.abs(middle - 0.5) < 1e-9)
	end,
	["flight keeps exact server contacts and clamps late frames"] = function()
		for contact = 0, 7 do
			assert(Pace.progress(contact / 7) == contact / 7)
		end
		assert(Pace.progress(-0.1) == 0 and Pace.progress(1.1) == 1)
	end,
	["forward speed never drops or surges across a bounce"] = function()
		for _, fps in { 15, 30, 60, 144 } do
			local steps = fps * 4
			for i = 1, steps do
				local delta = Pace.progress(i / steps) - Pace.progress((i - 1) / steps)
				assert(math.abs(delta * steps - 1) < 1e-8)
			end
		end
	end,
}
