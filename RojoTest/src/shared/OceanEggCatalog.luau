--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local Catalog = {}
Catalog.entries = {
	{
		id = "Common",
		station = "Egg_Common",
		seat = "Common",
		theme = "Kelp",
		name = "Kelp Egg",
		rarity = "Common",
		color = P.Gold,
	},
	{
		id = "Uncommon",
		station = "Egg_Uncommon",
		seat = "Uncommon",
		theme = "Leviathan",
		name = "Leviathan Egg",
		rarity = "Uncommon",
		color = P.Lagoon,
	},
	{
		id = "Rare",
		station = "Egg_Rare",
		seat = "Volcanic",
		theme = "Treasure",
		name = "Treasure Egg",
		rarity = "Rare",
		color = P.Honey,
	},
	{
		id = "Rainbow",
		station = "Egg_Rainbow",
		seat = "Rare",
		theme = "Abyss",
		name = "Abyss Egg",
		rarity = "Epic",
		color = P.Lilac,
	},
	{
		id = "AdminEgg",
		station = "VolcanicEgg",
		seat = "Rainbow",
		theme = "Jelly",
		name = "Jelly Egg",
		rarity = "Legendary",
		color = P.Plasma,
	},
}
type Entry = typeof(Catalog.entries[1])
Catalog.pearl = {
	id = "Pearl",
	station = "PearlEggStand",
	seat = "",
	theme = "Pearl",
	name = "Pearl Egg",
	rarity = "Legendary",
	color = P.Ice,
} :: Entry
function Catalog.find(id: string, world: number): Entry?
	if world == 2 then
		if id == Catalog.pearl.id then
			return Catalog.pearl
		end
		for _, entry in Catalog.entries do
			if entry.id == id then
				return entry
			end
		end
	end
	return nil
end
return Catalog
