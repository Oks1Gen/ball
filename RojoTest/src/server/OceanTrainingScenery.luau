--!strict
-- Each goal's scenery is built relative to the existing net and the playable floor.
local Scenery = {}
local V, C = Vector3.new, Color3.fromRGB
local BUBBLE = "rbxassetid://1084955488"
local GLINT = "rbxassetid://4963436775"
local GOLD = C(218, 153, 66)
local IVORY = C(239, 218, 176)

local function particles(
	part: BasePart,
	name: string,
	texture: string,
	color: Color3,
	size: number,
	rate: number,
	speed: number
)
	local source = Instance.new("Attachment")
	source.Name = name .. "Source"
	source.CFrame = part.CFrame:ToObjectSpace(
		CFrame.new(part.Position + Vector3.yAxis * math.min(part.Size.X, part.Size.Y, part.Size.Z) * 0.48)
	)
	source.Parent = part
	local effect = Instance.new("ParticleEmitter")
	effect.Name, effect.Texture = name, texture
	effect.Color = ColorSequence.new(color, color:Lerp(Color3.new(1, 1, 1), 0.45))
	effect.Enabled, effect.Rate = false, rate
	effect.Speed = NumberRange.new(speed * 0.65, speed)
	effect.Lifetime = NumberRange.new(0.9, 1.8)
	effect.SpreadAngle = Vector2.new(19, 19)
	effect.LightEmission = if texture == BUBBLE then 1 else 0.55
	effect.LightInfluence = 0
	effect.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size * 0.45),
		NumberSequenceKeypoint.new(0.3, size),
		NumberSequenceKeypoint.new(1, size * 0.64),
	})
	effect.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.92),
		NumberSequenceKeypoint.new(0.23, 0.13),
		NumberSequenceKeypoint.new(0.60, 0.29),
		NumberSequenceKeypoint.new(1, 1),
	})
	effect.Parent = source
end

local function waterHalo(pearl: Part)
	local tail = Instance.new("Attachment")
	tail.Name, tail.Parent = "WaterTail", pearl
	local head = Instance.new("Attachment")
	head.Name, head.Parent = "WaterHead", pearl
	local ribbon = Instance.new("Beam")
	ribbon.Name = "WaterRibbon"
	ribbon.Attachment0, ribbon.Attachment1 = tail, head
	ribbon.Width0, ribbon.Width1 = 0.055, 0.19
	ribbon.Color = ColorSequence.new(C(50, 210, 242), C(211, 251, 255))
	ribbon.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.57, 0.18),
		NumberSequenceKeypoint.new(1, 1),
	})
	ribbon.LightEmission, ribbon.LightInfluence = 0.42, 0
	ribbon.FaceCamera, ribbon.Segments = true, 18
	ribbon.Enabled, ribbon.Parent = false, pearl
end

function Scenery.build(laneVisual: Model, origin: CFrame, tier: number, stone: Color3, trim: Color3, accent: Color3)
	local scene = Instance.new("Model")
	scene.Name = "GoalScenery"
	scene.WorldPivot = origin
	scene.Parent = laneVisual
	local function part(name: string, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?): Part
		local item = Instance.new("Part")
		item.Name, item.Size, item.CFrame = name, size, origin * cf
		item.Color, item.Material = color, material or Enum.Material.SmoothPlastic
		item.Anchored, item.CastShadow = true, false
		item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
		item.TopSurface, item.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		item.Parent = scene
		return item
	end
	local function block(name: string, at: Vector3, size: Vector3, color: Color3, material: Enum.Material?): Part
		return part(name, CFrame.new(at), size, color, material)
	end
	local function rod(name: string, from: Vector3, to: Vector3, width: number, depth: number, color: Color3): Part
		local delta = to - from
		local up = if math.abs(delta.Unit:Dot(Vector3.yAxis)) > 0.985 then Vector3.zAxis else Vector3.yAxis
		return part(name, CFrame.lookAt((from + to) / 2, to, up), V(width, depth, delta.Magnitude + 0.06), color)
	end
	local function disc(name: string, at: Vector3, diameter: number, height: number, color: Color3): Part
		local item = part(name, CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), V(height, diameter, diameter), color)
		item.Shape = Enum.PartType.Cylinder
		return item
	end
	local function ellipsoid(name: string, cf: CFrame, size: Vector3, color: Color3): Part
		local item = part(name, cf, size, color)
		local shape = Instance.new("SpecialMesh")
		shape.MeshType, shape.Parent = Enum.MeshType.Sphere, item
		return item
	end
	local function foot(x: number, z: number, width: number, depth: number)
		block("Footing", V(x, 0.14, z), V(width, 0.30, depth), trim)
		block("FootingCap", V(x, 0.34, z), V(width - 0.1, 0.14, depth - 0.1), stone)
	end
	local function arcade(name: string, center: Vector3, radiusX: number, radiusY: number, color: Color3)
		local start = center + V(-radiusX, 0, 0)
		for i = 1, 10 do
			local a = math.pi * i / 10
			local stop = center + V(-math.cos(a) * radiusX, math.sin(a) * radiusY, 0)
			rod(name, start, stop, 0.32, 0.24, color)
			start = stop
		end
	end
	-- The rear of the sculpture extends beyond the raised strip. Continue the
	-- footing down to the lobby floor so the rear corners remain supported.
	local rear = origin:PointToWorldSpace(V(0, 0.55, 2.74))
	local floor = workspace:Raycast(rear, -Vector3.yAxis * 6)
	local deckBottom = if floor then math.min(-0.35, floor.Position.Y - origin.Position.Y - 0.025) else -0.35
	local deckY = (deckBottom - 0.01) * 0.5
	local deck = block("GoalFooting", V(0, deckY, 1.25), V(8.70, -0.01 - deckBottom, 3.80), trim)
	deck.PivotOffset = CFrame.new(0, -deckY, -1.25)
	scene.PrimaryPart = deck

	if tier == 1 then
		arcade("ScallopedSandstone", V(0, 3.04, 0.51), 2.92, 0.90, stone)
		arcade("CoralInlay", V(0, 3.08, 0.30), 2.78, 0.69, accent)
		block("SandstoneLintel", V(0, 3.2, 0.59), V(6.08, 0.3, 0.50), stone)
		for _, side in { -1, 1 } do
			foot(side * 3.2, 0.4, 1.28, 1.44)
			block("ReefPier", V(side * 3.2, 1.78, 0.69), V(0.62, 2.82, 0.72), stone)
			local root = V(side * 3.21, 0.40, 0.23)
			for branch = -2, 2 do
				local tip = V(side * 3.26 + branch * 0.23, 2.08 - math.abs(branch) * 0.27, 0.18)
				local joint = root:Lerp(tip, 0.62) + V(-branch * 0.08, 0, 0.06)
				rod("CoralBranch", root, joint, 0.24, 0.25, accent)
				rod("CoralTip", joint, tip, 0.14, 0.16, accent:Lerp(C(255, 196, 146), 0.36))
			end
		end
		local bubbles = block("ReefAnemone", V(-3.29, 0.48, 0.11), V(0.31, 0.24, 0.31), C(255, 178, 126))
		particles(bubbles, "ReefBubbles", BUBBLE, C(150, 232, 243), 0.28, 2.2, 1.15)
	elseif tier == 2 then
		arcade("KelpCrown", V(0, 3.03, 0.63), 2.97, 0.90, trim)
		arcade("AmberCrown", V(0, 3.10, 0.42), 2.88, 0.94, accent)
		block("KelpLintel", V(0, 3.2, 0.68), V(6.22, 0.44, 0.7), stone)
		for _, side in { -1, 1 } do
			foot(side * 3.15, 0.57, 1.33, 1.48)
			block("KelpPier", V(side * 3.17, 1.75, 0.71), V(0.64, 2.78, 0.78), trim)
			for leaf = 1, 4 do
				local tall = 2.28 + leaf * 0.56 + (if side == -1 then 0.50 else 0)
				local bottom = V(side * (3.15 + (leaf - 2.5) * 0.10), 0.41, 0.67 + leaf * 0.17)
				local tip = bottom + V(side * (leaf % 2 - 0.5) * 0.52, tall, 0.26)
				local joint = bottom:Lerp(tip, 0.58) + V(side * (0.32 - leaf * 0.08), 0, -0.07)
				local leafColor = stone:Lerp(C(167, 224, 52), leaf * 0.18)
				rod("KelpBlade", bottom, joint, 0.34, 0.22, leafColor)
				rod("KelpBladeTip", joint, tip, 0.25, 0.13, leafColor:Lerp(C(222, 209, 99), 0.20))
			end
			local pod = ellipsoid("AmberPod", CFrame.new(side * 3.04, 2.47, 0.16), V(0.26, 0.40, 0.28), accent)
			pod.Material = Enum.Material.Neon
			particles(pod, "KelpMotes", GLINT, accent, 0.25, 1.9, 0.82)
		end
	elseif tier == 3 then
		for _, side in { -1, 1 } do
			foot(side * 3.12, 0.73, 1.38, 1.72)
			local last = V(side * 3.15, 0.37, 0.75)
			for i = 1, 5 do
				local t = i / 5
				local nextPoint =
					V(side * (3.15 - 2.89 * t ^ 2.85), 0.52 + t * (if side == -1 then 5.85 else 5.14), 0.76)
				rod("HullTimber", last, nextPoint, 0.67, 0.70, stone:Lerp(C(172, 104, 57), i * 0.10))
				local peg = ellipsoid("BrassPeg", CFrame.new(nextPoint - V(0, 0.17, 0.40)), V(0.13, 0.13, 0.12), accent)
				peg.Material = Enum.Material.Metal
				last = nextPoint
			end
			local x = side * 2.72
			block("LanternBracket", V(x, 4.12, 0.57), V(0.22, 0.30, 0.87), trim)
			block("LanternBody", V(x, 3.85, 0.14), V(0.37, 0.58, 0.37), C(255, 179, 68), Enum.Material.Neon)
			for _, y in { 3.53, 4.15 } do
				block("LanternCap", V(x, y, 0.14), V(0.48, 0.16, 0.48), GOLD)
			end
			local lantern = block("LanternRoof", V(x, 4.26, 0.14), V(0.28, 0.10, 0.28), trim)
			particles(lantern, "LanternGlints", GLINT, C(255, 203, 98), 0.22, 2.1, 0.7)
		end
		rod("WheelMount", V(-1.25, 5.04, 0.75), V(1.13, 5.21, 0.75), 0.38, 0.44, trim)
		local hub = V(0, 5.38, 0.31)
		local last = hub + V(0.75, 0, 0)
		for i = 1, 10 do
			local a = i * math.pi / 5
			local nextPoint = hub + V(math.cos(a), math.sin(a), 0) * 0.75
			rod("WheelRim", last, nextPoint, 0.12, 0.18, accent)
			if i % 2 == 0 then
				rod("WheelSpoke", hub, hub:Lerp(nextPoint, 1.26), 0.10, 0.14, GOLD)
			end
			last = nextPoint
		end
		ellipsoid("WheelHub", CFrame.new(hub), V(0.32, 0.32, 0.25), accent)
	elseif tier == 4 then
		for _, side in { -1, 1 } do
			local x = side * 3.17
			foot(x, 0.67, 1.42, 1.75)
			block("TemplePillar", V(x, 2.94, 0.72), V(0.78, 5.16, 0.98), stone)
			for _, y in { 0.73, 2.05, 3.33, 4.62, 5.15 } do
				block("PillarCourse", V(x, y, 0.72), V(0.87, 0.10, 1.05), trim)
			end
			block("PillarInlay", V(x, 3.51, 0.207), V(0.13, 1.95, 0.07), accent, Enum.Material.Neon)
		end
		for row = 0, 4 do
			block(
				"SteppedTempleRoof",
				V(0, 5.48 + row * 0.31, 0.81),
				V(7.50 - row * 1.18, 0.34, 1.5 - row * 0.15),
				stone
			)
		end
		block("JadeFrieze", V(0, 5.54, 0.015), V(5.96, 0.25, 0.08), trim)
		for mark = -4, 4 do
			local tile = part(
				"FriezeInlay",
				CFrame.new(mark * 0.61, 5.54, -0.03) * CFrame.Angles(0, 0, math.pi / 4),
				V(0.14, 0.14, 0.05),
				accent
			)
			tile.Material = Enum.Material.Neon
		end
		rod("JadeMount", V(0, 5.41, 0.45), V(0, 5.00, 0.45), 0.13, 0.13, trim)
		local jade = part(
			"JadePrism",
			CFrame.new(0, 4.78, 0.44) * CFrame.Angles(0, math.rad(22), math.pi / 4),
			V(0.64, 0.64, 0.50),
			accent,
			Enum.Material.Neon
		)
		particles(jade, "JadeDust", GLINT, accent, 0.28, 4.5, 0.55)
	elseif tier == 5 then
		for _, side in { -1, 1 } do
			foot(side * 3.14, 1.01, 1.42, 2.25)
			for i = 0, 4 do
				part(
					"CanyonBasalt",
					CFrame.new(side * (3.1 - i * 0.055), 0.79 + i * 1.10, 1.23 + i * 0.07)
						* CFrame.Angles(0, side * (0.14 + i * 0.08), side * (0.03 + i * 0.019)),
					V(1.10 - i * 0.07, 1.47, 1.76 - i * 0.12),
					trim:Lerp(C(52, 94, 184), i * 0.17)
				)
			end
		end
		block("CanyonLintel", V(0, 3.37, 1.07), V(6.05, 0.67, 1.41), stone)
		local function jelly(x: number, y: number, z: number, size: number)
			local creature = Instance.new("Model")
			creature.Name = "MoonJelly"
			local position = V(x, y, z)
			local dome = ellipsoid("JellyBell", CFrame.new(position), V(2.40, 1.35, 1.96) * size, accent)
			dome.Material, dome.Transparency = Enum.Material.Glass, 0.12
			dome.Parent = creature
			local core = ellipsoid(
				"LuminousBell",
				CFrame.new(position - V(0, size * 0.23, 0)),
				V(2.14, 0.56, 1.73) * size,
				C(172, 103, 253)
			)
			core.Material, core.Parent = Enum.Material.Neon, creature
			for i = -2, 2 do
				local root = position + V(i * 0.33, -0.35, -0.09 + math.abs(i) * 0.18) * size
				local prior = root
				for segment = 1, 5 do
					local t = segment / 5
					local point = root
						+ V(math.sin(t * 7 + i) * 0.17 * t, -t * (1.72 - math.abs(i) * 0.23), t * 0.17) * size
					local strand = rod("JellyTendril", prior, point, size * (0.15 - t * 0.08), size * 0.12, accent)
					strand.Material, strand.Parent = Enum.Material.Neon, creature
					prior = point
				end
			end
			particles(core, "JellyGlints", GLINT, C(220, 159, 255), size * 0.33, size * 4.4, 0.85)
			creature.WorldPivot = origin * CFrame.new(position)
			creature:SetAttribute("RestPose", scene:GetPivot():ToObjectSpace(creature.WorldPivot))
			creature.Parent = scene
		end
		jelly(-0.15, 7.16, 1.03, 1.22)
		jelly(-2.51, 5.06, 0.55, 0.53)
		jelly(2.48, 5.34, 0.70, 0.65)
	elseif tier == 6 then
		for _, vent in { { -2.68, 6.54, 1.15 }, { 0, 8.53, 1.65 }, { 2.68, 6.92, 1.22 } } do
			local x, height, z = vent[1], vent[2], vent[3]
			local diameter = if x == 0 then 2.08 else 1.94
			foot(x, z, diameter + 0.08, diameter + 0.19)
			for shelf = 1, 6 do
				local d = diameter - (shelf - 1) * 0.17
				local segment = (height - 0.40) / 6
				disc(
					"BasaltChimney",
					V(x, 0.40 + (shelf - 0.5) * segment, z),
					d,
					segment + 0.012,
					stone:Lerp(trim, shelf * 0.11)
				)
			end
			disc("CopperVentRim", V(x, height + 0.04, z), diameter - 0.72, 0.24, C(174, 76, 33))
			local mouth = disc("HotVentMouth", V(x, height + 0.166, z), diameter - 0.95, 0.045, C(255, 129, 36))
			mouth.Material = Enum.Material.Neon
			disc("VentThroat", V(x, height + 0.192, z), diameter - 1.10, 0.025, C(51, 30, 32))
			particles(mouth, "HeatedBubbles", BUBBLE, C(255, 157, 85), 0.45, if x == 0 then 8 else 4.5, 1.28)
			local previous = V(x + 0.1, height * 0.12, z - diameter * 0.48)
			for i = 1, 7 do
				local t = i / 7
				local point = V(
					x + (if i % 2 == 0 then 0.15 else -0.12),
					height * (0.12 + t * 0.80),
					z - diameter * 0.49 + t * 0.39
				)
				local crack = rod("MineralFissure", previous, point, 0.073, 0.065, accent)
				crack.Material = Enum.Material.Neon
				previous = point
			end
		end
	elseif tier == 7 then
		for _, side in { -1, 1 } do
			local x = side * 3.12
			foot(x, 0.51, 1.46, 1.72)
			block("GrottoPier", V(x, 2.74, 0.53), V(0.91, 4.75, 0.92), stone)
			block("PierGilding", V(x, 2.87, 0.04), V(0.19, 3.60, 0.085), accent, Enum.Material.Metal)
		end
		block("ShellSupport", V(0, 5.19, 0.88), V(7.31, 0.45, 3.10), IVORY)
		block("GildedCornice", V(0, 5.46, 0.88), V(7.56, 0.14, 3.19), GOLD, Enum.Material.Metal)
		block("ShellCradle", V(0, 5.71, 0.92), V(4.50, 0.36, 2.53), stone)
		local template = script.Parent:FindFirstChild("PearlEggStageTemplate")
		local pedestal = template and template:FindFirstChild("PearlPedestal")
		-- Reuse the game's nacre meshes at lane scale, assembled above the net.
		local shellBase = origin * CFrame.new(0, 4.68, 0.75)
		local shellScale = 0.88
		if pedestal then
			for _, source in pedestal:GetChildren() do
				if not source:IsA("BasePart") or source.Name:match("Plinth$") or source.Name:match("Studs$") then
					continue
				end
				local shell = source:Clone()
				shell.Size *= shellScale
				shell.CFrame = shellBase * (CFrame.new(source.Position * shellScale) * source.CFrame.Rotation)
				shell.Anchored, shell.CastShadow = true, false
				shell.CanCollide, shell.CanQuery, shell.CanTouch = false, false, false
				shell.Parent = scene
			end
		else
			arcade("PearlescentScallop", V(0, 7.11, 1.49), 3.05, 2.47, C(245, 163, 174))
			for rib = -4, 4 do
				local theta = rib * 0.27
				rod(
					"NacreRib",
					V(0, 5.93, 1.24),
					V(math.sin(theta) * 3.08, 7.23 + math.cos(theta) * 2.28, 1.54),
					0.71,
					0.21,
					IVORY
				)
			end
		end
		local pearl = ellipsoid("TrainingPearl", CFrame.new(0, 7.21, 0.18), V(1.94, 1.94, 1.94), C(255, 234, 188))
		pearl.Material, pearl.Reflectance = Enum.Material.SmoothPlastic, 0.14
		local glow = Instance.new("PointLight")
		glow.Name, glow.Color, glow.Range, glow.Brightness = "PearlLight", C(255, 212, 137), 9, 1.4
		glow.Parent = pearl
		particles(pearl, "PearlGlints", GLINT, C(255, 214, 119), 0.38, 7, 0.83)
		waterHalo(pearl)
	end
	return scene
end

return Scenery
