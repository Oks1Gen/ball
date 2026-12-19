--!strict
-- Roblox catalog for this experience. Base prices are metadata; clients display live Roblox prices.
local Economy = require("./Core/Economy")
local PremiumOffers = require("./Core/PremiumOffers")
export type Product = {
	id: number,
	kind: string,
	name: string,
	price: number,
	skill: number?,
	trainingBoost: number?,
}
local function skillPack(id: number, price: number, amount: number): Product
	return {
		id = id,
		kind = "DeveloperProduct",
		name = "+" .. Economy.format(amount) .. " Skill",
		price = price,
		skill = amount,
	}
end

local products: { [string]: Product } = {
	AutoThrow = { id = 2070553162, kind = "GamePass", name = "Auto Kick", price = 25 },
	DoubleSkill = { id = 2070002509, kind = "GamePass", name = "2x Skill", price = 5 },
	DoubleWins = { id = 2067146709, kind = "GamePass", name = "2x Wins", price = 59 },
	StarterPack = { id = 2071564747, kind = "GamePass", name = "Starter Pack", price = 99 },
	-- Keep the existing HUD and purchase keys stable. The amount drives both labels and receipts.
	Skill10M = skillPack(3728591695, 25, 500_000),
	Skill100M = skillPack(3728591727, 95, 1_000_000),
	Skill1B = skillPack(3728591755, 185, 2_000_000),
	SkipRebirth = { id = 3728591793, kind = "DeveloperProduct", name = "Skip Rebirth", price = 49 },
	AdminEgg = { id = 3728591825, kind = "DeveloperProduct", name = "Premium Egg - Dragon and Medusa", price = 175 },
	TrainingBoost67 = {
		id = 3728591855,
		kind = "DeveloperProduct",
		name = "67x Training Kick",
		price = 5,
		trainingBoost = 67,
	},
	TrainingBoost69 = {
		id = 3728591889,
		kind = "DeveloperProduct",
		name = "69x Training Kick",
		price = 5,
		trainingBoost = 69,
	},
	TrainingBoost144 = {
		id = 3728591926,
		kind = "DeveloperProduct",
		name = "144x Training Kick",
		price = 9,
		trainingBoost = 144,
	},
}
local premiumListings: { [string]: { id: number, price: number } } = {
	GlitchArcade = { id = 2116776908, price = 199 },
	CandyConveyor = { id = 2117784858, price = 299 },
	GravityRift = { id = 2117136851, price = 399 },
	GildedSunVault = { id = 3742482093, price = 59 },
	MoonwakePearl = { id = 3742482258, price = 79 },
	Eclipse = { id = 3742482285, price = 99 },
}
for _, offer in PremiumOffers.Lanes do
	local listing = premiumListings[offer.key]
	products[offer.key] = { id = listing.id, kind = "GamePass", name = offer.name, price = listing.price }
end
for key, offer in PremiumOffers.Eggs do
	local listing = premiumListings[key]
	products[key] = { id = listing.id, kind = "DeveloperProduct", name = offer.name, price = listing.price }
end
return products
