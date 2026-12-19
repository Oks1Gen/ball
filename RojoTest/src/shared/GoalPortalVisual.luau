--!strict
local Visual = {}
local C, V = Color3.fromRGB, Vector3.new

Visual.Tag = "GoalPortalVisual"
local VERSION = 6
local MINT, FOAM = C(132, 249, 235), C(216, 255, 249)
local RING = "rbxassetid://16951115765"
local PULL = "rbxassetid://16951208736"
local WATER = "rbxassetid://12781828706"
local BUBBLES = "rbxassetid://14425843511"
local STARS = "rbxassetid://1851669703"
local RING_SPEED, PULL_SPEED = 400, 250
local PULL_LIFE, PULL_PERIOD = 1.2, 0.25
local CANVAS = Vector2.new(456, 540)
local STREAKS_PER_ARM = 4

local function image(
	parent: Instance,
	name: string,
	asset: string,
	size: number,
	color: Color3,
	layer: number
): ImageLabel
	local node = Instance.new("ImageLabel")
	node.Name, node.Image, node.ImageColor3 = name, asset, color
	node.BackgroundTransparency = 1
	node.AnchorPoint = Vector2.new(0.5, 0.5)
	node.Position = UDim2.fromScale(0.5, 0.5)
	node.Size = UDim2.fromScale(size, size)
	node.ZIndex = layer
	node.Parent = parent
	return node
end

local function face(part: BasePart, side: Enum.NormalId, space: boolean): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face = "GoalPortal" .. side.Name, side
	gui.CanvasSize = CANVAS
	gui.LightInfluence = 0.05
	gui.Brightness = if space then 2.45 else 1.76
	gui.MaxDistance = if space then 340 else 245
	gui.Parent = part

	local clip = Instance.new("Frame")
	clip.Name = "Aperture"
	clip.Size = UDim2.fromScale(1, 1)
	clip.BackgroundTransparency, clip.ClipsDescendants = 1, true
	clip.Parent = gui

	local core = Instance.new("Frame")
	core.Name, core.BorderSizePixel = "Depth", 0
	core.AnchorPoint, core.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	core.Size = if space then UDim2.fromScale(0.89, 0.86) else UDim2.fromScale(0.975, 0.97)
	core.BackgroundColor3 = if space then C(13, 5, 43) else Color3.new(1, 1, 1)
	core.Parent = clip
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = core

	if not space then
		local depth = Instance.new("UIGradient")
		depth.Rotation = 90
		depth.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C(24, 173, 186)),
			ColorSequenceKeypoint.new(0.30, C(8, 84, 112)),
			ColorSequenceKeypoint.new(0.69, C(3, 37, 58)),
			ColorSequenceKeypoint.new(1, C(7, 85, 97)),
		})
		depth.Parent = core
	end
	local edge = Instance.new("UIStroke")
	edge.Color = if space then C(249, 232, 255) else FOAM
	edge.Thickness = if space then 32 else 12
	edge.Transparency = if space then 0.02 else 0.04
	edge.Parent = core

	local ring = image(clip, "Halo", RING, 1.43, if space then C(252, 227, 255) else C(148, 251, 243), 3)
	ring.ImageTransparency = 0
	local bloom = image(clip, "Bloom", RING, 1.54, if space then C(200, 132, 255) else C(60, 222, 243), 3)
	bloom.ImageTransparency = 0
	for index = 1, 5 do
		local pull = image(clip, "Pull" .. index, PULL, 1, if space then C(168, 193, 255) else C(76, 222, 241), 2)
		pull.ImageTransparency = 1
	end
	local sink = image(clip, "Sink", RING, 0.24, if space then C(189, 121, 255) else MINT, 4)
	sink.ImageTransparency = 0.40
	for index = 1, STREAKS_PER_ARM * 2 do
		local streak = Instance.new("Frame")
		streak.Name = "Inward" .. index
		streak.AnchorPoint = Vector2.new(0.5, 0.5)
		streak.ZIndex, streak.BorderSizePixel = 5, 0
		streak.BackgroundColor3 = if space then C(235, 206, 255) else FOAM
		streak.BackgroundTransparency = 1
		streak.Parent = clip
		local tailFade = Instance.new("UIGradient")
		tailFade.Rotation = 90
		tailFade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.12),
			NumberSequenceKeypoint.new(0.20, 0),
			NumberSequenceKeypoint.new(0.68, 0.57),
			NumberSequenceKeypoint.new(1, 1),
		})
		tailFade.Parent = streak
	end
	return gui
end

local function rearParticles(root: Instance, part: BasePart, space: boolean)
	local pool = Instance.new("Part")
	pool.Name = "RisingMotes"
	pool.Size = V(part.Size.X * 0.88, 0.12, 0.12)
	pool.CFrame = part.CFrame * CFrame.new(0, -part.Size.Y * 0.44, 0.12)
	pool.Transparency = 1
	pool.Anchored, pool.CastShadow = true, false
	pool.CanCollide, pool.CanTouch, pool.CanQuery = false, false, false
	pool:SetAttribute("PartRole", "EffectAnchor")
	pool:SetAttribute("Purpose", "Emits the goal portal's bubbles or stars from the lower edge")
	pool.Parent = root
	local dots = Instance.new("ParticleEmitter")
	dots.Texture = if space then STARS else BUBBLES
	dots.Color = if space then ColorSequence.new(C(236, 222, 255), C(178, 132, 255)) else ColorSequence.new(FOAM, MINT)
	dots.LightEmission = if space then 1 else 0.36
	dots.LightInfluence = 0
	dots.Brightness = if space then 2 else 1.55
	dots.ZOffset = 0.85
	-- Spread the extra particles across the width while keeping the lobby rise and life.
	dots.Rate = if space then 24 else 22
	dots.Lifetime = NumberRange.new(2, 3)
	dots.Speed = NumberRange.new(1, 2)
	dots.SpreadAngle = Vector2.new(12, 12)
	dots.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, if space then 0.72 else 1.02, 0.14),
		NumberSequenceKeypoint.new(1, 0),
	})
	dots.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(0.30, 0.08),
		NumberSequenceKeypoint.new(0.72, 0.24),
		NumberSequenceKeypoint.new(1, 1),
	})
	dots.Enabled = false
	dots.Parent = pool
end

local function ribbons(root: Instance, part: BasePart)
	for index = 1, 2 do
		local outer, inner = Instance.new("Attachment"), Instance.new("Attachment")
		outer.Name, inner.Name = "Rim" .. index, "Center" .. index
		outer.Parent, inner.Parent = part, part
		local ribbon = Instance.new("Beam")
		ribbon.Name = "WaterRibbon" .. index
		ribbon.Attachment0, ribbon.Attachment1 = outer, inner
		ribbon.Width0, ribbon.Width1 = 1.68 * part.Size.Y / 11.55, 0.12
		ribbon.Segments = 16
		ribbon.FaceCamera = true
		ribbon.ZOffset = 0.85
		ribbon.Texture, ribbon.TextureMode, ribbon.TextureSpeed = WATER, Enum.TextureMode.Stretch, 1.1
		ribbon.Color = ColorSequence.new(FOAM, C(30, 182, 209))
		ribbon.LightEmission = 0.75
		ribbon.Brightness = 1.55
		ribbon.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.86),
			NumberSequenceKeypoint.new(0.24, 0.11),
			NumberSequenceKeypoint.new(0.71, 0.29),
			NumberSequenceKeypoint.new(1, 1),
		})
		ribbon.Parent = root
	end
end

local function displayStreak(streak: Frame, tail: Vector2, head: Vector2, age: number, charge: number)
	local delta = head - tail
	local center = (head + tail) * 0.5
	local fade = math.min(age * 7, (1 - age) * 7, 1)
	streak.Position = UDim2.fromOffset(center.X, center.Y)
	streak.Size = UDim2.fromOffset((5.5 - 2.8 * age) * (1 + charge * 0.4), math.clamp(delta.Magnitude + 6, 8, 41))
	streak.Rotation = math.deg(math.atan2(delta.Y, delta.X)) - 90
	streak.BackgroundTransparency = 1 - fade * (0.82 + charge * 0.16)
end

local function bezier(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: number): Vector3
	local rest = 1 - t
	return p0 * rest ^ 3 + p1 * 3 * rest ^ 2 * t + p2 * 3 * rest * t ^ 2 + p3 * t ^ 3
end

function Visual.bind(part: BasePart): ((number, boolean, boolean, number) -> ())?
	local root = part:FindFirstChild("GoalPortalLayers")
	local front, back = part:FindFirstChild("GoalPortalBack"), part:FindFirstChild("GoalPortalFront")
	local pool = root and root:FindFirstChild("RisingMotes")
	local dots = pool and pool:FindFirstChildWhichIsA("ParticleEmitter")
	local glow = part:FindFirstChild("GoalPortalGlow")
	if not (root and front and front:IsA("SurfaceGui") and back and back:IsA("SurfaceGui") and dots) then
		return nil
	end
	local beams: { Beam } = {}
	for _, layer in root:GetChildren() do
		if layer:IsA("Beam") then
			table.insert(beams, layer)
		end
	end
	local halos: { [SurfaceGui]: ImageLabel } = {}
	local pulls: { [SurfaceGui]: { ImageLabel } } = {}
	local sinks: { [SurfaceGui]: ImageLabel } = {}
	local streaks: { [SurfaceGui]: { Frame } } = {}
	for _, gui in { front, back } do
		local clip = gui:FindFirstChild("Aperture")
		local ring = clip and clip:FindFirstChild("Halo")
		local sink = clip and clip:FindFirstChild("Sink")
		if not (clip and ring and ring:IsA("ImageLabel") and sink and sink:IsA("ImageLabel")) then
			return nil
		end
		halos[gui], pulls[gui] = ring, {}
		sinks[gui], streaks[gui] = sink, {}
		for i = 1, 5 do
			local pull = clip:FindFirstChild("Pull" .. i)
			if not pull or not pull:IsA("ImageLabel") then
				return nil
			end
			table.insert(pulls[gui], pull)
		end
		for i = 1, STREAKS_PER_ARM * 2 do
			local streak = clip:FindFirstChild("Inward" .. i)
			if not streak or not streak:IsA("Frame") then
				return nil
			end
			table.insert(streaks[gui], streak)
		end
	end
	local aperture = part.Size
	local width, height = aperture.X / 9.1, aperture.Y / 11.55
	local space = #beams == 0
	local function map(x: number, y: number, c: number, s: number): Vector3
		return V((x * c - y * s) * width, (x * s + y * c) * height, 0)
	end
	local function project(point: Vector3, side: number): Vector2
		return Vector2.new(0.5 + point.X * side / aperture.X, 0.5 - point.Y / aperture.Y) * CANVAS
	end
	local function orbit(angle: number, t: number): Vector2
		local radius = 0.45 * (1 - t) ^ 0.85
		local theta = angle + t * 5.3
		return Vector2.new(0.5 + radius * math.cos(theta), 0.5 + radius * math.sin(theta)) * CANVAS
	end
	local lastFace: SurfaceGui? = nil
	local visibleBefore = false
	local animatedBefore = false
	return function(now, fieldSide, visible, charge)
		local gui = if fieldSide then front else back
		local animated = now ~= 0
		local changed = lastFace ~= gui or visibleBefore ~= visible or animatedBefore ~= animated
		if changed then
			front.Enabled, back.Enabled = visible and fieldSide, visible and not fieldSide
			dots.Enabled = visible and animated
			if glow and glow:IsA("PointLight") then
				glow.Enabled = visible
			end
			for _, beam in beams do
				beam.Enabled = visible
			end
			lastFace, visibleBefore, animatedBefore = gui, visible, animated
		end
		if not visible or (not animated and not changed) then
			return
		end
		local side = if fieldSide then 1 else -1
		halos[gui].Rotation = (now * RING_SPEED * side) % 360
		local sink = sinks[gui]
		local sinkSize = 0.25 - charge * 0.075
		sink.Size = UDim2.fromScale(sinkSize, sinkSize)
		sink.ImageTransparency = 0.53 - charge * 0.39
		local inflowClock = now / PULL_LIFE
		for i, pull in pulls[gui] do
			local age = (now + (i - 1) * PULL_PERIOD) % (5 * PULL_PERIOD)
			local fraction = math.min(age / PULL_LIFE, 1)
			local strength = 1 - math.abs(2 * fraction - 1)
			local size = (14 + (5 - 14) * fraction) / 9.1
			pull.Size = UDim2.fromScale(size, size)
			pull.Rotation = side * age * PULL_SPEED
			pull.ImageTransparency = 1 - strength * ((if space then 0.21 else 0.14) + charge * 0.10)
		end
		local angle = math.rad(16 + now * PULL_SPEED)
		if space then
			for index, streak in streaks[gui] do
				local arm = math.floor((index - 1) / STREAKS_PER_ARM)
				local age = (inflowClock + (index - 1) / STREAKS_PER_ARM + arm * 0.13) % 1
				local rotation = angle * side + arm * math.pi
				local tail = orbit(rotation, math.max(0, age - 0.026) ^ 1.55)
				local head = orbit(rotation, age ^ 1.55)
				displayStreak(streak, tail, head, age, charge)
			end
			return
		end
		local c, s = math.cos(angle), math.sin(angle)
		local depth = V(0, 0, (if fieldSide then 1 else -1) * 0.13)
		local tangentOuter = map(-0.3746, -0.9272, c, s)
		local tangentInner = map(0.7986, 0.6018, c, s)
		for _, beam in beams do
			local outer, inner = beam.Attachment0, beam.Attachment1
			if outer and inner then
				local pitch = if beam.Name == "WaterRibbon1" then 1 else -1
				local rim = map(-2.87 * pitch, 2.45 * pitch, c, s) + depth
				local tip = map(0.15 * pitch, 0.28 * pitch, c, s) + depth
				outer.CFrame = CFrame.new(rim)
					* CFrame.Angles(0, 0, math.atan2(tangentOuter.Y * pitch, tangentOuter.X * pitch))
				inner.CFrame = CFrame.new(tip)
					* CFrame.Angles(0, 0, math.atan2(tangentInner.Y * pitch, tangentInner.X * pitch))
				local p1 = rim + tangentOuter * (2.9 * pitch)
				local p2 = tip - tangentInner * (2.45 * pitch)
				beam.CurveSize0, beam.CurveSize1 = 2.9 * tangentOuter.Magnitude, 2.45 * tangentInner.Magnitude
				local arm = if pitch == 1 then 0 else 1
				for index = 1, STREAKS_PER_ARM do
					local age = (inflowClock + (index - 1) / STREAKS_PER_ARM + arm * 0.13) % 1
					local tail = bezier(rim, p1, p2, tip, math.max(0, age - 0.029) ^ 1.48)
					local head = bezier(rim, p1, p2, tip, age ^ 1.48)
					displayStreak(
						streaks[gui][arm * STREAKS_PER_ARM + index],
						project(tail, side),
						project(head, side),
						age,
						charge
					)
				end
			end
		end
	end
end

function Visual.install(part: BasePart, space: boolean)
	local previous = part:FindFirstChild("GoalPortalLayers")
	if previous and previous:GetAttribute("Version") == VERSION then
		return
	end
	if previous then
		previous:Destroy()
		for _, name in { "GoalPortalBack", "GoalPortalFront", "GoalPortalGlow", "Rim1", "Rim2", "Center1", "Center2" } do
			local child = part:FindFirstChild(name)
			if child then
				child:Destroy()
			end
		end
	end
	for _, child in part:GetChildren() do
		if child:IsA("SurfaceGui") and child.Name:match("^ReefTideEdit") then
			child:Destroy()
		end
	end
	local root = Instance.new("Folder")
	root.Name = "GoalPortalLayers"
	root:SetAttribute("Version", VERSION)
	face(part, Enum.NormalId.Back, space)
	local returnFace = face(part, Enum.NormalId.Front, space)
	rearParticles(root, part, space)
	local glow = Instance.new("PointLight")
	glow.Name = "GoalPortalGlow"
	glow.Color = if space then C(183, 108, 255) else MINT
	glow.Brightness = if space then 1.4 else 0.95
	glow.Range = 17
	glow.Parent = part
	if not space then
		ribbons(root, part)
	end
	root.Parent = part
	local frame = Visual.bind(part)
	if frame then
		frame(0, true, true, 0)
		-- Both faces are available in Edit. The client hides the unused side in Play.
		returnFace.Enabled = true
	end
	part:AddTag(Visual.Tag)
end

return Visual
