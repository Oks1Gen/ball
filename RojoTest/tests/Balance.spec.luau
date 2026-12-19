--!strict
local Balance = require("../src/shared/Core/Balance")
local Craft = require("../src/shared/Core/PetCrafting")
local Challenges = require("../src/shared/Core/Challenges")
local Migration = require("../src/shared/Core/PetMigration")
local Data = require("../src/shared/Core/ProfileData")
local Economy = require("../src/shared/Core/Economy")
local Course = require("../src/shared/Core/CourseProgress")
local Timing = require("../src/shared/Core/KickTiming")
local Boost = require("../src/shared/Core/TrainingBoost")
local Rewards = require("../src/shared/Core/ReturnRewards")
local function near(a: number, b: number)
	assert(math.abs(a - b) < 1e-7, tostring(a) .. " != " .. tostring(b))
end
return {
	["starter training opens both gates at their own pace"] = function()
		local data = Data.fresh()
		data.wins = 1000000000
		assert(not Course.canTravel(data, 2) and not Course.canTravel(data, 3))
		assert(Course.Worlds[1].seconds == 1500 and Course.Worlds[2].seconds == 2400)
		for world, route in Course.Worlds do
			data.world = world
			for _ = 1, route.seconds - 1 do
				Course.add(data, 1)
			end
			assert(not Course.canTravel(data, world + 1))
			Course.add(data, 1)
			assert(Course.canTravel(data, world + 1))
			assert(Course.power(data) == route.requiredPower)
		end
		assert(data.wins == 1000000000)
	end,
	["only a small amount of Football City power carries to Ocean Depths"] = function()
		local data = Data.fresh()
		Course.add(data, 10 ^ 6)
		data.skill = 10 ^ 12
		data.world = 2
		local route = Course.Worlds[2]
		near(Course.power(data) / route.requiredPower, 0.0025)
		local ratio = Economy.shotRatio(Course.power(data), 1, route.requiredPower)
		assert(Economy.shotDistance(ratio, 18000) < 1500)
		assert(not Course.canTravel(data, 3))
	end,
	["course practice is independent of rewards and preserved in older profiles"] = function()
		local catalog = { stones = {}, trails = {}, pets = {} }
		local data = Data.normalize({}, catalog)
		local football = Course.Worlds[1]
		Course.add(data, football.seconds / 2)
		near(assert(Course.fraction(data, 1)), 0.5)
		data.skill = 10 ^ 9
		local restored = Data.normalize(data, catalog)
		near(Course.power(restored), Course.power(data))
		assert(not Course.canTravel(restored, 2))
		local legacy = Data.normalize({ oceanUnlocked = true, skill = football.requiredPower }, catalog)
		assert(Course.canTravel(legacy, 2) and Course.canTravel(legacy, 3))
		assert(Course.power(legacy) == football.requiredPower)
		assert(not Course.canTravel(Data.resetProgress(legacy), 2))
		local previous = Data.normalize({ courseTime = { football = 570, ocean = 2340 } }, catalog)
		near(assert(Course.fraction(previous, 1)), 0.5)
		assert(Course.canTravel(previous, 3))
		near(assert(Course.fraction(Data.normalize(previous, catalog), 1)), 0.5)
	end,
	["world shops and training keep independent records and starter equipment"] = function()
		local catalog = { stones = { Pebble = true, Smooth = true }, trails = {}, pets = {} }
		local data = Data.normalize({ world = 2, stone = "Smooth", stones = { Smooth = true } }, catalog)
		assert(data.world == 1 and data.stone == "Smooth")
		data.worldBest["1"] = 15000
		Data.changeWorld(data, 2)
		assert(data.stone == "Pebble" and data.stones.Pebble and not data.stones.Smooth)
		assert(not Balance.shopUnlocked(data, 1000) and not Balance.laneUnlocked(data, 2, 0))
		data.stones.Smooth, data.stone = true, "Smooth"
		data.worldBest["2"] = 1000
		local rejoined = Data.normalize(data, catalog)
		assert(rejoined.world == 1 and rejoined.stone == "Smooth")
		Data.changeWorld(rejoined, 2)
		assert(rejoined.stone == "Smooth" and Balance.shopUnlocked(rejoined, 1000))
		Data.changeWorld(rejoined, 3)
		assert(rejoined.stone == "Pebble" and not Balance.shopUnlocked(rejoined, 1000))
		assert(not Balance.laneUnlocked(rejoined, 2, 0))
		rejoined.wins = 2550
		assert(not Data.unlockLane(rejoined, 2) and rejoined.wins == 2550)
		rejoined.worldPractice["3"] = 1
		assert(Data.unlockLane(rejoined, 2) and rejoined.wins == 50)
		assert(not Data.unlockLane(rejoined, 2) and rejoined.wins == 50)
		local restored = Data.normalize(rejoined, catalog)
		Data.changeWorld(restored, 3)
		assert(Balance.laneUnlocked(restored, 2, 99) and not Balance.laneUnlocked(restored, 3, 0))
		assert(restored.worldPractice["3"] == 1)
	end,
	["the next shop target follows the local manual record"] = function()
		local data = Data.fresh()
		data.best = 17900
		data.worldBest["1"] = 15000
		assert(Balance.manualBest(data) == 15000 and Balance.nextShopDistance(15000) == nil)
		Data.changeWorld(data, 2)
		assert(Balance.manualBest(data) == 0 and Balance.nextShopDistance(0) == 1000)
		assert(not Balance.shopUnlocked(data, 1000))
		data.worldBest["2"] = 1000
		assert(Balance.shopUnlocked(data, 1000) and Balance.nextShopDistance(Balance.manualBest(data)) == 3500)
		assert(Balance.manualBest({ world = 1, best = 10000 }) == 0)
	end,
	["Ocean Depths training requires rebirths at each lane threshold"] = function()
		local data = Data.fresh()
		data.world = 2
		data.wins = 1000000
		data.worldLanes["2"], data.worldPractice["2"] = 7, 7
		assert(Balance.laneUnlocked(data, 1, 0))
		for i, threshold in { 20, 25, 30, 35, 40, 45 } do
			local index = i + 1
			assert(Balance.laneRebirthRequirement(2, index, 0) == threshold)
			data.rebirths = threshold - 1
			assert(not Balance.laneUnlocked(data, index, 0))
			data.rebirths = threshold
			assert(Balance.laneUnlocked(data, index, 0))
		end
		data.worldLanes["2"], data.worldPractice["2"] = 1, 0
		assert(not Data.unlockLane(data, 2) and data.wins == 1000000)
		assert(Balance.laneUnlocked(data, 7, 0) and data.rebirths == 45)
	end,
	["ball and pet bonuses add before unchanged rebirth multiplier"] = function()
		local d = Data.fresh()
		d.pets = { { uid = "a", boost = 2 }, { uid = "b", boost = 1.5 } }
		d.equipped = { "a", "b" }
		near(Balance.trainingMultiplier(d, 5), 7.5)
		d.rebirths = 3
		d.perks.DoubleSkill = true
		near(Balance.trainingMultiplier(d, 5, 2, 3), 7.5 * 4 * 2 * 1.2 * 3)
		assert(Economy.rebirthRequirement(0) == 50000 and Economy.rebirthRequirement(1) == 80000)
		near(
			Rewards.offlineRate(d, { { multiplier = 1, rebirths = 0 } }, 5),
			7.5 * 4 * 2 * Balance.TrainingSkillPerSecond * Rewards.OfflineFraction
		)
	end,
	["timing cannot skip the course at twenty thousand Skill"] = function()
		local weak = Economy.shotDistance(Economy.shotRatio(20000, Timing.MinCombined, 1000000), 17897)
		local perfect = Economy.shotDistance(Economy.shotRatio(20000, Timing.MaxCombined, 1000000), 17897)
		local neutral = Economy.shotDistance(Economy.shotRatio(20000, 1, 1000000), 17897)
		assert(weak > 2800 and weak < neutral and perfect < 4000 and perfect > neutral)
		assert(Boost.Interval == 14)
		for i = 0, 25 do
			local offer = Boost.offer(73123, i)
			assert(offer.product or (offer.multiplier >= 5 and offer.multiplier <= 15))
		end
	end,
	["secret occupies exactly five of ten thousand equally likely outcomes"] = function()
		local pool = {}
		for i, weight in Balance.PetWeights do
			table.insert(pool, {
				id = tostring(i),
				name = tostring(i),
				rarity = "Common",
				boost = 1,
				weight = weight - (if i == 3 then Balance.Secret.Weight else 0),
			})
		end
		table.insert(
			pool,
			{ id = "secret", name = "Secret", rarity = "Secret", boost = 1, weight = Balance.Secret.Weight }
		)
		assert(Economy.totalWeight(pool) == 10000)
		local count = 0
		for roll = 1, 10000 do
			if Economy.rollPet(pool, roll).id == "secret" then
				count += 1
			end
		end
		assert(count == 5)
	end,
	["normal pet migration is idempotent and preserves paid and custom boosts"] = function()
		local def = { boost = 2.2 }
		local pet = { id = "CrystalCat", boost = 120 }
		local migrated = Migration.fields(pet, def)
		near(migrated.boost, 6.4)
		migrated.id = pet.id
		near(Migration.fields(migrated, def).boost, 6.4)
		near(Migration.fields({ id = "AdminDragon", boost = 25 }, { boost = 25 }).boost, 25)
		near(Migration.fields({ id = "CrystalCat", boost = 123.45 }, def).boost, 123.45)
		near(Migration.fields({ id = "CrystalCat", boost = 360 }, def).boost, 17.2)
	end,
	["recycling never consumes equipped secret or paid pets and duplicate uid pays once"] = function()
		local d = Data.fresh()
		d.pets = { { uid = "a", id = "Cactus", rarity = "Common", boost = 1.15 } }
		d.equipped = { "a" }
		assert(not Craft.salvage(d, "a") and #d.pets == 1)
		d.equipped = {}
		assert(Craft.salvage(d, "a") and d.petMaterial == 1 and #d.pets == 0)
		assert(not Craft.salvage(d, "a") and d.petMaterial == 1)
		for _, pet in
			{
				{ uid = "s", id = "EclipseCat", rarity = "Secret", boost = 7.75 },
				{ uid = "p", id = "AdminDragon", rarity = "Mythic", boost = 25 },
			}
		do
			d.pets = { pet }
			assert(not Craft.salvage(d, pet.uid))
		end
	end,
	["challenge rewards require authoritative manual hits and cannot pay twice across reload"] = function()
		local d = Data.fresh()
		Challenges.shot(d, 1, 8, Timing.MaxCombined, false)
		assert(not Challenges.claim(d, "first-kick"))
		Challenges.shot(d, 1, 1, 1, true)
		assert(Challenges.claim(d, "first-kick"))
		assert(d.wins == 40 and d.petMaterial == 1)
		local catalog = { stones = { Pebble = true }, trails = { None = true }, pets = {} }
		d = Data.normalize(d, catalog)
		assert(not Challenges.claim(d, "first-kick") and d.wins == 40)
		d.world = 2
		assert(not Challenges.claim(d, "first-kick"))
		Challenges.shot(d, 2, 1, 1, true)
		assert(Challenges.claim(d, "first-kick") and d.wins == 80)
	end,
	["accurate zone challenges reject weak shots and bound malformed saved counts"] = function()
		local d = Data.fresh()
		for _ = 1, 20 do
			Challenges.shot(d, 1, 8, 1, true)
		end
		assert(not Challenges.claim(d, "zone-3"))
		for _ = 1, 2 do
			Challenges.shot(d, 1, 3, 1.25, true)
		end
		assert(Challenges.claim(d, "zone-3"))
		local loaded = Data.normalize({
			petMaterial = 0 / 0,
			challengeProgress = { ["1:zone-3"] = math.huge },
			challengeClaims = { ["1:zone-3"] = "true" },
		}, { stones = {}, trails = {}, pets = {} })
		assert(
			loaded.petMaterial == 0
				and loaded.challengeProgress["1:zone-3"] == 0
				and not loaded.challengeClaims["1:zone-3"]
		)
	end,
}
