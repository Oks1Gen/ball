--!nonstrict
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local SuperKick = require(Shared.Core.SuperKick)
local ease = require(Shared.Core.KickSequence).ease
local Art = require(script.Parent.SuperKickArt)

local Effects = {}
local up = Vector3.yAxis
local CRIMSON = Color3.fromRGB(246, 12, 55)
local SCARLET = Color3.fromRGB(255, 45, 70)
local CREAM = Color3.fromRGB(255, 236, 218)
local INK = Color3.fromRGB(15, 6, 20)
local WHITE = Color3.fromRGB(255, 246, 232)

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Effects.new(info: any, flight: (number) -> Vector3)
	Art.preload()
	local axis = info.direction
	local right = axis:Cross(up)
	local diameter = Config.ballDiameter(info.world)
	local start = info.startPosition
	local BASE = start - up * (diameter / 2 - 0.06)
	local BODY = start - axis * 1.35 - right * 0.4 + up * 2.15
	local launch = SuperKick.PoseContact
	local runwayEnd = launch + info.duration
	local beamDuration = SuperKick.LandingHold
	local returnStart = runwayEnd + beamDuration
	local landing = flight(info.duration)
	local landingBeamOrigin = landing - up * (diameter / 2)
	local landingBeamWidth, landingBeamHeight = SuperKick.beamSize((landing - start):Dot(axis))
	local group = Instance.new("Folder")
	group.Name = "RareKickEffects_" .. info.userId
	group.Parent = workspace
	local function part(name, color, mat)
		local node = Instance.new("Part")
		node.Name = name
		node.Anchored = true
		node.CanCollide = false
		node.CanTouch = false
		node.CanQuery = false
		node.CastShadow = false
		node.Color = color
		node.Material = mat or Enum.Material.Neon
		node.Transparency = 1
		node:SetAttribute("PartRole", "LocalVisualEffect")
		node.Parent = group
		return node
	end

	local function makePool(name, count, color)
		local result = {}
		for i = 1, count do
			result[i] = part(name, color)
		end
		return result
	end
	local function line(node, a, b, thickness, alpha)
		node.Size = Vector3.new(thickness, thickness, math.max(0.02, (b - a).Magnitude))
		node.CFrame = CFrame.lookAt((a + b) * 0.5, b)
		node.Transparency = alpha
	end
	local function clear(pool)
		for _, node in pool do
			node.Transparency = 1
		end
	end
	local function ring(pool, origin, a, b, radius, alpha, width)
		for i, node in pool do
			local q = (i - 1) * math.pi * 2 / #pool
			local r = i * math.pi * 2 / #pool
			line(
				node,
				origin + radius * (a * math.cos(q) + b * math.sin(q)),
				origin + radius * (a * math.cos(r) + b * math.sin(r)),
				width,
				alpha
			)
		end
	end

	local function frame(parent, color, alpha, z)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = color
		f.BackgroundTransparency = alpha
		f.BorderSizePixel = 0
		f.ZIndex = z
		f.Parent = parent
		return f
	end

	local function ellipse(parent, color, x, y, sx, sy, angle, z)
		local node = frame(parent, color, 0, z)
		node.AnchorPoint = Vector2.new(0.5, 0.5)
		node.Position = UDim2.fromScale(x, y)
		node.Size = UDim2.fromScale(sx, sy)
		node.Rotation = angle or 0
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = node
		return node
	end
	local function bill(name)
		local host = part(name, WHITE)
		host.Size = Vector3.one * 0.045
		local g = Instance.new("BillboardGui")
		g.Enabled = false
		g.AlwaysOnTop = false
		g.LightInfluence = 0
		g.ZIndexBehavior = Enum.ZIndexBehavior.Global
		g.Parent = host
		return host, g
	end

	local function imageSprite(parent, texture, z)
		local image = Instance.new("ImageLabel")
		image.Size = UDim2.fromScale(1, 1)
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Position = UDim2.fromScale(0.5, 0.5)
		image.BackgroundTransparency = 1
		image.BorderSizePixel = 0
		image.ZIndex = z
		image.ImageContent = texture
		image.Parent = parent
		return image
	end
	local function plume(name, kind)
		local host, g = bill(name)
		local dust = kind == "dust"
		local pic = imageSprite(g, Content.none, 2)
		local fallback =
			ellipse(g, if dust then Color3.fromRGB(231, 220, 224) else CRIMSON, 0.50, 0.50, 0.82, 0.59, -15, 1)
		local rim = ellipse(g, if dust then Color3.fromRGB(190, 173, 190) else INK, 0.43, 0.57, 0.93, 0.68, 16, 0)
		return { host = host, g = g, img = pic, dust = dust, fallback = fallback, rim = rim }
	end
	local function makePlumes(label, n, k)
		local collection = {}
		for i = 1, n do
			collection[i] = plume(label, k)
		end
		return collection
	end
	local aura = makePlumes("Red and ink aura", 29)
	local tailPuffs = makePlumes("Ball wake plumes", 32)
	local groundDust = makePlumes("Floor dust", 17, "dust")
	local function mutePlumes(pool)
		for _, v in pool do
			v.g.Enabled = false
		end
	end
	local function paint(p, position, size, alpha, angle, palette)
		if alpha > 0.98 or size < 0.04 then
			p.g.Enabled = false
			return
		end
		p.g.Enabled = true
		p.host.Position = position
		p.g.Size = UDim2.fromScale(size, size * (p.dust and 0.79 or 0.735))
		p.img.ImageTransparency = math.clamp(alpha, 0, 1)
		p.img.Rotation = angle
		local asset = if p.dust then Art.dust elseif palette == "tip" then Art.pink else Art.red
		if asset and asset ~= p.last then
			p.last = asset
			p.img.ImageContent = asset
		end
		p.img.Visible = asset ~= nil
		p.fallback.Visible = asset == nil
		p.rim.Visible = asset == nil
		p.fallback.BackgroundTransparency = alpha
		p.rim.BackgroundTransparency = math.min(1, alpha + 0.13)
	end

	local motes = {}
	for i = 1, 14 do
		local h, g = bill("White hot ember")
		local core = frame(g, CREAM, 0, 2)
		core.AnchorPoint = Vector2.new(0.5, 0.5)
		core.Position = UDim2.fromScale(0.5, 0.5)
		core.Size = UDim2.fromScale(0.63, 0.63)
		core.Rotation = 45
		local diffuse = ellipse(g, SCARLET, 0.5, 0.5, 1, 1, 0, 1)
		diffuse.BackgroundTransparency = 0.51
		local spark = imageSprite(g, Content.none, 4)
		motes[i] = { h = h, g = g, core = core, diffuse = diffuse, spark = spark }
	end
	local function moveMote(m, pos, size, fade, turn, fly)
		m.g.Enabled = fade < 0.98 and size > 0.015
		if not m.g.Enabled then
			return
		end
		m.h.Position = pos
		m.g.Size = UDim2.fromScale(size, size)
		m.core.BackgroundTransparency = fade
		m.core.Rotation = turn
		m.diffuse.BackgroundTransparency = 0.50 + fade * 0.48
		if fly and Art.spark and not m.hasSpark then
			m.spark.ImageContent = Art.spark
			m.hasSpark = true
		end
		m.core.Visible = not fly or not m.hasSpark
		m.diffuse.Visible = not fly or not m.hasSpark
		m.spark.Visible = fly and m.hasSpark == true
		m.spark.ImageTransparency = fade * 0.90
		m.spark.Rotation = turn * 0.8
	end
	local chips = makePool("Ground fragments", 13, Color3.fromRGB(244, 225, 209))
	for _, n in chips do
		n.Material = Enum.Material.SmoothPlastic
	end
	local cracks = makePool("Crimson ground cracks", 27, SCARLET)
	local takeoffArcs = makePool("Two pressure rings", 52, CREAM)
	local compressionArcs = makePool("Ground split rings", 24, SCARLET)
	local function pillars(name)
		local p = {
			halo = part(name .. " outer", CRIMSON),
			inner = part(name .. " inner", SCARLET),
			core = part(name .. " core", CREAM),
			threads = makePool(name .. " streaks", 10, CREAM),
		}
		for _, n in { p.halo, p.inner, p.core } do
			n.Shape = Enum.PartType.Cylinder
		end
		return p
	end
	local kickPillar = pillars("Charging pillar")
	local farPillar = pillars("Landing pillar")
	local function pillar(d, base, age, life, width, length, opacity, steady)
		if age < 0 or age > life then
			d.core.Transparency = 1
			d.halo.Transparency = 1
			d.inner.Transparency = 1
			clear(d.threads)
			return
		end
		local punch, reach
		if steady then
			punch, reach = SuperKick.beamPulse(age)
		else
			punch = ease(age / 0.13) * (1 - ease((age - life * 0.51) / (life * 0.49)))
			reach = math.max(0.25, punch)
		end
		if punch <= 0.003 then
			d.core.Transparency = 1
			d.halo.Transparency = 1
			d.inner.Transparency = 1
			clear(d.threads)
			return
		end
		local rad = width * (0.38 + 0.64 * punch)
		local h = length * reach
		local pos = base + up * h * 0.50
		local cf = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi * 0.5)
		d.halo.CFrame = cf
		d.halo.Size = Vector3.new(h, rad * 2.10, rad * 2.10)
		d.halo.Transparency = 1 - punch * 0.68 * opacity
		d.inner.CFrame = cf
		d.inner.Size = Vector3.new(h * 0.97, rad * 1.19, rad * 1.19)
		d.inner.Transparency = 1 - punch * 0.72 * opacity
		d.core.CFrame = cf
		d.core.Size = Vector3.new(h * 0.97, rad * 0.30, rad * 0.30)
		d.core.Transparency = 1 - punch * 0.88 * opacity
		for i, n in d.threads do
			local theta = i * 2.4 + age * 0.7
			local lane = (right * math.sin(theta) + axis * math.cos(theta)) * rad * (0.30 + 0.50 * (i % 4) / 4)
			local climb = (age * (1.29 + i * 0.047) + i * 0.129) % 1
			local rise = if steady then h * climb * 0.54 else i % 3 * 0.14
			local top = if steady
				then math.min(h, rise + h * (0.31 + 0.22 * (i % 5) / 5))
				else h * (0.57 + 0.40 * (i % 5) / 5)
			line(
				n,
				base + lane + up * rise,
				base + lane + up * top,
				(if steady then 0.20 else 0.063) + (i % 3) * 0.069,
				1 - punch * 0.94 * opacity
			)
		end
	end

	local wakeBranches = {}
	for i = 1, 7 do
		local from = part("Roaming aura head", CRIMSON)
		local rear = part("Roaming aura tail", CRIMSON)
		from.Size = Vector3.one * 0.035
		rear.Size = from.Size
		local a = Instance.new("Attachment")
		local b = Instance.new("Attachment")
		a.Parent, b.Parent = from, rear
		local function strip(border)
			local beam = Instance.new("Beam")
			beam.Parent = from
			beam.Attachment0 = a
			beam.Attachment1 = b
			beam.FaceCamera = true
			beam.Segments = 19
			beam.LightEmission = if border then 0.03 else 0.76
			beam.LightInfluence = 0
			beam.Enabled = false
			beam.Color = if border
				then ColorSequence.new(INK, INK)
				else ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 135, 212)),
					ColorSequenceKeypoint.new(0.34, Color3.fromRGB(255, 26 + i * 4, 90 + i * 6)),
					ColorSequenceKeypoint.new(0.72, Color3.fromRGB(205, 5, 58)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(105, 7, 38)),
				})
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, if border then 0.60 else 0.25),
				NumberSequenceKeypoint.new(0.26, if border then 0.29 else 0.065),
				NumberSequenceKeypoint.new(0.67, if border then 0.31 else 0.30),
				NumberSequenceKeypoint.new(0.87, 0.68),
				NumberSequenceKeypoint.new(1, 1),
			})
			return beam
		end
		wakeBranches[i] = { from = from, rear = rear, border = strip(true), core = strip(false) }
	end
	local landingFumes = makePlumes("Distant pillar surge", 9)
	local landingWave = makePool("Landing pressure front", 24, SCARLET)
	local function restingRibbon(branch, index, age, strength)
		local side = if index % 2 == 0 then -1 else 1
		local root = BASE - axis * 1.52
		local clock = age * (2.8 + index % 4 * 0.43) + index * 2.399963
		local radius = 0.50 + 0.50 * strength
		local branchHeight = 1.18 + index % 4 * 0.31
		local height = 0.20 + index % 5 * 0.56 + 0.24 * math.sin(clock * 0.55)
		local depth = math.sin(index * 2.399963 + age * 0.76) * 0.81
		local foot = root + right * side * (1.51 + index % 3 * 0.26) * radius + up * height + axis * depth
		local finish = foot
			+ right * side * (0.66 + 0.48 * math.sin(clock)) * radius
			+ up * branchHeight * (0.67 + 0.33 * strength)
			- axis * 0.62
		local inTangent = (up * 0.60 + axis * 0.36 + right * side * math.sin(clock) * 0.85).Unit
		local outTangent = (up * 0.82 - axis * 0.28 + right * side * math.cos(clock + 0.62) * 0.75).Unit
		branch.from.CFrame = CFrame.lookAt(foot, foot + inTangent) * CFrame.Angles(0, math.pi / 2, 0)
		branch.rear.CFrame = CFrame.lookAt(finish, finish + outTangent) * CFrame.Angles(0, math.pi / 2, 0)
		local pulse = 0.77 + 0.22 * math.sin(clock * 1.04 + 0.6) ^ 2
		for i, beam in { branch.border, branch.core } do
			local width = (0.17 + 0.11 * (index % 3)) * (if i == 1 then 1 else 0.60) * radius
			beam.Width0, beam.Width1 = width * pulse, width * 0.055
			beam.CurveSize0, beam.CurveSize1 = branchHeight * 0.71, branchHeight * 0.60
			beam.Transparency = NumberSequence.new(1 - strength * (if i == 1 then 0.90 else 0.98) * pulse)
		end
	end
	local function flyingRibbons(t, q, at)
		local active = q >= 0 and t < runwayEnd
		local rest = t - runwayEnd
		local recovery = math.min((info.returnDuration or 1.4) * 0.76, 1.04)
		local afterglow = ease(rest / 0.19) * (1 - ease((t - returnStart) / math.max(0.15, recovery)))
		local flare = math.exp(-math.max(0, q) * 1.55)
		local opening = ease((q - 0.075) / 0.29)
		for i, branch in wakeBranches do
			local resting = afterglow > 0.003 and rest >= 0
			local flying = active and opening > 0.003
			branch.border.Enabled = flying or resting
			branch.core.Enabled = flying or resting
			if flying then
				local seed = i * 2.399963
				local cycle = q * (6.1 + i * 0.71) + seed
				local bulge = math.sin(cycle * 0.75) * 0.5 + 0.5
				local hot = math.abs(math.sin(q * 9.4 + i * 2.22)) ^ 1.4
				local depth = 0.12 + (i % 4) * 0.074 + bulge * 0.19
				local back = flight(math.max(0, q - depth))
				local born = at - axis * (6.55 + i * 0.62 + hot * 7.15)
				back = born:Lerp(back, ease(q / 0.57))
				local orbit = right * math.cos(cycle) + up * math.sin(cycle)
				local curl = right * math.cos(cycle + 1.31 + hot) + up * math.sin(cycle + 1.31 + hot)
				local yaw = right * math.sin(q * 4.8 + seed * 3.1) * (0.53 + hot * 1.37)
				local near = at - axis * (0.89 + 0.13 * (i % 3)) + orbit * (0.52 + hot * 0.59)
				local far = back + curl * (1.35 + i * 0.43 + hot * 2.42) + yaw
				local a = (-axis * 0.82 + orbit * (0.33 + 0.53 * hot)).Unit
				local b = (-axis * 0.66 + curl * (0.71 + 0.42 * bulge)).Unit
				branch.from.CFrame = CFrame.lookAt(near, near + a) * CFrame.Angles(0, math.pi / 2, 0)
				branch.rear.CFrame = CFrame.lookAt(far, far + b) * CFrame.Angles(0, math.pi / 2, 0)
				local density = opening * (0.60 + 0.40 * bulge) * (1 + 0.35 * flare)
				branch.border.Width0 = (0.23 + 0.65 * (i % 3) / 3 + hot * 0.53) * density * 0.63
				branch.border.Width1 = (0.70 + 1.55 * hot + i * 0.15) * density * 0.84
				branch.border.CurveSize0 = 3.4 + hot * 7.9 + flare * 2.6
				branch.border.CurveSize1 = 3.4 + bulge * 8.0
				branch.core.Width0 = branch.border.Width0 * 0.75
				branch.core.Width1 = branch.border.Width1 * 0.65
				branch.core.CurveSize0 = branch.border.CurveSize0
				branch.core.CurveSize1 = branch.border.CurveSize1
			elseif resting then
				restingRibbon(branch, i, rest, afterglow)
			end
		end
	end
	local function surgeAtLanding(t)
		local age = t - runwayEnd
		if age < 0 or age >= beamDuration + SuperKick.BeamFade then
			mutePlumes(landingFumes)
			clear(landingWave)
			return
		end
		local fade = ease(age / 0.15) * (1 - ease((age - beamDuration) / SuperKick.BeamFade))
		local wave = (age % 0.64) / 0.64
		if age < beamDuration then
			ring(
				landingWave,
				landingBeamOrigin + up * 0.065,
				right,
				axis,
				3.5 + 38 * ease(wave),
				0.14 + 0.86 * ease(wave),
				1.22 * (1 - 0.42 * wave)
			)
		else
			clear(landingWave)
		end
		for i, trail in landingFumes do
			local turn = i * 2.399963 + age * (0.95 + i * 0.15)
			local life = (age * (1.10 + 0.15 * (i % 4)) + i * 0.133) % 1
			local radius = 1.3 + life * (2.85 + 0.48 * (i % 3))
			local point = landingBeamOrigin
				+ (right * math.sin(turn) + axis * math.cos(turn)) * radius
				+ up * (life * (7.0 + i * 0.48))
			paint(
				trail,
				point,
				(1.44 + 2.67 * life) * (1 + 0.17 * math.sin(age * 16 + i)),
				1 - fade * (1 - life * 0.83),
				math.cos(turn) * 44,
				if i % 4 == 0 then "tip" else "crimson"
			)
		end
	end

	local function groundEffects(t)
		local dustRise = ease((t - 2.08) / 0.43)
		local dustEnd = ease((t - 6.03) / 1.30)
		local warm = ease((t - 3.61) / 0.29)
		for i, p in groundDust do
			local a = i * 2.399963
			local wx = math.sin(a)
			local wz = math.cos(a)
			local f = (i % 4) / 4
			local d = (2.04 + f * 2.30) * dustRise + math.max(0, t - 2.4) * (0.16 + 0.18 * f) + (warm * 0.81)
			local pos = BASE
				- axis * 0.58
				+ (right * wx + axis * wz) * d
				+ up * (0.38 + f * 0.40 + 0.34 * math.sin(t * 1.65 + i))
			local opacity = 1 - dustRise * (1 - dustEnd) * (0.71 + 0.14 * warm)
			paint(p, pos, (0.92 + f * 1.23 + warm * 0.30) * dustRise, opacity, t * 4 + i * 8, "dust")
		end
		local loose = ease((t - 2.16) / 0.38) * (1 - ease((t - 5.8) / 1.48))
		for i, node in chips do
			local a = i * 2.399963
			local f = (i % 5) / 5
			local q = math.max(0, t - 2.15 - i * 0.043)
			local r = (1.20 + f * 3) * ease(q / 0.72)
			local bob = math.abs(math.sin(q * (4.1 + f))) * math.exp(-q * 1.35) * 2.40
			local sz = 0.21 + f * 0.40
			node.Size = Vector3.new(sz * 0.83, sz, sz * 0.78)
			node.CFrame = CFrame.new(
				BASE - axis * 0.40 + (right * math.cos(a) + axis * math.sin(a)) * r + up * (sz * 0.58 + bob)
			) * CFrame.Angles(i + q * 1.4, i * 0.39 - q * 0.95, i * 0.17)
			node.Transparency = math.clamp(1 - loose, 0, 1)
			node.Color = Color3.fromRGB(242, 229 - math.floor(warm * 40), 225 - math.floor(warm * 20))
		end
		local fracture = ease((t - 2.51) / 0.86) * (1 - ease((t - 6.18) / 1.51))
		if fracture > 0.016 then
			local origin = BASE - axis * 0.18 - up * 0.067
			for row = 0, 8 do
				local a = row * math.pi * 2 / 9
				local dir = right * math.cos(a) + axis * math.sin(a)
				local lean = up:Cross(dir)
				local previous = origin
				for i = 1, 3 do
					local r = 0.48 + i * 0.68
					local after = origin + (dir * r + lean * math.sin(row * 11 + i * 18) * 0.41) * fracture
					line(cracks[row * 3 + i], previous, after, 0.030 + i * 0.003, 1 - fracture * 0.81)
					previous = after
				end
			end
		else
			clear(cracks)
		end
	end
	local function showAura(t)
		local charging = ease((t - 3.59) / 0.57) * (1 - ease((t - (launch - 0.20)) / 0.46))
		-- The body and ball must read cleanly during the prolonged wind-up.
		local strength = 0.47 * charging * (1 - 0.90 * ease((t - 6.05) / 0.55))
		if strength < 0.015 then
			mutePlumes(aura)
			return strength
		end
		local center = BODY - axis * 1.60 - right * 1.75 + up * 0.46
		for i, sprite in aura do
			local seed = i * 0.317
			local pass = (t * (0.65 + (i % 3) * 0.12) + seed) % 1
			local yaw = seed * 11 + t * (0.9 + (i % 3) * 0.12)
			local row = (i % 5) / 5
			local side = math.cos(yaw) * (1.57 + 0.73 * row)
			local forward = math.sin(yaw) * (0.94 + 0.60 * row)
			local lift = mix(-2.27, 3.05, pass)
			local beat = 0.90 + 0.15 * math.sin(t * 6.4 + i * 1.3)
			local pos = center + right * side + axis * forward + up * lift
			local alpha = 1 - strength * (0.94 - 0.64 * ease((pass - 0.79) / 0.20))
			paint(
				sprite,
				pos,
				(1.40 + row * 1.55) * beat * (0.80 + 0.20 * strength),
				alpha,
				math.sin(yaw * 1.1) * 36,
				"crimson"
			)
		end
		return strength
	end
	local function showWake(t, q, pos)
		if q < 0 or t > runwayEnd + 0.11 then
			mutePlumes(tailPuffs)
			return
		end
		local fadeIn = ease((q - 0.10) / 0.38)
		local fadeOut = 1 - ease((t - runwayEnd) / 0.12)
		local chase = ease((q - 2.4) / 0.6)
		local clearance = 0.58 + (0.82 + diameter * 0.5) * chase
		for i, sprite in tailPuffs do
			local u = (i - 1) / #tailPuffs
			local w = flight(q - 0.57 * u)
			local angle = i * 2.399963 + q * (5.7 + (i % 4) * 0.63)
			local storm = (0.5 + 0.5 * math.sin(q * (8.25 + i % 4) + i * 2.02)) ^ 1.7
			local spread = 0.11 + u ^ 0.73 * (1.55 + storm * 4.18) + (i % 6 == 0 and 1.12 or 0)
			local trailStretch = math.max(0, u * 0.57 - q)
			local birth = pos - axis * (0.98 + u * (10.8 + q * 17))
			local history = w - axis * (clearance + trailStretch * 29)
			local center = birth:Lerp(history, ease((q - 0.20) / 0.51))
			local point = center
				+ right * math.sin(angle) * spread
				+ up * (math.cos(angle) * spread + 0.29 + u ^ 1.45 * storm * 0.91)
			local size = (1.18 + u * 3.96 + storm * 1.62)
				* (1 - chase * 0.34 * (1 - u))
				* (0.75 + 0.25 * fadeIn)
				* (0.78 + 0.22 * math.sin(i * 1.69 + q * 6) ^ 2)
			local age = 1 - fadeIn * fadeOut * (0.91 - 0.64 * u ^ 1.16) * (0.92 - 0.13 * math.sin(q * 6.2 + i * 2.5))
			paint(
				sprite,
				point,
				size,
				age,
				14 + math.sin(angle) * 49 + storm * 17,
				if i <= 10 then "tip" else "crimson"
			)
		end
	end
	local function showMotes(t, q, point, strength)
		local fly = q >= 0 and t < runwayEnd
		local alpha = if fly then 1 - 0.73 * ease((q - 0.05) / 0.24) else 1 - strength * 0.96
		for i, m in motes do
			local seed = i * 0.199
			local at = t * (1.5 + i % 3 * 0.18) + seed
			local theta = i * 2.39996 + t * (2.20 + i % 4 * 0.4)
			local rim = 0.40 + (i % 7) * 0.14
			local pos = if fly
				then point
					- axis * (0.30 + 3.14 * (at % 1))
					+ right * math.cos(theta) * rim
					+ up * math.sin(theta) * rim * 0.66
				else BODY
					- axis * 0.49
					+ right * math.sin(theta) * (1.70 + rim)
					+ axis * math.cos(theta) * 0.83
					+ up * (at % 1 * 4.18 - 2.31)
			local pulse = (0.6 + 0.4 * math.sin(t * 12 + i) ^ 2)
			moveMote(
				m,
				pos,
				(if fly then 0.17 + rim * 0.28 else (0.36 + rim * 0.77)) * pulse,
				math.min(1, alpha + (i % 4) * 0.075),
				i * 13 + t * 70,
				fly
			)
		end
	end
	local function ringWindow(t, windowStart, life, pool, point)
		local age = t - windowStart
		if age < 0 or age >= life then
			for _, node in pool do
				node.Transparency = 1
			end
			return
		end
		for i, node in pool do
			local set = math.floor((i - 1) / 26)
			local index = (i - 1) % 26
			local a = age - set * 0.099
			if a < 0 then
				node.Transparency = 1
			else
				local phase = math.clamp(a / life, 0, 1)
				local radius = 0.78 + a * 6.25
				local middle = point - axis * (0.68 + set * 1.95 + a * 3.7) + up * (0.06 + set * 0.11)
				local b = index * math.pi * 2 / 26
				local e = (index + 1) * math.pi * 2 / 26
				line(
					node,
					middle + radius * (right * math.cos(b) + up * math.sin(b)),
					middle + radius * (right * math.cos(e) + up * math.sin(e)),
					0.077 + phase * 0.115,
					math.min(1, 0.045 + phase ^ 0.76 * 0.93)
				)
			end
		end
	end

	return {
		update = function(age: number, position: Vector3, enabled: boolean)
			if not enabled then
				group.Parent = nil
				return
			end
			group.Parent = workspace
			age = SuperKick.presentationTime(age)
			local flightAge = age - launch
			groundEffects(age)
			local strength = showAura(age)
			showWake(age, flightAge, position)
			flyingRibbons(age, flightAge, position)
			surgeAtLanding(age)
			showMotes(age, flightAge, position, strength)
			pillar(kickPillar, BASE - axis * 0.61, age - 3.65, 0.89, 2.08, 40, 1)
			pillar(
				farPillar,
				landingBeamOrigin,
				age - runwayEnd,
				beamDuration + SuperKick.BeamFade,
				landingBeamWidth,
				landingBeamHeight,
				1,
				true
			)
			ringWindow(age, launch, 0.49, takeoffArcs, position)
			local charge = age - 3.67
			if charge >= 0 and charge < 0.69 then
				ring(
					compressionArcs,
					BASE - up * 0.08,
					right,
					axis,
					1 + charge * 11,
					0.15 + 0.85 * ease(charge / 0.66),
					0.045
				)
			else
				clear(compressionArcs)
			end
		end,
		destroy = function()
			group:Destroy()
		end,
	}
end

return Effects
