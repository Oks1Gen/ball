--!strict
local Style = require("../src/shared/Core/StrikeStyle")
return {
	["manual streak counts shots and ignores automatic kicks"] = function()
		assert(
			Style.nextCombo(nil, 2, true) == 1
				and Style.nextCombo(4, 0, false) == 4
				and Style.nextCombo(4, 0, true) == 0
		)
		for n, tier in { 0, 1, 2, 2, 3, 3, 3, 3, 3, 4, 4 } do
			assert(Style.tier(n) == tier)
		end
	end,
	["element prefers majority then equipped order"] = function()
		local d: any = {
			equipped = { "2", "1", "3" },
			pets = {
				{ uid = "1", mutation = "Wind" },
				{ uid = "2", mutation = "Cosmic" },
				{ uid = "3", mutation = "Frost" },
			},
		}
		assert(Style.element(d) == "Cosmic")
		d.pets[3].mutation = "Wind"
		assert(Style.element(d) == "Wind")
		d.equipped = {}
		assert(not Style.element(d))
	end,
}
