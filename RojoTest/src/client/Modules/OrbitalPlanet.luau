--!strict
local Course = require(game.ReplicatedStorage.Shared.OrbitalCourse)
local Planet = {}
local C = Color3.fromRGB

local function panel(parent: Instance, x: number, y: number, width: number, height: number, tint: Color3): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(x, y)
	frame.Size = UDim2.fromScale(width, height)
	frame.BackgroundColor3 = tint
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function round(frame: Frame): Frame
	local corners = Instance.new("UICorner")
	corners.CornerRadius = UDim.new(1, 0)
	corners.Parent = frame
	return frame
end

local function oval(parent: Instance, x: number, y: number, width: number, height: number, tint: Color3): Frame
	return round(panel(parent, x, y, width, height, tint))
end

function Planet.stars(parent: Instance, seed: number, count: number)
	local random = Random.new(seed)
	local tints = { C(221, 239, 255), C(139, 181, 245), C(255, 222, 193) }
	for i = 1, count do
		local size = if i % 22 == 0 then 0.0046 else random:NextNumber(0.0009, 0.0025)
		local frame = oval(parent, random:NextNumber(), random:NextNumber(), size, size, tints[i % #tints + 1])
		frame.BackgroundTransparency = random:NextNumber(0.08, 0.57)
	end
end

export type Disc = { group: CanvasGroup, pulses: { UIStroke }, loopFrames: { Frame } }

function Planet.disc(parent: Instance, index: number, x: number, y: number, diameter: number): Disc
	local sun = index == 9
	local palette = Course.Zones[index] or { dark = C(223, 56, 10), body = C(255, 127, 12), pale = C(255, 240, 155) }
	local group = Instance.new("CanvasGroup")
	group.Name = if sun then "SunDisc" else (Course.Zones[index] :: any).name .. "Disc"
	group.Position = UDim2.fromScale(x, y)
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Size = UDim2.fromScale(diameter, diameter)
	group.BackgroundTransparency = 1
	group.Parent = parent
	local pulses, loopFrames = {}, {}
	if index == 2 or index == 3 then
		for n = 1, 8 do
			local ring = oval(group, 0.5, 0.50, 0.56 + n * 0.047, 0.15 + n * 0.017, palette.pale)
			ring.BackgroundTransparency = 1
			ring.Rotation = if index == 2 then -56 else -19
			local stroke = Instance.new("UIStroke")
			stroke.Color = palette.body:Lerp(palette.pale, n * 0.1)
			stroke.Transparency = (if index == 2 then 0.48 else 0.14) + n * 0.035
			stroke.Thickness = if index == 2 then 1.2 else 2.5
			stroke.Parent = ring
		end
	end
	local d = if index == 2 or index == 3 or sun then 0.66 else 0.83
	if sun then
		for n = 12, 1, -1 do
			local glow = oval(group, 0.5, 0.5, d + n * 0.022, d + n * 0.022, C(255, 108, 25))
			glow.BackgroundTransparency = 0.91 + n * 0.006
		end
		for n = 1, 6 do
			local glow = oval(group, 0.5, 0.5, d + n * 0.029, d + n * 0.029, palette.pale)
			glow.BackgroundTransparency = 1
			local stroke = Instance.new("UIStroke")
			stroke.Color = C(255, 157 - n * 7, 31)
			stroke.Thickness = 4
			stroke.Transparency = 0.59 + n * 0.055
			stroke.Parent = glow
			table.insert(pulses, stroke)
		end
		for n = 1, 4 do
			local angle = math.rad(35 + n * 50)
			local loop =
				oval(group, 0.5 + math.cos(angle) * 0.34, 0.5 - math.sin(angle) * 0.34, 0.155, 0.066, palette.pale)
			loop.BackgroundTransparency = 1
			loop.Rotation = -math.deg(angle)
			local stroke = Instance.new("UIStroke")
			stroke.Color = C(255, 141, 40)
			stroke.Thickness, stroke.Transparency = 3.2, 0.32
			stroke.Parent = loop
			table.insert(loopFrames, loop)
		end
	end
	local function shading(base: Frame, middle: Color3)
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, if sun then palette.pale else palette.pale:Lerp(middle, 0.49)),
			ColorSequenceKeypoint.new(0.28, middle:Lerp(palette.pale, if sun then 0.75 else 0.28)),
			ColorSequenceKeypoint.new(0.55, middle),
			ColorSequenceKeypoint.new(1, if sun then palette.dark else palette.dark:Lerp(C(5, 11, 28), 0.46)),
		})
		gradient.Parent = base
		return gradient
	end
	shading(oval(group, 0.5, 0.5, d, d, C(255, 255, 255)), palette.body)
	local rows = 84
	for row = 3, rows - 2 do
		local v = (row - 0.5) / rows * 2 - 1
		local edge = math.abs(v) + 1 / rows
		local width = math.sqrt(1 - edge * edge)
		local tone = 0.5 + 0.35 * math.sin(row * 0.76) + 0.15 * math.sin(row * 1.74)
		local bands = if index == 4 then 0.74 elseif index == 1 or index == 3 or index == 7 then 0.43 else 0.24
		local mid = palette.body:Lerp(palette.pale, tone * bands)
		local base = panel(group, 0.5, 0.5 + v * d / 2, width * d, d / rows + 0.0009, C(255, 255, 255))
		local gradient = shading(base, mid)
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 0.13),
			NumberSequenceKeypoint.new(0.83, 0.13),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
	if index == 4 or index == 1 then
		local spot = oval(group, 0.61, 0.57, d * 0.22, d * 0.087, palette.dark)
		spot.Rotation = -8
		spot.BackgroundTransparency = if index == 1 then 0.45 else 0.06
		local center = oval(group, 0.607, 0.567, d * 0.12, d * 0.04, palette.body:Lerp(palette.dark, 0.38))
		center.Rotation = -8
	end
	if index == 6 then
		for _, patch in
			{
				{ 0.35, 0.32, 0.21, 0.11, 28 },
				{ 0.40, 0.39, 0.11, 0.15, -22 },
				{ 0.47, 0.53, 0.10, 0.22, 31 },
				{ 0.64, 0.31, 0.22, 0.09, 7 },
				{ 0.61, 0.40, 0.14, 0.15, -14 },
				{ 0.69, 0.48, 0.11, 0.17, 29 },
				{ 0.74, 0.61, 0.09, 0.09, -22 },
			}
		do
			local land = oval(group, patch[1], patch[2], patch[3], patch[4], C(66, 151, 91))
			land.Rotation, land.BackgroundTransparency = patch[5], patch[1] * 0.23
		end
		for k = 1, 9 do
			local cloud = oval(group, 0.28 + k * 0.043, 0.35 + math.sin(k * 1.26) * 0.14, 0.12, 0.016, palette.pale)
			cloud.Rotation, cloud.BackgroundTransparency = -19, 0.37
		end
	elseif index == 8 or index == 5 or sun then
		local random = Random.new(439 + index)
		for i = 1, if sun then 55 else 15 do
			local angle, radius = random:NextNumber(0, 6.28), random:NextNumber(0.06, d * 0.43)
			local size = random:NextNumber(0.013, if sun then 0.045 else 0.071)
			local spot = oval(
				group,
				0.5 + math.cos(angle) * radius,
				0.5 + math.sin(angle) * radius,
				size,
				size * 0.6,
				if sun and i % 3 ~= 0 then palette.pale else palette.dark
			)
			spot.BackgroundTransparency = if sun then 0.68 else 0.35
		end
	end
	return { group = group, pulses = pulses, loopFrames = loopFrames }
end

return Planet
