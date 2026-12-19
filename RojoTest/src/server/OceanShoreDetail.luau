--!strict
-- Add themed shoreline groups to the authored World2 fields without rebuilding them.
local Refs = require(game.ReplicatedStorage.Shared.WorldRefs)
local Ground = require(script.Parent.OceanReefGround)
local Models = require(script.Parent.OceanShoreModels)
local HDStuds = require(script.Parent.HDStuds)

local ShoreDetail = {}
local VERSION = 3
local STRIDE = 1.2
local SUPPORT_NAMES = {
	InnerEast = true,
	InnerWest = true,
	OuterEast = true,
	OuterWest = true,
	BiomeBank1_1 = true,
	BiomeBank1_2 = true,
	SandBank = true,
}
local TERRACE_NAMES = { SandShelf = true, SandShoulder = true, BlueLimestone = true, StoneTier = true }

type Placement = { name: string, x: number, s: number }
type ZoneDesign = { scenery: string, accent: string, left: { Placement }, right: { Placement } }
type Bounds = { center: Vector3, half: Vector3 }

local function at(name: string, x: number, s: number): Placement
	return { name = name, x = x, s = s }
end

local designs: { ZoneDesign } = {
	{
		scenery = "CoralGardens",
		accent = "FFD2A0",
		left = {
			at("CoralNursery", 54, 32),
			at("ShellTerrace", 54, 94),
			at("CoralNursery", 54, 153),
			at("CoralNursery", 54, 223),
			at("ShellTerrace", 54, 281),
		},
		right = {
			at("ShellTerrace", 54, 55),
			at("CoralNursery", 54, 112),
			at("ShellTerrace", 54, 179),
			at("CoralNursery", 54, 239),
			at("ShellTerrace", 54, 292),
		},
	},
	{
		scenery = "KelpForest",
		accent = "F0C86B",
		left = {
			at("AmberGrove", 68, 38),
			at("KelpArch", 84, 109),
			at("AmberGrove", 60, 169),
			at("AmberGrove", 91, 236),
			at("KelpArch", 111, 285),
		},
		right = {
			at("KelpArch", 79, 40),
			at("AmberGrove", 61, 99),
			at("AmberGrove", 86, 150),
			at("KelpArch", 76, 214),
			at("AmberGrove", 62, 270),
		},
	},
	{
		scenery = "SunkenFleet",
		accent = "F2BE77",
		left = {
			at("SalvageLoads", 53, 52),
			at("SalvageLoads", 56, 110),
			at("ExposedHull", 85, 170),
			at("SalvageLoads", 53, 222),
			at("SalvageLoads", 68, 282),
		},
		right = {
			at("SalvageLoads", 53, 45),
			at("ExposedHull", 92, 118),
			at("SalvageLoads", 55, 164),
			at("SalvageLoads", 56, 230),
			at("SalvageLoads", 57, 294),
		},
	},
	{
		scenery = "LostCity",
		accent = "A9F3D7",
		left = {
			at("MosaicCourt", 52, 39),
			at("StoneGuardian", 52, 94),
			at("MosaicCourt", 68, 147),
			at("StoneGuardian", 51, 208),
			at("MosaicCourt", 68, 276),
		},
		right = {
			at("StoneGuardian", 53, 46),
			at("MosaicCourt", 72, 104),
			at("StoneGuardian", 55, 167),
			at("MosaicCourt", 69, 225),
			at("StoneGuardian", 53, 288),
		},
	},
	{
		scenery = "JellyfishCanyon",
		accent = "E8A4FB",
		left = {
			at("JellyGrotto", 68, 45),
			at("SapphireLamps", 52, 100),
			at("JellyGrotto", 75, 150),
			at("SapphireLamps", 51, 210),
			at("JellyGrotto", 73, 274),
		},
		right = {
			at("SapphireLamps", 52, 44),
			at("JellyGrotto", 68, 105),
			at("SapphireLamps", 53, 164),
			at("JellyGrotto", 71, 223),
			at("SapphireLamps", 55, 282),
		},
	},
	{
		scenery = "VentFields",
		accent = "FFD098",
		left = {
			at("BasaltNeedles", 74, 42),
			at("TubewormBeds", 53, 96),
			at("BasaltNeedles", 73, 149),
			at("TubewormBeds", 54, 211),
			at("BasaltNeedles", 74, 280),
		},
		right = {
			at("TubewormBeds", 52, 38),
			at("BasaltNeedles", 70, 104),
			at("TubewormBeds", 52, 157),
			at("BasaltNeedles", 78, 222),
			at("TubewormBeds", 52, 289),
		},
	},
	{
		scenery = "AbyssalTrench",
		accent = "94BCF2",
		left = {
			at("AmmoniteStrata", 70, 46),
			at("AbyssalOutcrop", 53, 109),
			at("AmmoniteStrata", 70, 165),
			at("AbyssalOutcrop", 55, 229),
			at("AmmoniteStrata", 76, 282),
		},
		right = {
			at("AbyssalOutcrop", 54, 44),
			at("AmmoniteStrata", 73, 110),
			at("AbyssalOutcrop", 52, 165),
			at("AmmoniteStrata", 70, 224),
			at("AbyssalOutcrop", 56, 277),
		},
	},
	{
		scenery = "PearlGrotto",
		accent = "BCFFE8",
		left = {
			at("PearlShelf", 68, 40),
			at("MintGeode", 54, 98),
			at("PearlShelf", 57, 152),
			at("MintGeode", 62, 214),
			at("PearlShelf", 69, 269),
		},
		right = {
			at("MintGeode", 68, 44),
			at("PearlShelf", 62, 105),
			at("MintGeode", 53, 165),
			at("PearlShelf", 72, 220),
			at("MintGeode", 61, 273),
		},
	},
}

local function bounds(cf: CFrame, size: Vector3): Bounds
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local half = (
		Vector3.new(math.abs(r.X), math.abs(r.Y), math.abs(r.Z)) * size.X
		+ Vector3.new(math.abs(u.X), math.abs(u.Y), math.abs(u.Z)) * size.Y
		+ Vector3.new(math.abs(l.X), math.abs(l.Y), math.abs(l.Z)) * size.Z
	) / 2
	return { center = cf.Position, half = half }
end

local function hasRoom(candidate: Bounds, blockers: { Bounds }): boolean
	for _, obstacle in blockers do
		local delta = candidate.center - obstacle.center
		local limit = candidate.half + obstacle.half
		if
			math.abs(delta.X) < limit.X + 0.25
			and math.abs(delta.Y) < limit.Y - 0.025
			and math.abs(delta.Z) < limit.Z + 0.25
		then
			return false
		end
	end
	return true
end

-- Try the drawn site first, then adjacent places on the same bank for the pieces already in the scene.
local LENGTH_OFFSETS = { 0, -6, 6, -13.2, 13.2, -21.6, 21.6, -31.2, 31.2 }
local WIDTH_OFFSETS = { 0, -3.6, 3.6, -7.2, 7.2, -12, 12, -18, 18, 28.8, 40.8, 52.8, 69.6, 86.4 }

local function place(
	model: Model,
	folder: Folder,
	field: BasePart,
	surfaces: any,
	blockers: { Bounds },
	side: number,
	x: number,
	s: number,
	firstZone: boolean
): boolean
	local foundation = model:FindFirstChildWhichIsA("BasePart") :: BasePart
	local footprint = Vector2.new(foundation.Size.X, foundation.Size.Z)
	local localBox, boxSize = model:GetBoundingBox()
	local yaw = if model.Name == "StoneGuardian" or model.Name == "PearlShelf"
		then side * math.pi / 2
		else if side == 1 then 0 else math.pi
	local rotate = CFrame.Angles(0, yaw, 0)
	local lateralLimit = if firstZone then 88.8 else 158.4
	for _, dz in LENGTH_OFFSETS do
		for _, dx in WIDTH_OFFSETS do
			local bankX = math.round((x + dx) / STRIDE) * STRIDE
			local distance = math.round((s + dz) / STRIDE) * STRIDE
			if bankX < 42 or bankX > lateralLimit or distance < 12 or distance > field.Size.Z - 12 then
				continue
			end
			local cf = field.CFrame * CFrame.new(side * bankX, 0, field.Size.Z / 2 - distance) * rotate
			local fitted = Ground.project(surfaces, cf, footprint)
			if not fitted or fitted.Position.Y < field.Position.Y + 1 or fitted.Position.Y > field.Position.Y + 20 then
				continue
			end
			local v = bounds(fitted * localBox, boxSize)
			local relative = field.CFrame:PointToObjectSpace(v.center)
			if
				math.abs(relative.X) - v.half.X < field.Size.X / 2 + 5
				or math.abs(relative.X) + v.half.X > lateralLimit - 0.2
				or math.abs(relative.Z) + v.half.Z > field.Size.Z / 2 - 2.4
				or not hasRoom(v, blockers)
			then
				continue
			end
			model:PivotTo(fitted)
			model:SetAttribute("PlacementRole", "Grounded")
			model:SetAttribute("SupportFootprint", footprint)
			model:SetAttribute("ShoreSide", if side < 0 then "Left" else "Right")
			model.Parent = folder
			table.insert(blockers, v)
			return true
		end
	end
	model:Destroy()
	return false
end

local function applyStuds(part: BasePart)
	-- Colour-baked meshes and translucent water, glass and emissive pieces keep their own surfaces.
	if part.Transparency ~= 0 or part.MaterialVariant ~= "" or part.Material ~= Enum.Material.SmoothPlastic then
		return
	end
	if not (part:IsA("Part") or part:IsA("WedgePart") or part:IsA("CornerWedgePart")) then
		return
	end
	if part:FindFirstChildWhichIsA("DataModelMesh") or part:FindFirstChildWhichIsA("Decal") then
		return
	end
	local size = part.Size
	local span = size.X + size.Y + size.Z - math.max(size.X, size.Y, size.Z) - math.min(size.X, size.Y, size.Z)
	HDStuds.apply(part, if span < 1.2 then 3.6 else 4.8)
end

function ShoreDetail.apply(world: Instance)
	for index, design in designs do
		local zone = Refs.zone(world, index)
		local field = Refs.field(world, index)
		local environment = zone and zone:FindFirstChild("Environment")
		local geometry = zone and zone:FindFirstChild("Geometry")
		if not field or not environment or not geometry then
			continue
		end
		local previous = environment:FindFirstChild("Shoreline")
		if previous and previous:GetAttribute("ShoreDetailVersion") == VERSION then
			continue
		end
		assert(not previous or previous:GetAttribute("ShoreDetailVersion"), "Unowned Shoreline folder")
		local scenery = environment:FindFirstChild(design.scenery)
		local surfaces = Ground.collect(geometry, SUPPORT_NAMES)
		local blockers: { Bounds } = {}
		if scenery then
			for _, shelf in Ground.collect(scenery, TERRACE_NAMES) do
				table.insert(surfaces, shelf)
			end
			for _, part in scenery:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency < 0.95 then
					table.insert(blockers, bounds(part.CFrame, part.Size))
					applyStuds(part)
				end
			end
		end
		local folder = Instance.new("Folder")
		folder.Name = "Shoreline"
		local missing = 0
		for _, side in { -1, 1 } do
			local layout = if side < 0 then design.left else design.right
			for _, slot in ipairs(layout) do
				if
					not place(
						Models.build(slot.name),
						folder,
						field,
						surfaces,
						blockers,
						side,
						slot.x,
						slot.s,
						index == 1
					)
				then
					local compact = Models.accent(index, slot.name)
					if not place(compact, folder, field, surfaces, blockers, side, 51.6, slot.s, index == 1) then
						missing += 1
					end
				end
			end
			local beaconSites = if side < 0 then { 75, 137, 202, 267 } else { 49, 115, 186, 251 }
			for _, s in ipairs(beaconSites) do
				local beacon = Models.beacon(Color3.fromHex(design.accent))
				place(beacon, folder, field, surfaces, blockers, side, if index == 1 then 42 else 44.4, s, index == 1)
			end
		end
		folder:SetAttribute("ShoreDetailVersion", VERSION)
		folder:SetAttribute("UnplacedGroups", missing)
		folder.Parent = environment
		if previous then
			previous:Destroy()
		end
	end
end

return ShoreDetail
