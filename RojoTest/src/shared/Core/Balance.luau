--!strict
local Pets = require("./PetProgress")
-- Economy tuning only. All amounts are per second, Wins, or additive bonuses.
local PremiumOffers = require("./PremiumOffers")
local Balance = {}
Balance.Version = 3
Balance.TrainingSkillPerSecond = 10
Balance.BubbleInterval = 14
Balance.FriendBonus = 0.1
Balance.SkillPassMultiplier = 2
Balance.WinsPerDistance = 8
Balance.Timing = {
	Minimum = 0.85,
	PowerBonus = 0.25,
	AccuracyBonus = 0.25,
	PowerMinimum = 0.5,
	PowerMaximum = 2,
	AccuracyMinimum = 0.5,
	AccuracyMaximum = 3,
}
Balance.FreeBubble = { Minimum = 5, Maximum = 15, Step = 0.1 }
Balance.BallTrainingBonuses = { 1, 2, 3, 5, 9, 15, 25, 40, 65, 100 }
Balance.PetBoosts = { 1.15, 1.3, 1.6, 2.2 }
Balance.PetWeights = { 5500, 3000, 1400, 100 }
-- Five-pet pools reserve part of the standard Rare weight for Epic.
Balance.EpicPetWeight = 400
Balance.SolarEpicBoost = 1.9
Balance.EggTiers = { Common = 1, Uncommon = 1.8, Rare = 3, Rainbow = 4.5, SolarCrown = 7, Pearl = 7 }
Balance.OceanPetBonus = 3
Balance.BallPrices = {
	[1] = { 0, 120, 600, 1700, 3750, 7500, 14500, 26500, 48000, 97500 },
	[2] = { 0, 560, 3000, 8000, 17500, 36000, 69000, 125000, 230000, 455000 },
	[3] = { 0, 1750, 8750, 23000, 52500, 105000, 200000, 370000, 685000, 1365000 },
}
Balance.EggPrices = {
	[1] = { 80, 750, 4000, 16000, 55000 },
	[2] = { 350, 3500, 17500, 70000, 235000 },
	[3] = { 1050, 10500, 50000, 200000, 700000 },
}
Balance.ShopDistances = { 0, 1000, 3500, 8000, 15000 }
Balance.LaneRebirths = {
	[2] = { 0, 20, 25, 30, 35, 40, 45 },
}
Balance.LanePrices = {
	[3] = { 0, 2500, 10000, 26000, 65000, 160000, 370000 },
}

function Balance.manualBest(data: any): number
	return data.worldBest and data.worldBest[tostring(data.world)] or 0
end

function Balance.nextShopDistance(best: number): number?
	for _, distance in Balance.ShopDistances do
		if distance > best then
			return distance
		end
	end
	return nil
end

function Balance.shopUnlocked(data: any, requiredDistance: number): boolean
	return Balance.manualBest(data) >= requiredDistance
end

function Balance.laneRebirthRequirement(world: number, index: number, defaultRebirths: number): number
	local requirements = Balance.LaneRebirths[world]
	return (requirements and requirements[index]) or defaultRebirths
end

function Balance.laneUnlocked(data: any, index: number, requiredRebirths: number): boolean
	if Balance.LanePrices[data.world] then
		return index <= (data.worldLanes and data.worldLanes[tostring(data.world)] or 1)
	end
	return data.rebirths >= Balance.laneRebirthRequirement(data.world, index, requiredRebirths)
end

function Balance.trainingLaneUnlocked(data: any, index: number, requiredRebirths: number): boolean
	local premium = PremiumOffers.lane(data.world, index)
	if premium then
		return data.perks ~= nil and data.perks[premium.key] == true
	end
	return Balance.laneUnlocked(data, index, requiredRebirths)
end

function Balance.trainingLaneMultiplier(data: any, lanes: any, index: number): number
	local premium = PremiumOffers.lane(data.world, index)
	if premium and premium.fixedMultiplier then
		return premium.fixedMultiplier
	end
	if not premium and index ~= PremiumOffers.LaneIndex - 1 then
		return lanes[index].multiplier
	end
	local formerLast = lanes[PremiumOffers.LaneIndex]
	local best = 1
	if Balance.laneUnlocked(data, PremiumOffers.LaneIndex, formerLast.rebirths) then
		best = formerLast.multiplier
	else
		for i = PremiumOffers.LaneIndex - 1, 1, -1 do
			if Balance.laneUnlocked(data, i, lanes[i].rebirths) then
				best = lanes[i].multiplier
				break
			end
		end
	end
	return if premium then best * PremiumOffers.Bonus else math.max(best, lanes[index].multiplier)
end
-- x10 in Football City's Rainbow Egg before forms/mutations.
Balance.Secret = { Weight = 5, BaseBoost = 3 }
Balance.Crafting = {
	Yield = { Common = 1, Uncommon = 2, Rare = 4, Epic = 4, Legendary = 12 },
}
-- Form weights are conditional on success; odds() combines them with material count.
Balance.FusionCount = 5
Balance.CraftCooldown = 5
Balance.Forms = {
	Normal = { multiplier = 1 },
	Golden = { multiplier = 2 },
	Diamond = { multiplier = 4 },
	Rainbow = { multiplier = 8 },
}
Balance.FormOutcomes = {
	Normal = { { id = "Golden", weight = 9890 }, { id = "Diamond", weight = 100 }, { id = "Rainbow", weight = 10 } },
	Golden = { { id = "Diamond", weight = 9950 }, { id = "Rainbow", weight = 50 } },
	Diamond = { { id = "Rainbow", weight = 10000 } },
}
Balance.MutationCost = 10
Balance.Mutations = {
	{ id = "Wind", multiplier = 1.25, weight = 5500 },
	{ id = "Frost", multiplier = 1.35, weight = 2800 },
	{ id = "Flame", multiplier = 1.5, weight = 1200 },
	{ id = "Storm", multiplier = 1.75, weight = 450 },
	{ id = "Cosmic", multiplier = 2, weight = 50 },
}
Balance.Gifts = {
	{ time = 60, wins = 20, skill = 20 },
	{ time = 180, wins = 40, skill = 40 },
	{ time = 300, wins = 60, skill = 60 },
	{ time = 600, wins = 100, skill = 100 },
	{ time = 900, wins = 150, skill = 150 },
	{ time = 1800, wins = 250, skill = 250 },
}
-- Lifetime objectives, claimed once. Required zones use actual scene crossings.
Balance.Challenges = {
	{ id = "first-kick", title = "Make a manual kick", zone = 1, hits = 1, timing = 0, wins = 40, material = 1 },
	{ id = "zone-2", title = "Reach zone 2 twice", zone = 2, hits = 2, timing = 0, wins = 120, material = 2 },
	{
		id = "zone-3",
		title = "Two accurate kicks to zone 3",
		zone = 3,
		hits = 2,
		timing = 1.2,
		wins = 250,
		material = 3,
	},
	{ id = "zone-4", title = "Reach zone 4 three times", zone = 4, hits = 3, timing = 0, wins = 500, material = 4 },
	{
		id = "zone-5",
		title = "Two accurate kicks to zone 5",
		zone = 5,
		hits = 2,
		timing = 1.2,
		wins = 800,
		material = 5,
	},
	{ id = "zone-6", title = "Reach zone 6 three times", zone = 6, hits = 3, timing = 0, wins = 1200, material = 6 },
	{
		id = "zone-7",
		title = "Two accurate kicks to zone 7",
		zone = 7,
		hits = 2,
		timing = 1.2,
		wins = 1800,
		material = 8,
	},
	{
		id = "zone-8",
		title = "Three accurate kicks to zone 8",
		zone = 8,
		hits = 3,
		timing = 1.2,
		wins = 2500,
		material = 10,
	},
}

function Balance.petBoost(base: number, egg: string, world: number): number
	local bonus = (base - 1) * (Balance.EggTiers[egg] or 1) * (if world == 2 then Balance.OceanPetBonus else 1)
	return 1 + bonus
end

function Balance.trainingMultiplier(data: any, ballBonus: number, friends: number?, worldReward: number?): number
	local bonus, active = Pets.team(data)
	local additive = 1 + ballBonus + bonus
	return additive
		* (if active then Pets.Synergies[active].skill or 1 else 1)
		* (1 + data.rebirths)
		* (if data.perks.DoubleSkill then Balance.SkillPassMultiplier else 1)
		* (1 + (friends or 0) * Balance.FriendBonus)
		* (worldReward or 1)
end

return Balance
