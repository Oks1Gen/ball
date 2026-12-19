--!strict
local Shared = game.ReplicatedStorage.Shared
local Course = require(Shared.OrbitalCourse)
local Refs = require(Shared.WorldRefs)
local PortalVisual = require(Shared.GoalPortalVisual)
local HDStuds = require(script.Parent.HDStuds)
local OrbitalLobby = require(script.Parent.OrbitalLobby)
local OrbitalInstallations = require(script.Parent.OrbitalInstallations)

local Station = {}
local C, V = Color3.fromRGB, Vector3.new
local shell, steel = C(213, 224, 238), C(42, 53, 78)
local white, orange = C(244, 247, 239), C(225, 108, 42)

local function folder(parent: Instance, name: string): Folder
	local node = Instance.new("Folder")
	node.Name, node.Parent = name, parent
	return node
end

local function model(parent: Instance, name: string): Model
	local node = Instance.new("Model")
	node.Name, node.Parent = name, parent
	node.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return node
end

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	pose: CFrame,
	color: Color3,
	style: string?,
	solid: boolean?
): Part
	local node = Instance.new("Part")
	node.Name, node.Size, node.CFrame, node.Color = name, size, pose, color
	node.Anchored, node.CanCollide, node.CanTouch = true, solid == true, false
	node.CanQuery = solid == true
	node.CastShadow = style ~= "line" and style ~= "light"
	node.Material = if style == "light" then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if style == "studs" then
		HDStuds.apply(node, 4.8)
	end
	node.Parent = parent
	return node
end

local function block(parent: Instance, name: string, frame: CFrame, size: Vector3, offset: Vector3, color: Color3): Part
	return part(parent, name, size, frame * CFrame.new(offset), color, "studs")
end

local function light(parent: Instance, frame: CFrame, size: Vector3, offset: Vector3, color: Color3)
	part(parent, "SignalStrip", size, frame * CFrame.new(offset), color, "light")
end

local function sign(parent: Instance, panel: BasePart, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.CanvasSize = "Sign", Enum.NormalId.Back, Vector2.new(480, 80)
	gui.LightInfluence, gui.MaxDistance, gui.Adornee = 0, 425, panel
	gui.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextColor3, label.TextScaled = Enum.Font.GothamBold, white, true
	label.Text = string.upper(text)
	label.Parent = gui
end

local function markings(root: Instance, frame: CFrame, width: number, length: number)
	local node = folder(root, "PitchMarkings")
	local function stripe(size: Vector3, cf: CFrame)
		part(node, "Paint", size, frame * cf, white, "line")
	end
	for _, side in { -1, 1 } do
		stripe(V(0.32, 0.025, length - 0.54), CFrame.new(side * (width / 2 - 1.05), 0.064, 0))
		stripe(V(width - 2.1, 0.025, 0.34), CFrame.new(0, 0.064, side * (length / 2 - 1.1)))
		local edge = side * (length / 2 - 18)
		stripe(V(27.6, 0.025, 0.34), CFrame.new(0, 0.064, edge))
		for _, x in { -13.8, 13.8 } do
			stripe(V(0.34, 0.025, 16.9), CFrame.new(x, 0.064, edge + side * 8.45))
		end
	end
	stripe(V(width - 2.1, 0.025, 0.32), CFrame.new(0, 0.064, 0))
	for segment = 0, 27 do
		local a = segment * math.pi * 2 / 28
		stripe(V(0.32, 0.025, 1.55), CFrame.new(6.6 * math.cos(a), 0.071, 6.6 * math.sin(a)) * CFrame.Angles(0, -a, 0))
	end
end

local function deck(root: Instance, frame: CFrame, length: number, accent: Color3)
	for _, side in { -1, 1 } do
		local node = model(root, if side < 0 then "WestPromenade" else "EastPromenade")
		part(node, "Deck", V(28.8, 3.6, length), frame * CFrame.new(46.8 * side, -1.8, 0), shell, "studs", true)
		part(node, "OuterRail", V(1.2, 2.4, length), frame * CFrame.new(60.6 * side, 1.2, 0), steel, "studs", true)
		light(node, frame, V(0.35, 0.23, length), V(60.6 * side, 2.43, 0), accent)
		for z = -length / 2 + 13.2, length / 2 - 2, 21.6 do
			block(node, "SupportPylon", frame, V(13.2, 9.6, 3.6), V(46.8 * side, -8.4, z), steel)
			block(node, "GuardPost", frame, V(1.2, 3.6, 1.2), V(59.4 * side, 1.8, z), steel)
		end
	end
end

function Station.apply(map: Instance, source: Instance): Instance
	local origin = CFrame.new(Course.Origin)
	local existing = map:FindFirstChild("World3")
	if existing then
		local lobby = existing:FindFirstChild("Lobby")
		if existing:GetAttribute("OrbitalStation") ~= true then
			return existing
		end
		if lobby and lobby:GetAttribute("OrbitalLobby") then
			OrbitalLobby.refreshPerimeter(lobby, source, origin)
		else
			local replacement = Instance.new("Folder")
			replacement:SetAttribute("WorldScale", existing:GetAttribute("WorldScale"))
			OrbitalLobby.build(replacement, source, origin)
			for _, region in replacement:GetChildren() do
				local previous = existing:FindFirstChild(region.Name)
				if previous then
					previous:Destroy()
				end
				region.Parent = existing
			end
			replacement:Destroy()
		end
		OrbitalInstallations.apply(existing)
		return existing
	end
	local world = Instance.new("Folder")
	world.Name = "World3"
	world:SetAttribute("OrbitalStation", true)
	world:SetAttribute("WorldScale", 0.6)
	OrbitalLobby.build(world, source, origin)
	local course = folder(world, "FootballCourse")
	local zones = folder(course, "Zones")
	local length, width, tile = Course.ZoneLength, Course.PitchWidth, Course.Tile
	for index, palette in Course.Zones do
		local root = folder(zones, string.format("Zone%02d", index))
		root:SetAttribute("ZoneIndex", index)
		root:SetAttribute("BiomeName", palette.name)
		local frame = origin * CFrame.new(0, 0, -(index - 0.5) * length)
		part(root, "Field", V(width, 3.6, length), frame * CFrame.new(0, -1.8, 0), palette.pitch, "studs", true)
		local geometry = folder(root, "Geometry")
		local finish = folder(root, "Boundaries")
		local checker = folder(geometry, "PitchChecker")
		for row = 0, math.round(length / tile) - 1 do
			for column = 0, math.round(width / tile) - 1 do
				if (row + column) % 2 == 1 then
					local pos = V((column + 0.5) * tile - width / 2, 0.012, length / 2 - (row + 0.5) * tile)
					block(checker, "CheckerTile", frame, V(tile, 0.048, tile), pos, palette.pitch:Lerp(steel, 0.24))
				end
			end
		end
		markings(geometry, frame, width, length)
		deck(geometry, frame, length, palette.accent)
		local environment = folder(root, "Environment")
		local marker = model(environment, "SectorMarker")
		local mastFrame = frame * CFrame.new(-36, 0, 140)
		block(marker, "Anchor", mastFrame, V(3.6, 1.2, 3.6), V(0, 0.6, 0), steel)
		block(marker, "Mast", mastFrame, V(1.2, 7.2, 1.2), V(0, 4.8, 0), shell)
		local plaque = block(marker, "Nameplate", mastFrame, V(7.2, 2.4, 0.6), V(0, 8.4, 0), steel)
		sign(marker, plaque, palette.name)
		if index == #Course.Zones then
			local endFrame = frame * CFrame.new(0, 0, -length / 2 + 8.4)
			local flag = part(finish, "ShotFinish", V(width, 2.4, 0.15), endFrame * CFrame.new(0, 1.2, 0), white)
			flag.Transparency = 1
			flag:SetAttribute("PartRole", "QueryVolume")
			flag:SetAttribute("Purpose", "Endpoint for orbital shot distance")
			local goal = model(environment, "SolarGoal")
			for _, side in { -1, 1 } do
				block(goal, "Column", endFrame, V(2.4, 13.2, 3.6), V(25.2 * side, 6.6, 0), shell)
				light(goal, endFrame, V(0.32, 11.8, 0.24), V(23.75 * side, 6.5, 1.85), orange)
			end
			block(goal, "Crossbar", endFrame, V(52.8, 2.4, 3.6), V(0, 13.2, 0), steel)
			light(goal, endFrame, V(48, 0.28, 0.24), V(0, 12.35, 1.86), orange)
			for x = -22.8, 22.8, 2.4 do
				part(goal, "NetCord", V(0.056, 12, 0.056), endFrame * CFrame.new(x, 6, -1.1), shell)
			end
			for y = 1.2, 12, 1.2 do
				part(goal, "NetCord", V(48, 0.056, 0.056), endFrame * CFrame.new(0, y, -1.16), shell)
			end
			part(
				geometry,
				"EndRail",
				V(122.4, 2.4, 1.2),
				frame * CFrame.new(0, 1.2, -length / 2 + 0.6),
				steel,
				"studs",
				true
			)
		end
		task.wait()
	end
	OrbitalInstallations.apply(world)
	world:SetAttribute("WorldLayoutReady", true)
	world.Parent = map
	return world
end

function Station.installGate(ocean: Instance): Model?
	local zone = Refs.zone(ocean, 8)
	local environment = zone and zone:FindFirstChild("Environment")
	local field = Refs.field(ocean, 8)
	if not environment or not field or not field:IsA("BasePart") then
		return nil
	end
	local existing = environment:FindFirstChild("OrbitalGate")
	if existing and existing:IsA("Model") then
		local opening = existing:FindFirstChild("PortalSurface")
		if opening and opening:IsA("BasePart") then
			opening:RemoveTag("OrbitalGateSurface")
			PortalVisual.install(opening, true)
		end
		return existing
	end
	local gate = model(environment, "OrbitalGate")
	local ground = field.CFrame * CFrame.new(0, field.Size.Y / 2, -field.Size.Z / 2 + 20.4)
	local violet = C(187, 140, 255)
	for _, side in { -1, 1 } do
		local x = side * 26.4
		block(gate, "Foot", ground, V(5.4, 2.4, 8.4), V(x, 1.2, 0), steel)
		block(gate, "Armour", ground, V(3.6, 14.4, 3.6), V(x, 9.6, 0), shell)
		block(gate, "Shoulder", ground, V(6, 3.6, 4.8), V(x, 16.2, 0), steel)
		block(gate, "BraceFoot", ground, V(3.6, 1.2, 3.6), V(x, 0.6, -6), steel)
		local brace = ground * CFrame.new(x, 4.8, -4.2) * CFrame.Angles(math.rad(28), 0, 0)
		block(gate, "PressureBrace", brace, V(2.4, 9.6, 2.4), V(0, 0, 0), steel)
		light(gate, ground, V(0.3, 15.6, 0.22), V(side * 24.39, 7.8, 1.97), violet)
		for y = 5, 8, 3 do
			block(gate, "SafetyMark", ground, V(2.4, 1.2, 0.31), V(x, y, 1.93), orange)
		end
	end
	block(gate, "Lintel", ground, V(52.8, 3.6, 3.6), V(0, 17.4, 0), shell)
	local nameplate = block(gate, "Nameplate", ground, V(27.6, 2.4, 0.36), V(0, 17.4, 2), steel)
	sign(gate, nameplate, "ORBITAL STATION")
	light(gate, ground, V(48.8, 0.27, 0.23), V(0, 15.55, 1.95), violet)
	local opening = part(gate, "PortalSurface", V(48.6, 15.6, 0.14), ground * CFrame.new(0, 7.8, 1.94), C(12, 14, 34))
	opening.Transparency = 1
	opening:SetAttribute("PartRole", "EffectAnchor")
	opening:SetAttribute("Purpose", "Orbital gate field and valid goal plane")
	PortalVisual.install(opening, true)
	return gate
end

return Station
