--!strict
local Goal = require("../src/shared/Core/ReefGoalShot")

return {
	["reef portal has a stationary hold and only transfers after the pull reaches its center"] = function()
		local function brakePosition(age: number): number
			local weight, tangent = Goal.brakeWeights(age)
			return 20 * weight + 24 * tangent
		end
		assert(brakePosition(-Goal.Brake) == 0 and brakePosition(0) == 20)
		local dt = 0.0001
		local incoming = brakePosition(-Goal.Brake + dt) / dt
		assert(math.abs(incoming - 24 / Goal.Brake) < 0.01)
		assert((20 - brakePosition(-dt)) / dt < 0.01)
		assert(Goal.pullProgress(0) == 0 and Goal.pullProgress(Goal.Hold) == 0)
		assert(Goal.pullProgress(Goal.Hold + dt) / dt < 0.001)
		local previous = 0
		for i = 1, 100 do
			local value = Goal.pullProgress(Goal.Hold + Goal.Pull * i / 100)
			assert(value > previous)
			previous = value
		end
		assert(math.abs(previous - 1) < 1e-9)
		assert(math.abs(Goal.entryTime(8.0) - (8.0 + Goal.Hold + Goal.Pull)) < 1e-9)
	end,
	["only a scoring-cap shot can use runway remaining from the actual launch spot"] = function()
		assert(Goal.flightDistance(17897, 17897, 17969) == 17969)
		assert(Goal.flightDistance(17896, 17897, 17969) == 17896)
		assert(Goal.flightDistance(17891, 17897, 17891) == 17891)
	end,
	["reef gate accepts a forward crossing inside the mouth at the real plane"] = function()
		local alpha, x = Goal.crossing(-10, 100, 14, -125, 27, 1)
		assert(alpha and math.abs(alpha - 0.8) < 0.00001)
		assert(x and math.abs(x - 1.2) < 0.00001)
		assert(Goal.crossing(26, 100, 0, -100, 27, 1) == 1)
	end,
	["short, reverse, and outside shots cannot enter the reef portal"] = function()
		assert(Goal.crossing(0, 100, 0, -99.9, 27, 1) == nil)
		assert(Goal.crossing(26.01, 100, 0, -125, 27, 1) == nil)
		assert(Goal.crossing(4, -8, 0, 99, 27, 1) == nil)
		assert(Goal.crossing(4, 8, 0, 99, 27, 1) == nil)
	end,
}
