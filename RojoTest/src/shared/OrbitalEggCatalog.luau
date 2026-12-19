--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)

local Catalog = {}
Catalog.entries = {
	{
		id = "Common",
		model = "Probe",
		short = "Probe",
		name = "Probe Egg",
		rarity = "Common",
		color = P.Mint,
	},
	{
		id = "Uncommon",
		model = "Comet",
		short = "Comet",
		name = "Comet Egg",
		rarity = "Uncommon",
		color = P.Ice,
	},
	{ id = "Rare", model = "Saturn", short = "Saturn", name = "Saturn Egg", rarity = "Rare", color = P.Honey },
	{
		id = "Rainbow",
		model = "JovianStorm",
		short = "Jovian Storm",
		name = "Jovian Storm Egg",
		rarity = "Epic",
		color = P.Peach,
	},
	{
		id = "SolarCrown",
		model = "Helios",
		short = "Helios",
		name = "Helios Egg",
		rarity = "Legendary",
		color = P.Amber,
	},
}
export type Entry = typeof(Catalog.entries[1])
Catalog.eclipse = {
	id = "Eclipse",
	model = "Eclipse",
	short = "Eclipse",
	name = "Eclipse Egg",
	rarity = "",
	color = P.Lilac,
} :: Entry

function Catalog.find(id: string): Entry?
	if id == Catalog.eclipse.id then
		return Catalog.eclipse
	end
	for _, entry in Catalog.entries do
		if entry.id == id then
			return entry
		end
	end
	return nil
end

return Catalog
