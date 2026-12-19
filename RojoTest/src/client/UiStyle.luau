--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- The single source of truth for the look of the whole interface.
-- The reference for the style is the "Rebirth" and "Balls" panels: brick
-- plates, fat white text with a dark outline and chunky ink borders.
-- Color samples and their roles are documented in docs/ui-style.md.
local C = Color3.fromRGB
local Style = {}

-- Ink is the colour of every border and of every text outline.
Style.Ink = P.Ink
-- The body of a window is translucent: the world stays visible behind it.
Style.Panel = P.Panel
Style.PanelDeep = P.Deep
Style.Slot = P.Slot
Style.Text = C(255, 255, 255)
Style.Muted = P.Pearl
Style.Gold = P.Gold

Style.Colors = {
	Pets = P.Lagoon,
	Eggs = P.Lilac,
	Trails = P.Cyan,
	Shop = P.Pink,
	Inventory = P.Amber,
	Rebirth = P.Rose,
	Gifts = P.Gold,
	Hatch = P.Gold,
	Green = P.Lime,
	Blue = P.Blue,
	Red = P.Red,
	Purple = P.Lilac,
	Gold = P.Gold,
	Slate = P.Steel,
}

Style.Rarity = {
	Common = P.Stone,
	Uncommon = P.Lime,
	Rare = P.Blue,
	Epic = P.Lilac,
	Legendary = P.Amber,
	Mythic = P.Red,
	Secret = P.Plasma,
}

-- Shape of the plates.
Style.Stroke = 2.5
Style.WindowStroke = 2
Style.Radius = 9
Style.PanelRadius = 12
Style.StudTile = 32
Style.StudAlpha = 0.7

-- The window chrome comes from the Settings and Balls panels: the heading is
-- a 63 pixel label that floats over the top edge, the icon is 100 and
-- overlaps the top left corner, the game cross is 60 and overlaps the top
-- right one, and the plate carries a two pixel ink edge with squared corners.
Style.TitleSize = 63
Style.TitleMin = 24
Style.IconSize = 100
Style.CloseSize = 60

-- The colour of a plate that carries text: a little ink keeps the white
-- caption readable on a bright plate.
function Style.plateColor(color: Color3): Color3
	return color:Lerp(Style.Ink, 0.12)
end

-- The colour of a plate that sits inside a window and must not fight with
-- the text on it.
function Style.slotColor(color: Color3): Color3
	return color:Lerp(Style.Ink, 0.35)
end

return Style
