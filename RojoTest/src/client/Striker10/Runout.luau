--!nonstrict
-- After the authored poses, keep the same beam pool, light rig and shadow.
-- Every camera cut and burst is evaluated from the server shot clock.
local scarletEnd = require(script.Parent.Scarlet)
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local Super = require(Shared.Core.SuperKick)
local Sequence = require(Shared.Core.KickSequence)
local Motion = require(Shared.ShotMotion)
local Lighting = game:GetService("Lighting")
local up = Vector3.yAxis
local C = Color3.fromRGB
local aqua, azure, ice = C(0, 255, 243), C(31, 80, 255), C(214, 255, 255)
local scarlet, rose, ink = C(255, 5, 80), C(255, 34, 168), C(10, 0, 25)
local sin, cos, pi = math.sin, math.cos, math.pi
local function ease(a, b, x)
	return Sequence.ease((x - a) / (b - a))
end
local function hit(time, span)
	return ease(-span * 0.23, 0, time) * ease(span, 0, time)
end

return function(s, info, camera, fx)
	local axis = info.direction
	local right = axis:Cross(up).Unit
	local radius = Config.ballDiameter(info.world) * 0.5
	local turf = info.groundY + 0.043
	local landing = info.windup + info.duration
	local cut = Super.FlightCut
	local contacts = {}
	for i = 1, Motion.BounceCount do
		contacts[i] = Motion.contactTime(i, info.duration, info.windup, info.superKickSlope)
	end
	local stroke, arc, bolt = fx.stroke, fx.arc, fx.bolt
	local distance = Instance.new("TextLabel")
	distance.Name = "SuperKickDistance"
	distance.AnchorPoint = Vector2.new(0.5, 0.5)
	distance.BackgroundTransparency = 1
	distance.Text = Config.format(math.floor(info.distance)) .. " m"
	distance.Font = Enum.Font.GothamBlack
	distance.TextColor3 = ice
	distance.TextStrokeColor3 = ink
	distance.TextScaled = true
	distance.ZIndex = 22
	distance.Parent = s.gui
	distance.Visible = false
	local finale = scarletEnd(s, info, camera, fx, distance)
	local function lens(t, p)
		local age = t - cut
		local impact = t - landing
		local eye, focus, fov, roll
		-- Turf skim, rising crane, head-on pursuit, diving insert.
		if age < 0.84 then
			local v = ease(0, 0.84, age)
			eye = p + right * (3.25 + 1.98 * v) - axis * (0.35 + 2 * v) + up * (0.04 + v * 0.78)
			focus = p - axis * (0.34 + 0.67 * v)
			fov, roll = 39 + 13 * v, -12 + 10 * v
		elseif age < 1.66 then
			local v = ease(0.84, 1.66, age)
			local angle = 0.31 + v * 1.52
			eye = p + (right * cos(angle) - axis * sin(angle)) * (5.2 - v) + up * (7.5 + 3 * sin(pi * v))
			focus = p - axis * 1.36
			fov, roll = 52 - 19 * v, 16 - 35 * v
		elseif impact < -0.84 then
			local v = ease(1.66, landing - cut - 0.84, age)
			eye = p + axis * (6.1 - 2.95 * v) + right * (1.72 - 1.86 * v) + up * (0.48 - 0.42 * v)
			focus = p + up * (0.48 - 0.18 * v)
			fov, roll = 48 - 9 * v, -8 + 11 * v
		elseif impact < 0 then
			local v = ease(-0.84, -0.04, impact)
			eye = p - right * (4.4 - 1.48 * v) - axis * (3.31 - 2.73 * v) + up * (2.45 - 2.15 * v)
			focus = p - axis * (0.61 - 0.5 * v)
			fov, roll = 53 - 18 * v, 16 - 21 * v
		else
			local v = 1 - (1 - math.min(1, impact)) ^ 3
			local angle = 0.12 + v * 0.9
			eye = p + (right * cos(angle) - axis * sin(angle)) * (4.9 + 6.6 * v) + up * (0.72 + 2.55 * v)
			focus = p + up * (0.17 + 1.05 * v)
			fov, roll = 44 + 12 * v, -10 + 14 * v
		end
		camera.CFrame = CFrame.lookAt(eye, focus) * CFrame.Angles(0, 0, math.rad(roll))
		camera.FieldOfView = fov
		camera.Focus = CFrame.new(focus)
	end

	local function flight(p, dir, t, strength, hot)
		local color = azure:Lerp(scarlet, hot)
		local core = aqua:Lerp(rose, hot)
		-- Interlocking tapered streams, open in the centre to preserve the panels on the ball.
		for i = 1, 10 do
			local a = i * 2.39996 + t * (if i % 2 == 0 then 4.7 else -3.1)
			local radial = right * cos(a) + up * sin(a)
			local twist = right * sin(a) - up * cos(a)
			local length = 7 + 1.05 * i + 2 * sin(3 * t + i)
			local w = 0.09 + 0.028 * (i % 4)
			local root = p - dir * (radius * 0.87) + radial * (radius * 0.61)
			local tip = p - dir * length + twist * (1.7 + 0.3 * i) + up * 1.2
			local out = -dir * (2.7 + i * 0.16) + radial * (0.51 + i * 0.12)
			local tail = -dir * 3 + twist * 3.2
			local col = if i % 4 == 0 then rose elseif i % 4 == 1 then aqua elseif i % 4 == 2 then color else core
			stroke(root, tip, w, col, strength, out, tail, i % 4 == 0)
		end
		for i = 1, 14 do
			local q = (i * 0.382 + t * 0.98) % 1
			local angle = i * 2.4 + q * 4.9 + t * 2
			local r = radius + 0.21 + q * q * 3.2
			arc(
				p - dir * (q * 9 + 0.32),
				right,
				up,
				r,
				angle,
				1.95,
				0.025 + 0.042 * q,
				if i % 3 == 0 then rose else core,
				strength * (1 - q * 0.79),
				0
			)
		end
		for i = 1, 4 do
			local a = i * 1.571 - t * 3.4
			local u = up * cos(a) + right * sin(a)
			arc(
				p,
				right,
				dir * 0.68 + up * 0.73,
				radius + 0.19 + i * 0.045,
				a,
				1.76,
				0.023,
				if i % 2 == 0 then core else aqua,
				strength,
				0
			)
			bolt(
				p + u * radius - dir * 0.23,
				p - dir * (3 + i) + u * (1.3 + 0.28 * i),
				0.034,
				if i % 2 == 0 then core else aqua,
				t,
				i,
				strength * 0.87
			)
		end
	end

	-- A broken corona hugs the silhouette. The inner edge stays outside
	-- the ball, even in the low insert just before the landing.
	local function corona(p, cf, time, power, hot)
		local a, b = cf.RightVector, cf.UpVector
		local col = aqua:Lerp(rose, hot)
		for i = 1, 10 do
			local sign = if i % 2 == 0 then 1 else -1
			local angle = i * 2.4 + sign * time * (3.25 + i % 3)
			local r = radius * (1.09 + 0.054 * (i % 3) + 0.052 * sin(time * 13 + i))
			local dir = a * cos(angle) + b * sin(angle)
			local nextAngle = angle + sign * (0.66 + 0.22 * (i % 4))
			local dest = a * cos(nextAngle) + b * sin(nextAngle)
			local d0 = b * cos(angle) - a * sin(angle)
			local d1 = b * cos(nextAngle) - a * sin(nextAngle)
			local hue = if i % 4 == 0 then rose elseif i % 3 == 0 then aqua else col
			stroke(
				p + dir * r,
				p + dest * r * 1.12,
				0.025 + 0.016 * (i % 3),
				hue,
				power,
				d0 * r * sign * 0.53,
				d1 * r * sign * 0.31,
				false
			)
		end
		for i = 1, 24 do
			local v = (i * 0.382 + time * 0.87) % 1
			local angle = i * 2.4 + time * 0.78
			local dir = a * cos(angle) + b * sin(angle)
			local tangent = b * cos(angle) - a * sin(angle)
			local origin = p + dir * (radius + 0.07 + 1.86 * v * v)
			local tip = origin + dir * (0.26 + v * 0.63) + tangent * (0.28 + v * 0.37)
			stroke(
				origin,
				tip,
				0.028,
				if i % 3 == 0 then ice else col,
				power * sin(v * pi),
				tangent * 0.24,
				dir * 0.31,
				false
			)
		end
	end

	local function shadow(p, t, amount)
		fx.surface.Enabled = amount > 0.01
		if amount <= 0.01 then
			return
		end
		local cf = camera.CFrame
		local z = (p - cf.Position).Magnitude + 4.4
		local height = 2 * z * math.tan(math.rad(camera.FieldOfView * 0.5))
		local face = cf * CFrame.new(0, height * 0.17, -z) * CFrame.Angles(0, pi, 0.07 * sin(5 * t))
		fx.veil.CFrame = face
		fx.veil.Size = Vector3.new(height * 1.12, height * 0.89, 0.01)
		fx.spirit.ImageTransparency = 1 - amount
		for side = -1, 1, 2 do
			local eye = face.Position
				+ cf.RightVector * (side * height * 0.166)
				+ cf.UpVector * height * 0.025
				- cf.LookVector * 0.2
			local x = cf.RightVector * side
			stroke(
				eye,
				eye + x * height * 0.51 + cf.UpVector * height * 0.08,
				0.14,
				aqua,
				amount,
				x * 1.7 - cf.UpVector * 0.29,
				x * 2.2 + cf.UpVector * 0.7,
				true
			)
			bolt(eye, eye + x * height * 0.36 + cf.UpVector * height * 0.22, 0.05, rose, t, side, amount)
		end
	end

	local function burst(center, t, q, amount, final)
		local col = if final then rose else aqua
		local power = if final then 1 else 0.48
		local spread = ease(-0.04, if final then 0.92 else 0.31, q)
		for i = 1, 20 do
			local angle = i * 2.39996 + t * 0.84
			local dir = right * cos(angle) + axis * sin(angle)
			local tangent = right * sin(angle) - axis * cos(angle)
			local len = (1.1 + spread * 7 + i % 4 * 0.53) * power
			local tip = center + dir * len + up * (0.08 + power * (i % 4) * 0.72 * (1 - spread * 0.63))
			stroke(
				center + dir * 0.28,
				tip,
				0.05 + 0.043 * (i % 3),
				if i % 3 == 0 then aqua else col,
				amount,
				dir * len * 0.46,
				tangent * 1.45 + up * 2,
				true
			)
		end
		for i = 1, 12 do
			local r = (0.69 + spread * (4 + i % 4 * 1.5)) * power
			arc(
				center + up * (0.04 + i % 4 * 0.085),
				axis,
				right,
				r,
				i * 2.4 + t * 2.9,
				1.87,
				0.06 + 0.017 * (i % 4),
				if i % 2 == 0 then col else aqua,
				amount,
				spread * 0.44
			)
		end
		if final then
			for i = 1, 13 do
				local angle = 2.4 * i + 3 * t
				local dir = right * cos(angle) + axis * sin(angle)
				local side = right * sin(angle) - axis * cos(angle)
				local h = (6 + i % 5 * 2.55) * (0.48 + 0.52 * ease(0, 0.25, q))
				local base = center + dir * (0.47 + spread * 0.86)
				local tip = center + up * h + side * (1.22 + 0.39 * i)
				stroke(
					base,
					tip,
					0.13 + 0.04 * (i % 3),
					if i % 3 == 0 then aqua else rose,
					amount,
					dir * 4.35 + up * 2.4,
					side * 3.79 + up * 5.4,
					true
				)
				if i % 3 == 0 then
					bolt(base, tip, 0.067, aqua, t, i, amount)
				end
			end
		end
	end

	return function(t, p, finalFrame, finalFocus, finalFov)
		local age = t - cut
		local impact = t - landing
		if impact >= Super.ScarletCut then
			finale(impact, finalFrame, finalFocus, finalFov)
			return
		end
		local final = impact >= -0.05
		local hot = ease(0.83, 1.8, age)
		local giant = ease(1.59, 1.87, age) * ease(-0.79, -1.06, impact)
		local near = math.huge
		local contact
		for i, when in contacts do
			if math.abs(t - when) < math.abs(near) then
				near = t - when
				contact = i
			end
		end
		local beat = hit(near, 0.27)
		local power = hit(impact, 0.34)
		local cutLight = math.max(hit(age, 0.19), hit(age - 0.84, 0.19), hit(age - 1.66, 0.2), hit(impact + 0.84, 0.2))
		local color = aqua:Lerp(rose, hot)
		lens(t, p)
		local cf = camera.CFrame
		local night = 1
		Lighting.ClockTime = s.clock + (1 - s.clock) * night
		Lighting.ExposureCompensation = s.exposure - 0.47 * night
		s.grade.TintColor = C(255, 255, 255):Lerp(C(167, 196, 255):Lerp(C(255, 164, 217), hot), night * 0.52)
		local freeze = impact >= 0 and impact < 0.065
		s.grade.Contrast = if freeze then 1.28 else (0.12 + beat * 0.09) * night
		s.grade.Saturation = if freeze then -1 else 0.27
		s.grade.Brightness = (0.025 + power * 0.08)
		s.flash.Intensity = (1.25 + power * 0.56 + cutLight * 0.29)
		fx.source.WorldPosition = p + up * 0.9 - cf.LookVector * 0.65
		fx.lamp.Brightness = (1.68 + beat * 1.6 + power * 3.4)
		fx.lamp.Color = color:Lerp(ice, 0.35)
		fx.lamp.Range = 8 + power * 5
		fx.orb.OutlineColor = color
		fx.orb.OutlineTransparency = 0.09
		fx.orb.FillTransparency = 0.94
		shadow(p, t, giant)
		local surround = if final then 0.46 else 0.93
		corona(p, cf, t, surround, hot)
		local stream = ease(0.04, -0.18, impact)
		if stream > 0.01 then
			flight(p, axis, t, stream, hot)
		end
		local center = Vector3.new(p.X, turf, p.Z)
		local strike = if final then ease(-0.07, 0, impact) * ease(1, 0.74, impact) else beat
		if strike > 0.004 then
			local ground = Motion.position(info.startPosition, info.distance, contact / Motion.BounceCount, axis)
			center = Vector3.new(ground.X, turf, ground.Z)
			burst(center, t, if final then impact else near, strike, final)
		end
		for i, rock in fx.rocks do
			local live = strike > 0.01 and (final or i <= 22)
			if live then
				local q = math.max(0, if final then impact else near * 2.74)
				local angle = i * 2.4
				local dir = right * cos(angle) + axis * sin(angle)
				local dist = (0.76 + q * (3.25 + i % 7 * 0.93)) * (if final then 1 else 0.54)
				local h = q * (6 + i % 9 * 1.38) - 13 * q * q
				local size = (0.07 + (i % 6) * 0.055) * (if final then 1 else 0.67)
				rock.Size = Vector3.new(size, size * 1.5, size * 0.84)
				rock.CFrame = CFrame.new(center + dir * dist + up * h) * CFrame.Angles(i + q * 8, 2 * i, q * 7)
				rock.Color = if i % 6 == 1 then color else ink
				rock.Transparency = if h <= 0 then 1 else 1 - strike
			else
				rock.Transparency = 1
			end
		end
		local screen = camera.ViewportSize
		local pp = camera:WorldToViewportPoint(p)
		local point = if pp.Z > 0
			then Vector2.new(math.clamp(pp.X, 0, screen.X), math.clamp(pp.Y, 0, screen.Y))
			else screen * 0.5
		local energy = math.min(1, 0.28 + 0.45 * stream + 0.38 * power + 0.09 * beat)
		for i, entry in fx.speed do
			if not entry[1].Visible then
				break
			end
			local line, a, seed, shape = table.unpack(entry)
			local k = (seed + t * (1.6 + i % 4 * 0.36)) % 1
			local d = Vector2.new(cos(a), sin(a))
			local len = screen.Y * (0.12 + shape * 0.38) * (0.56 + energy)
			local loc = point + d * (screen.Y * (0.24 + k * 0.65) + len * 0.5)
			line.Size = UDim2.fromOffset(len, 0.69 + i % 5 * 0.6)
			line.Position = UDim2.fromOffset(loc.X, loc.Y)
			line.Rotation = math.deg(a)
			line.BackgroundColor3 = if i % 4 == 0 then ink elseif i % 3 == 0 then ice else color
			line.BackgroundTransparency = 1 - energy * sin(pi * k) ^ 2
		end
		for i, h in fx.halos do
			local a = i * 2.4 + t * 2.5
			local u = (i * 0.382 + 0.7 * t) % 1
			local v = point + Vector2.new(cos(a), sin(a)) * screen.Y * (0.39 + u * 0.37)
			local r = screen.Y * (0.66 + 0.6 * u)
			local opacity = (0.27 + power * 0.52) * sin(pi * u) ^ 2
			if i == 1 then
				v = point
				r = screen.Y * 1.6
				opacity = 0.12 + power * 0.64 + beat * 0.13
			end
			h.ImageColor3 = if i == 1 then ice elseif i % 3 == 0 then rose else color
			h.Position = UDim2.fromOffset(v.X, v.Y)
			h.Size = UDim2.fromOffset(r, r)
			h.ImageTransparency = 1 - opacity
		end
		for i, item in fx.spots do
			local u = (i * 0.38 + t * 1.43) % 1
			local a = i * 2.4 + t * 0.58
			local v = point + Vector2.new(cos(a), sin(a)) * screen.Y * (0.26 + u * 0.48)
			local r = screen.Y * (0.09 + 0.13 * u)
			item.ImageTransparency = 1 - sin(pi * u) ^ 4 * 0.87
			item.ImageColor3 = if i % 2 == 0 then aqua else rose
			item.Size = UDim2.fromOffset(r * 1.6, r)
			item.Position = UDim2.fromOffset(v.X, v.Y)
			item.Rotation = i * 31 + t * 35
		end
		fx.wash.BackgroundColor3 = if freeze then ink else ice
		fx.wash.BackgroundTransparency = 1 - math.min(0.76, cutLight * 0.26 + beat * 0.083 + power * 0.36)
	end
end
