--!strict
-- A flat backdrop and one lightweight viewport for the pedestals.
local React = require(game.ReplicatedStorage.Packages.React)
local e = React.createElement
local C = Color3.fromRGB
local FOV = 38
local TAN = math.tan(math.rad(FOV / 2))
local PITCH = math.rad(8)
local GOLD = C(255, 185, 75)
local MINT = C(103, 216, 223)
local BRIGHT = C(255, 246, 222)
local GLOW = "rbxasset://textures/particles/smoke_main.dds"

local Scenery = { SkyTop = C(13, 22, 43), OceanTop = C(14, 44, 69) }
export type Spot = { x: number, y: number, size: number }
export type Light = {
	color: (number) -> Color3,
	tier: (number) -> number,
	flare: (number) -> number,
	epic: (number) -> number,
}
type Props = {
	At: ((number) -> any) -> any,
	Now: () -> number,
	Subscribe: ((number) -> ()) -> () -> (),
	PreviewTime: number?,
	Width: number,
	Height: number,
	Spots: { Spot },
	Ocean: boolean,
	Lights: { Light }?,
}

local function ringPart(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	z: number,
	r: number,
	thick: number,
	color: Color3
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(thick, r * 2, r * 2)
	part.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.pi / 2)
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

local function Pedestals(p: Props)
	local ref = React.useRef(nil :: ViewportFrame?)
	local sample = React.useRef(nil :: ((number) -> ())?)
	local live = React.useRef(p)
	live.current = p
	local key = {}
	for _, spot in p.Spots do
		table.insert(key, string.format("%d,%d,%d", spot.x, spot.y, spot.size))
	end
	React.useLayoutEffect(function()
		local viewport = assert(ref.current)
		local model = Instance.new("Model")
		model.Name = "HatchPedestals"
		local camera = Instance.new("Camera")
		camera.FieldOfView = FOV
		local w, h = p.Width, p.Height
		local first = p.Spots[1]
		local target = if first then first.y else h * 0.72
		local eyeHeight = 6.2
		local below = PITCH + math.atan((target / h - 0.5) * 2 * TAN)
		local eye = CFrame.new(0, eyeHeight, eyeHeight / math.tan(math.max(below, math.rad(4))))
			* CFrame.Angles(-PITCH, 0, 0)
		camera.CFrame = eye
		camera.Parent = viewport
		viewport.CurrentCamera = camera
		local rims: { Part } = {}
		local base = if p.Ocean then MINT else GOLD
		for i, spot in p.Spots do
			local ray =
				eye:VectorToWorldSpace(Vector3.new((2 * spot.x / w - 1) * TAN * w / h, (1 - 2 * spot.y / h) * TAN, -1))
			if ray.Y < -0.001 then
				local point = eye.Position - ray * (eye.Position.Y / ray.Y)
				local depth = (point - eye.Position):Dot(eye.LookVector)
				local radius = spot.size * 0.375 * 2 * depth * TAN / h
				local x, z = point.X, point.Z
				ringPart(model, "Base", x, -0.22, z, radius, 0.38, C(27, 43, 74))
				ringPart(model, "Trim", x, -0.145, z, radius * 1.009, 0.048, base):SetAttribute("HatchTrim", true)
				local rim = ringPart(model, "HatchPedestalRim", x, -0.028, z, radius * 0.93, 0.051, base)
				rim.Material = Enum.Material.Neon
				rims[i] = rim
				ringPart(model, "Top", x, -0.013, z, radius * 0.902, 0.024, C(9, 17, 36))
				ringPart(model, "InnerRim", x, 0.002, z, radius * 0.744, 0.020, C(50, 73, 104))
				ringPart(model, "Inset", x, 0.020, z, radius * 0.726, 0.018, C(19, 29, 56))
			end
		end
		model.Parent = viewport
		local function update(t: number)
			local lights = live.current.Lights
			if not lights then
				return
			end
			for i, rim in rims do
				local light = lights[i]
				local tier, flare = light.tier(t), light.flare(t)
				local color = if tier == 1 then base else light.color(t)
				rim.Color = color:Lerp(BRIGHT, flare * 0.46)
			end
		end
		update(p.Now())
		sample.current = update
		local disconnect = if p.Lights then p.Subscribe(update) else nil
		return function()
			sample.current = nil
			if disconnect then
				disconnect()
			end
			camera:Destroy()
			model:Destroy()
		end
	end, { p.Width, p.Height, p.Ocean, p.Lights ~= nil, table.concat(key, ";") } :: { any })
	React.useLayoutEffect(function()
		if p.PreviewTime ~= nil and sample.current then
			sample.current(p.PreviewTime)
		end
	end, { p.PreviewTime })
	return e("ViewportFrame", {
		Name = "HatchPedestalView",
		ref = ref,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = C(166, 189, 230),
		LightColor = if p.Ocean then C(180, 231, 255) else C(235, 220, 255),
		LightDirection = Vector3.new(-0.6, -1, -0.5),
		ZIndex = 7,
	})
end

local function bar(a: Vector2, b: Vector2, thick: number, color: Color3, fade: number, z: number, extra: any?)
	local center, delta = (a + b) * 0.5, b - a
	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(center.X, center.Y),
		Size = UDim2.fromOffset(delta.Magnitude, thick),
		Rotation = math.deg(math.atan2(delta.Y, delta.X)),
		BackgroundColor3 = color,
		BackgroundTransparency = fade,
		BorderSizePixel = 0,
		ZIndex = z,
	}, extra)
end

local function stadium(children: { [string]: any }, w: number, h: number)
	local horizon = h * 0.54
	for row = 1, 4 do
		local base = h * (0.17 + row * 0.075)
		for col = 1, 12 do
			local a, b = (col - 1) / 12, col / 12
			local function point(u: number): Vector2
				return Vector2.new(w * (u * 1.2 - 0.10), base + h * 0.075 * (1 - (2 * u - 1) ^ 2))
			end
			children["Rail" .. row .. "_" .. col] = bar(point(a), point(b), 2 + row, C(76, 99, 145), 0.72, 2)
		end
	end
	for i = -3, 3 do
		children["Field" .. i] = bar(
			Vector2.new(w * (0.5 + 0.077 * i), horizon),
			Vector2.new(w * (0.5 + 0.28 * i), h * 1.22),
			2,
			C(104, 183, 183),
			0.77,
			3
		)
	end
	for _, side in { -1, 1 } do
		local x, y = w * (0.5 + 0.355 * side), h * 0.195
		local light = {}
		for j = 1, 8 do
			light["Bulb" .. j] = e("Frame", {
				Size = UDim2.fromOffset(7, 6),
				Position = UDim2.fromOffset(8 + (j - 1) * 10, if j % 2 == 0 then 9 else 10),
				BackgroundColor3 = C(164, 184, 243),
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
			})
		end
		children["Floodlight" .. side] = e("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(95, 23),
			BackgroundColor3 = C(28, 45, 79),
			BorderSizePixel = 0,
			Rotation = side * 8,
			ZIndex = 4,
		}, light)
	end
end

local function depths(children: { [string]: any }, w: number, h: number)
	for i = 1, 10 do
		local start = w * ((i - 1) / 9 - 0.13)
		children["Caustic" .. i] = bar(
			Vector2.new(start, -h * 0.19),
			Vector2.new(start + h * 0.64, h * (0.44 + i % 3 * 0.11)),
			12 + i % 5 * 7,
			C(120, 234, 250),
			0.78,
			2,
			{ Fade = e("UIGradient", { Transparency = NumberSequence.new(0.08, 1) }) }
		)
	end
	for i = 1, 10 do
		local side = if i % 2 == 0 then 1 else -1
		children["Reef" .. i] = e("Frame", {
			Position = UDim2.fromOffset(w * (0.5 + side * (0.25 + i % 5 * 0.060)), h * (0.69 + i % 4 * 0.053)),
			Rotation = side * (20 + i % 3 * 7),
			Size = UDim2.fromOffset(w * (0.12 + i % 4 * 0.02), h * 0.25),
			BackgroundColor3 = C(7 + i % 4 * 2, 32 + i % 4 * 4, 46 + i % 4 * 6),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { Shape = e("UICorner", { CornerRadius = UDim.new(0.36, 0) }) })
	end
end

function Scenery.View(p: Props)
	local at, w, h = p.At, p.Width, p.Height
	local ocean = p.Ocean
	local children: { [string]: any } = {
		Sky = e("Frame", {
			Name = if ocean then "HatchOceanBackdrop" else "HatchStadiumBackdrop",
			Position = UDim2.fromOffset(-w * 0.16, -h * 0.19),
			Size = UDim2.fromOffset(w * 1.32, h * 1.38),
			BackgroundColor3 = C(255, 255, 255),
			BorderSizePixel = 0,
			ZIndex = 1,
		}, {
			Gradient = e("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, if ocean then C(36, 93, 123) else Scenery.SkyTop),
					ColorSequenceKeypoint.new(0.5, if ocean then C(21, 58, 77) else C(23, 43, 76)),
					ColorSequenceKeypoint.new(0.63, if ocean then C(12, 38, 56) else C(15, 47, 58)),
					ColorSequenceKeypoint.new(1, if ocean then C(6, 20, 31) else C(8, 18, 33)),
				}),
			}),
		}),
		Podium = e(Pedestals, p),
	}
	if ocean then
		depths(children, w, h)
	else
		stadium(children, w, h)
	end
	local lights = p.Lights
	if lights then
		children.Dim = e("Frame", {
			Name = "HatchEpicDim",
			Position = UDim2.fromOffset(-w * 0.17, -h * 0.2),
			Size = UDim2.fromOffset(w * 1.34, h * 1.4),
			BackgroundColor3 = if ocean then C(6, 8, 26) else C(6, 9, 21),
			BackgroundTransparency = at(function(t)
				local mood = 0
				for _, light in lights do
					mood = math.max(mood, light.epic(t))
				end
				return 1 - 0.62 * mood
			end),
			BorderSizePixel = 0,
			ZIndex = 5,
		})
		for i, spot in p.Spots do
			local light = lights[i]
			children["StageLight" .. i] = e("ImageLabel", {
				Name = "HatchSkyWash",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(spot.x, spot.y - spot.size * 0.47),
				Size = UDim2.fromOffset(spot.size * 2.25, spot.size * 1.75),
				Image = GLOW,
				ImageColor3 = at(function(t)
					local color = light.color(t)
					return if ocean and light.epic(t) > 0.10 then color:Lerp(C(132, 105, 249), 0.86) else color
				end),
				ImageTransparency = at(function(t)
					return 1 - math.max(light.epic(t) * 0.20, light.flare(t) * 0.30)
				end),
				ZIndex = 6,
			})
		end
	end
	return e("Frame", {
		Name = "HatchScenery",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, children)
end

return Scenery
