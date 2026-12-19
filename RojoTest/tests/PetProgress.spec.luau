--!strict
local Pets = require("../src/shared/Core/PetProgress")
local Data = require("../src/shared/Core/ProfileData")
local Craft = require("../src/shared/Core/PetCrafting")
local Net = require("../src/shared/Net")
local function fixture(): any
	local d = Data.fresh()
	d.equipped = { "1", "2", "3" }
	for i = 1, 4 do
		table.insert(d.pets, {
			uid = tostring(i),
			id = "Cactus",
			name = "Cactus",
			rarity = "Common",
			boost = 1 + i,
			mutation = "Frost",
			xp = 5,
		})
	end
	return d
end
return {
	["levels use launch roster, cap XP and never compound the base"] = function()
		local d = fixture()
		for i = 1, 50 do
			assert(Pets.level({ xp = Pets.threshold(i) }) == i)
		end
		local changed, events = Pets.earn(d, { "1", "2" }, 3)
		assert(changed and #events == 2 and d.pets[1].xp == 9 and d.pets[3].xp == 5)
		assert(math.abs(Pets.boost(d.pets[1]) - 2.01) < 0.00001 and d.pets[1].boost == 2)
		d.pets[1].xp = Pets.MaxXP - 1
		Pets.earn(d, { "1" }, 2)
		assert(d.pets[1].xp == Pets.MaxXP and not Pets.earn(d, { "1" }, 0))
	end,
	["synergies and guarded swap match the comparison"] = function()
		local d = fixture()
		for id in Pets.Synergies do
			for _, pet in d.pets do
				pet.mutation = id
			end
			assert(Pets.bonuses(d) == Pets.Synergies[id])
		end
		for i, pet in d.pets do
			pet.mutation = if i < 4 then "Frost" else "Storm"
		end
		local a, b, out, bonus = Pets.compare(d, "4")
		assert(a == 7 * 1.15 and b == 10 and out == "1" and not bonus)
		assert(not Pets.replace(d, "4", "2") and Pets.replace(d, "4", "1") and not Pets.bonuses(d))
		assert(not Pets.replace(d, "4", "4"))
	end,
	["protected pets survive reload and cannot be consumed"] = function()
		local d = fixture()
		d.equipped = {}
		d.petMaterial = 100
		d.pets[1].locked = true
		local catalog = {
			stones = { Pebble = true },
			trails = { None = true },
			pets = {
				Cactus = { name = "Cactus", rarity = "Common", boost = 1.15 },
			},
		}
		d = Data.normalize(d, catalog)
		assert(d.pets[1].locked and d.pets[1].xp == 5 and d.variants.Cactus.Frost)
		assert(
			not Craft.salvage(d, "1") and not Craft.mutate(d, "1", 0, 0.5) and not Craft.fuse(d, { "2", "1" }, 0, 0.5)
		)
		assert(#d.pets == 4 and d.petMaterial == 100)
	end,
	["index ignores duplicate pools and pays once per threshold"] = function()
		local d = fixture()
		local config = {
			eggsForWorld = function()
				return { { id = "A" } }
			end,
			eggPets = function()
				return { { id = "A" }, { id = "B" }, { id = "C" }, { id = "D" } }
			end,
		}
		for i, id in { "A", "B", "C", "D" } do
			local key = tostring(25 * i)
			assert(Pets.claim(d, config, key) == 0)
			d.discoveredPets[id] = true
			assert(Pets.claim(d, config, key) == Pets.Rewards[key] and Pets.claim(d, config, key) == 0)
		end
	end,
	["pet requests reject forged flags rewards and replacements"] = function()
		assert(Net.validAction("PetLock", "1", false) and not Net.validAction("PetLock", "1", 1))
		assert(Net.validAction("ReplacePet", "4", "1") and not Net.validAction("ReplacePet", "4", {}))
		assert(Net.validAction("ClaimPetIndex", "25", nil) and not Net.validAction("ClaimPetIndex", "100", 100))
	end,
}
