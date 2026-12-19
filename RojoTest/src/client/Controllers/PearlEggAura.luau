--!strict
local PearlEggAura = {}

local C = Color3.fromRGB
local TAU = 2 * math.pi
local RIBBON_FADE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.20, 0.25),
	NumberSequenceKeypoint.new(0.74, 0.04),
	NumberSequenceKeypoint.new(1, 1),
})
local PARTICLE_FADE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.18, 0.16),
	NumberSequenceKeypoint.new(0.55, 0.30),
	NumberSequenceKeypoint.new(1, 1),
})

export type Aura = {
	anchor: Part,
	update: (CFrame?, number, number?, number?) -> (),
	burst: () -> (),
}
type Ribbon = { beam: Beam, tail: Attachment, head: Attachment, radius: number, tilt: number }

local function ribbon(anchor: Part, name: string, radius: number, tilt: number, first: Color3, last: Color3): Ribbon
	local tail = Instance.new("Attachment")
	tail.Name, tail.Parent = name .. "Tail", anchor
	local head = Instance.new("Attachment")
	head.Name, head.Parent = name .. "Head", anchor
	local beam = Instance.new("Beam")
	beam.Name = name
	beam.Attachment0, beam.Attachment1 = tail, head
	beam.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, first),
		ColorSequenceKeypoint.new(0.52, first:Lerp(last, 0.34):Lerp(C(255, 255, 255), 0.22)),
		ColorSequenceKeypoint.new(1, last),
	})
	beam.Transparency = RIBBON_FADE
	beam.LightEmission, beam.LightInfluence = 0.14, 0
	beam.FaceCamera, beam.Segments = true, 16
	beam.Enabled, beam.Parent = false, anchor
	return { beam = beam, tail = tail, head = head, radius = radius, tilt = tilt }
end

local function place(node: Attachment, plane: CFrame, radius: number, angle: number)
	local c, s = math.cos(angle), math.sin(angle)
	node.CFrame = plane * CFrame.fromMatrix(Vector3.new(c, 0, s) * radius, Vector3.new(-s, 0, c), Vector3.yAxis)
end

local function orbit(ring: Ribbon, angle: number, sweep: number, height: number, width: number)
	local plane = CFrame.new(0, height, 0) * CFrame.Angles(ring.tilt, 0, ring.tilt * 0.65)
	place(ring.tail, plane, ring.radius, angle)
	place(ring.head, plane, ring.radius, angle + sweep)
	local handle = 4 / 3 * ring.radius * math.tan(sweep / 4)
	ring.beam.CurveSize0, ring.beam.CurveSize1 = handle, handle
	ring.beam.Width0, ring.beam.Width1 = width * 0.34, width
end

local function particles(
	parent: Attachment,
	name: string,
	texture: string,
	color: ColorSequence,
	size: number,
	rate: number,
	bubbles: boolean
): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name, emitter.Texture, emitter.Color, emitter.Rate = name, texture, color, rate
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.31 * size),
		NumberSequenceKeypoint.new(0.28, size),
		NumberSequenceKeypoint.new(1, (if bubbles then 1.15 else 0.26) * size),
	})
	emitter.Transparency = PARTICLE_FADE
	emitter.Lifetime = if bubbles then NumberRange.new(1.9, 2.6) else NumberRange.new(0.9, 1.4)
	emitter.Speed = if bubbles then NumberRange.new(0.9, 1.45) else NumberRange.new(0.45, 0.95)
	emitter.SpreadAngle = if bubbles then Vector2.new(24, 24) else Vector2.new(65, 65)
	emitter.Rotation = NumberRange.new(-35, 35)
	-- The bubble sprite has a black background that disappears in additive blending.
	emitter.LightEmission, emitter.LightInfluence = if bubbles then 1 else 0.19, 0
	emitter.Enabled, emitter.Parent = false, parent
	return emitter
end

function PearlEggAura.create(parent: Folder, center: Vector3, size: Vector3, particleScale: number?): Aura
	local height = size.Y
	local radius = math.max(size.X, size.Z) * 0.5
	local anchor = Instance.new("Part")
	anchor.Name = "PearlEggAura"
	anchor.Size = Vector3.new(radius * 4.1, 0.05, radius * 4.1)
	anchor.CFrame = CFrame.new(center - Vector3.yAxis * height * 0.52)
	anchor.Transparency = 1
	anchor.Anchored, anchor.CastShadow = true, false
	anchor.CanCollide, anchor.CanTouch, anchor.CanQuery = false, false, false
	anchor:SetAttribute("PartRole", "VisualEffectAnchor")
	anchor:SetAttribute("Purpose", "Holds the Pearl Egg ribbons, glints, bubbles and shell ripple")

	local upper = ribbon(anchor, "NacreRibbon", radius * 1.45, 0.28, C(36, 197, 217), C(180, 95, 220))
	local lower = ribbon(anchor, "ChampagneRibbon", radius * 1.63, -0.18, C(228, 149, 49), C(239, 117, 174))
	local bubbleSource = Instance.new("Attachment")
	bubbleSource.Name, bubbleSource.Parent = "BubbleOrbit", anchor
	-- Reuse the game's VfxForge bubble and four-point star sprites.
	local bubbles = particles(
		bubbleSource,
		"PearlBubbles",
		"rbxassetid://1084955488",
		ColorSequence.new(C(46, 187, 219), C(185, 113, 231)),
		height * 0.118 * (particleScale or 1),
		5,
		true
	)
	local glints = particles(
		upper.head,
		"GoldGlints",
		"rbxassetid://4963436775",
		ColorSequence.new(C(255, 206, 93), C(237, 141, 54)),
		height * 0.18 * (particleScale or 1),
		4,
		false
	)

	local surface = Instance.new("SurfaceGui")
	surface.Name, surface.Face = "ShellRipple", Enum.NormalId.Top
	surface.CanvasSize, surface.LightInfluence = Vector2.new(256, 256), 0
	surface.Enabled, surface.Parent = false, anchor
	local ripple = Instance.new("ImageLabel")
	ripple.Name = "Ripple"
	ripple.Image, ripple.ImageColor3 = "rbxassetid://6862984716", C(85, 208, 235)
	ripple.BackgroundTransparency = 1
	ripple.AnchorPoint, ripple.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	ripple.Parent = surface
	anchor.Parent = parent

	local active = false
	return {
		anchor = anchor,
		burst = function()
			bubbles:Emit(7)
			glints:Emit(12)
		end,
		update = function(pose: CFrame?, time: number, charge: number?, release: number?)
			local enabled = pose ~= nil
			if active ~= enabled then
				active = enabled
				upper.beam.Enabled, lower.beam.Enabled = active, active
				bubbles.Enabled, glints.Enabled, surface.Enabled = active, active, active
				if not active then
					bubbles:Clear()
					glints:Clear()
				end
			end
			if not pose then
				return
			end
			anchor.CFrame = CFrame.new(pose.Position - Vector3.yAxis * height * 0.52)
			local breath = math.sin(time * TAU / 4)
			local strength = charge or 0
			local width = if charge then 0.50 + 0.70 * strength else 1
			local sweep = if charge then 1.65 + 1.47 * strength else 3.08
			orbit(upper, time * 0.89, sweep, height * 0.64, height * (0.073 + 0.008 * breath) * width)
			local lowerSweep = if charge then sweep * 0.93 else 2.86
			orbit(lower, -time * 0.64 + 2.1, lowerSweep, height * 0.35, height * (0.054 - 0.006 * breath) * width)
			if charge then
				bubbles.Rate = 1.5 + 6 * strength
				glints.Rate = 0.7 + 7 * strength
				upper.beam.LightEmission = 0.14 + 0.44 * strength
				lower.beam.LightEmission = 0.14 + 0.26 * strength
			end
			local bubbleAngle = time * 1.62
			bubbleSource.Position = Vector3.new(math.cos(bubbleAngle), 0, math.sin(bubbleAngle)) * radius * 1.32
			local wave = release or (time / 3.2) % 1
			local diameter = if release then 0.26 + 0.65 * wave else 0.42 + 0.44 * wave
			ripple.Size = UDim2.fromScale(diameter, diameter)
			ripple.ImageTransparency = 1 - 0.64 * math.sin(math.pi * wave)
		end,
	}
end

return PearlEggAura
