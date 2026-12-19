--!strict
-- Shared strokes for the card layers and camera-facing world effects.
local tau = math.pi * 2
local scale = UDim2.fromScale
local function line(parent: Frame, points: { Path2DControlPoint }, tint: Color3, width: number, z: number): Path2D
	local path = Instance.new("Path2D")
	path.Color3 = tint
	path.Thickness = width
	path.Visible = true
	path.ZIndex = z
	path:SetControlPoints(points)
	path.Parent = parent
	return path
end
local function point(x: number, y: number, dx: number?, dy: number?): Path2DControlPoint
	return Path2DControlPoint.new(scale(x, y), scale(-(dx or 0), -(dy or 0)), scale(dx or 0, dy or 0))
end

-- Six radial arms with forked tips, traced as one continuous stroke.
local snow = {}
for i = 0, 5 do
	local a = i * tau / 6
	local function branch(r: number, w: number)
		table.insert(snow, point(0.5 + r * math.cos(a) - w * math.sin(a), 0.5 + r * math.sin(a) + w * math.cos(a)))
	end
	branch(0, 0)
	branch(0.26, 0)
	branch(0.37, -0.108)
	branch(0.26, 0)
	branch(0.49, 0)
	branch(0.26, 0)
	branch(0.37, 0.108)
	branch(0.26, 0)
end
table.insert(snow, point(0.5, 0.5))
local bolt =
	{ point(0.73, 0), point(0.22, 0.32), point(0.58, 0.29), point(0.33, 0.56), point(0.69, 0.48), point(0.18, 1) }
local fork = { point(0.33, 0.56), point(0.08, 0.72), point(0.29, 0.7), point(0.12, 0.87) }
local gust = {
	point(0, 0.68),
	point(0.44, 0.47, 0.21, -0.19),
	point(0.82, 0.22, 0.11, 0.016),
	point(0.96, 0.49, 0, 0.13),
	point(0.82, 0.68, -0.08, 0),
	point(0.76, 0.49, 0, -0.08),
	point(0.84, 0.43),
}
local breeze = { point(0, 0.82), point(0.5, 0.58, 0.21, -0.24), point(0.77, 0.37) }
return { gust = gust, breeze = breeze, line = line, point = point, snow = snow, bolt = bolt, fork = fork }
