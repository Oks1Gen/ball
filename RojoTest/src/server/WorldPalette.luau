--!strict
-- The saved worlds contain baked colours and several builders skip unchanged
-- geometry. Resolve those swatches once after assembly, before players join.
-- Keep authored parts, collision, material variants and texture maps intact.
local P = require(game.ReplicatedStorage.Shared.Palette)
local WorldPalette = {}

type Swatches = { [string]: Color3 }
local common: Swatches = {
	["26b2f6"] = P.Blue,
	["ffba1e"] = P.Gold,
	["9854f0"] = P.Lilac,
	f44898 = P.Pink,
	["28e1ff"] = P.Cyan,
	ff30b1 = P.Pink,
	ffbe18 = P.Gold,
	ffc823 = P.Amber,
	["28e0ff"] = P.Cyan,
	["18e8ff"] = P.Cyan,
	ff32bd = P.Pink,
	ffa925 = P.Amber,
	["131f42"] = P.Midnight,
	b7cae9 = P.Stone,
	["9ce0ff"] = P.Ice,
	["75cdfc"] = P.Glass,
	dc3b0c = P.Coral,
	ffe8b7 = P.Cream,
	ffaf41 = P.Gold,
	a872e2 = P.Lilac,
	ff7034 = P.Tangerine,
	["9b41fd"] = P.Violet,
	f485ff = P.Plasma,
	ff9b4c = P.Orange,
}

local city: Swatches = {
	-- Lobby and pitch checker pairs. The brighter grass is shared with the terraces.
	d68b3e = P.Earth,
	c37529 = P.EarthShade,
	["77d241"] = P.Lime,
	["60b432"] = P.Grass,
	["96e456"] = P.Lime:Lerp(P.Citron, 0.4),
	["5ccd30"] = P.Grass,
	["52b82b"] = P.Leaf,
	["7dd93e"] = P.Lime,
	["2fa637"] = P.Leaf,
	a9adb4 = P.Stone,
	["9ea3ab"] = P.Stone:Lerp(P.Steel, 0.25),
	["70757e"] = P.Steel,
	["40424c"] = P.Midnight,
	ffa826 = P.Amber,
	ffcc40 = P.Honey,
	e28016 = P.Tangerine,
	-- Windows, masonry and street furniture.
	["659fba"] = P.Azure,
	["435d79"] = P.Track,
	c45c3e = P.Brick:Lerp(P.Coral, 0.45),
	["9c4430"] = P.Brick,
	dc7a54 = P.Clay:Lerp(P.Peach, 0.33),
	["875931"] = P.Clay,
	["70462a"] = P.EarthShade,
	["82d6f0"] = P.Ice,
	["687c9e"] = P.Navy:Lerp(P.Glass, 0.45),
	["2b9aed"] = P.Blue,
	["343842"] = P.Slot,
	ffc426 = P.Gold,
	ffbe26 = P.Gold,
	e8483a = P.Red,
	["28b9bb"] = P.Lagoon,
	a2a7ac = P.Paving,
	["8c9197"] = P.Glass:Lerp(P.Steel, 0.5),
	b8bcc0 = P.Stone,
}
local ocean: Swatches = {
	-- Keep sand warm against the turquoise water, with a cooler, darker reef.
	f0c886 = P.Sea:Lerp(P.Teal, 0.55),
	d3a762 = P.Sea:Lerp(P.Teal, 0.31),
	f9da97 = P.Cream:Lerp(P.Honey, 0.76),
	e1b96d = P.Peach,
	eceae6 = P.Pearl,
	d2dae2 = P.Stone,
	["7598b6"] = P.Glass,
	["21b9be"] = P.Lagoon,
	["146c80"] = P.Trench,
	["167184"] = P.Sea,
	["19778a"] = P.Sea:Lerp(P.Lagoon, 0.25),
	["478bc1"] = P.Blue:Lerp(P.Navy, 0.36),
	["2d4156"] = P.Midnight,
	["2b578a"] = P.Navy,
	f2d9a0 = P.Spark,
	f6d79a = P.Honey,
	ffe6b0 = P.Cream,
	b7d8e7 = P.Ice,
	["8de0d8"] = P.Foam,
	ed4f67 = P.Red,
	ffba6a = P.Orange,
	f56baf = P.Pink,
	f679b1 = P.Rose,
	f672b0 = P.Pink:Lerp(P.Rose, 0.5),
	["59dfb0"] = P.Mint,
	["69e5b6"] = P.Foam,
	["61e2b3"] = P.Lagoon,
	["27a88d"] = P.Teal,
	["04d1ff"] = P.Cyan,
	["27a3da"] = P.Blue,
	["40c2bd"] = P.Lagoon,
}
local orbit: Swatches = {
	c1d6eb = P.Stone,
	a8c1e0 = P.Paving,
	["4b6082"] = P.Track,
	["7490b6"] = P.Glass,
	["627ca4"] = P.Steel,
	["425c82"] = P.Galaxy:Lerp(P.Lilac, 0.52),
	["242d46"] = P.Midnight,
	["1f2c47"] = P.Void,
	["9fb9da"] = P.Paving,
	["68ddff"] = P.Cyan,
	["8b67dd"] = P.Lilac,
	af8dff = P.Plasma,
	["55c9f6"] = P.Blue,
	["313e52"] = P.Track,
	["8fa2b7"] = P.Glass,
	dce5ef = P.Pearl,
	["2a354e"] = P.Midnight,
	eea33f = P.Gold,
	["6d8096"] = P.Steel,
	["31779e"] = P.Azure,
	["6cbcb4"] = P.Lagoon,
	["376bc1"] = P.Cobalt,
	["234797"] = P.Navy,
	["9dfae3"] = P.Foam,
	["5e548a"] = P.Galaxy,
	["2d2545"] = P.Void,
	["75dfc8"] = P.Mint,
}
local worlds = { city, ocean, orbit }

-- Secondary tones (props, trim, displays) move toward the nearest sample.
-- Blend instead of snapping to keep adjacent shades and gradients distinct.
-- Black and white are also masks on textured parts, so keep them neutral.
local function harmonize(source: Color3): Color3
	local _, saturation, value = source:ToHSV()
	if saturation < 0.04 and (value > 0.94 or value < 0.08) then
		return source
	end
	local closest = source
	local distance = math.huge
	for _, sample in P :: Swatches do
		local dr, dg, db = source.R - sample.R, source.G - sample.G, source.B - sample.B
		local delta = dr * dr + dg * dg + db * db
		if delta < distance then
			closest, distance = sample, delta
		end
	end
	return source:Lerp(closest, 0.38)
end

function WorldPalette.apply(world: Instance?, index: number)
	if not world then
		return
	end
	-- Per-world lookup: each authored colour is resolved once, even on large checker walls.
	local resolved = table.clone(worlds[index])
	for _, part in world:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local source = part.Color
			local key = source:ToHex()
			local color = resolved[key]
			if not color then
				color = common[key] or harmonize(source)
				resolved[key] = color
			end
			if color ~= source then
				part.Color = color
			end
		end
	end
end
return WorldPalette
