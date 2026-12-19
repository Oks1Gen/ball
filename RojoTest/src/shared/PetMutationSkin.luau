--!strict
-- Eye centres relative to the imported mesh bounds, in unscaled template studs.
-- Coordinates measured on the source GLBs, facing -Z in Studio.
local v = Vector3.new
local eyes: { [string]: Vector3 } = {
	DawnChick = v(0.38, -0.40, -0.86),
	HoneyBee = v(0.38, -0.42, -0.88),
	SkyPegasus = v(0.38, -0.44, -1.25),
	SunLion = v(0.372, -0.30, -1.014),
	SolarSeraph = v(0.38, -0.41, -0.93),
	Singularity = v(0.39, 0.04, -0.93),
	ShadowKitten = v(0.393, -0.385, -1.53),
	RiftWyrm = v(0.39, -0.44, -1.08),
	OrbitAxolotl = v(0.39, -0.18, -1.32),
	DuskMoth = v(0.39, -0.33, -0.87),
	InfernoPhoenix = v(0.44, -0.50, -1.33),
	EmberRam = v(0.38, -0.40, -1.05),
	CoalMole = v(0.39, -0.21, -0.87),
	CinderGecko = v(0.39, -0.39, -1.36),
	BlazeBat = v(0.39, -0.43, -1.03),
	SnowyPenguin = v(0.38, 0.05, -0.84),
	SnowPup = v(0.39, -0.14, -1.25),
	GlacierWalrus = v(0.39, 0.17, -0.84),
	GlacierDragon = v(0.38, -0.32, -1.16),
	AuroraLynx = v(0.383, -0.35, -1.39),
	MoonOwl = v(0.38, -0.19, -1.10),
	GroveGuardian = v(0.35, -0.45, -1.29),
	CloverBunny = v(0.396, -0.62, -1.087),
	BloomFox = v(0.347, -0.323, -1.685),
	AcornSquirrel = v(0.381, -0.303, -1.55),
}
-- Imported pivots include tails and ears. Measure the muzzle separately
-- from the eye half-spacing so a long tail never pulls the eyes apart.
local muzzleX: { [string]: number } = {
	BloomFox = 0.263,
	ShadowKitten = 0.124,
	SunLion = 0.231,
	AuroraLynx = 0.094,
	AcornSquirrel = 0.14,
	CloverBunny = 0.10,
}
local c = Color3.fromRGB
local white = c(255, 255, 255)
local function look(body: Color3, accent: Color3, tip: Color3)
	return { body = body, accent = accent, tip = tip }
end
local looks = {
	Wind = look(c(14, 206, 151), c(144, 255, 74), c(222, 255, 195)),
	Frost = look(c(43, 157, 255), c(75, 245, 255), c(224, 255, 255)),
	Flame = look(c(246, 51, 28), c(255, 133, 6), c(255, 241, 78)),
	Storm = look(c(99, 43, 205), c(22, 206, 255), c(209, 255, 255)),
	Cosmic = look(c(41, 25, 118), c(250, 60, 205), c(255, 211, 74)),
}
-- Use the persistent inventory identity, never the slot or the current clock.
-- Preview pets without an owner get a repeatable species sample.
local function dress(model: Model, body: BasePart, pet: any, formColor: Color3?, portrait: boolean)
	local id = pet.mutation
	local scale = model:GetScale()
	local petId = tostring(model:GetAttribute("PetId") or "")
	local key = petId .. "/" .. tostring(pet.uid or "display")
	local seed = 17
	for i = 1, #key do
		seed = (seed * 131 + string.byte(key, i)) % 2147483647
	end
	local rng = Random.new(seed)
	local hue = rng:NextNumber(-0.035, 0.035)
	local length = rng:NextNumber(0.82, 1.18)
	local pattern = rng:NextInteger(1, 3)
	local function tint(color: Color3): Color3
		local h, s, vv = color:ToHSV()
		return Color3.fromHSV((h + hue) % 1, s, vv)
	end
	local palette = looks[id]
	local s = if palette then look(tint(palette.body), tint(palette.accent), palette.tip) else nil
	model:SetAttribute("PetStyleSeed", seed)
	local eye = eyes[petId]
	local center = body:FindFirstChild("HatchBodyCenter")
	-- Ocean imports face backwards in mesh space. Work in model axes.
	if center and center:IsA("Attachment") and string.sub(petId, 1, 5) == "Ocean" then
		eye = (center.WorldPosition - body.Position) / scale + v(0.343, -0.099, -0.96)
		local glass = model:FindFirstChild("Glass")
		if s and glass and glass:IsA("MeshPart") then
			glass.TextureID = ""
			glass.Color = s.body
			glass.Transparency = 0.23
		end
	end
	local mesh = body:IsA("MeshPart")
	if s and body:IsA("MeshPart") and eye then
		body.TextureID = ""
		body.Material = Enum.Material.SmoothPlastic
		body.Reflectance = 0
	end
	if s then
		body.Color = s.body
	end
	if not mesh then
		scale = body.Size.X / 1.8
		for _, p in model:GetChildren() do
			if s and p:IsA("BasePart") and (p.Name == "Foot" or p.Name == "Ear" or p.Name == "Wing") then
				p.Color = s.accent
			end
		end
	end
	local origin = eye or v(0.38, 0, -body.Size.Z / (2 * scale))
	local base = CFrame.new(body.Position + v(muzzleX[petId] or 0, origin.Y, origin.Z) * scale)
	local folder = Instance.new("Folder")
	folder.Name = (id or pet.form) .. "Skin"
	folder.Parent = model
	local function piece(name: string, pos: Vector3, size: Vector3, color: Color3, roll: number?, block: boolean?)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		if not block then
			if portrait then
				p.Shape = Enum.PartType.Ball
			else
				-- Workspace Ball parts can collapse to the shortest axis. Preserve ellipsoids.
				local shape = Instance.new("SpecialMesh")
				shape.MeshType = Enum.MeshType.Sphere
				shape.Parent = p
			end
		end
		p.Material = Enum.Material.SmoothPlastic
		p.Color = color
		p.Size = size * scale
		p.CFrame = base * CFrame.new(pos * scale) * CFrame.Angles(0, 0, math.rad(roll or 0))
		p.Parent = folder
	end
	-- Place the upgrade on the brow, leaving eyes and species silhouettes clear.
	-- These pieces stay visible when a mutation is layered over a form.
	if formColor then
		local gem = tint(formColor)
		local y = if s then 0.42 else 0.54
		local z = if s then -0.084 else 0.01
		local spread = 0.19 + pattern * 0.034
		if pet.form == "Golden" then
			piece("Diadem", v(0, y, z), v(0.86, 0.105, 0.17), c(255, 176, 18), 0, true)
			for i = -1, 1 do
				local h = (if i == 0 then 0.35 else 0.23) * length
				piece("CrownPoint", v(i * spread, y + h * 0.42, z), v(0.16, h, 0.14), gem, -i * 24)
				piece(
					"Pearl",
					v(i * (spread + 0.045), y + h * 0.88, z - 0.015),
					v(0.105, 0.105, 0.105),
					c(255, 249, 163)
				)
			end
		elseif pet.form == "Diamond" then
			for i = -1, 1 do
				local w = if i == 0 then 0.275 * length else 0.14
				piece("Facet", v(i * spread, y + 0.07 - math.abs(i) * 0.07, z), v(w, w, 0.145), gem, 45, true)
				piece(
					"Refraction",
					v(i * spread, y + 0.09 - math.abs(i) * 0.07, z - 0.076),
					v(w * 0.6, w * 0.6, 0.04),
					c(177, 252, 255),
					45,
					true
				)
			end
		elseif pet.form == "Rainbow" then
			for i = -3, 3 do
				local a = i * 0.39
				local color = Color3.fromHSV((0.52 + i * 0.13 + hue) % 1, 0.82, 1)
				piece(
					"Prism",
					v(math.sin(a) * (spread + 0.105), y + math.cos(a) * 0.21, z),
					v(0.17, 0.32 * length, 0.155),
					color,
					-math.deg(a)
				)
			end
		end
	end
	if not s then
		return
	end
	local trim = formColor or s.tip
	local mask = if id == "Cosmic" then c(158, 90, 222) else s.body:Lerp(s.tip, 0.65)
	if petId == "HoneyBee" then
		for i = 0, 1 do
			piece(
				"BeeStripe",
				v(0, 0.14, 0.53 + i * 0.64),
				v(1.817, 1.817, 0.18),
				s.body:Lerp(c(20, 12, 52), 0.61),
				0,
				true
			)
		end
	end
	for _, side in { -1, 1 } do
		for i = 1, pattern do
			local y = 0.19 + i * 0.112
			piece(
				"Mark",
				v(side * (0.78 - i * 0.046), y, -0.063),
				v(0.086, 0.086 * length, 0.066),
				trim,
				45,
				id == "Frost" or id == "Storm"
			)
		end
		if mesh and eye then
			local x = side * eye.X
			local cheek = if muzzleX[petId] then 0.268 else 0.332
			local width = if muzzleX[petId] then 1.025 else 0.94
			piece("Cheek", v(side * cheek, -0.044, 0.049), v(width, 1.023, 0.197), mask, -side * 19)
			piece("EyeRim", v(x, 0, -0.015), v(0.54, 0.56, 0.19), white)
			piece("Iris", v(x, 0, -0.061), v(0.455, 0.49, 0.18), s.accent)
			piece("Pupil", v(x, 0.031, -0.103), v(0.36, 0.38, 0.16), c(20, 12, 52))
			piece("Catchlight", v(x + 0.067, 0.118, -0.177), v(0.126, 0.126, 0.05), white)
			piece("Glint", v(x - 0.086, -0.043, -0.181), v(0.052, 0.052, 0.033), white)
			piece("Blush", v(side * 0.585, -0.278, -0.054), v(0.233, 0.108, 0.12), c(255, 133, 176))
		end
		if id == "Wind" then
			piece("Sprout", v(side * 0.126, 0.674, -0.024), v(0.194, 0.389, 0.132), s.accent, -side * 50)
			for i = 0, 2 do
				piece(
					"LeafPlume",
					v(side * (1.09 - 0.076 * i), 0.59 - 0.21 * i, 0.31),
					v(0.27, (0.98 - 0.14 * i) * length, 0.31),
					if i == 0 then trim else s.accent,
					-side * (47 + 9 * i)
				)
			end
			piece("LeafVein", v(side * 1.12, 0.62, 0.155), v(0.052, 0.65, 0.062), s.body, -side * 47)
		elseif id == "Frost" then
			for i = 0, 2 do
				local angle = 15 + i * 19
				local root = v(side * (0.4 + i * 0.29), 1.01 - i * 0.149, 0.39)
				local tip = root
					+ v(side * math.sin(math.rad(angle)), math.cos(math.rad(angle)), 0)
						* (0.406 - i * 0.045)
						* length
				piece("CrystalTip", tip, v(0.22, 0.22, 0.31), trim, 45 - side * angle, true)
				piece(
					"IceCrystal",
					root,
					v(0.31, (0.82 - i * 0.09) * length, 0.32),
					if i == 1 then trim else s.accent,
					-side * (15 + i * 19),
					true
				)
			end
			piece("TempleGem", v(side * 0.738, 0.537, -0.014), v(0.18, 0.18, 0.12), trim, 45, true)
		elseif id == "Flame" then
			piece("Flare", v(side * 0.155, 0.669, -0.031), v(0.16, 0.395, 0.126), trim, side * 27)
			for i = 0, 2 do
				local x = side * (0.56 + 0.31 * i)
				local y = 0.99 - 0.32 * i
				piece("Fire", v(x, y, 0.41), v(0.53, 0.98 * length, 0.46), s.accent, -side * (11 + i * 13))
				piece("HotCore", v(x, y - 0.07, 0.216), v(0.32, 0.68, 0.26), trim, -side * (11 + i * 13))
			end
		elseif id == "Storm" then
			piece("Spark", v(side * 0.192, 0.654, -0.018), v(0.37, 0.105, 0.115), s.accent, side * 27, true)
			for i = 0, 1 do
				local z = 0.21 - i * 0.102
				local color = if i == 0 then s.accent else trim
				local w = (if i == 0 then 0.24 else 0.105) * length
				piece("Bolt", v(side * 1.18, 0.92, z), v(w, 0.82, 0.16), color, -side * 31, true)
				piece("Bolt", v(side * 1.16, 0.592, z), v(0.54, w, 0.16), color, side * 12, true)
				piece("Bolt", v(side * 1.11, 0.29, z), v(w, 0.83, 0.16), color, -side * 40, true)
			end
		elseif id == "Cosmic" then
			piece("Star", v(side * 0.63, 0.59, -0.044), v(0.069, 0.345, 0.09), trim)
			piece("Star", v(side * 0.63, 0.59, -0.044), v(0.269, 0.076, 0.09), trim)
			piece("Stardust", v(side * 0.392, 0.46, -0.033), v(0.09, 0.09, 0.09), white)
		end
	end
	if mesh and eye then
		if petId == "DawnChick" or petId == "SnowyPenguin" then
			piece("Beak", v(0, -0.161, -0.105), v(0.236, 0.183, 0.254), c(255, 185, 38))
		else
			piece("Nose", v(0, -0.151, -0.084), v(0.197, 0.14, 0.204), trim)
		end
		for _, side in { -1, 1 } do
			piece("Smile", v(side * 0.051, -0.257, -0.051), v(0.15, 0.048, 0.109), c(43, 16, 63), side * 23)
		end
	end
	if id == "Cosmic" then
		local tilt = CFrame.Angles(0, 0, 0.22 * length)
		for i = 1, 20 do
			local a = i * math.pi / 10
			local p = v(1.46 * math.cos(a), 0, 1.26 * math.sin(a))
			piece(
				"Orbit",
				v(0, 0.79, 0.9) + tilt:VectorToWorldSpace(p),
				v(0.49, 0.067, 0.41),
				if i % 5 == 0 then trim else s.accent,
				13
			)
		end
		piece("Moon", v(1.36, 1.09, 0.4), v(0.41, 0.41, 0.41), trim)
	end
end
return dress
