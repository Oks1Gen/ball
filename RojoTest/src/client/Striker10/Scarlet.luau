--!nonstrict
-- The shot stays on the kicker. The far light is scaled from the landing
-- point's distance to the lens, so a short shot and a full course read alike.
local Shared = game.ReplicatedStorage.Shared
local Lighting = game:GetService("Lighting")
local Motion = require(Shared.ShotMotion)
local Super = require(Shared.Core.SuperKick)
local ease = require(Shared.Core.KickSequence).ease
local C, V, CF = Color3.fromRGB, Vector3.new, CFrame
local sin, cos, pi = math.sin, math.cos, math.pi
local up = Vector3.yAxis
local gold, ivory, blood, ember, night = C(255, 135, 32), C(255, 246, 183), C(255, 3, 28), C(255, 47, 16), C(23, 0, 9)
local function ramp(lo, hi, t)
	return ease((t - lo) / (hi - lo))
end

-- Cache the moon's marbled disc once. Reuse an unused corner of the
-- shadow texture after its last frame instead of allocating a new image.
local dim = 256
local disc
local function moonPixels(background)
	if disc then
		return disc
	end
	local pixels = buffer.create(dim * dim * 4)
	for j = 0, dim - 1 do
		if background and j % 32 == 0 then
			task.wait()
		end
		for i = 0, dim - 1 do
			local x, y = (i - 127.5) / 126, (j - 127.5) / 126
			local r = x * x + y * y
			if r < 1 then
				local h = math.sqrt(1 - r)
				local mountains = math.noise(x * 2 + 9, y * 2, h * 2) * 0.79
					+ math.noise(x * 6, y * 6, h * 6) * 0.52
					+ math.noise(x * 18, y * 18, h * 18) * 0.23
					+ math.noise(x * 51, y * 51, h * 51) * 0.12
				local heat = math.clamp(0.56 + mountains * 0.73 + 0.17 * x - 0.19 * y, 0, 1)
				local rim = r ^ 14
				local k = (j * dim + i) * 4
				buffer.writeu8(pixels, k, math.min(255, 99 + 190 * heat + 155 * rim))
				buffer.writeu8(pixels, k + 1, math.min(255, 3 + 65 * heat ^ 3 + 139 * rim))
				buffer.writeu8(pixels, k + 2, math.min(255, 12 + 9 * heat + 49 * rim))
				buffer.writeu8(pixels, k + 3, 255 * math.min(1, (1 - r) * 66))
			end
		end
	end
	disc = pixels
	return pixels
end
return function(s, info, camera, fx, distance)
	local axis = info.direction
	local right = axis:Cross(up).Unit
	local finish = Super.LandingHold + info.returnDuration
	local landing = Motion.position(info.startPosition, info.distance, 1, axis)
	local ground = V(landing.X, info.groundY + 0.05, landing.Z)
	local ribbon, arc = fx.ribbon, fx.arc
	local beginning = true
	local center
	-- These are offsets from the last contact, independent of the camera easing.
	local caption = Instance.new("TextLabel")
	caption.Name = "StrikerSubtitle"
	caption.AutoLocalize = false
	caption.AnchorPoint = Vector2.new(0.5, 0.5)
	caption.Position = UDim2.fromScale(0.5, 0.914)
	caption.Size = UDim2.fromScale(0.86, 0.068)
	caption.BackgroundTransparency = 1
	caption.Font = Enum.Font.GothamBold
	caption.TextColor3 = C(255, 250, 243)
	caption.ZIndex = 23
	caption.Visible = false
	caption.Parent = s.gui
	local outline = Instance.new("UIStroke")
	outline.Color = C(25, 7, 16)
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	outline.Parent = caption
	local mask = Instance.new("Frame")
	mask.Name = "ScarletSky"
	mask.BorderSizePixel = 0
	mask.BackgroundColor3 = blood
	mask.Size = UDim2.fromScale(1, 1)
	mask.ZIndex = 1
	mask.Visible = false
	mask.Parent = s.gui
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.84),
		NumberSequenceKeypoint.new(0.47, 0.37),
		NumberSequenceKeypoint.new(0.65, 0.58),
		NumberSequenceKeypoint.new(1, 0.95),
	})
	gradient.Parent = mask
	if not disc then
		task.defer(moonPixels, true)
	end
	local moon = Instance.new("ImageLabel")
	moon.Name = "ScarletMoon"
	moon.AnchorPoint = Vector2.new(0.5, 0.5)
	moon.BackgroundTransparency = 1
	moon.ImageRectSize = Vector2.new(dim, dim)
	moon.ZIndex = 2
	moon.Visible = false
	moon.Parent = s.gui
	local function start()
		fx.surface.Enabled = false
		fx.orb.Enabled = false
		local surface = fx.spirit.ImageContent.Object
		surface:WritePixelsBuffer(Vector2.zero, Vector2.new(dim, dim), moonPixels(false))
		moon.ImageContent = Content.fromObject(surface)
		moon.Visible = true
		mask.Visible = true
		fx.athlete.FillColor = night
		fx.athlete.OutlineColor = ember
		fx.athlete.DepthMode = Enum.HighlightDepthMode.Occluded
		fx.athlete.FillTransparency = 0.81
		fx.athlete.OutlineTransparency = 0.27
		fx.pose(542)
		local body = fx.model.UpperTorso.Position
		center = V(body.X, info.groundY + 4.08, body.Z)
		for _, o in fx.rocks do
			o.Transparency = 1
		end
		for _, o in fx.spots do
			o.Visible = false
		end
		beginning = false
	end
	local function blast(q, unit, power, root)
		local rise = ramp(-0.04, 0.28, q)
		local tail = ramp(0.16, 1.44, q)
		local h = unit * (0.26 + 0.2 * rise - 0.28 * tail)
		local peak = root + up * h
		local width = unit * (0.019 + 0.019 * rise - 0.026 * tail)
		-- Three cores with a hot centre. The foot stays pinned to the turf.
		ribbon(root, peak, width * 2.7, 0.02, blood, 0.52 * power, nil, nil, 4)
		ribbon(root, peak, width * 1.35, 0.02, gold, 0.78 * power, nil, nil, 5)
		ribbon(root, peak, width * 0.66, 0.02, ivory, power, nil, nil, 7)
		for i = 1, 16 do
			local angle = i * 2.4 + q * 1.9
			local dir = right * cos(angle) + axis * sin(angle)
			local lateral = right * sin(angle) - axis * cos(angle)
			local tip = root + up * h * (0.41 + 0.14 * (i % 4)) + dir * unit * (0.05 + 0.048 * (i % 3)) * rise
			local stem = root + dir * unit * 0.006
			local d0 = (dir * 0.082 + up * 0.062) * unit
			local d1 = (lateral * 0.032 + up * 0.134) * unit
			local w = unit * (0.0038 + 0.0016 * (i % 4)) * (1 - 0.63 * tail)
			ribbon(stem, tip, w * 1.7, 0.01, if i % 3 == 0 then blood else ember, power * 0.83, d0, d1, 4)
			ribbon(stem, tip, w * 0.52, 0.01, if i % 3 == 1 then ivory else gold, power, d0, d1, 6)
		end
		for wave = 0, 2 do
			local phase = math.clamp((q - 0.17 * wave) / (1.11 + 0.28 * wave), 0, 1)
			local size = unit * (0.03 + 0.29 * (1 - (1 - phase) ^ 3))
			for i = 1, 8 do
				local a = i * pi / 4 + q * (1 + 0.34 * wave)
				local alpha = power * (1 - phase) * ramp(0, 0.09, phase)
				arc(
					root + up * unit * (0.006 + 0.012 * wave),
					axis,
					right,
					size,
					a,
					0.92,
					unit * 0.003,
					if wave == 0 then gold else ember,
					alpha,
					0
				)
			end
		end
		for i = 1, 55 do
			local t = (q * (0.42 + 0.1 * (i % 4)) + i * 0.3819) % 1
			local side = cos(i * 2.4)
			local v = (0.04 + 0.04 * (i % 6)) * side
			local y = 0.12 + 0.055 * (i % 5)
			local function point(k)
				return root + (right * (v * k) + up * (y * k * (1.9 - 1.42 * k)) + axis * sin(i) * k * 0.056) * unit
			end
			ribbon(
				point(t),
				point(t + 0.024 + i % 3 * 0.008),
				unit * 0.0019,
				0.01,
				if i % 3 == 0 then ivory else gold,
				power * sin(t * pi),
				nil,
				nil,
				5
			)
		end
	end
	return function(age)
		if beginning then
			start()
		end
		local elapsed = age - Super.ScarletCut
		local push = ease(elapsed / (finish - Super.ScarletCut))
		-- Preserve the first flash. Over the next 0.4 s, ease the embers
		-- and afterglow from full speed down to 70% of their original rate.
		local slow = math.max(0, elapsed - 0.2)
		local q = elapsed - 0.3 * (if slow < 0.4 then slow * slow / 0.8 else slow - 0.2)
		local fire = ramp(-0.06, 0.53, q)
		local fade = ramp(finish, finish - 0.34, age)
		local window = camera.ViewportSize
		local lineEnd = math.min(3.02, finish - 0.06)
		caption.Visible = age >= 0.52 and age < lineEnd
		if caption.Visible then
			local first = age < 1.38
			local opacity = if first
				then ramp(0.52, 0.584, age) * ramp(1.38, 1.325, age)
				else ramp(1.38, 1.426, age) * ramp(lineEnd, lineEnd - 0.195, age)
			caption.Text = if first then "I…" else "I’m a striker!"
			caption.TextSize = math.clamp(math.round(window.Y * 0.052), 14, 86)
			caption.TextTransparency = 1 - opacity
			outline.Thickness = caption.TextSize * 0.063
			outline.Transparency = 1 - opacity
		end
		local aspect = window.X / window.Y
		local vFov = 42 - 4 * push
		local tan = math.tan(math.rad(vFov * 0.5))
		local view = CF.lookAt(Vector3.zero, axis - right * (tan * aspect * 0.378) + up * 0.072)
		local dir, x = view.LookVector, view.RightVector
		local depth = 6.31 - 0.39 * push
		local eye = center - dir * depth + x * (tan * depth * aspect * 0.506)
		camera.CFrame = CF.new(eye) * view
		camera.FieldOfView = vFov
		camera.Focus = CF.new(center)
		fx.pose(542 + push * 39)
		local target = camera:WorldToViewportPoint(ground)
		local focus = Vector2.new(target.X, target.Y)
		-- Keep the burst inside the draw distance even for cross-map shots.
		-- Project along the exact landing ray, scaling width and height with depth.
		local scale = math.min(1, 192 / math.max(target.Z, 1))
		local burst = eye:Lerp(ground, scale)
		local unit = target.Z * scale * tan * 2
		local peak = math.exp(-q * 2.41)
		local force = (1 - 0.31 * push + 0.014 * sin(q * 21)) * fade
		local sun = Vector2.new(focus.X + window.Y * 0.105, window.Y * (0.262 - 0.047 * push))
		local diameter = window.Y * (0.267 + 0.034 * push)
		moon.Size = UDim2.fromOffset(diameter, diameter)
		moon.Position = UDim2.fromOffset(sun.X, sun.Y)
		moon.ImageTransparency = 1 - fire * 0.96
		mask.BackgroundTransparency = 1 - 0.58 * fire
		Lighting.ClockTime = 1
		Lighting.ExposureCompensation = s.exposure - 0.43 + 0.22 * peak
		s.grade.TintColor = C(240, 192, 218):Lerp(C(255, 86, 90), fire)
		s.grade.Saturation = 0.19 - 0.67 * fire
		s.grade.Contrast = 0.14 + 0.09 * fire
		s.grade.Brightness = 0.012 * fire + 0.055 * peak
		s.flash.Intensity = 1.04 + peak * 0.31
		fx.source.WorldPosition = center + right * 2.2 - axis * 1.93 + up * 1.7
		fx.lamp.Color = C(255, 209, 157)
		fx.lamp.Range = 8
		fx.lamp.Brightness = 2.1 + 1.29 * peak
		blast(q, unit, force, burst)
		local flame = (0.59 + 0.41 * ramp(1.72, 0.24, q)) * (1 + 0.054 * sin(24 * q))
		-- The horizontal flare stays in perspective with the actual contact.
		for i, h in fx.halos do
			local point, size, strength, color
			if i == 1 then
				point, size, strength, color = sun, diameter * 3.74, fire * 0.95, blood
			elseif i == 2 then
				point, size, strength, color = focus, window.Y * (1.35 + 0.48 * peak), force * 0.91, blood
			elseif i == 3 then
				point, size, strength, color = focus, window.Y * (0.53 + 0.47 * peak), force, gold
			elseif i == 4 then
				point, size, strength, color = focus, window.Y * (0.25 + 0.28 * peak), force, ivory
			elseif i <= 7 then
				point = focus - Vector2.new(0, (i == 7 and 0.016 or 0.068) * window.Y * flame)
				size = window.Y * flame
				strength = math.min(1, force * 1.35)
				color = if i == 5 then gold else ivory
			else
				local a = (i * 0.382 + 0.17 * q) % 1
				point = focus + window.Y * Vector2.new(cos(i * 2.4) * (0.16 + 0.51 * a), -0.09 - a * 0.47)
				size = window.Y * (0.06 + i % 3 * 0.019)
				strength = math.sin(pi * a) ^ 2 * 0.46
				color = ember
			end
			h.Visible = true
			h.ImageColor3 = color
			local w = if i == 4 then size * 3.1 else size
			local height = if i == 4 then size * 0.071 else size
			if i == 5 then
				w, height = size * 0.23, size * 0.84
			elseif i == 6 then
				w, height = size * 0.04, size * 0.69
			elseif i == 7 then
				w, height = size * 0.28, size * 0.15
			end
			h.Size = UDim2.fromOffset(w, height)
			h.Position = UDim2.fromOffset(point.X, point.Y)
			h.ImageTransparency = 1 - math.min(1, strength)
		end
		for i, entry in fx.speed do
			if not entry[1].Visible then
				break
			end
			local line, angle, seed, shape = table.unpack(entry)
			if i <= 54 then
				-- Taper the sparks back to the impact point as the initial flash settles.
				local u = (seed + q * (0.42 + 0.26 * shape)) % 1
				local a = pi * 0.5 + cos(angle) * 1.12 * (0.43 + 0.56 * shape)
				local v = Vector2.new(cos(a), -sin(a))
				local len = (0.019 + 0.102 * shape ^ 2) * (1 - 0.68 * u) * window.Y * flame
				local loc = focus + v * (len * 0.44 + window.Y * (0.027 + 0.329 * shape) * u * flame)
				line.Position = UDim2.fromOffset(loc.X, loc.Y)
				line.Size = UDim2.fromOffset(len, math.max(1, window.Y * 0.0045 * shape))
				line.Rotation = -math.deg(a)
				line.BackgroundColor3 = if i % 3 == 0 then ivory else gold
				line.BackgroundTransparency = 1 - force * (1 - u) ^ 0.69
				continue
			end
			local u = (seed + 0.17 * q * (0.5 + shape)) % 1
			local loc = Vector2.new((angle / (2 * pi) + u * 0.14) % 1, 1.05 - u * 1.1)
			local len = window.Y * (0.003 + 0.013 * shape ^ 4)
			line.Size = UDim2.fromOffset(len, math.max(1, len * 0.21))
			line.Position = UDim2.fromScale(loc.X, loc.Y)
			line.Rotation = -53 - 24 * shape + 15 * sin(q * 2 + i)
			line.BackgroundColor3 = if i % 3 == 0 then ivory else gold
			line.BackgroundTransparency = 1 - 0.86 * sin(u * pi) ^ 2 * fire
		end
		local opacity = ramp(0.38, 0.69, q) * fade
		distance.Visible = opacity > 0
		distance.TextColor3 = C(255, 228, 190)
		distance.TextTransparency = 1 - opacity
		distance.TextStrokeTransparency = 1 - opacity * 0.82
		distance.Position = UDim2.fromOffset(focus.X, math.min(window.Y * 0.87, focus.Y + window.Y * 0.152))
		distance.Size = UDim2.fromScale(0.39, 0.047)
		fx.wash.BackgroundColor3 = if fade < 1 then night else C(255, 178, 132)
		fx.wash.BackgroundTransparency = if fade < 1 then fade else 1 - 0.64 * math.exp(-q * 10)
	end
end
