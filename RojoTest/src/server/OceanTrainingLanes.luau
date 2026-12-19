--!strict
-- Dress the existing World2 lanes without replacing their playable strips or shot targets.
local Shared = game.ReplicatedStorage.Shared
local Refs = require(Shared.WorldRefs)
local Goal = require(Shared.TrainingGoal)
local Scale = require(Shared.WorldScale)
local Studs = require(script.Parent.HDStuds)
local Scenery = require(script.Parent.OceanTrainingScenery)
local ModelArt = require(script.Parent.OceanTrainingModel)
local Details = require(script.Parent.OceanTrainingDetails)

local Lanes = {}
local V, C = Vector3.new, Color3.fromRGB
local WHITE = C(240, 247, 248)
local VERSION = 6
local REFERENCE_BASE_WIDTH = 7.8
local REFERENCE_LENGTHS = { 20.4, 22.8, 25.2, 27.6, 30, 32.4, 34.8 }

type Point = { number }
type Glyph = { { Point } }
type Theme = { name: string, floor: Color3, wall: Color3, trim: Color3, accent: Color3, glyph: Glyph }
local THEMES: { Theme } = {
	{
		name = "Coral Reef",
		floor = C(37, 162, 145),
		wall = C(226, 204, 161),
		trim = C(161, 121, 92),
		accent = C(240, 117, 111),
		glyph = {
			{ { 0, -0.8 }, { 0, 0.7 } },
			{ { -0.75, 0.50 }, { -0.52, 0 }, { 0, -0.26 }, { 0.55, 0.08 }, { 0.76, 0.47 } },
		},
	},
	{
		name = "Kelp Forest",
		floor = C(32, 113, 74),
		wall = C(106, 128, 69),
		trim = C(54, 78, 62),
		accent = C(232, 179, 67),
		glyph = {
			{ { -0.5, -0.73 }, { 0.03, -0.19 }, { 0.03, 0.23 }, { 0.65, 0.75 } },
			{ { 0.03, -0.19 }, { 0.62, 0.12 }, { 0.78, 0.42 } },
			{ { 0.03, 0.23 }, { -0.54, 0.64 } },
		},
	},
	{
		name = "Sunken Fleet",
		floor = C(43, 101, 156),
		wall = C(119, 84, 68),
		trim = C(62, 55, 61),
		accent = C(217, 166, 74),
		glyph = {
			{
				{ 0, -0.78 },
				{ 0.54, -0.54 },
				{ 0.78, 0 },
				{ 0.54, 0.54 },
				{ 0, 0.78 },
				{ -0.54, 0.54 },
				{ -0.78, 0 },
				{ -0.54, -0.54 },
				{ 0, -0.78 },
			},
			{ { -0.85, 0 }, { 0.85, 0 } },
			{ { 0, -0.85 }, { 0, 0.85 } },
		},
	},
	{
		name = "Lost City",
		floor = C(48, 132, 112),
		wall = C(206, 219, 188),
		trim = C(37, 108, 115),
		accent = C(133, 234, 204),
		glyph = {
			{ { 0, -0.76 }, { 0.76, 0 }, { 0, 0.76 }, { -0.76, 0 }, { 0, -0.76 } },
			{ { -0.32, 0 }, { 0, 0.32 }, { 0.32, 0 }, { 0, -0.32 }, { -0.32, 0 } },
		},
	},
	{
		name = "Jellyfish Canyon",
		floor = C(69, 84, 184),
		wall = C(65, 81, 143),
		trim = C(43, 48, 92),
		accent = C(212, 144, 251),
		glyph = {
			{ { -0.70, 0 }, { -0.52, 0.48 }, { 0, 0.67 }, { 0.52, 0.48 }, { 0.70, 0 }, { -0.70, 0 } },
			{ { -0.38, 0 }, { -0.48, -0.57 } },
			{ { 0, 0 }, { 0.05, -0.70 } },
			{ { 0.38, 0 }, { 0.47, -0.57 } },
		},
	},
	{
		name = "Abyssal Vents",
		floor = C(52, 46, 89),
		wall = C(65, 76, 87),
		trim = C(37, 49, 65),
		accent = C(247, 156, 77),
		glyph = {
			{ { -0.72, -0.63 }, { -0.60, -0.05 }, { -0.75, 0.55 } },
			{ { 0, -0.72 }, { 0.21, -0.07 }, { 0.02, 0.76 } },
			{ { 0.67, -0.63 }, { 0.50, 0.07 }, { 0.73, 0.55 } },
		},
	},
	{
		name = "Pearl Grotto",
		floor = C(24, 162, 180),
		wall = C(240, 223, 186),
		trim = C(155, 110, 53),
		accent = C(255, 215, 121),
		glyph = {
			{
				{ -0.72, 0.24 },
				{ -0.49, 0.61 },
				{ 0, 0.74 },
				{ 0.49, 0.61 },
				{ 0.72, 0.24 },
				{ 0, -0.55 },
				{ -0.72, 0.24 },
			},
			{ { -0.49, 0.61 }, { 0, -0.55 }, { 0, 0.74 } },
			{ { 0, -0.55 }, { 0.49, 0.61 } },
		},
	},
}

local function extent(part: BasePart, along: Vector3): number
	local cf, size = part.CFrame, part.Size
	return math.abs(cf.RightVector:Dot(along)) * size.X
		+ math.abs(cf.UpVector:Dot(along)) * size.Y
		+ math.abs(cf.LookVector:Dot(along)) * size.Z
end

local function build(strip: BasePart, target: BasePart, theme: Theme, index: number, tile: number): Model?
	local center = strip.Position + Vector3.yAxis * extent(strip, Vector3.yAxis) * 0.5
	local delta = target.Position - strip.Position
	local axis = if strip.Size.X >= strip.Size.Z then strip.CFrame.RightVector else strip.CFrame.LookVector
	local horizontal = V(axis.X, 0, axis.Z)
	if horizontal.Magnitude < 0.01 then
		return nil
	end
	local forward = if delta:Dot(horizontal) >= 0 then horizontal else -horizontal
	local origin = CFrame.lookAt(center, center - forward)
	local length, width = extent(strip, origin.LookVector), extent(strip, origin.RightVector)
	local net = origin:PointToObjectSpace(target.Position)
	local halfMouth = extent(target, origin.RightVector) * 0.5
	local top = net.Y + extent(target, Vector3.yAxis) * 0.5
	local rim = math.clamp((width * 0.5 - halfMouth) * 0.38, 0.2, 0.53)
	local forecourt = -length * 0.5 + 1.65
	local endline = math.min(length * 0.5 - 0.12, net.Z - 0.18)

	local model = Instance.new("Model")
	model.Name = "OceanTrainingVisuals"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model:SetAttribute("Theme", theme.name)
	model:SetAttribute("Version", VERSION)
	local artScale = width / REFERENCE_BASE_WIDTH
	model:SetAttribute("ReferenceLane", index)
	model:SetAttribute("ReferenceScale", V(artScale, artScale, length / REFERENCE_LENGTHS[index]))
	model:SetAttribute("RailLength", length)
	local fallback = Instance.new("Folder")
	fallback.Name = "LaneTrimFallback"
	fallback.Parent = model
	local function part(name: string, size: Vector3, cf: CFrame, color: Color3, studded: boolean?): Part
		local item = Instance.new("Part")
		item.Name, item.Size, item.CFrame, item.Color = name, size, origin * cf, color
		item.Anchored, item.CastShadow = true, false
		item.CanCollide, item.CanQuery, item.CanTouch = false, false, false
		item.Material = Enum.Material.SmoothPlastic
		item.TopSurface, item.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if studded then
			Studs.apply(item, tile)
		end
		item.Parent = model
		return item
	end
	local function block(
		name: string,
		x: number,
		y: number,
		z: number,
		size: Vector3,
		color: Color3,
		studded: boolean?
	): Part
		return part(name, size, CFrame.new(x, y, z), color, studded)
	end
	local function beam(
		name: string,
		a: Vector3,
		b: Vector3,
		beamWidth: number,
		height: number,
		color: Color3,
		studded: boolean?
	): Part
		return part(name, V(beamWidth, height, (b - a).Magnitude), CFrame.lookAt((a + b) * 0.5, b), color, studded)
	end
	-- Full rows of the existing HD Studs material, framed by smooth inlays.
	local step = tile / 4
	local studWidth = math.floor((width - 0.34) / step) * step
	local studLength = math.floor((length * 0.5 - forecourt - 0.15) / step) * step
	local pitchStart = forecourt + (length * 0.5 - forecourt - studLength) * 0.5
	block("LaneBase", 0, -0.105, 0, V(width + 0.56 * artScale, 0.28, length), theme.trim)
	block("LaneInlay", 0, 0.039, 0, V(width + 0.53 * artScale, 0.02, length - 0.024), theme.wall)
	block("StuddedPitch", 0, 0.058, pitchStart + studLength * 0.5, V(studWidth, 0.024, studLength), theme.floor, true)
	block("EntryPad", 0, 0.062, forecourt - 0.82, V(width - 0.6, 0.028, 1.28), theme.wall:Lerp(WHITE, 0.23))
	local function fallbackPart(item: Part)
		item:SetAttribute("ReferenceFallback", true)
		item.Parent = fallback
	end
	local line = studWidth * 0.5 - 0.22
	local startline = pitchStart + 0.12
	local boxWidth, boxDepth = halfMouth * 0.85, 2.25
	for _, side in { -1, 1 } do
		block("Touchline", side * line, 0.082, (startline + endline) * 0.5, V(0.08, 0.018, endline - startline), WHITE)
		block("PenaltyBoxSide", side * boxWidth, 0.082, endline - boxDepth * 0.5, V(0.08, 0.018, boxDepth), WHITE)
		local edge = side * (width / 2 - rim * 0.5)
		fallbackPart(block("Sidewall", edge, 0.19, 0, V(rim, 0.38, length), theme.trim))
		fallbackPart(block("RailInlay", edge, 0.38, 0, V(rim * 0.78, 0.07, length - 0.16), theme.accent))
		for _, z in { -length * 0.5 + 0.47, length * 0.5 - 0.43 } do
			fallbackPart(block("CurbFoot", edge, 0.22, z, V(rim + 0.20, 0.44, 0.73), theme.trim))
			fallbackPart(block("CurbCap", edge, 0.46, z, V(rim + 0.13, 0.12, 0.63), theme.wall))
		end
	end
	for _, z in { startline, endline } do
		block("FieldLine", 0, 0.082, z, V(line * 2 - 0.08, 0.018, 0.08), WHITE)
	end
	block("PenaltyBoxLine", 0, 0.082, endline - boxDepth, V(boxWidth * 2 - 0.08, 0.018, 0.08), WHITE)
	local spot = part(
		"PenaltySpot",
		V(0.018, 0.23, 0.23),
		CFrame.new(0, 0.082, endline - boxDepth - 0.78) * CFrame.Angles(0, 0, math.pi / 2),
		WHITE
	)
	spot.Shape = Enum.PartType.Cylinder

	local badge = forecourt - 0.82
	fallbackPart(block("EntryPlaqueRim", 0, 0.086, badge, V(2.40, 0.03, 1.07), theme.accent))
	fallbackPart(block("EntryInlay", 0, 0.104, badge, V(2.25, 0.025, 0.92), theme.trim))
	for _, path in theme.glyph do
		for point = 2, #path do
			local a, b = path[point - 1], path[point]
			fallbackPart(
				beam(
					"EntryEmblem",
					V(a[1] * 0.86, 0.124, badge + a[2] * 0.46),
					V(b[1] * 0.86, 0.124, badge + b[2] * 0.46),
					0.095,
					0.04,
					theme.accent
				)
			)
		end
	end

	local artwork = target:Clone()
	artwork.Name = "OceanGoalNet"
	artwork:SetAttribute("PartRole", nil)
	artwork:SetAttribute("Purpose", nil)
	artwork.Color, artwork.Transparency, artwork.CastShadow = WHITE, 0, false
	artwork.MaterialVariant = ""
	artwork.CanCollide, artwork.CanQuery, artwork.CanTouch = false, false, false
	artwork.Parent = model
	for _, side in { -1, 1 } do
		local post = net.X + side * (halfMouth + 0.09)
		block("GoalUpright", post, top * 0.5, net.Z, V(0.15, top, 0.21), WHITE)
	end

	block("GoalCrossbar", net.X, top + 0.08, net.Z, V(halfMouth * 2 + 0.25, 0.16, 0.22), WHITE)
	local scenery =
		Scenery.build(model, origin * CFrame.new(net.X, 0, net.Z), index, theme.wall, theme.trim, theme.accent)
	for _, item in scenery:GetDescendants() do
		if item:IsA("BasePart") and item.Name ~= "GoalFooting" then
			item:SetAttribute("ReferenceFallback", true)
		end
	end
	Details.build(model, origin, index, badge, net, width * 0.5 - 0.15)
	model.WorldPivot = origin
	model:AddTag("OceanTrainingVisuals")
	return model
end

local function hideLegacy(root: Instance?)
	if not root then
		return
	end
	for _, item in root:GetDescendants() do
		if item:IsA("BasePart") or item:IsA("Decal") then
			-- Both classes expose the same transparency property.
			local surface = item :: BasePart
			if surface.Transparency ~= 1 then
				if surface:GetAttribute("BeforeOceanTrainingTransparency") == nil then
					surface:SetAttribute("BeforeOceanTrainingTransparency", surface.Transparency)
				end
				surface.Transparency = 1
			end
		end
	end
end

function Lanes.apply(world: Instance): number
	local training = Refs.training(world)
	if world.Name ~= "World2" or not training then
		return 0
	end
	local tile = if Scale.relative(world) < 0.95 then 3.6 else 4.8
	local models = {}
	for index, theme in THEMES do
		local lane = training:FindFirstChild("TrainingLane" .. index)
		local strip = lane and lane:FindFirstChild("TrainingStrip")
		local target = lane and Goal.net(lane)
		if not (lane and strip and strip:IsA("BasePart") and target) then
			continue
		end
		local old = lane:FindFirstChild("OceanTrainingVisuals")
		if old and old:GetAttribute("Version") == VERSION then
			continue
		end
		local visual = build(strip, target, theme, index, tile)
		if not visual then
			continue
		end
		if target:GetAttribute("PartRole") == nil then
			target:SetAttribute("PartRole", "TrainingTarget")
			target:SetAttribute("Purpose", "Original goal plane for training shot contact")
		end
		hideLegacy(lane:FindFirstChild("ImportedField"))
		hideLegacy(lane:FindFirstChild("BiomeReferenceVisuals"))
		if old then
			old:Destroy()
		end
		visual.Parent = lane
		table.insert(models, visual)
	end
	if #models > 0 then
		task.defer(function()
			for _, model in models do
				ModelArt.apply(model)
				task.wait()
			end
		end)
	end
	return #models
end

return Lanes
