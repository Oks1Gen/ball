-- Run from BALL with Lune to rebuild the native Roblox templates.
local Roblox = require("@lune/roblox")
local FS = require("@lune/fs")
local Instance, CFrame, Vector3, Enum = Roblox.Instance, Roblox.CFrame, Roblox.Vector3, Roblox.Enum
local rgb = Roblox.Color3.fromRGB
local vec = Vector3.new
local tau = math.pi * 2
local studs = "HDStuds_SmoothPlastic_0p8"

local function part(model, name, size, frame, color, options)
	options = options or {}
	local item = Instance.new("Part")
	item.Name = name
	item.Size, item.CFrame, item.Color = size, frame, color
	item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery = true, false, false, false
	item.CastShadow = false
	item.Material = options.material or Enum.Material.SmoothPlastic
	item.Shape = options.shape or Enum.PartType.Block
	item.TopSurface, item.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	item.Transparency = options.transparency or 0
	item.MaterialVariantSerialized = if options.studs then studs else ""
	item.Parent = model
	return item
end

local function sphere(model, name, size, position, color, transparency, material)
	return part(model, name, size, CFrame.new(position), color, {
		shape = Enum.PartType.Ball,
		transparency = transparency,
		material = material,
	})
end

local function shell(model, name, diameter, color)
	sphere(model, name, Vector3.one * diameter, Vector3.zero, color)
end

local function face(position, normal)
	local up = if math.abs(normal:Dot(Vector3.yAxis)) > 0.98 then Vector3.zAxis else Vector3.yAxis
	return CFrame.lookAt(position, position + normal, up)
end

local function beam(model, name, a, b, width, depth, color, studded)
	return part(
		model,
		name,
		vec(width, depth, (b - a).Magnitude + 0.07),
		face((a + b) / 2, (b - a).Unit),
		color,
		{ studs = studded }
	)
end

local function disc(model, name, diameter, depth, position, normal, color, material)
	return part(
		model,
		name,
		vec(depth, diameter, diameter),
		face(position, normal) * CFrame.Angles(0, math.pi / 2, 0),
		color,
		{
			shape = Enum.PartType.Cylinder,
			material = material,
		}
	)
end

local function ring(model, name, frame, radius, width, sides, color, studded)
	for i = 0, sides - 1 do
		local a, b = i * tau / sides, (i + 1) * tau / sides
		local p = frame:PointToWorldSpace(vec(radius * math.cos(a), radius * math.sin(a), 0))
		local q = frame:PointToWorldSpace(vec(radius * math.cos(b), radius * math.sin(b), 0))
		beam(model, name, p, q, width, width, color, studded)
	end
end

local function latitude(angle, height, radius)
	return vec(math.cos(angle) * radius, height, math.sin(angle) * radius)
end

local function sandDollar(model)
	local chalk, warm = rgb(235, 217, 181), rgb(179, 116, 66)
	shell(model, "SandstoneCore", 1.57, warm)
	for i = 0, 4 do
		local a = i * tau / 5
		local nodes = {
			vec(0, -0.76, 0),
			latitude(a, -0.49, 0.61),
			latitude(a + 0.1, 0, 0.82),
			latitude(a, 0.49, 0.61),
			vec(0, 0.76, 0),
		}
		for j = 1, #nodes - 1 do
			beam(model, "ChalkRib", nodes[j], nodes[j + 1], 0.31, 0.19, chalk, j == 2 or j == 3)
		end
	end
	sphere(model, "ShellCrown", vec(0.45, 0.21, 0.45), vec(0, 0.75, 0), chalk)
end

local function tideglass(model)
	local foam, water, mint = rgb(222, 251, 250), rgb(31, 168, 212), rgb(131, 222, 197)
	sphere(model, "GlassShell", Vector3.one * 1.8, Vector3.zero, rgb(135, 212, 244), 0.53, Enum.Material.Glass)
	sphere(model, "WaveBasin", vec(1.47, 0.67, 1.45), vec(0, -0.31, 0), water)
	for _, side in { -1, 1 } do
		local depth = 0.22 * side
		sphere(model, "WaveShoulder", vec(0.48, 1.01, 0.41), vec(-0.32, 0.02, depth), water)
		sphere(model, "WaveCrest", vec(0.77, 0.32, 0.40), vec(-0.08, 0.43, depth), foam)
		sphere(model, "BreakingFoam", vec(0.38, 0.48, 0.38), vec(0.26, 0.29, depth), foam)
	end
	ring(
		model,
		"FrostedStuddedRim",
		CFrame.new(0, -0.53, 0) * CFrame.Angles(math.pi / 2, 0, 0),
		0.68,
		0.19,
		8,
		mint,
		true
	)
end

local function coral(model)
	local bone, light, base = rgb(222, 78, 73), rgb(252, 134, 116), rgb(185, 55, 69)
	shell(model, "PlumCore", 1.62, rgb(63, 34, 77))
	for i = 0, 3 do
		local a = i * tau / 4
		local heel, trunk, cap = latitude(a, -0.57, 0.52), latitude(a + 0.12, 0.08, 0.84), latitude(a + 0.2, 0.62, 0.48)
		beam(model, "CoralMount", heel, trunk, 0.30, 0.20, base, true)
		beam(model, "Branch", trunk, cap, 0.28, 0.20, bone, false)
		for _, direction in { -1, 1 } do
			local tip = latitude(a + direction * 0.48, 0.30 + direction * 0.19, 0.73)
			beam(model, "CoralFork", trunk:Lerp(cap, 0.35), tip, 0.20, 0.17, light, false)
			sphere(model, "CoralTip", Vector3.one * 0.18, tip, light)
		end
	end
end

local function kelp(model)
	local gold, stem = rgb(224, 169, 45), rgb(127, 115, 32)
	shell(model, "KelpCore", 1.7, rgb(69, 91, 42))
	for _, phase in { 0, math.pi } do
		for i = 0, 6 do
			local t = i / 7
			local u = (i + 1) / 7
			local a = latitude(phase + t * math.pi * 1.65, -0.76 + t * 1.52, 0.48 + 0.39 * math.sin(t * math.pi))
			local b = latitude(phase + u * math.pi * 1.65, -0.76 + u * 1.52, 0.48 + 0.39 * math.sin(u * math.pi))
			local width = 0.18 + 0.26 * math.sin((t + u) * math.pi / 2)
			beam(model, "FoldedKelpFrond", a, b, width, 0.15, if i % 2 == 0 then gold else rgb(246, 190, 64), false)
			if i == 1 or i == 5 then
				local point = a:Lerp(b, 0.55) * 1.04
				part(model, "StuddedFrondClasp", vec(0.25, 0.15, 0.13), face(point, point.Unit), stem, { studs = true })
			end
		end
	end
end

local function nautilus(model)
	local cream, rust, shadow = rgb(241, 212, 163), rgb(183, 98, 59), rgb(107, 61, 42)
	shell(model, "ShellBody", 1.72, rust)
	for _, side in { -1, 1 } do
		local normal = Vector3.zAxis * side
		disc(model, "ChamberWell", 1.33, 0.13, normal * 0.60, normal, shadow)
		for i = 0, 7 do
			local a, b = i * 0.72, (i + 1) * 0.72
			local r, r2 = 0.14 + i * 0.078, 0.14 + (i + 1) * 0.078
			local p = vec(r * math.cos(a), r * math.sin(a), side * (0.83 - i * 0.008))
			local q = vec(r2 * math.cos(b), r2 * math.sin(b), side * (0.822 - i * 0.008))
			beam(model, "SpiralWall", p, q, 0.18, 0.16, cream, i >= 6)
			if i >= 3 then
				local rib = vec(0.77 * math.cos(a), 0.77 * math.sin(a), 0.43 * side)
				beam(model, "ChamberPartition", p, rib, 0.14, 0.14, if i % 2 == 0 then cream else rust, false)
			end
		end
	end
end

local function compass(model)
	local bronze, enamel, needle = rgb(190, 133, 60), rgb(44, 79, 86), rgb(107, 241, 218)
	shell(model, "PressureHull", 1.68, rgb(36, 60, 102))
	for _, side in { -1, 1 } do
		local normal = Vector3.zAxis * side
		disc(model, "DialBacking", 1.30, 0.19, normal * 0.64, normal, bronze)
		disc(model, "DarkDial", 1.14, 0.10, normal * 0.76, normal, enamel)
		ring(model, "StuddedGimbal", CFrame.new(normal * 0.76), 0.64, 0.17, 8, bronze, true)
		beam(
			model,
			"NorthNeedle",
			normal * 0.83 + vec(-0.21, -0.32, 0),
			normal * 0.83 + vec(0.31, 0.38, 0),
			0.16,
			0.10,
			needle,
			false
		)
		beam(
			model,
			"CardinalMark",
			normal * 0.83 + vec(-0.37, 0.15, 0),
			normal * 0.83 + vec(0.35, -0.13, 0),
			0.11,
			0.10,
			rgb(219, 184, 103),
			false
		)
		sphere(model, "NeedlePin", Vector3.one * 0.22, normal * 0.86, bronze)
	end
end

local function jelly(model)
	local purple, lilac = rgb(184, 69, 221), rgb(230, 156, 248)
	shell(model, "GelCore", 1.53, rgb(154, 49, 203))
	sphere(model, "UpperBell", vec(1.64, 1.09, 1.64), vec(0, 0.29, 0), purple, 0.24, Enum.Material.Glass)
	sphere(model, "LowerBell", vec(1.60, 1.06, 1.60), vec(0, -0.28, 0), rgb(139, 49, 210), 0.27, Enum.Material.Glass)
	for i = 0, 11 do
		local angle = i * tau / 12
		local point = latitude(angle, 0.04 + (i % 2) * 0.09, 0.77)
		sphere(model, "RoundedBellFrill", vec(0.46, 0.24, 0.46), point, lilac)
		if i % 3 == 0 then
			local support = latitude(angle, -0.2, 0.80)
			part(
				model,
				"StuddedFrillMount",
				vec(0.22, 0.18, 0.12),
				face(support, support.Unit),
				rgb(122, 69, 166),
				{ studs = true }
			)
		end
	end
end

local function vent(model)
	local slate, dark, mineral = rgb(67, 79, 104), rgb(26, 34, 47), rgb(209, 192, 105)
	shell(model, "BasaltCore", 1.72, rgb(50, 52, 64))
	for _, direction in { vec(-0.43, 0.56, -0.8), vec(0.48, 0.24, -0.83), vec(0.15, 0.37, 0.92) } do
		local n = direction.Unit
		disc(model, "ChimneySocket", 0.60, 0.25, n * 0.77, n, slate)
		disc(model, "RecessedVent", 0.38, 0.12, n * 0.91, n, dark)
		ring(model, "StuddedChimneyRim", face(n * 0.98, n), 0.23, 0.13, 6, slate, true)
		local tangent = face(Vector3.zero, n).RightVector
		sphere(model, "SulfurDeposit", vec(0.27, 0.22, 0.28), n * 0.77 + tangent * 0.28, mineral)
	end
end

local function abyss(model)
	local hull, edge, lens = rgb(38, 55, 79), rgb(63, 86, 113), rgb(190, 247, 46)
	shell(model, "AbyssCore", 1.63, rgb(21, 33, 61))
	sphere(model, "UpperArmor", vec(1.70, 0.92, 1.76), vec(0, 0.37, 0), hull)
	sphere(model, "LowerArmor", vec(1.70, 0.91, 1.76), vec(0, -0.38, 0), hull)
	for _, side in { -1, 1 } do
		local front = side * 0.72
		sphere(model, "BeaconRecess", vec(1.39, 0.52, 0.37), vec(0, 0, front), rgb(11, 18, 29))
		sphere(model, "BeaconLens", vec(1.22, 0.31, 0.35), vec(0, 0, front * 1.06), lens, nil, Enum.Material.Neon)
		for _, x in { -1, 1 } do
			beam(
				model,
				"StuddedArmorFin",
				vec(x * 0.29, 0.54, front),
				vec(x * 0.76, 0.25, front * 0.73),
				0.22,
				0.18,
				edge,
				true
			)
			beam(
				model,
				"LowerArmorFin",
				vec(x * 0.37, -0.57, front),
				vec(x * 0.78, -0.27, front * 0.74),
				0.18,
				0.16,
				edge,
				false
			)
		end
	end
end

local function pearl(model)
	local ivory, violet = rgb(251, 230, 233), rgb(194, 163, 222)
	sphere(model, "Pearl", Vector3.one * 1.69, Vector3.zero, ivory, nil, Enum.Material.SmoothPlastic).Reflectance = 0.09
	for _, side in { -1, 1 } do
		for i = 0, 7 do
			local angle = i * tau / 8
			local tip = latitude(angle, side * (0.40 + 0.11 * math.cos(angle)), 0.69)
			local hinge = latitude(angle, side * 0.78, 0.23)
			beam(model, "ScallopRib", hinge, tip, 0.24, 0.18, if i % 2 == 0 then violet else rgb(224, 200, 239), false)
			if i % 2 == 0 then
				local cap = hinge:Lerp(tip, 0.28)
				part(
					model,
					"StuddedHinge",
					vec(0.23, 0.19, 0.14),
					face(cap, cap.Unit),
					rgb(194, 136, 132),
					{ studs = true }
				)
			end
		end
	end
end

local designs = {
	{ "Pebble", "Sand Dollar", sandDollar },
	{ "Smooth", "Tideglass", tideglass },
	{ "Golden", "Coral Mosaic", coral },
	{ "Ruby", "Kelp Amber", kelp },
	{ "Emerald", "Nautilus", nautilus },
	{ "Galaxy", "Sunken Compass", compass },
	{ "Rainbow", "Jelly Pulse", jelly },
	{ "DragonSun", "Vent Obsidian", vent },
	{ "BlackHole", "Abyss Signal", abyss },
	{ "WorldCreator", "Pearl Grotto", pearl },
}

local function fit(model)
	local radius, studCount = 0, 0
	for _, item in model:GetChildren() do
		local cf, half = item.CFrame, item.Size * 0.5
		for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
			local x = cf.RightVector:Dot(axis) * half.X
			local y = cf.UpVector:Dot(axis) * half.Y
			local z = cf.LookVector:Dot(axis) * half.Z
			local extent = if item.Shape == Enum.PartType.Ball
				then math.sqrt(x * x + y * y + z * z)
				else math.abs(x) + math.abs(y) + math.abs(z)
			radius = math.max(radius, math.abs(cf.Position:Dot(axis)) + extent)
		end
		if item.MaterialVariantSerialized == studs then
			studCount += 1
		end
	end
	assert(studCount > 0 and #model:GetChildren() <= 32, "Missing studs or too many parts: " .. model.Name)
	return radius * 2, studCount
end

local folder = Instance.new("Folder")
folder.Name = "OceanBallTemplates"
for _, design in designs do
	local model = Instance.new("Model")
	model.Name = design[1]
	design[3](model)
	local diameter, studCount = fit(model)
	model:SetAttribute("FitSize", diameter)
	model:SetAttribute("OceanDisplayName", design[2])
	model.Parent = folder
	print(design[2], #model:GetChildren(), studCount)
end
FS.writeFile("RojoTest/src/shared/OceanBallTemplates.rbxm", Roblox.serializeModel({ folder }))
