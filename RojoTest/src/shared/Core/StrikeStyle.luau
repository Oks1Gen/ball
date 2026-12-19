--!strict
local Pets = require("./PetProgress")
local Style = {}
function Style.nextCombo(previous: number?, perfect: number, manual: boolean): number
	if not manual then
		return previous or 0
	end
	return if perfect > 0 then (previous or 0) + 1 else 0
end
function Style.tier(count: number): number
	return if count >= 10 then 4 elseif count >= 5 then 3 elseif count >= 3 then 2 elseif count >= 2 then 1 else 0
end
-- Majority wins. For a tie, use the first equipped mutated pet.
function Style.element(data: any): string?
	local tally: { [string]: number } = {}
	local best = 0
	local winner: string? = nil
	for _, uid in data.equipped do
		local pet = Pets.find(data, uid)
		local key = pet and pet.mutation
		if key and Pets.Synergies[key] then
			tally[key] = (tally[key] or 0) + 1
			if tally[key] > best then
				best = tally[key]
				winner = key
			end
		end
	end
	return winner
end
return Style
