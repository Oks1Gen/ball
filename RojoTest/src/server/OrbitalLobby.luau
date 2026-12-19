--!strict
local Shared = game.ReplicatedStorage.Shared
local Course = require(Shared.OrbitalCourse)
local Refs = require(Shared.WorldRefs)
local TrainingGoal = require(Shared.TrainingGoal)
local HDStuds = require(script.Parent.HDStuds)
local LaneSigns = require(script.Parent.TrainingLaneSigns)
local Perimeter = require(script.Parent.OrbitalPerimeter)

local Lobby = {}
local C, V = Color3.fromRGB, Vector3.new
local hull = C(36, 45, 70)
local steel = C(75, 96, 130)
local shell = C(193, 214, 235)
local frost = C(228, 239, 251)
local cyan = C(104, 221, 255)
local violet = C(175, 141, 255)
local amber = C(255, 195, 86)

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

local function block(
	parent: Instance,
	name: string,
	frame: CFrame,
	size: Vector3,
	color: Color3,
	solid: boolean?,
	glow: boolean?
): Part
	local node = Instance.new("Part")
	node.Name, node.CFrame, node.Size, node.Color = name, frame, size, color
	node.Anchored, node.CanCollide, node.CanTouch, node.CanQuery = true, solid == true, false, solid == true
	node.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	node.CastShadow = solid == true
	if not glow then
		HDStuds.apply(node, 4.8)
	end
	node.Parent = parent
	return node
end

local function cloneAt(source: Instance, parent: Instance, offset: CFrame): Instance
	local copy = source:Clone()
	if copy:IsA("PVInstance") then
		copy:PivotTo(offset * copy:GetPivot())
	else
		for _, child in copy:GetChildren() do
			assert(child:IsA("PVInstance"), child:GetFullName())
			child:PivotTo(offset * child:GetPivot())
		end
	end
	copy.Parent = parent
	return copy
end

local function paint(root: Instance, palette: (BasePart) -> Color3)
	for _, item in root:GetDescendants() do
		if item:IsA("BasePart") and item.Transparency < 1 then
			item.Color = palette(item)
		end
	end
end

local function enamel(item: BasePart): Color3
	if item.Material == Enum.Material.Neon then
		return cyan
	end
	if item.Color.G < 0.42 then
		return hull
	end
	return if item.Color.G < 0.66 then steel else shell
end

local function plateText(plate: BasePart, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.CanvasSize = "Sign", Enum.NormalId.Back, Vector2.new(640, 90)
	gui.LightInfluence, gui.MaxDistance = 0, 180
	gui.Parent = plate
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextColor3, label.TextScaled = Enum.Font.GothamBlack, frost, true
	label.Text, label.Parent = text, gui
end

local function styleLaunch(launch: Instance, seam: CFrame)
	paint(launch, function(item)
		if item.Name == "CheckerTile" then
			return if item.Color.G > 0.65 then C(139, 103, 221) else C(102, 74, 175)
		end
		return if item.Name == "KickZoneFloor" then C(78, 53, 141) else violet
	end)
	for _, side in { -1, 1 } do
		block(
			launch,
			"EdgeLight",
			seam * CFrame.new(0, 0.08, 3.6 + side * 3.3),
			V(67.2, 0.13, 0.2),
			violet,
			false,
			true
		)
	end
end

local function styleEggs(shop: Instance)
	paint(shop:FindFirstChild("EggStand") :: Instance, enamel)
	local tones = {
		Egg_Common = { body = C(79, 136, 208), accent = cyan },
		Egg_Uncommon = { body = C(165, 219, 234), accent = C(100, 242, 219) },
		Egg_Rare = { body = C(164, 87, 67), accent = amber },
		Egg_Rainbow = { body = C(45, 37, 91), accent = violet },
		VolcanicEgg = { body = C(254, 211, 136), accent = C(255, 163, 95) },
	}
	for _, stand in shop:GetChildren() do
		local tone = tones[stand.Name]
		if not tone then
			continue
		end
		paint(stand, function(item)
			if item.Name == "EggRing" or item.Material == Enum.Material.Neon then
				return tone.accent
			end
			if item.Parent == stand then
				return enamel(item)
			end
			if item:IsA("PartOperation") then
				item.UsePartColor = true
			end
			return tone.body:Lerp(frost, math.clamp((item.Color.R + item.Color.G + item.Color.B) / 5, 0, 0.55))
		end)
		local base = stand:FindFirstChild("EggPedestal") or stand:FindFirstChild("Pedestal")
		if base and base:IsA("BasePart") then
			local pad = base.CFrame * CFrame.new(0, base.Size.Y / 2 + 0.14, 0)
			for index = 0, 7 do
				local ring = pad * CFrame.Angles(0, index * math.pi / 4, 0)
				block(
					stand,
					"DockingLight",
					ring * CFrame.new(0, 0, 3.35),
					V(1.8, 0.18, 0.22),
					tone.accent,
					false,
					true
				)
			end
		end
	end
end

local function stylePortal(portal: Instance)
	portal:SetAttribute("PortalDestination", nil)
	portal:SetAttribute("Purpose", "Return portal from Orbital Station")
	local zone = portal:FindFirstChild("TravelZone")
	if zone then
		zone:Destroy()
	end
	paint(portal, function(item)
		return if item.Name == "Veil" or item.Material == Enum.Material.Neon then violet else enamel(item)
	end)
	local lintel = portal:FindFirstChild("Lintel") :: BasePart
	local platform = portal:FindFirstChild("Platform") :: BasePart
	local oldSign = lintel:FindFirstChildWhichIsA("SurfaceGui")
	if oldSign then
		oldSign:Destroy()
	end
	local face = platform.CFrame
	local plaque = block(
		portal,
		"AirlockSign",
		lintel.CFrame * CFrame.new(0, 0, -1.84) * CFrame.Angles(0, math.pi, 0),
		V(12, 1.8, 0.22),
		hull
	)
	plateText(plaque, "WORLD TRAVEL")
	for _, side in { -1, 1 } do
		local base = block(portal, "AirlockFoot", face * CFrame.new(side * 7.2, 1.18, 0), V(2.4, 1.2, 4.8), hull, true)
		block(portal, "AirlockUpright", base.CFrame * CFrame.new(0, 5.4, 0), V(2.4, 9.6, 3.6), steel, true)
		block(portal, "AirlockLight", base.CFrame * CFrame.new(0, 5.7, -1.85), V(0.35, 7.2, 0.16), cyan, false, true)
	end
end

local function buildLanes(world: Instance, source: Instance, offset: CFrame)
	local lanes = folder(folder(world, "TrainingArea"), "Lanes")
	for _, original in (Refs.training(source) :: Instance):GetChildren() do
		if not original:IsA("Model") then
			continue
		end
		local target = TrainingGoal.net(original)
		local strip = original:FindFirstChild("TrainingStrip") :: BasePart?
		local start = original:FindFirstChild("StartingPad")
		if not (target and strip and start) then
			continue
		end
		local lane = model(lanes, original.Name)
		local surface = cloneAt(strip, lane, offset) :: BasePart
		cloneAt(start, lane, offset)
		local field = folder(lane, "ImportedField")
		local goal = cloneAt(target, field, offset) :: BasePart
		local palette = Course.Zones[tonumber(original.Name:match("^TrainingLane(%d+)$")) or 1]
		local tint = palette.accent
		surface.Transparency, surface.Color = 0, palette.pitch:Lerp(hull, 0.15)
		HDStuds.apply(surface, 4.8)
		local plane = CFrame.new(surface.Position + V(0, surface.Size.Y / 2, 0))
		block(lane, "Base", plane * CFrame.new(0, -0.64, 0), V(surface.Size.X + 2.4, 1.2, 9.6), hull, true)
		for _, edge in { -1, 1 } do
			block(
				lane,
				"LaneLight",
				plane * CFrame.new(0, 0.09, edge * 4.2),
				V(surface.Size.X, 0.18, 0.2),
				tint,
				false,
				true
			)
		end
		for x = -surface.Size.X / 2 + 1.2, surface.Size.X / 2 - 0.6, 4.8 do
			block(lane, "DistanceMark", plane * CFrame.new(x, 0.025, 0), V(0.16, 0.045, 6), frost).MaterialVariant = ""
		end
		local frame = goal.CFrame
		local halfWidth, halfHeight = goal.Size.X / 2, goal.Size.Y / 2
		for _, side in { -1, 1 } do
			block(
				lane,
				"GoalPost",
				frame * CFrame.new(side * (halfWidth + 0.21), 0, 0),
				V(0.42, goal.Size.Y + 0.42, 0.62),
				shell
			)
		end
		block(
			lane,
			"Crossbar",
			frame * CFrame.new(0, halfHeight + 0.21, 0),
			V(goal.Size.X + 0.84, 0.42, 0.62),
			tint,
			false,
			true
		)
		for x = -math.floor(halfWidth / 0.6), math.floor(halfWidth / 0.6) do
			block(lane, "NetCord", frame * CFrame.new(x * 0.6, 0, 0), V(0.046, goal.Size.Y, 0.046), frost).MaterialVariant =
				""
		end
		for y = -math.floor(halfHeight / 0.55), math.floor(halfHeight / 0.55) do
			block(lane, "NetCord", frame * CFrame.new(0, y * 0.55, 0.04), V(goal.Size.X, 0.046, 0.046), frost).MaterialVariant =
				""
		end
	end
	LaneSigns.apply(world)
end

local function fieldSeam(source: Instance): CFrame
	local firstField = Refs.field(source, 1) :: BasePart
	return firstField.CFrame * CFrame.new(0, 0, firstField.Size.Z / 2)
end

function Lobby.refreshPerimeter(lobby: Instance, source: Instance, seam: CFrame)
	Perimeter.apply(lobby, assert(source:FindFirstChild("Lobby")), seam, fieldSeam(source))
end

function Lobby.build(world: Instance, source: Instance, seam: CFrame)
	local authored = source:FindFirstChild("Lobby") :: Instance
	local offset = seam * fieldSeam(source):Inverse()
	local lobby = folder(world, "Lobby")
	for _, name in { "Geometry", "Paths", "Spawns", "KickZone", "BallShop", "EggShop", "Leaderboards", "PetWorkshop" } do
		cloneAt(authored:FindFirstChild(name) :: Instance, lobby, offset)
	end
	for _, spawn in (lobby:FindFirstChild("Spawns") :: Instance):GetChildren() do
		if spawn:IsA("SpawnLocation") then
			spawn.Enabled = false
		end
	end
	local geometry = lobby:FindFirstChild("Geometry") :: Instance
	paint(geometry, function(item)
		if item.Name == "LawnCell" then
			return if item.Color.G > 0.77 then shell else C(168, 193, 224)
		end
		return steel
	end)
	local checker = geometry:FindFirstChild("Lawn") :: Instance
	checker.Name = "DeckChecker"
	paint(lobby:FindFirstChild("Paths") :: Instance, function(item)
		if item.Name == "Ink" then
			return cyan
		end
		if item.Name == "PathCurb" then
			return hull
		end
		return if item.Color.G > 0.66 then C(116, 144, 182) else C(98, 124, 164)
	end)
	styleLaunch(lobby:FindFirstChild("KickZone") :: Instance, seam)
	styleEggs(lobby:FindFirstChild("EggShop") :: Instance)
	local balls = lobby:FindFirstChild("BallShop") :: Instance
	paint(balls:FindFirstChild("Structure") :: Instance, enamel)
	for _, display in (balls:FindFirstChild("Displays") :: Instance):GetChildren() do
		for _, name in { "DisplayTop", "Pedestal" } do
			local item = display:FindFirstChild(name) :: BasePart?
			if item then
				item.Color = if name == "DisplayTop" then frost else steel
			end
		end
	end
	local environment = folder(lobby, "Environment")
	Lobby.refreshPerimeter(lobby, source, seam)
	local decor = folder(environment, "ClubDecor")
	local club = authored:FindFirstChild("ClubDecor", true) :: Instance
	local oceanPortal = Refs.portal(Refs.world(2))
	for _, name in { "WorldPortal", "FreeChest", "PremiumEggStand" } do
		local original = club:FindFirstChild(name) :: Instance
		local copyOffset = offset
		if name == "WorldPortal" and oceanPortal and oceanPortal:GetAttribute("PortalDestination") == 3 then
			copyOffset = offset * (original :: Model):GetPivot() * oceanPortal:GetPivot():Inverse()
			original = oceanPortal
		end
		local copy = cloneAt(original, decor, copyOffset)
		if name == "WorldPortal" then
			stylePortal(copy)
		elseif name == "PremiumEggStand" then
			paint(copy:FindFirstChild("SeatPad") :: Instance, enamel)
		end
	end
	buildLanes(world, source, offset)
	lobby:SetAttribute("OrbitalLobby", true)
end

return Lobby
