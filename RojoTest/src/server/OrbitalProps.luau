--!strict
local HDStuds = require(script.Parent.HDStuds)

local Props = {}
local C, V = Color3.fromRGB, Vector3.new
local shell, trim, steel = C(220, 229, 239), C(143, 162, 183), C(49, 62, 82)
local rubber, amber = C(35, 40, 52), C(238, 163, 63)
local window = C(49, 119, 158)
local pi = math.pi
local xAxis, yAxis, zAxis = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis

function Props.model(parent: Instance, name: string, frame: CFrame): Model
	local node = Instance.new("Model")
	node.Name, node.WorldPivot = name, frame
	node.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	node.Parent = parent
	return node
end

local function part(
	node: Instance,
	name: string,
	frame: CFrame,
	size: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local piece = Instance.new("Part")
	piece.Name, piece.Size, piece.CFrame, piece.Color = name, size, frame, color
	piece.Anchored, piece.CanCollide, piece.CanTouch, piece.CanQuery = true, false, false, false
	piece.Material = material or Enum.Material.SmoothPlastic
	piece.CastShadow = material ~= Enum.Material.Neon and material ~= Enum.Material.Glass
	piece.Parent = node
	return piece
end

function Props.block(node: Instance, name: string, frame: CFrame, size: Vector3, at: Vector3, color: Color3): Part
	local piece = part(node, name, frame * CFrame.new(at), size, color)
	HDStuds.apply(piece, 4.8)
	return piece
end

function Props.light(node: Instance, frame: CFrame, size: Vector3, at: Vector3, color: Color3)
	part(node, "Light", frame * CFrame.new(at), size, color, Enum.Material.Neon)
end

local block, light = Props.block, Props.light

local function plate(node: Instance, name: string, frame: CFrame, size: Vector3, at: Vector3, color: Color3)
	part(node, name, frame * CFrame.new(at), size, color, Enum.Material.Metal)
end

local function glass(node: Instance, frame: CFrame, size: Vector3, at: Vector3, color: Color3, transparency: number)
	local pane = part(node, "Glazing", frame * CFrame.new(at), size, color, Enum.Material.Glass)
	pane.Transparency = transparency
end

local function tube(
	node: Instance,
	name: string,
	frame: CFrame,
	from: Vector3,
	to: Vector3,
	diameter: number,
	color: Color3
)
	local direction = to - from
	local right = direction.Unit
	local up = if math.abs(right.Y) > 0.95 then zAxis else yAxis
	local normal = right:Cross(up).Unit
	local piece = part(
		node,
		name,
		frame * CFrame.fromMatrix((from + to) / 2, right, normal:Cross(right), normal),
		V(direction.Magnitude, diameter, diameter),
		color,
		Enum.Material.Metal
	)
	piece.Shape = Enum.PartType.Cylinder
end

local function bar(
	node: Instance,
	name: string,
	frame: CFrame,
	from: Vector3,
	to: Vector3,
	width: number,
	color: Color3
)
	local up = if math.abs((to - from).Unit.Y) > 0.95 then zAxis else yAxis
	local beam = CFrame.lookAt((from + to) / 2, to, up)
	plate(node, name, frame * beam, V(width, width, (to - from).Magnitude), Vector3.zero, color)
end

local function sphere(node: Instance, name: string, frame: CFrame, at: Vector3, diameter: number, color: Color3)
	part(node, name, frame * CFrame.new(at), Vector3.one * diameter, color).Shape = Enum.PartType.Ball
end

local function foot(node: Instance, frame: CFrame, width: number, depth: number, color: Color3?)
	block(node, "Foundation", frame, V(width, 1.2, depth), V(0, 0.6, 0), color or steel)
end

local function hazard(node: Instance, frame: CFrame, width: number, y: number, z: number)
	for slot = 1, math.floor(width / 2.4) do
		local x = (slot - 0.5) * 2.4 - width / 2
		plate(node, "HazardStripe", frame, V(2.4, 0.08, 0.96), V(x, y, z), if slot % 2 == 0 then rubber else amber)
	end
end

local function steps(node: Instance, frame: CFrame, x: number, z: number, count: number)
	for index = 1, count do
		block(node, "Tread", frame, V(3.6, index * 1.2, 1.2), V(x, index * 0.6, z - index * 1.2), trim)
	end
	for _, dx in { -2.04, 2.04 } do
		local bottom = V(x + dx, 2.4, z - 1.2)
		local top = V(x + dx, (count + 1) * 1.2, z - count * 1.2)
		bar(node, "StairRail", frame, bottom, top, 0.24, amber)
		bar(node, "RailPost", frame, bottom - yAxis * 2.4, bottom, 0.33, amber)
		bar(node, "RailPost", frame, top - yAxis * 1.2, top, 0.33, amber)
	end
end

local function windows(
	node: Instance,
	frame: CFrame,
	count: number,
	spacing: number,
	y: number,
	z: number,
	color: Color3
)
	for slot = 1, count do
		local x = (slot - (count + 1) / 2) * spacing
		glass(node, frame, V(spacing - 0.48, 2.4, 0.36), V(x, y, z), color, 0.14)
		light(node, frame, V(spacing - 0.72, 0.15, 0.16), V(x, y - 0.97, z + 0.24), color)
	end
end

function Props.cargo(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 7.2, 4.8)
	for _, x in { -1.8, 1.8 } do
		block(node, "Case", frame, V(3.6, 2.4, 3.6), V(x, 2.4, 0), if x < 0 then trim else accent)
		plate(node, "Latch", frame, V(0.84, 0.6, 0.18), V(x, 2.7, 1.86), steel)
		for _, offset in { -1.2, 1.2 } do
			plate(node, "Edge", frame, V(0.28, 2.4, 0.24), V(x + offset, 2.4, 1.89), shell)
		end
	end
end

function Props.lamp(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 2.4, 2.4)
	block(node, "Post", frame, V(1.2, 4.8, 1.2), V(0, 3.6, 0), steel)
	light(node, frame, V(1.2, 0.96, 1.2), V(0, 6.48, 0), accent:Lerp(shell, 0.45))
	block(node, "Cap", frame, V(1.2, 1.2, 1.2), V(0, 7.56, 0), trim)
end

function Props.console(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 6, 3.6)
	block(node, "Cabinet", frame, V(4.8, 2.4, 2.4), V(0, 2.4, 0), trim)
	local panel = frame * CFrame.new(0, 3.75, 0.36) * CFrame.Angles(math.rad(-25), 0, 0)
	plate(node, "Panel", panel, V(4.2, 1.4, 0.4), Vector3.zero, steel)
	light(node, panel, V(2.4, 0.82, 0.18), V(-0.54, 0, 0.25), accent)
	for _, y in { -0.3, 0.3 } do
		light(node, panel, V(0.32, 0.22, 0.18), V(1.3, y, 0.25), amber)
	end
end

function Props.serviceLine(node: Instance, frame: CFrame, accent: Color3, length: number)
	local edge = length / 2
	for _, z in { -0.78, 0.78 } do
		tube(node, "Conduit", frame, V(-edge, 1.55, z), V(edge, 1.55, z), 0.64, trim)
		for x = -edge + 1.2, edge - 0.6, 4.8 do
			tube(node, "Coupler", frame, V(x - 0.36, 1.55, z), V(x + 0.36, 1.55, z), 0.98, accent)
		end
	end
	for _, x in { -edge + 1.2, 0, edge - 1.2 } do
		block(node, "ConduitFoot", frame, V(2.4, 1.2, 3.6), V(x, 0.6, 0), steel)
		block(node, "ConduitSaddle", frame, V(1.2, 0.6, 3.6), V(x, 1.32, 0), trim)
	end
end

function Props.planter(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 12, 4.8, trim)
	block(node, "PlanterBed", frame, V(12, 1.2, 3.6), V(0, 1.8, 0), C(116, 82, 52))
	light(node, frame, V(9.6, 0.24, 0.24), V(0, 1.8, 1.86), accent)
	for slot = -2, 2 do
		local x = slot * 2.1
		sphere(node, "Leaves", frame, V(x - 0.4, 2.91, -0.48), 1.78, C(71, 151, 70))
		sphere(node, "Leaves", frame, V(x + 0.42, 3.21, 0.44), 1.65, C(110, 179, 75))
		sphere(node, "Fruit", frame, V(x, 3.77, -0.15), 0.64, C(233, 142, 58))
	end
end

function Props.dish(node: Instance, frame: CFrame, accent: Color3, diameter: number, height: number, towerColor: Color3)
	foot(node, frame, 19.2, 16.8)
	for _, x in { -7.2, 7.2 } do
		for _, z in { -6, 6 } do
			block(node, "TowerShoe", frame, V(3.6, 1.2, 3.6), V(x, 1.8, z), trim)
			bar(node, "TowerLeg", frame, V(x, 2.4, z), V(x * 0.48, height - 2.4, z * 0.48), 1.8, towerColor)
			bar(node, "TowerBrace", frame, V(x, 2.4, z), V(-x * 0.68, height * 0.53, z * 0.68), 0.6, trim)
		end
	end
	block(node, "ServiceRing", frame, V(13.2, 1.2, 12), V(0, height - 2.4, 0), steel)
	light(node, frame, V(9.6, 0.29, 0.21), V(0, height - 2.38, 6.08), accent)
	local head = frame * CFrame.new(0, height, 0) * CFrame.Angles(math.rad(-34), math.rad(10), 0)
	local radius = diameter / 2
	tube(node, "Reflector", head, V(0, 0, -0.9), V(0, 0, 0.5), diameter * 0.82, shell)
	for index = 1, 16 do
		local angle = (index - 0.5) * 2 * pi / 16
		local panel = head * CFrame.Angles(0, 0, angle) * CFrame.new(radius * 0.85, 0, 0.84)
		plate(
			node,
			"ReflectorPanel",
			panel * CFrame.Angles(0, math.rad(-20), 0),
			V(radius * 0.36, radius * 0.33, 0.65),
			Vector3.zero,
			if index % 2 == 0 then shell else trim:Lerp(shell, 0.56)
		)
		bar(
			node,
			"FeedBrace",
			head,
			V(math.cos(angle) * radius * 0.78, math.sin(angle) * radius * 0.78, 0.92),
			V(0, 0, radius * 0.66),
			if index % 4 == 1 then 0.28 else 0.06,
			trim
		)
	end
	tube(node, "Feed", head, Vector3.zero, V(0, 0, radius * 0.72), 1.2, steel)
	sphere(node, "Receiver", head, V(0, 0, radius * 0.79), 1.8, accent)
end

function Props.hangar(node: Instance, frame: CFrame, accent: Color3, color: Color3, width: number, height: number)
	foot(node, frame, width + 2.4, 33.6)
	local portal = width / 2 - 2.4
	block(node, "BackWall", frame, V(width, height, 1.2), V(0, height / 2 + 1.2, -15.6), steel)
	for _, side in { -1, 1 } do
		block(node, "SideWall", frame, V(2.4, height, 30), V(side * portal, height / 2 + 1.2, -1.2), color)
		block(node, "PortalJamb", frame, V(2.4, height, 2.4), V(side * portal, height / 2 + 1.2, 13.8), shell)
		light(node, frame, V(0.24, height - 2.4, 0.24), V(side * (portal - 1.22), height / 2 + 1.2, 14.91), accent)
	end
	block(node, "Roof", frame, V(width, 2.4, 31.2), V(0, height + 2.4, -0.6), shell)
	block(node, "RaisedRoof", frame, V(width - 9.6, 2.4, 22.8), V(0, height + 4.8, -2.4), color)
	windows(node, frame, 5, (width - 10.8) / 5, height + 4.8, 9.18, window)
	for z = -12, 12, 6 do
		light(node, frame, V(width - 7.2, 0.24, 0.34), V(0, height + 1.06, z), accent:Lerp(shell, 0.45))
	end
	hazard(node, frame, width, 1.25, 16.1)
end

function Props.shuttle(node: Instance, frame: CFrame, accent: Color3)
	block(node, "Hull", frame, V(4.8, 2.4, 14.4), V(0, 3.6, 0), shell)
	block(node, "Nose", frame, V(3.6, 1.2, 3.6), V(0, 3, 8.4), shell)
	block(node, "Cabin", frame, V(3.6, 1.2, 7.2), V(0, 5.4, 1.2), trim)
	glass(node, frame, V(3.6, 1.2, 0.36), V(0, 5.38, 4.98), window, 0.08)
	for _, side in { -1, 1 } do
		local wing = frame * CFrame.new(side * 4.2, 3, -1.2) * CFrame.Angles(0, side * math.rad(15), 0)
		block(node, "Wing", wing, V(4.8, 1.2, 4.8), Vector3.zero, shell)
		block(node, "WingTip", wing, V(1.2, 1.2, 4.8), V(side * 2.4, 0, 0), amber)
		tube(node, "Engine", frame, V(side * 1.5, 3.6, -8.4), V(side * 1.5, 3.6, -5.4), 2.4, steel)
		light(node, frame, V(1.2, 0.6, 0.45), V(side * 1.5, 3.6, -8.42), accent)
		bar(node, "LandingGear", frame, V(side * 1.7, 0.5, -2.4), V(side * 1.7, 2.4, -2.4), 0.54, steel)
		plate(node, "LandingShoe", frame, V(0.9, 0.48, 2.1), V(side * 1.7, 0.24, -2.4), steel)
	end
	bar(node, "NoseGear", frame, V(0, 0.3, 4.8), V(0, 2.4, 4.8), 0.54, steel)
end

function Props.rover(node: Instance, frame: CFrame, accent: Color3, color: Color3)
	block(node, "Chassis", frame, V(7.2, 1.2, 10.8), V(0, 1.8, 0), steel)
	block(node, "Hull", frame, V(7.2, 1.2, 9.6), V(0, 3, 0.6), color)
	block(node, "Cabin", frame, V(4.8, 2.4, 4.8), V(0, 4.8, 0.6), shell)
	glass(node, frame, V(4.44, 1.44, 0.24), V(0, 4.8, 3.06), window, 0.1)
	for _, side in { -1, 1 } do
		for z = -3.6, 3.6, 3.6 do
			tube(node, "Tire", frame, V(side * 3, 1.35, z), V(side * 4.68, 1.35, z), 2.7, rubber)
			tube(node, "Hub", frame, V(side * 4.68, 1.35, z), V(side * 4.82, 1.35, z), 1.18, amber)
		end
		light(node, frame, V(1.2, 0.48, 0.22), V(side * 2.4, 3, 5.51), accent)
	end
	bar(node, "Antenna", frame, V(-1.2, 6, -0.6), V(-1.2, 8.4, -0.6), 0.19, steel)
	sphere(node, "AntennaCap", frame, V(-1.2, 8.4, -0.6), 0.6, amber)
end

function Props.cooling(node: Instance, frame: CFrame, accent: Color3, count: number)
	local width = count * 9.6 + 4.8
	foot(node, frame, width, 24)
	block(node, "PumpHousing", frame, V(width - 2.4, 3.6, 7.2), V(0, 3, 8.4), steel)
	for i = 1, count do
		local x = (i - (count + 1) / 2) * 9.6
		local height = if i % 2 == 1 then 13.2 else 9.6
		block(node, "VesselShoe", frame, V(7.2, 1.2, 7.2), V(x, 1.8, -3.6), trim)
		tube(node, "CryogenicVessel", frame, V(x, 2.4, -3.6), V(x, height, -3.6), 7.2, shell)
		tube(node, "Seal", frame, V(x, height - 2.4, -3.6), V(x, height - 1.2, -3.6), 7.62, accent)
		tube(node, "Cap", frame, V(x, height, -3.6), V(x, height + 1.2, -3.6), 5.4, steel)
		tube(node, "SupplyPipe", frame, V(x, 6.8, -1.2), V(x, 6.8, 6), 1.28, trim)
		tube(node, "ReturnPipe", frame, V(x, 3.1, 6), V(x, 6.8, 6), 1.28, trim)
		sphere(node, "PipeElbow", frame, V(x, 6.8, 6), 1.28, trim)
		tube(node, "PressureGauge", frame, V(x, 3.7, 11.96), V(x, 3.7, 12.22), 1.8, shell)
		light(node, frame, V(0.25, 0.8, 0.16), V(x + 0.16, 3.8, 12.31), accent)
	end
end

local function ring(node: Instance, frame: CFrame, radius: number, width: number, color: Color3)
	local step = 2 * pi / 24
	for index = 1, 24 do
		local angle = (index - 0.5) * step
		local link = frame * CFrame.Angles(0, 0, angle) * CFrame.new(radius, 0, 0)
		plate(
			node,
			"RingSegment",
			link,
			V(width, 2 * (radius + width / 2) * math.tan(step / 2), 1.2),
			Vector3.zero,
			color
		)
	end
end

function Props.gyroscope(node: Instance, frame: CFrame, accent: Color3, radius: number)
	foot(node, frame, 38.4, 26.4)
	local height = radius + 5.4
	for _, side in { -1, 1 } do
		local top = V(side * (radius + 1.2), height, 0)
		for _, z in { -8.4, 8.4 } do
			local base = V(side * 15.6, 2.4, z)
			block(node, "YokeFoot", frame, V(4.8, 1.2, 4.8), base - yAxis * 0.6, trim)
			bar(node, "YokeLeg", frame, base, top, 2.4, shell)
		end
		tube(node, "YokeAxle", frame, top - xAxis * 1.8, top + xAxis * 1.8, 4.8, steel)
	end
	local outer = frame * CFrame.new(0, height, 0) * CFrame.Angles(math.rad(29), 0, 0)
	local inner = outer * CFrame.Angles(0, math.rad(37), 0)
	ring(node, outer, radius, 2.4, shell)
	ring(node, inner, radius * 0.63, 1.65, accent)
	tube(node, "Axle", inner, V(-radius * 0.66, 0, 0), V(radius * 0.66, 0, 0), 1.2, trim)
	for _, side in { -1, 1 } do
		tube(node, "GimbalPivot", outer, V(0, side * radius * 0.63, 0), V(0, side * radius, 0), 1.35, steel)
	end
	sphere(node, "FlywheelHub", inner, Vector3.zero, 4.4, steel)
end

function Props.telescope(node: Instance, frame: CFrame, accent: Color3, radius: number, height: number)
	foot(node, frame, 20.4, 15.6)
	block(node, "Pier", frame, V(7.2, height - 1.2, 7.2), V(0, (height + 1.2) / 2, 0), shell)
	tube(node, "Mount", frame, V(-4.2, height, 0), V(4.2, height, 0), 3.6, steel)
	local head = frame * CFrame.new(0, height + 2.4, 0) * CFrame.Angles(math.rad(-32), math.rad(-12), 0)
	tube(node, "OpticalTube", head, V(0, 0, -7.2), V(0, 0, 6), radius * 2, trim)
	tube(node, "FocusRing", head, V(0, 0, 4.2), V(0, 0, 7.2), radius * 2.3, shell)
	tube(node, "Aperture", head, V(0, 0, 7.2), V(0, 0, 7.4), radius * 1.86, steel)
	tube(node, "PrimaryLens", head, V(0, 0, 7.4), V(0, 0, 7.5), radius * 1.45, accent)
end

function Props.grandstand(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 38.4, 24)
	for row = 1, 4 do
		local height = 1.2 + row * 1.2
		local z = 12 - (row - 1) * 4.8
		local depth = z + 12
		block(node, "Tier", frame, V(36, 1.2, depth), V(0, height - 0.6, (z - 12) * 0.5), trim)
		for _, x in { -8.4, 8.4 } do
			block(node, "Bench", frame, V(13.2, 1.2, 1.2), V(x, height + 0.6, z - 2.4), accent)
		end
	end
	for _, x in { -15.6, 15.6 } do
		block(node, "CanopyMast", frame, V(1.2, 10.8, 1.2), V(x, 11.4, -9.6), shell)
	end
	block(node, "Canopy", frame, V(38.4, 1.2, 9.6), V(0, 17.4, -7.2), shell)
	light(node, frame, V(33.6, 0.3, 0.22), V(0, 17.4, -2.34), accent)
end

function Props.crane(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 43.2, 26.4)
	for _, x in { -18, 18 } do
		for _, z in { -8.4, 8.4 } do
			block(node, "AnchorShoe", frame, V(4.8, 1.2, 4.8), V(x, 1.8, z), trim)
			bar(node, "CraneLeg", frame, V(x, 2.4, z), V(x, 23.4, 0), 2.4, amber)
		end
		bar(node, "CrossBrace", frame, V(x, 7.2, -6.6), V(x, 17.5, 2.4), 1.1, steel)
	end
	for _, y in { 21.6, 25.2 } do
		block(node, "GantryChord", frame, V(43.2, 1.2, 2.4), V(0, y, 0), amber)
	end
	for span = -18, 12, 6 do
		bar(node, "GantryWeb", frame, V(span, 21.6, 0), V(span + 6, 25.2, 0), 0.72, amber)
	end
	block(node, "Hoist", frame, V(4.8, 2.4, 3.6), V(2.4, 21.6, 0), steel)
	bar(node, "Cable", frame, V(2.4, 20.4, 0), V(2.4, 13.2, 0), 0.27, rubber)
	block(node, "LiftingHead", frame, V(2.4, 2.4, 2.4), V(2.4, 12, 0), amber)
	local work = frame * CFrame.new(2.4, 1.2, 0)
	foot(node, work, 12, 9.6, trim)
	tube(node, "ReplacementHousing", work, V(-4.8, 4.8, 0), V(4.8, 4.8, 0), 7.2, shell)
	tube(node, "Coupling", work, V(4.8, 4.8, 0), V(5.4, 4.8, 0), 7.65, accent)
	hazard(node, frame, 36, 1.25, 12)
end

function Props.stormLab(node: Instance, frame: CFrame, accent: Color3, count: number)
	local innerBand, outerBand = C(255, 215, 136), C(126, 54, 41)
	foot(node, frame, count * 14.4 + 2.4, 25.2)
	for slot = 1, count do
		local x = (slot - (count + 1) / 2) * 14.4
		local pod = frame * CFrame.new(x, 7.2, 0)
		tube(node, "PressureChamber", pod, V(0, 0, -10.8), V(0, 0, 10.8), 12, steel)
		for z = -9.6, 9.6, 4.8 do
			tube(node, "ArmouredRib", pod, V(0, 0, z - 0.75), V(0, 0, z + 0.75), 13.2, shell)
		end
		tube(node, "InspectionWindow", pod, V(0, 0, 10.8), V(0, 0, 10.95), 8.4, accent:Lerp(amber, 0.32))
		for band = 1, 3 do
			for segment = 1, 9 do
				local a = (segment - 1) * pi / 6 + band * 1.05
				local b = a + pi / 6
				local r = band * 0.94 + segment * 0.072
				local from = V(math.cos(a) * r, math.sin(a) * r * 0.68, 11)
				local to = V(math.cos(b) * (r + 0.072), math.sin(b) * (r + 0.072) * 0.68, 11)
				bar(node, "StormBand", pod, from, to, 0.28, if band % 2 == 0 then innerBand else outerBand)
			end
		end
		for _, dx in { -2.4, 2.4 } do
			tube(node, "SampleCylinder", frame, V(x + dx, 1.2, 11.85), V(x + dx, 4.8, 11.85), 1.2, trim)
		end
		light(node, frame, V(4.8, 0.24, 0.3), V(x, 11.9, 10.98), accent)
	end
end

function Props.solarWing(node: Instance, frame: CFrame, accent: Color3, count: number)
	foot(node, frame, 15.6 * count + 1.2, 16.8)
	local blue, cell = C(35, 71, 151), C(55, 107, 193)
	for slot = 1, count do
		local x = (slot - (count + 1) / 2) * 15.6
		block(node, "PivotPier", frame, V(3.6, 6, 3.6), V(x, 4.2, 0), trim)
		bar(node, "WingMount", frame, V(x, 6, -0.6), V(x, 10.2, 0), 1.56, steel)
		local wing = frame * CFrame.new(x, 10.2, 0) * CFrame.Angles(math.rad(-25), 0, 0)
		plate(node, "WingFrame", wing, V(14.4, 12, 0.84), Vector3.zero, shell)
		for col = -2, 2 do
			for row = -1, 1 do
				plate(
					node,
					"PhotovoltaicCell",
					wing,
					V(2.54, 3.54, 0.12),
					V(col * 2.7, row * 3.72, 0.48),
					if (col + row) % 2 == 0 then blue else cell
				)
			end
		end
		light(node, frame, V(3, 0.2, 0.19), V(x, 3.6, 1.88), accent)
	end
end

function Props.sampleTray(node: Instance, frame: CFrame, rock: Color3)
	foot(node, frame, 15.6, 9.6)
	for _, z in { -4.2, 4.2 } do
		block(node, "TrayRim", frame, V(15.6, 1.2, 1.2), V(0, 1.8, z), trim)
	end
	for _, x in { -7.2, 7.2 } do
		block(node, "TrayRim", frame, V(1.2, 1.2, 7.2), V(x, 1.8, 0), trim)
	end
	for i = 1, 9 do
		local x, z = (i - 5) * 1.45, (i % 3 - 1) * 2.15
		local size = 1.5 + i % 3 * 0.48
		local pose = frame * CFrame.new(x, 1.2, z) * CFrame.Angles(0, i * 0.76, 0)
		part(
			node,
			"MineralSample",
			pose * CFrame.new(0, size / 2, 0),
			V(size, size, size),
			rock:Lerp(amber, (i % 4) * 0.09),
			Enum.Material.Slate
		)
	end
	hazard(node, frame, 12, 2.45, 4.2)
end

function Props.greenhouse(node: Instance, frame: CFrame, accent: Color3, width: number, height: number)
	foot(node, frame, width + 2.4, 26.4)
	for x = -width / 2 + 2.4, width / 2 - 2.3, 4.8 do
		for _, z in { -5.4, 5.4 } do
			block(node, "Planter", frame, V(4.8, 2.4, 7.2), V(x, 2.4, z), C(116, 82, 52))
			for _, dz in { -2.4, 0, 2.4 } do
				local green = if dz == 0 then C(87, 181, 74) else C(53, 141, 80)
				bar(node, "Stem", frame, V(x, 3.6, z + dz), V(x, 5.8, z + dz), 0.35, C(49, 114, 65))
				sphere(node, "Foliage", frame, V(x, 5.2, z + dz), 2.33, green)
				sphere(
					node,
					"Fruit",
					frame,
					V(x + 0.45, 6.23, z + dz),
					0.85,
					if z > 0 then C(237, 138, 64) else C(216, 203, 83)
				)
			end
		end
	end
	for x = -width / 2, width / 2 + 0.1, 4.8 do
		for _, side in { -1, 1 } do
			bar(node, "GlazingRib", frame, V(x, 1.2, side * 12), V(x, height, side * 12), 0.59, shell)
			bar(node, "RoofRib", frame, V(x, height, side * 12), V(x, height + 4.8, 0), 0.59, shell)
		end
	end
	for _, side in { -1, 1 } do
		glass(node, frame, V(width, height - 1.2, 0.18), V(0, (height + 1.2) / 2, side * 12), accent, 0.66)
		local roof = frame * CFrame.new(0, height + 2.4, side * 6) * CFrame.Angles(side * math.atan(0.4), 0, 0)
		glass(node, roof, V(width, 0.19, 12.93), Vector3.zero, accent, 0.65)
		light(node, frame, V(width, 0.27, 0.22), V(0, 1.16, side * 12.22), accent)
		tube(node, "IrrigationMain", frame, V(-width / 2, 3.8, side * 9.3), V(width / 2, 3.8, side * 9.3), 0.48, trim)
	end
end

function Props.observation(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 31.2, 25.2)
	block(node, "ServiceCore", frame, V(16.8, 8.4, 14.4), V(0, 5.4, -4.8), steel)
	block(node, "ObservationDeck", frame, V(28.8, 2.4, 19.2), V(0, 10.8, -2.4), shell)
	local body = CFrame.new(0, 14.4, -2.4)
	block(node, "Cabin", frame * body, V(25.2, 4.8, 16.8), Vector3.zero, steel)
	windows(node, frame * body, 6, 4, 0, 8.51, window)
	block(node, "Canopy", frame, V(31.2, 2.4, 21.6), V(0, 18, -2.4), shell)
	for _, x in { -10.8, 10.8 } do
		block(node, "SupportShoe", frame, V(3.6, 1.2, 3.6), V(x, 1.8, 7.2), trim)
		bar(node, "TowerSupport", frame, V(x, 1.2, 7.2), V(x, 10.8, 2.4), 1.56, trim)
	end
	bar(node, "SignalMast", frame, V(0, 19.2, -4.8), V(0, 25.2, -4.8), 0.63, trim)
	light(node, frame, V(0.84, 0.7, 0.84), V(0, 25.55, -4.8), accent)
end

function Props.satellite(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 33.6, 20.4)
	for _, x in { -4.8, 4.8 } do
		block(node, "Cradle", frame, V(2.4, 4.8, 7.2), V(x, 3.6, 0), trim)
	end
	tube(node, "Orbiter", frame, V(-6, 7.2, 0), V(6, 7.2, 0), 7.2, shell)
	tube(node, "RadiationBand", frame, V(-1.2, 7.2, 0), V(1.2, 7.2, 0), 7.52, amber)
	for _, side in { -1, 1 } do
		bar(node, "Hinge", frame, V(side * 4.8, 7.2, 0), V(side * 15.6, 7.2, 0), 0.72, trim)
		local wing = frame * CFrame.new(side * 12, 7.2, 0) * CFrame.Angles(math.rad(22), 0, 0)
		plate(node, "ArrayFrame", wing, V(8.4, 6, 0.6), Vector3.zero, trim)
		for col = -1, 1 do
			plate(node, "ArrayCell", wing, V(2.48, 5.4, 0.18), V(col * 2.65, 0, 0.32), C(61, 110, 178))
		end
	end
	light(node, frame, V(2.4, 0.26, 0.22), V(0, 7.2, 3.78), accent)
end

function Props.dome(node: Instance, frame: CFrame, accent: Color3, radius: number)
	local width = radius * 2
	foot(node, frame, width + 4.8, width + 4.8)
	local domeY = radius + 2.4
	tube(node, "PressureBase", frame, V(0, 1.2, 0), V(0, domeY - 3.6, 0), width, steel)
	tube(node, "WindowBelt", frame, V(0, domeY - 3.6, 0), V(0, domeY, 0), width * 1.012, accent:Lerp(steel, 0.35))
	sphere(node, "PressureDome", frame, V(0, domeY, 0), width, shell)
	for i = 1, 12 do
		local rib = frame * CFrame.Angles(0, i * pi / 6, 0)
		bar(node, "Mullion", rib, V(0, domeY - 3.6, radius * 1.012), V(0, domeY - 0.35, radius * 1.012), 0.53, steel)
	end
	block(node, "Airlock", frame, V(4.8, 4.8, 3.6), V(0, 3.6, radius), trim)
	light(node, frame, V(3.6, 0.34, 0.24), V(0, 5.3, radius + 1.84), accent)
	tube(node, "ServiceCrown", frame, V(0, domeY + radius - 0.8, 0), V(0, domeY + radius + 1.2, 0), 3.6, steel)
end

function Props.radiator(node: Instance, frame: CFrame, accent: Color3, count: number)
	foot(node, frame, count * 6 + 2.4, 22.8)
	for slot = 1, count do
		local x = (slot - (count + 1) / 2) * 6
		local height = if slot % 2 == 0 then 20.4 else 16.8
		block(node, "Exchanger", frame, V(4.8, 3.6, 16.8), V(x, 3, 0), steel)
		bar(node, "FinBrace", frame, V(x, 3, -7.2), V(x, height - 3.6, -3.6), 1.2, trim)
		local fin = frame * CFrame.new(x, height / 2 + 3.6, 0) * CFrame.Angles(math.rad(-32), 0, 0)
		block(node, "ThermalFin", fin, V(4.8, height, 1.2), Vector3.zero, steel)
		for _, dx in { -1.7, 1.7 } do
			bar(node, "HeatPipe", fin, V(dx, -height / 2 + 1.2, 0.77), V(dx, height / 2 - 1.2, 0.77), 0.62, amber)
		end
		light(node, frame, V(3.6, 0.26, 0.23), V(x, 3.6, 8.5), accent)
	end
	tube(node, "CoolantManifold", frame, V(-count * 3, 2.4, 9.3), V(count * 3, 2.4, 9.3), 1.15, trim)
end

function Props.shield(node: Instance, frame: CFrame, accent: Color3)
	foot(node, frame, 34.8, 28.8)
	for _, x in { -13.2, 0, 13.2 } do
		block(node, "Buttress", frame, V(3.6, 16.8, 4.8), V(x, 9.6, -8.4), steel)
		bar(node, "DiagonalBrace", frame, V(x, 2.4, 8.4), V(x, 18, -8.4), 2.4, trim)
	end
	local face = frame * CFrame.new(0, 10.8, -1.2) * CFrame.Angles(math.rad(-48), 0, 0)
	for row = -2, 2 do
		block(node, "ArmourSlat", face, V(31.2, 4.8, 1.2), V(0, row * 4.8, 1.5), if row % 2 == 0 then steel else trim)
	end
	light(node, face, V(26.4, 0.34, 0.22), V(0, 10.8, 2.15), accent)
	steps(node, frame, 13.2, 13.2, 4)
end

return Props
