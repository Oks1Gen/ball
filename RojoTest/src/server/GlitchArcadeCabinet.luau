--!strict
local P = require(script.Parent.PremiumOfferParts)
local Cabinet = {}
local V, C = Vector3.new, Color3.fromRGB
local Neon = Enum.Material.Neon
local ink, shell, bevel = C(19, 16, 43), C(54, 37, 127), C(111, 63, 213)
local cyan, mint, pink = C(34, 225, 250), C(147, 255, 68), C(244, 77, 196)

local function arrows(parent: Model, start: CFrame, travel: Vector3, number: number, period: number, color: Color3)
	for i = 1, number do
		local ok, arrow = pcall(P.mesh, parent, "ArcadeChevron", start, V(0.86, 1, 1))
		if ok then
			arrow.Name, arrow.Material, arrow.Color, arrow.CastShadow = "Traveling cabinet chevron", Neon, color, false
			P.motion(arrow, 1, "Flow", period, (i - 0.5) / number, travel)
		else
			local group = P.model(parent, "Traveling cabinet chevron", start)
			for pixel = -2, 2 do
				P.block(
					group,
					"Chevron pixel",
					start * CFrame.new(pixel * 0.124, -math.abs(pixel) * 0.121, 0),
					V(0.139, 0.137, 0.095),
					color,
					Neon
				)
			end
			P.motion(group, 1, "Flow", period, (i - 0.5) / number, travel)
		end
	end
end

function Cabinet.build(parent: Model, lane: CFrame)
	local model = P.model(parent, "Glitch Arcade cabinet", lane * CFrame.new(0, 0, -17.32))
	local function block(
		name: string,
		x: number,
		y: number,
		z: number,
		size: Vector3,
		color: Color3,
		material: Enum.Material?
	): Part
		return P.block(model, name, lane * CFrame.new(x, y, z), size, color, material)
	end
	-- The screen and controls sit above the opening of the existing playable goal.
	block("Plinth with beveled riser", 0, 0.25, -17.83, V(8.99, 0.54, 1.78), ink)
	block("Purple base fascia", 0, 0.58, -17.77, V(8.75, 0.25, 1.58), bevel)
	block("Tiered cabinet housing", 0, 3.42, -17.72, V(8.70, 5.86, 1.61), shell)
	block("Screen housing", 0, 5.48, -17.07, V(8.52, 3.84, 1.20), bevel)
	block("Recessed screen gasket", 0, 5.50, -16.43, V(7.10, 3.08, 0.19), ink)
	block("Tinted screen glass", 0, 5.50, -16.314, V(6.72, 2.71, 0.11), C(18, 30, 70), Enum.Material.Glass).Reflectance =
		0.10
	block("Upper screen seal", 0, 6.849, -16.24, V(6.71, 0.085, 0.075), cyan, Neon)
	block("Lower screen seal", 0, 4.144, -16.24, V(6.71, 0.085, 0.075), pink, Neon)
	block("Control deck over goal", 0, 3.70, -16.49, V(7.63, 0.43, 0.83), ink)
	block("Control deck bumper", 0, 3.65, -16.012, V(7.44, 0.13, 0.13), bevel)
	block("Marquee cap", 0, 7.54, -16.99, V(8.88, 0.82, 1.70), shell)
	block("Stepped marquee crown", 0, 8.00, -17.14, V(7.92, 0.24, 1.54), bevel)
	block("Marquee circuit channel", 0, 7.56, -16.09, V(7.96, 0.66, 0.14), ink)
	block("Marquee power node socket", 0, 7.56, -15.96, V(0.60, 0.44, 0.21), bevel)
	P.block(
		model,
		"Marquee power node",
		lane * CFrame.new(0, 7.56, -15.83) * CFrame.Angles(0, 0, math.pi / 4),
		V(0.225, 0.225, 0.14),
		mint,
		Neon
	)
	for _, side in { -1, 1 } do
		local x = side * 4.02
		block("Ribbed outer cabinet upright", x, 3.79, -16.84, V(0.88, 6.53, 1.17), C(78, 42, 164))
		block("Recessed vertical arrow track", x, 4.00, -16.20, V(0.71, 6.21, 0.23), ink)
		block("Arrow track cyan edge", x + side * 0.355, 4.04, -16.049, V(0.036, 6.18, 0.051), cyan, Neon)
		block("Rear cabinet heat sink", side * 4.34, 3.57, -17.38, V(0.31, 5.64, 1.24), ink)
		for i = 1, 8 do
			block(
				"Textured cabinet cooling rib",
				side * 4.45,
				1.26 + (i - 1) * 0.66,
				-17.36,
				V(0.29, 0.26, 1.31),
				bevel
			)
		end
		local latchX = side * 3.18
		block("Coin-slot bezel", latchX, 2.16, -16.81, V(0.70, 0.78, 0.29), ink)
		block("Coin-slot lip", latchX, 2.31, -16.63, V(0.37, 0.13, 0.11), C(192, 139, 232), Enum.Material.Metal)
		block("Coin-slot lamp", latchX, 1.99, -16.62, V(0.28, 0.12, 0.095), pink, Neon)
		block("Speaker grille", latchX, 0.99, -16.78, V(0.76, 0.75, 0.31), ink)
		for row = 1, 4 do
			block("Recessed speaker slat", latchX, 0.72 + row * 0.11, -16.61, V(0.51, 0.043, 0.049), C(100, 77, 171))
		end
		for i = 1, 4 do
			local color = if i % 2 == 0 then cyan else pink
			local xButton = side * (1.81 + i * 0.31)
			block("Recessed control key", xButton, 3.946, -16.34, V(0.25, 0.095, 0.29), shell)
			block("Lit control key", xButton, 4.011, -16.34, V(0.178, 0.052, 0.21), color, Neon)
		end
		arrows(model, lane * CFrame.new(x, 1.16, -16.015), lane:VectorToWorldSpace(V(0, 5.45, 0)), 4, 2.24, mint)
		local direction = CFrame.Angles(0, 0, side * math.pi / 2)
		arrows(
			model,
			lane * CFrame.new(side * 3.57, 7.56, -15.935) * direction,
			lane:VectorToWorldSpace(V(-side * 2.97, 0, 0)),
			3,
			1.28,
			cyan
		)
	end
	-- The screen image is built in front of the glass so it stays legible at a shallow angle.
	local pixel = 0.24
	local sprite = { "0011100", "0111110", "1101011", "1111111", "1011101", "0111110", "0011100" }
	for j, row in sprite do
		for i = 1, #row do
			if row:sub(i, i) == "1" then
				block(
					"Pixel football sprite",
					(i - 4) * pixel,
					6.18 - (j - 1) * pixel,
					-16.175,
					V(0.228, 0.228, 0.06),
					if (i + j) % 4 == 0 then cyan else C(173, 235, 248),
					Neon
				)
			end
		end
	end
	for _, side in { -1, 1 } do
		for i = 1, 5 do
			local y = 4.74 + i * 0.25
			local span = 0.65 + (i * 3 % 5) * 0.22
			block(
				"Screen scan-line detail",
				side * (3.09 - span * 0.5),
				y,
				-16.187,
				V(span, 0.057, 0.045),
				if i % 2 == 0 then C(39, 73, 132) else C(52, 108, 159)
			)
		end
	end
end

return Cabinet
