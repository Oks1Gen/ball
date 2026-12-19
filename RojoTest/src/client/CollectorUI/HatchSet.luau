--!strict
-- A camera-only diorama. Everything lives under the presentation, outside Workspace.
local Set = {}
local cached: ViewportFrame? = nil
local cachedTheme = -1
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi = math.sin, math.cos, math.pi
local hex = Color3.fromHex
local cream, gold, lemon = hex("f7f5ff"), hex("ffb421"), hex("fff08a")
local function make(theme: any, triple: boolean)
	local i, hue = theme.index, theme.accent
	local random = Random.new(82 + i)
	local function u(a: number, b: number)
		return random:NextNumber(a, b)
	end
	local view = Instance.new("ViewportFrame")
	view.Name = theme.name .. " Set"
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundTransparency = 1
	view.Ambient = hex("a6b0d1")
	view.LightColor = hex("fff4df")
	view.LightDirection = V(-0.5, -1, -0.38)
	view.ZIndex = 2
	local camera = Instance.new("Camera")
	camera.FieldOfView = 29.1
	camera.Parent = view
	view.CurrentCamera = camera
	local function solid(cf: CFrame, size: Vector3, c: Color3, kind: Enum.PartType?)
		local part = Instance.new("Part")
		part.Anchored = true
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Material = Enum.Material.SmoothPlastic
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Size = size
		part.CFrame = cf
		part.Shape = kind or Enum.PartType.Block
		part.Color = c
		part.Parent = view
		return part
	end
	local function oval(x: number, y: number, z: number, rx: number, ry: number, rz: number, c: Color3, angle: number?)
		local part = solid(CF(x, y, z) * rot(0, 0, angle or 0), V(rx, ry, rz) * 2, c)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	local function disk(x: number, y: number, z: number, r: number, h: number, c: Color3)
		solid(CF(x, y, z) * rot(0, 0, pi / 2), V(h, 2 * r, 2 * r), c, Enum.PartType.Cylinder)
	end
	local function ring(x: number, y: number, z: number, r: number, c: Color3, vertical: boolean, width: number)
		local base = CF(x, y, z) * rot(if vertical then pi / 2 else 0, 0, 0)
		local n = if vertical then 42 elseif r > 3 then 34 else 20
		for j = 1, n do
			local frame = base * rot(0, 2 * pi * j / n, 0) * CF(0, 0, r)
			solid(frame, V(2 * r * math.tan(pi / n) + 0.02, width, width), c)
			if vertical and j % 2 == 0 then
				solid(frame, V(0.06, 0.06, 0.29), c)
			end
		end
	end
	local function crystal(x: number, y: number, z: number, r: number, h: number, c: Color3, angle: number?)
		local base = CF(x, y, z) * rot(0, 0, angle or 0)
		for j = 0, 3 do
			solid(base * rot(0, j * pi / 2, 0) * CF(r / 2, h / 2, r / 2), V(r, h, r), c, Enum.PartType.CornerWedge)
		end
	end
	-- Far mountain and snowy tree layers face the camera throughout its short arc.
	local function ridge(x: number, y: number, z: number, r: number, h: number, c: Color3)
		for _, side in { -1, 1 } do
			solid(
				CF(x + side * r * 0.5, y + h * 0.5, z) * rot(0, -side * pi / 2, 0),
				V(0.82 * r, h, r),
				c,
				Enum.PartType.Wedge
			)
		end
	end
	local function cloud(x: number, y: number, z: number, r: number)
		for j = -2, 2 do
			oval(x + j * r * 0.53, y + u(-0.16, 0.22) * r, z, r * 0.84, r * u(0.49, 0.88), r, cream)
		end
	end
	if i ~= 4 then
		disk(0, -1.18, 0, 23, 2, theme.ground)
	end
	if i == 0 or i == 1 or i == 4 then
		for _, s in { -1, 1 } do
			cloud(11 * s, 5, -21, 4)
		end
	end
	if i == 4 then
		ring(0, -0.65, -13, 9.7, gold, true, 0.087)
		ring(0, -0.65, -13, 10.15, lemon, true, 0.054)
		for k = -3, 3 do
			cloud(k * 3, -1.08, u(-1, 1), 1.75)
		end
		for k = -5, 5 do
			cloud(k * 4, -1.7, -8, 3)
		end
	elseif i < 3 then
		for k = -7, 7 do
			local x, h = k * 3, u(3.2, 7)
			if i == 0 then
				oval(x, 0, -18, u(3, 6), u(2, 5), 4, hex("57c87a"))
			elseif i == 1 then
				ridge(x, -2, -18, 4, h + 1, hex("6786e1"))
				ridge(x, h * 0.66 - 1, -17.3, 1.53, h * 0.34, cream)
			else
				for n = 0, 4 do
					disk(x, n * h * 0.2, -18, 4.2 - n * 0.66, h * 0.204, hex("67214c"))
				end
				disk(x, h * 0.91, -18, 1.59, 0.18, gold)
			end
		end
	elseif i == 3 or i == 13 then
		local radius = if i == 3 then 5.6 else 6.1
		local y = if i == 3 then 2.45 else 1
		oval(0, y, -17, radius, radius, radius, if i == 3 then hex("170432") else hex("ff7315"))
		ring(0, y, -17, radius * 1.04, hue, true, 0.09)
		ring(0, y, -17, radius * 1.09, hue, true, 0.055)
	elseif i == 7 then
		ring(0, -1, -13, 8.3, lemon, true, 0.12)
	elseif i >= 9 then
		local data = ({ { -9, 3, -20, 5.6 }, { 10, 6, -23, 3.7 }, { -6, 4, -21, 6.2 }, { 5, 3.5, -24, 8.17 } })[i - 8]
		local x, y, z, r = data[1], data[2], data[3], data[4]
		local c = hex(({ "107df4", "83c9ff", "ffc893", "e96241" })[i - 8])
		oval(x, y, z, r, r, r, c)
		for _, dy in { -0.63, -0.31, -0.17, 0.23, 0.54 } do
			disk(x, y + dy * r, z, r * math.sqrt(1 - dy * dy) + 0.05, r * 0.063, theme.horizon)
		end
		if i == 9 then
			ring(0, 0.61, -9, 7.6, hue, true, 0.09)
			ring(0, 0.61, -9, 9.1, hue, true, 0.09)
		elseif i == 11 then
			for k = 1, 3 do
				ring(x, y, z, r * (1.17 + 0.16 * k), if k == 2 then cream else lemon, false, 0.14)
			end
		elseif i == 12 then
			ring(4, 4, -15, 3.1, lemon, true, 0.08)
		end
	end
	for _, s in { -1, 1 } do
		for k = 1, (if i == 1 then 6 else 10) do
			local x, z, r = s * u(6.6, 14), u(-15, -4), u(1.2, 2)
			if i < 2 then
				disk(x, 1.55 * r, z, 0.21 * r, 3.7 * r, hex("834234"))
				if i == 0 then
					for n = 1, 5 do
						oval(
							x + u(-1, 1) * r,
							(3.4 + u(-0.4, 0.54)) * r,
							z + u(-0.6, 0.6),
							1.15 * r,
							1.15 * r,
							1.15 * r,
							hex(({ "4dd346", "b9ed42", "1da965", "7ed827" })[n % 4 + 1])
						)
					end
				else
					for n = 0, 2 do
						local rad = (1.34 - 0.22 * n) * r
						ridge(x, r * (0.82 + 0.94 * n), z + 0.14 * n, rad, 2.4 * r, hex("1b9bb4"))
						ridge(x, r * (1.17 + 0.94 * n), z + 0.14 * n + 0.09, rad * 0.96, 2.25 * r, cream)
					end
				end
			elseif i == 2 or i == 9 or theme.ocean then
				local h = u(1.2, 5.8)
				disk(
					x,
					h / 2 - 1,
					z,
					r * 0.85,
					h + 1,
					hex(if i == 2 then "382141" elseif i == 8 then "301059" else "203261")
				)
				if i == 2 then
					for n = -1, 1 do
						oval(
							x + 0.25 * n,
							h - 0.6,
							z,
							0.11,
							u(0.65, 1.65),
							0.14,
							if n == 0 then gold else hex("ff580a"),
							0.29 * n
						)
					end
				elseif i == 8 then
					crystal(x, h - 0.63, z, 0.36, 1.95, hue)
				end
			end
			if i == 1 or i == 3 or i == 10 then
				local high = i ~= 1
				crystal(
					s * u(5.3, 8.9),
					if i == 10 then u(-2, 5) else -0.36,
					u(-6, -1.8),
					u(0.32, 0.81),
					if high then u(2, 6) else u(1, 3),
					if k % 2 == 0 then hue else hex(if i == 3 then "743bdd" else "4aaaff"),
					if i == 10 then -0.72 else 0
				)
			end
		end
		if i == 0 then
			for k = 1, 13 do
				local x, z, r = s * u(1.93, 6.65), u(0.45, 3.1), u(0.09, 0.17)
				oval(x, 0, z, 0.036, 0.26, 0.036, hex("37822c"))
				for j = 1, 5 do
					oval(
						x + r * cos(1.26 * j),
						0.22 + r * sin(1.26 * j),
						z,
						r * 0.76,
						r * 0.76,
						r * 0.76,
						if k % 2 == 0 then cream else hex("ff74ad")
					)
				end
				oval(x, 0.22, z + 0.081, r * 0.74, r * 0.74, r * 0.74, gold)
			end
		elseif i == 1 then
			for _ = 1, 9 do
				oval(s * u(3, 7), -0.29, u(-3, 3), 1.02, 0.58, 1.1, cream)
			end
		elseif i == 2 then
			for _ = 1, 10 do
				disk(s * u(5.15, 7), 0, u(-3, 2.7), 0.61, u(0.6, 2.8), hex("382344"))
			end
		elseif i == 4 or i == 7 then
			for k = 0, 3 do
				local x, z, h = s * (7.84 + 0.63 * k), -5.4 - 4.9 * k, if i == 4 then 5.1 - 1.42 * k else u(3.6, 6)
				disk(x, h - 4, z, 0.54, 8, if i == 4 then cream else hex("21b5ac"))
				for _, y in { 0, -0.25, -0.54, -2.61 } do
					disk(x, h + y, z, if y == 0 then 0.81 else 0.63, 0.13, gold)
				end
				if i == 4 then
					for j = 1, 8 do
						disk(x + sin(j * pi / 4) * 0.54, h - 3.5, z + cos(j * pi / 4) * 0.54, 0.05, 6.3, cream)
					end
					crystal(x, h, z, 0.36, 1.23, gold)
				end
			end
			if i == 7 then
				for k = 1, 39 do
					disk(s * u(3, 6.66), 0, u(-3, 2.3), 0.24, u(0.27, 0.75), if k % 2 == 0 then gold else lemon)
				end
			end
		elseif i == 5 then
			for k = 1, 12 do
				local x, z = s * u(6.05, 9.1), u(-8, -1.55)
				for j = -2, 2 do
					local h = u(1.55, 5.8)
					oval(
						x + j * 0.24,
						h * 0.43,
						z,
						0.24,
						h * 0.56,
						0.12,
						hex(({ "25cb89", "4ac543", "d9ea46", "05b898" })[k % 4 + 1]),
						j * 0.16
					)
				end
			end
		elseif i == 6 then
			for k = 0, 6 do
				local x, z, h = s * (7.52 + k * 0.94), -7 - 2.7 * k, 8.3 - k * 0.6
				oval(x, -1, z, 0.45, h, 0.59, hex("a1ffdb"), s * 0.38)
				crystal(x - s * 2.73, h * 0.84 - 1, z, 0.35, 0.85, hue)
			end
		elseif i == 8 then
			for _ = 1, 6 do
				local x, y, z = s * u(7, 15), u(3, 9), u(-17, -8)
				oval(x, y, z, 0.74, 0.47, 0.74, hex("ce56ff"))
				for j = -2, 2 do
					oval(x + j * 0.24, y - 0.72, z, 0.055, u(0.5, 1.1), 0.061, hex("f985ff"))
				end
			end
		end
		if theme.ocean then
			for k = 1, 16 do
				local x, z = s * u(4.84, 8), u(-7, 2.4)
				if i == 8 then
					crystal(x, -0.3, z, 0.29, u(0.55, 1.79), if k % 2 == 0 then hue else hex("04fff8"))
				else
					local c = hex(({ "ff5268", "ff9652", "fc4dc6", "c560ff" })[k % 4 + 1])
					for j = -2, 2 do
						local h = u(0.22, 1.31)
						oval(x + j * 0.22, h * 0.46, z, 0.13, h * 0.74, 0.13, c, -j * 0.26)
					end
					oval(x, 0, z, 0.54, 0.39, 0.39, hex("21cfca"))
				end
			end
		elseif i == 3 or i >= 9 then
			for k = 1, 34 do
				local r = u(0.08, 0.51)
				solid(
					CF(s * u(5, 19), u(-3, 9), u(-21, -6)) * rot(k, k * 0.8, 0.5),
					V(r, r * 0.87, r * 0.85),
					if k % 3 == 0 then hue else hex("624380")
				)
			end
		end
	end
	local positions: { number } = if triple then { -3.85, 0, 3.85 } else { 0 }
	for _, x in positions do
		if i == 2 or i == 9 or i == 12 then
			for k = 0, 1 do
				disk(x, -0.087 + 0.1 * k, 0, 1.61 - 0.15 * k, 0.027, hue)
				disk(x, -0.045 + 0.1 * k, 0, 1.6 - 0.15 * k, 0.07, if i == 9 then hex("2263a1") else hex("342344"))
			end
		elseif i == 3 or i == 10 or i == 11 or i == 13 then
			for k = 0, 2 do
				ring(x, -0.12, 0, 1.09 + 0.13 * k, hue, false, 0.035)
			end
		end
	end
	if i == 2 or i == 9 or i == 12 then
		for k = 0, (if i == 2 then 1 else 3) do
			ring(0, -0.14, 0, 3.12 + k * 1.49, hue, false, 0.052)
		end
	end
	return view
end

-- Only keep the last static backdrop. It contains no pets or player state.
function Set.warm(theme: any)
	if cachedTheme ~= theme.index then
		if cached then
			cached:Destroy()
		end
		cached = make(theme, false)
		cachedTheme = theme.index
	end
end

function Set.build(parent: GuiObject, theme: any, triple: boolean)
	local sky = Instance.new("UIGradient")
	sky.Color = ColorSequence.new(theme.sky, theme.horizon)
	sky.Rotation = 90
	sky.Parent = parent
	local i = theme.index
	local extraPlatforms = triple and (i == 2 or i == 3 or i >= 9)
	local template = cached
	local view: ViewportFrame
	if template and cachedTheme == i and not extraPlatforms then
		view = template
		cached, cachedTheme = nil, -1
	else
		view = make(theme, triple)
	end
	local camera = assert(view:FindFirstChildOfClass("Camera"))
	view.CurrentCamera = camera
	view.Parent = parent
	return camera
end
return Set
