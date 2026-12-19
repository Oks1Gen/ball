--!strict
-- All instances belong to the follower. No separate timers or world-space debris.
local Skins = require(game.ReplicatedStorage.Shared.PetVariantMeshes)
local strokes = require(script.Parent.WeatherStrokes)
local Aura = {}
export type Handle = {
	update: (CFrame, number, boolean, boolean) -> (),
	hide: () -> (),
}
type Motion = (CFrame, number) -> ()
local white = Color3.new(1, 1, 1)
local rgb = Color3.fromRGB
local hues: { [string]: Color3 } = {
	Wind = rgb(122, 255, 190),
	Frost = rgb(114, 231, 255),
	Storm = rgb(104, 229, 255),
	Cosmic = rgb(255, 117, 220),
	Flame = rgb(255, 158, 43),
}
local star = "rbxassetid://16670162492"
local ember = "rbxassetid://11187840108"
local fire = "rbxassetid://13818306392"
local tau = math.pi * 2
local function billboard(node: Attachment)
	local gui = Instance.new("BillboardGui")
	gui.Name = "MutationGlint"
	gui.MaxDistance = 85
	gui.LightInfluence = 0
	gui.Enabled = false
	gui.Parent = node
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.Parent = gui
	return gui, frame
end
local function sprite(frame: Frame, asset: string, color: Color3)
	local image = Instance.new("ImageLabel")
	image.Size = UDim2.fromScale(1, 1)
	image.BackgroundTransparency = 1
	image.Image = asset
	image.ImageColor3 = color
	image.Parent = frame
	return image
end
local function particles(node: Attachment, id: string, color: Color3)
	local flame = id == "Flame"
	local frost = id == "Frost"
	local p = Instance.new("ParticleEmitter")
	p.Name = id .. "Motes"
	p.Enabled = false
	p.Texture = if flame then fire elseif id == "Cosmic" then star else ember
	if flame then
		p.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		p.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	p.LockedToPart = true
	p.EmissionDirection = if frost then Enum.NormalId.Bottom else Enum.NormalId.Top
	p.SpreadAngle = Vector2.new(16, 14)
	p.LightEmission = 0.45
	p.LightInfluence = 0
	p.Brightness = 1.6
	p.Color = ColorSequence.new(white, color)
	p.Rate = if flame then 8 else 4
	p.Lifetime = if flame then NumberRange.new(0.58, 0.93) else NumberRange.new(0.75, 1.3)
	p.Speed = if flame then NumberRange.new(1.7, 2.7) else NumberRange.new(1.4, 2.2)
	p.RotSpeed = NumberRange.new(-45, 45)
	local d = if flame then 1.65 elseif id == "Cosmic" then 0.52 else 0.32
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.36, d),
		NumberSequenceKeypoint.new(1, 0.02),
	})
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.18, 0.04),
		NumberSequenceKeypoint.new(0.75, 0.16),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Parent = node
	return p
end
function Aura.mount(model: Model, id: string): Handle?
	local body = Skins.body(model)
	local hue = hues[id]
	if not body or not hue then
		return nil
	end
	local width = model:GetAttribute("FollowerWidth") :: number
	local height = model:GetAttribute("FollowerHeight") :: number
	local radius = math.clamp(width * 0.5, 1.38, 2.02)
	local top = math.clamp(height * 0.46, 1.33, 2.1)
	local emitters: { ParticleEmitter } = {}
	local layers: { BillboardGui } = {}
	local beams: { Beam } = {}
	local motions: { Motion } = {}
	local function anchor(x: number, y: number): Attachment
		local node = Instance.new("Attachment")
		node.Name = id .. "Aura"
		node.Parent = body
		node.WorldCFrame = model:GetPivot() * CFrame.new(x, y, 0)
		return node
	end
	for _, side in { -1, 1 } do
		local shift = if side == 1 then 0.48 else 0
		local start = anchor(side * radius * 0.84, if id == "Frost" then top else -top * 0.59)
		table.insert(emitters, particles(start, id, hue))
		if id == "Wind" then
			local a, b = anchor(0, 0), anchor(0, 0)
			local beam = Instance.new("Beam")
			beam.Name = "Gust"
			beam.Attachment0 = a
			beam.Attachment1 = b
			beam.FaceCamera = true
			beam.Segments = 16
			beam.Width0 = 0.148
			beam.Width1 = 0.016
			beam.CurveSize0 = radius * 1.35
			beam.CurveSize1 = beam.CurveSize0
			beam.Color = ColorSequence.new(white, hue)
			beam.LightInfluence = 0
			beam.LightEmission = 0.39
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.98),
				NumberSequenceKeypoint.new(0.22, 0.04),
				NumberSequenceKeypoint.new(1, 0.98),
			})
			beam.Enabled = false
			beam.Parent = a
			table.insert(beams, beam)
			local curl = anchor(0, 0)
			local gui, frame = billboard(curl)
			strokes.line(frame, strokes.gust, rgb(8, 137, 129), 3.8, 1)
			strokes.line(frame, strokes.gust, white, 2, 2)
			strokes.line(frame, strokes.breeze, hue, 1.65, 2)
			table.insert(layers, gui)
			table.insert(motions, function(pose, t)
				local u = (t / 2.1 + shift) % 1
				local fade = math.sin(math.pi * u)
				curl.WorldPosition = pose
					* Vector3.new(side * (radius - 0.32 + u * 0.71), top * (u * 1.6 - 0.62), 0.56 * math.cos(u * tau))
				gui.Size = UDim2.fromScale(1.34 * fade, 0.92 * fade)
				local ring = pose
					* CFrame.new(0, top * (u * 1.82 - 0.9), 0)
					* CFrame.Angles(0.13, t * 3.65 + shift * tau, 0.15)
				a.WorldCFrame = ring * CFrame.new(radius + 0.18, -0.23, 0) * CFrame.Angles(0, -math.pi / 2, 0)
				b.WorldCFrame = ring * CFrame.new(-radius - 0.18, 0.23, 0) * CFrame.Angles(0, math.pi / 2, 0)
				beam.Width0 = 0.215 * fade
				beam.Width1 = 0.022 * fade
			end)
		elseif id == "Flame" then
			local sparks = particles(start, "Ember", rgb(255, 113, 18))
			sparks.Speed = NumberRange.new(2.5, 3.8)
			table.insert(emitters, sparks)
		else
			for i = 1, if id == "Storm" then 1 else 2 do
				local node = anchor(0, 0)
				local gui, frame = billboard(node)
				table.insert(layers, gui)
				local phase = shift + (i - 1) * 0.5
				if id == "Frost" then
					strokes.line(frame, strokes.snow, rgb(41, 141, 238), 2.8, 1)
					strokes.line(frame, strokes.snow, white, 1.55, 2)
					sprite(frame, ember, hue).ImageTransparency = 0.22
					table.insert(motions, function(pose, t)
						local u = (t / 3.25 + phase) % 1
						local d = (if i == 1 then 0.67 else 0.46) * math.min(1, 6 * u, 6 * (1 - u))
						node.WorldPosition = pose
							* Vector3.new(
								side * (radius + 0.08 + 0.18 * math.sin(tau * u)),
								top * (1.15 - 1.95 * u),
								0.58 * math.cos(tau * u)
							)
						frame.Rotation = side * 125 * u
						gui.Size = UDim2.fromScale(d, d)
					end)
				elseif id == "Storm" then
					strokes.line(frame, strokes.bolt, rgb(89, 52, 207), 6.2, 1)
					strokes.line(frame, strokes.bolt, hue, 4.1, 2)
					strokes.line(frame, strokes.bolt, white, 1.55, 3)
					strokes.line(frame, strokes.fork, hue, 1.6, 2)
					sprite(frame, ember, hue).ImageTransparency = 0.36
					table.insert(motions, function(pose, t)
						local u = (t / 1.48 + shift) % 1
						local power = math.sin(math.pi * u)
						local d = power * (0.81 + 0.16 * math.sin(u * 19) ^ 2)
						node.WorldPosition = pose
							* Vector3.new(
								side * (radius + 0.1 + 0.11 * math.sin(u * 18)),
								top * (1.11 - 1.84 * u),
								0.51 * math.cos(tau * u)
							)
						gui.Size = UDim2.fromScale(0.97 * d, 1.64 * d)
					end)
				else
					local image = sprite(frame, star, if i == 1 then rgb(255, 224, 98) else hue)
					table.insert(motions, function(pose, t)
						local a = t * 1.7 + phase * tau + side * 0.49
						local d = 0.24 + 0.69 * (0.5 + 0.5 * math.sin(a * 2.45)) ^ 2
						node.WorldPosition = pose
							* Vector3.new(
								side * (radius - 0.18 + 0.32 * math.cos(a)),
								top * (0.26 + 0.81 * math.sin(a)),
								0.79 * math.sin(a * 2)
							)
						gui.Size = UDim2.fromScale(d, d)
						image.Rotation = a * 25
					end)
				end
			end
		end
	end
	local showing = false
	local function setVisible(value: boolean)
		showing = value
		for _, layer in layers do
			layer.Enabled = value
		end
		for _, beam in beams do
			beam.Enabled = value
		end
		for _, p in emitters do
			p.Enabled = value
			if value then
				p:Emit(2)
			else
				p:Clear()
			end
		end
	end
	local function hide()
		if not showing then
			return
		end
		setVisible(false)
	end
	return {
		hide = hide,
		update = function(pose, now, enabled, snap)
			local camera = workspace.CurrentCamera
			if
				not enabled
				or body.LocalTransparencyModifier >= 1
				or not camera
				or (camera.CFrame.Position - pose.Position).Magnitude > 85
			then
				hide()
				return
			end
			if snap then
				hide()
			end
			for _, step in motions do
				step(pose, now)
			end
			if not showing then
				setVisible(true)
			end
		end,
	}
end
return Aura
