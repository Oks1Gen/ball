--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local React = require(game.ReplicatedStorage.Packages.React)
local UI = require(script.Parent.Parent.CollectorUI.Components)
local Assets = require(script.Parent.Parent.UIAssets)
local e = React.createElement
local CENTER = Vector2.new(165, 145)
local WHITE = Color3.new(1, 1, 1)
local SHADOW = P.Deep
local STAR = "rbxasset://textures/particles/sparkles_main.dds"
local GLOW = "rbxasset://textures/particles/smoke_main.dds"

local function unit(t: number): number
	return math.clamp(t, 0, 1)
end

local function ease(t: number): number
	t = unit(t)
	return t * t * (3 - 2 * t)
end

local function strength(outcome: string): number
	if outcome == "Rainbow" or outcome == "Cosmic" then
		return 3
	elseif outcome == "Diamond" or outcome == "Storm" then
		return 2
	end
	return 1
end

local function scenery(area: Frame, id: string)
	local c = Color3.fromRGB
	local skies: { [string]: { Color3 } } = {
		Wind = { c(36, 133, 255), c(115, 255, 225) },
		Frost = { c(18, 58, 162), c(82, 231, 255) },
		Flame = { c(94, 18, 98), c(255, 123, 24) },
		Storm = { c(26, 13, 91), c(160, 72, 255) },
		Cosmic = { c(17, 9, 65), c(135, 36, 212) },
		Golden = { c(161, 60, 8), c(255, 210, 48) },
		Diamond = { c(11, 52, 153), c(96, 250, 255) },
		Rainbow = { c(91, 44, 189), c(255, 132, 203) },
	}
	local sky = skies[id] or { c(28, 78, 157), c(79, 170, 250) }
	local wind, frost, fire, storm = id == "Wind", id == "Frost", id == "Flame", id == "Storm"
	local function tile(
		parent: Instance,
		x: number,
		y: number,
		w: number,
		h: number,
		color: Color3,
		r: number,
		z: number
	)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.one * 0.5
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		f.ZIndex = z
		if r > 0 then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, r)
			corner.Parent = f
		end
		f.Parent = parent
		return f
	end
	local layer = tile(area, 165, 145, 284, 270, WHITE, 28, 0)
	layer.Name = "PrizeSky"
	layer.ClipsDescendants = true
	local skyLight = Instance.new("UIGradient")
	skyLight.Color = ColorSequence.new(c(20, 53, 137), c(86, 191, 255))
	skyLight.Rotation = 90
	skyLight.Parent = layer
	local bolts = {}
	local drift = {}
	local clouds = {}
	local spectrum: UIGradient? = nil
	local function reveal()
		skyLight.Color = ColorSequence.new(sky[1], sky[2])
		if id == "Rainbow" then
			local rainbow = Instance.new("UIGradient")
			local veil = tile(layer, 142, 135, 284, 270, WHITE, 28, 1)
			veil.BackgroundTransparency = 0.22
			rainbow.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, c(245, 56, 141)),
				ColorSequenceKeypoint.new(0.24, c(250, 167, 47)),
				ColorSequenceKeypoint.new(0.48, c(62, 228, 175)),
				ColorSequenceKeypoint.new(0.72, c(70, 126, 255)),
				ColorSequenceKeypoint.new(1, c(219, 81, 255)),
			})
			rainbow.Parent = veil
			spectrum = rainbow
		end
		if wind or storm then
			for i = 0, 10 do
				local size = ({ 60, 81, 51, 39 })[i % 4 + 1]
				local puff = tile(layer, 10 + i * 28, 210, size, size, WHITE, size, 3)
				local pearl = Instance.new("UIGradient")
				pearl.Rotation = 77
				pearl.Color = if wind
					then ColorSequence.new(WHITE, c(131, 156, 255))
					else ColorSequence.new(c(172, 121, 247), c(52, 30, 120))
				pearl.Parent = puff
				tile(puff, size * 0.33, size * 0.2, size * 0.19, size * 0.10, WHITE, 5, 4).BackgroundTransparency = 0.34
				table.insert(clouds, puff)
			end
		end
		if storm then
			for _, side in { -1, 1 } do
				local x, y = 149 + side * 87, 12
				for _, step in { { 28, 38 }, { -17, 3 }, { 34, 40 }, { -19, 4 }, { 27, 58 } } do
					local dx, dy = step[1] * side, step[2]
					local bolt =
						tile(layer, x + dx / 2, y + dy / 2, math.sqrt(dx * dx + dy * dy) + 3, 5, c(255, 234, 84), 2, 3)
					bolt.Rotation = math.deg(math.atan2(dy, dx))
					table.insert(bolts, bolt)
					x += dx
					y += dy
				end
			end
		end
		for i = 1, if id == "Cosmic" then 30 else 16 do
			local flake = frost and i % 2 == 1
			local orb = wind or id == "Cosmic"
			local size = if flake then 18 elseif orb then 3 + (i % 5) else 6 + i % 4 * 2
			local color = if fire then c(255, 220, 53) elseif id == "Golden" then c(255, 237, 118) else WHITE
			local dot = tile(layer, 0, 0, size, size, color, if orb then size else 1, 4)
			if flake then
				dot.BackgroundTransparency = 1
				for arm = 0, 2 do
					local rod = tile(dot, size / 2, size / 2, 2.4, size, WHITE, 1, 4)
					rod.Rotation = 60 * arm
					for _, sign in { -1, 1 } do
						for _, side in { -1, 1 } do
							tile(rod, 1 + side * 1.6, size / 2 + sign * 5, 1.7, 5, WHITE, 1, 4).Rotation = side
								* sign
								* 48
						end
					end
				end
			elseif id == "Diamond" or id == "Golden" then
				tile(dot, size * 0.34, size * 0.34, size * 0.36, size * 0.36, c(90, 155, 255), 1, 4).BackgroundTransparency =
					0.35
			end
			table.insert(drift, dot)
		end
	end
	local ready = false
	return function(t: number)
		if not ready then
			ready = true
			reveal()
		end
		if spectrum then
			spectrum.Rotation = (t * 38) % 360
		end
		for i, bolt in bolts do
			local beat = (t * 0.82 + (if i > 5 then 0.45 else 0)) % 1
			bolt.BackgroundTransparency = 0.08 + 0.64 * ease(beat / 0.6)
		end
		for i, puff in clouds do
			puff.Position =
				UDim2.fromOffset(10 + (i - 1) * 28 + math.sin(t * 1.5 + i) * 6, 232 + math.sin(t * 2 + i * 1.3) * 7)
		end
		for i, dot in drift do
			local u = (i * 0.618 + t * (if fire then 0.58 else 0.13) * (1 + i % 3 * 0.25)) % 1
			local x = 149 + (if i % 2 == 0 then 1 else -1) * (68 + i * 19 % 63) + 10 * math.sin(5 * u + i)
			dot.Position = UDim2.fromOffset(x, if frost then 13 + u * 212 else 225 - u * 212)
			dot.Rotation = 45 + math.sin(i + t * 2) * 28
			if not (frost and i % 2 == 1) then
				dot.BackgroundTransparency = 1 - 0.84 * math.sin(u * math.pi)
			end
		end
	end
end

local function capsule(area: Frame)
	local blue = Color3.fromRGB(89, 232, 255)
	local function part(x: number, y: number, w: number, h: number, c: Color3, r: number, z: number)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.one * 0.5
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.ZIndex = z
		f.BorderSizePixel = 0
		f.BackgroundColor3 = c
		local cut = Instance.new("UICorner")
		cut.CornerRadius = UDim.new(0, r)
		cut.Parent = f
		f.Parent = area
		return f
	end
	local glass = part(165, 145, 280, 248, blue, 24, 1)
	glass.Name = "SpecimenGlass"
	local tint = Instance.new("UIGradient")
	tint.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.33),
		NumberSequenceKeypoint.new(0.06, 0.83),
		NumberSequenceKeypoint.new(0.13, 0.60),
		NumberSequenceKeypoint.new(0.16, 0.88),
		NumberSequenceKeypoint.new(0.76, 0.97),
		NumberSequenceKeypoint.new(0.95, 0.76),
		NumberSequenceKeypoint.new(1, 0.23),
	})
	tint.Parent = glass
	local lights = { glass }
	-- Glossy glass with a luminous lip at either end of the cylinder.
	-- Stacked horizontal chords give the rims an elliptical perspective.
	local function ellipse(y: number, rx: number, ry: number, color: Color3, z: number, lit: boolean)
		for j = -ry + 1, ry - 1, 2 do
			local width = 2 * rx * math.sqrt(1 - (j / ry) ^ 2)
			local line = part(165, y + j, width, 3, color, 1, z)
			if lit then
				table.insert(lights, line)
			end
		end
	end
	for _, y in { 39, 249 } do
		ellipse(y, 139, 14, Color3.fromRGB(9, 53, 112), 3, false)
		ellipse(y, 125, 11, blue, 4, true)
		ellipse(y, 107, 8, WHITE, 5, false)
		ellipse(y, 98, 6, blue, 6, true)
	end
	for _, x in { 40, 290 } do
		part(x, 145, 11, 190, WHITE, 6, 2).BackgroundTransparency = 0.74
		part(x, 83, 4, 43, WHITE, 2, 3).BackgroundTransparency = 0.23
	end
	for _, x in { 27, 303 } do
		part(x, 145, 4, 211, WHITE, 2, 2).BackgroundTransparency = 0.44
	end
	for _, y in { 21, 269 } do
		local casing = part(165, y, 312, 34, WHITE, 17, 2)
		local trim = Instance.new("UIStroke")
		trim.Thickness = 2.6
		trim.Color = Color3.fromRGB(32, 47, 114)
		trim.Parent = casing
		local highlight = part(165, y - 14, 270, 3, WHITE, 2, 3)
		highlight.BackgroundTransparency = 0.24
		part(165, y + 14, 273, 3, Color3.fromRGB(60, 73, 170), 2, 3).BackgroundTransparency = 0.48
		local metallic = Instance.new("UIGradient")
		metallic.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(72, 101, 176)),
			ColorSequenceKeypoint.new(0.16, WHITE),
			ColorSequenceKeypoint.new(0.32, Color3.fromRGB(164, 229, 255)),
			ColorSequenceKeypoint.new(0.63, WHITE),
			ColorSequenceKeypoint.new(0.88, Color3.fromRGB(182, 164, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(86, 125, 179)),
		})
		metallic.Parent = casing
		part(165, y, 265, 24, Color3.fromRGB(10, 30, 70), 12, 3)
		table.insert(lights, part(165, y, 181, 11, blue, 5, 4))
		part(165, y - 2, 146, 3, WHITE, 2, 5)
		for _, x in { 53, 68, 262, 277 } do
			part(x, y, 8, 11, Color3.fromRGB(189, 255, 36), 3, 4).Rotation = 18
		end
	end
	return lights
end

return function(props: any)
	local stage = React.useRef(nil :: Frame?)
	local subject = React.useRef(nil :: Frame?)
	local unknown = React.useRef(nil :: Frame?)
	local magnify = React.useRef(nil :: UIScale?)
	local rays = React.useRef(nil :: ImageLabel?)
	local halo = React.useRef(nil :: ImageLabel?)
	local ground = React.useRef(nil :: ImageLabel?)
	local flare = React.useRef(nil :: ImageLabel?)
	local ring = React.useRef(nil :: Frame?)
	local rim = React.useRef(nil :: UIStroke?)
	local count = strength(props.Outcome)
	local accent = props.Color :: Color3

	React.useEffect(function()
		local area, art, zoom = assert(stage.current), assert(subject.current), assert(magnify.current)
		local card, backlight = assert(unknown.current), assert(halo.current)
		local landingLight = assert(ground.current)
		local burst, core, wave, border =
			assert(rays.current), assert(flare.current), assert(ring.current), assert(rim.current)
		local rng = Random.new(1609)
		local scene = scenery(area, props.Outcome)
		local lights = capsule(area)
		local wind = props.Outcome == "Wind"
		local rainbow = props.Outcome == "Rainbow"
		local fire = props.Outcome == "Flame"
		local golden = props.Outcome == "Golden"
		local diamond = props.Outcome == "Diamond"
		local cosmic = props.Outcome == "Cosmic"
		local gold = Color3.fromRGB(255, 199, 62)
		local lit = false
		local function illuminate()
			if lit then
				return
			end
			lit = true
			for i, lamp in lights do
				lamp.BackgroundColor3 = if cosmic
					then (if i == 1 then Color3.fromRGB(139, 65, 255) else gold)
					else accent
			end
		end
		if props.Reduced and props.Outcome ~= "Fail" then
			scene(0)
			illuminate()
		end
		local stars = {}
		if cosmic or golden or diamond or rainbow then
			for i = 1, if cosmic then 14 else 8 do
				local star = Instance.new("Frame")
				star.Name = "OrbitStar"
				star.AnchorPoint = Vector2.one * 0.5
				star.BackgroundColor3 = if i % 2 == 0 and not diamond then gold else WHITE
				star.BorderSizePixel = 0
				star.Rotation = 45
				for _, angle in { -45, 45 } do
					local ray = Instance.new("Frame")
					ray.AnchorPoint = Vector2.one * 0.5
					ray.Position = UDim2.fromScale(0.5, 0.5)
					ray.Size = UDim2.fromScale(0.24, if angle == 45 then 2.8 else 2.1)
					ray.Rotation = angle
					ray.BackgroundColor3 = star.BackgroundColor3
					ray.BorderSizePixel = 0
					ray.ZIndex = 17
					ray.Parent = star
				end
				star.Visible = false
				star.ZIndex = 17
				star.Parent = area
				table.insert(stars, star)
			end
		end
		Assets.bind(burst)
		local streaks = {}
		for i = 1, 9 + count * 3 do
			local ray = Instance.new("Frame")
			ray.Name = "RevealStreak"
			ray.AnchorPoint = Vector2.new(0, 0.5)
			ray.BackgroundColor3 = accent:Lerp(WHITE, 0.7)
			ray.BorderSizePixel = 0
			ray.Visible = false
			ray.ZIndex = 11
			local fade = Instance.new("UIGradient")
			fade.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.82),
				NumberSequenceKeypoint.new(0.34, 0.08),
				NumberSequenceKeypoint.new(1, 1),
			})
			fade.Parent = ray
			ray.Parent = area
			streaks[i] = ray
		end
		local sparks = {}
		local amount = 10 + count * 9
		for i = 1, amount do
			local node = Instance.new("ImageLabel")
			node.Name = "RevealSpark"
			node.Image = STAR
			node.AnchorPoint = Vector2.new(0.5, 0.5)
			node.BackgroundTransparency = 1
			node.ImageColor3 = if cosmic
				then gold:Lerp(WHITE, (i % 3) * 0.35)
				elseif props.Outcome == "Rainbow" then Color3.fromHSV(i / amount, 0.78, 1)
				elseif i % 3 == 0 then WHITE
				else accent:Lerp(WHITE, 0.24)
			node.Visible = false
			node.ZIndex = 16
			node.Parent = area
			sparks[i] = {
				node = node,
				angle = i * math.pi * 2 / amount + rng:NextNumber(-0.16, 0.16),
				distance = rng:NextNumber(70, 151),
				life = rng:NextNumber(0.48, 0.92),
				delay = if i % 4 == 0 then 0.17 else rng:NextNumber(0, 0.075),
				size = rng:NextNumber(13, 24),
			}
		end
		local viewport: ViewportFrame?
		local model: Model?
		local orbit: { Part } = {}
		props.Bind(function(age: number, impact: number, reduced: boolean, shake: boolean)
			if not viewport then
				viewport = art:FindFirstChildWhichIsA("ViewportFrame", true)
			end
			if viewport and (not model or not model.Parent) then
				local world = viewport:FindFirstChildOfClass("WorldModel")
				model = if world then world:FindFirstChildOfClass("Model") else nil
			end
			local after = age - impact
			local won = after >= 0 or reduced
			if won then
				scene(if reduced then 0 else after)
				illuminate()
				for i, star in stars do
					local phase = i * 2.4 + after * 0.35
					star.Position = UDim2.fromOffset(165 + math.cos(phase) * 117, 145 + math.sin(phase) * 90)
					local size = (if i % 3 == 0 then 8 else 5)
						* (if reduced then 1 else 0.76 + 0.35 * math.sin(4 * after + i))
					star.Size = UDim2.fromOffset(size, size)
					star.Visible = true
				end
			end
			local rise = ease(age / (impact * 0.76))
			local brace = ease((age - impact * 0.66) / (impact * 0.22))
			local landAt = 0.49 + count * 0.035
			local flight = unit(after / landAt)
			local toss = 4 * flight * (1 - flight)
			local contact = math.max(0, after - landAt)
			local squash = if after >= landAt then math.sin(math.pi * unit(contact / 0.14)) else 0
			local bounce = math.sin(math.pi * unit((contact - 0.1) / 0.26))
			local settle = ease(after / 0.96)
			local tremor = if shake
				then math.sin(age * 54) * (if won then 1 - ease(after / 0.18) else rise * (1 - brace))
				else 0
			local y = if reduced
				then 0
				elseif won then -(34 + count * 8) * toss - 11 * bounce + 6 * squash
				else 48 * (1 - rise) + 5 * brace
			local x = if reduced then 0 else tremor * (3 + count) + 17 * toss - 7 * bounce
			card.Visible = false
			art.Visible = true
			local idle = if reduced then 0 else ease((after - 0.8) / 0.6)
			art.Position = UDim2.fromOffset(CENTER.X + x, CENTER.Y + y + idle * 8 * math.sin(after * 2.7))
			art.Rotation = if reduced then 0 elseif won then 10 * toss - 6 * bounce else -13 * (1 - rise)
			art.Size = UDim2.fromOffset(270 * (1 + 0.10 * squash), 207 / (1 + 0.10 * squash))
			zoom.Scale = if reduced
				then 1
				elseif won then 1 + (0.10 + 0.06 * count) * (1 - settle) + 0.08 * bounce
				else 0.26 + 0.73 * rise - 0.06 * brace
			zoom.Scale += idle * 0.13
			if viewport then
				viewport.ImageColor3 = if reduced then WHITE elseif won then WHITE else SHADOW
				viewport.LightColor = if not reduced and won then WHITE:Lerp(accent, (1 - settle) * 0.28) else WHITE
			end
			if model then
				local yaw = if reduced
					then 0
					elseif won then -0.28 - math.pi * 2 * (1 - ease(after / 1.15)) + 0.16 * bounce + math.max(
						0,
						after - 1.15
					) * 0.85
					else -0.72 - (1 - rise) * math.pi * 2
				model:PivotTo(CFrame.Angles(0, yaw, 0))
				if won and not reduced then
					if #orbit == 0 then
						for i = 1, if cosmic or wind or rainbow then 48 elseif fire then 18 else 6 + count * 2 do
							local shard = Instance.new("Part")
							shard.Name = "RewardFacet"
							shard.Anchored = true
							shard.CanCollide, shard.CanTouch, shard.CanQuery = false, false, false
							shard.Material = Enum.Material.Neon
							shard.Color = if cosmic
								then gold:Lerp(WHITE, if i % 12 == 1 then 0.9 else 0.17)
								elseif count == 3 then Color3.fromHSV(i / (6 + count * 2), 0.78, 1)
								else accent:Lerp(WHITE, (i % 3) * 0.25)
							if golden then
								shard.Shape = Enum.PartType.Cylinder
								shard.Color = gold
							elseif (cosmic and i % 12 == 1) or fire then
								shard.Shape = Enum.PartType.Ball
							end
							shard.Parent = model.Parent
							table.insert(orbit, shard)
						end
					end
					for i, shard in orbit do
						local theta = i * math.pi * 2 / #orbit + after * 3.4
						local radius = 1.48 + 0.38 * (1 - settle)
						if wind or rainbow then
							local u = ((i - 1) % 24) / 24
							local angle = u * math.pi * 0.88
								+ after * (if wind then 3.8 else 2.2)
								+ (if i > 24 then math.pi else 0)
							local thickness = 0.024 + 0.083 * u
							shard.Size = Vector3.new(0.20, thickness, thickness)
							shard.Color = if wind
								then Color3.fromRGB(57, 255, 194):Lerp(WHITE, u ^ 2)
								else Color3.fromHSV((u * 0.87 + after * 0.23) % 1, 0.76, 1)
							shard.CFrame = CFrame.Angles(-0.09, 0, 0.12 * math.sin(after * 2))
								* CFrame.Angles(0, angle, 0)
								* CFrame.new(0, (if i > 24 then -0.92 else 0.98) + u * 0.28, radius + 0.12)
							continue
						elseif fire then
							local u = (after * 0.85 + i * 0.618) % 1
							local heat = 0.24 * (1 - u) + 0.045
							shard.Color = Color3.fromRGB(255, 225, 52):Lerp(Color3.fromRGB(255, 61, 9), u)
							shard.Size = Vector3.new(heat, heat * 2, heat)
							shard.CFrame = CFrame.new(1.37 * math.cos(theta), -1.08 + u * 2.35, 0.96 * math.sin(theta))
								* CFrame.Angles(0, 0, 0.28 * math.sin(theta))
							continue
						elseif golden or diamond then
							local pos = CFrame.new(
								radius * math.sin(theta * 0.5 + i * math.pi),
								-0.65 + 0.30 * math.cos(i + after * 2),
								radius * math.cos(theta * 0.5 + i * math.pi)
							)
							if golden then
								shard.Size = Vector3.new(0.055, 0.25, 0.25)
								shard.CFrame = pos * CFrame.Angles(0, after * 4 + i, 0.35)
							else
								shard.Size = Vector3.new(0.19, 0.28, 0.19)
								shard.Color = Color3.fromRGB(49, 219, 255)
									:Lerp(WHITE, 0.5 + 0.48 * math.sin(i + after * 4))
								shard.CFrame = pos * CFrame.Angles(math.pi / 4, theta, math.pi / 4)
							end
							continue
						elseif cosmic then
							local planet = i % 12 == 1
							local length = 2 * radius * math.tan(math.pi / #orbit)
							shard.Size = if planet
								then Vector3.one * 0.23
								else Vector3.new(length + 0.014, 0.049, 0.049)
							shard.CFrame = CFrame.Angles(
								0.22 + 0.16 * math.cos(after * 1.7),
								0,
								0.41 + 0.15 * math.sin(after * 1.3)
							) * CFrame.Angles(0, theta, 0) * CFrame.new(0, 0, radius)
							continue
						end
						local size = 0.09 + 0.055 * (i % 2) + 0.055 * toss
						shard.Size =
							Vector3.new(size, if shard.Shape == Enum.PartType.Ball then size else size * 1.65, size)
						shard.CFrame = CFrame.new(
							radius * math.sin(theta),
							0.44 * math.sin(theta * 2) - 0.5,
							radius * math.cos(theta)
						) * CFrame.Angles(theta, theta, math.pi / 4)
					end
				end
			end

			local echo = if reduced then 0 elseif won then 1 - ease(after / 0.86) else rise * 0.43
			burst.ImageTransparency = 1 - echo * (0.47 + count * 0.11) - idle * (0.18 + 0.06 * math.sin(after * 3))
			burst.Rotation = if won
				then 24 + math.min(1, after) * 63 + idle * math.max(0, after - 1) * 14
				else rise * 24
			burst.Size = UDim2.fromOffset(
				154 + 152 * (if won then ease(after / 0.44) else rise),
				154 + 152 * (if won then ease(after / 0.44) else rise)
			)
			local whiteFlash = if not reduced and won then (1 - ease(after / 0.18)) * (0.40 + count * 0.09) else 0
			core.ImageTransparency = 1 - whiteFlash
			backlight.Position = UDim2.fromOffset(CENTER.X, CENTER.Y + (if won then 0 else y * 0.6))
			backlight.ImageTransparency = 1
				- (if reduced then 0 elseif won then 0.34 + 0.66 * echo else 0.19 + 0.69 * rise)
			landingLight.Size = UDim2.fromOffset(116 - 38 * toss + 26 * squash, 26 + 9 * squash)
			landingLight.ImageTransparency = if reduced or not won then 1 else 0.66 + 0.23 * toss - 0.28 * squash
			for i, ray in streaks do
				local t = unit((after - (i % 3) * 0.008) / 0.49)
				ray.Visible = not reduced and won and t < 1
				if ray.Visible then
					local angle = i * math.pi * 2 / #streaks + 0.16
					local radius = 31 + t * (35 + (i % 3) * 12)
					ray.Position =
						UDim2.fromOffset(CENTER.X + math.cos(angle) * radius, CENTER.Y + math.sin(angle) * radius)
					ray.Size = UDim2.fromOffset(52 + (i % 3) * 22 + 28 * t, 3 + i % 3)
					ray.Rotation = math.deg(angle)
					ray.BackgroundTransparency = 0.03 + t * 0.97
				end
			end
			local spread = ease(after / 0.62)
			wave.Size = UDim2.fromOffset(60 + 234 * spread, 49 + 177 * spread)
			border.Transparency = if not reduced and won then 1 - (1 - spread) * 0.82 else 1
			for i, spark in sparks do
				local t = (after - spark.delay) / spark.life
				local alive = not reduced and t >= 0 and t < 1
				spark.node.Visible = alive
				if idle > 0 and i <= 12 then
					local phase = (after * 0.39 + i * 0.37) % 1
					spark.node.Visible = true
					spark.node.Position = UDim2.fromOffset(
						CENTER.X + (if i % 2 == 0 then 1 else -1) * (112 + 21 * math.sin(i + after * 2)),
						234 - phase * 217
					)
					spark.node.ImageTransparency = 1 - idle * math.sin(phase * math.pi)
					spark.node.Size = UDim2.fromOffset(spark.size, spark.size)
					spark.node.Rotation = phase * 175
				elseif alive then
					local distance = 22 + (1 - (1 - t) ^ 2.3) * spark.distance
					spark.node.Position = UDim2.fromOffset(
						CENTER.X + math.cos(spark.angle) * distance,
						CENTER.Y + math.sin(spark.angle) * distance * 0.78 + t * t * 24
					)
					spark.node.Size = UDim2.fromOffset(spark.size * (1 - t * 0.45), spark.size * (1 - t * 0.45))
					spark.node.Rotation = t * 145
					spark.node.ImageTransparency = t * t
				end
			end
		end)
		return function()
			props.Bind(nil)
			for _, star in stars do
				star:Destroy()
			end
			for _, shard in orbit do
				shard:Destroy()
			end
			for _, spark in sparks do
				spark.node:Destroy()
			end
			for _, ray in streaks do
				ray:Destroy()
			end
		end
	end, {})

	return e("Frame", {
		ref = stage,
		Name = "WorkshopPetReveal",
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.fromOffset(330, 290),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		Placeholder = e("Frame", {
			ref = unknown,
			ZIndex = 5,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = not props.Revealed or props.Outcome == "Fail",
		}, {
			Shadow = not props.Revealed and e(UI.PetView, {
				Def = props.Def,
				Animated = true,
				ReducedMotion = props.Reduced,
				ImageColor3 = Color3.fromRGB(28, 32, 63),
				ZIndex = 2,
			}) or nil,
			Label = e(
				UI.Label,
				{ Text = if props.Revealed then "×" else "?", Size = UDim2.fromScale(1, 1), TextSize = 80, ZIndex = 5 }
			),
		}),
		Halo = e("ImageLabel", {
			ref = halo,
			Image = GLOW,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(CENTER.X, CENTER.Y),
			Size = UDim2.fromOffset(285, 254),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ImageColor3 = accent:Lerp(WHITE, 0.29),
			ZIndex = 7,
		}),
		LandingLight = e("ImageLabel", {
			ref = ground,
			Name = "LandingLight",
			Image = GLOW,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(CENTER.X, 244),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ImageColor3 = accent:Lerp(WHITE, 0.38),
			ZIndex = 8,
		}),
		Rays = e("ImageLabel", {
			ref = rays,
			Name = "RevealRays",
			Image = Assets.Sunburst,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(CENTER.X, CENTER.Y),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ImageColor3 = accent:Lerp(WHITE, 0.5),
			ZIndex = 8,
		}),
		Flare = e("ImageLabel", {
			ref = flare,
			Image = Assets.Burst,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(CENTER.X, CENTER.Y),
			Size = UDim2.fromOffset(225, 225),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ZIndex = 10,
		}),
		Ring = e("Frame", {
			ref = ring,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(CENTER.X, CENTER.Y),
			BackgroundTransparency = 1,
			ZIndex = 9,
		}, {
			Shape = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Stroke = e("UIStroke", {
				ref = rim,
				Transparency = 1,
				Thickness = 3,
				Color = accent:Lerp(WHITE, 0.55),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
		}),
		Pet = e("Frame", {
			ref = subject,
			Name = "RewardPose",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(CENTER.X, CENTER.Y),
			Size = UDim2.fromOffset(270, 207),
			BackgroundTransparency = 1,
			Visible = props.Revealed == true and props.Outcome ~= "Fail",
			ZIndex = 15,
		}, {
			Scale = e("UIScale", { ref = magnify }),
			Viewport = e(UI.PetView, {
				Def = props.Def,
				Pet = props.Pet,
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = if props.Revealed then WHITE else SHADOW,
				Animated = false,
			}),
		}),
	})
end
