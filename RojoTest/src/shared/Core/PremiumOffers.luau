--!strict
local Offers = {}
type Lane = { key: string, name: string, fixedMultiplier: number? }
type Egg = { world: number, name: string, stand: string, pets: { string } }
export type Pet = { id: string, name: string, boost: number, rarity: string, color: { number }, aura: { number } }

Offers.LaneIndex = 7
Offers.Bonus = 1.25
Offers.Lanes = {
	[1] = { key = "GlitchArcade", name = "Glitch Arcade", fixedMultiplier = 24 },
	[2] = { key = "CandyConveyor", name = "Candy Conveyor", fixedMultiplier = 64 },
	[3] = { key = "GravityRift", name = "Gravity Rift" },
} :: { [number]: Lane }
Offers.SunPet = { id = "SunforgePhoenix", name = "Sunforge Phoenix", boost = 30, rarity = "Mythic" }
local function pet(id: string, name: string, boost: number, color: { number }, aura: { number }): Pet
	return { id = id, name = name, boost = boost, rarity = "Mythic", color = color, aura = aura }
end
Offers.Pets = {
	EmberPanda = pet("EmberPanda", "Ember Panda", 27, { 232, 62, 27 }, { 255, 140, 22 }),
	DawnStag = pet("DawnStag", "Dawn Stag", 28, { 246, 152, 66 }, { 255, 189, 35 }),
	ForgeRhino = pet("ForgeRhino", "Forge Rhino", 28, { 98, 68, 93 }, { 255, 88, 22 }),
	SolarCobra = pet("SolarCobra", "Solar Cobra", 29, { 0, 182, 121 }, { 61, 254, 176 }),
	ZenithPeacock = pet("ZenithPeacock", "Zenith Peacock", 30, { 25, 62, 212 }, { 55, 158, 255 }),
	LunarSeal = pet("LunarSeal", "Lunar Seal", 27, { 190, 185, 255 }, { 121, 247, 255 }),
	PrismBetta = pet("PrismBetta", "Prism Betta", 28, { 51, 83, 245 }, { 252, 98, 222 }),
	BloomAnemone = pet("BloomAnemone", "Bloom Anemone", 28, { 253, 73, 167 }, { 255, 134, 246 }),
	GlacierHammerhead = pet("GlacierHammerhead", "Glacier Hammerhead", 29, { 3, 142, 171 }, { 17, 220, 255 }),
	OpalSeaAngel = pet("OpalSeaAngel", "Opal Sea Angel", 30, { 154, 77, 255 }, { 129, 255, 246 }),
	HelioGriffin = pet("HelioGriffin", "Helio Griffin", 29, { 244, 163, 40 }, { 255, 222, 123 }),
	CitrinePangolin = pet("CitrinePangolin", "Citrine Pangolin", 27, { 215, 112, 36 }, { 255, 217, 104 }),
	MoonlaceSeaBunny = pet("MoonlaceSeaBunny", "Moonlace Sea Bunny", 27, { 201, 196, 241 }, { 118, 229, 246 }),
	TideglassOtter = pet("TideglassOtter", "Tideglass Otter", 29, { 22, 138, 159 }, { 141, 249, 255 }),
	UmbraFennec = pet("UmbraFennec", "Umbra Fennec", 30, { 49, 34, 99 }, { 225, 147, 255 }),
	PulsarBeetle = pet("PulsarBeetle", "Pulsar Beetle", 29, { 34, 35, 88 }, { 68, 232, 255 }),
} :: { [string]: Pet }
Offers.Eggs = {
	GildedSunVault = {
		world = 1,
		name = "Gilded Sun Vault",
		stand = "GildedSunVault",
		pets = { "EmberPanda", "DawnStag", "ForgeRhino", "SolarCobra", "ZenithPeacock" },
	},
	MoonwakePearl = {
		world = 2,
		name = "Moonwake Pearl",
		stand = "MoonwakePearl",
		pets = { "LunarSeal", "PrismBetta", "BloomAnemone", "GlacierHammerhead", "OpalSeaAngel" },
	},
	Eclipse = { world = 3, name = "Eclipse Egg", stand = "EclipseEggStand", pets = { "UmbraFennec", "PulsarBeetle" } },
} :: { [string]: Egg }

-- Retired rewards must still resolve from inventory and pre-existing pending grants.
Offers.PetOrder = { "HelioGriffin", "CitrinePangolin", "MoonlaceSeaBunny", "TideglassOtter" }
for _, key in { "GildedSunVault", "MoonwakePearl", "Eclipse" } do
	for _, id in Offers.Eggs[key].pets do
		table.insert(Offers.PetOrder, id)
	end
end

function Offers.isSunOrPearlPet(id: string): boolean
	return table.find(Offers.Eggs.GildedSunVault.pets, id) ~= nil
		or table.find(Offers.Eggs.MoonwakePearl.pets, id) ~= nil
end

function Offers.rewardNames(egg: Egg): { string }
	local names = {}
	for _, id in egg.pets do
		table.insert(names, Offers.Pets[id].name)
	end
	return names
end

function Offers.lane(world: number, index: number)
	return if index == Offers.LaneIndex then Offers.Lanes[world] else nil
end

function Offers.isLanePass(key: string): boolean
	for _, offer in Offers.Lanes do
		if offer.key == key then
			return true
		end
	end
	return false
end

return Offers
