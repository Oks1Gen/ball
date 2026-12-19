--!strict
local Economy = require("../src/shared/Core/Economy")
local Ocean = require("../src/shared/Core/OceanPetPools")

return {
	["all Ocean eggs have distinct species and complete numerical odds"] = function()
		local ids: { [string]: boolean } = {}
		local count = 0
		for egg, pool in Ocean.pools do
			local total = 0
			for _, pet in pool do
				assert(not ids[pet.id], pet.id)
				ids[pet.id] = true
				total += pet.weight
				count += 1
			end
			assert(total == 10000, egg)
			local descriptors = Economy.petDescriptors(pool)
			assert(Economy.rollPet(descriptors, 1).id == pool[1].id)
			assert(Economy.rollPet(descriptors, total).id == pool[#pool].id)
		end
		assert(count == 21 and not ids[Ocean.premium.id])
		assert(Ocean.pools.Rainbow[5].weight == 5 and Ocean.pools.Rainbow[5].rarity == "Secret")
	end,
}
