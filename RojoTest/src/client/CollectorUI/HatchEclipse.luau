--!strict
-- The eclipse is local to the lead slot. The shell viewport sits above the
-- backdrop, and the orbiting light never tints the shell or the pet mesh.
local Themes = require(script.Parent.HatchThemes)
local Score = require(script.Parent.HatchScore)
local step, pulse = Themes.step, Themes.pulse
local sin, cos, tau = math.sin, math.cos, 2 * math.pi
local at = UDim2.fromOffset
local white = Color3.new(1, 1, 1)

type Brushes = {
	frame: (Instance, string, number, Color3?) -> Frame,
	round: (GuiObject) -> (),
	glow: (Instance, number, Color3) -> ImageLabel,
}

local function ring(art: Brushes, parent: Frame, color: Color3)
	local circle = art.frame(parent, "Corona", 11)
	art.round(circle)
	local edge = Instance.new("UIStroke")
	edge.Color = color
	edge.Parent = circle
	return function(d: number, width: number, alpha: number)
		circle.Size = at(d, d)
		edge.Thickness = math.max(1, width)
		edge.Transparency = 1 - alpha
	end
end

local function build(art: Brushes, parent: Frame, gold: boolean, single: boolean)
	local accent = Color3.fromHex(if gold then "FF9A1D" else "9749FF")
	local hot = Color3.fromHex(if gold then "FFF1A2" else "FFC7FF")
	local veil = art.frame(parent, "EclipseSky", 7, Color3.fromHex(if gold then "180F2F" else "100533"))
	veil.Size = UDim2.fromScale(1, 1)
	veil.Position = UDim2.fromScale(0.5, 0.5)
	local sky = art.frame(parent, "Eclipse", 10)
	sky.Size = at(0, 0)
	-- Keep all descendants above the veil and below the pet even with Global ZIndexBehavior.
	local outer = art.glow(sky, 10, accent)
	local inner = art.glow(sky, 10, hot)
	local core = art.glow(sky, 10, white)
	local rim = ring(art, sky, hot)
	local echo = ring(art, sky, accent)
	local wave = ring(art, sky, white)
	local glint = art.glow(sky, 11, white)
	local rays: { Frame } = {}
	local stars: { { Frame } } = {}
	local rayCount = if gold then 48 else 32
	local starCount = if gold then 24 elseif single then 20 else 14
	-- Two opposing arcs sweep around the gold rim, then fall away at release.
	local trails: { Frame } = {}
	if gold then
		for i = 1, 28 do
			local mote = art.frame(sky, "OrbitTrail", 11, if i <= 4 then white else hot)
			art.round(mote)
			trails[i] = mote
		end
	end
	for i = 1, rayCount do
		local ray = art.frame(sky, "Sunbeam", 10, if i % 3 == 0 then hot else accent)
		local fade = Instance.new("UIGradient")
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.24, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		fade.Parent = ray
		rays[i] = ray
	end
	for i = 1, starCount do
		local color = if i % 3 == 1 then hot else white
		local a = art.frame(sky, "Star", 11, color)
		local b = art.frame(sky, "Star", 11, color)
		local gem = art.frame(sky, "Diamond", 11, color)
		art.round(a)
		art.round(b)
		stars[i] = { a, b, gem }
	end
	return function(x: number, y: number, unit: number, age: number, beat: number)
		local elapsed = age - beat
		local enter = step(age, 0, 0.26)
		local leave = 1 - step(elapsed, 0.38, if gold then 1.21 else 0.97)
		local alpha = enter * leave
		local gather = step(age, 0.05, beat - 0.10)
		local release = step(elapsed, -0.045, 0.38)
		local flash = pulse(elapsed, -0.09, 0.34) ^ 2
		local radius = (1.87 - 0.61 * gather + 0.4 * release) * unit
		veil.BackgroundTransparency = 1 - alpha * (if gold then 0.82 elseif single then 0.73 else 0.51)
		sky.Position = at(x, y)
		local spread = unit * (5.6 + 1.6 * flash)
		outer.Size = at(spread * 1.35, spread * 1.35)
		inner.Size = at(spread * 0.81, spread * 0.81)
		core.Size = at(spread * 0.6, spread * 0.6)
		outer.ImageTransparency = 1 - alpha * 0.96
		inner.ImageTransparency = 1 - alpha * (0.73 + 0.26 * flash)
		core.ImageTransparency = 1 - alpha * (0.66 + 0.34 * flash)
		rim(2 * radius, unit * (0.018 + 0.018 * flash), alpha * 0.96)
		echo(2 * radius + unit * (0.21 + 0.17 * release), unit * 0.014, alpha * 0.85)
		local ripple = step(elapsed, -0.02, 0.64)
		wave(2 * radius + unit * 3.1 * ripple, unit * (0.052 - 0.042 * ripple), alpha * 4 * ripple * (1 - ripple))
		glint.Size = at(unit * (3 + 6 * flash), unit * 0.32)
		glint.ImageTransparency = 1 - flash * 0.94
		-- The two orbits slow to a standstill before the chime.
		local rotation = gather * 1.8 + 0.51 * release + 0.19 * math.max(0, elapsed)
		for i, mote in trails do
			local tail = math.floor((i - 1) / 2) / 14
			local angle = (i % 2) * math.pi + gather * 4.9 - tail * 0.97 + release * 0.7
			local dist = radius + unit * (0.26 + 0.21 * (1 - gather) + 0.95 * release)
			local strength = (1 - tail) * (1 - release) * enter
			mote.Position = at(cos(angle) * dist, sin(angle) * dist)
			mote.Rotation = math.deg(angle) + 90
			mote.Size = at(unit * 0.146, unit * (0.013 + 0.089 * (1 - tail) ^ 3))
			mote.BackgroundTransparency = 1 - strength
		end
		for i, ray in rays do
			local a = tau * i / rayCount + 0.16 * rotation
			local l = (0.49 + 0.32 * cos(i * 4.3) + 0.19 * sin(i * 7.7))
			local length = unit * (0.2 + 1.67 * l) * (0.43 + 0.49 * enter + 1.35 * flash)
			local d = radius + length * 0.5
			ray.Position = at(cos(a) * d, sin(a) * d)
			ray.Size = at(length, unit * (if i % 4 == 0 then 0.085 else 0.023))
			ray.Rotation = math.deg(a)
			ray.BackgroundTransparency = 1 - alpha * (0.35 + 0.59 * l)
		end
		for i, star in stars do
			local dir = if i % 2 == 0 then -1 else 1
			local seed = (i * 0.618034) % 1
			local a = tau * i / starCount + dir * rotation * (0.58 + 0.42 * seed)
			local r = radius + unit * ((1 - gather) * seed * 1.58 + 0.09 * dir + (0.21 + seed * 1.32) * release)
			local twinkle = 0.5 + 0.5 * cos(age * 7 + 3 * i)
			local height = unit * (0.09 + 0.18 * seed + 0.21 * flash) * (0.69 + 0.58 * twinkle)
			local point = at(r * cos(a), r * sin(a))
			local tilt = math.deg(a)
			local opacity = alpha * (0.46 + 0.54 * twinkle)
			for j, p in star do
				p.Position = point
				p.Rotation = tilt + (if j == 3 then 45 else 0)
				p.BackgroundTransparency = 1 - opacity
			end
			star[1].Size = at(height * 0.13, height)
			star[2].Size = at(height * 0.81, height * 0.13)
			star[3].Size = at(height * 0.31, height * 0.31)
		end
	end
end

return function(art: Brushes, parent: Frame, rank: number, single: boolean)
	local gold = rank == 5
	local beat = Score.revealDelay(rank)
	local paint: ((number, number, number, number, number) -> ())? = nil
	local last = -math.huge
	return function(x: number, y: number, unit: number, age: number)
		if age < 0 then
			return
		end
		if age >= beat + (if gold then 1.21 else 0.97) then
			if paint then
				paint = nil
				for _, name in { "Eclipse", "EclipseSky" } do
					local item = parent:FindFirstChild(name)
					if item then
						item:Destroy()
					end
				end
			end
			return
		end
		if age - last < 1 / 45 - 0.001 and not (last < beat and age >= beat) then
			return
		end
		last = age
		local draw = paint or build(art, parent, gold, single)
		paint = draw
		draw(x, y, unit, age, beat)
	end
end
