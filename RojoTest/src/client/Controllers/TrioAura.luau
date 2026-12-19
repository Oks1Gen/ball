--!strict
-- The same three moving crests circle the team and the shot.
local Strokes = require(script.Parent.WeatherStrokes)
local Aura = {}
local rgb = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local hues: { [string]: { Color3 } } = {
	Frost = { rgb(16, 123, 255), rgb(137, 255, 255) },
	Wind = { rgb(0, 177, 128), rgb(128, 255, 184) },
	Flame = { rgb(255, 58, 8), rgb(255, 218, 58) },
	Storm = { rgb(108, 43, 255), rgb(100, 233, 255) },
	Cosmic = { rgb(120, 49, 255), rgb(255, 91, 224) },
}
local function sprite(frame: Frame, asset: string, color: Color3, size: number)
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.AnchorPoint = Vector2.one * 0.5
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.Size = UDim2.fromScale(size, size)
	image.Image = "rbxassetid://" .. asset
	image.ImageColor3 = color
	image.Parent = frame
	return image
end
local function crest(node: Attachment, id: string, edge: Color3, bright: Color3): (BillboardGui, Frame, ImageLabel?)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Trio" .. id
	gui.Enabled = false
	gui.MaxDistance = 85
	gui.LightInfluence = 0
	gui.Parent = node
	local face = Instance.new("Frame")
	face.BackgroundTransparency = 1
	face.AnchorPoint = Vector2.one * 0.5
	face.Position = UDim2.fromScale(0.5, 0.5)
	face.Size = UDim2.fromScale(1, 1)
	face.Parent = gui
	sprite(face, "11187840108", edge, 2.4).ImageTransparency = 0.16
	if id == "Cosmic" then
		sprite(face, "16670162492", bright, 1.65)
		sprite(face, "16670162492", white, 0.94)
	elseif id == "Flame" then
		local flame = sprite(face, "13818306392", bright, 1.65)
		flame.ImageRectSize = Vector2.new(256, 256)
		return gui, face, flame
	else
		local function draw(points: { Path2DControlPoint })
			Strokes.line(face, points, edge, 4, 2)
			Strokes.line(face, points, white, 1.8, 3)
		end
		if id == "Frost" then
			draw(Strokes.snow)
		elseif id == "Storm" then
			draw(Strokes.bolt)
			draw(Strokes.fork)
		else
			draw(Strokes.gust)
			draw(Strokes.breeze)
		end
	end
	return gui, face, nil
end
function Aura.mount(body: BasePart, id: string, base: CFrame, radius: number, flight: boolean)
	local pair = hues[id]
	local edge, bright = pair[1], pair[2]
	local nodes: { Attachment } = {}
	local arcs: { Beam } = {}
	local halos: { Beam } = {}
	local markers: { BillboardGui } = {}
	local faces: { Frame } = {}
	local flames: { ImageLabel } = {}
	local count = if flight then 3 else 1
	local segments = 6
	for i = 1, segments do
		local node = Instance.new("Attachment")
		node.Name = "TrioOrbit"
		node.Parent = body
		nodes[i] = node
	end
	for i, node in nodes do
		local b = Instance.new("Beam")
		b.Name = "TrioRibbon"
		b.Attachment0 = node
		b.Attachment1 = nodes[i % segments + 1]
		b.LightInfluence = 0
		b.LightEmission = 0.38
		b.Enabled = false
		b.FaceCamera = true
		b.Segments = 6
		b.Color = ColorSequence.new(edge, bright)
		b.Transparency = NumberSequence.new(0.32, 0.08)
		b.Parent = node
		arcs[i] = b
		local halo = b:Clone()
		halo.Name = "TrioGlow"
		halo.Color = ColorSequence.new(edge)
		halo.Transparency = NumberSequence.new(0.86, 0.61)
		halo.LightEmission = 0.65
		halo.Parent = node
		halos[i] = halo
		if (i - 1) % (segments / count) == 0 then
			local gui, face, flame = crest(node, id, edge, bright)
			table.insert(markers, gui)
			table.insert(faces, face)
			if flame then
				table.insert(flames, flame)
			end
		end
	end
	local active = false
	local speed = if id == "Wind" then 4.4 elseif id == "Frost" then 1.65 else 2.65
	local function update(enabled: boolean, t: number, boost: number)
		if active ~= enabled then
			active = enabled
			for _, b in arcs do
				b.Enabled = active
			end
			for _, halo in halos do
				halo.Enabled = active
			end
			for _, g in markers do
				g.Enabled = active
			end
		end
		if not active then
			return
		end
		local wave = (0.5 + 0.5 * math.sin(t * 5)) ^ 3
		local r = radius * (1 + 0.07 * wave + 0.19 * boost)
		local angle = t * speed
		local span = if flight then 2 else 6
		for i, node in nodes do
			local a = angle + (i - 1) * math.pi / 3
			local c, s = math.cos(a), math.sin(a)
			local z = if flight then 0.17 * math.sin(a * 2 + t * 3) else 0.07 * math.sin(a * 3 + t * 4)
			node.CFrame = base
				* CFrame.fromMatrix(Vector3.new(c * r, s * r, z), Vector3.new(-s, c, 0), Vector3.new(-c, -s, 0))
			local b = arcs[i]
			local w = (if flight then 0.102 else 0.20) * (1 + 0.34 * wave + boost)
			b.Width0 = w * (0.12 + ((i - 1) % span) / span)
			b.Width1 = w * (0.12 + ((i - 1) % span + 1) / span)
			b.CurveSize0 = r * 0.357
			b.CurveSize1 = r * 0.357
			local halo = halos[i]
			halo.CurveSize0 = b.CurveSize0
			halo.CurveSize1 = b.CurveSize1
			halo.Width0 = b.Width0 * 2.7
			halo.Width1 = b.Width1 * 2.7
		end
		for i, g in markers do
			local size = (if flight then 0.46 else 0.82) * (1 + 0.17 * wave + 0.42 * boost)
			g.Size = UDim2.fromScale(size, size)
			faces[i].Rotation = if id == "Frost" or id == "Cosmic"
				then math.deg(angle) * 0.55 % 360
				else math.sin(t * 7 + i) * 13
			if flames[i] then
				local k = math.floor(t * 22 + i * 5) % 16
				flames[i].ImageRectOffset = Vector2.new(k % 4, math.floor(k / 4)) * 256
			end
		end
	end
	return {
		update = update,
		destroy = function()
			for _, v in nodes do
				v:Destroy()
			end
		end,
	}
end
return Aura
