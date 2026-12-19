--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Course = require(Shared.OrbitalCourse)
local Refs = require(Shared.WorldRefs)
local Sky = require(Shared.Core.OrbitalSky)
local Planet = require(script.Parent.Modules.OrbitalPlanet)
local Ocean = require(script.Parent.Controllers.OceanPreviewController)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local C, V = Color3.fromRGB, Vector3.new
local backgroundRadius = 400
local planetDistance = 310
local nearFinish = Course.Origin - V(0, 0, Course.ZoneLength * #Course.Zones)
local orbit: Model? = nil
local grade: ColorCorrectionEffect? = nil
local displaced: { Atmosphere } = {}
local fog: { start: number, finish: number, color: Color3 }? = nil
local sky: Model? = nil
type Celestial = { anchor: BasePart, display: BillboardGui, disc: Planet.Disc, center: Vector3, diameter: number }
local planetLayer = Instance.new("Folder")
planetLayer.Name = "OrbitalPlanets"
local planets: { [number]: Celestial } = {}
local visiblePlanets: { [number]: Celestial } = {}
local sun: Celestial? = nil
local comet: Model? = nil
local scout: Model? = nil
local sunPosition = nearFinish + V(-28, 167, -820)
local glint: PointLight? = nil

local function localPart(
	parent: Instance,
	name: string,
	size: Vector3,
	position: CFrame,
	tint: Color3,
	neon: boolean?
): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame, part.Color = name, size, position, tint
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

local function invisible(part: Part, purpose: string)
	part.Transparency = 1
	part:SetAttribute("PartRole", "EffectAnchor")
	part:SetAttribute("Purpose", purpose)
end

local function surface(part: BasePart, name: string, size: Vector2, maxDistance: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.CanvasSize = name, Enum.NormalId.Front, size
	gui.LightInfluence, gui.MaxDistance, gui.Brightness = 0, maxDistance, 1
	gui.Parent = part
	return gui
end

local function backdrop(root: Instance): Model
	local layer = Instance.new("Model")
	layer.Name = "DeepSpace"
	layer.Parent = root
	-- Keep the starfield within the view distance at lower graphics settings.
	local radius = backgroundRadius
	for i, direction in { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis } do
		local up = if math.abs(direction.Y) > 0.5 then Vector3.zAxis else Vector3.yAxis
		local face = CFrame.lookAt(direction * radius, Vector3.zero, up)
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				local pose = face * CFrame.new(x * radius / 2, y * radius / 2, 0)
				local wall = localPart(layer, "SkyFace", V(radius + 0.3, radius + 0.3, 1.2), pose, P.Void, true)
				local gui = surface(wall, "Starfield", Vector2.new(650, 650), 3000)
				local fill = Instance.new("Frame")
				fill.Size, fill.BorderSizePixel = UDim2.fromScale(1, 1), 0
				fill.BackgroundColor3 = P.Void
				fill.Parent = gui
				Planet.stars(fill, 816 + i * 53 + x * 9 + y, 84)
			end
		end
	end
	layer.WorldPivot = CFrame.identity
	return layer
end

local function celestial(root: Instance, index: number, where: Vector3, diameter: number): Celestial
	local model = Instance.new("Model")
	model.Name = if index == 9 then "SolarCorona" else Course.Zones[index].name
	local anchor = localPart(model, "SkyPosition", Vector3.one, CFrame.new(where), C(255, 255, 255))
	invisible(anchor, "Positions a celestial body behind the orbital platform")
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size = "CelestialDisc", UDim2.fromScale(diameter, diameter)
	gui.MaxDistance, gui.LightInfluence = 3600, 0
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = anchor
	local disc = Planet.disc(gui, index, 0.5, 0.5, 1)
	model.Parent = root
	return { anchor = anchor, display = gui, disc = disc, center = where, diameter = diameter }
end

local function movingActors(root: Instance): (Model, Model, PointLight)
	local streak = Instance.new("Model")
	streak.Name = "Comet"
	local head = localPart(streak, "IceCore", Vector3.one * 1.8, CFrame.identity, C(211, 239, 255), true)
	head.Shape = Enum.PartType.Ball
	local front = Instance.new("Attachment")
	front.Parent = head
	local back = Instance.new("Attachment")
	back.Position = V(0, 0, 70)
	back.Parent = head
	local ribbon = Instance.new("Beam")
	ribbon.Attachment0, ribbon.Attachment1, ribbon.FaceCamera = front, back, true
	ribbon.Width0, ribbon.Width1, ribbon.LightEmission = 4.1, 0.18, 0.7
	ribbon.Color = ColorSequence.new(P.Cyan, P.Lilac)
	ribbon.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.09),
		NumberSequenceKeypoint.new(0.25, 0.32),
		NumberSequenceKeypoint.new(1, 1),
	})
	ribbon.Parent = head
	streak.PrimaryPart = head
	streak.Parent = root
	local ship = Instance.new("Model")
	ship.Name = "SurveyShuttle"
	ship.Parent = root
	ship.PrimaryPart = localPart(ship, "Hull", V(4.8, 2.4, 8.4), CFrame.identity, C(221, 228, 247))
	localPart(ship, "Visor", V(4, 1.15, 2.5), CFrame.new(0, 1.03, -2.8), C(35, 70, 133))
	for _, side in { -1, 1 } do
		localPart(ship, "Wing", V(5.4, 0.52, 4.8), CFrame.new(side * 3.2, -0.4, 0.9), C(119, 159, 193))
		localPart(ship, "Engine", V(1.2, 1.2, 2.4), CFrame.new(side * 1.5, 0, 4.4), P.Ice, true)
	end
	local glowPart = localPart(root, "ReflectedSunlight", Vector3.one, CFrame.new(nearFinish), C(255, 255, 255))
	invisible(glowPart, "Carries the warm moving sunlight at the final deck")
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness = P.Orange, 56, 0
	glow.Parent = glowPart
	return streak, ship, glow
end

local function activate(camera: Camera)
	-- The destination camera can move before Ocean's next scheduled lighting tick.
	Ocean:RestoreLighting()
	local node = Instance.new("Model")
	node.Name = "OrbitalAtmosphere"
	node.Parent = camera
	orbit = node
	planetLayer.Parent = workspace
	local enclosure = backdrop(node)
	enclosure:PivotTo(CFrame.new(camera.CFrame.Position))
	sky = enclosure
	sun = celestial(node, 9, sunPosition, 990)
	comet, scout, glint = movingActors(node)
	for _, effect in Lighting:GetChildren() do
		if effect:IsA("Atmosphere") then
			table.insert(displaced, effect)
			effect.Parent = nil
		end
	end
	fog = { start = Lighting.FogStart, finish = Lighting.FogEnd, color = Lighting.FogColor }
	Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = P.Void, 3000, 4700
	local effect = Instance.new("ColorCorrectionEffect")
	effect.Name = "OrbitalLight"
	effect.Contrast, effect.Saturation = 0.07, 0.05
	effect.Parent = Lighting
	grade = effect
end

local function deactivate()
	for _, body in visiblePlanets do
		body.display.Enabled = false
	end
	table.clear(visiblePlanets)
	planetLayer.Parent = nil
	if orbit then
		orbit:Destroy()
		orbit = nil
	end
	if grade then
		grade:Destroy()
		grade = nil
	end
	for _, atmosphere in displaced do
		if atmosphere.Parent == nil then
			atmosphere.Parent = Lighting
		end
	end
	if fog then
		Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = fog.color, fog.start, fog.finish
		fog = nil
	end
	table.clear(displaced)
	sky, sun, comet, scout, glint = nil, nil, nil, nil, nil
end

local function positionFor(index: number): Vector3
	local side = if index == 1 or index == 2 or index == 3 or index == 4 or index == 6 or index == 7 then -1 else 1
	return Course.Origin + V(398 * side, 148, -Course.ZoneLength * (index + 1.38))
end

local function drawDisc(body: Celestial, cameraPosition: Vector3, opacity: number)
	if opacity <= 0 then
		body.display.Enabled = false
		return
	end
	local ray = body.center - cameraPosition
	local scale = math.min(1, planetDistance / math.max(ray.Magnitude, 1))
	body.anchor.Position = cameraPosition + ray * scale
	local size = body.diameter * scale
	body.display.Size = UDim2.fromScale(size, size)
	body.disc.group.GroupTransparency = 1 - opacity
	body.display.Enabled = true
end

local function drawPlanet(index: number, cameraPosition: Vector3, opacity: number)
	local body = planets[index]
	if body then
		drawDisc(body, cameraPosition, opacity)
		if opacity > 0 then
			visiblePlanets[index] = body
		else
			visiblePlanets[index] = nil
		end
	end
end

-- A planet has many GUI elements. Build one per heartbeat before they're
-- needed and keep the instances through the outbound flight and return.
task.defer(function()
	for index, palette in Course.Zones do
		planets[index] = celestial(planetLayer, index, positionFor(index), palette.radius * 2.5)
		task.wait()
	end
end)

local lifecycle = RunService.Heartbeat:Connect(function()
	local camera = workspace.CurrentCamera
	local position = camera and camera.CFrame.Position
	local delta = position and position - Course.Origin
	local active = camera and delta and math.abs(delta.X) < 420 and delta.Z < 270 and delta.Z > -2880
	if not active or not camera or not delta or not position or not Refs.world(3) then
		if orbit then
			deactivate()
		end
		return
	end
	if orbit and orbit.Parent ~= camera then
		deactivate()
	end
	if not orbit then
		activate(camera)
	end
end)

local renderStep = "OrbitalAtmosphere"
RunService:BindToRenderStep(renderStep, Enum.RenderPriority.Camera.Value + 2, function()
	local camera = workspace.CurrentCamera
	if not orbit or orbit.Parent ~= camera or not camera then
		return
	end
	local position = camera.CFrame.Position
	local delta = position - Course.Origin
	local clock = os.clock()
	local depth = -delta.Z / Course.ZoneLength
	local first, second, blend = Sky.transition(depth, #Course.Zones)
	for index, body in visiblePlanets do
		if index ~= first and index ~= second then
			body.display.Enabled = false
			visiblePlanets[index] = nil
		end
	end
	drawPlanet(first, position, 1 - blend)
	drawPlanet(second, position, blend * (if second == #Course.Zones then Sky.mercuryOpacity(depth) else 1))

	local hud = playerGui:FindFirstChild("SkippingHUD")
	local motion = not hud or hud:GetAttribute("ReducedMotion") ~= true
	if sky and sky:GetPivot().Position ~= position then
		sky:PivotTo(CFrame.new(position))
	end
	local sunlight = math.clamp((depth - 6.5) / 1.5, 0, 1)
	if grade then
		local tint = Course.Zones[first].pale:Lerp(Course.Zones[second].pale, blend)
		grade.TintColor = Color3.new(1, 1, 1):Lerp(tint, 0.09):Lerp(C(255, 219, 171), sunlight * 0.32)
	end
	if sun then
		local opacity = Sky.sunOpacity(depth)
		drawDisc(sun, position, opacity)
		if motion and opacity > 0 then
			for index, pulse in sun.disc.pulses do
				pulse.Transparency = 0.63 + index * 0.044 + math.sin(clock * 1.7 - index * 0.58) * 0.074
			end
			for i, loop in sun.disc.loopFrames do
				loop.Rotation = -(35 + i * 50) + math.sin(clock * 0.83 + i) * 9
			end
		end
	end
	if glint and glint.Parent and glint.Parent:IsA("BasePart") then
		glint.Brightness = sunlight * (if motion then 1.2 + 0.43 * math.sin(clock * 0.88) else 1.2)
		glint.Parent.Position = Course.Origin + V(-25, 14, math.clamp(delta.Z - 42, -2580, -2270))
	end
	if comet and scout then
		local zone = math.clamp(math.floor(depth) + 1, 1, #Course.Zones)
		local center = Course.Origin - V(0, 0, (zone - 0.5) * Course.ZoneLength)
		local streak = (clock + zone * 4.5) % 18
		local progress = streak / 3.2
		local head = center + V(-240 + progress * 470, 89 + progress * 52, -280 - progress * 136)
		comet:PivotTo(
			if motion and progress <= 1
				then CFrame.lookAlong(head, V(470, 52, -136))
				else CFrame.new(center + V(0, -400, 0))
		)
		local angle = if motion then clock * 0.17 + zone else 1.2
		local side = if zone % 2 == 0 then -1 else 1
		local ship = center + V((143 + 24 * math.cos(angle)) * side, 18 + 8 * math.sin(angle), 93 * math.sin(angle))
		local heading = V(-side * 24 * math.sin(angle), 8 * math.cos(angle), 93 * math.cos(angle))
		scout:PivotTo(CFrame.lookAlong(ship, heading))
	end
end)

script.Destroying:Connect(function()
	RunService:UnbindFromRenderStep(renderStep)
	lifecycle:Disconnect()
	deactivate()
	planetLayer:Destroy()
end)
