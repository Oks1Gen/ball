--!strict
-- A paid pet stays reserved across saves until the player has a free slot.
local Ocean = require("./OceanPetPools")
local PremiumOffers = require("./PremiumOffers")
local Data = require("./ProfileData")
local Rewards = {}

function Rewards.isPaid(id: string): boolean
	return id == "AdminDragon"
		or id == Ocean.premium.id
		or id == PremiumOffers.SunPet.id
		or PremiumOffers.Pets[id] ~= nil
end

local function grant(data: any, definition: any, uid: string): any
	local pet = {
		uid = uid,
		id = definition.id,
		name = definition.name,
		boost = definition.boost,
		rarity = definition.rarity,
	}
	table.insert(data.pets, pet)
	return pet
end

function Rewards.hasPending(data: any): boolean
	return data.perks.AdminEggPending == true
		or (data.adminEggBonusPendingCount or 0) > 0
		or (data.sunVaultPendingCount or 0) > 0
		or (data.premiumPetPending ~= nil and next(data.premiumPetPending) ~= nil)
end

function Rewards.claim(data: any, definition: any, uid: string): any
	if not data.perks.AdminEggPending or #data.pets >= 60 then
		return nil
	end
	local pet = grant(data, definition, uid)
	local remaining = math.max(0, (data.adminEggPendingCount or 1) - 1)
	data.adminEggPendingCount = remaining
	data.perks.AdminEggPending = if remaining > 0 then true else nil
	return pet
end

function Rewards.claimBonus(data: any, definition: any, uid: string): any
	local pending = data.adminEggBonusPendingCount or 0
	if pending <= 0 or #data.pets >= 60 then
		return nil
	end
	data.adminEggBonusPendingCount = if pending > 1 then pending - 1 else nil
	return grant(data, definition, uid)
end

function Rewards.reserve(data: any, includeOceanBonus: boolean?, includeDragon: boolean?)
	if includeDragon ~= false then
		local pending = if data.perks.AdminEggPending then data.adminEggPendingCount or 1 else 0
		data.adminEggPendingCount = pending + 1
		data.perks.AdminEgg = true
		data.perks.AdminEggPending = true
	end
	if includeOceanBonus then
		data.adminEggBonusPendingCount = (data.adminEggBonusPendingCount or 0) + 1
	end
end

function Rewards.reserveEgg(data: any, key: string)
	if key == "AdminEgg" then
		Rewards.reserve(data, true)
	end
	local offer = PremiumOffers.Eggs[key]
	if offer then
		local pending = data.premiumPetPending or {}
		data.premiumPetPending = pending
		for _, id in offer.pets do
			pending[id] = Data.bound((pending[id] or 0) + 1)
		end
	end
end

function Rewards.claimSun(data: any, uid: string): any
	local pending = data.sunVaultPendingCount or 0
	if pending <= 0 or #data.pets >= 60 then
		return nil
	end
	data.sunVaultPendingCount = if pending > 1 then pending - 1 else nil
	return grant(data, PremiumOffers.SunPet, uid)
end

function Rewards.claimShowcase(data: any, uid: string): any
	local pending = data.premiumPetPending
	if not pending or #data.pets >= 60 then
		return nil
	end
	for _, id in PremiumOffers.PetOrder do
		local count = pending[id]
		if count and count > 0 then
			pending[id] = if count > 1 then count - 1 else nil
			return grant(data, PremiumOffers.Pets[id], uid)
		end
	end
	return nil
end

return Rewards
