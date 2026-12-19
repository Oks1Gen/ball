--!strict
-- Decoration in the finished lane frame. No changes to the authored field or its triggers.
local V, C, F, A = Vector3.new, Color3.fromRGB, CFrame.new, CFrame.Angles
local white, ink, silver, gold = C(250, 254, 255), C(19, 31, 66), C(183, 202, 233), C(255, 176, 21)
local blue, foam, ice, plum, hot = C(18, 92, 217), C(40, 224, 255), C(148, 236, 255), C(184, 52, 255), C(255, 87, 9)
local neon = Enum.Material.Neon
local tones = { C(91, 229, 68), gold, foam, ice, plum, hot, gold, C(255, 50, 189) }
local revision = 4

-- Keep the original trim off the field, including obsolete foam and overlapping crest pieces.
local replaced: { [number]: { [string]: boolean } } = {
	[2] = {
		EntryCactus = true,
		CactusArm = true,
		CactusBranch = true,
		CactusFlower = true,
		SandstoneEntryRock = true,
		SandstoneCap = true,
		TempleSunRay = true,
		InsetMedallion = true,
	},
	[3] = {
		Wave1 = true,
		Wave2 = true,
		WaveFoam = true,
		SeaPebble = true,
		FoamBubble = true,
		ShellPearlFoam = true,
		CrestFoamDrop = true,
		SeaShell1 = true,
		SeaShell2 = true,
		ShellRib = true,
		InsetMedallion = true,
		SurfBody1 = true,
		SurfBody2 = true,
		SurfCurl1 = true,
		SurfCurl2 = true,
		SurfFoam = true,
		SurfHighlight = true,
	},
	[4] = { SnowDrift = true, Snowflake = true },
	[5] = {
		AmethystCabochon = true,
		AmethystFacetHalo = true,
		AmethystRailLight = true,
		AmethystEntrySocket = true,
		CrystalGlint1 = true,
		CrystalGlint2 = true,
	},
	[6] = { LavaVent = true, VolcanoCrack = true, VolcanoHotCore = true, EntryLava = true, BasaltBoulder = true },
}
local function archiveTrim(source: Instance, index: number, origin: CFrame)
	local trim = replaced[index]
	if not trim then
		return
	end
	local storage = game:GetService("ServerStorage")
	local archive = storage:FindFirstChild("World1LaneTrimOriginals") or Instance.new("Folder")
	archive.Name = "World1LaneTrimOriginals"
	archive.Parent = storage
	local key = "TrainingLane" .. index
	local prior = archive:FindFirstChild(key)
	local bin = if prior and prior:IsA("Model") then prior else Instance.new("Model")
	bin.Name = key
	bin.WorldPivot = origin
	for _, p in source:GetChildren() do
		if p:IsA("BasePart") then
			local shard = p.Name:match("^CrystalSide") or p.Name:match("^CrystalTip")
			if trim[p.Name] or (shard and index >= 4 and index <= 6) then
				p.Parent = bin
			end
		end
	end
	bin.Parent = archive
end
local function decorate(lane: Instance, index: number): boolean
	local arcade = index == 8
	local source = lane:FindFirstChild(if arcade then "PremiumDecoration" else "BiomeReferenceVisuals")
	local strip = lane:FindFirstChild("TrainingStrip")
	local bar = source and source:FindFirstChild(if arcade then "Goal crossbar" else "GoalWhiteCrossbar", true)
	if not source or not strip or not strip:IsA("BasePart") or not bar or not bar:IsA("BasePart") then
		return false
	end
	local existing = source:FindFirstChild("LaneCraft")
	if existing and existing:GetAttribute("Revision") == revision then
		return true
	end
	local start = strip.Position + Vector3.yAxis * (strip.Size.Y / 2)
	local frame = CFrame.lookAt(start, V(bar.Position.X, start.Y, bar.Position.Z))
	local goal = frame:PointToObjectSpace(bar.Position)
	local back, top, front = goal.Z, goal.Y, strip.Size.X / 2
	local first = front - 1.59
	local tone = tones[index]
	local art = Instance.new("Model")
	art.Name = "LaneCraft"
	art.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	art.WorldPivot = frame
	art:SetAttribute("Revision", revision)
	art:SetAttribute("ThemeId", index)
	art:SetAttribute("GoalZ", back)
	art:SetAttribute("StartZ", first)
	local function part(
		name: string,
		cf: CFrame,
		size: Vector3,
		color: Color3,
		lit: boolean?,
		kind: Enum.PartType?
	): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color = name, size, frame * cf, color
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = not lit and size.Magnitude > 0.6
		if kind then
			p.Shape = kind
		end
		p.Material = if lit and arcade then neon else Enum.Material.SmoothPlastic
		p.Parent = art
		return p
	end
	local function orb(name: string, at: Vector3, d: number, color: Color3, lit: boolean?)
		return part(name, F(at), Vector3.one * d, color, lit, Enum.PartType.Ball)
	end
	local function line(name: string, a: Vector3, b: Vector3, w: number, color: Color3, lit: boolean?)
		return part(name, CFrame.lookAt((a + b) / 2, b), V(w, w, (b - a).Magnitude + w * 0.28), color, lit)
	end
	local function disc(name: string, cf: CFrame, d: number, h: number, color: Color3, lit: boolean?)
		return part(name, cf * A(0, 0, math.pi / 2), V(h, d, d), color, lit, Enum.PartType.Cylinder)
	end
	local function triangle(name: string, a: Vector3, b: Vector3, c: Vector3, depth: number, color: Color3)
		local ab, ac, bc = b - a, c - a, c - b
		if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then
			c, a = a, c
		elseif ac.Magnitude > bc.Magnitude then
			a, b = b, a
		end
		ab, ac, bc = b - a, c - a, c - b
		local r = ac:Cross(ab).Unit
		local z = bc.Unit
		local y = z:Cross(r).Unit
		for _, v in { b, c } do
			local span = math.abs((v - a):Dot(z))
			if span < 0.004 then
				continue
			end
			local sign = if v == b then 1 else -1
			local p = Instance.new("WedgePart")
			p.Name = name
			p.Size = V(depth, math.abs(ab:Dot(y)), span)
			p.CFrame = frame * CFrame.fromMatrix((a + v) / 2, r * sign, y, z * sign)
			p.Anchored = true
			p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
			p.Material, p.Color = Enum.Material.SmoothPlastic, color
			p.Parent = art
		end
	end
	local function jewel(name: string, at: Vector3, r: number, col: Color3)
		for i = 0, 3 do
			local angle = i * math.pi / 2
			local a = at + V(math.cos(angle), 0, math.sin(angle)) * r
			local b = at + V(-math.sin(angle), 0, math.cos(angle)) * r
			local tint = col:Lerp(white, if i % 2 == 0 then 0.06 else 0.4)
			triangle(name, at + V(0, r * 1.54, 0), a, b, 0.022, tint)
			triangle(name, at - V(0, r * 1.16, 0), b, a, 0.022, tint:Lerp(ink, 0.27))
		end
	end
	local function star(at: Vector3, r: number, col: Color3)
		for j = 0, 4 do
			local function point(k: number, d: number)
				local a = (j * 2 + k) * math.pi / 5
				return at + V(math.sin(a), math.cos(a), 0) * d
			end
			triangle("Star", point(0, r), point(-1, r * 0.47), point(1, r * 0.47), 0.11, col)
		end
		disc("Star center", F(at) * A(math.pi / 2, 0, 0), r * 0.87, 0.1, col)
	end

	-- Ellipsoids form petals, leaves and shell ribs without a pile of spherical beads.
	local function oval(name: string, cf: CFrame, size: Vector3, color: Color3)
		local p = part(name, cf, size, color)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	local function rosette(at: Vector3, scale: number)
		local root = F(at) * A(0, 0.12, 0)
		for k = 0, 6 do
			local leaf = root * A(0, k * 2 * math.pi / 7, 0) * F(0, 0.124 * scale, 0.251 * scale) * A(-0.3, 0, 0)
			oval(
				"Agave leaf",
				leaf,
				V(0.269, 0.15, 0.637) * scale,
				if k % 2 == 0 then C(32, 148, 88) else C(92, 185, 69)
			)
		end
		local blossom = root * F(0, 0.294 * scale, 0.02 * scale) * A(0.49, 0, 0)
		for k = 0, 7 do
			local a = k * math.pi / 4
			local col = if k % 2 == 0 then C(247, 51, 100) else C(255, 86, 103)
			oval(
				"Coral petal",
				blossom * A(0, a, 0) * F(0, 0.048 * scale, 0.224 * scale) * A(-0.226, 0, 0),
				V(0.272, 0.175, 0.471) * scale,
				col
			)
		end
		oval("Pollen ring", blossom * F(0, 0.114 * scale, 0), V(0.39, 0.164, 0.39) * scale, C(206, 74, 24))
		oval("Pollen", blossom * F(0, 0.171 * scale, 0), V(0.312, 0.182, 0.312) * scale, C(255, 213, 43))
	end
	-- Side profile in the XY plane. Top and lower edges share their join positions.
	local function band(name: string, pts: { Vector3 }, width: number, depth: number, color: Color3)
		for k = 2, #pts do
			local a, b = pts[k - 1], pts[k]
			local down = V(0, width, 0)
			triangle(name, a, b, a - down, depth, color)
			triangle(name, b, b - down, a - down, depth, color)
		end
	end
	local function crest(at: Vector3, d: number, flip: number)
		local function sample(x: number, y: number, dz: number)
			return at + V(x * flip, y, dz) * d
		end
		local function point(j: number, r: number, dz: number)
			local a = math.pi * 0.945 - j * 0.246
			local radial = (0.606 - j * 0.023) * r
			return sample(0.045 + math.cos(a) * radial, 0.542 + math.sin(a) * radial, dz)
		end
		local base = sample(-0.41, 0.102, 0.11)
		local profile = {
			sample(-1.25, 0.002, 0.11),
			sample(-0.875, 0.121, 0.11),
			sample(-0.684, 0.307, 0.11),
			point(0, 1, 0.11),
			point(0, 0.47, 0.11),
			sample(-0.171, 0.278, 0.11),
			sample(0.134, 0.002, 0.11),
		}
		for i, p in profile do
			triangle("Surf", base, p, profile[i % #profile + 1], 0.41 * d, C(12, 134, 221))
		end
		triangle("Foam lip", sample(-0.684, 0.307, 0.232), point(0, 1, 0.232), point(0, 0.81, 0.232), 0.221 * d, white)
		for j = 1, 20 do
			local a, b = point(j - 1, 1, 0.11), point(j, 1, 0.11)
			local c, e = point(j - 1, 0.47, 0.11), point(j, 0.47, 0.11)
			local tint = C(12, 134, 221):Lerp(C(54, 224, 235), j / 20)
			triangle("Curl", a, b, c, 0.41 * d, tint)
			triangle("Curl", b, c, e, 0.41 * d, tint)
			if j < 17 then
				local aa, bb = point(j - 1, 1, 0.232), point(j, 1, 0.232)
				local cc, ee = point(j - 1, 0.81, 0.232), point(j, 0.81, 0.232)
				triangle("Spindrift", aa, bb, cc, 0.221 * d, white)
				triangle("Spindrift", bb, cc, ee, 0.221 * d, white)
			end
		end
	end
	-- Solid silhouettes with shallow facets. The coloured core closes the back and the sides.
	local function prism(x: number, z: number, w: number, h: number, lean: number, shade: number)
		local frozen = index == 4
		local light = if frozen then C(177, 247, 255) else C(221, 156, 255)
		local mid = if frozen then C(83, 189, 246) else C(160, 77, 222)
		local dark = if frozen then C(46, 125, 208) else C(90, 41, 169)
		local edge = if frozen then C(231, 255, 255) else C(250, 211, 255)
		local cf = F(x, top + 0.346, back + z) * A(0, 0, lean)
		local depth = w * 0.63
		local function vertex(u: number, v: number, t: number)
			return cf * V(u * w, v * h, t)
		end
		local peak = 0.07
		part("Prism core", cf * F(0, h * 0.33, 0), V(w, h * 0.66, depth), mid)
		triangle("Prism crown", vertex(-0.5, 0.66, 0), vertex(peak, 1, 0), vertex(0.5, 0.66, 0), depth, mid)
		local face = depth * 0.5
		local ridge = vertex(-0.091, 0.547, face)
		local root = vertex(-0.091, 0, face)
		for _, sign in { -1, 1 } do
			local corner = vertex(sign * 0.5, 0.66, face)
			local bottom = vertex(sign * 0.5, 0, face)
			local tint = if sign < 0 then light:Lerp(mid, shade) else mid:Lerp(dark, shade + 0.19)
			triangle(
				"Cleavage",
				ridge,
				corner,
				vertex(peak, 1, face),
				0.066,
				if sign < 0 then edge:Lerp(light, shade) else light:Lerp(mid, shade + 0.15)
			)
			triangle("Prism face", corner, ridge, bottom, 0.066, tint)
			triangle("Bevel", bottom, root, ridge, 0.066, tint:Lerp(dark, 0.17))
		end
	end
	local function heart(z: number, screen: boolean)
		local cf = if screen then F(0, 5.48, z) else F(0, 0.222, z) * A(-math.pi / 2, 0, 0)
		local w = if screen then 0.275 else 0.162
		for j, row in { "0110110", "1111111", "1111111", "0111110", "0011100", "0001000" } do
			for k = 1, 7 do
				if row:sub(k, k) == "1" then
					local p = part(
						if screen then "BonusPixel" else "EnamelPixel",
						cf * F((k - 4) * w, (3.5 - j) * w, 0),
						V(w * 0.91, w * 0.91, 0.045),
						if j == 2 and k == 2 then white else tone,
						true
					)
					if screen then
						p.Transparency = 1
					end
				end
			end
		end
	end
	local z = if arcade then 16.06 else front - 0.8
	disc("Coin bezel", F(0, 0.083, z), if arcade then 1.83 else 1.52, 0.16, ink)
	disc("Coin edge", F(0, 0.166, z), if arcade then 1.73 else 1.46, 0.02, tone)
	disc(
		"Coin face",
		F(0, 0.184, z),
		if arcade then 1.52 else 1.32,
		0.024,
		if arcade then ink elseif index == 1 then white else tone:Lerp(ink, 0.29)
	)
	local function glyph(a: number, b: number)
		return V(a, 0.218, z + b)
	end
	if arcade then
		heart(-16.06, true)
		heart(z, false)
	elseif index == 1 then
		for j = 0, 4 do
			local a = 2 * math.pi * j / 5
			local function point(r: number, t: number)
				return glyph(r * math.sin(t), -r * math.cos(t))
			end
			triangle("Leather", glyph(0, 0), point(0.28, a), point(0.28, a + math.pi * 0.4), 0.023, ink)
			line("Stitch", point(0.23, a), point(0.56, a), 0.048, ink)
			disc("Leather panel", F(point(0.55, a)), 0.17, 0.026, ink)
		end
	elseif index == 2 or index == 4 or index == 7 then
		local n = if index == 4 then 6 elseif index == 7 then 5 else 8
		for j = 1, n do
			local a = 2 * math.pi * j / n
			local function polar(r: number, da: number)
				return glyph(r * math.sin(a + da), -r * math.cos(a + da))
			end
			if index == 4 then
				line("Frost core", glyph(0, 0), polar(0.55, 0), 0.065, white)
				for _, s in { -1, 1 } do
					line("Ice fork", polar(0.29, 0), polar(0.46, s * 0.32), 0.05, white)
				end
			else
				local angle = math.pi / n
				triangle(
					"Enamel ray",
					polar(0.61, 0),
					polar(0.29, -angle),
					polar(0.29, angle),
					0.04,
					if index == 7 then blue else gold
				)
			end
		end
		if index ~= 4 then
			disc("Enamel center", F(glyph(0, 0)), 0.53, 0.04, if index == 7 then blue else C(255, 240, 97))
		end
	elseif index == 3 then
		local prev = glyph(0, 0)
		for j = 1, 15 do
			local a = j * 0.58
			local pt = glyph(math.cos(a) * j * 0.035, math.sin(a) * j * 0.035)
			line("Spiral", prev, pt, 0.092, white)
			disc("Spiral joint", F(pt), 0.094, 0.093, white)
			prev = pt
		end
	elseif index == 5 then
		for _, s in { -1, 1 } do
			triangle(
				"Cut gem",
				glyph(0, 0.54),
				glyph(0, -0.36),
				glyph(0.55 * s, -0.12),
				0.03,
				if s == 1 then C(245, 181, 255) else white
			)
		end
	else
		disc("Flame base", F(glyph(0, 0.12)), 0.79, 0.04, C(255, 92, 5))
		triangle("Flame", glyph(-0.39, 0.12), glyph(0.38, 0.13), glyph(-0.19, -0.61), 0.047, C(255, 94, 5))
		triangle("Flame", glyph(0, 0.2), glyph(0.35, 0.22), glyph(0.36, -0.36), 0.045, hot)
		disc("Flame seed", F(0, 0.252, z + 0.21), 0.41, 0.02, C(255, 224, 42), true)
	end

	for _, s in { -1, 1 } do
		local x = 3.84 * s
		if not arcade then
			part("Threshold", F(s * 2.35, 0.07, z), V(2.94, 0.06, 0.16), tone)
			part(
				"Apron",
				F(s * 3.8, 0.38, front - 0.64),
				V(1.02, 0.76, 1.29),
				if index == 1 or index == 6 then ink else tone:Lerp(ink, 0.43)
			)
			part(
				"Apron cap",
				F(s * 3.8, 0.807, front - 0.64),
				V(1.08, 0.1, 1.3),
				if index == 1 then white elseif index == 6 then C(60, 49, 56) else tone:Lerp(white, 0.57)
			)
			if s == 1 then
				part(
					"Entry riser",
					F(0, -0.184, front - 0.541),
					V(8.69, 0.362, 1.123),
					if index == 1 then ink elseif index == 6 then C(43, 37, 56) else tone:Lerp(ink, 0.54)
				)
				part("Inlay", F(0, -0.187, front + 0.039), V(7.86, 0.047, 0.045), tone:Lerp(white, 0.21))
			end
			for j = 1, 3 do
				disc("Rivet", F(s * (1.15 + j * 0.68), 0.073, front - 0.24), 0.109, 0.06, silver)
			end
		end
		local function ridge(j: number)
			return first + (back - 0.15 - first) * j / 6
		end
		for j = 1, 6 do
			local mid = (ridge(j - 1) + ridge(j)) / 2
			local gap = ridge(0) - ridge(1) - 0.66
			if arcade then
				for k = 0, 3 do
					local h = 0.16 + 0.067 * ((j + k * 3) % 4)
					part(
						"Beat",
						F(s * 4.626, 0.09 + h / 2, mid + 0.38 * (k - 1.5)),
						V(0.055, h, 0.28),
						if k % 2 == 0 then foam else tone,
						true
					)
				end

				for k = 1, 3 do
					local lamp = mid + (k - 2) * 1.123
					part("Runner", F(s * 4.29, 0.561, lamp), V(0.52, 0.07, 0.932), if k == 2 then tone else foam, true)
				end
			elseif index == 1 then
				part("Stadium padding", F(x, 0.83, mid), V(0.55, 0.29, gap), ink)
				for k = -1, 1, 2 do
					part("Team stripe", F(x, 0.835, mid + k * 0.16) * A(0, 0.34 * s, 0), V(0.58, 0.304, 0.16), white)
				end
			elseif index == 2 then
				part("Honey sandstone", F(x, 0.771, mid), V(0.554, 0.231, gap), C(247, 188, 109))
				part("Sandstone lip", F(x, 0.93, mid), V(0.603, 0.092, gap), C(255, 218, 156))
				for k = -1, 1 do
					local a = F(x, 0.99, mid + k * 0.398) * A(0, math.pi / 4, 0)
					part("Lozenge", a, V(0.192, 0.036, 0.192), if k == 0 then C(17, 158, 166) else C(188, 108, 49))
				end
			elseif index == 3 then
				part("Turquoise channel", F(x, 0.768, mid), V(0.54, 0.156, gap), C(20, 178, 205))
				for _, edge in { -1, 1 } do
					part("Ceramic curb", F(x + edge * 0.284, 0.758, mid), V(0.079, 0.253, gap), C(226, 249, 249))
				end
				for k = 0, 2 do
					local dz = mid + gap * (0.29 - k * 0.29)
					part(
						"Water glint",
						F(x + (k - 1) * 0.07, 0.855, dz) * A(0, -0.23, 0),
						V(0.046, 0.02, 0.41 - k * 0.067),
						if k == 1 then white else C(96, 225, 230)
					)
				end
				if j == 2 or j == 5 then
					for k = -2, 2 do
						oval(
							"Shell pleat",
							F(x, 0.919, mid + 0.236) * A(0, k * 0.427, 0) * F(0, 0.024, -0.235) * A(0.22, 0, 0),
							V(0.228, 0.174, 0.636 - 0.065 * math.abs(k)),
							if k % 2 == 0 then C(255, 174, 128) else C(255, 219, 169)
						)
					end
				end
			elseif index == 4 then
				part("Glacier", F(x, 0.785, mid), V(0.534, 0.266, gap), C(78, 159, 230))
				part("Snow ledge", F(x, 0.946, mid), V(0.563, 0.092, gap), C(226, 250, 255))
				for _, k in { -1, 1 } do
					local face = x + k * 0.273
					local base = mid - gap / 2
					triangle(
						"Cut ice",
						V(face, 0.91, base),
						V(face, 0.91, base + gap * 0.38),
						V(face, 0.694, base + gap * 0.258),
						0.025,
						C(156, 224, 255)
					)
					triangle(
						"Cut ice",
						V(face, 0.675, base + gap * 0.5),
						V(face, 0.675, base + gap * 0.95),
						V(face, 0.868, base + gap * 0.747),
						0.025,
						C(117, 205, 252)
					)
				end
				for k = -1, 1 do
					part(
						"Polar mark",
						F(x, 0.999, mid + k * 0.207) * A(0, math.pi / 4, 0),
						V(0.148, 0.019, 0.148),
						if k == 0 then blue else ice
					)
				end
			elseif index == 5 then
				part("Violet enamel", F(x, 0.776, mid), V(0.55, 0.255, gap), C(68, 39, 117))
				for _, k in { -1, 1 } do
					part("Silver fillet", F(x + k * 0.243, 0.92, mid), V(0.052, 0.069, gap), silver)
				end
				part("Gem bezel", F(x, 0.93, mid) * A(0, math.pi / 4, 0), V(0.391, 0.087, 0.391), silver)
				part("Cut amethyst", F(x, 0.99, mid) * A(0, math.pi / 4, 0), V(0.267, 0.064, 0.267), plum)
				for _, k in { -1, 1 } do
					part("Taper", F(x, 0.916, mid + k * 0.627), V(0.072, 0.037, 0.704), C(219, 169, 255))
				end
			elseif index == 6 then
				part("Lava sill", F(x, 0.785, mid), V(0.608, 0.282, gap), C(46, 45, 58))
				part("Obsidian bed", F(x, 0.946, mid), V(0.451, 0.066, gap), C(82, 48, 53))
				local a = mid - gap / 2
				for k = 0, 3 do
					local dz = gap * 0.25
					local dx = (-1) ^ (k + j) * 0.079
					local pa, pb = V(x + dx, 0.982, a + dz * k), V(x - dx, 0.982, a + dz * (k + 1))
					line("Vein", pa, pb, 0.084, C(220, 59, 12))
					line("Seam", pa + V(0, 0.04, 0), pb + V(0, 0.04, 0), 0.032, C(255, 169, 37))
				end
				for _, k in { -1, 1 } do
					part("Slag rim", F(x + 0.245 * k, 0.977, mid), V(0.122, 0.18, gap), C(58, 54, 67))
				end
			else
				part("Royal sash", F(x, 0.8, mid), V(0.57, 0.24, gap), blue)
				for k = -1, 1 do
					part("Gold leaf", F(x, 0.95, mid + k * 0.52) * A(0, k * 0.69, 0), V(0.21, 0.083, 0.47), gold)
				end
			end
		end
		if index == 1 then
			line("Flagpole", V(x, 0.832, z), V(x, 2.52, z), 0.079, silver)
			orb("Finial", V(x, 2.55, z), 0.17, silver)
			triangle("Flag", V(x, 2.43, z), V(x, 1.78, z), V(x - s * 0.96, 2.13, z), 0.077, blue)
			line("Stripe", V(x - s * 0.43, 2.29, z + 0.051), V(x - s * 0.24, 1.88, z + 0.051), 0.072, white)
			part("Blue corner", F(s * 2.822, top - 0.07, back), V(0.29, 0.41, 0.31), ink)
			part("Boot", F(s * 2.822, 0.31, back), V(0.28, 0.56, 0.27), ink)
		elseif index == 2 then
			local desert = C(192, 104, 55)
			disc("Terracotta bowl", F(x, 0.914, z + 0.11), 0.894, 0.131, desert)
			disc("Painted rim", F(x, 0.993, z + 0.11), 0.958, 0.047, C(255, 222, 164))
			disc("Loam", F(x, 1.016, z + 0.11), 0.791, 0.039, C(124, 67, 46))
			rosette(V(x, 1.03, z + 0.11), 1.103)
			for j = 2, 4, 2 do
				disc("Sandy pocket", F(x, 1.076, ridge(j)), 0.609, 0.081, desert)
				rosette(V(x, 1.109, ridge(j)), if j == 2 then 0.737 else 0.68)
			end
			for j = 1, 3 do
				part(
					"Tile",
					F(s * (1.404 + 0.47 * j), 0.127, z) * A(0, math.pi / 4, 0),
					V(0.239, 0.035, 0.239),
					if j == 2 then C(12, 164, 168) else desert
				)
			end
			for j = 1, 3 do
				part(
					"Temple tile",
					F(s * 3.262, 0.98 + 0.427 * j, back + 0.26) * A(0, 0, math.pi / 4),
					V(0.303, 0.303, 0.081),
					if j == 2 then C(23, 160, 169) else gold
				)
			end
		elseif index == 3 then
			part("Wave stand", F(x, 0.929, z + 0.108), V(1.05, 0.147, 0.84), blue)
			crest(V(x, 0.996, z + 0.071), 0.612, s)
			for _, edge in { -1, 1 } do
				part("White glaze", F(x + edge * 0.401, 0.461, z + 0.817), V(0.067, 0.516, 0.053), white)
			end
			for j = 1, 3 do
				local pz = back + 0.228
				local y = 0.76 * j
				part("Sea tile", F(s * 3.265, y, pz) * A(0, 0, math.pi / 4), V(0.32, 0.32, 0.071), C(46, 134, 195))
				part(
					"Sea tile inlay",
					F(s * 3.265, y, pz + 0.051) * A(0, 0, math.pi / 4),
					V(0.171, 0.171, 0.038),
					white
				)
			end
		elseif index == 4 then
			local at = V(x, 0.853, z + 0.08)
			part("Ice foot", F(at + V(0, 0.091, 0)), V(0.918, 0.195, 0.881), C(91, 177, 235))
			for k = -1, 1 do
				local h = if k == 0 then 1.173 else (if k == -1 then 0.626 else 0.773)
				local base = at + V(k * 0.282, 0.163, if k == 0 then -0.084 else 0.15)
				local peak = base + V(0.18 * k, h, 0)
				triangle(
					"Ice fin",
					base - V(0.199, 0, 0),
					base + V(0.202, 0, 0),
					peak,
					0.44,
					if k == 0 then ice else C(83, 192, 246)
				)
				triangle(
					"Facet",
					base + V(0, 0, 0.225),
					base + V(0.202, 0, 0.225),
					peak + V(0, 0, 0.225),
					0.02,
					C(220, 250, 255)
				)
			end
			part("Ice column", F(s * 3.261, 1.495, back + 0.247), V(0.413, 2.093, 0.078), ice)
			for k = -1, 1 do
				local dx = s * (3.28 + 0.204 * k)
				triangle(
					"Icicle",
					V(dx - 0.108, top + 0.093, back + 0.344),
					V(dx + 0.106, top + 0.093, back + 0.344),
					V(dx, top - (if k == 0 then 0.701 else 0.394), back + 0.344),
					0.177,
					white
				)
			end
		elseif index == 5 then
			local here = V(x, 0.92, z + 0.075)
			part("Stone plinth", F(here), V(0.794, 0.135, 0.769), C(54, 27, 93))
			part("Bezel", F(here + V(0, 0.084, 0)) * A(0, 0.785, 0), V(0.57, 0.113, 0.57), silver)
			jewel("Pendant", here + V(0, 0.48, 0), 0.354, C(183, 81, 226))
			for _, k in { -1, 1 } do
				line("Setting", here + V(k * 0.261, 0.064, 0), here + V(k * 0.347, 0.43, 0), 0.078, silver)
			end
		elseif index == 6 then
			part("Basalt foot", F(x, 0.957, z + 0.11), V(0.944, 0.202, 0.951), C(50, 41, 57))
			for k = -1, 1 do
				local dx = x + k * 0.259
				local h = if k == 0 then 0.818 else 0.475 + k * 0.077
				local cf = F(dx, 1.031 + h / 2, z + 0.1 + k * 0.117)
				part("Basalt prism", cf, V(0.31, h, 0.54), C(66 + 9 * k, 52 + 8 * k, 61 + 8 * k))
				part("Cooling band", cf * F(0, h / 2 - 0.081, 0), V(0.316, 0.066, 0.547), if k == 0 then gold else hot)
				part("Flat ash cap", cf * F(0, h / 2, 0), V(0.323, 0.121, 0.552), C(50, 45, 57))
			end
		elseif index == 7 then
			for j = 0, 5 do
				local a = j * 0.193
				local pt = V(s * (2.19 + 1.26 * math.sin(a)), top + 0.56 + j * 0.367, back + 0.51)
				for _, dir in { -1, 1 } do
					part(
						"Laurel leaf",
						F(pt + V(dir * 0.169, 0.082, 0)) * A(0, 0, -dir * 0.896),
						V(0.157, 0.585, 0.169),
						gold
					)
				end
				if j > 0 then
					line("Laurel", pt, pt - V(s * 1.26 * (math.sin(a) - math.sin(a - 0.193)), 0.367, 0), 0.095, gold)
				end
			end
			part("Silk pennant", F(s * 3.272, top - 0.66, back + 0.41), V(0.798, 1.569, 0.097), blue)
			star(V(s * 3.272, top - 0.61, back + 0.538), 0.32, gold)
			star(V(x, 1.457, z), 0.54, gold)
		else
			for k = -1, 1, 2 do
				disc(
					"Arcade button",
					F(s * 4.24 + k * 0.226, 0.95, 13.63),
					0.31,
					0.093,
					if k == 1 then tone else foam,
					true
				)
			end

			-- Two banks of chevrons on the return rails and a winged star above the marquee.
			for k = 1, 3 do
				local len = 1.896 - k * 0.244
				local f = F(s * (0.788 + len / 2), 8.622 + (2 - k) * 0.296, -16.77) * A(0, 0, s * 0.165)
				part("Wing case", f, V(len + 0.129, 0.315, 0.318), ink)
				part("Wing", f * F(0, 0, 0.169), V(len, 0.146, 0.084), if k == 3 then tone else foam, true)
			end
			for k = 1, 6 do
				local at = V(s * 3.93, 0.773, 11.67 - 4.1 * (k - 1))
				for _, sign in { -1, 1 } do
					line("Turbo", at, at + V(sign * 0.236, 0, 0.249), 0.087, foam, true)
				end
			end
			for k = 1, 5 do
				part(
					"Meter",
					F(s * (1.569 + k * 0.28), 5.53, -16.095),
					V(0.17, 0.53, 0.055),
					if k % 2 == 0 then tone else foam,
					true
				)
			end
		end
	end
	if index == 2 then
		local sun = F(0, top + 0.93, back + 0.49) * A(math.pi / 2, 0, 0)
		disc("Sunstone", sun, 1.14, 0.22, C(222, 99, 15))
		disc("Sun", sun * F(0, 0.139, 0), 0.94, 0.096, C(255, 215, 58), true)
		for j = 0, 7 do
			local function ray(a: number, r: number)
				return V(math.sin(a) * r, top + 0.93 + math.cos(a) * r, back + 0.5)
			end
			local a = j * math.pi / 4
			triangle("Sun rays", ray(a, 1.079), ray(a - 0.31, 0.528), ray(a + 0.31, 0.528), 0.21, gold)
		end
	elseif index == 3 then
		crest(V(0.289, top + 0.439, back - 0.017), 2.365, 1)
		local tip = V(0, top + 0.5, back + 0.71)
		band("Undertow", {
			tip + V(-3.45, 0.017, 0),
			tip + V(-2.569, 0.039, 0),
			tip + V(-1.43, 0.353, 0),
			tip + V(-0.02, 0.251, 0),
			tip + V(0.81, 0.098, 0),
			tip + V(2.27, 0.178, 0),
			tip + V(3.43, 0.05, 0),
		}, 0.23, 0.186, C(33, 171, 215))
	elseif index == 4 then
		for j = -3, 3 do
			local k = math.abs(j)
			prism(
				j * 0.901,
				-0.149 - 0.058 * k,
				1.083 - 0.062 * k,
				2.526 - k * 0.423,
				-j * 0.096,
				if k % 2 == 0 then 0.071 else 0.282
			)
		end
		local cap = V(0, top + 0.551, back + 0.231)
		band("Snow cornice", {
			cap + V(-3.751, 0.066, 0),
			cap + V(-2.51, 0.052, 0),
			cap + V(-1.39, 0.192, 0),
			cap + V(0.011, 0.067, 0),
			cap + V(1.71, 0.165, 0),
			cap + V(2.481, 0.016, 0),
			cap + V(3.759, 0.078, 0),
		}, 0.261, 0.563, C(241, 252, 255))
		local plaque = F(cap + V(0, 0.119, 0.325)) * A(0, 0, math.pi / 4)
		part("Winter badge", plaque, V(0.984, 0.984, 0.23), white)
		part("Cold enamel", plaque * F(0, 0, 0.129), V(0.857, 0.857, 0.098), blue)
		for k = 0, 5 do
			local a = k * math.pi / 3
			local cf = F(cap + V(0, 0.119, 0.541)) * A(0, 0, a)
			part("Snowflake arm", cf * F(0, 0.184, 0), V(0.054, 0.367, 0.051), white)
			for _, s in { -1, 1 } do
				part("Snowflake barb", cf * F(s * 0.054, 0.237, 0) * A(0, 0, -0.743 * s), V(0.046, 0.179, 0.049), white)
			end
		end
	elseif index == 5 then
		for j = -2, 2 do
			local k = math.abs(j)
			prism(j * 1.214, -0.091 - 0.18 * k, 1.549 - 0.204 * k, 3.719 - 0.912 * k, -j * 0.151, k * 0.142)
		end
		for _, sign in { -1, 1 } do
			prism(0.883 * sign, 0.514, 0.74, 1.117, -sign * 0.166, 0.02)
			prism(1.919 * sign, 0.279, 0.501, 0.798, -sign * 0.198, 0.197)
		end
		part("Gallery rail", F(0, top + 0.413, back + 0.738), V(6.738, 0.163, 0.227), silver)
	elseif index == 6 then
		-- A single low volcanic ridge with an eroded rim and split lava flow.
		local profile = {
			{ -3.85, 0.39 },
			{ -3.11, 0.94 },
			{ -2.67, 1.52 },
			{ -2.273, 1.447 },
			{ -1.42, 2.638 },
			{ -1.10, 3.319 },
			{ -0.48, 3.156 },
			{ 0.181, 3.04 },
			{ 0.874, 3.251 },
			{ 1.19, 3.114 },
			{ 1.915, 1.91 },
			{ 2.429, 1.62 },
			{ 2.82, 1.769 },
			{ 3.44, 0.75 },
			{ 3.838, 0.391 },
		}
		local function peak(k: number, h: number, dz: number)
			return V(profile[k][1], top + h, back + dz)
		end
		for j = 2, #profile do
			local a = peak(j - 1, profile[j - 1][2], 0)
			local b = peak(j, profile[j][2], 0)
			local col = C(55, 47, 63):Lerp(C(101, 83, 91), (j * 7 % 5) * 0.145)
			local c, d = peak(j - 1, 0.32, 0), peak(j, 0.32, 0)
			triangle("Volcanic slope", a, b, c, 0.92, col)
			triangle("Shadow facet", b, c, d, 0.92, col:Lerp(ink, 0.32))
			if j >= 7 and j <= 9 then
				line("Lava lip", a + V(0, 0.014, 0.46), b + V(0, 0.014, 0.46), 0.149, hot)
			end
		end
		local function flow(path: { { number } }, width: number)
			for j = 2, #path do
				local a, b = path[j - 1], path[j]
				local p, q = V(a[1], top + a[2], back + 0.501), V(b[1], top + b[2], back + 0.501)
				line("Hot stone", p, q, width, C(230, 56, 13))
				local offset = V(0, 0, width * 0.462)
				line("Amber seam", p + offset, q + offset, width * 0.414, C(255, 172, 26))
			end
		end
		flow({
			{ 0.14, 3.066 },
			{ -0.219, 2.683 },
			{ 0.032, 2.318 },
			{ -0.333, 1.871 },
			{ -0.19, 1.381 },
			{ 0.314, 0.982 },
			{
				0.111,
				0.522,
			},
		}, 0.232)
		flow({ { -0.21, 2.701 }, { -0.849, 2.377 }, { -1.015, 1.71 }, { -1.83, 1.326 }, { -2.179, 0.69 } }, 0.107)
		flow({ { 0.02, 2.304 }, { 0.756, 2.139 }, { 1.265, 1.379 }, { 1.89, 1.203 }, { 2.539, 0.574 } }, 0.135)
		for _, s in { -1, 1 } do
			for k = 0, 2 do
				local dx = (0.918 + 0.907 * k) * s
				local foot = V(dx, top + 0.393, back + 0.606)
				triangle(
					"Talus",
					foot - V(0.558, 0, 0),
					foot + V(0.558, 0, 0),
					foot + V(s * 0.211, if k == 1 then 0.569 else 0.348, 0),
					0.253,
					if k == 1 then C(73, 58, 66) else C(41, 36, 49)
				)
			end
		end
	elseif arcade then
		part("Crest foot", F(0, 8.209, -16.97), V(3.93, 0.235, 0.769), ink)
		part("Crest frame", F(0, 8.753, -16.897) * A(0, 0, math.pi / 4), V(1.572, 1.572, 0.51), ink)
		part("Crest outline", F(0, 8.753, -16.604) * A(0, 0, math.pi / 4), V(1.362, 1.362, 0.098), tone, true)
		part("Crest inset", F(0, 8.753, -16.519) * A(0, 0, math.pi / 4), V(1.202, 1.202, 0.081), C(63, 39, 158))
		star(V(0, 8.755, -16.411), 0.608, C(255, 211, 37))
		part("Scan", F(0, 5.5, -16.204), V(6.39, 0.033, 0.031), foam, true).Transparency = 0.73
	end
	local box, size = art:GetBoundingBox()
	local anchor = lane:FindFirstChild("GoalSignAnchor")
	local y = box.Position.Y + size.Y / 2 + 0.24
	local bounds = source :: Model
	if existing then
		existing:Destroy()
	end
	archiveTrim(source, index, frame)
	art.Parent = source
	local b, sz = bounds:GetBoundingBox()
	y = math.max(y, b.Position.Y + sz.Y * 0.5)
	if anchor and anchor:IsA("BasePart") then
		local gui = anchor:FindFirstChild("TrainingLaneSign")
		if gui and gui:IsA("BillboardGui") then
			anchor.Position = V(anchor.Position.X, y + gui.Size.Y.Scale * 0.64, anchor.Position.Z)
		end
	end
	return true
end
local Craft = {}
function Craft.apply(world: Instance)
	if world.Name ~= "World1" then
		return
	end
	local area = world:FindFirstChild("TrainingArea")
	local lanes = area and area:FindFirstChild("Lanes")
	if not lanes then
		return
	end
	for i = 1, 7 do
		local lane = lanes:FindFirstChild("TrainingLane" .. i)
		if not lane then
			continue
		end
		local ok, err = pcall(decorate, lane, if i == 7 and lane:FindFirstChild("PremiumDecoration") then 8 else i)
		if not ok or not err then
			warn("[LaneCraft] " .. lane.Name .. " " .. (if ok then "Missing goal or pitch" else tostring(err)))
		end
	end
end
return Craft
