--!strict
-- The sculpted goal is each lane's focal point. These layers live on its footing.
local Ambience = {}
local C, V = Color3.fromRGB, Vector3.new
local TAU = math.pi * 2
local SIDES = { -1, 1 }
local BUBBLE = "rbxassetid://14425843511"
local MOTE = "rbxassetid://9997556038"
local SPARK = "rbxassetid://4963436775"
local SMOKE = "rbxassetid://16669188960"
local WATER = "rbxassetid://12781828706"

type Air = {
	name: string,
	at: Vector3,
	texture: string,
	color: Color3,
	rate: number,
	life: number,
	size: number,
	speed: number,
	flow: Vector3?,
	density: number?,
	light: number?,
	period: number?,
	phase: number?,
	flare: boolean?,
}
type Animated = (number) -> ()
type Pulse = { emitter: ParticleEmitter, rate: number, period: number, phase: number }
export type State = {
	origin: CFrame,
	deck: BasePart,
	anchors: { Attachment },
	emitters: { ParticleEmitter },
	ribbons: { Beam },
	lights: { PointLight },
	pulses: { Pulse },
	motion: { Animated },
	cores: { BasePart },
	railGlow: BasePart?,
}

local function anchor(state: State, name: string, at: Vector3): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Name = "Lane" .. name
	attachment.CFrame = state.deck.CFrame:ToObjectSpace(state.origin * CFrame.new(at))
	attachment.Parent = state.deck
	table.insert(state.anchors, attachment)
	return attachment
end

local function air(state: State, spec: Air)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name, emitter.Texture, emitter.Enabled = spec.name, spec.texture, false
	emitter.Color = ColorSequence.new(spec.color, spec.color:Lerp(C(229, 248, 255), 0.26))
	emitter.Rate = spec.rate
	emitter.Lifetime = NumberRange.new(spec.life * 0.78, spec.life)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Speed = NumberRange.new(spec.speed * 0.56, spec.speed)
	emitter.SpreadAngle = if spec.texture == SMOKE then Vector2.new(9, 9) else Vector2.new(21, 21)
	emitter.Acceleration = spec.flow or Vector3.zero
	emitter.Drag = if spec.texture == SMOKE then 0.55 else 0.19
	emitter.Rotation = NumberRange.new(-16, 16)
	emitter.RotSpeed = NumberRange.new(-26, 19)
	emitter.LightEmission, emitter.LightInfluence = spec.light or 0.12, 0.15
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, spec.size * 0.44),
		NumberSequenceKeypoint.new(0.35, spec.size * 0.80, spec.size * 0.15),
		NumberSequenceKeypoint.new(1, if spec.flare then spec.size * 1.30 else spec.size * 0.62),
	})
	local density = spec.density or 0.28
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.96),
		NumberSequenceKeypoint.new(0.23, density),
		NumberSequenceKeypoint.new(0.58, math.min(0.94, density + 0.12)),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = anchor(state, spec.name, spec.at)
	table.insert(state.emitters, emitter)
	if spec.period then
		table.insert(state.pulses, {
			emitter = emitter,
			rate = spec.rate,
			period = spec.period,
			phase = spec.phase or 0,
		})
	end
end

local function light(
	state: State,
	name: string,
	at: Vector3,
	color: Color3,
	power: number,
	range: number,
	phase: number
)
	local source = Instance.new("PointLight")
	source.Name, source.Color, source.Brightness = name, color, power
	source.Enabled, source.Shadows, source.Range = false, false, range
	source.Parent = anchor(state, name, at)
	table.insert(state.lights, source)
	table.insert(state.motion, function(t)
		source.Brightness = power * (0.78 + 0.16 * math.sin(t * 1.83 + phase) + 0.06 * math.sin(t * 3.9))
	end)
end

local function ribbon(
	state: State,
	name: string,
	at: Vector3,
	radius: number,
	sweep: number,
	tilt: CFrame,
	phase: number,
	speed: number,
	color: Color3,
	width: number,
	alpha: number
)
	local a = anchor(state, name .. "Tail", at)
	local b = anchor(state, name .. "Head", at)
	local beam = Instance.new("Beam")
	beam.Name, beam.Attachment0, beam.Attachment1 = name, a, b
	beam.Enabled, beam.FaceCamera, beam.Segments = false, true, 14
	beam.Width0, beam.Width1 = width * 0.38, width
	beam.Texture, beam.TextureLength, beam.TextureSpeed = WATER, 2.4, speed
	beam.Color = ColorSequence.new(color, color:Lerp(C(177, 245, 239), 0.38))
	beam.LightEmission, beam.LightInfluence = 0.15, 0.12
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.29, alpha + 0.17),
		NumberSequenceKeypoint.new(0.70, alpha),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam.CurveSize0 = 4 / 3 * radius * math.tan(sweep / 4)
	beam.CurveSize1 = beam.CurveSize0
	beam.Parent = a
	table.insert(state.ribbons, beam)
	local basis = state.deck.CFrame:ToObjectSpace(state.origin * CFrame.new(at) * tilt)
	local function pose(angle: number): CFrame
		local c, s = math.cos(angle), math.sin(angle)
		return basis * CFrame.fromMatrix(V(c, 0, s) * radius, V(-s, 0, c), Vector3.yAxis)
	end
	table.insert(state.motion, function(t)
		local angle = t * speed + phase
		a.CFrame, b.CFrame = pose(angle), pose(angle + sweep)
	end)
end

local function reef(state: State)
	for _, s in SIDES do
		air(state, {
			name = if s == -1 then "PeachReefBubbles" else "LagoonReefBubbles",
			at = V(s * 3.66, 0.83, 0.27),
			texture = BUBBLE,
			color = if s == -1 then C(241, 150, 114) else C(73, 176, 173),
			rate = 2.6,
			life = 2.1,
			size = 0.34,
			speed = 0.91,
			flow = V(s * 0.13, 0.10, 0.09),
			density = 0.17,
			period = 4.4,
			phase = s * 0.7,
		})
	end
	ribbon(
		state,
		"ReefTide",
		V(-1.36, 4.12, 0.05),
		1.12,
		2.45,
		CFrame.Angles(0.61, 0.22, -0.22),
		0.5,
		0.41,
		C(77, 188, 184),
		0.26,
		0.25
	)
end

local function kelp(state: State)
	for _, s in SIDES do
		local height = if s < 0 then 4.36 else 3.78
		ribbon(
			state,
			"KelpCurrent",
			V(s * 2.64, height, 0.79),
			0.90,
			2.6,
			CFrame.Angles(0.90, s * 0.26, 0.29),
			s * 1.5,
			0.54,
			C(94, 151, 65),
			0.29,
			0.27
		)
		air(state, {
			name = "KelpPollen",
			at = V(s * 3.18, 2.6, 0.41),
			texture = MOTE,
			color = C(196, 158, 53),
			rate = 1.85,
			life = 2.00,
			size = 0.17,
			speed = 0.55,
			flow = V(-s * 0.77, 0.21, 0.09),
			density = 0.22,
			period = 5.2,
			phase = s,
		})
	end
end

local function fleet(state: State)
	for _, s in SIDES do
		local mount = V(s * 3.22, 4.65, 0.07)
		light(state, "LanternFlame", mount, C(255, 158, 76), 0.87, 4.4, s * 1.4)
		air(state, {
			name = "LanternGlints",
			at = mount + V(0, 0.26, -0.21),
			texture = SPARK,
			color = C(228, 145, 52),
			rate = 2.25,
			life = 1.72,
			size = 0.23,
			speed = 0.47,
			flow = V(-s * 0.14, 0.27, 0),
			density = 0.21,
			light = 0.24,
			period = 3.7,
			phase = s,
		})
	end
end

local function city(state: State)
	for _, s in SIDES do
		local y = 4.25 + 0.40 * s
		ribbon(
			state,
			"JadeFrieze",
			V(s * 1.40, y, 0.18),
			1.10,
			2.35,
			CFrame.Angles(math.pi * 0.43, 0, 0.11),
			s,
			0.57,
			C(18, 151, 127),
			0.21,
			0.29
		)
	end
	local gem = V(0, 4.81, -0.35)
	light(state, "JadeGlow", gem, C(72, 218, 180), 0.48, 3.8, 0)
	air(state, {
		name = "JadeDust",
		at = gem,
		texture = SPARK,
		color = C(53, 211, 170),
		rate = 1.85,
		life = 1.65,
		size = 0.25,
		speed = 0.48,
		flow = V(0.10, 0.07, 0),
		density = 0.23,
		period = 3.8,
	})
end

local function canyon(state: State)
	for _, s in SIDES do
		local at = V(s * 3.33, 3.68, 0.15)
		light(state, "CanyonBioluminescence", at, C(165, 92, 250), 0.52, 4.0, s * 1.4)
		air(state, {
			name = "JellySpores",
			at = at,
			texture = MOTE,
			color = C(174, 85, 235),
			rate = 3.15,
			life = 1.94,
			size = 0.24,
			speed = 0.67,
			flow = V(s * 0.18, 0.16, 0.12),
			density = 0.16,
			period = 4.6,
			phase = s * 1.1,
		})
	end
	ribbon(
		state,
		"JellyBellWave",
		V(0, 5.94, 0.68),
		1.51,
		2.70,
		CFrame.Angles(0.12, 0, -0.13),
		0.2,
		0.74,
		C(179, 100, 242),
		0.32,
		0.23
	)
	ribbon(
		state,
		"JellyOutflow",
		V(0, 5.79, 0.45),
		1.78,
		2.06,
		CFrame.Angles(0.57, 0.17, 0.25),
		2.6,
		-0.83,
		C(111, 63, 227),
		0.22,
		0.28
	)
end

local function vents(state: State)
	local throats = { V(-2.87, 5.36, 1.35), V(0.13, 7.23, 1.66), V(2.87, 4.81, 1.42) }
	for i, at in throats do
		local phase = i * 1.75
		local drift = V(0.37, 0.23, 0.14)
		air(state, {
			name = "MineralPlume",
			at = at,
			texture = SMOKE,
			color = C(88, 63, 117),
			rate = 2.3,
			life = 1.88,
			size = 1.18,
			speed = 1.17,
			flow = drift,
			density = 0.50,
			light = 0,
			period = 5.1,
			phase = phase,
			flare = true,
		})
		air(state, {
			name = "VentSparks",
			at = at - V(0, 0.11, 0.30),
			texture = SPARK,
			color = C(255, 145, 48),
			rate = 3.15,
			life = 1.60,
			size = 0.31,
			speed = 1.97,
			flow = drift,
			density = 0.23,
			light = 0.28,
			period = 5.1,
			phase = phase,
		})
		ribbon(
			state,
			"VentHeatCurl",
			at + V(0, 0.22, 0),
			if i == 2 then 0.75 else 0.53,
			2.04,
			CFrame.Angles(0.27, 0.18, 0.13),
			phase,
			1.13,
			C(255, 130, 45),
			0.16,
			0.32
		)
	end
	light(state, "VentAmberHeat", throats[2], C(255, 134, 54), 0.60, 4.0, 0.2)
end

local function grotto(state: State)
	local pearl = V(0, 4.62, 0.49)
	ribbon(
		state,
		"PearlWaterArc",
		pearl,
		1.65,
		3.70,
		CFrame.Angles(0.39, 0, -0.36),
		0,
		0.72,
		C(54, 185, 183),
		0.39,
		0.17
	)
	ribbon(
		state,
		"PearlCountercurrent",
		pearl + V(0, 0.10, 0),
		2.20,
		2.76,
		CFrame.Angles(-0.49, 0, 0.39),
		math.pi,
		-0.59,
		C(60, 151, 190),
		0.25,
		0.24
	)
	light(state, "PearlReflectedLight", pearl - V(0, 0.40, 0.79), C(255, 199, 110), 0.46, 4.3, 0.32)
	for _, s in SIDES do
		air(state, {
			name = "PearlGlints",
			at = pearl + V(s * 1.15, 0.10, -0.22),
			texture = SPARK,
			color = C(237, 177, 86),
			rate = 2.65,
			life = 1.90,
			size = 0.32,
			speed = 0.66,
			flow = V(s * 0.24, 0.03, 0.0),
			density = 0.17,
			light = 0.27,
			period = 4.5,
			phase = s * 1.4,
		})
	end
end

local RAILS = {
	{ name = "ReefRipple", color = C(255, 129, 124), speed = 3.5, length = 2.25, width = 0.13 },
	{ name = "AmberFrond", color = C(203, 218, 91), speed = 3.1, length = 3.1, width = 0.16 },
	{ name = "BrassLanternSweep", color = C(255, 162, 74), speed = 2.65, length = 2.6, width = 0.15 },
	{ name = "JadeRunes", color = C(41, 237, 177), speed = 4.1, length = 3.45, width = 0.20 },
	{ name = "JellyPulse", color = C(204, 97, 255), speed = 4.8, length = 4.0, width = 0.24 },
	{ name = "MoltenRush", color = C(255, 106, 34), speed = 5.8, length = 3.5, width = 0.24 },
	{ name = "PearlCurrent", color = C(71, 234, 213), speed = 4.6, length = 4.9, width = 0.28 },
}
local RAIL_WAVE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.35, 0.51),
	NumberSequenceKeypoint.new(0.74, 0.13),
	NumberSequenceKeypoint.new(1, 1),
})

local function railLighting(state: State, lane: Model, tier: number)
	local style = RAILS[tier]
	local length, scale = lane:GetAttribute("RailLength"), lane:GetAttribute("ReferenceScale")
	local detail = lane:FindFirstChild("ReferenceDecoration")
	local glass = detail and detail:FindFirstChild("RailGlow")
	if
		not style
		or typeof(length) ~= "number"
		or typeof(scale) ~= "Vector3"
		or not glass
		or not glass:IsA("BasePart")
	then
		return
	end
	state.railGlow = glass
	local frame = state.deck.CFrame:ToObjectSpace(lane:GetPivot())
	local usable = length - 2
	for _, s in SIDES do
		local a = anchor(state, style.name .. "Tail", Vector3.zero)
		local b = anchor(state, style.name .. "Head", Vector3.zero)
		local beam = Instance.new("Beam")
		beam.Name, beam.Attachment0, beam.Attachment1 = style.name, a, b
		beam.Enabled, beam.FaceCamera, beam.Segments = false, true, 6
		beam.Color = ColorSequence.new(style.color:Lerp(C(14, 53, 63), 0.24), style.color)
		beam.Width0, beam.Width1 = style.width * 0.5, style.width
		beam.LightEmission, beam.LightInfluence = 0.21, 0.08
		beam.Transparency = RAIL_WAVE
		beam.Parent = a
		table.insert(state.ribbons, beam)
		local pool: PointLight? = nil
		if tier >= 4 and s == 1 then
			local reflection = Instance.new("PointLight")
			reflection.Name = "TravelingRailReflection"
			reflection.Color, reflection.Range, reflection.Brightness = style.color, 4, 0.55
			reflection.Enabled, reflection.Shadows, reflection.Parent = false, false, b
			table.insert(state.lights, reflection)
			pool = reflection
		end
		table.insert(state.motion, function(time)
			local offset = if s == 1 then usable * 0.50 else 0
			local progress = (time * style.speed + offset + tier * 0.63) % (usable + style.length)
			local tail = math.clamp(progress - style.length, 0, usable)
			local head = math.min(progress, usable)
			local direction = if tier == 5 and s == -1 then -1 else 1
			local x = s * 3.75 * scale.X
			local y = 0.77 * scale.Y
			a.CFrame = frame * CFrame.new(x, y, (tail - usable / 2) * direction)
			b.CFrame = frame * CFrame.new(x, y + 0.067, (head - usable / 2) * direction)
			if pool then
				pool.Brightness = 0.16 + math.min((head - tail) / style.length, 1) * 0.45
			end
		end)
	end
	table.insert(state.motion, function(time)
		glass.Transparency = 0.19 + 0.22 * (0.5 + 0.5 * math.sin(time * (1.11 + tier * 0.18)))
	end)
end

local builds = { reef, kelp, fleet, city, canyon, vents, grotto }

-- A small effect at the approach and a richer pair near the goal. The core itself
-- marks the origin so the particle layers follow the model if the lane is moved.
local ORNAMENT_FX = {
	{ name = "CoralFizz", texture = BUBBLE, color = C(255, 115, 156), size = 0.37, lift = 1.0, period = 3.6 },
	{
		name = "KelpPollen",
		texture = MOTE,
		color = C(239, 211, 86),
		size = 0.31,
		lift = 0.58,
		period = 4.4,
		arc = 0.66,
	},
	{ name = "BrassReflections", texture = SPARK, color = C(255, 171, 75), size = 0.32, lift = 0.33, period = 2.8 },
	{
		name = "JadeWisps",
		texture = SPARK,
		color = C(42, 217, 153),
		size = 0.35,
		lift = 0.64,
		period = 3.7,
		arc = 0.56,
	},
	{
		name = "JellyPhosphor",
		texture = MOTE,
		color = C(192, 106, 250),
		size = 0.42,
		lift = 0.42,
		period = 4.8,
		arc = 0.74,
	},
	{ name = "BasaltEmbers", texture = SPARK, color = C(255, 112, 62), size = 0.38, lift = 1.64, period = 2.9 },
	{
		name = "PearlPrisms",
		texture = SPARK,
		color = C(54, 222, 195),
		size = 0.42,
		lift = 0.76,
		period = 4.1,
		arc = 0.84,
	},
}

local function ornamentLighting(state: State, lane: Model, tier: number)
	local ornaments = lane:FindFirstChild("LaneOrnaments")
	if not ornaments then
		return
	end
	local spec = ORNAMENT_FX[tier]
	for _, ornament in ornaments:GetChildren() do
		local core = ornament:FindFirstChild("AccentCore")
		if not core or not core:IsA("BasePart") then
			continue
		end
		table.insert(state.cores, core)
		local name = ornament.Name
		if name == "EntryLeft" then
			continue
		end
		local entry = name == "EntryRight"
		local left = name == "GoalLeft"
		local at = state.origin:PointToObjectSpace(core.Position)
		local phase = if left then 2.1 else 0
		air(state, {
			name = spec.name .. name,
			at = at + V(0, 0.09, -0.07),
			texture = spec.texture,
			color = spec.color,
			rate = if entry then 2.0 else 4.0,
			life = if tier == 6 then 1.26 else 2.0,
			size = spec.size * (if entry then 0.72 else 1),
			speed = spec.lift,
			flow = state.origin:VectorToWorldSpace(V(if left then -0.20 else 0.20, 0.20, -0.20)),
			density = 0.14,
			light = 0.32,
			period = spec.period,
			phase = phase,
		})
		if left then
			light(state, spec.name .. "Bounce", at + V(0, 0.1, -0.1), spec.color, 0.52, 2.7, phase)
			if spec.arc then
				ribbon(
					state,
					spec.name .. "Current",
					at + V(0, 0.20, -0.08),
					spec.arc,
					2.95,
					CFrame.Angles(0.50, 0, 0.38),
					phase,
					if tier == 5 then -0.96 else 0.82,
					spec.color,
					if tier >= 5 then 0.22 else 0.17,
					0.21
				)
			end
		end
	end
end

function Ambience.create(lane: Model, scenery: Model, tier: number): State?
	local deck = scenery.PrimaryPart
	local build = builds[tier]
	if not deck or not build then
		return nil
	end
	local state: State = {
		origin = scenery:GetPivot(),
		deck = deck,
		anchors = {},
		emitters = {},
		ribbons = {},
		lights = {},
		pulses = {},
		motion = {},
		cores = {},
	}
	build(state)
	railLighting(state, lane, tier)
	ornamentLighting(state, lane, tier)
	return state
end

function Ambience.setActive(state: State, active: boolean)
	for _, emitter in state.emitters do
		emitter.Enabled = active
		if not active then
			emitter:Clear()
		end
	end
	for _, beam in state.ribbons do
		beam.Enabled = active
	end
	for _, source in state.lights do
		source.Enabled = active
	end
	for _, core in state.cores do
		core.Material = if active then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	if state.railGlow and not active then
		state.railGlow.Transparency = 1
	end
end

function Ambience.step(state: State, time: number)
	for _, motion in state.motion do
		motion(time)
	end
	for _, pulse in state.pulses do
		local wave = 0.5 + 0.5 * math.sin(time * TAU / pulse.period + pulse.phase)
		pulse.emitter.Rate = pulse.rate * (0.36 + 0.64 * wave ^ 2)
	end
end

function Ambience.destroy(state: State)
	if state.railGlow then
		state.railGlow.Transparency = 1
	end
	for _, item in state.anchors do
		item:Destroy()
	end
end

return Ambience
