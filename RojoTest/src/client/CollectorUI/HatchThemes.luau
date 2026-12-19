--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- The same station keys have different art in each world. Never select by pet id.
local Themes = {}
local stations = { Common = 1, Uncommon = 2, Rare = 3, Rainbow = 4, SolarCrown = 5 }
local palettes = {
	{ "Forest", P.Blue, P.Honey, P.Lime, P.Grass },
	{ "Frost", P.Navy, P.Ice, P.Cyan, P.Paving },
	{ "Magma", P.Brick, P.Orange, P.Tangerine, P.Coral },
	{ "Void", P.Void, P.Lilac, P.Plasma, P.Galaxy },
	{ "Solar Crown", P.Azure, P.Ice, P.Gold, P.White },
	{ "Kelp", P.Lagoon, P.Trench, P.Mint, P.Teal },
	{ "Leviathan", P.Azure, P.Midnight, P.Cyan, P.Navy },
	{ "Treasure", P.Foam, P.Sea, P.Gold, P.Peach },
	{ "Abyss", P.Galaxy, P.Midnight, P.Nebula, P.Void },
	{ "Probe", P.Midnight, P.Blue, P.Foam, P.Track },
	{ "Comet", P.Navy, P.Violet, P.Ice, P.Blue },
	{ "Saturn", P.Void, P.Rose, P.Peach, P.Brick },
	{ "Jovian Storm", P.Galaxy, P.Coral, P.Orange, P.Brick },
	{ "Helios", P.Brick, P.Amber, P.Gold, P.Clay },
} :: { { any } }
export type Theme = {
	index: number,
	name: string,
	sky: Color3,
	horizon: Color3,
	accent: Color3,
	ground: Color3,
	ocean: boolean,
}
function Themes.get(world: number, id: string): Theme?
	local slot = (stations :: { [string]: number })[id]
	local offset = ({ 0, 5, 9 })[world]
	if not slot or not offset or (world == 2 and slot == 5) then
		return nil
	end
	local k = slot + offset
	local p = palettes[k]
	return {
		index = k - 1,
		name = p[1],
		sky = p[2],
		horizon = p[3],
		accent = p[4],
		ground = p[5],
		ocean = world == 2,
	}
end
function Themes.step(t: number, a: number, b: number): number
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
function Themes.pulse(t: number, a: number, d: number): number
	return math.sin(math.pi * math.clamp((t - a) / d, 0, 1))
end
return Themes
