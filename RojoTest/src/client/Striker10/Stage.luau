--!nonstrict
-- Striker10 • authored camera, face and aura, sampled by the flight controller.
local Shared = game.ReplicatedStorage.Shared
local runout = require(script.Parent.Runout)
local SuperKick = require(Shared.Core.SuperKick)
local Config = require(Shared.GameConfig)
local Balls = require(Shared.BallVisuals)
local Art = require(script.Parent.Parent.SuperKickArt)
local striker = require(script.Parent.Rig)
local inkPlate = require(script.Parent.Shadow)
local Lighting = game:GetService("Lighting")
local V, C, CF = Vector3.new, Color3.fromRGB, CFrame.new
local sin, cos, pi = math.sin, math.cos, math.pi
local up = Vector3.yAxis
local function ease(a, b, x)
	local v = math.clamp((x - a) / (b - a), 0, 1)
	return v * v * (3 - 2 * v)
end
local function pulse(t, c, w)
	return ease(c - w * 0.3, c, t) * ease(c + w, c, t)
end
local function add(kind, parent, values)
	local obj = Instance.new(kind)
	for k, v in values do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end
-- Piecewise speed ramps preserve the contact and the four authored hold poses.
local function stageTime(u)
	if u < 0.65 then
		return 0.69 * u / 0.65
	end
	if u < 1.4 then
		return 0.69 + 0.54 * (u - 0.65) / 0.75
	end
	if u < 2.5 then
		return 1.23 + 0.85 * (u - 1.4) / 1.1
	end
	if u < 4.5 then
		return 2.08 + 0.47 * (u - 2.5) / 2
	end
	if u < 6.1 then
		local v = (u - 4.5) / 1.6
		return 2.55 + 0.74 * (0.5 * v + 0.5 * v ^ 3)
	end
	if u < 6.7 then
		local v = (u - 6.1) / 0.6
		return 3.29 + 0.36 * (0.37 * v + 0.63 * v ^ 2.7)
	end
	if u < 6.85 then
		return 3.65 + 0.085 * (u - 6.7) / 0.15
	end
	if u < 7.9 then
		local v = (u - 6.85) / 1.05
		return 3.735 + 0.535 * (0.38 * v + 0.62 * v ^ 3.1)
	end
	if u < 8.8 then
		return 4.27 + 1.065 * (u - 7.9) / 0.90
	end
	return 5.335 + 1.065 * (u - 8.8) / 0.9
end

local function setup(s, info, camera, pg)
	local y = info.groundY
	local axis = info.direction
	local right = axis:Cross(up).Unit
	local start = Vector3.new(info.startPosition.X, y + 0.702, info.startPosition.Z)
	local pos = start - right * 0.48786 - axis * 1.70874684 - up * 0.7
	local stage = CFrame.fromMatrix(pos, -right, up, axis)
	local group = s.group
	local model, set = striker.acquire(s, group, stage)
	local ball = Balls.create(info.stone, 1.4, info.world)
	ball.Parent = group
	local shotScale = ball:GetScale()
	local scaleRatio = Config.ballDiameter(info.world) / 1.4
	local radius = 0.7
	local hit = start - axis * radius
	local function at(x, h, z)
		return pos + right * x + up * h + axis * z
	end
	local magenta = C(255, 1, 90)
	local pink = C(255, 31, 153)
	local sky = C(28, 186, 255)
	local blue = C(21, 53, 255)
	local white = C(255, 232, 248)
	local ink = C(10, 0, 24)
	local cyan = C(10, 255, 234)
	local function mountPlane(name, w, h, pixels)
		local p = add("Part", group, {
			Name = name,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Transparency = 1,
			Size = V(w, h, 0.01),
		})
		p:SetAttribute("PartRole", "LocalVisualEffect")
		local surface = add(
			"SurfaceGui",
			p,
			{ CanvasSize = Vector2.new(pixels, pixels), LightInfluence = 0, Face = Enum.NormalId.Front }
		)
		return p, surface
	end
	local function stamp(surface, art, z)
		return add("ImageLabel", surface, {
			BackgroundTransparency = 1,
			ImageContent = Content.fromObject(art),
			Size = UDim2.fromScale(1, 1),
			ZIndex = z,
		})
	end
	local veil, spiritSurface = mountPlane("Shadow", 15, 12, 1024)
	local spirit = stamp(spiritSurface, inkPlate(s), 1)
	local rocks = {}
	for i = 1, 56 do
		local stone = add(if i % 3 == 1 then "WedgePart" else "Part", group, {
			Name = "Fracture",
			Color = if i % 3 == 0 then C(39, 7, 37) else C(9, 4, 29),
			Material = Enum.Material.Slate,
			CastShadow = false,
			Anchored = true,
			CanQuery = false,
			CanTouch = false,
			CanCollide = false,
			Transparency = 1,
		})
		stone:SetAttribute("PartRole", "LocalVisualEffect")
		rocks[i] = stone
	end
	local spark = Art.sparkOnly()
	local athlete = add(
		"Highlight",
		group,
		{ Adornee = model, FillColor = magenta, OutlineColor = pink, DepthMode = Enum.HighlightDepthMode.Occluded }
	)
	local orb = add("Highlight", group, {
		Adornee = ball,
		FillColor = sky,
		OutlineColor = white,
		FillTransparency = 0.94,
		DepthMode = Enum.HighlightDepthMode.Occluded,
	})
	local fx = add("Part", group, {
		Name = "BeamAnchor",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		CFrame = stage,
		Size = V(0.1, 0.1, 0.1),
	})
	fx:SetAttribute("PartRole", "LocalVisualEffect")
	local source = add("Attachment", fx, {})
	local lamp = add("PointLight", source, { Color = pink, Brightness = 4, Range = 6 })
	local flash = add("BloomEffect", nil, { Threshold = 0.60, Size = 45, Intensity = 1.52 })
	local grade = add("ColorCorrectionEffect", nil, {})
	s.flash = flash
	s.grade = grade
	local gui, reveal = s.gui, s.reveal
	local function activate()
		group.Parent = workspace
		gui.Parent = pg
		flash.Parent = camera
		grade.Parent = camera
	end
	local function full(z, col)
		return add("Frame", gui, {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = col,
			BackgroundTransparency = 1,
			ZIndex = z,
		})
	end
	local wash = full(12, white)
	local lightMap = assert(
		game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(128, 128) }),
		"No light texture"
	)
	s.lightMap = lightMap
	local rgba = buffer.create(128 * 128 * 4)
	for row = 0, 127 do
		for x = 0, 127 do
			local d = math.sqrt((x - 63.5) ^ 2 + (row - 63.5) ^ 2) / 64
			local a = math.max(0, 1 - d) ^ 3.4
			buffer.writeu32(rgba, 4 * (x + row * 128), 16777215 + math.floor(a * 255) * 16777216)
		end
	end
	lightMap:WritePixelsBuffer(Vector2.zero, Vector2.new(128, 128), rgba)
	local halos = {}
	for i = 1, 13 do
		halos[i] = add("ImageLabel", gui, {
			ImageContent = Content.fromObject(lightMap),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
		})
	end
	local rng = Random.new(771)
	local speed, spots, labels = {}, {}, {}
	local gradient = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.65, 0),
		NumberSequenceKeypoint.new(1, 0.86),
	})
	for i = 1, 123 do
		local outer = full(4, if i % 3 == 0 then ink else pink)
		outer.AnchorPoint = Vector2.new(0.5, 0.5)
		add("UIGradient", outer, { Transparency = gradient })
		speed[i] = { outer, rng:NextNumber(0, 2 * pi), rng:NextNumber(), rng:NextNumber(0.3, 0.96) }
	end
	for i = 1, if spark then 10 else 0 do
		spots[i] = add(
			"ImageLabel",
			gui,
			{ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9, ImageContent = spark }
		)
	end
	for i = 1, 52 do
		local l = add("TextLabel", gui, {
			Font = Enum.Font.GothamBlack,
			Text = ({ "10", "×5", "01", "100", "×", "5", "01", "7" })[i % 8 + 1],
			TextScaled = true,
			TextColor3 = white,
			TextStrokeColor3 = magenta,
			BackgroundTransparency = 1,
			ZIndex = 3,
			AnchorPoint = Vector2.new(0.5, 0.5),
		})
		labels[i] = l
	end
	-- A glow, ink outline and bright core share a single pair of endpoints.
	local beams, paths, colors, fades = {}, {}, {}, {}
	for i = 0, 128 do
		fades[i] = NumberSequence.new(1 - i / 128)
	end
	local used, count, pathCount = 0, 0, 0
	-- Ignore single spikes. In sustained slow frames, combine the bloom
	-- and color pass, keeping every stroke, eye highlight and impact cue.
	local reduced = false
	local slow, fast, previousTime = 0, 0, nil
	local period = 1 / 60
	local function budget(t)
		local dt = if previousTime then t - previousTime else 0
		previousTime = t
		period += (math.min(0.08, math.max(dt, 0)) - period) * 0.22
		slow = if period > 1 / 37 then slow + 1 else 0
		fast = if period < 1 / 48 then fast + 1 else 0
		if reduced and fast >= 24 then
			reduced = false
		elseif not reduced and slow >= 4 then
			reduced = true
		else
			return
		end
		for i = 83, #speed do
			speed[i][1].Visible = not reduced
		end
	end
	local lastA, lastB, lastD, lastE
	local function attach(node, pt, d)
		if not d or d.Magnitude < 0.001 then
			node.WorldPosition = pt
			return 0
		end
		local x = d.Unit
		local z = x:Cross(if math.abs(x.Y) > 0.95 then right else up).Unit
		node.WorldCFrame = CFrame.fromMatrix(pt, x, z:Cross(x), z)
		return d.Magnitude
	end
	local function finishBeams()
		for i = count + 1, used do
			beams[i].line.Enabled = false
		end
		used, count, pathCount = count, 0, 0
		table.clear(colors)
	end
	-- Reject only if both endpoints and both Bezier handles lie outside
	-- the same frustum plane. Leave room for width, bloom and camera roll.
	local lens, tanX, tanY
	local function clip(p, margin)
		local v = lens:PointToObjectSpace(p)
		local depth = math.max(0, -v.Z)
		local limitX, limitY = depth * tanX + margin, depth * tanY + margin
		return (if v.X < -limitX then 1 elseif v.X > limitX then 2 else 0)
			+ (if v.Y < -limitY then 4 elseif v.Y > limitY then 8 else 0)
			+ (if v.Z > margin then 16 else 0)
	end
	local function outside(a, b, w, d, e)
		if not lens then
			return false
		end
		local m = w + 0.15
		local common = clip(a, m)
		if common == 0 then
			return false
		end
		common = bit32.band(common, clip(b, m))
		if common ~= 0 and d then
			common = bit32.band(common, clip(a + d, m))
		end
		if common ~= 0 and e then
			common = bit32.band(common, clip(b - e, m))
		end
		return common ~= 0
	end
	local function ribbon(a, b, w0, w1, col, opacity, tangent0, tangent1, glare)
		if opacity < 0.015 or w0 + w1 < 0.003 then
			return
		end
		local path = paths[pathCount]
		if not path or a ~= lastA or b ~= lastB or tangent0 ~= lastD or tangent1 ~= lastE then
			pathCount += 1
			path = paths[pathCount]
			if not path then
				path = { a = add("Attachment", fx, {}), b = add("Attachment", fx, {}) }
				paths[pathCount] = path
			end
			lastA, lastB, lastD, lastE = a, b, tangent0, tangent1
			path.d = attach(path.a, a, tangent0)
			path.e = attach(path.b, b, tangent1)
		end
		count += 1
		local item = beams[count]
		if not item then
			item = { line = add("Beam", fx, { FaceCamera = true, LightInfluence = 0 }) }
			beams[count] = item
		end
		local line = item.line
		if count > used then
			line.Enabled = true
		end
		if path ~= item.path then
			line.Attachment0, line.Attachment1 = path.a, path.b
			item.path = path
		end
		local segments = if tangent0 or tangent1 then (if reduced then 7 else 10) else 1
		if item.segments ~= segments then
			line.Segments = segments
			item.segments = segments
		end
		if segments > 1 then
			line.CurveSize0, line.CurveSize1 = path.d, path.e
		end
		line.Width0, line.Width1 = w0, w1
		if item.color ~= col then
			colors[col] = colors[col] or ColorSequence.new(col)
			line.Color = colors[col]
			line.LightEmission = if col == ink then 0 else 0.44
			item.color = col
		end
		local index = math.clamp(math.round(opacity * 128), 0, 128)
		if item.alpha ~= index then
			line.Transparency = fades[index]
			item.alpha = index
		end
		local brightness = glare or (if col == ink then 1 else 4)
		if item.brightness ~= brightness then
			line.Brightness = brightness
			item.brightness = brightness
		end
	end
	local function stroke(a, b, width, col, strength, d, e, solid)
		if strength < 0.015 or outside(a, b, width * 2.7, d, e) then
			return
		end
		if solid then
			ribbon(a, b, width * 2.7, 0.024, ink, strength, d, e, 1)
		end
		if reduced then
			ribbon(a, b, width * 1.22, 0.011, col, strength, d, e, 4.4)
		else
			ribbon(a, b, width * 2, 0.011, col, strength * 0.34, d, e, 5)
			ribbon(a, b, width, 0.01, col, strength, d, e, 3.5)
		end
		ribbon(a, b, width * 0.34, 0.006, white, strength * 0.94, d, e, 5)
	end
	local function arc(center, x, z, rad, angle, length, width, col, alpha, high)
		local b = angle + length
		local function atAngle(a)
			return x * cos(a) + z * sin(a)
		end
		local size = rad * 4 / 3 * math.tan(length * 0.25)
		local p = center + atAngle(angle) * rad
		local q = center + atAngle(b) * rad + up * high
		stroke(
			p,
			q,
			width,
			col,
			alpha,
			atAngle(angle + pi / 2) * size + up * high * 0.28,
			atAngle(b + pi / 2) * size + up * high * 0.28,
			true
		)
	end
	local function bolt(p, q, width, color, t, id, strength)
		if strength < 0.015 or outside(p, q, width + 0.65) then
			return
		end
		local prev = p
		local steps = if reduced then 5 else 7
		for k = 1, steps do
			local u = k / steps
			local a = k * 25.8 + id * 22.3 + math.floor(t * 22) * 1.46
			local d = (right * sin(a) + up * cos(2.5 * a) + axis * cos(a)) * 0.34 * sin(pi * u)
			local dest = p:Lerp(q, u) + d
			ribbon(prev, dest, width * (1 - 0.5 * u), width * 0.65, color, strength, nil, nil, 4)
			ribbon(prev, dest, width * 0.34, 0.014, white, strength, nil, nil, 6)
			prev = dest
		end
	end
	local continueShot = runout(s, info, camera, {
		ribbon = ribbon,
		athlete = athlete,
		model = model,
		pose = set,
		stroke = stroke,
		arc = arc,
		bolt = bolt,
		rocks = rocks,
		speed = speed,
		halos = halos,
		spots = spots,
		veil = veil,
		spirit = spirit,
		surface = spiritSurface,
		source = source,
		lamp = lamp,
		orb = orb,
		wash = wash,
	})
	local handoff = false
	local labelsVisible = true
	local function frame(uTime, livePosition, followCF, followFocus, followFov)
		budget(uTime)
		if uTime >= SuperKick.FlightCut then
			if not handoff then
				handoff = true
				lens = nil
				orb.Adornee = s.liveBall
				set(542)
				ball:Destroy()
				for _, item in labels do
					item.Visible = false
				end
			end

			continueShot(uTime, livePosition, followCF, followFocus, followFov)
			finishBeams()
			return
		end
		local t = stageTime(uTime)
		local bitFrame = math.clamp(math.floor(uTime * 60 + 0.5), 0, 581)
		reveal(uTime, camera.ViewportSize)
		local dt = t - 3.65
		local headCF, bootCF, viewCF, ballCF, viewFov = set(bitFrame)
		local head = { CFrame = headCF, Position = headCF.Position }
		local foot = { CFrame = bootCF, Position = bootCF.Position }
		local bp = ballCF.Position
		local z = (bp - start):Dot(axis)
		-- Match the authored lens and proxy to the live flight before the cut.
		local blend = ease(9.08, SuperKick.FlightCut, uTime)
		if uTime >= 7.9 then
			local shift = livePosition - bp
			viewCF += shift
			ballCF += shift
			bp = livePosition
		end
		if blend > 0 then
			ball:ScaleTo(shotScale * (1 + (scaleRatio - 1) * blend))
		end
		local tangent = (axis + up * (0.334 - 0.00448 * z)).Unit
		local normal = right:Cross(tangent)
		if normal.Y < 0 then
			normal = -normal
		end
		ball:PivotTo(ballCF)
		local flame = ease(3.02, 3.21, uTime)
		local omen = ease(3.23, 3.81, uTime)
		local eyePulse = pulse(uTime, 3.14, 0.42)
		local giant = ease(4.49, 4.83, uTime) * ease(6.07, 5.61, uTime)
		local weight = math.max(ease(1.37, 2.38, uTime) * ease(2.87, 2.46, uTime) * 0.44, giant)
		camera.CameraType = Enum.CameraType.Scriptable
		local eye = viewCF.Position
		local target = eye + viewCF.LookVector * math.max(1, (eye - pos).Magnitude)
		local focus = headCF.Position
		local portrait = uTime >= 2.5 and uTime < 4.5
		local charge = ease(-0.12, 0.33, t) * ease(3.63, 3.36, t)
		local rush = ease(3.655, 3.75, t) * ease(6.37, 5.23, t)
		local slam = pulse(t, 3.728, 0.205)
		local beat = 0
		for _, k in { 0.19, 0.69, 1, 1.25, 1.61, 2.10, 2.58, 2.96, 3.32, 3.74, 4.235, 4.84, 5.34 } do
			beat += pulse(t, k, 0.142)
		end
		camera.CFrame = viewCF
		-- Past launch the lens follows the ball far away from the starting rig.
		-- A focus thousands of studs beyond it can cull the whole foreground.
		camera.Focus = CF(if uTime >= 7.9 then bp else target)
		camera.FieldOfView = viewFov
		local x, ycam = camera.CFrame.RightVector, camera.CFrame.UpVector
		local forward = camera.CFrame.LookVector
		local window = camera.ViewportSize
		lens = viewCF
		tanY = math.tan(math.rad(viewFov) * 0.5) * 1.12
		tanX = tanY * window.X / math.max(window.Y, 1)
		local function screen(worldPoint)
			local projected = camera:WorldToViewportPoint(worldPoint)
			return Vector2.new(projected.X, projected.Y)
		end
		local pinkPhase = ease(0.55, 0.92, t) * ease(3.82, 3.65, t)
		local color = sky:Lerp(magenta, pinkPhase)
		local other = blue:Lerp(pink, pinkPhase)
		local night = ease(5.57, 5.25, t)
		local wind = 0.68 + 0.32 * sin(t * 17.7) ^ 2
		local freeze = dt > 0.013 and dt < 0.055
		Lighting.ClockTime = s.clock + (1 - s.clock) * night
		Lighting.ExposureCompensation = s.exposure - 0.72 * night
		flash.Intensity = 0.9 + charge * 0.76 + beat * 0.4 + slam * 0.61
		grade.TintColor = C(255, 255, 255):Lerp(
			C(162, 185, 255):Lerp(C(255, 161, 205), pinkPhase),
			night * (if portrait then 0.12 else 0.42)
		)
		grade.Contrast = if freeze then 1.65 else 0.12 * night + 0.04
		grade.Saturation = if freeze then -1 else 0.27
		grade.Brightness = if freeze then 0.08 else 0.024 + slam * 0.17
		source.WorldPosition = if portrait
			then head.Position + head.CFrame.LookVector * 1.72 + up * 0.12
			else if dt > 0 then bp + normal * 0.38 else at(1.37, 3, 0.97)
		lamp.Color = if portrait then C(251, 218, 216):Lerp(C(112, 234, 255), flame * 0.32) else color:Lerp(white, 0.13)
		lamp.Brightness = if portrait then 1.56 + 0.72 * flame + eyePulse else 0.6 + 2.42 * wind + beat * 0.88

		athlete.OutlineColor = color
		athlete.FillTransparency = if portrait then 1 else 0.982 - charge * 0.089
		athlete.OutlineTransparency = 0.31 - 0.26 * charge

		orb.OutlineColor = color

		if t >= 3.29 and dt < 0.014 then
			local heat = ease(3.28, 3.54, t) * (0.76 + 0.24 * wind)
			local heel = foot.Position
			local contact = hit + up * 0.17 - forward * 0.59
			for i = 1, 13 do
				local a = i * 2.39 + t * 14.8
				local perp = right * cos(a) + up * sin(a)
				local tip = heel + perp * 0.32 + axis * 0.19
				local c = if i % 3 == 0 then white else color
				ribbon(
					tip,
					tip - axis * (0.77 + i * 0.184) + perp * 0.55,
					0.061 + i % 3 * 0.033,
					0.003,
					c,
					heat * 0.76,
					perp * 0.27,
					-axis * 0.81,
					7
				)
			end
			for i = 1, 5 do
				arc(
					heel + axis * (i * 0.063 - 0.12),
					up,
					right,
					0.35 + i * 0.031,
					t * 21 + 2.4 * i,
					2.77,
					0.039,
					color,
					heat,
					0.08
				)
			end
			for i = 1, 19 do
				local a = i * 2.39 + t * 2.1
				local ray = x * cos(a) + ycam * sin(a)
				local fraction = (t * 4.43 + i * 0.31) % 1
				local anchor = contact + ray * (0.37 + fraction * 1.65)
				ribbon(
					anchor,
					anchor + ray * (0.11 + 0.45 * fraction),
					0.018,
					0.002,
					if i % 2 == 0 then white else color,
					heat * 0.77,
					nil,
					nil,
					6
				)
			end
			if dt >= 0 then
				for i = 1, 25 do
					local a = i * 2.39
					local ray = x * cos(a) + ycam * sin(a)
					local size = if i % 7 == 0 then 1.6 else 0.17 + 0.073 * (i % 9)
					ribbon(
						contact,
						contact + ray * size,
						0.03 + (i % 4) * 0.022,
						0.001,
						if i % 2 == 0 then white else sky,
						1,
						nil,
						nil,
						10
					)
				end
			end
		end
		if t < 3.65 then
			local coil = charge * (0.48 + 0.52 * ease(0.08, 1.4, t))
			local body = at(0, 2.01, 0)
			local sole = foot.Position
			if portrait then
				body = focus + forward * 4.85
			end
			local prevCharge = charge
			charge *= 1 - 0.76 * giant
			for i = 1, 13 do
				local wave = (t * 1.71 + i * 0.29) % 1
				arc(
					at(0, 0.05 + 0.25 * wave, 0),
					right,
					axis,
					0.61 + wave * 4.44,
					2.39 * i + t * 6,
					2.54,
					0.041 + 0.047 * wind,
					if i % 3 == 0 then white else color,
					charge * (1 - wave ^ 0.72),
					0.04
				)
			end
			for i = 1, 15 do
				local q = (i * 0.279 + t * 0.95) % 1
				local theta = i * 2.39 + t * (3.26 + i % 4)
				local rad = 1.84 + q * 1.71
				local h = 0.11 + q * 3.94
				local center = at(0, h, 0)
				if portrait then
					center += forward * 4.5
				end
				if t > 1.64 then
					center += forward * (3.94 * ease(1.64, 2.03, t))
				end
				if t < 0.69 then
					center += forward * 3.72
				end
				local vert = up * (0.67 * sin(i * 1.73))
				local width = (0.048 + 0.16 * (i % 4 == 0 and 1 or 0)) * (0.36 + 0.73 * wind)
				arc(
					center,
					right + vert,
					axis,
					rad,
					theta,
					2.95,
					width,
					if i % 3 == 0 then other else color,
					coil,
					1.04
				)
			end
			for i = 1, if reduced then 10 else 15 do
				local a = i * 2.4 + t * 3.1
				local wave = (i * 0.164 + t * 1.95) % 1
				local dir = right * cos(a) + axis * sin(a)
				local p = pos + dir * 1.3 + forward * (if portrait then 7.4 elseif t > 2.55 then 3.86 else 1.86)
				local q = p + dir * (1.73 + wave) + up * (2.9 + wave * 4)
				bolt(p, q, 0.064 + wind * 0.052, color, t, i, charge * (1 - wave * 0.82))
			end
			for i = 1, 14 do
				local w = (i * 0.213 + t * 1.23) % 1
				local mid = body + forward * 3.66 + up * (w * 8 - 3.17)
				if t < 0.69 then
					mid += up * 0.98
				end
				local dir = x + up * (0.34 * sin(i * 0.88))
				stroke(
					mid - dir * 8,
					mid + dir * 9,
					0.035 + 0.13 * (1 - w),
					color,
					charge * wind,
					dir * 6 + up * sin(t * 8 + i),
					dir * 7 - up * cos(t * 10 + i),
					true
				)
			end
			for i = 1, 17 do
				local w = (i * 0.279 + t * 2.17) % 1
				local a = i * 2.51 + t * 4.29
				local dir = right * cos(a) + axis * sin(a)
				local edge = pos
					+ dir * (1.4 + w * 1.3)
					+ forward * (if portrait then 7.4 elseif t > 2.55 then 4.12 else 2.75)
				local apex = edge + up * (1.35 + 4.4 * w) + dir * 1.65
				stroke(
					edge,
					apex,
					0.13 + 0.24 * (1 - w),
					color,
					charge * wind,
					up * 2 - dir * 0.47,
					up * 1.71 + dir * 1.45,
					true
				)
			end
			for i = 1, 6 do
				local a = i * 1.039 + 11 * t
				local r = right * cos(a) + up * sin(a)
				stroke(
					sole + r * 0.24,
					sole - axis * (1.43 + i * 0.28) + r * 1.44,
					0.084,
					color,
					charge,
					r * 1.2,
					-axis * 1.2,
					false
				)
			end
			charge = prevCharge
		else
			local age = math.max(0.001, dt)
			local power = ease(0.011, 0.068, age) * ease(0.66, 0.16, age)
			for i = 1, 36 do
				local a = i * 2.393 + t * 0.18
				local ray = x * cos(a) + ycam * sin(a)
				local offset = (0.08 + age * 7)
				local col = if i % 3 == 0 then ink elseif i % 2 == 0 then sky else white
				ribbon(
					hit + ray * offset - forward * 0.27,
					hit + ray * (offset + 1.51 + (i % 7) * 0.98) + forward * 1.15,
					0.016 + i % 6 * 0.026,
					0.002,
					col,
					if freeze then 1 else power,
					nil,
					nil,
					6
				)
			end
			for i = 1, 9 do
				local theta = i * 2.417 + t * 0.8
				local dir = x * cos(theta) + ycam * sin(theta)
				bolt(
					hit + dir * age * 6,
					hit + dir * (1.26 + math.min(age * 21, 6.6)),
					0.08,
					if i % 2 == 0 then sky else pink,
					t,
					i,
					power
				)
			end
			for i = 1, 24 do
				local a = i * 2.39 + t * 0.32
				local d = up * sin(a) + right * cos(a)
				local tip = hit + d * (0.29 + math.min(age * 32, 7.88)) + axis * sin(i * 4.57) * 4.41
				stroke(
					hit + d * 0.25,
					tip,
					0.11 + (i % 5) * 0.045,
					if i % 3 == 0 then sky else magenta,
					power,
					d * 3.5 + axis * 0.46,
					d * 2.14 - axis * 1.5,
					true
				)
			end
			for i = 1, 10 do
				arc(
					hit + axis * (age - 1) * 0.32,
					up,
					right,
					0.43 + age * (7.6 + i * 0.76),
					i * 2.4 + age * 7.7,
					2.9,
					0.13,
					if i % 2 == 0 then sky else pink,
					power,
					0
				)
			end
			for i = 1, 16 do
				local a = i * 2.4 + t * 5.2
				local d = normal * cos(a) + right * sin(a)
				local L = math.min(z * 0.83, 12 + i * 0.54)
				if L > 0.075 then
					if t >= 4.24 and t < 5.34 then
						local dir = x * cos(a) + ycam * sin(a)
						local turn = ycam * cos(a) - x * sin(a)
						stroke(
							bp + dir * 0.39 + forward * 0.06,
							bp + dir * 4.48 + forward * 2.34 + turn * 4.2,
							0.085 + (i % 3) * 0.035,
							if i % 4 == 0 then blue else sky,
							0.83,
							dir * 2.22,
							turn * 4,
							true
						)
					else
						local from = bp - d * 0.28 - tangent * 0.29
						local spread = 0.45 + 1.3 * ease(0.12, 0.6, age)
						stroke(
							from,
							bp - tangent * L + d * spread,
							0.09 + 0.052 * (i % 4),
							if i % 5 == 0 then pink else sky,
							0.95,
							d * spread - tangent * L * 0.27,
							d * spread - tangent * L * 0.36,
							true
						)
					end
				end
			end
			if t >= 4.24 then
				for i = 1, 43 do
					local theta = i * 2.399
					local q = (t * 2.53 + i * 0.347) % 1
					local d = x * cos(theta) + ycam * sin(theta)
					local p = bp + d * (2.21 + i % 4 * 0.59) + forward * (17 - 21 * q)
					ribbon(
						p,
						p + forward * 13,
						0.05 + q * 0.17,
						0,
						if i % 4 == 0 then white else sky,
						rush * 0.74,
						nil,
						nil,
						4
					)
				end
				for i = 1, 14 do
					local q = (t * 1.65 + i * 0.28) % 1
					arc(
						bp + forward * (12 - 14 * q),
						x,
						ycam,
						2.34 + q * 1.3,
						t * 9 + i * 2.3,
						2.72,
						0.092,
						if i % 3 == 0 then blue else sky,
						rush,
						0.53
					)
				end
			end
		end
		local depth = (target - eye).Magnitude + 5.25
		local viewHeight = 2 * depth * math.tan(math.rad(camera.FieldOfView * 0.5))
		local back = eye
			+ forward * depth
			+ ycam * (viewHeight * (0.206 + 0.016 * sin(uTime * 2.52)))
			+ x * (viewHeight * 0.063)
		local facing = CFrame.lookAt(back, back - forward, ycam) * CFrame.Angles(0, 0, math.rad(5 * sin(2.7 * uTime)))
		veil.CFrame = facing
		veil.Size = V(1.05, 0.82, 0) * viewHeight * (0.89 + 0.11 * giant) + V(0, 0, 0.01)
		spirit.ImageTransparency = 1 - giant
		spiritSurface.Enabled = giant > 0.01
		if giant > 0.001 then
			for side = -1, 1, 2 do
				local lateral = facing.RightVector * side
				local height = facing.UpVector
				local eyeCore = back + lateral * (veil.Size.X * 0.15) + height * 0.09 - forward * 0.14
				local eyeEnd = eyeCore + lateral * 6.37 + height * (1.71 + sin(uTime * 6) * 0.72)
				stroke(
					eyeCore,
					eyeEnd,
					0.13,
					cyan,
					giant,
					lateral * 2.41 - height * 0.34,
					lateral * 1.66 + height * 1.88,
					false
				)
				for j = 1, 17 do
					local k = j / 17
					local startPt = back + lateral * (1.8 + 1.84 * k) - height * (5.31 - 2.11 * k) + forward * 1.29
					local tip = back
						+ lateral * (7.4 + 5.6 * (1 - k) + 0.45 * sin(k * 31 + uTime * 6))
						+ height * (-5 + 11.8 * k + 1.1 * sin(k * 9.71 + uTime * 3.46))
						+ forward * 0.63
					local out = lateral * 3 + height * 1.08
					local out2 = lateral * (3 - k) + height * (1.9 + 1.77 * k)
					ribbon(startPt, tip, 0.98, 0.004, ink, giant, out, out2, 1)
					ribbon(
						startPt + height * 0.23,
						tip + height * 0.03,
						0.14,
						0.006,
						if j % 5 == 1 then cyan else pink,
						giant,
						out,
						out2,
						6
					)
				end
			end
		end
		if flame > 0.01 and uTime < 6.1 then
			for side = -1, 1, 2 do
				local p = head.CFrame * V((if portrait then 0.323 else 0.268) * side, -0.01566 * side, -0.605)
				local d = head.CFrame.RightVector * side
				local h = head.CFrame.UpVector
				for i = 1, 4 do
					local w = i * 0.37 + uTime * 5
					local tip = p
						+ d * (0.63 + 0.182 * i)
						+ h * (0.145 + 0.088 * i + 0.097 * sin(w))
						+ head.CFrame.ZVector * (0.42 + 0.18 * i)
					local bendA = d * 0.35 + h * (0.013 + 0.033 * sin(w))
					local bendB = d * 0.28 + h * (0.29 + 0.233 * cos(w))
					ribbon(
						p,
						tip,
						if i == 1 then 0.025 else 0.011,
						0.001,
						if i == 1 then cyan else C(45, 215, 255),
						flame * (0.83 - 0.106 * i) * (if portrait then 0.64 + 0.36 * eyePulse else 1),
						bendA,
						bendB,
						8
					)
				end
				local n = head.CFrame * V(0.364 * side, 0.231, -0.123)
				local arch = d * 0.087 + up * 0.37
				local spike = n + d * (0.08 + 0.38 * omen) + up * (0.44 + 0.32 * omen) + head.CFrame.LookVector * 0.06
				ribbon(n, spike, 0.31, 0.002, ink, omen, d * 0.38 + up * 0.03, arch, 1)
				ribbon(n + up * 0.09, spike, 0.03, 0.002, pink, omen, d * 0.37 + up * 0.073, arch, 6)
			end
		end
		local liftRocks = ease(0.49, 1.82, uTime) * ease(7.86, 7.31, uTime)
		if portrait then
			liftRocks = 0
		end
		for i, stone in rocks do
			if liftRocks < 0.01 then
				stone.Transparency = 1
				continue
			end
			local phi = i * 2.399 + uTime * 0.13
			local dir = axis * cos(phi) + right * sin(phi)
			local radiusR = 2.46 + (i % 13) * 0.38
			local rise = (0.26 + 5.78 * ((i * 0.372) % 1) ^ 1.84) * ease(0.62, 2.41, uTime)
				+ 0.62 * sin(uTime * 2 + phi * 2) * weight
			local blast = math.max(0, uTime - 6.72)
			local center = pos
				+ dir * (radiusR + blast * 4.85)
				+ up * (0.19 + math.abs(rise) + blast * (5 + i % 4) - blast * blast * 7)
			local sz = (0.044 + 0.29 * ((i * 17) % 19 / 18) ^ 2) * liftRocks
			stone.Size = V(sz, sz * 1.29, sz * 0.77)
			stone.CFrame = CF(center)
				* CFrame.Angles(phi * 2.7 + uTime * 0.19 + blast * 7, phi + uTime, i + uTime * 0.68)
			local hidden = (center - eye):Dot(forward) < 2.1 or center.Y < y + 0.15 or (uTime >= 6.1 and uTime < 6.85)
			if not hidden and uTime < 6.1 then
				local viewDepth = (focus - eye):Dot(forward)
				local rockDepth = (center - eye):Dot(forward)
				if rockDepth < viewDepth and viewDepth > 0.001 then
					local toFace = eye + (focus - eye) * (rockDepth / viewDepth)
					hidden = (center - toFace).Magnitude < 0.9 * rockDepth / viewDepth + sz
				end
			end
			if not hidden and clip(center, sz * 2 + 0.5) ~= 0 then
				hidden = true
			end
			stone.Transparency = if hidden then 1 else 1 - liftRocks
			if not hidden then
				local corner = stone.CFrame * V(-sz * 0.49, sz * 0.66, sz * 0.4)
				ribbon(
					corner,
					corner + stone.CFrame.RightVector * sz,
					0.018,
					0.009,
					if i % 4 == 0 then cyan else pink,
					liftRocks,
					nil,
					nil,
					4
				)
				if i % 2 == 0 then
					ribbon(corner, corner + up * 0.38, 0.026, 0.004, pink, liftRocks * 0.56, nil, nil, 6)
				end
			end
		end
		if t < 3.29 and t > 1.17 then
			local val = ease(1.17, 1.38, t) * ease(3.28, 3.12, t)
			for i = 1, 12 do
				local phase = i * 2.399 + uTime * (if portrait then 0.6 else 2.36)
				local first = x * cos(phase) + ycam * sin(phase)
				local second = ycam * cos(phase) - x * sin(phase)
				local row = if portrait
					then focus + forward * 1.56
					elseif giant > 0.12 then at(0, 2.32, -0.61) + forward * 1.16
					else at(0, 3.24, 0) + forward * 1.26
				local rad = if portrait then 1.36 + (i % 3) * 0.51 else 3.4 + (i % 3) * 1.2
				local basePt = row + first * rad
				local endPt = row - first * (rad * 0.71) + second * (rad * 0.78)
				local arc1 = second * rad * 0.98
				local arc2 = -first * rad * 0.74 - second * rad * 0.77
				local width = rad * 0.136
				ribbon(basePt, endPt, width, width * 0.36, ink, val, arc1, arc2, 1)
				ribbon(basePt + first * width * 0.51, endPt, 0.04, 0.016, pink, val, arc1, arc2, 7)
				ribbon(basePt - first * width * 0.41, endPt, 0.064, 0.007, magenta, val, arc1, arc2, 7)
			end
		end
		finishBeams()
		local point =
			screen(if t < 0.69 or (t >= 1.23 and t < 3.29) then (focus + pos) * 0.5 elseif dt < 0.071 then hit else bp)
		if portrait then
			point = window * 0.5
		end
		if point.X < 0 or point.X > window.X or point.Y < 0 or point.Y > window.Y then
			point = window * 0.5
		end
		local speedPower = math.clamp(0.58 * charge + 0.87 * rush + beat * 0.4 + slam * 0.94, 0, 1)
		for i, entry in speed do
			if reduced and i > 82 then
				break
			end
			local f, theta, k, len = table.unpack(entry)
			local a = theta + 0.055 * sin(t * 4.4 + i)
			local u = (k + t * (2 + i % 4 * 0.67)) % 1
			local vec = Vector2.new(cos(a), sin(a))
			local stretch = window.Y * len * (0.35 + 0.55 * u) * (0.41 + 0.59 * speedPower)
			local mid = point + vec * (window.Y * (0.166 + 0.68 * u) + stretch * 0.5)
			f.Size = UDim2.fromOffset(stretch, 0.66 + i % 5 * 0.79)
			f.Position = UDim2.fromOffset(mid.X, mid.Y)
			f.Rotation = math.deg(a)
			f.BackgroundColor3 = if freeze then ink elseif i % 4 == 0 then ink elseif i % 3 == 0 then white else color
			f.BackgroundTransparency = 1 - (if freeze then 1 else speedPower) * math.min(1, 0.32 + sin(u * pi) * 0.61)
		end
		local labelsPower = ease(0.77, 1.31, t) * ease(3.35, 2.81, t) * (if portrait then 0.32 else 1)
		speedPower *= 1 - 0.6 * giant
		for i, lab in labels do
			if labelsPower <= 0.01 then
				if not labelsVisible then
					break
				end
				lab.Visible = false
				continue
			end
			local a = i * 2.39 + uTime * 2.4
			local u = (i * 0.123 + t * 0.59) % 1
			local offset = Vector2.new(cos(a), sin(a)) * ((if portrait then 0.43 else 0.24) + u * 0.54) * window.Y
			local center = window * 0.5 + offset
			local opacity = labelsPower
				* math.sin(pi * u) ^ 1.55
				* math.clamp((offset.Magnitude / window.Y - 0.21) * 6, 0, 1)
			lab.Visible = opacity > 0.01
			if opacity <= 0.01 then
				continue
			end
			lab.Position = UDim2.fromOffset(center.X, center.Y)
			lab.Size = UDim2.fromOffset(window.Y * (0.086 + u * 0.135), window.Y * (0.026 + 0.035 * u))
			lab.Rotation = math.deg(a) + 90
			lab.TextTransparency = 1 - opacity * 0.92
			lab.TextStrokeTransparency = 1 - opacity
		end
		labelsVisible = labelsPower > 0.01
		for i, h in halos do
			local a = i * 2.396 + t * 3.71
			local u = (i * 0.178 + t * 0.82) % 1
			local p = point + Vector2.new(cos(a), sin(a)) * window.Y * (0.31 + u * 0.36)
			local r = window.Y * (0.99 + 0.49 * u)
			local strength = (0.34 + 0.48 * sin(t * 16.1 + i) ^ 2) * math.max(charge, rush)
			if i == 1 then
				strength = math.min(1, slam * 1.88 + beat * 0.4)
				r = window.Y * 2.53
				p = point
			end
			if portrait and i <= 2 then
				p = screen(
					head.CFrame * V((if i == 1 then -0.268 else 0.268), (if i == 1 then 0.01566 else -0.01566), -0.605)
				)
				r = window.Y * (0.36 + 1.14 * eyePulse)
				strength = flame * (0.23 + 0.12 * wind + 0.54 * eyePulse)
			end
			h.ImageColor3 = if portrait and i <= 2 then cyan elseif i == 1 then white else color
			h.Size = UDim2.fromOffset(r, r)
			h.Position = UDim2.fromOffset(p.X, p.Y)
			h.ImageTransparency = 1 - strength
		end
		for i, slot in spots do
			local p = point
			local r = window.Y * 0.86
			local power = if i < 3 then math.min(1, slam + beat * 0.44) else 0
			if i >= 3 then
				local a = i * 2.4 + t * 3.13
				p = window * 0.5 + Vector2.new(cos(a) * 0.59, sin(a) * 0.41) * window.Y
				power = (0.08 + 0.76 * sin(14 * t + i * 3.34) ^ 6) * charge
				r = window.Y * (0.067 + 0.096 * wind)
			end
			if portrait and i <= 2 then
				p = screen(
					head.CFrame * V((if i == 1 then -0.268 else 0.268), (if i == 1 then 0.01566 else -0.01566), -0.605)
				)
				power = flame * (0.13 + 0.86 * eyePulse)
				r = window.Y * (0.11 + 0.59 * eyePulse)
			end
			slot.ImageColor3 = if portrait then cyan elseif i % 2 == 0 then color else white
			slot.ImageTransparency = 1 - math.min(1, power)
			slot.Size = UDim2.fromOffset(r * 1.52, r * 0.83)
			slot.Position = UDim2.fromOffset(p.X, p.Y)
			slot.Rotation = if i < 3 then -8 else i * 14 + t * 26
		end
		wash.BackgroundColor3 = if freeze then ink else white
		wash.BackgroundTransparency = 1
			- math.min(
				0.81,
				pulse(t, 3.719, 0.071) * 0.68 + beat * 0.115 + eyePulse * 0.134 + pulse(t, 5.344, 0.1) * 0.43
			)
	end
	return { activate = activate, frame = frame }
end
return setup
