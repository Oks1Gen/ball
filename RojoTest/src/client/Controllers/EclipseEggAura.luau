--!strict
local EclipseEggBody = require(game.ReplicatedStorage.Shared.EclipseEggBody)

local EclipseEggAura = {}

local TAU = 2 * math.pi
local PLANE = CFrame.new(0, 3.6, 0.35) * CFrame.Angles(math.rad(24), 0, math.rad(-19))
local EMBER = Color3.fromRGB(255, 215, 164)
local VIOLET = Color3.fromRGB(139, 103, 255)
local INK = Color3.fromRGB(38, 19, 84)
local FAINT_ENDS = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.28, 0.25),
	NumberSequenceKeypoint.new(0.7, 0.08),
	NumberSequenceKeypoint.new(1, 1),
})

type Ribbon = { tail: Attachment, head: Attachment, beam: Beam }
type Arc = { ribbon: Ribbon, phase: number, radius: number, sweep: number, width: number }
type Infall = {
	ribbon: Ribbon,
	phase: number,
	radius: number,
	period: number,
	height: number,
	particle: Part,
	shape: Vector3,
}

local function ribbon(anchor: BasePart, name: string, startColor: Color3, endColor: Color3, emission: number): Ribbon
	local tail = Instance.new("Attachment")
	tail.Name, tail.Parent = name .. "Tail", anchor
	local head = Instance.new("Attachment")
	head.Name, head.Parent = name .. "Head", anchor
	local beam = Instance.new("Beam")
	beam.Name, beam.Attachment0, beam.Attachment1, beam.FaceCamera = name, tail, head, true
	beam.Color, beam.Transparency = ColorSequence.new(startColor, endColor), FAINT_ENDS
	beam.LightEmission, beam.LightInfluence, beam.Segments = emission, 0, 12
	beam.Enabled, beam.Parent = false, anchor
	return { tail = tail, head = head, beam = beam }
end

local function pose(node: Attachment, angle: number, radius: number, height: number, turn: number, pull: number)
	local c, s = math.cos(angle), math.sin(angle)
	local p = Vector3.new(c * radius, height, s * radius)
	local tangent = Vector3.new(c * pull - s * turn, 0, s * pull + c * turn).Unit
	node.CFrame = PLANE * CFrame.fromMatrix(p, tangent, Vector3.yAxis)
end

local function drawArc(arc: Arc, t: number)
	local angle = arc.phase + t * 0.83
	local pulse = 0.82 + 0.18 * math.sin(t * 2.1 + arc.phase * 2)
	local path = arc.ribbon
	pose(path.tail, angle, arc.radius, 0, 1, 0)
	pose(path.head, angle + arc.sweep, arc.radius - 0.18, 0, 1, 0)
	path.beam.Width0, path.beam.Width1 = arc.width * pulse, arc.width * 0.78 * pulse
	path.beam.Enabled = true
end

local function placeInfall(node: Attachment, stream: Infall, u: number)
	local drop = stream.radius - 1.15
	local angle = stream.phase + 0.67 * u + 2.65 * u * u
	local radius = stream.radius - drop * u ^ 2.25
	local height = stream.height * (1 - u) ^ 1.8 + 0.29 * math.sin(angle * 2) * math.sin(math.pi * u)
	pose(node, angle, radius, height, radius * (0.67 + 5.3 * u), -2.25 * drop * u ^ 1.25)
end

local function drawInfall(stream: Infall, anchor: BasePart, t: number)
	local u = (t / stream.period + stream.phase / TAU) % 1
	local alpha = math.clamp(math.min(u / 0.18, (0.96 - u) / 0.14), 0, 1)
	local path, particle = stream.ribbon, stream.particle
	path.beam.Enabled = alpha > 0.015
	particle.LocalTransparencyModifier = 1 - alpha
	if path.beam.Enabled then
		placeInfall(path.tail, stream, math.max(0, u - 0.19))
		placeInfall(path.head, stream, u)
		local handle = (path.head.Position - path.tail.Position).Magnitude * 0.36
		path.beam.CurveSize0, path.beam.CurveSize1 = handle, handle
		path.beam.Width0, path.beam.Width1 = 0.038 * alpha, (0.15 + 0.16 * u) * alpha
		local scale = alpha * (1 - 0.45 * u)
		particle.Size = stream.shape * math.max(0.12, scale)
		particle.CFrame = anchor.CFrame * path.head.CFrame * CFrame.Angles(t * 2.4, t * 1.7, stream.phase)
	end
end

function EclipseEggAura.create(visual: Model): ((number, boolean) -> (), Instance)
	local anchor = Instance.new("Part")
	anchor.Name, anchor.Size, anchor.CFrame, anchor.Transparency =
		"BlackHoleAura", Vector3.one * 0.1, visual:GetPivot(), 1
	anchor.Anchored, anchor.CastShadow, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch =
		true, false, false, false, false
	anchor:SetAttribute("PartRole", "VisualEffectAnchor")
	anchor:SetAttribute("Purpose", "Holds Eclipse's accretion disk and inward streams")
	anchor.Parent = visual

	local arcs: { Arc } = {}
	for index = 0, 4 do
		local phase = index / 5 * TAU
		for layer = 1, 3 do
			local name = if layer == 1 then "VioletVeil" elseif layer == 2 then "AccretionDisk" else "HotEdge"
			local startColor = if layer == 3 then VIOLET else INK
			local endColor = if layer == 1 then VIOLET elseif layer == 2 then Color3.fromRGB(207, 142, 255) else EMBER
			local path = ribbon(anchor, name, startColor, endColor, if layer == 3 then 0.58 else 0.29)
			local radius = 3.17 + 0.36 * (3 - layer) + 0.13 * math.sin(phase * 2)
			local sweep = if layer == 1 then 1.72 elseif layer == 2 then 1.48 else 1.22
			local handle = 4 * radius / 3 * math.tan(sweep / 4)
			path.beam.CurveSize0, path.beam.CurveSize1 = handle, handle
			table.insert(arcs, {
				ribbon = path,
				phase = phase + 0.18 * layer,
				radius = radius,
				sweep = sweep,
				width = if layer == 1 then 0.38 elseif layer == 2 then 0.27 else 0.14,
			})
		end
	end

	local streams: { Infall } = {}
	for index = 0, 13 do
		local phase = index / 14 * TAU
		local shard = index % 4 == 0
		local color = if shard then EMBER else Color3.fromRGB(205, 178, 255)
		local particle = Instance.new("Part")
		particle.Name = if shard then "FallingFragment" else "Stardust"
		particle.Shape = if shard then Enum.PartType.CornerWedge else Enum.PartType.Ball
		particle.Material, particle.Color, particle.CFrame = Enum.Material.Neon, color, anchor.CFrame
		particle.Size, particle.LocalTransparencyModifier = Vector3.one * 0.1, 1
		particle.Anchored, particle.CanCollide, particle.CanQuery, particle.CanTouch, particle.CastShadow =
			true, false, false, false, false
		particle.Parent = anchor
		table.insert(streams, {
			ribbon = ribbon(anchor, "Infall", if shard then VIOLET else INK, color, 0.52),
			phase = phase,
			radius = 5.85 + 0.55 * (index % 4),
			period = 3.0 + 0.38 * (index % 3),
			height = (1.2 + 0.75 * (index % 3)) * math.sin(phase * 3),
			particle = particle,
			shape = if shard then Vector3.new(0.32, 0.19, 0.24) else Vector3.one * 0.13,
		})
	end

	local animateBody = EclipseEggBody.bind(visual)
	return function(t, active)
		animateBody(t, active)
		if active then
			for _, arc in arcs do
				drawArc(arc, t)
			end
			for _, stream in streams do
				drawInfall(stream, anchor, t)
			end
		else
			for _, arc in arcs do
				arc.ribbon.beam.Enabled = false
			end
			for _, stream in streams do
				stream.ribbon.beam.Enabled = false
				stream.particle.LocalTransparencyModifier = 1
			end
		end
	end,
		anchor
end

return EclipseEggAura
