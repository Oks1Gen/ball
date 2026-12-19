--!strict
local ServerStorage = game:GetService("ServerStorage")
local Shared = game.ReplicatedStorage.Shared
local Offers = require(Shared.Core.PremiumOffers)
local Refs = require(Shared.WorldRefs)
local Goal = require(Shared.TrainingGoal)
local Signs = require(script.Parent.TrainingLaneSigns)
local Studs = require(script.Parent.HDStuds)
local P = require(script.Parent.PremiumOfferParts)
local ArcadeCabinet = require(script.Parent.GlitchArcadeCabinet)
local Lanes = {}
local V, C = Vector3.new, Color3.fromRGB
local Neon = Enum.Material.Neon
local Glass = Enum.Material.Glass
local dark, gold, cream = C(30, 21, 41), C(255, 175, 65), C(255, 232, 183)
local candy = { C(250, 50, 124), C(255, 131, 56), C(255, 210, 63), C(85, 235, 187) }
local revisions = { 2, 5, 1 }

local function laneNet(model: Model, net: BasePart, fieldCenter: Vector3, factory: boolean)
	local cf, s = net.CFrame, net.Size
	local front = s.Z * 0.38 * (if cf:PointToObjectSpace(fieldCenter).Z < 0 then -1 else 1)
	-- The factory lip sits just behind the target plane. Keep the cloth in front of it.
	local back = if factory then front * 0.12 else -front
	local top = if factory then front else front - 0.08
	local function line(name: string, a: Vector3, b: Vector3, width: number)
		P.rod(model, name, cf * a, cf * b, width, C(246, 248, 255))
	end
	for _, side in { -1, 1 } do
		local x = side * s.X / 2
		line("Goal upright", V(x, -s.Y / 2, front), V(x, s.Y / 2, front), 0.18)
		line("Goal brace", V(x, -s.Y / 2, back), V(x, s.Y / 2, front), 0.07)
		if factory then
			line("Goal foot", V(x, -s.Y / 2, back), V(x, -s.Y / 2, front), 0.11)
			for _, h in { 0.14, 0.37, s.Y - 0.14 } do
				local socket = cf * CFrame.new(x, h - s.Y / 2, front)
				P.block(model, "Goal trim", socket, V(0.21, 0.155, 0.21), if h == 0.37 then gold else candy[1])
			end
		end
	end
	line("Goal crossbar", V(-s.X / 2, s.Y / 2, front), V(s.X / 2, s.Y / 2, front), 0.18)
	for i = 0, 16 do
		local x = (i / 16 - 0.5) * s.X
		line("Vertical net cord", V(x, s.Y / 2, top), V(x, -s.Y / 2, back), 0.023)
	end
	for i = 0, 8 do
		local t = i / 8
		local y, z = (0.5 - t) * s.Y, front + (back - front) * t
		line("Horizontal net cord", V(-s.X / 2, y, z), V(s.X / 2, y, z), 0.023)
	end
end

local function paint(model: Model, frame: CFrame, candyPrint: boolean)
	local function mark(x: number, z: number, width: number, length: number)
		P.block(model, "Field marking", frame * CFrame.new(x, 0.018, z), V(width, 0.027, length), C(250, 242, 231))
	end
	for _, side in { -1, 1 } do
		mark(side * 3.79, 0, 0.08, 34.0)
		mark(side * 2.64, -14.57, 0.08, 4.86)
		mark(0, side * 16.99, 7.60, 0.075)
	end
	mark(0, -12.15, 5.34, 0.075)
	if candyPrint then
		for _, side in { -1, 1 } do
			mark(side * 3.3, 0, 1, 0.075)
		end
		return
	end
	mark(0, 0, 7.60, 0.075)
	P.ring(
		model,
		"Center circle",
		frame * CFrame.new(0, 0.024, 0) * CFrame.Angles(math.pi / 2, 0, 0),
		1.15,
		0.057,
		C(250, 242, 231),
		18
	)
end

local function candyLoadingBay(model: Model, frame: CFrame, wheels: boolean)
	local bay = P.model(model, "Candy wrapping station", frame)
	local raspberry, cocoa, icing = C(186, 36, 82), C(104, 35, 57), C(255, 242, 219)
	local plinth = P.block(bay, "Wrapping station base", frame * CFrame.new(0, -0.17, 18), V(9, 0.39, 1.15), cocoa)
	Studs.apply(plinth, 2.4)
	plinth.CanCollide, plinth.CanQuery = true, true
	local step =
		P.block(bay, "Raspberry approach step", frame * CFrame.new(0, -0.77, 18.97), V(5.52, 0.50, 0.72), raspberry)
	Studs.apply(step, 2.4)
	step.CanCollide, step.CanQuery = true, true
	P.block(bay, "Ivory standing apron", frame * CFrame.new(0, 0.047, 18), V(5.52, 0.057, 1.12), icing)
	P.block(bay, "Raspberry apron edge", frame * CFrame.new(0, -0.056, 18.583), V(5.52, 0.10, 0.035), raspberry)
	P.cylinder(
		bay,
		"Candy apron inlay",
		frame * CFrame.new(0, 0.081, 18) * CFrame.Angles(0, 0, math.pi / 2),
		0.71,
		0.014,
		raspberry
	)
	for _, side in { -1, 1 } do
		local post = frame * CFrame.new(side * 3.60, 0, 18)
		P.block(bay, "Brass wrapper footing", post * CFrame.new(0, 0.14, 0), V(1.47, 0.23, 1.12), gold)
		P.block(bay, "Raspberry wrapper column", post * CFrame.new(0, 0.55, -0.04), V(1.24, 0.64, 0.99), raspberry)
		P.block(bay, "Ivory wrapper collar", post * CFrame.new(0, 0.88, -0.04), V(1.31, 0.16, 1.12), icing)
		local dial: MeshPart? = nil
		if wheels then
			local ok, result = pcall(P.mesh, bay, "CandyWheel", post * CFrame.new(0, 1.78, 0.23), Vector3.one)
			if ok then
				dial = result
			else
				warn("[Candy Conveyor] Peppermint wheel unavailable: " .. tostring(result))
			end
		end
		local badge = post * CFrame.new(0, if dial then 1.78 else 1.49, 0)
		local axle = badge * CFrame.Angles(0, math.pi / 2, 0)
		if dial then
			P.cylinder(bay, "Caramel gear rim", axle, 1.88, 0.44, gold)
			P.cylinder(bay, "Raspberry bezel", axle, 1.79, 0.49, raspberry)
			P.motion(dial, 2, "Roll", 9, 0)
		else
			P.cylinder(bay, "Brass wrapping wheel rim", axle, 1.37, 0.47, gold)
			P.cylinder(bay, "Peppermint dial", axle * CFrame.new(-0.25, 0, 0), 1.16, 0.09, icing)
			for i = 0, 4 do
				local a = i * 2 * math.pi / 5
				local function stripe(radius: number, turn: number): Vector3
					return badge * V(math.cos(a + turn) * radius, math.sin(a + turn) * radius, 0.304)
				end
				local knee = stripe(0.31, 0.44)
				P.rod(bay, "Peppermint curl", stripe(0.06, 0), knee, 0.10, raspberry)
				P.rod(bay, "Peppermint curl", knee, stripe(0.49, 0.82), 0.10, raspberry)
			end
			P.cylinder(bay, "Peppermint hub", axle * CFrame.new(-0.32, 0, 0), 0.20, 0.07, raspberry)
		end
		P.block(
			bay,
			"Caramel entry stripe",
			frame * CFrame.new(side * 2.40, 0.082, 18) * CFrame.Angles(0, side * 0.27, 0),
			V(0.25, 0.012, 0.94),
			gold
		)
		P.block(
			bay,
			"Wrapped candy inlay fold",
			frame * CFrame.new(side * 0.45, 0.083, 18) * CFrame.Angles(0, side * 0.32, 0),
			V(0.30, 0.012, 0.29),
			raspberry
		)
	end
	for _, z in { 15.92, 16.48 } do
		local tip = frame * V(0, 0.041, z - 0.20)
		for _, x in { -0.48, 0.48 } do
			P.rod(bay, "Ivory entry chevron", tip, frame * V(x, 0.041, z + 0.17), 0.076, icing)
		end
	end
end

local function candyTrim(model: Model, frame: CFrame): boolean
	local trim = P.model(model, "Sugar works", frame)
	local ok, err = pcall(function()
		P.mesh(trim, "CandyChimneys", frame, Vector3.one)
		P.mesh(trim, "CandyPitch", frame, Vector3.one).CastShadow = false
		for _, side in { -1, 1 } do
			for _, z in { -8.4, 0, 8.4 } do
				local arch = frame * CFrame.new(side * 3.98, 0, z)
				P.mesh(trim, "CandyArch", arch, V(1, if z == 0 then 1.18 else 1, 1))
			end
		end
	end)
	if not ok then
		trim:Destroy()
		warn("[Candy Conveyor] Sugar works unavailable: " .. tostring(err))
	end
	return ok
end

local function fillDrum(model: Model, center: CFrame)
	local flavors = { "GumballRaspberry", "GumballCitrus", "GumballStar", "GumballBerry" }
	local missing: { [string]: boolean } = {}
	-- Eight corners and six face centers leave room for the bob on every side of the glass.
	local offsets = {}
	for _, y in { -0.86, 0.86 } do
		for _, x in { -0.86, 0.86 } do
			for _, z in { -0.86, 0.86 } do
				table.insert(offsets, V(x, y, z))
			end
		end
	end
	for _, axis in { Vector3.yAxis, Vector3.xAxis, Vector3.zAxis } do
		-- The base and lid extend into the globe at its poles.
		local reach = if axis == Vector3.yAxis then 1.09 else 1.49
		table.insert(offsets, axis * -reach)
		table.insert(offsets, axis * reach)
	end
	local cluster = center * CFrame.Angles(-0.16, 0.36, 0.10)
	local pattern = { 1, 3, 4, 2, 3, 4, 2, 1, 1, 2, 2, 4, 1, 3 }
	for i, offset in offsets do
		local flavor = pattern[i]
		local asset = flavors[flavor]
		local pose = cluster * CFrame.new(offset) * CFrame.Angles(0.28 * math.cos(i), 0, 0.65 * math.sin(i * 2))
		local size = Vector3.one * (0.87 + (i % 3) * 0.055)
		local sweet: BasePart? = nil
		if not missing[asset] then
			local ok, result = pcall(P.mesh, model, asset, pose, size)
			if ok then
				result.Name = "Rolling drum sweet"
				sweet = result
				result.Reflectance = 0.055
			else
				missing[asset] = true
				warn("[Candy Conveyor] " .. asset .. " unavailable: " .. tostring(result))
			end
		end
		local item = sweet or P.block(model, "Rolling drum sweet", pose, size, candy[flavor], nil, Enum.PartType.Ball)
		P.motion(item, 2, "Bob", 4.1 + (i % 4) * 0.47, i * 0.137, V(0.032, 0.069, 0.025))
	end
end

local function candyFactory(model: Model, frame: CFrame)
	local function block(
		name: string,
		x: number,
		y: number,
		z: number,
		size: Vector3,
		color: Color3,
		material: Enum.Material?
	): Part
		return P.block(model, name, frame * CFrame.new(x, y, z), size, color, material)
	end
	local raspberry = C(190, 31, 86)
	block("Candy factory foundation", 0, -0.07, -17.93, V(8.86, 0.73, 2.47), raspberry)
	local imported = Instance.new("Model")
	imported.Name = "Factory enamel and brass"
	local ok, err = pcall(function()
		P.mesh(imported, "CandyMachine", frame, V(1, 0.91, 1))
		P.mesh(imported, "CandyMachineGlow", frame, V(1, 0.91, 1)).Material = Neon
		P.mesh(imported, "CandyBelt1", frame, Vector3.one)
		P.mesh(imported, "CandyBelt2", frame, Vector3.one)
	end)
	if ok then
		imported.Parent = model
	else
		imported:Destroy()
		warn("[Candy Conveyor] Mesh detail unavailable: " .. tostring(err))
		block("Factory body fallback", 0, 1.17, -18.44, V(8.42, 2.40, 1.55), raspberry)
		block("Hopper collar", 0, 3.16, -17.88, V(4.10, 0.52, 1.55), gold)
	end
	local trimmed = ok and candyTrim(model, frame)
	paint(model, frame, trimmed)
	candyLoadingBay(model, frame, trimmed)
	local dome = P.block(
		model,
		"Glass candy drum",
		frame * CFrame.new(0, 5.35, -17.64),
		Vector3.one * 4.60,
		C(214, 249, 253),
		Glass,
		Enum.PartType.Ball
	)
	dome.Transparency = 0.76
	dome.CanQuery = false
	P.light(dome, C(255, 153, 66), 1.35, 7.9)
	if not trimmed then
		local cap = P.cylinder(
			model,
			"Drum cap",
			frame * CFrame.new(0, 7.48, -17.64) * CFrame.Angles(0, 0, math.pi / 2),
			1.88,
			0.30,
			raspberry
		)
		P.cylinder(model, "Lit drum crown", cap.CFrame * CFrame.new(0.20, 0, 0), 1.36, 0.11, cream, Neon)
	end
	fillDrum(model, dome.CFrame)
	for _, side in { -1, 1 } do
		local x = side * 4.06
		block("Slatted cocoa conveyor", x, 0.22, 0.17, V(0.75, 0.15, 34.0), C(74, 37, 46))
		for i = 1, 24 do
			block("Roletted belt slat", x, 0.303, 16.8 - (i - 1) * 1.43, V(0.73, 0.032, 0.047), C(148, 77, 67))
		end
		local pipe = side * 4.58
		local axis = CFrame.Angles(0, math.pi / 2, 0)
		local pipeFrame = frame * CFrame.new(pipe, 0.52, 0.22) * axis
		local conduit = P.cylinder(model, "Clear syrup pipe", pipeFrame, 0.34, 34.3, C(255, 215, 223), Glass)
		conduit.Transparency = 0.69
		P.cylinder(
			model,
			"Continuous hot syrup",
			pipeFrame,
			0.182,
			34.22,
			if side < 0 then C(255, 113, 73) else C(255, 160, 30),
			Neon
		)
		for i = 0, 6 do
			local z = 16.6 - i * 5.46
			P.cylinder(model, "Brass syrup collar", frame * CFrame.new(pipe, 0.52, z) * axis, 0.44, 0.18, gold)
		end
		local inlet = V(side * 2.18, 5.23, -17.3)
		local elbowA, elbowB = V(pipe, 2.35, -16.9), V(side * 3.69, 4.76, -17.12)
		for _, segment in { { V(pipe, 0.53, -16.88), elbowA }, { elbowA, elbowB }, { elbowB, inlet } } do
			local a, b = frame * segment[1], frame * segment[2]
			local outer = P.rod(model, "Clear bent feeder pipe", a, b, 0.37, cream, Glass)
			outer.Transparency = 0.68
			P.rod(model, "Syrup in the feeder", a, b, 0.17, C(255, 152, 49), Neon)
		end
		for i = 1, 8 do
			local start = frame * CFrame.new(x, 0.52, -16.9)
			local unit = P.model(model, "Moving wrapped candy", start)
			unit.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
			local asset = "CandyPiece" .. ((i - 1) % 4 + 1)
			local hasMesh, mesh = pcall(P.mesh, unit, asset, start * CFrame.Angles(0, 0.69, 0), V(0.73, 0.74, 0.91))
			local primary: BasePart
			if hasMesh then
				primary = mesh
			else
				primary = P.block(
					unit,
					"Wrapped candy center",
					start,
					V(0.82, 0.48, 0.60),
					candy[(i - 1) % #candy + 1],
					nil,
					Enum.PartType.Ball
				)
				for _, endSide in { -1, 1 } do
					P.block(
						unit,
						"Wrapper fold",
						start * CFrame.new(endSide * 0.35, 0, 0),
						V(0.24, 0.42, 0.34),
						cream,
						nil,
						Enum.PartType.Ball
					)
				end
			end
			-- A replicated part pivot keeps the visible candy centered on the belt after streaming.
			primary.PivotOffset = primary.CFrame:ToObjectSpace(start)
			unit.PrimaryPart = primary
			for _, part in unit:GetChildren() do
				if part:IsA("BasePart") then
					part.Transparency = 1
				end
			end
			P.motion(
				unit,
				2,
				"CandyBelt",
				12.6,
				(i - 1) / 8 + (if side < 0 then 0.055 else 0),
				frame:VectorToWorldSpace(V(0, 0, 33))
			)
		end
		for i = 1, 9 do
			local pulse = block("Hot syrup pearl", pipe, 0.548, 16.72, V(0.138, 0.135, 0.61), C(255, 225, 133), Neon)
			P.motion(
				pulse,
				2,
				"Flow",
				5.3,
				(i - 1) / 9 + (if side > 0 then 0.047 else 0),
				frame:VectorToWorldSpace(V(0, 0, -33.48))
			)
		end
		local axle = frame * CFrame.new(x, 0.59, 16.89)
		local gear = P.model(model, "Conveyor drive wheel", axle)
		P.cylinder(gear, "Copper drive hub", axle * axis, 0.78, 0.25, C(212, 123, 51))
		for i = 1, 8 do
			local angle = i * math.pi / 4
			P.block(
				gear,
				"Drive tooth",
				axle * CFrame.Angles(0, 0, angle) * CFrame.new(0, 0.399, 0.165),
				V(0.13, 0.16, 0.23),
				gold
			)
		end
		P.motion(gear, 2, "Roll", 2.65, 0)
	end
end

local function arcade(model: Model, frame: CFrame)
	local mint, violet, red = C(132, 255, 58), C(93, 52, 222), C(253, 85, 110)
	local cyan = C(24, 232, 255)
	local function block(
		name: string,
		x: number,
		y: number,
		z: number,
		size: Vector3,
		color: Color3,
		material: Enum.Material?
	)
		return P.block(model, name, frame * CFrame.new(x, y, z), size, color, material)
	end
	ArcadeCabinet.build(model, frame)
	local aura = P.model(model, "Arcade pixel aura", frame)
	local function risingPixel(x: number, y: number, z: number, spread: number, depth: number, seed: number)
		local edge = 0.13 + (seed % 3) * 0.05
		local color = if seed % 3 == 0 then mint elseif seed % 3 == 1 then cyan else C(233, 81, 239)
		local bit = P.block(aura, "Rising arcade pixel", frame * CFrame.new(x, y, z), V(edge, edge, edge), color, Neon)
		bit.Transparency = 0.21
		P.motion(
			bit,
			1,
			"RisingSpark",
			1.55 + seed % 4 * 0.25,
			seed * 0.171,
			frame:VectorToWorldSpace(V(spread, 0.76 + seed % 4 * 0.28, depth))
		)
	end
	for _, side in { -1, 1 } do
		block("Circuit side rail", side * 4.23, 0.265, 0, V(0.76, 0.49, 33.65), violet)
		block("Continuous arcade power bus", side * 4.23, 0.525, 0, V(0.16, 0.055, 33.3), cyan, Neon)
		for i = 0, 10 do
			local z = 16.22 - i * 3.02
			block("Red port shell", side * 4.24, 0.48, z, V(0.78, 0.33, 0.36), red)
			block("Black circuit chip", side * 4.24, 0.65, z, V(0.48, 0.065, 0.246), dark)
			for pin = -1, 1 do
				block(
					"Gold socket pin",
					side * 4.24 + pin * 0.15,
					0.688,
					z,
					V(0.07, 0.036, 0.13),
					if pin == 0 then cyan else cream,
					if pin == 0 then Neon else nil
				)
			end
		end
		block("Purple outer skirt", side * 4.807, -0.365, -0.11, V(0.05, 0.41, 37.25), C(76, 42, 153))
		block("Continuous lilac side trace", side * 4.839, -0.408, -0.11, V(0.037, 0.076, 36.85), C(220, 92, 250), Neon)
		for i = 1, 10 do
			local z = 16.25 - (i - 1) * 3.56
			risingPixel(side * (4.19 + i % 2 * 0.14), 0.53, z, side * 0.36, 0.14, i + (if side < 0 then 11 else 0))
		end
		for i = 1, 3 do
			risingPixel(side * (0.46 + i * 0.81), 0.14, 17.65, side * 0.14, 0.47, 21 + i * 2 + side)
		end
		block("Arcade joystick housing", side * 4.24, 0.48, 13.18, V(1.09, 0.88, 1.49), violet)
		block("Cocoa joystick socket", side * 4.24, 0.925, 13.18, V(0.54, 0.13, 0.55), dark)
		block("Joystick handle", side * 4.24, 1.15, 13.18, V(0.155, 0.58, 0.155), cream)
		P.block(
			model,
			"Red joystick ball",
			frame * CFrame.new(side * 4.24, 1.49, 13.18),
			Vector3.one * 0.48,
			red,
			nil,
			Enum.PartType.Ball
		)
		block("Equalizer console housing", side * 4.215, 0.20, 15.26, V(1.13, 0.44, 2.25), dark)
		block("Equalizer console backlight", side * 4.70, 0.42, 15.26, V(0.082, 0.044, 2.03), C(219, 112, 253), Neon)
		for j = 1, 6 do
			local height = 0.42 + (j % 3) * 0.13
			local amplitude = 0.48 + 0.68 * math.sin((j - 0.5) * math.pi / 6)
			local z = 14.39 + (j - 1) * 0.346
			local bar = block(
				"Animated equalizer bar",
				side * 4.21,
				0.44 + height * 0.5,
				z,
				V(0.46, height, 0.174),
				if j == 1 or j == 6 then C(244, 115, 255) elseif j % 3 == 0 then mint else cyan,
				Neon
			)
			P.motion(bar, 1, "Equalizer", 1.36 + (j % 3) * 0.27, j * 0.19 + side * 0.06, V(height, amplitude, 0))
		end
		-- The trailing wings need clearance from the starting line at z = 17.
		local guideOrigin = frame * CFrame.new(side * 2.96, 0.062, 15.65)
		for i = 1, 2 do
			local c = guideOrigin * CFrame.new(0, 0, (i - 1) * 0.63)
			local guide = P.model(model, "Pulsing entry chevron", c)
			guide.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
			for _, direction in { -1, 1 } do
				local wing = P.rod(
					guide,
					"Wide pixel arrow wing",
					c.Position,
					c * V(direction * 0.46, 0, 0.32),
					0.13,
					if i == 1 then mint else cyan,
					Neon
				)
				if direction == 1 then
					wing.PivotOffset = wing.CFrame:ToObjectSpace(c)
					guide.PrimaryPart = wing
				end
			end
			P.motion(guide, 1, "PulseSlide", 1.48, (i - 1) * 0.11, frame:VectorToWorldSpace(V(0, 0, -0.30)))
		end
		local arrowStart, arrowEnd = 14.85, -15.85
		for j = 1, 7 do
			local cf = frame * CFrame.new(side * 3.17, 0.13, arrowStart)
			local unit = P.model(model, "Traveling arcade arrow", cf)
			unit.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
			for i = -2, 2 do
				local pixel = P.block(
					unit,
					"Animated pixel",
					cf * CFrame.new(i * 0.148, 0, math.abs(i) * 0.172),
					V(0.149, 0.068, 0.179),
					if j % 2 == 0 then mint else cyan,
					Neon
				)
				if i == 0 then
					-- Replicate the arrow tip as the pivot so streamed arrows use the same path.
					unit.PrimaryPart = pixel
				end
			end
			P.motion(
				unit,
				1,
				"Flow",
				5.55,
				(j - 1) / 7 + (if side < 0 then 0.06 else 0),
				frame:VectorToWorldSpace(V(0, 0, arrowEnd - arrowStart))
			)
		end
	end
end

local function gravity(model: Model, frame: CFrame)
	local basalt, purple = C(45, 37, 69), C(155, 65, 253)
	local edge, pink = C(94, 84, 138), C(244, 133, 255)
	local lens = frame * CFrame.new(0, 4.33, -17.01)
	P.block(model, "Black-hole support", frame * CFrame.new(0, 0.05, -17.55), V(9.08, 0.86, 1.87), basalt)
	local disk = P.cylinder(model, "Black-hole core", lens * CFrame.Angles(0, math.pi / 2, 0), 6.27, 0.63, C(11, 7, 26))
	disk.Reflectance = 0
	P.ring(model, "Accretion halo", lens, 3.19, 0.142, purple, 30, Neon)
	P.ring(model, "Fine lensing arc", lens * CFrame.new(0, 0, 0.29), 3.49, 0.047, pink, 30, Neon)
	local spin = P.model(model, "Orbiting accretion arcs", lens)
	for band = 1, 3 do
		for i = 1, 9 do
			local a = i * 0.19 + band * math.pi * 0.67
			local b = a + 0.191
			local r = 3.30 + band * 0.035
			P.rod(
				spin,
				"Molten orbital arc",
				lens * V(math.cos(a) * r, math.sin(a) * r, 0.37),
				lens * V(math.cos(b) * r, math.sin(b) * r, 0.37),
				0.082 + (band % 2) * 0.027,
				if band == 2 then C(255, 155, 76) else pink,
				Neon
			)
		end
	end
	P.motion(spin, 3, "Roll", 8.5, 0)
	P.light(disk, purple, 1.68, 11)
	for _, side in { -1, 1 } do
		local x = side * 4.26
		P.block(model, "Rift containment rail", frame * CFrame.new(x, 0.238, 0), V(0.75, 0.51, 34.4), basalt)
		P.block(model, "Rift neon running rail", frame * CFrame.new(x, 0.501, 0), V(0.164, 0.063, 34.16), purple, Neon)
		for j = 1, 6 do
			local z = 14.5 - (j - 1) * 5.53
			local base = frame * CFrame.new(x, 0.23, z)
			P.block(model, "Magnetic footing", base, V(0.92, 0.45, 0.86), edge)
			local stoneCF = base * CFrame.new(0, 0.88 + j * 0.115, 0)
			local stone = P.model(model, "Floating split basalt", stoneCF)
			local s = 0.53 + j * 0.056
			for _, sign in { -1, 1 } do
				local facet = Instance.new("WedgePart")
				facet.Name = "Basalt slab"
				facet.Anchored, facet.CanCollide, facet.CanTouch, facet.CanQuery = true, false, false, false
				facet.Color, facet.Material = if sign < 0 then basalt else edge, Enum.Material.Slate
				facet.Size = V(s * 0.64, s * 1.21, s * 0.80)
				facet.CFrame = stoneCF
					* CFrame.new(sign * 0.18, sign * 0.077, 0)
					* CFrame.Angles(sign * 0.60, sign * 0.37, sign * 0.60)
				facet.Parent = stone
			end
			local a = stoneCF * V(-0.15, -s * 0.51, 0.21)
			local b = stoneCF * V(0.028, -0.06, 0.24)
			local c = stoneCF * V(-0.06, s * 0.48, 0.21)
			P.rod(stone, "Neon fault in the slab", a, b, 0.045, pink, Neon)
			P.rod(stone, "Neon fault in the slab", b, c, 0.048, purple, Neon)
			P.motion(stone, 3, "Bob", 3.5 + j * 0.16, 0.13 * j + side * 0.05, V(0.06, 0.24, 0.09))
		end
		for j = 0, 6 do
			local z = 16.4 - j * 5.13
			for k = 1, 7 do
				local a = (k - 1) / 7
				local b = k / 7
				local function ribbon(t: number): Vector3
					return frame
						* V(
							x + side * math.sin(t * math.pi * 2) * 0.165,
							0.62 + math.sin(t * math.pi) * 0.22,
							z - t * 1.8
						)
				end
				P.rod(model, "Field-length lensing ribbon", ribbon(a), ribbon(b), 0.046, purple, Neon)
			end
		end
	end
end

local function retireArt(lane: Model)
	local archive = ServerStorage:FindFirstChild("PremiumLaneOriginals") or Instance.new("Folder")
	archive.Name, archive.Parent = "PremiumLaneOriginals", ServerStorage
	local world = lane.Parent and lane.Parent.Parent and lane.Parent.Parent.Parent
	local key = if world then world.Name else "Original"
	local folder = archive:FindFirstChild(key) or Instance.new("Folder")
	folder.Name, folder.Parent = key, archive
	local faces = {
		BiomeReferenceVisuals = true,
		OceanTrainingVisuals = true,
		NetCord = true,
		GoalPost = true,
		Crossbar = true,
		DistanceMark = true,
		LaneLight = true,
	}
	for _, item in lane:GetChildren() do
		if faces[item.Name] then
			item.Parent = folder
		end
	end
end

function Lanes.apply(map: Instance, world: number)
	local offer = Offers.Lanes[world]
	local folder = Refs.training(map)
	local lane = folder and folder:FindFirstChild("TrainingLane" .. Offers.LaneIndex)
	local strip = lane and lane:FindFirstChild("TrainingStrip")
	local net = lane and Goal.net(lane)
	if not offer or not lane or not lane:IsA("Model") or not strip or not strip:IsA("BasePart") or not net then
		return
	end
	local revision = revisions[world]
	if lane:GetAttribute("PremiumLaneRevision") == revision and lane:FindFirstChild("PremiumDecoration") then
		return
	end
	local top = strip.Position + V(0, strip.Size.Y / 2, 0)
	local frame = CFrame.lookAt(top, V(net.Position.X, top.Y, net.Position.Z))
	-- Build off-tree first, so that a construction failure leaves the playable lane intact.
	local art = Instance.new("Model")
	art.Name = "PremiumDecoration"
	art.WorldPivot = frame
	local builder = ({ arcade, candyFactory, gravity })[world]
	local ok, err = pcall(function()
		if world < 3 then
			local baseColor = if world == 1 then C(26, 22, 56) else C(105, 25, 68)
			local deck =
				P.block(art, "Visible lane foundation", frame * CFrame.new(0, -0.52, -0.11), V(9.6, 1, 38.4), baseColor)
			Studs.apply(deck, 2.4)
		end
		if world ~= 2 then
			paint(art, frame, false)
		end
		laneNet(art, net, top, world == 2)
		builder(art, frame)
		P.prompt(art, frame * CFrame.new(0, 1.25, 17.92), offer.name, "Unlock • Robux", world, offer.key)
	end)
	if not ok then
		art:Destroy()
		warn("[Premium Lanes] " .. offer.name .. ": " .. tostring(err))
		return
	end
	local old = lane:FindFirstChild(art.Name)
	if old then
		old:Destroy()
	end
	retireArt(lane)
	strip.Color = ({ C(44, 35, 88), C(171, 27, 81), C(52, 38, 89) })[world]
	strip.Transparency = 0
	Studs.apply(strip, 2.4)
	local box, size = art:GetBoundingBox()
	art:SetAttribute("ReferenceCrestTop", box.Position.Y + size.Y / 2)
	art.Parent = lane
	lane:SetAttribute("PremiumLaneRevision", revision)
	Signs.alignOceanCrest(lane, box.Position.Y + size.Y / 2)
end

return Lanes
