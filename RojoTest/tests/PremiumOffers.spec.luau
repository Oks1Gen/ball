--!strict
local Balance = require("../src/shared/Core/Balance")
local Data = require("../src/shared/Core/ProfileData")
local PassRewards = require("../src/shared/Core/PassRewards")
local PaidRewards = require("../src/shared/Core/PaidRewards")
local PremiumOffers = require("../src/shared/Core/PremiumOffers")

local lanes = {
	{ multiplier = 1, rebirths = 0 },
	{ multiplier = 2, rebirths = 2 },
	{ multiplier = 4, rebirths = 4 },
	{ multiplier = 8, rebirths = 6 },
	{ multiplier = 16, rebirths = 9 },
	{ multiplier = 32, rebirths = 12 },
	{ multiplier = 64, rebirths = 16 },
}

return {
	["Glitch Arcade and Candy Conveyor have fixed rates and separate access"] = function()
		local data = Data.fresh()
		assert(not Balance.trainingLaneUnlocked(data, 7, 16))
		assert(PassRewards.apply(data, "GlitchArcade"))
		assert(Balance.trainingLaneUnlocked(data, 7, 16))
		assert(Balance.trainingLaneMultiplier(data, lanes, 7) == 24)
		data.rebirths = 16
		assert(Balance.trainingLaneMultiplier(data, lanes, 7) == 24)
		assert(Balance.trainingLaneMultiplier(data, lanes, 6) == 64)
		assert(not PassRewards.apply(data, "GlitchArcade"))
		data.world = 2
		data.rebirths = 45
		assert(not Balance.trainingLaneUnlocked(data, 7, 16))
		assert(Balance.trainingLaneMultiplier(data, lanes, 6) == 64)
		assert(PassRewards.apply(data, "CandyConveyor"))
		assert(Balance.trainingLaneUnlocked(data, 7, 16))
		assert(Balance.trainingLaneMultiplier(data, lanes, 7) == 64)
		data.rebirths = 0
		assert(Balance.trainingLaneMultiplier(data, lanes, 7) == 64)
	end,
	["existing orbital Wins ownership keeps the normal 64x upgrade"] = function()
		local data = Data.fresh()
		data.world = 3
		data.worldLanes["3"] = 7
		assert(Balance.trainingLaneUnlocked(data, 6, 12))
		assert(Balance.trainingLaneMultiplier(data, lanes, 6) == 64)
		assert(not Balance.trainingLaneUnlocked(data, 7, 16))
		assert(PassRewards.apply(data, "GravityRift"))
		assert(Balance.trainingLaneMultiplier(data, lanes, 7) == 80)
	end,
	["each premium shell reserves only the five advertised pets and resumes after a full inventory"] = function()
		for key, roster in
			{
				GildedSunVault = { "EmberPanda", "DawnStag", "ForgeRhino", "SolarCobra", "ZenithPeacock" },
				MoonwakePearl = { "LunarSeal", "PrismBetta", "BloomAnemone", "GlacierHammerhead", "OpalSeaAngel" },
			}
		do
			local data = Data.fresh()
			local catalog = { pets = PremiumOffers.Pets, stones = {}, trails = {} }
			for i = 1, 58 do
				table.insert(data.pets, { uid = tostring(i), id = "HelioGriffin", boost = 29 })
			end
			PaidRewards.reserveEgg(data, key)
			local names = PremiumOffers.rewardNames(PremiumOffers.Eggs[key])
			assert(#names == 5)
			for i, id in roster do
				if i == 3 then
					assert(PaidRewards.claimShowcase(data, "full") == nil)
					data = Data.normalize(data, catalog)
					assert(#data.pets == 60 and data.pets[1].id == "HelioGriffin")
					for _ = 1, 3 do
						table.remove(data.pets, 1)
					end
				end
				local pet = PaidRewards.claimShowcase(data, id)
				assert(pet.id == id and pet.name == names[i] and PaidRewards.isPaid(id))
			end
			assert(not PaidRewards.hasPending(data))
		end
	end,
	["previously reserved sun and ocean pets are still claimable"] = function()
		local pearl = Data.fresh()
		pearl.premiumPetPending = { MoonlaceSeaBunny = 1, TideglassOtter = 1 }
		pearl.adminEggBonusPendingCount = 1
		assert(PaidRewards.hasPending(pearl))
		assert(not pearl.perks.AdminEggPending)
		assert(pearl.adminEggBonusPendingCount == 1)
		assert(PaidRewards.claimShowcase(pearl, "sea-bunny").id == "MoonlaceSeaBunny")
		assert(PaidRewards.claimShowcase(pearl, "otter").id == "TideglassOtter")
		assert(PaidRewards.claimShowcase(pearl, "third") == nil)
		local gold = Data.fresh()
		gold.premiumPetPending = { HelioGriffin = 1, CitrinePangolin = 1 }
		gold.sunVaultPendingCount = 1
		assert(not gold.perks.AdminEggPending and gold.sunVaultPendingCount == 1)
		assert((gold.adminEggBonusPendingCount or 0) == 0)
		local catalog = { pets = { [PremiumOffers.SunPet.id] = PremiumOffers.SunPet }, stones = {}, trails = {} }
		for i = 1, 60 do
			table.insert(gold.pets, { uid = tostring(i) })
		end
		assert(PaidRewards.claimSun(gold, "full") == nil and PaidRewards.hasPending(gold))
		local reloaded = Data.normalize(gold, catalog)
		local phoenix = PaidRewards.claimSun(reloaded, "sun")
		assert(phoenix.id == PremiumOffers.SunPet.id and phoenix.boost == 30 and PaidRewards.isPaid(phoenix.id))
		assert(PaidRewards.claimSun(reloaded, "duplicate") == nil)
		assert(PaidRewards.claimShowcase(reloaded, "griffin").id == "HelioGriffin")
		assert(PaidRewards.claimShowcase(reloaded, "pangolin").id == "CitrinePangolin")
		assert(not PaidRewards.hasPending(reloaded))
	end,
	["Eclipse grants its exact pair and saves the balance of a full inventory"] = function()
		local data = Data.fresh()
		local catalog = { pets = PremiumOffers.Pets, stones = {}, trails = {} }
		for i = 1, 59 do
			table.insert(data.pets, { uid = tostring(i), id = "HelioGriffin", boost = 29 })
		end
		PaidRewards.reserveEgg(data, "Eclipse")
		assert(not data.perks.AdminEggPending and data.adminEggBonusPendingCount == nil)
		assert(PaidRewards.claimShowcase(data, "fennec").id == "UmbraFennec")
		assert(PaidRewards.claimShowcase(data, "full") == nil and PaidRewards.hasPending(data))
		data.premiumPetPending.InventedPet = 7
		local reloaded = Data.normalize(data, catalog)
		assert(reloaded.premiumPetPending.InventedPet == nil and #reloaded.pets == 60)
		table.remove(reloaded.pets, 1)
		local beetle = PaidRewards.claimShowcase(reloaded, "beetle")
		assert(beetle.id == "PulsarBeetle" and PaidRewards.isPaid(beetle.id))
		assert(PaidRewards.claimShowcase(reloaded, "retry") == nil and not PaidRewards.hasPending(reloaded))
	end,
}
