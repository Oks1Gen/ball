--!strict
local EclipseEggBody = {}

local C, V = Color3.fromRGB, Vector3.new
local RADIUS = 2.05
local CORE_CENTER = V(0, 3.65, 0)
local TOP_OFFSET = V(-0.25, 0.64, -0.07)
local BOTTOM_OFFSET = V(0.25, -0.63, 0.11)
local HOT = C(255, 215, 159)
local EDGE = C(196, 102, 255)
local TAU = 2 * math.pi

local function shell(part: BasePart, name: string, offset: Vector3, scale: Vector3, color: Color3, upper: boolean)
	local source = part.CFrame
	part.Name, part.Color = name, color
	part.Size = V(part.Size.X * scale.X, part.Size.Y * scale.Y, part.Size.Z * scale.Z)
	part.CFrame += offset
	part.Material = Enum.Material.SmoothPlastic
	part.Reflectance = 0

	-- Follow the authored Blender cut, compensating for the cap's display scale.
	local function cut(angle: number): Vector3
		local polar = 1.55 + 0.47 * math.cos(angle) + 0.11 * math.sin(2 * angle) + (if upper then -0.045 else 0.047)
		local height = math.cos(polar)
		local radius = 1.47 * (1 - 0.2 * height) * math.sin(polar) + (if upper then 0.076 else 0.022)
		local display = V(
			radius * math.cos(angle) + (if upper then 0.062 else 0),
			2.19 * (height + math.cos(0.018)) + (if upper then 0.028 else 0),
			-radius * math.sin(angle)
		) * 1.65
		local point = source:PointToObjectSpace(display)
		return V(point.X * scale.X, point.Y * scale.Y, point.Z * scale.Z)
	end

	local function socket(angle: number): Attachment
		local node = Instance.new("Attachment")
		node.CFrame = CFrame.fromMatrix(cut(angle), (cut(angle + 0.01) - cut(angle - 0.01)).Unit, Vector3.yAxis)
		node.Parent = part
		return node
	end

	for index = 0, 7 do
		local angle = TAU * index / 8 + (if upper then 0.05 else 0.33)
		local sweep = 0.59 + 0.12 * math.sin(2.4 * index)
		local from, to = socket(angle), socket(angle + sweep)
		local trace = Instance.new("Beam")
		trace.Name, trace.Attachment0, trace.Attachment1, trace.FaceCamera = "Fracture", from, to, true
		trace.Color = ColorSequence.new(EDGE, if index % 3 == 0 then HOT else C(233, 142, 255))
		trace.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.09),
			NumberSequenceKeypoint.new(0.76, 0.16),
			NumberSequenceKeypoint.new(1, 1),
		})
		trace.LightEmission, trace.LightInfluence, trace.Segments = 0.42, 0, 8
		trace.Width0, trace.Width1 = 0.051, if index % 3 == 0 then 0.095 else 0.066
		local handle = (to.Position - from.Position).Magnitude * 0.36
		trace.CurveSize0, trace.CurveSize1 = handle, handle
		trace:SetAttribute("Phase", index + (if upper then 0 else 0.8))
		trace.Parent = part
	end
end

local function photonArc(core: BasePart, index: number, startAngle: number, sweep: number, outer: boolean)
	local radius = RADIUS + (if outer then 0.19 else 0.10)
	local function endpoint(angle: number): Attachment
		local c, s = math.cos(angle), math.sin(angle)
		local node = Instance.new("Attachment")
		node.CFrame = CFrame.fromMatrix(V(c * radius, s * radius, -0.90), V(-s, c, 0), Vector3.zAxis)
		node.Parent = core
		return node
	end
	local edge = Instance.new("Beam")
	edge.Name = if outer then "PhotonGlow" else "PhotonRim"
	edge.Attachment0, edge.Attachment1 = endpoint(startAngle), endpoint(startAngle + sweep)
	edge.FaceCamera, edge.Segments = true, 16
	local handle = 4 * radius / 3 * math.tan(sweep / 4)
	edge.CurveSize0, edge.CurveSize1 = handle, handle
	edge.Color = if outer then ColorSequence.new(C(62, 18, 110), EDGE) else ColorSequence.new(HOT, C(255, 242, 220))
	edge.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.23, if outer then 0.55 else 0.15),
		NumberSequenceKeypoint.new(0.72, if outer then 0.45 else 0.03),
		NumberSequenceKeypoint.new(1, 1),
	})
	edge.LightEmission, edge.LightInfluence = if outer then 0.38 else 0.64, 0
	edge.Width0, edge.Width1 = if outer then 0.30 else 0.089, if outer then 0.19 else 0.112
	edge:SetAttribute("Phase", index)
	edge.Parent = core
end

-- Reuse the two imported shell meshes. The original, unmodified model stays in ServerStorage.
function EclipseEggBody.build(visual: Model)
	local upper = visual:FindFirstChild("ShadowEnamel")
	local lower = visual:FindFirstChild("TwilightAlloy")
	assert(upper and upper:IsA("BasePart") and lower and lower:IsA("BasePart"), "Missing Eclipse shell meshes")
	for _, object in visual:GetChildren() do
		if object ~= upper and object ~= lower then
			object:Destroy()
		end
	end
	shell(upper, "UpperShell", TOP_OFFSET, V(0.98, 0.81, 0.98), C(43, 29, 63), true)
	shell(lower, "LowerShell", BOTTOM_OFFSET, V(0.96, 0.75, 0.96), C(57, 34, 79), false)

	local core = Instance.new("Part")
	core.Name, core.Shape, core.Material = "EventHorizon", Enum.PartType.Ball, Enum.Material.Neon
	core.Size, core.Color = Vector3.one * RADIUS * 2, C(3, 1, 7)
	core.CFrame = visual:GetPivot() * CFrame.lookAt(CORE_CENTER, CORE_CENTER + Vector3.zAxis)
	core.Anchored, core.CanCollide, core.CanTouch, core.CanQuery, core.CastShadow = true, false, false, false, false
	core.Parent = visual

	for index = 1, 3 do
		local angle = TAU * (index - 1) / 3 + 0.36
		local sweep = if index == 2 then 2.28 else 1.94
		photonArc(core, index, angle, sweep, true)
		photonArc(core, index, angle + 0.10, sweep - 0.22, false)
	end
end

function EclipseEggBody.bind(visual: Model): (number, boolean) -> ()
	local core = visual:FindFirstChild("EventHorizon")
	local upper = visual:FindFirstChild("UpperShell")
	local lower = visual:FindFirstChild("LowerShell")
	if not (core and core:IsA("BasePart") and upper and upper:IsA("BasePart") and lower and lower:IsA("BasePart")) then
		return function() end
	end
	local pivot = visual:GetPivot()
	local upperRest, lowerRest = pivot:ToObjectSpace(upper.CFrame), pivot:ToObjectSpace(lower.CFrame)
	local coreRest = pivot:ToObjectSpace(core.CFrame)
	local lamps: { { beam: Beam, start: number, finish: number, phase: number } } = {}
	for _, node in visual:GetDescendants() do
		local phase = node:GetAttribute("Phase")
		if node:IsA("Beam") and type(phase) == "number" then
			table.insert(lamps, {
				beam = node,
				start = node.Width0,
				finish = node.Width1,
				phase = phase,
			})
		end
	end

	return function(now, active)
		local base = visual:GetPivot()
		local camera = workspace.CurrentCamera
		if not active or not camera then
			upper.CFrame, lower.CFrame, core.CFrame = base * upperRest, base * lowerRest, base * coreRest
			for _, lamp in lamps do
				lamp.beam.Width0, lamp.beam.Width1 = lamp.start, lamp.finish
			end
			return
		end

		local phase = now * 1.72 % TAU
		local tension = (1 + math.sin(phase)) * 0.5
		local drift = math.sin(phase * 2)
		upper.CFrame = base
			* (upperRest + V(-0.23 * tension, 0.45 * tension - 0.13, 0.09 * drift))
			* CFrame.Angles(0.09 * drift, -0.16 * tension, 0.17 * tension - 0.06)
		lower.CFrame = base
			* (lowerRest + V(0.19 * tension, -0.31 * tension + 0.12, -0.08 * drift))
			* CFrame.Angles(-0.07 * drift, 0.11 * tension, 0.09 - 0.19 * tension)
		local center = base:PointToWorldSpace(CORE_CENTER)
		local towards = camera.CFrame.Position - center
		if towards.Magnitude > 0.05 then
			core.CFrame = CFrame.lookAt(center, center + towards, camera.CFrame.UpVector)
				* CFrame.Angles(0, 0, 0.1 * math.sin(phase) - 0.21)
		end
		for _, lamp in lamps do
			local heat = 0.81 + 0.29 * math.sin(now * 3.1 + lamp.phase * 2.1)
			lamp.beam.Width0, lamp.beam.Width1 = lamp.start * heat, lamp.finish * heat
		end
	end
end

return EclipseEggBody
