--!strict
local BallVisuals = require(game.ReplicatedStorage.Shared.BallVisuals)
local C, V = Color3.fromRGB, Vector3.new
local CANVAS = Vector2.new(624, 384)

type Theme = {
	key: string,
	title: string,
	width: number,
	height: number,
	frame: Color3,
	edge: Color3,
	trim: Color3,
	dark: Color3,
	ribbon: Color3,
	light: Color3,
}
local sea: Theme = {
	key = "OceanDepths",
	title = "OCEAN DEPTHS",
	width = 24,
	height = 13.5,
	frame = C(237, 211, 163),
	edge = C(23, 125, 151),
	trim = C(22, 57, 99),
	dark = C(8, 23, 50),
	ribbon = C(0, 186, 215),
	light = C(187, 255, 250),
}
local city: Theme = {
	key = "FootballCity",
	title = "FOOTBALL CITY",
	width = 17,
	height = 10.5,
	frame = C(238, 246, 255),
	edge = C(151, 196, 35),
	trim = C(24, 61, 112),
	dark = C(51, 22, 12),
	ribbon = C(255, 146, 22),
	light = C(255, 244, 159),
}

local function stripe(parent: Instance, color: Color3, transparency: number): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

local function surface(part: BasePart): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.CanvasSize = CANVAS
	gui.LightInfluence = 0
	gui.Brightness = 1.25
	gui.ZOffset = 1
	gui.Parent = part
	return gui
end

local function vortex(part: BasePart, theme: Theme, wide: boolean): (number, number) -> ()
	local gui = surface(part)
	local reef = wide and theme == sea
	local canvas = if wide then Vector2.new(math.round(CANVAS.Y * part.Size.X / part.Size.Y), CANVAS.Y) else CANVAS
	local spread = if wide then (canvas.X / CANVAS.X) * 0.84 else 1
	gui.CanvasSize = canvas
	local base = Instance.new("Frame")
	base.Size = UDim2.fromScale(1, 1)
	base.BackgroundColor3 = theme.dark
	base.BackgroundTransparency = if wide then 0.61 else 0
	base.BorderSizePixel = 0
	base.ClipsDescendants = true
	base.Parent = gui
	if reef then
		base.BackgroundColor3 = C(255, 255, 255)
		local tint = Instance.new("UIGradient")
		tint.Rotation = 90
		tint.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C(16, 83, 153)),
			ColorSequenceKeypoint.new(0.62, C(14, 54, 94)),
			ColorSequenceKeypoint.new(1, C(13, 145, 147)),
		})
		tint.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.10),
			NumberSequenceKeypoint.new(0.54, 0.38),
			NumberSequenceKeypoint.new(1, 0.10),
		})
		tint.Parent = base
	end

	local broad: { Frame } = {}
	local fine: { Frame } = {}
	local filaments: { Frame } = {}
	local specks: { Frame } = {}
	local steps = 36
	for i = 1, steps * 2 do
		local fade = ((i - 1) % steps) / (steps - 1)
		broad[i] = stripe(base, theme.ribbon:Lerp(theme.dark, fade * 0.42), 0.40 + fade * 0.32)
		fine[i] = stripe(base, theme.light:Lerp(theme.ribbon, fade ^ 0.45), 0.16 + fade * 0.65)
		fine[i].ZIndex = 2
		if reef then
			local feather = Instance.new("UIGradient")
			feather.Rotation = 90
			feather.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.43, 0),
				NumberSequenceKeypoint.new(0.60, 0.12),
				NumberSequenceKeypoint.new(1, 1),
			})
			feather.Parent = broad[i]
			filaments[i] = stripe(base, C(107, 255, 220), 0.32 + fade * 0.60)
			filaments[i].ZIndex = 3
		end
	end
	for i = 1, 28 do
		specks[i] = stripe(base, theme.light, 0.18 + (i % 6) * 0.12)
		specks[i].ZIndex = 3
	end
	local core = stripe(base, theme.light, 0.12)
	core.Position = UDim2.fromScale(0.5, 0.5)
	core.ZIndex = 4
	local rings: { Frame } = {}
	local strokes: { UIStroke } = {}
	for i = 1, 2 do
		local ring = stripe(base, theme.light, 1)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.ZIndex = 5
		local stroke = Instance.new("UIStroke")
		stroke.Color = theme.light
		stroke.Thickness = 2.4
		stroke.Transparency = 1
		stroke.Parent = ring
		rings[i], strokes[i] = ring, stroke
	end

	local midpoint = canvas / 2
	local function point(radius: number, angle: number): Vector2
		return midpoint + Vector2.new(math.cos(angle) * radius * spread, math.sin(angle) * radius * 0.59)
	end

	return function(time: number, pulse: number)
		local spin = time * (if theme == sea then 2.05 else -1.7)
		for arm = 0, 1 do
			local last = point(5, spin + math.pi * arm)
			for j = 1, steps do
				local f = j / steps
				local radius = 5 + 291 * f ^ 1.1
				local nextPoint = point(radius, spin + math.pi * arm + 5.47 * f)
				local extent = nextPoint - last
				local center = (nextPoint + last) * 0.5
				local direction = math.deg(math.atan2(extent.Y, extent.X))
				local i = arm * steps + j
				local breadth = 16 + 29 * math.sin(f * math.pi) ^ 1.2
				broad[i].Position = UDim2.fromOffset(center.X, center.Y)
				broad[i].Size = UDim2.fromOffset(extent.Magnitude + breadth * 0.6, breadth)
				broad[i].Rotation = direction
				fine[i].Position = broad[i].Position
				fine[i].Size = UDim2.fromOffset(extent.Magnitude + 7, 6 + breadth * 0.26)
				fine[i].Rotation = direction
				if reef then
					local offset = Vector2.new(-extent.Y, extent.X).Unit * (9 + 21 * math.sin(f * math.pi))
					local filament = center + offset
					filaments[i].Position = UDim2.fromOffset(filament.X, filament.Y)
					filaments[i].Size = UDim2.fromOffset(extent.Magnitude + 9, 2.2 + 4 * (1 - f))
					filaments[i].Rotation = direction
				end
				last = nextPoint
			end
		end
		for i, star in specks do
			local f = (i * 0.38197 - time * 0.16) % 1
			local at = point(12 + 267 * f, i * 2.39996 + spin * 0.77 + 2.5 * f)
			local size = 2 + 2.5 * (1 - f) + i % 3
			star.Position = UDim2.fromOffset(at.X, at.Y)
			star.Size = UDim2.fromOffset(size, size)
		end
		core.Size = UDim2.fromOffset(29 + 42 * pulse + 3 * math.sin(time * 7), 19 + 25 * pulse)
		for i, ring in rings do
			local a = math.clamp((1 - pulse) * 1.2 - (i - 1) * 0.18, 0, 1)
			strokes[i].Transparency = if pulse > 0 and a > 0 then 0.21 + 0.79 * a else 1
			ring.Size = UDim2.fromOffset(32 + 556 * a * spread, 22 + 310 * a)
		end
	end
end

type BuildPart = (string, Vector3, Vector3, Color3, Enum.Material?, boolean?) -> Part

local function addReefStonework(model: Model, frame: CFrame, width: number, height: number, block: BuildPart)
	local rim = width / 2
	local sand, lightSand, teal, darkTeal = C(218, 172, 109), C(251, 226, 171), C(31, 153, 160), C(11, 80, 106)
	local seaLight, pink, peach = C(88, 245, 214), C(247, 99, 135), C(255, 164, 112)
	local function beam(
		name: string,
		a: Vector3,
		b: Vector3,
		thick: number,
		depth: number,
		color: Color3,
		material: Enum.Material?
	)
		local middle = (a + b) / 2
		local slab = block(name, V(thick, depth, (a - b).Magnitude + 0.07), middle, color, material, nil)
		slab.CFrame = frame * CFrame.lookAt(middle, b, Vector3.zAxis)
		if material == Enum.Material.Neon then
			slab.CastShadow = false
		end
	end

	for _, side in { -1, 1 } do
		local function at(inset: number, y: number, z: number): Vector3
			return V(side * (rim - inset), y, z)
		end
		block("ReefFooting", V(5.5, 0.53, 3.9), at(2.35, 0.265, 0.15), darkTeal, nil, true)
		block("LowerTerrace", V(4.8, 1.19, 3.36), at(2.02, 1.125, 0.18), sand, nil, true)
		block("UpperTerrace", V(3.9, 1.10, 2.8), at(1.53, 2.27, 0.20), lightSand, nil, true)
		block("Pier", V(2.52, height - 2.64, 2.25), at(0.78, (height + 2.64) / 2, 0.08), lightSand, nil, nil)
		block("PierInlay", V(1.38, height - 4.15, 0.31), at(0.77, (height + 2.5) / 2, 1.30), darkTeal, nil, nil)
		for index = 0, 3 do
			local y = 4.43 + index * 3.28
			block("GlazedPierTile", V(1.02, 2.86, 0.21), at(0.77, y, 1.53), teal, nil, nil)
			block("PierTileSeam", V(0.95, 0.14, 0.22), at(0.77, y + 1.27, 1.57), seaLight, Enum.Material.Neon, nil).CastShadow =
				false
		end
		for index, size in { 3.35, 4.35, 5.22 } do
			local y = height - 1.07 + (index - 1) * 0.63
			block(
				"SteppedCapital",
				V(size, 0.62, 2.48),
				at(1.42, y, 0.28),
				if index == 2 then teal else lightSand,
				nil,
				nil
			)
		end
		block("ReefCoping", V(6.35, 0.62, 2.29), at(3.07, height + 1.73, 0.06), sand, nil, true)

		local root = at(3.30, 1.62, 1.45)
		local crown = at(3.63, if side < 0 then 5.70 else 4.49, 1.60)
		local stem = if side < 0 then pink else peach
		beam("CoralStem", root, crown, 0.65, 0.63, stem)
		beam("CoralBranch", root:Lerp(crown, 0.39), at(4.81, crown.Y - 1.30, 1.52), 0.47, 0.50, stem)
		beam("CoralTip", at(4.81, crown.Y - 1.30, 1.52), at(4.89, crown.Y - 0.56, 1.54), 0.45, 0.46, stem)
		beam("CoralBranch", root:Lerp(crown, 0.59), at(2.66, crown.Y - 0.76, 1.46), 0.42, 0.45, stem)
		beam("CoralTip", at(2.66, crown.Y - 0.76, 1.46), at(2.61, crown.Y - 0.10, 1.44), 0.39, 0.41, stem)
		beam("CoralSprout", at(4.24, 1.04, 1.76), at(4.68, 2.72, 1.79), 0.43, 0.45, if side < 0 then peach else pink)
		for _, tipAt in { crown, at(4.89, crown.Y - 0.56, 1.54), at(2.61, crown.Y - 0.10, 1.44) } do
			local tip = block("CoralBud", V(0.57, 0.69, 0.57), tipAt, stem:Lerp(lightSand, 0.31), nil, nil)
			tip.Shape = Enum.PartType.Ball
		end

		local wave = {
			at(1.1, height + 1.91, 0.72),
			at(7.5, height + 2.82, 0.75),
			at(13.4, height + 2.50, 0.78),
			at(18.6, height + 1.74, 0.82),
			at(rim - 8.1, height + 1.63, 0.84),
		}
		for index = 2, #wave do
			beam("WaveCrown", wave[index - 1], wave[index], 0.69, 1.54, teal)
			local offset = V(0, 0.43, 0.12)
			beam("FoamEdge", wave[index - 1] + offset, wave[index] + offset, 0.21, 0.52, lightSand)
		end
	end

	block("ShellMount", V(8.05, 0.75, 2.6), V(0, height + 1.93, 0.38), darkTeal, nil, nil)
	local origin = V(0, height + 2.28, 0.56)
	for blade = -3, 3 do
		local angle = math.rad(blade * 16)
		local direction = V(math.sin(angle), math.cos(angle), 0)
		local length = 4.41 - math.abs(blade) * 0.27
		local color = if blade % 2 == 0 then lightSand else sand
		beam("ShellRib", origin + direction * 0.37, origin + direction * length, 1.02, 0.84, color)
		local tip = block("ShellCrown", V(0.93, 0.93, 0.89), origin + direction * length, color, nil, nil)
		tip.Shape = Enum.PartType.Ball
	end
	local pearl = BallVisuals.create("Smooth", 2.69, 1)
	pearl.Name = "PearlFootballCrest"
	local pearlSize = pearl:GetExtentsSize()
	pearl:ScaleTo(pearl:GetScale() * 1.95 / math.max(pearlSize.X, pearlSize.Y, pearlSize.Z))
	pearl:PivotTo(frame * CFrame.new(0, height + 3.75, 1.38) * CFrame.Angles(0.17, -0.21, 0.14))
	pearl.Parent = model
end

local Gate = {}

export type Handle = { model: Model, update: (number, number) -> (), width: number, height: number }

function Gate.build(parent: Instance, frame: CFrame, ocean: boolean, openingWidth: number?): Handle
	local theme = if ocean then sea else city
	local wide = openingWidth ~= nil
	local width, height = openingWidth or theme.width, if wide then 17 else theme.height
	local netDepth = if wide then 7.2 elseif ocean then 4.8 else 3.0
	local model = Instance.new("Model")
	model.Name = theme.key .. "PortalReference"

	local function block(
		name: string,
		size: Vector3,
		at: Vector3,
		color: Color3,
		material: Enum.Material?,
		studs: boolean?
	): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame = name, size, frame * CFrame.new(at)
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		if studs then
			part.MaterialVariant = "HDStuds_SmoothPlastic_3p6"
		end
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part.Parent = model
		return part
	end

	for _, side in { -1, 1 } do
		local x = side * (width / 2 + 0.8)
		block("Footing", V(2.5, 0.72, 2.8), V(x, 0.36, 0), theme.trim, nil, true)
		block("Post", V(1.6, height + 0.8, 1.78), V(x, 0.55 + height / 2, 0), theme.frame)
		block("PostBaseCuff", V(1.88, 1.12, 1.95), V(x, 1.14, 0), theme.edge, nil, true)
		block("PostTopCuff", V(1.91, 1.2, 1.95), V(x, height - 0.37, 0), theme.trim, nil, true)
		for i = 1, 2 do
			block("ClubStripe", V(1.62, 0.20, 1.83), V(x, height * 0.67 - i * 0.34, 0), theme.edge)
		end
		block(
			"InnerLight",
			V(0.13, height, 0.18),
			V(side * (width / 2 - 0.065), height / 2, 0.71),
			theme.ribbon,
			Enum.Material.Neon
		).CastShadow =
			false

		local netX, depth = side * (width / 2 + 0.19), netDepth
		block("NetRearPost", V(0.25, height, 0.25), V(netX, height / 2, -depth), theme.trim)
		block("NetStay", V(0.23, 0.23, depth), V(netX, height, -depth / 2), theme.frame)
		for y = 1, math.floor(height) do
			block("SideNetWeft", V(0.065, 0.065, depth), V(netX, y, -depth / 2), theme.frame).CastShadow = false
		end
		for step = 1, math.floor(depth * 1.25) do
			block("SideNetWarp", V(0.065, height, 0.065), V(netX, height / 2, -step * 0.8), theme.frame).CastShadow =
				false
		end
	end
	if wide then
		local netColor = C(221, 242, 245)
		for y = 1, height do
			block("RearNetWeft", V(width, 0.055, 0.055), V(0, y, -netDepth), netColor).CastShadow = false
		end
		for row = 1, math.floor(width / 1.25) do
			local x = -width / 2 + row * 1.25
			block("RearNetWarp", V(0.054, height, 0.054), V(x, height / 2, -netDepth), netColor).CastShadow = false
			block("RoofNetWarp", V(0.054, 0.054, netDepth), V(x, height, -netDepth / 2), netColor).CastShadow = false
		end
		for row = 1, math.floor(netDepth / 1.25) do
			block("RoofNetWeft", V(width, 0.055, 0.055), V(0, height, -row * 1.25), netColor).CastShadow = false
		end
	end
	block("Crossbar", V(width + 3.42, 1.45, 1.92), V(0, height + 0.69, 0), theme.frame)
	block("CrossbarCrown", V(width + 1.6, 0.34, 1.94), V(0, height + 1.51, 0), theme.trim)
	block("CrossbarLight", V(width, 0.13, 0.18), V(0, height - 0.06, 0.71), theme.ribbon, Enum.Material.Neon).CastShadow =
		false
	block("GoalLine", V(width, 0.045, 0.36), V(0, 0.03, 0.58), theme.ribbon, Enum.Material.Neon).CastShadow = false

	local plate = block(
		"DestinationPlate",
		V(if wide then 17.8 else width * 0.61, 1.27, 0.29),
		V(0, height + 0.74, 1.04),
		theme.trim
	)
	local sign = surface(plate)
	sign.CanvasSize = Vector2.new(if wide then math.round(90 * plate.Size.X / plate.Size.Y) else 720, 90)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.95, 0.85)
	label.Position = UDim2.fromScale(0.025, 0.075)
	label.Font = Enum.Font.GothamBlack
	label.Text = theme.title
	label.TextColor3 = C(244, 253, 255)
	label.TextScaled = true
	label.Parent = sign

	if wide and ocean then
		addReefStonework(model, frame, width, height, block)
	else
		local seal = block("Crest", V(1.5, 1.44, 0.38), V(0, height + 2.05, 0.36), theme.trim)
		local crest = surface(seal)
		crest.CanvasSize = Vector2.new(96, 96)
		local emblem = Instance.new("ImageLabel")
		emblem.BackgroundTransparency = 1
		emblem.Size = UDim2.fromScale(0.64, 0.64)
		emblem.Position = UDim2.fromScale(0.18, 0.18)
		emblem.Image = "rbxasset://textures/particles/sparkles_main.dds"
		emblem.ImageColor3 = theme.light
		emblem.Parent = crest
	end

	local curtain = block("VortexSurface", V(width - 0.13, height - 0.06, 0.10), V(0, height / 2, 0.58), theme.dark)
	curtain.CastShadow = false
	if wide then
		curtain.Transparency = 0.82
	end
	local light = Instance.new("PointLight")
	light.Color = theme.ribbon
	light.Brightness = 0.65
	light.Range = if ocean then 25 else 16
	light.Parent = curtain

	local render = vortex(curtain, theme, wide)
	render(0, 0)
	model.Parent = parent
	return {
		model = model,
		update = function(time, pulse)
			render(time, pulse)
			light.Brightness = 0.65 + pulse * 2
		end,
		width = width,
		height = height,
	}
end

return Gate
