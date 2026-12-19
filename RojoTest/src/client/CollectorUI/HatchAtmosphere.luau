--!strict
local Art = require(script.Parent.HatchPerformer)
local Themes = require(script.Parent.HatchThemes)
local step, frame = Themes.step, Art.frame
local sin, cos, pi = math.sin, math.cos, math.pi
local at = UDim2.fromOffset
local white = Color3.new(1, 1, 1)
local function loop(parent: Instance, c: Color3, z: number, thickness: number)
	local f = frame(parent, "Orbit", z)
	Art.round(f)
	local rim = Instance.new("UIStroke")
	rim.Color = c
	rim.Thickness = thickness
	rim.Parent = f
	return function(x: number, y: number, d: number, a: number)
		f.Visible = a > 0.01
		if f.Visible then
			f.Position = at(x, y)
			f.Size = at(d, d)
			rim.Transparency = 1 - a
		end
	end
end
local function signature(parent: Frame, i: number, c: Color3)
	local n = if i == 11 then 72 elseif i == 6 or i == 12 then 52 elseif i == 9 then 6 else 0
	local segments = {}
	for j = 1, n do
		local bar = frame(parent, "Signature", if i == 11 and j <= n / 2 then 10 else 5, c:Lerp(white, 0.38))
		bar.Visible = false
		table.insert(segments, bar)
	end
	return function(t: number, w: number, h: number, a: number)
		local function point(j: number)
			if i == 11 then
				local theta = j * 2 * pi / n
				local x, y = cos(theta) * 0.33 * h, sin(theta) * 0.095 * h
				local angle = sin(t * 3) * 0.28
				return Vector2.new(0.5 * w + x * cos(angle) - y * sin(angle), 0.5 * h + y * cos(angle) + x * sin(angle))
			end
			local side = if j < 0 then -1 else 1
			local u = math.abs(j) / (n / 2)
			local drift = if i == 12 then 0.034 * sin(j * 3.1 + t * 13) * sin(j * 50.3) else 0
			return Vector2.new(
				w * (0.5 + side * (0.189 + 0.32 * u)),
				h * (0.5 + (if i == 12 then 0.04 else 0.105) * sin(u * 7.7 - t * 7 + side) + drift)
			)
		end
		for j, bar in segments do
			bar.Visible = a > 0.02
			if not bar.Visible then
				continue
			end
			bar.BackgroundTransparency = 1 - 0.89 * a
			if i == 9 then
				local s = if j <= 3 then -1 else 1
				local y = 0.31 + 0.39 * (step(t, 4.11, 4.55) - step(t, 4.72, 5.16))
				local v = j % 3 - 1
				bar.Size = at(h * (if v == 0 then 0.24 else 0.059), 0.005 * h)
				bar.Position = at(w * 0.5 + s * (w * 0.183 + h * (if v == 0 then 0.12 else -0.02)), h * (y + 0.021 * v))
				bar.Rotation = -45 * v * s
			else
				local k = if i == 11 then j else j - n / 2
				local p1, p2 = point(k - 1), point(k)
				if i ~= 11 and k == 1 then
					p1 = point(0.001)
				end
				local p = (p1 + p2) / 2
				bar.Size = at((p2 - p1).Magnitude + 1, h * 0.005)
				bar.Position = at(p.X, p.Y)
				bar.Rotation = math.deg(math.atan2(p2.Y - p1.Y, p2.X - p1.X))
			end
		end
	end
end
return function(parent: Frame, theme: any, rarity: Color3, main: any)
	local i, c = theme.index, theme.accent
	local rnd = Random.new(172 + i)
	local wash = frame(parent, "Focus", 3, Color3.fromHex("190e42"))
	wash.Size = UDim2.fromScale(1, 1)
	wash.Position = UDim2.fromScale(0.5, 0.5)
	local sun = Art.glow(parent, 1, white)
	sun.Position = UDim2.fromScale(0.64, 0.02)
	sun.Size = UDim2.fromScale(0.67, 1.05)
	local halo = Art.glow(parent, 4, c)
	local inner = loop(parent, c:Lerp(white, 0.52), 5, 2)
	local outer = loop(parent, rarity, 5, 1.6)
	local hit = frame(parent, "Impact", 13, white)
	hit.Size = wash.Size
	hit.Position = wash.Position
	local lines = signature(parent, if main.feature then i else -1, c)
	local active = true
	local particles = {}
	local bubble = theme.ocean and i ~= 7
	local streak = i == 2 or i == 3 or i == 9 or i == 10 or i == 12 or i == 13
	for j = 1, (if main.feature then 82 else 40) do
		local part = frame(parent, "Mote", if j <= 40 then 6 else 11, if i == 1 or i == 4 then white else c)
		part.Visible = false
		Art.round(part)
		if bubble then
			part.BackgroundTransparency = 1
			local rim = Instance.new("UIStroke")
			rim.Color = Color3.fromHex("9cfcff")
			rim.Thickness = 1.5
			rim.Parent = part
		end
		if bubble or i == 1 or i == 4 or streak then
			local glint = frame(part, "Glint", 1, white)
			Art.round(glint)
			glint.Size = if bubble
				then UDim2.fromScale(0.26, 0.26)
				elseif streak then UDim2.fromScale(0.14, 1.7)
				else UDim2.fromScale(0.16, 6)
			glint.Position = if bubble
				then UDim2.fromScale(0.3, 0.3)
				elseif streak then UDim2.fromScale(0.03, 0.5)
				else UDim2.fromScale(0.5, 0.5)
		end
		table.insert(
			particles,
			{ f = part, x = rnd:NextNumber(), y = rnd:NextNumber(), q = rnd:NextNumber(), z = rnd:NextNumber() }
		)
	end
	return function(t: number, w: number, h: number, focus: number, impact: number)
		local a = if not main.feature then 0 else step(t, 3.8, 4.42) * (1 - step(t, 5.85, 6.78))
		local d = h * (0.57 + 0.034 * math.sin(3 * t) + 0.16 * Themes.pulse(t, 5.46, 0.75)) * step(t, 3.7, 4.61)
		local age = t - 5.48
		wash.BackgroundTransparency = 1 - 0.29 * focus
		halo.Position = at(w * 0.5, h * 0.5)
		halo.Size = at(h * 1.52, h * 1.52)
		halo.ImageTransparency = 1 - 0.62 * focus
		halo.ImageColor3 = c:Lerp(rarity, step(age, 0, 0.4))
		inner(0.5 * w, 0.5 * h, d, 0.86 * focus)
		outer(0.5 * w, 0.5 * h, d + h * 0.037, 0.65 * focus)
		local strength = if main.feature then 0.19 else 0.12 + 0.025 * main.peak
		hit.BackgroundTransparency = 1 - math.min(1, strength * impact)
		local wasActive = active
		if active or a > 0 then
			lines(t, w, h, a)
		end
		active = a > 0
		for j, p in particles do
			if j > 40 and not wasActive and a == 0 then
				break
			end
			local f = p.f
			local base = j <= 40
			if not base and a == 0 then
				f.Visible = false
				continue
			end
			local v = (p.y + t * 0.79) % 1
			local angle = p.q * 2 * pi + t * (if i == 3 or i == 10 or i == 12 then 2.5 else 0.71)
			local x, y, r
			if base then
				y = h * ((p.y + t * (if i == 0 or i == 1 or i == 10 then 1 else -1) * (0.039 + 0.104 * p.q)) % 1)
				x = w * (p.x + 0.03 * sin(t * 2 + p.q * 40 + y / h * 7))
				r = h * (0.004 + 0.011 * p.z)
			else
				local radius = (if i == 3 then 0.245 + 0.48 * (1 - v) else 0.3 + 0.49 * p.x) + 0.33 * math.max(0, age)
				x, y = 0.5 * w + cos(angle) * h * radius, h * (0.50 + sin(angle) * radius * 0.82)
				r = h * (0.012 + 0.022 * p.z) * a * sin(pi * v)
			end
			f.Visible = r > 1.3 and (math.abs(x - 0.5 * w) > h * 0.21 or (base and y < h * 0.16))
			if not f.Visible then
				continue
			end
			f.Position = at(x, y)
			f.Rotation = if i == 10 then -32 elseif i == 2 then 66 else math.deg(angle)
			if streak then
				f.Size = at(2.6 * r, 0.17 * r)
			elseif bubble then
				f.Size = at(r, r)
			elseif i == 0 then
				f.Size = at(r * 1.27, r * 0.59)
			elseif i == 7 then
				f.Size = at(r * (0.1 + 0.63 * math.abs(sin(t * 11 + angle))), r)
			else
				f.Size = at(r, r * 0.16)
			end
			if not bubble then
				f.BackgroundTransparency = if base then 0.44 else 0.2
			end
		end
	end
end
