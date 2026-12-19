--!strict
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Refs = require(game.ReplicatedStorage.Shared.WorldRefs)
local Scale = require(game.ReplicatedStorage.Shared.WorldScale)
local Dividers = {}
-- Authored studs; every divider size below is multiplied by the world scale.
local HEIGHT = 50
local CANVAS = Vector2.new(2048, 144)

local function part(parent: Instance, name: string, size: Vector3, frame: CFrame, color: Color3, transparency: number)
	local node = Instance.new("Part")
	node.Name = name
	node.Size, node.CFrame = size, frame
	node.Color, node.Transparency = color, transparency
	node.Material = Enum.Material.SmoothPlastic
	node.Anchored = true
	node.CanCollide, node.CanTouch, node.CanQuery = false, false, false
	node.CastShadow = false
	node.Parent = parent
	return node
end

local function title(anchor: BasePart, face: Enum.NormalId, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name = face.Name .. "Title"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = CANVAS
	gui.LightInfluence = 0
	gui.MaxDistance = 360
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Name = "ZoneName"
	label.Size = UDim2.fromOffset(CANVAS.X, CANVAS.Y)
	label.BackgroundTransparency = 1
	label.Text = string.upper(text)
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 96
	label.TextScaled = false
	label.TextWrapped = false
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(25, 30, 42)
	stroke.Thickness = 3
	stroke.Parent = label
end

function Dividers.applyOcean(world: Instance, referenceWorld: Instance)
	local course = Refs.course(world)
	local root = Refs.boundaries(world)
	if not root then
		root = Instance.new("Folder")
		root.Name = "Boundaries"
		root.Parent = course
	end
	local reference = Refs.boundaries(referenceWorld)
	local k = Scale.factor(world)
	-- Span both banks like Football City, with the entire collider on the course side.
	local template = reference and reference:FindFirstChild("EntranceBarrier")
	if template and template:IsA("BasePart") and not root:FindFirstChild("EntranceBarrier") then
		local floor = Refs.kickZoneFloor(world)
		local referenceFloor = Refs.kickZoneFloor(referenceWorld)
		local ratio = k / Scale.factor(referenceWorld)
		local size = template.Size * ratio
		local centerY = referenceFloor.CFrame:PointToObjectSpace(template.Position).Y * ratio
		local barrier = Instance.new("Part")
		barrier.Name = "EntranceBarrier"
		barrier.Size = size
		barrier.CFrame = floor.CFrame * CFrame.new(0, centerY, -(floor.Size.Z + size.Z) / 2)
		barrier.Anchored, barrier.CanCollide = true, true
		barrier.CanTouch, barrier.CastShadow = false, false
		barrier.Transparency = 1
		barrier:SetAttribute("PartRole", "Collision")
		barrier:SetAttribute("Purpose", "Keep players on the lobby side of the Ocean Depths kick line")
		barrier.Parent = root
	end
	local height = HEIGHT * k
	for index = 1, #Config.Biomes - 1 do
		local name = "Boundary" .. index
		if root:FindFirstChild(name) then
			continue
		end
		local current, following = Refs.field(world, index), Refs.field(world, index + 1)
		local fromZone = Refs.zone(world, index):GetAttribute("BiomeName")
		local toZone = Refs.zone(world, index + 1):GetAttribute("BiomeName")
		local back = current.CFrame * CFrame.new(0, current.Size.Y / 2, -current.Size.Z / 2)
		local front = following.CFrame * CFrame.new(0, following.Size.Y / 2, following.Size.Z / 2)
		local seam = back:Lerp(front, 0.5) * CFrame.new(0, 0.06 * k, 0)
		local original = reference and reference:FindFirstChild(name)
		local originalWall = original and original:FindFirstChild("Wall")
		-- The Ocean seabed extends into the scenery. Match the span of the playable corridor.
		local width = if originalWall and originalWall:IsA("BasePart")
			then originalWall.Size.X * k / Scale.factor(referenceWorld)
			else current.Size.X
		local color = following.Color
		local group = Instance.new("Model")
		group.Name = name
		group:SetAttribute("FromZone", fromZone)
		group:SetAttribute("ToZone", toZone)
		local center = seam * CFrame.new(0, height / 2, 0)
		part(group, "Wall", Vector3.new(width, height, 0.1 * k), center, color, 0.5)
		part(group, "TopEdge", Vector3.new(width, 0.22 * k, 0.3 * k), seam * CFrame.new(0, height, 0), color, 0.2)
		local anchor = part(group, "TitleAnchor", Vector3.new(width, 11 * k, 0.29 * k), center, color, 1)
		anchor:SetAttribute("PartRole", "LabelAnchor")
		title(anchor, Enum.NormalId.Front, fromZone)
		title(anchor, Enum.NormalId.Back, toZone)
		group.Parent = root
	end
end

function Dividers.align(map: any)
	local course = Refs.course(map)
	local root = map:FindFirstChild("ZoneDividers") or course:FindFirstChild("Boundaries")
	if not root then
		return
	end
	local k = Scale.factor(map)
	local height = HEIGHT * k
	for index = 1, #Config.Biomes - 1 do
		local current, following = Refs.field(map, index), Refs.field(map, index + 1)
		local group = assert(root:FindFirstChild("Boundary" .. index), "Missing course divider")
		local back = current.CFrame * CFrame.new(0, current.Size.Y / 2, -current.Size.Z / 2)
		local front = following.CFrame * CFrame.new(0, following.Size.Y / 2, following.Size.Z / 2)
		local boundary = back:Lerp(front, 0.5)
		local left, right = -current.Size.X / 2, current.Size.X / 2
		local zone = course:FindFirstChild("Zones")
		local geometry = if zone then zone[string.format("Zone%02d", index)].Geometry else course
		for _, bank in geometry:GetChildren() do
			if bank:IsA("BasePart") and bank.Name:match("^BiomeBank" .. index .. "_") then
				for _, x in { -1, 1 } do
					local offset = boundary:PointToObjectSpace(
						bank.CFrame:PointToWorldSpace(Vector3.new(x * bank.Size.X / 2, 0, 0))
					)
					left, right = math.min(left, offset.X), math.max(right, offset.X)
				end
			end
		end
		boundary *= CFrame.new((left + right) / 2, 0.06 * k, 0)
		local width = right - left
		local wall = group.Wall
		wall.Size, wall.CFrame = Vector3.new(width, height, 0.1 * k), boundary * CFrame.new(0, height / 2, 0)
		wall.Color, wall.Transparency = following.Color, 0.5
		group.TopEdge.Size = Vector3.new(width, 0.22 * k, 0.3 * k)
		group.TopEdge.CFrame = boundary * CFrame.new(0, height, 0)
		group.TopEdge.Color = following.Color
		local anchor = group.TitleAnchor
		anchor.Size, anchor.CFrame, anchor.Color = Vector3.new(width, 11 * k, 0.29 * k), wall.CFrame, following.Color
		group:SetAttribute("FromZone", Config.Biomes[index].name)
		group:SetAttribute("ToZone", Config.Biomes[index + 1].name)
		for _, gui in anchor:GetChildren() do
			if gui:IsA("SurfaceGui") and gui:FindFirstChild("ZoneName") then
				gui.ZoneName.Text =
					string.upper(Config.Biomes[if gui.Face == Enum.NormalId.Back then index + 1 else index].name)
			end
		end
	end
end

function Dividers.apply(map: any)
	for _, anchor in map.SkippingWorld:GetChildren() do
		if anchor.Name == "LabelAnchor" then
			for _, gui in anchor:GetChildren() do
				if gui:IsA("BillboardGui") then
					local label = gui:FindFirstChildWhichIsA("TextLabel")
					if label then
						local firstLine = label.Text:match("^[^\n]+")
						for _, biome in Config.Biomes do
							if firstLine == biome.name then
								gui:Destroy()
								break
							end
						end
					end
				end
			end
			if #anchor:GetChildren() == 0 then
				anchor:Destroy()
			end
		end
	end
	local k = Scale.factor(map)
	local height = HEIGHT * k
	local root = map:FindFirstChild("ZoneDividers")
	if root then
		local updateTint = root:GetAttribute("FieldTintVersion") ~= 2
		local centerTitles = root:GetAttribute("CenteredTitlesVersion") ~= 1
		for _, group in root:GetChildren() do
			local index = tonumber(group.Name:match("^Boundary(%d+)$"))
			local following = if index then map.SkippingWorld:FindFirstChild("Field_" .. (index + 1)) else nil
			if updateTint and following and following:IsA("BasePart") then
				for _, name in { "Wall", "TopEdge", "TitleAnchor" } do
					local node = group:FindFirstChild(name)
					if node and node:IsA("BasePart") then
						node.Color = following.Color
					end
				end
			end
			local wall = group:FindFirstChild("Wall")
			if wall and wall:IsA("BasePart") then
				if updateTint then
					wall.Transparency = 0.5
				end
				local delta = height - wall.Size.Y
				if math.abs(delta) > 0.001 then
					local shift = wall.CFrame.UpVector * delta
					wall.Size = Vector3.new(wall.Size.X, height, wall.Size.Z)
					wall.CFrame += shift / 2
					for _, name in { "TopEdge", "TitleAnchor" } do
						local node = group:FindFirstChild(name)
						if node and node:IsA("BasePart") then
							node.CFrame += shift
						end
					end
				end
				if centerTitles then
					local anchor = group:FindFirstChild("TitleAnchor")
					if anchor and anchor:IsA("BasePart") then
						anchor.CFrame = wall.CFrame
						-- Keep both text faces just outside the translucent wall.
						anchor.Size = Vector3.new(anchor.Size.X, anchor.Size.Y, wall.Size.Z + 0.04 * k)
					end
				end
			end
		end
		root:SetAttribute("FieldTintVersion", 2)
		root:SetAttribute("CenteredTitlesVersion", 1)
		Dividers.align(map)
		return root
	end
	root = Instance.new("Folder")
	root.Name = "ZoneDividers"
	local world = map.SkippingWorld
	for index = 1, #Config.Biomes - 1 do
		local current = world["Field_" .. index]
		local following = world["Field_" .. (index + 1)]
		local back = current.CFrame * CFrame.new(0, current.Size.Y / 2, -current.Size.Z / 2)
		local front = following.CFrame * CFrame.new(0, following.Size.Y / 2, following.Size.Z / 2)
		local boundary = back:Lerp(front, 0.5)
		local left, right = -current.Size.X / 2, current.Size.X / 2
		for _, bank in world:GetChildren() do
			if bank:IsA("BasePart") and bank.Name:match("^BiomeBank" .. index .. "_") then
				for _, x in { -1, 1 } do
					for _, z in { -1, 1 } do
						local point =
							bank.CFrame:PointToWorldSpace(Vector3.new(x * bank.Size.X / 2, 0, z * bank.Size.Z / 2))
						local offset = boundary:PointToObjectSpace(point)
						left, right = math.min(left, offset.X), math.max(right, offset.X)
					end
				end
			end
		end
		boundary *= CFrame.new((left + right) / 2, 0, 0)
		local width = right - left
		local group = Instance.new("Folder")
		group.Name = "Boundary" .. index
		group:SetAttribute("FromZone", Config.Biomes[index].name)
		group:SetAttribute("ToZone", Config.Biomes[index + 1].name)
		group.Parent = root
		local color = following.Color
		part(group, "Wall", Vector3.new(width, height, 0.25 * k), boundary * CFrame.new(0, height / 2, 0), color, 0.5)
		part(group, "TopEdge", Vector3.new(width, 0.22 * k, 0.3 * k), boundary * CFrame.new(0, height, 0), color, 0.2)
		local anchor = part(
			group,
			"TitleAnchor",
			Vector3.new(width, 11 * k, 0.29 * k),
			boundary * CFrame.new(0, height / 2, 0),
			color,
			1
		)
		title(anchor, Enum.NormalId.Back, Config.Biomes[index + 1].name)
		title(anchor, Enum.NormalId.Front, Config.Biomes[index].name)
	end
	root:SetAttribute("FieldTintVersion", 2)
	root:SetAttribute("CenteredTitlesVersion", 1)
	root.Parent = map
	Dividers.align(map)
	return root
end

return Dividers
