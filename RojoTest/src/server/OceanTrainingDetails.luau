--!strict
-- Small installations on the lane deck, paired with the sculpted goal behind them.
local Details = {}
local V, C = Vector3.new, Color3.fromRGB

type Theme = { stone: Color3, metal: Color3, glow: Color3, name: string }
type Piece = (string, Vector3, CFrame, Color3, Enum.PartType?, Enum.Material?) -> Part
type Shape = (Piece, Theme) -> Part

local THEMES: { Theme } = {
	{ name = "CoralNursery", stone = C(157, 71, 92), metal = C(255, 164, 146), glow = C(255, 117, 129) },
	{ name = "KelpShoots", stone = C(37, 83, 56), metal = C(109, 177, 69), glow = C(238, 193, 72) },
	{ name = "BrassBuoy", stone = C(81, 52, 48), metal = C(205, 143, 63), glow = C(255, 191, 82) },
	{ name = "JadeSeal", stone = C(30, 104, 100), metal = C(215, 224, 172), glow = C(59, 227, 173) },
	{ name = "MoonPolyps", stone = C(53, 49, 124), metal = C(168, 114, 226), glow = C(212, 125, 255) },
	{ name = "BasaltChimneys", stone = C(45, 37, 70), metal = C(79, 74, 106), glow = C(255, 112, 52) },
	{ name = "PearlDiadem", stone = C(122, 85, 55), metal = C(236, 183, 96), glow = C(112, 251, 220) },
}

local function coral(piece: Piece, theme: Theme): Part
	for i, x in { -0.23, 0, 0.21 } do
		local h = if i == 2 then 0.48 else 0.28
		piece(
			"CoralStem",
			V(0.13, h, 0.16),
			CFrame.new(x * 0.68, h / 2 + 0.15, 0) * CFrame.Angles(0, 0, -x),
			theme.stone:Lerp(theme.metal, i * 0.18)
		)
		piece("CoralTip", V(0.19, 0.16, 0.2), CFrame.new(x, h + 0.13, 0), theme.metal, Enum.PartType.Ball)
	end
	return piece(
		"LivingPolyp",
		V(0.16, 0.14, 0.16),
		CFrame.new(0, 0.67, -0.04),
		theme.glow,
		Enum.PartType.Ball,
		Enum.Material.Neon
	)
end

local function kelp(piece: Piece, theme: Theme): Part
	for i, x in { -0.20, 0, 0.21 } do
		local h = if i == 2 then 0.65 else 0.45
		piece(
			"FoldedFrond",
			V(0.115, h, 0.29),
			CFrame.new(x * 0.54, h / 2 + 0.14, 0) * CFrame.Angles(0, x, -x * 1.65),
			theme.stone:Lerp(theme.metal, 0.3 + i * 0.19)
		)
		piece("AmberSeed", V(0.15, 0.20, 0.15), CFrame.new(x, h + 0.09, -0.12), theme.glow, Enum.PartType.Ball)
	end
	return piece(
		"AmberFrondTip",
		V(0.11, 0.13, 0.11),
		CFrame.new(0, 0.77, -0.13),
		theme.glow,
		Enum.PartType.Ball,
		Enum.Material.Neon
	)
end

local function buoy(piece: Piece, theme: Theme): Part
	piece("BronzeCasing", V(0.56, 0.43, 0.45), CFrame.new(0, 0.41, 0), theme.stone)
	piece("BrassCap", V(0.63, 0.08, 0.51), CFrame.new(0, 0.66, 0), theme.metal, nil, Enum.Material.Metal)
	for _, x in { -0.23, 0.23 } do
		piece("LanternBrace", V(0.066, 0.44, 0.035), CFrame.new(x, 0.41, -0.237), theme.metal)
	end
	return piece("LanternGlass", V(0.33, 0.26, 0.07), CFrame.new(0, 0.42, -0.24), theme.glow, nil, Enum.Material.Neon)
end

local function jade(piece: Piece, theme: Theme): Part
	piece("CutStoneSeal", V(0.47, 0.47, 0.37), CFrame.new(0, 0.46, 0) * CFrame.Angles(0, 0, math.pi / 4), theme.stone)
	for _, x in { -0.25, 0.25 } do
		piece("CarvedFlange", V(0.105, 0.26, 0.42), CFrame.new(x, 0.27, 0), theme.metal)
	end
	return piece(
		"JadeInlay",
		V(0.22, 0.22, 0.04),
		CFrame.new(0, 0.47, -0.20) * CFrame.Angles(0, 0, math.pi / 4),
		theme.glow,
		nil,
		Enum.Material.Neon
	)
end

local function jelly(piece: Piece, theme: Theme): Part
	for i, x in { -0.23, 0, 0.22 } do
		local h = if i == 2 then 0.51 else 0.30
		piece("PolypStalk", V(0.075, h, 0.081), CFrame.new(x, h / 2 + 0.14, 0), theme.metal)
		piece(
			"PolypBell",
			V(0.25, 0.16, 0.24),
			CFrame.new(x, h + 0.13, 0),
			theme.metal,
			Enum.PartType.Ball,
			Enum.Material.Glass
		)
	end
	return piece(
		"VioletPhotophore",
		V(0.18, 0.10, 0.19),
		CFrame.new(0, 0.62, 0),
		theme.glow,
		Enum.PartType.Ball,
		Enum.Material.Neon
	)
end

local function vents(piece: Piece, theme: Theme): Part
	for i, x in { -0.22, 0, 0.22 } do
		local h = if i == 2 then 0.54 else 0.31
		piece("BasaltPipe", V(0.20, h, 0.26), CFrame.new(x, h / 2 + 0.14, 0), theme.stone)
		piece("MineralRim", V(0.21, 0.075, 0.29), CFrame.new(x, h + 0.13, 0), theme.metal)
		piece(
			"HotFissure",
			V(0.067, h * 0.52, 0.022),
			CFrame.new(x + 0.013, h * 0.67 + 0.14, -0.139),
			theme.glow,
			nil,
			Enum.Material.Neon
		)
	end
	return piece("VentMouth", V(0.11, 0.027, 0.16), CFrame.new(0, 0.712, 0), theme.glow, nil, Enum.Material.Neon)
end

local function pearl(piece: Piece, theme: Theme): Part
	for i, x in { -0.22, 0, 0.22 } do
		piece(
			"GildedPetal",
			V(0.17, 0.40, 0.34),
			CFrame.new(x * 0.85, 0.35 + (i % 2) * 0.07, 0) * CFrame.Angles(0, 0, -x * 2),
			theme.metal,
			nil,
			Enum.Material.Metal
		)
	end
	piece("SeedPearl", V(0.31, 0.31, 0.31), CFrame.new(0, 0.57, -0.06), C(247, 233, 206), Enum.PartType.Ball)
	return piece(
		"PearlReflection",
		V(0.15, 0.09, 0.15),
		CFrame.new(0, 0.704, -0.11),
		theme.glow,
		Enum.PartType.Ball,
		Enum.Material.Neon
	)
end

local SHAPES: { Shape } = { coral, kelp, buoy, jade, jelly, vents, pearl }

function Details.build(lane: Model, origin: CFrame, index: number, entry: number, goal: Vector3, rail: number)
	local theme = THEMES[index]
	local details = Instance.new("Folder")
	details.Name = "LaneOrnaments"
	details.Parent = lane
	for _, side in { -1, 1 } do
		for _, atEntry in { true, false } do
			local ornament = Instance.new("Model")
			ornament.Name = (if atEntry then "Entry" else "Goal") .. (if side == -1 then "Left" else "Right")
			ornament:SetAttribute("Motif", theme.name)
			local x = if atEntry then 2.68 else rail - 0.69
			local z = if atEntry then entry else goal.Z - 1.48
			local frame = origin * CFrame.new(side * x, if atEntry then 0.075 else 0.068, z)
			local scale = if atEntry then 0.86 else 1.34
			local function piece(
				name: string,
				size: Vector3,
				cf: CFrame,
				color: Color3,
				shape: Enum.PartType?,
				material: Enum.Material?
			): Part
				local part = Instance.new("Part")
				part.Name, part.Size, part.Color = name, size * scale, color
				part.CFrame = frame * (cf.Rotation + cf.Position * scale)
				part.Material = material or Enum.Material.SmoothPlastic
				part.Shape = shape or Enum.PartType.Block
				part.Anchored, part.CastShadow = true, false
				part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
				part.Parent = ornament
				return part
			end
			piece("Footplate", V(0.70, 0.10, 0.56), CFrame.new(0, 0.05, 0), theme.stone)
			piece("InsetRim", V(0.61, 0.055, 0.47), CFrame.new(0, 0.127, 0), theme.metal)
			local core = SHAPES[index](piece, theme)
			core.Name = "AccentCore"
			core.Material = Enum.Material.SmoothPlastic
			ornament.WorldPivot = frame
			ornament.Parent = details
		end
	end
end

return Details
