--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local Aura = {}
local RunService = game:GetService("RunService")

local V = Vector3.new
local AMBER = P.Amber
local GOLD = P.Honey
local PULSE_TIME = 0.66
local DETAIL_DISTANCE = 125
local DETAIL_INTERVAL = 1 / 24
local SPARK_COUNT = 34
local RISING_COLUMNS = 17

type Sparkle = { attachment: Attachment, gui: BillboardGui, arms: { Frame }, x: number, z: number }
type Veil = { gui: SurfaceGui, fill: Frame, strength: number }
type Display = {
	model: Model,
	base: CFrame,
	floorFrame: CFrame,
	size: Vector3,
	halfLength: number,
	halfDepth: number,
	veils: { Veil },
	sparkles: { Sparkle },
	pulses: { Part },
	rising: { Beam },
}

local EDIT_NAME = "GoldenKickZoneEditAura"

local function part(model: Model, name: string, size: Vector3, frame: CFrame, color: Color3, hidden: boolean?): Part
	local node = Instance.new("Part")
	node.Name, node.Size, node.CFrame = name, size, frame
	node.Color, node.Material = color, if hidden then Enum.Material.SmoothPlastic else Enum.Material.Neon
	node.Anchored, node.CastShadow = true, false
	node.CanCollide, node.CanTouch, node.CanQuery = false, false, false
	if hidden then
		node.Transparency = 1
		node:SetAttribute("PartRole", "EffectAnchor")
		node:SetAttribute("Purpose", "Carries the vertical Kick Zone glow")
	end
	node.Parent = model
	return node
end

local function veil(host: BasePart, face: Enum.NormalId, strength: number): Veil
	local surface = Instance.new("SurfaceGui")
	surface.Name = "AmberGradient"
	surface.Face, surface.SizingMode = face, Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 12
	surface.LightInfluence, surface.Brightness = 0, 1.8
	surface.MaxDistance = DETAIL_DISTANCE + 10
	surface.Enabled = false
	surface.Parent = host

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BorderSizePixel = 0
	fill.Parent = surface

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(P.Tangerine, P.Gold)
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.34, 0.96),
		NumberSequenceKeypoint.new(0.64, 0.76),
		NumberSequenceKeypoint.new(0.86, 0.34),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	gradient.Parent = fill
	return { gui = surface, fill = fill, strength = strength }
end

local sparkleFade = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.35, 0.18),
	NumberSequenceKeypoint.new(0.5, 0),
	NumberSequenceKeypoint.new(0.65, 0.18),
	NumberSequenceKeypoint.new(1, 1),
})

local function sparkle(host: BasePart, index: number, x: number, z: number): Sparkle
	local anchor = Instance.new("Attachment")
	anchor.Name = "GoldSpark"
	anchor.Parent = host

	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Adornee = "GoldSpark", anchor
	gui.Size = UDim2.fromScale(0, 0)
	gui.LightInfluence, gui.Brightness = 0, 2
	gui.MaxDistance = DETAIL_DISTANCE + 10
	gui.Enabled = false
	gui.Parent = anchor

	local arms: { Frame } = {}
	for axis = 1, 2 do
		local arm = Instance.new("Frame")
		arm.AnchorPoint = Vector2.new(0.5, 0.5)
		arm.Position = UDim2.fromScale(0.5, 0.5)
		arm.Size = UDim2.fromScale(if axis == 1 then 1 else 0.84, 0.16)
		arm.Rotation = (axis - 1) * 90 + (index % 5 - 2) * 9
		arm.BackgroundColor3 = if index % 3 == 0 then P.Gold else P.Cream
		arm.BorderSizePixel = 0
		arm.Parent = gui
		local gradient = Instance.new("UIGradient")
		gradient.Transparency = sparkleFade
		gradient.Parent = arm
		arms[axis] = arm
	end
	return { attachment = anchor, gui = gui, arms = arms, x = x, z = z }
end

local function risingSpark(host: BasePart, index: number, x: number, z: number): Beam
	local bottom = Instance.new("Attachment")
	bottom.Name = "GoldSparkOrigin"
	bottom.Position = V(x, 0.17, z)
	bottom.Parent = host
	local top = Instance.new("Attachment")
	top.Name = "GoldSparkApex"
	top.Position = V(x + (index % 5 - 2) * 0.29, 4.8 + (index % 4) * 0.7, z * 0.88)
	top.Parent = host
	local beam = Instance.new("Beam")
	beam.Name = "RisingGoldSparks"
	beam.Attachment0, beam.Attachment1 = bottom, top
	beam.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	beam.TextureMode = Enum.TextureMode.Wrap
	beam.TextureLength = 2.35 + (index % 5) * 0.32
	beam.TextureSpeed = 1.32 + (index % 4) * 0.24
	beam.Width0, beam.Width1 = 0.42 + (index % 3) * 0.10, 0.23
	beam.FaceCamera = true
	beam.LightEmission, beam.LightInfluence, beam.Brightness = 0.92, 0, 2.7
	beam.Color = ColorSequence.new(P.Amber, GOLD)
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.26),
		NumberSequenceKeypoint.new(0.26, 0.04),
		NumberSequenceKeypoint.new(0.74, 0.17),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam.Segments = 6
	beam.Enabled = false
	beam.Parent = bottom
	return beam
end

local function build(floor: BasePart): Display
	local model = Instance.new("Model")
	model.Name = "GoldenKickZoneAura"
	local size, floorFrame = floor.Size, floor.CFrame
	local base = floorFrame * CFrame.new(0, size.Y / 2 + 0.16, 0)
	local halfLength, halfDepth = size.X / 2 - 0.17, size.Z / 2 - 0.17
	local veils: { Veil } = {}
	local pulses: { Part } = {}
	local sparkles: { Sparkle } = {}
	local rising: { Beam } = {}

	for side = 1, 4 do
		local across = side <= 2
		local direction = if side % 2 == 1 then -1 else 1
		local length = if across then size.X else size.Z - 0.68
		local edge = if across
			then base * CFrame.new(0, 0, direction * halfDepth)
			else base * CFrame.new(direction * halfLength, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
		part(model, "AmberEdge", V(length, 0.05, 0.34), edge, AMBER).Transparency = 0.10
		part(model, "GoldEdge", V(length, 0.054, 0.14), edge * CFrame.new(0, 0.035, 0), GOLD)

		local height = if side == 1 then 3.85 elseif across then 2.45 else 2.75
		local strength = if side == 1 then 0.87 elseif across then 0.63 else 0.71
		local sheet =
			part(model, "GlowPlane", V(length, height, 0.03), edge * CFrame.new(0, height / 2, 0), AMBER, true)
		table.insert(veils, veil(sheet, Enum.NormalId.Front, strength))
		table.insert(veils, veil(sheet, Enum.NormalId.Back, strength))
	end

	local sparkHost = part(model, "SparkAnchor", V(0.1, 0.1, 0.1), base, GOLD, true)
	sparkHost:SetAttribute("Purpose", "Carries the drifting golden sparks above the Kick Zone")
	for index = 1, SPARK_COUNT do
		local direction = if index % 2 == 1 then -1 else 1
		local x = ((index - 0.5) / SPARK_COUNT * 2 - 1) * (halfLength - 0.52)
		local z = direction * (halfDepth - 0.25 - (index % 5) * 0.22)
		sparkles[index] = sparkle(sparkHost, index, x, z)
	end
	for index = 1, RISING_COLUMNS do
		local x = ((index - 0.5) / RISING_COLUMNS * 2 - 1) * (halfLength - 0.47)
		local z = (if index % 2 == 1 then -1 else 1) * (halfDepth - 0.14)
		rising[index] = risingSpark(sparkHost, index, x, z)
	end

	for index = 1, 4 do
		local pulse = part(model, "EntryPulse", V(2.6, 0.05, 0.2), base, P.Honey)
		pulse.Transparency = 1
		pulse:SetAttribute("PartRole", "Effect")
		pulse:SetAttribute("Purpose", "Carries the gold wave running along the rim on entry")
		pulses[index] = pulse
	end
	model.Parent = floor.Parent
	return {
		model = model,
		base = base,
		floorFrame = floorFrame,
		size = size,
		halfDepth = halfDepth,
		halfLength = halfLength,
		veils = veils,
		sparkles = sparkles,
		pulses = pulses,
		rising = rising,
	}
end

function Aura.new()
	local display: Display? = nil
	local current: BasePart? = nil
	local detail = false
	local pulseAt = -math.huge
	local pulseOrigin = 0
	local nextDetailFrame = 0

	local function destroy()
		if display then
			display.model:Destroy()
			display = nil
		end
		current = nil
		detail = false
		pulseAt = -math.huge
		nextDetailFrame = 0
	end

	return {
		destroy = destroy,
		model = function(): Model?
			return if display then display.model else nil
		end,
		enter = function(position: Vector3, now: number)
			if display and detail then
				pulseAt = now
				pulseOrigin =
					math.clamp(display.base:PointToObjectSpace(position).X, -display.halfLength, display.halfLength)
			end
		end,
		frame = function(floor: BasePart?, position: Vector3?, enabled: boolean, now: number)
			local active = display
			if
				floor ~= current
				or (active and floor and (active.floorFrame ~= floor.CFrame or active.size ~= floor.Size))
			then
				destroy()
				if floor then
					active = build(floor)
					display, current = active, floor
				else
					active = nil
				end
			end
			if not active then
				return
			end

			local range = if detail then DETAIL_DISTANCE + 6 else DETAIL_DISTANCE
			local showDetail = enabled and position ~= nil and (active.base.Position - position).Magnitude <= range
			if showDetail ~= detail then
				detail = showDetail
				for _, sheet in active.veils do
					sheet.gui.Enabled = detail
				end
				for _, star in active.sparkles do
					star.gui.Enabled = detail
				end
				for _, beam in active.rising do
					beam.Enabled = detail
				end
				if not detail then
					pulseAt = -math.huge
					for _, pulse in active.pulses do
						pulse.Transparency = 1
					end
				end
			end
			if not detail or now < nextDetailFrame then
				return
			end
			nextDetailFrame = now + DETAIL_INTERVAL
			local age = math.clamp((now - pulseAt) / PULSE_TIME, 0, 1)
			local peak = (1 - age) ^ 2
			for _, sheet in active.veils do
				sheet.fill.BackgroundTransparency = 1
					- math.clamp(sheet.strength + 0.04 * math.sin(now * 2.1) + 0.13 * peak, 0, 1)
			end
			for index, star in active.sparkles do
				local phase = (now * (0.67 + (index % 6) * 0.074) + index * 0.371) % 1
				local brightness = math.sin(math.pi * phase) ^ 2.5
				local size = (0.47 + index % 5 * 0.105 + 0.1 * peak) * brightness
				star.attachment.Position =
					V(star.x + 0.55 * math.sin(phase * 4 + index), 0.22 + (4.5 + index % 4 * 0.6) * phase, star.z)
				star.gui.Size = UDim2.fromScale(size, size)
				for _, arm in star.arms do
					arm.BackgroundTransparency = 1 - brightness
				end
			end
			for index, pulse in active.pulses do
				if age < 1 then
					local sign = if index % 2 == 1 then -1 else 1
					local halfSpan = pulse.Size.X / 2
					local edge = sign * (active.halfLength - halfSpan)
					local start = math.clamp(pulseOrigin, -active.halfLength + halfSpan, active.halfLength - halfSpan)
					local x = start + (edge - start) * age
					local z = if index <= 2 then -active.halfDepth else active.halfDepth
					pulse.CFrame = active.base * CFrame.new(x, 0.08, z)
					pulse.Transparency = 1 - peak
				elseif pulse.Transparency < 1 then
					pulse.Transparency = 1
				end
			end
		end,
	}
end

function Aura.placeEditPose(floor: BasePart): Model?
	assert(RunService:IsStudio() and not RunService:IsRunning(), "Kick Zone edit pose requires Studio Edit")
	local owner = floor.Parent
	if not owner then
		return nil
	end
	local existing = owner:FindFirstChild(EDIT_NAME)
	if existing and existing:IsA("Model") and existing:GetAttribute("RisingAuraVersion") == 1 then
		return existing
	end
	local preview = Aura.new()
	preview.frame(floor, floor.Position, true, 1.4)
	local model = preview.model()
	if model then
		if existing then
			existing:Destroy()
		end
		model.Name = EDIT_NAME
		model:SetAttribute("RisingAuraVersion", 1)
	end
	return model
end

return Aura
