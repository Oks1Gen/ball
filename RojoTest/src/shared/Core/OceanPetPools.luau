--!strict
local Balance = require("./Balance")

export type Pet = {
	id: string,
	name: string,
	color: { number },
	rarity: string,
	boost: number,
	weight: number,
}

local function pet(name: string, color: { number }, rank: number): Pet
	local names = { "Common", "Uncommon", "Rare", "Legendary", "Secret" }
	return {
		id = "Ocean" .. string.gsub(name, " ", ""),
		name = name,
		color = color,
		rarity = names[rank],
		boost = if rank == 5 then Balance.Secret.BaseBoost else Balance.PetBoosts[rank],
		weight = if rank == 5 then Balance.Secret.Weight else Balance.PetWeights[rank],
	}
end

local pools: { [string]: { Pet } } = {
	Common = {
		pet("Kelp Guppy", { 145, 213, 43 }, 1),
		pet("Shell Snail", { 247, 117, 81 }, 2),
		pet("Pebble Crab", { 250, 140, 50 }, 3),
		pet("Reef Turtle", { 25, 153, 88 }, 4),
	},
	Uncommon = {
		pet("Tide Shark", { 40, 97, 220 }, 1),
		pet("Deep Manta", { 111, 66, 204 }, 2),
		pet("Royal Orca", { 38, 69, 126 }, 3),
		pet("Crown Leviathan", { 24, 132, 147 }, 4),
	},
	Rare = {
		pet("Copper Puffer", { 232, 121, 52 }, 1),
		pet("Treasure Octopus", { 237, 69, 72 }, 2),
		pet("Gilded Hermit", { 40, 173, 170 }, 3),
		pet("Ruby Koi", { 225, 49, 84 }, 4),
	},
	Rainbow = {
		pet("Lantern Shrimp", { 205, 47, 121 }, 1),
		pet("Ink Squid", { 57, 47, 135 }, 2),
		pet("Angler Cub", { 40, 75, 192 }, 3),
		pet("Abyss Kraken", { 120, 51, 184 }, 4),
		pet("Abyss Nautilus", { 23, 97, 113 }, 5),
	},
	Pearl = {
		pet("Bubble Jelly", { 37, 202, 219 }, 1),
		pet("Pearl Clam", { 246, 117, 124 }, 2),
		pet("Pearl Narwhal", { 36, 184, 203 }, 3),
		pet("Prism Manta", { 71, 108, 229 }, 4),
	},
}
pools.Rainbow[3].weight -= Balance.Secret.Weight

return {
	pools = pools,
	premium = {
		id = "OceanRoyalMedusa",
		name = "Royal Medusa",
		color = { 150, 84, 221 },
		rarity = "Mythic",
		boost = 8,
		weight = 1,
	} :: Pet,
}
