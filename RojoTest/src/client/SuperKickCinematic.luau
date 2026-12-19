--!nonstrict
local Lighting = game:GetService("Lighting")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local SuperKick = require(Shared.Core.SuperKick)
local ease = require(Shared.Core.KickSequence).ease
local KickCamera = require(script.Parent.KickCamera)
local Art = require(script.Parent.SuperKickArt)
local Reveal = require(script.Parent.SuperKickReveal)

local Cinematic = {}
local UP = Vector3.yAxis
local INK = Color3.fromRGB(15, 6, 20)
local CREAM = Color3.fromRGB(255, 236, 218)
local RED = Color3.fromRGB(218, 13, 51)
local PAPER = Color3.fromRGB(250, 247, 229)

local function panel(parent, color, opacity, rank)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = opacity
	frame.BorderSizePixel = 0
	frame.ZIndex = rank
	frame.Parent = parent
	return frame
end

local function viewport(parent)
	local view = Instance.new("ViewportFrame")
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(220, 171, 180)
	view.LightColor = CREAM
	view.LightDirection = Vector3.new(-0.9, -0.24, -0.75)
	view.ZIndex = 15
	view.Parent = parent
	local camera = Instance.new("Camera")
	camera.Parent = view
	view.CurrentCamera = camera
	return view, camera
end

local function inkBurst(parent, count, rank, seed, animated)
	local rng = Random.new(seed)
	local lines = {}
	for i = 1, count do
		local angle = (i + rng:NextNumber(-0.28, 0.28)) / count * math.pi * 2
		local length = rng:NextNumber(0.14, 0.51)
		local radius = rng:NextNumber(0.22, 0.49) + length * 0.5
		local part = panel(parent, INK, 0, rank)
		part.AnchorPoint = Vector2.new(0.5, 0.5)
		part.Position = UDim2.fromScale(0.53 + math.cos(angle) * radius, 0.54 + math.sin(angle) * radius * 1.7)
		part.Size = UDim2.new(length, 0, 0, rng:NextInteger(1, 8))
		part.Rotation = math.deg(angle)
		lines[i] = if animated
			then { part, angle, rng:NextNumber(), rng:NextNumber(0.7, 1.4), rng:NextInteger(2, 7) }
			else part
	end
	return lines
end

local function snapshot(source, parent, color, keepTexture)
	local model = source:Clone()
	if not model then
		return nil
	end
	for _, child in model:GetChildren() do
		if child:IsA("SpecialMesh") then
			if not keepTexture then
				child.TextureId = ""
			end
		elseif not (keepTexture and child:IsA("Decal")) then
			child:Destroy()
		end
	end
	if model:IsA("MeshPart") and not keepTexture then
		model.TextureID = ""
	end
	model.Material = Enum.Material.SmoothPlastic
	model.Color = color
	model.Anchored = true
	model.CanCollide = false
	model.CFrame = source.CFrame
	model.Parent = parent
	return model
end

function Cinematic.new(guiParent: PlayerGui, character: Model, info: any, flight: (number) -> Vector3)
	local head = character:FindFirstChild("Head")
	local rightFoot = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")
	local plant = character:FindFirstChild("LeftFoot") or character:FindFirstChild("Left Leg")
	local body = character:GetPivot().Position
	local start, axis = info.startPosition, info.direction
	local right = axis:Cross(UP)
	local launch = info.windup or SuperKick.Windup
	local insertStart, insertEnd =
		launch - (SuperKick.Windup - SuperKick.InsertStart), launch - (SuperKick.Windup - SuperKick.InsertEnd)
	local flightCut = launch + 0.30
	local holdAt = launch + info.duration
	local homeAt = holdAt + SuperKick.LandingHold
	local landing = flight(info.duration)
	local beamBase = landing - UP * (Config.ballDiameter(info.world) / 2)
	local beamRadius, beamHeight = SuperKick.beamSize((landing - start):Dot(axis))

	local gui = Instance.new("ScreenGui")
	gui.Name = "SuperKickCinematic"
	gui.Enabled = false
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 160
	gui.Parent = guiParent
	local distanceLabel = Instance.new("TextLabel")
	distanceLabel.Name = "SuperKickDistance"
	distanceLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	distanceLabel.Position = UDim2.fromScale(0.5, 0.14)
	distanceLabel.Size = UDim2.fromScale(0.5, 0.056)
	distanceLabel.BackgroundTransparency = 1
	distanceLabel.Font = Enum.Font.GothamBlack
	distanceLabel.TextColor3 = CREAM
	distanceLabel.TextStrokeColor3 = INK
	distanceLabel.TextStrokeTransparency = 0.22
	distanceLabel.TextScaled = true
	distanceLabel.Text = Config.format(math.floor(info.distance)) .. " m"
	distanceLabel.Visible = false
	distanceLabel.ZIndex = 24
	distanceLabel.Parent = gui
	local top = panel(gui, INK, 0, 12)
	local bottom = panel(gui, INK, 0, 12)
	bottom.AnchorPoint = Vector2.new(0, 1)
	bottom.Position = UDim2.fromScale(0, 1)
	local speed = panel(gui, INK, 1, 10)
	local lines = inkBurst(speed, 78, 10, 71, true)
	local redWake = {}
	for i = 1, 11 do
		local streak = panel(speed, if i % 3 == 0 then RED else Color3.fromRGB(247, 57, 108), 1, 11)
		streak.AnchorPoint = Vector2.new(0.5, 0.5)
		redWake[i] = streak
	end
	local reveal = Reveal.new(gui)
	local beamGlow = panel(gui, RED, 1, 11)
	beamGlow.Name = "DistantBeamGlow"
	beamGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	beamGlow.Visible = false
	local halo = panel(beamGlow, Color3.fromRGB(255, 42, 86), 0.2, 11)
	local haloGradient = Instance.new("UIGradient")
	haloGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.30, 0.82),
		NumberSequenceKeypoint.new(0.50, 0.04),
		NumberSequenceKeypoint.new(0.70, 0.82),
		NumberSequenceKeypoint.new(1, 1),
	})
	haloGradient.Parent = halo
	local core = panel(beamGlow, Color3.fromRGB(255, 100, 115), 0, 11)
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.Position = UDim2.fromScale(0.5, 0.5)
	core.Size = UDim2.fromScale(0.19, 0.98)
	local coreEdge = Instance.new("UICorner")
	coreEdge.CornerRadius = UDim.new(0.5, 0)
	coreEdge.Parent = core
	local streaks = {}
	for i = 1, 4 do
		local streak = panel(beamGlow, CREAM, 0, 11)
		streak.AnchorPoint = Vector2.new(0.5, 1)
		streak.Size = UDim2.fromScale(0.015 + (i % 2) * 0.016, 0.29 + (i % 3) * 0.12)
		streaks[i] = streak
	end
	local flash = panel(gui, CREAM, 1, 20)
	local portrait = panel(gui, RED, 0, 14)
	portrait.Name = "MangaPortrait"
	local portraitView, portraitLens = viewport(portrait)
	local insert = panel(gui, PAPER, 0, 14)
	insert.Name = "MangaImpact"
	local impactView, impactLens = viewport(insert)
	impactView.Ambient, impactView.LightColor = INK, INK
	inkBurst(insert, 82, 14, 180)
	local impactBall = Instance.new("ImageLabel")
	impactBall.BackgroundTransparency = 1
	impactBall.AnchorPoint = Vector2.new(0.5, 0.5)
	impactBall.ZIndex = 17
	impactBall.Parent = insert
	local solidBall = panel(insert, INK, 0, 17)
	solidBall.AnchorPoint = Vector2.new(0.5, 0.5)
	Instance.new("UICorner", solidBall).CornerRadius = UDim.new(0.5, 0)
	local star = panel(insert, CREAM, 1, 18)
	star.AnchorPoint = Vector2.new(0.5, 0.5)
	star.Size = UDim2.fromOffset(85, 85)
	for i = 1, 5 do
		local line = panel(star, CREAM, 0, 18)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromScale(0.5, 0.5)
		line.Size = UDim2.fromOffset(89 - i * 7, 4 + i % 2 * 2)
		line.Rotation = i * 36
	end

	local rain, fallback = {}, {}
	local rng = Random.new(481)
	for layer = 1, 2 do
		rain[layer] = {}
		for j = 1, 4 do
			local tile = Instance.new("ImageLabel")
			tile.Size = UDim2.fromScale(1.002, 1.002)
			tile.BackgroundTransparency = 1
			tile.ZIndex = 17 + layer
			tile.Parent = portrait
			rain[layer][j] = tile
		end
	end
	for i = 1, 76 do
		local line = panel(portrait, INK, rng:NextNumber(0.07, 0.41), 18)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Rotation = rng:NextNumber(-24, -17)
		line.Size = UDim2.fromScale(rng:NextNumber(0.00085, 0.0022), rng:NextNumber(0.09, 0.22))
		fallback[i] = { line, rng:NextNumber(), rng:NextNumber(), rng:NextNumber(1.4, 3.2) }
	end
	local function rainFrame(age)
		for i, tiles in rain do
			local image = Art.rain[i]
			local y = (age * (if i == 1 then 2.64 else 1.69) + 0.19 * i + 0.13 * ease(age / 0.34)) % 1
			local x = (age * (if i == 1 then 0.56 else 0.36) + 0.233 * i) % 1
			for j, tile in tiles do
				tile.Visible = image ~= nil
				if image then
					if tile.ImageContent ~= image then
						tile.ImageContent = image
					end
					tile.Position = UDim2.fromScale(x - (j - 1) % 2, y - math.floor((j - 1) / 2))
				end
			end
		end
		for _, entry in fallback do
			local line = entry[1]
			line.Visible = Art.rain[1] == nil
			if line.Visible then
				local y = (entry[3] + age * entry[4]) % 1 * 1.42 - 0.21
				line.Position = UDim2.fromScale((entry[2] + y * 0.21 + 0.15) % 1.3 - 0.15, y)
			end
		end
	end

	local basis, face, faceSize, decal
	local portraitImage: EditableImage?
	local portraitTexture: Content?
	local portraitRequested = false
	local hair = {}
	local impactParts = {}
	local function capture(view, portraitMode)
		for _, child in view:GetChildren() do
			if child:IsA("BasePart") then
				child:Destroy()
			end
		end
		if portraitMode then
			basis = if head and head:IsA("BasePart") then head.CFrame else CFrame.lookAlong(body + UP * 1.3, axis)
			face, faceSize, decal = nil, nil, nil
			table.clear(hair)
		else
			table.clear(impactParts)
		end
		for _, child in character:GetChildren() do
			if child:IsA("BasePart") and child ~= character.PrimaryPart and child.Transparency < 0.9 then
				local inking = if portraitMode and child == head
					then CREAM
					elseif portraitMode then Color3.fromRGB(65, 12, 34)
					else INK
				local model = snapshot(child, view, inking, portraitMode and child == head and portraitTexture == nil)
				if not portraitMode and model then
					impactParts[child] = model
				end
				if portraitMode and child == head and model then
					face, faceSize = model, model.Size
					if portraitTexture then
						decal = Instance.new("Decal")
						decal.Name = "MangaFace"
						decal.ColorMapContent = portraitTexture
						decal.Face = Enum.NormalId.Front
						decal.Parent = model
					end
				end
			elseif child:IsA("Accessory") then
				local handle = child:FindFirstChildWhichIsA("BasePart")
				if handle then
					local model =
						snapshot(handle, view, if portraitMode then Color3.fromRGB(178, 16, 46) else INK, false)
					if portraitMode and model then
						table.insert(hair, { model, basis:ToObjectSpace(model.CFrame), model.Size })
					elseif model then
						impactParts[handle] = model
					end
				end
			end
		end
	end
	local function drawImpact(t, camera)
		impactLens.CFrame, impactLens.FieldOfView = camera.CFrame, camera.FieldOfView
		for source, clone in impactParts do
			if source.Parent then
				clone.CFrame = source.CFrame
			end
		end
		local at = camera:WorldToViewportPoint(start)
		local ahead = camera:WorldToViewportPoint(start + axis)
		local side = if ahead.X >= at.X then 1 else -1
		local view = camera.ViewportSize
		local size = math.clamp(math.abs(ahead.X - at.X) * 0.95, view.Y * 0.11, view.Y * 0.20)
		local progress = ease((t - insertStart) / (insertEnd - insertStart))
		local gap = view.X * (0.016 - 0.010 * progress)
		local front = -math.huge
		if rightFoot and rightFoot:IsA("BasePart") then
			for _, x in { -1, 1 } do
				for _, y in { -1, 1 } do
					for _, z in { -1, 1 } do
						local corner = rightFoot.CFrame * (rightFoot.Size * Vector3.new(x, y, z) * 0.5)
						front = math.max(front, side * camera:WorldToViewportPoint(corner).X)
					end
				end
			end
		end
		local x = side * math.max(at.X * side, front + size * 0.5 + gap)
		impactBall.Position, impactBall.Size = UDim2.fromOffset(x, at.Y), UDim2.fromOffset(size, size)
		if Art.symbol then
			impactBall.ImageContent = Art.symbol
		end
		impactBall.Visible, solidBall.Visible = Art.symbol ~= nil, Art.symbol == nil
		solidBall.Position, solidBall.Size = impactBall.Position, impactBall.Size
		star.Visible = progress >= 0.96
		star.Position = UDim2.fromOffset(x - side * (size * 0.5 + gap * 0.40), at.Y)
	end

	local function drawPortrait(age)
		local progress = math.clamp(age / (SuperKick.PortraitEnd - SuperKick.PortraitStart), 0, 1)
		local push = ease(progress)
		local smear = math.sin(math.pi * ease((progress - 0.16) / 0.55))
		local scale = Vector3.new(1 + 0.20 * smear - 0.065 * push, 1 - 0.14 * smear + 0.145 * push, 1 - 0.045 * smear)
		if face and faceSize then
			local deformation = basis
				* CFrame.new(-0.075 * smear, 0.035 * smear, -0.13 * smear)
				* CFrame.Angles(math.rad(-6 * smear), math.rad(9 * smear), math.rad(-15 * smear))
			face.Size, face.CFrame = faceSize * scale, deformation
			for _, item in hair do
				local accessory, offset, size = item[1], item[2], item[3]
				accessory.Size = size * scale
				accessory.CFrame = deformation * CFrame.new(offset.Position * scale) * offset.Rotation
			end
		end
		local position = basis.Position
		local eye = position
			+ basis.LookVector * (2.83 - 0.34 * push - 0.15 * smear)
			+ basis.RightVector * (0.47 + 0.09 * smear)
			- UP * 0.075
		portraitLens.CFrame = CFrame.lookAt(eye, position - UP * 0.04, UP)
			* CFrame.Angles(0, 0, math.rad(-8 - 7 * smear + 3 * push))
		portraitLens.FieldOfView = 43 - 5 * push + 4 * smear
		rainFrame(age)
	end

	local bloom = Instance.new("BloomEffect")
	bloom.Name, bloom.Size, bloom.Threshold = "SuperKickBloom", 27, 1.12
	bloom.Parent = Lighting
	local revealBlur = Instance.new("BlurEffect")
	revealBlur.Name = "SuperKickRevealBlur"
	revealBlur.Parent = Lighting
	revealBlur.Enabled = false
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "SuperKickGrade"
	grade.Parent = Lighting

	-- Project the luminous shaft from the same landing point as the world
	-- effect so it reads through distant scenery after the camera cuts back.
	local function drawDistantBeam(age, camera)
		local strength, reach = SuperKick.beamPulse(age)
		beamGlow.Visible = strength > 0.003
		if not beamGlow.Visible then
			return
		end
		local topPoint = camera:WorldToViewportPoint(beamBase + UP * beamHeight * reach)
		local bottomPoint = camera:WorldToViewportPoint(beamBase)
		local edge = camera:WorldToViewportPoint(beamBase + right * beamRadius)
		local screen = camera.ViewportSize
		beamGlow.Visible = topPoint.Z > 0 and bottomPoint.Z > 0 and screen.X > 0 and screen.Y > 0
		if not beamGlow.Visible then
			return
		end
		local dx, dy = topPoint.X - bottomPoint.X, topPoint.Y - bottomPoint.Y
		local width = math.max(3, math.abs(edge.X - bottomPoint.X) * (3.2 + 1.2 * strength))
		beamGlow.Position =
			UDim2.fromScale((bottomPoint.X + dx * 0.5) / screen.X, (bottomPoint.Y + dy * 0.5) / screen.Y)
		beamGlow.Size = UDim2.fromScale(width / screen.X, math.sqrt(dx * dx + dy * dy) / screen.Y)
		beamGlow.Rotation = math.deg(math.atan2(dx, -dy))
		halo.BackgroundTransparency = 1 - strength * 0.87
		core.BackgroundTransparency = 1 - strength * 0.83
		for i, streak in streaks do
			local travel = (age * (1.19 + i * 0.13) + i * 0.191) % 1
			streak.Position = UDim2.fromScale(0.5 + (i - 2.5) * 0.045, 1 - travel * (1 - streak.Size.Y.Scale))
			local envelope = ease((1 - travel) * 3) * ease(travel * 5)
			streak.BackgroundTransparency = 1 - strength * envelope
		end
	end

	local function cameraAt(t, point, ray, dt)
		local eye, focus, fov, roll
		local foot = if plant and plant:IsA("BasePart") then plant.Position else start - axis * 1.16
		if t < SuperKick.RevealDuration then
			local move = ease(t / SuperKick.RevealDuration)
			eye = start + right * (10.4 - 0.7 * move) - axis * (2.8 - 0.6 * move) + UP * 2.35
			focus = start + UP * 1.24 - axis * 0.34
			fov, roll = 53, -2.2
		elseif t < SuperKick.PortraitStart then
			local move = ease((t - SuperKick.RevealDuration) / (SuperKick.PortraitStart - SuperKick.RevealDuration))
			eye = start - axis * (2.8 - 0.47 * move) + right * (6.6 - 0.46 * move) + UP * (0.80 + 0.61 * move)
			focus = foot:Lerp(start - axis * 0.28 + UP * 1.14, 0.44 + 0.56 * move)
			fov, roll = 49, -4.2 + 1.2 * move
		elseif t >= insertStart and t < insertEnd then
			eye = start + right * 5.55 + axis * 0.14 + UP * 0.83
			focus, fov, roll = start - axis * 0.49 + UP * 0.45, 47, -2
		elseif t < launch then
			local move = ease((t - SuperKick.PortraitEnd) / (launch - SuperKick.PortraitEnd))
			eye = start + right * (7.02 - 0.44 * move) + axis * (0.58 - 0.24 * move) + UP * (1.36 - 0.22 * move)
			focus, fov, roll = start - axis * 0.52 + UP * (0.91 - 0.22 * move), 48, -3.0
		elseif t < flightCut then
			local age = t - launch
			local move = ease((age - 0.026) / (flightCut - launch - 0.026))
			eye = (start + right * 6.58 + axis * 0.34 + UP * 1.14):Lerp(
				point - axis * 5.1 + right * 5.1 + UP * 2.0,
				move
			)
			focus = (start - axis * 0.52 + UP * 0.69):Lerp(point + axis * 1.4, move)
			fov, roll = 48 + 32 * move, -3 + 4.9 * move
		elseif t < holdAt then
			local age = t - launch
			local snap = ease(age / 0.41)
			local wide = ease((age - 1.46) / 0.58) * (1 - ease((age - 2.55) / 0.86))
			local last = ease((age - 5.32) / 1.15)
			local y = (
				flight(age - 0.14).Y
				+ flight(age - 0.07).Y * 2
				+ point.Y * 3
				+ flight(age + 0.07).Y * 2
				+ flight(age + 0.14).Y
			) / 9
			local soft = Vector3.new(point.X, y, point.Z)
			eye = soft
				- axis * (5.5 + 19.5 * wide + last * 1.4)
				+ right * (6 - 2.8 * snap + 7 * wide + last * 1.55)
				+ UP * (2.15 - 0.68 * wide - 0.52 * last)
			focus = soft:Lerp(point, 0.45) + axis * (2.2 + 3.4 * wide) - UP * (0.18 + 0.21 * wide)
			fov, roll = 69 + 11 * (1 - snap) + 5 * wide, 1.9 * (1 - snap) - 1.7 * last
			-- Swing beside the ball as the close-up ends. Looking directly
			-- up the wake would let the ribbons cover the ball on bounces.
			local chase = ease((age - 2.4) / 0.6)
			local side = soft - axis * (3.4 + 0.85 * last) + right * (6.6 + 0.6 * last) + UP * 2.23
			eye = eye:Lerp(side, chase)
			focus = focus:Lerp(soft:Lerp(point, 0.80) + axis * 0.48, chase)
			fov += (48 + 4 * last - fov) * chase
		else
			local settle, back = ease((t - holdAt) / 0.64), ease((t - homeAt) / 0.88)
			local anchor = if character.PrimaryPart then character.PrimaryPart.Position else body
			eye = anchor
				- axis * (8.20 + 0.82 * settle + 0.13 * back)
				+ right * (1.38 - 0.14 * back)
				+ UP * (3.7 + 0.41 * settle + 0.15 * back)
			focus, fov, roll = anchor + axis * 26 + UP * 0.73, 61.7 + 0.95 * settle + 1.35 * back, 0
			-- The invisible entrance barrier crosses this fixed shot. Following
			-- the flight ray here would pull the lens in front of the player.
			return CFrame.lookAt(eye, focus), focus, fov
		end
		return KickCamera.aim(eye, Vector3.zero, focus, ray, dt) * CFrame.Angles(0, 0, math.rad(roll)), focus, fov
	end

	local function drawSpeed(t, camera, monochrome, ballPosition)
		local age = t - launch
		local amount = if age < 0
			then 0.34 * ease((t - SuperKick.PortraitEnd) / (launch - SuperKick.PortraitEnd))
			else math.max(0.72 * (1 - ease((age - 0.08) / 0.68)), monochrome * 0.68)
		speed.Visible = amount > 0.004 and not insert.Visible and not portrait.Visible
		if not speed.Visible then
			return
		end
		local screen = camera.ViewportSize
		local point = camera:WorldToViewportPoint(ballPosition)
		local target = Vector2.new(
			math.clamp(point.X, screen.X * 0.43, screen.X * 0.70),
			math.clamp(point.Y, screen.Y * 0.43, screen.Y * 0.68)
		)
		local flow = if age < 0 then 1.45 + amount * 1.6 else 5.15
		for _, data in lines do
			local line, angle, seed, gain, weight = table.unpack(data)
			local dx, dy = math.cos(angle), math.sin(angle)
			local ray = Vector2.new(dx, dy)
			local edge = math.min(
				math.abs((if dx < 0 then target.X else screen.X - target.X) / dx),
				math.abs((if dy < 0 then target.Y else screen.Y - target.Y) / dy)
			)
			local phase = (t * flow * gain + seed) % 1
			local length = edge * (0.16 + 0.36 * seed + 0.16 * amount) * (0.72 + 0.32 * phase)
			local p = target + ray * (edge * (1.02 + 0.38 * phase) - length * 0.5)
			line.Position = UDim2.fromOffset(p.X, p.Y)
			line.Size = UDim2.fromOffset(length, weight * (0.55 + 0.65 * amount))
			line.BackgroundTransparency = 1 - amount * (0.52 + 0.39 * math.sin(math.pi * phase))
		end
		for i, streak in redWake do
			streak.Visible = monochrome > 0.012 and point.Z > 0
			if streak.Visible then
				local phase = (age * (1.6 + i % 4 * 0.21) + i * 0.27) % 1
				local offset = screen.Y * (0.019 + 0.064 * phase) * math.sin(i * 2.4 + age * 10)
				local tail = camera:WorldToViewportPoint(ballPosition - axis * (1.1 + phase * 8.5))
				local vector = Vector2.new(tail.X - point.X, tail.Y - point.Y + offset)
				streak.Visible = tail.Z > 0 and vector.Magnitude > screen.Y * 0.10
				local mid = Vector2.new(point.X, point.Y) + vector * 0.78
				streak.Position = UDim2.fromOffset(mid.X, mid.Y)
				streak.Size =
					UDim2.fromOffset(vector.Magnitude * (0.22 + phase * 0.27), (2 + i % 4) * (1 - phase * 0.55))
				streak.Rotation = math.deg(math.atan2(vector.Y, vector.X))
				streak.BackgroundTransparency = 1 - monochrome * (0.40 + 0.50 * math.sin(math.pi * phase))
			end
		end
	end
	local activeView
	return {
		frame = cameraAt,
		update = function(t, camera, enabled, ballPosition)
			gui.Enabled, grade.Enabled, bloom.Enabled = enabled, enabled, enabled
			if not enabled then
				revealBlur.Enabled = false
				return
			end
			if not portraitRequested and t >= SuperKick.PortraitStart - 0.45 and t < SuperKick.PortraitEnd then
				portraitRequested = true
				task.defer(function()
					local image = Art.createPortrait()
					if image then
						if gui.Parent then
							portraitImage, portraitTexture = image, Content.fromObject(image)
						else
							image:Destroy()
						end
					end
				end)
			end
			portrait.Visible = t >= SuperKick.PortraitStart and t < SuperKick.PortraitEnd
			insert.Visible = t >= insertStart and t < insertEnd
			distanceLabel.Visible = t >= holdAt + 0.14 and t < homeAt + 0.15
			local distanceOpacity = ease((t - holdAt - 0.14) / 0.18) * (1 - ease((t - homeAt + 0.04) / 0.19))
			distanceLabel.TextTransparency = 1 - distanceOpacity
			distanceLabel.TextStrokeTransparency = 1 - distanceOpacity * 0.78
			if portrait.Visible then
				if activeView ~= portrait or (portraitTexture and face and not decal) then
					capture(portraitView, true)
				end
				activeView = portrait
				drawPortrait(t - SuperKick.PortraitStart)
			elseif insert.Visible then
				if activeView ~= insert then
					capture(impactView, false)
				end
				activeView = insert
				drawImpact(t, camera)
			else
				activeView = nil
			end
			drawDistantBeam(t - holdAt, camera)
			reveal(t, camera.ViewportSize)
			revealBlur.Enabled = t < SuperKick.RevealDuration
			revealBlur.Size = 3.2 * ease((t - 0.08) / 0.14) * (1 - ease((t - SuperKick.RevealDuration + 0.18) / 0.18))
			local cinemaTime = SuperKick.presentationTime(t)
			local charge = ease((cinemaTime - 3.58) / 0.57) * (1 - ease((t - homeAt) / 1.14))
			bloom.Intensity = 0.20 + charge * 0.18
			local age = t - launch
			local monochrome = ease((age - 0.67) / 0.19) * (1 - ease((age - 1.27) / 0.27))
			grade.Contrast = 0.09 + charge * 0.08 + monochrome * 0.29
			grade.Saturation = (-0.10 + charge * 0.11) * (1 - monochrome) - monochrome
			grade.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 169, 172), charge * 0.54 * (1 - monochrome))
			drawSpeed(t, camera, monochrome, ballPosition or start)
			local spark = if age >= 0 and age < 0.14 then 0.30 * (1 - ease(age / 0.14)) else 0
			local announce = t - SuperKick.RevealLock
			local revealPulse = if announce >= 0 then 0.125 * (1 - ease(announce / 0.14)) else 0
			flash.BackgroundTransparency = 1
				- math.max(spark, revealPulse, 0.32 * (1 - ease(math.abs(cinemaTime - 3.76) / 0.18)))
			top.Size = UDim2.fromScale(1, 0.066 * (1 - ease((t - homeAt - 0.22) / 0.65)))
			bottom.Size = top.Size
		end,
		destroy = function()
			gui:Destroy()
			if portraitImage then
				portraitImage:Destroy()
			end
			grade:Destroy()
			bloom:Destroy()
			revealBlur:Destroy()
		end,
	}
end

return Cinematic
