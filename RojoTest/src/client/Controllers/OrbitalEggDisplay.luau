--!strict
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local EclipseEggAura = require(script.Parent.EclipseEggAura)

local Display = {}
local TAG = "OrbitalDisplayEgg"
local TAU = math.pi * 2
local C, V = Color3.fromRGB, Vector3.new

type Frame = (number, boolean) -> ()
type Entry = { base: CFrame, update: Frame, effect: Instance?, active: boolean? }

local function effectPart(visual: Model): BasePart
	local node = Instance.new("Part")
	node.Name, node.Size, node.CFrame, node.Transparency = "LocalAura", V(0.1, 0.1, 0.1), visual:GetPivot(), 1
	node.Anchored, node.CastShadow, node.CanCollide, node.CanQuery, node.CanTouch = true, false, false, false, false
	node:SetAttribute("PartRole", "VisualEffectAnchor")
	node:SetAttribute("Purpose", "Holds the local orbital egg aura")
	node.Parent = visual
	return node
end

local function point(parent: Instance, position: Vector3): Attachment
	local node = Instance.new("Attachment")
	node.Position, node.Parent = position, parent
	return node
end

local function ribbon(
	parent: BasePart,
	from: Attachment,
	to: Attachment,
	start: Color3,
	finish: Color3,
	emission: number
): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.FaceCamera = from, to, true
	beam.Color, beam.Segments = ColorSequence.new(start, finish), 12
	beam.LightEmission, beam.LightInfluence = emission, 0.1
	beam.Enabled, beam.Parent = false, parent
	return beam
end

local function probe(visual: Model): Frame
	local lamps: { { part: BasePart, color: Color3 } } = {}
	local stand = visual.Parent
	if stand then
		for _, node in stand:GetChildren() do
			if node:IsA("BasePart") and node.Name == "DockingLight" then
				table.insert(lamps, { part = node, color = node.Color })
			end
		end
		local center = visual:GetPivot().Position
		local function angle(node: BasePart): number
			local offset = node.Position - center
			return math.atan2(offset.Z, offset.X)
		end
		table.sort(lamps, function(a, b)
			return angle(a.part) < angle(b.part)
		end)
	end
	return function(t, active)
		local progress = (t % 4) / 1.65
		for i, lamp in lamps do
			local d = math.abs((i - 1) / #lamps - progress) % 1
			local power = if active and progress < 1 then math.max(0, 1 - math.min(d, 1 - d) * 5) else 0
			lamp.part.Color = lamp.color:Lerp(C(101, 255, 223), power)
		end
	end
end

local function comet(visual: Model): (Frame, Instance)
	local holder = effectPart(visual)
	local source = point(holder, V(1.55, 3.8, 2.45))
	source.Axis = V(0.87, 0.5, 0).Unit
	local target = point(holder, V(5.4, 6.05, 2.5))
	target.Axis = V(0.95, 0.18, 0).Unit
	local edge = ribbon(holder, source, target, C(20, 77, 132), C(23, 100, 158), 0.12)
	local core = ribbon(holder, source, target, C(88, 225, 251), C(176, 246, 255), 0.7)
	for _, beam in { edge, core } do
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.08),
			NumberSequenceKeypoint.new(0.55, 0.21),
			NumberSequenceKeypoint.new(1, 1),
		})
		beam.CurveSize0, beam.CurveSize1, beam.Width1 = 1.55, 1.1, 0.03
	end
	core.ZOffset = 0.07
	return function(t, active)
		local age = (t + 0.72) % 4.4
		local length = math.clamp(math.min(age / 0.65, (2.6 - age) / 1.45), 0, 1)
		edge.Enabled = active and length > 0.03
		core.Enabled = edge.Enabled
		if core.Enabled then
			target.Position = V(2 + 3.6 * length, 4.05 + 2.05 * length + 0.16 * math.sin(t * 3), 2.55)
			edge.Width0, core.Width0 = 0.72 * length, 0.43 * length
		end
	end,
		holder
end

local function jovian(visual: Model): (Frame, Instance)
	local holder = effectPart(visual)
	local streaks: { { start: Attachment, finish: Attachment, beam: Beam } } = {}
	local cost = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.43, 0.26),
		NumberSequenceKeypoint.new(1, 1),
	})
	for _ = 1, 4 do
		local from, to = point(holder, Vector3.zero), point(holder, Vector3.zero)
		local beam = ribbon(holder, from, to, C(221, 110, 75), C(255, 185, 140), 0.42)
		beam.Transparency, beam.Width0, beam.Width1 = cost, 0.20, 0.11
		beam.CurveSize0, beam.CurveSize1 = 0.35, 0.35
		table.insert(streaks, { start = from, finish = to, beam = beam })
	end
	local function place(node: Attachment, angle: number, height: number)
		local s, c = math.sin(angle), math.cos(angle)
		node.Position, node.Axis = V(2.6 * c, height, 2.6 * s), V(-s, 0, c)
	end
	return function(t, active)
		for i, streak in streaks do
			streak.beam.Enabled = active
			if active then
				local angle = t * 1.1 + (i - 1) * TAU / #streaks
				local height = 2.75 + 0.10 * math.sin(angle * 2)
				place(streak.start, angle, height)
				place(streak.finish, angle + 0.63, height + 0.06)
			end
		end
	end,
		holder
end

local function accents(visual: Model, theme: string): Frame
	local group = visual:FindFirstChild("Accents")
	if not group or not group:IsA("Model") then
		return function() end
	end
	local base = visual:GetPivot():ToObjectSpace(group:GetPivot())
	if theme == "Saturn" then
		group:SetAttribute("HatchRestPivot", base)
		local tilt = CFrame.Angles(math.rad(-12), 0, math.rad(-18))
		return function(t, active)
			local revolution = if active then CFrame.Angles(0, t * 0.66 % TAU, 0) else CFrame.identity
			local orbit = CFrame.new(0, 4.1, 0) * tilt
			group:PivotTo(visual:GetPivot() * orbit * revolution * orbit:Inverse() * base)
		end
	end
	local arcs: { BasePart } = {}
	for _, part in group:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(arcs, part)
		end
	end
	return function(t, active)
		local age = (t + 0.9) % 4.9
		local flare = math.max(0, 1 - math.abs(age - 2.05) / 0.58)
		for _, part in arcs do
			part.LocalTransparencyModifier = if active then 0.92 * (1 - flare) else 0.65
		end
	end
end

function Display.mount(enabled: () -> boolean, covered: () -> boolean)
	local eggs: { [Model]: Entry } = {}
	local function add(instance: Instance)
		if not instance:IsA("Model") or eggs[instance] or not instance:IsDescendantOf(workspace) then
			return
		end
		local theme = instance:GetAttribute("OrbitalEggTheme")
		local base = instance:GetPivot()
		local update: Frame, effect: Instance?
		if theme == "Probe" then
			update = probe(instance)
		elseif theme == "Comet" then
			update, effect = comet(instance)
		elseif theme == "JovianStorm" then
			update, effect = jovian(instance)
		elseif theme == "Eclipse" then
			update, effect = EclipseEggAura.create(instance)
		elseif theme == "Saturn" or theme == "Helios" then
			update = accents(instance, theme)
		else
			return
		end
		eggs[instance] = { base = base, update = update, effect = effect }
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(instance)
		if instance:IsA("Model") and eggs[instance] then
			local entry = eggs[instance]
			entry.update(0, false)
			if entry.effect then
				entry.effect:Destroy()
			end
			eggs[instance] = nil
		end
	end)
	for _, instance in CollectionService:GetTagged(TAG) do
		add(instance)
	end
	local lastFrame = 0
	RunService.PreRender:Connect(function()
		local camera = workspace.CurrentCamera
		local now = os.clock()
		local frame = math.floor(now * 30)
		if not camera or frame == lastFrame then
			return
		end
		lastFrame = frame
		local animate = enabled() and not covered()
		for visual, entry in eggs do
			local distance = (camera.CFrame.Position - entry.base.Position).Magnitude
			local active = animate and distance < 95
			if active then
				local phase = now * 1.36 + entry.base.X * 0.11
				local rise = 0.29 + 0.29 * math.sin(phase)
				visual:PivotTo((entry.base + V(0, rise, 0)) * CFrame.Angles(0, 0.105 * math.sin(phase * 0.8), 0))
				entry.update(now, true)
			elseif entry.active ~= false then
				visual:PivotTo(entry.base)
				entry.update(0, false)
			end
			entry.active = active
		end
	end)
end

return Display
