--!strict
-- Small native shapes avoid mesh uploads and keep the cartoon silhouette in 3D.
local TweenService = game:GetService("TweenService")
local Shapes = {}

function Shapes.part(parent: Instance, name: string, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

-- Four cubic quarter circles. Reuse geometry and one clock instead of
-- constructing attachments, tweens and event handlers for each contact.
type Ring = { host: Part, nodes: { Attachment }, arcs: { Beam }, started: number, radius: number }
local idle: { Ring } = {}
local live: { Ring } = {}
local clock: RBXScriptConnection? = nil
local axes = { Vector3.xAxis, Vector3.yAxis, -Vector3.xAxis, -Vector3.yAxis }
local fades: { NumberSequence } = {}
for i = 0, 30 do
	fades[i] = NumberSequence.new(0.15 + 0.85 * (i / 30) ^ 2)
end
local function createRing(): Ring
	local host = Instance.new("Part")
	host.Name = "ImpactRing"
	host:SetAttribute("PartRole", "Client impact ribbon anchor")
	host.Size = Vector3.one * 0.1
	host.Transparency = 1
	host.Anchored = true
	host.CanTouch = false
	host.CanCollide = false
	host.CanQuery = false
	host.CastShadow = false
	local nodes: { Attachment } = {}
	local arcs: { Beam } = {}
	for i = 1, 4 do
		local node = Instance.new("Attachment")
		node.Axis = axes[i % 4 + 1]
		node.Parent = host
		nodes[i] = node
	end
	for i = 1, 4 do
		local b = Instance.new("Beam")
		b.Name = "ImpactRingSegment"
		b.Attachment0 = nodes[i]
		b.Attachment1 = nodes[i % 4 + 1]
		b.Segments = 10
		b.FaceCamera = true
		b.Parent = host
		arcs[i] = b
	end
	return { host = host, nodes = nodes, arcs = arcs, started = 0, radius = 0 }
end
local function draw(r: Ring, t: number)
	local k = (1 - t) ^ 4
	local size = r.radius + (0.55 - r.radius) * k
	local curve = size * 0.552285
	local width = 0.025 + 0.095 * k
	local fade = fades[math.clamp(math.floor((t - 0.26) * 41), 0, 30)]
	for i, b in r.arcs do
		r.nodes[i].Position = axes[i] * size
		b.CurveSize0 = curve
		b.CurveSize1 = curve
		b.Width0 = width
		b.Width1 = width
		b.Transparency = fade
	end
end
local function animate()
	local now = os.clock()
	for i = #live, 1, -1 do
		local r = live[i]
		local t = (now - r.started) / 0.45
		if not r.host.Parent then
			table.remove(live, i)
		elseif t >= 1 then
			table.remove(live, i)
			r.host.Parent = nil
			if #idle < 12 then
				table.insert(idle, r)
			else
				r.host:Destroy()
			end
		else
			draw(r, t)
		end
	end
	if #live == 0 and clock then
		clock:Disconnect()
		clock = nil
	end
end
function Shapes.ring(
	parent: Instance,
	center: Vector3,
	normal: Vector3,
	color: Color3,
	radius: number,
	emission: number?
)
	local r = table.remove(idle) or createRing()
	r.started = os.clock()
	r.radius = radius
	r.host.CFrame = CFrame.lookAt(center, center + normal)
	local tint = ColorSequence.new(color)
	for _, b in r.arcs do
		b.Color = tint
		b.LightEmission = emission or 0.8
	end
	draw(r, 0)
	r.host.Parent = parent
	table.insert(live, r)
	if not clock then
		clock = game:GetService("RunService").Heartbeat:Connect(animate)
	end
end

function Shapes.puffs(
	parent: Instance,
	center: Vector3,
	normal: Vector3,
	color: Color3,
	strength: number,
	compact: boolean?
)
	local basis = CFrame.lookAt(center, center + normal)
	local count = if compact then 3 else 5
	for i = 1, count do
		local angle = i / count * math.pi * 2
		local outward = basis.RightVector * math.cos(angle) + basis.UpVector * math.sin(angle)
		local sideways = normal:Cross(outward)
		for lobe = 1, if compact then 1 else 2 do
			local puff = Shapes.part(parent, "ToonDustPuff", color:Lerp(Color3.new(1, 1, 1), (i % 3) * 0.06))
			puff.Shape = Enum.PartType.Ball
			puff.Size = Vector3.one * 0.35
			puff.Transparency = 0.48
			local offset = sideways * (lobe - 1.5) * 0.65 * strength
			puff.Position = center + outward * 0.45 + offset
			local scale = (1.4 + (i % 3) * 0.22) * strength * (lobe == 1 and 1 or 0.7)
			TweenService:Create(puff, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = center
					+ outward * (2.4 + i % 2) * strength
					+ normal * (0.55 + i % 3 * 0.2) * strength
					+ offset,
				Size = Vector3.new(scale * 1.5, scale * 0.85, scale * 1.15),
			}):Play()
			TweenService
				:Create(puff, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.12), {
					Transparency = 1,
				})
				:Play()
		end
	end
	if compact then
		return
	end
	for i = 1, 4 do
		local angle = i / 4 * math.pi * 2 + 0.3
		local outward = basis.RightVector * math.cos(angle) + basis.UpVector * math.sin(angle)
		local chip = Shapes.part(parent, "DustChip", color:Lerp(Color3.new(0, 0, 0), 0.25))
		chip.Size = Vector3.one * (0.12 + i * 0.035) * strength
		chip.CFrame = CFrame.new(center)
		TweenService:Create(chip, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(center + outward * 1.7 * strength + normal * 1.5 * strength)
				* CFrame.Angles(i, i * 2, i * 3),
		}):Play()
		task.delay(0.18, function()
			if not chip.Parent then
				return
			end
			TweenService
				:Create(chip, TweenInfo.new(0.27, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					CFrame = CFrame.new(center + outward * 3.4 * strength + normal * 0.05)
						* CFrame.Angles(i * 2, i * 3, i),
					Transparency = 1,
				})
				:Play()
		end)
	end
end

return Shapes
