--!strict
local Grid = require(game.ReplicatedStorage.Shared.Core.SurfaceGrid)
local HDStuds = require(script.Parent.HDStuds)
local WallCoverage = require(script.Parent.LobbyWallCoverage)

local Perimeter = {}
local C, V = Color3.fromRGB, Vector3.new
local navy, steel, plate = C(31, 44, 71), C(66, 92, 130), C(159, 185, 218)
local white, glass = C(219, 234, 249), C(32, 63, 107)
local cyan, violet, amber = C(85, 201, 246), C(149, 132, 247), C(248, 177, 82)

local profiles = {
	{ source = "RearTerraces", target = "SternBulkhead" },
	{ source = "SideTerraces1", target = "WestBulkhead" },
	{ source = "SideTerraces2", target = "EastBulkhead" },
	{ source = "EntranceTunnel", target = "ArrivalButtresses" },
}

type Box = { lo: Vector3, hi: Vector3 }

local function model(parent: Instance, name: string): Model
	local node = Instance.new("Model")
	node.Name, node.Parent = name, parent
	node.WorldPivot = CFrame.identity
	return node
end

local function block(
	parent: Instance,
	name: string,
	frame: CFrame,
	size: Vector3,
	color: Color3,
	material: Enum.Material,
	solid: boolean?
): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, frame, color, material
	p.Anchored, p.CanTouch, p.CanCollide, p.CanQuery = true, false, solid == true, solid == true
	p.CastShadow = solid == true
	if material == Enum.Material.Plastic then
		HDStuds.apply(p, 4.8)
	end
	p.Parent = parent
	return p
end

local function light(parent: Instance, frame: CFrame, size: Vector3, color: Color3)
	block(parent, "StatusLight", frame, size, color, Enum.Material.Neon)
end

local function footprint(box: Box): Grid.Rect
	return { box.lo.X, box.hi.X, box.lo.Z, box.hi.Z }
end

-- Partition overlaps at corners and at the arrival buttresses. Keep both cap
-- and armour faces on the source lattice, without competing coplanar surfaces.
local function subtract(box: Box, cut: Box): { Box }
	local lo, hi = math.max(box.lo.Y, cut.lo.Y), math.min(box.hi.Y, cut.hi.Y)
	if
		hi - lo <= 0.001
		or cut.hi.X <= box.lo.X + 0.001
		or cut.lo.X >= box.hi.X - 0.001
		or cut.hi.Z <= box.lo.Z + 0.001
		or cut.lo.Z >= box.hi.Z - 0.001
	then
		return { box }
	end
	local pieces = {}
	if lo > box.lo.Y + 0.001 then
		table.insert(pieces, { lo = box.lo, hi = V(box.hi.X, lo, box.hi.Z) })
	end
	if hi < box.hi.Y - 0.001 then
		table.insert(pieces, { lo = V(box.lo.X, hi, box.lo.Z), hi = box.hi })
	end
	for _, rect in Grid.subtract(footprint(box), footprint(cut)) do
		if rect[2] - rect[1] > 0.001 and rect[4] - rect[3] > 0.001 then
			table.insert(pieces, { lo = V(rect[1], lo, rect[3]), hi = V(rect[2], hi, rect[4]) })
		end
	end
	return pieces
end

local function structuralBounds(p: BasePart, sourceSeam: CFrame): Box
	-- The world references share a 1.2-stud wall lattice. Quantize in local
	-- space so the long move to World3 cannot open seams between the blocks.
	local function snap(point: Vector3): Vector3
		return V(
			math.round(point.X / 1.2) * 1.2,
			math.round((point.Y + 0.378) / 1.2) * 1.2 - 0.378,
			math.round(point.Z / 1.2) * 1.2
		)
	end
	local position = sourceSeam:PointToObjectSpace(p.Position)
	return { lo = snap(position - p.Size / 2), hi = snap(position + p.Size / 2) }
end

local function copyProfile(root: Model, authored: Instance, seam: CFrame, sourceSeam: CFrame)
	local occupied: { Box } = {}
	-- Lay all roof decks first so their exposed edges continue across each corner.
	for _, caps in { true, false } do
		for _, profile in profiles do
			local original = assert(authored:FindFirstChild(profile.source))
			local existing = root:FindFirstChild(profile.target)
			local wall = if existing then existing else model(root, profile.target)
			for _, p in original:GetDescendants() do
				if not p:IsA("BasePart") or p.Transparency == 1 or not WallCoverage.isBacking(p) then
					continue
				end
				local cap = p.Name:find("Grass", 1, true) ~= nil
				if cap ~= caps then
					continue
				end
				local bounds = structuralBounds(p, sourceSeam)
				local pieces = { bounds }
				for _, cut in occupied do
					local remaining = {}
					for _, piece in pieces do
						for _, result in subtract(piece, cut) do
							table.insert(remaining, result)
						end
					end
					pieces = remaining
				end
				local tint = if cap
					then (if bounds.hi.Y > 46 then white else plate)
					elseif bounds.hi.Y > 34 then steel
					else navy
				for _, piece in pieces do
					block(
						wall,
						if cap then "RoofDeck" else "Armor",
						seam * CFrame.new((piece.lo + piece.hi) / 2),
						piece.hi - piece.lo,
						tint,
						Enum.Material.Plastic,
						true
					)
				end
				table.insert(occupied, bounds)
			end
		end
	end
end

local function viewports(parent: Instance, frame: CFrame, name: string, tint: Color3)
	local section = model(parent, name)
	block(section, "WindowFrame", frame, V(21.6, 8.4, 1.2), plate, Enum.Material.Plastic)
	block(
		section,
		"ObservationGlass",
		frame * CFrame.new(0, 0, 0.65),
		V(19.2, 6, 0.2),
		glass,
		Enum.Material.SmoothPlastic
	)
	for _, x in { -7.2, 0, 7.2 } do
		block(
			section,
			"PressureMullion",
			frame * CFrame.new(x, 0, 0.79),
			V(1.2, 6, 0.28),
			navy,
			Enum.Material.SmoothPlastic
		)
	end
	light(section, frame * CFrame.new(0, -2.9, 0.86), V(16.8, 0.15, 0.15), tint)
	block(
		section,
		"GlassReflection",
		frame * CFrame.new(-2.4, 1.8, 0.77) * CFrame.Angles(0, 0, math.rad(10)),
		V(9.6, 0.25, 0.06),
		C(75, 120, 166),
		Enum.Material.SmoothPlastic
	)
end

local function radiator(parent: Instance, frame: CFrame, tint: Color3)
	local unit = model(parent, "ThermalRadiator")
	-- Both feet bear on the elevated ring deck, against the armour behind them.
	block(unit, "Base", frame * CFrame.new(0, 0.6, 1.18), V(9.6, 1.2, 2.4), steel, Enum.Material.Plastic)
	block(unit, "Housing", frame * CFrame.new(0, 5.4, 1.18), V(7.2, 8.4, 2.4), white, Enum.Material.Plastic)
	block(unit, "HeatSink", frame * CFrame.new(0, 5.4, 2.38), V(4.8, 6, 0.48), navy, Enum.Material.SmoothPlastic)
	for y = 3, 7.8, 1.2 do
		block(unit, "Louver", frame * CFrame.new(0, y, 2.65), V(4.8, 0.36, 0.42), steel, Enum.Material.SmoothPlastic)
	end
	for _, x in { -3, 3 } do
		light(unit, frame * CFrame.new(x, 5.4, 2.42), V(0.24, 6, 0.2), tint)
	end
end

local function dress(root: Model, seam: CFrame)
	local rear = assert(root:FindFirstChild("SternBulkhead"))
	local sternFrame = seam * CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0)
	for _, x in { -48, -24, 0, 24, 48 } do
		viewports(rear, sternFrame * CFrame.new(x, 42, -149.98), "SternObservationBay", violet)
	end
	local sign = block(
		rear,
		"StationNameplate",
		sternFrame * CFrame.new(0, 33, -144.86),
		V(37.2, 4.8, 0.72),
		navy,
		Enum.Material.SmoothPlastic
	)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.CanvasSize = "StationName", Enum.NormalId.Back, Vector2.new(640, 90)
	gui.LightInfluence, gui.MaxDistance = 0, 220
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextColor3, label.TextScaled = Enum.Font.GothamBlack, white, true
	label.Text, label.Parent = "ORBITAL STATION", gui

	for _, side in { -1, 1 } do
		local wall = assert(root:FindFirstChild(if side < 0 then "WestBulkhead" else "EastBulkhead"))
		local function face(distance: number, y: number, z: number): CFrame
			return seam * CFrame.new(side * distance, y, z) * CFrame.Angles(0, -side * math.pi / 2, 0)
		end
		for _, z in { 27.6, 74.4, 122.4 } do
			viewports(wall, face(75.58, 42, z), "RingObservationBay", cyan)
		end
		for _, z in { 48, 105.6 } do
			radiator(wall, face(66, 15.222, z), if side == 1 then amber else cyan)
		end
		for _, z in { 18, 68.4, 120 } do
			local frame = face(60, 6, z)
			block(wall, "Rib", frame * CFrame.new(0, 0, 0.35), V(2.4, 12, 0.72), steel, Enum.Material.SmoothPlastic)
			light(wall, frame * CFrame.new(0, 1.8, 0.74), V(0.28, 4.8, 0.18), cyan)
		end
	end

	local arrival = assert(root:FindFirstChild("ArrivalButtresses"))
	for _, side in { -1, 1 } do
		for _, height in { 10.8, 21.6, 32.4 } do
			local frame = seam * CFrame.new(side * 74.4, height, 2.44)
			block(arrival, "ShoulderPanel", frame, V(19.2, 6, 0.48), steel, Enum.Material.SmoothPlastic)
			light(arrival, frame * CFrame.new(0, 0, 0.25), V(14.4, 0.24, 0.14), cyan)
		end
	end
end

function Perimeter.apply(lobby: Instance, sourceLobby: Instance, seam: CFrame, sourceSeam: CFrame)
	local environment = assert(lobby:FindFirstChild("Environment"))
	if environment:FindFirstChild("StationPerimeter") then
		return
	end
	local root = Instance.new("Model")
	root.Name = "StationPerimeter"
	root.WorldPivot = seam
	copyProfile(root, assert(sourceLobby:FindFirstChild("Environment")), seam, sourceSeam)
	local deck = model(root, "RingDeck")
	block(deck, "Underdeck", seam * CFrame.new(0, -4.578, 67.2), V(168, 6, 134.4), navy, Enum.Material.Plastic, true)
	dress(root, seam)
	root.Parent = environment

	local geometry = assert(lobby:FindFirstChild("Geometry"))
	local oldDeck = geometry:FindFirstChild("StationHull")
	if oldDeck then
		oldDeck:Destroy()
	end
	for _, name in { "WestBulkhead", "EastBulkhead", "SternBulkhead", "OperationsSign" } do
		local old = environment:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
end

return Perimeter
