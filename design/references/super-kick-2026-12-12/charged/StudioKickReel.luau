--!nonstrict
-- Local cinematic rehearsal. Only explicitly started in a Studio client.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and RunService:IsClient())
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Shared = game.ReplicatedStorage.Shared
local Refs = require(Shared.WorldRefs)
local Config = require(Shared.GameConfig)
local Balls = require(Shared.BallVisuals)
local Super = require(Shared.Core.SuperKick)
local Motion = require(Shared.Core.KickMotion)
local Art = require(script.Parent.SuperKickArt)
local function angles(x: number, y: number?, z: number?): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

local function rigFor(character: Model, humanoid: Humanoid): any
	local rig: any = { bindings = {}, r15 = humanoid.RigType == Enum.HumanoidRigType.R15 }
	for _, joint in character:GetDescendants() do
		if joint:IsA("Motor6D") then
			rig.bindings[joint.Name] = { c0 = joint.C0, c1 = joint.C1 }
		elseif joint:IsA("AnimationConstraint") and joint.Attachment0 and joint.Attachment1 then
			rig.bindings[joint.Name] = { c0 = joint.Attachment0.CFrame, c1 = joint.Attachment1.CFrame }
		end
	end
	if rig.r15 then
		local b = rig.bindings
		local root, hip, knee, ankle = b.Root or b.RootJoint, b.LeftHip, b.LeftKnee, b.LeftAnkle
		if root and hip and knee and ankle then
			rig.root = root
			local pelvis = root.c0 * root.c1:Inverse()
			local upper = pelvis * hip.c0 * hip.c1:Inverse()
			local lower = upper * knee.c0 * knee.c1:Inverse()
			rig.plantedAnkle = lower * ankle.c0
			rig.upperBone = (hip.c1:Inverse() * knee.c0).Position
			rig.lowerBone = (knee.c1:Inverse() * ankle.c0).Position
			rig.scale = (rig.upperBone.Magnitude + rig.lowerBone.Magnitude) / 2
		end
	end
	return rig
end

local function between(from: Vector3, to: Vector3): CFrame
	local a, b = from.Unit, to.Unit
	local axis, dot = a:Cross(b), math.clamp(a:Dot(b), -1, 1)
	if axis.Magnitude < 0.00001 then
		return if dot > 0 then CFrame.identity else CFrame.fromAxisAngle(Vector3.xAxis, math.pi)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(dot))
end

-- Two-bone IK keeps the support foot planted while the pelvis shifts and turns.
-- Everything is root-local: the physics root and the player's movement stay untouched.
local function plant(rig: any, rootPose: CFrame, poses: { [string]: CFrame })
	if not rig.plantedAnkle then
		return
	end
	local hip, knee, ankle = rig.bindings.LeftHip, rig.bindings.LeftKnee, rig.bindings.LeftAnkle
	local pelvis = rig.root.c0 * rootPose * rig.root.c1:Inverse()
	local hipFrame = pelvis * hip.c0
	local target = rig.plantedAnkle.Position
	local delta = hipFrame:PointToObjectSpace(target)
	local u, l = rig.upperBone.Magnitude, rig.lowerBone.Magnitude
	local distance = math.clamp(delta.Magnitude, math.abs(u - l) + 0.0001, u + l - 0.0001)
	local direction = delta.Unit
	local forward = Vector3.new(0, 0, -1)
	local bend = forward - direction * forward:Dot(direction)
	if bend.Magnitude < 0.0001 then
		bend = Vector3.xAxis
	end
	local along = (u * u - l * l + distance * distance) / (2 * distance)
	local height = math.sqrt(math.max(0, u * u - along * along))
	poses.LeftHip = between(rig.upperBone, direction * along + bend.Unit * height)
	local upper = hipFrame * poses.LeftHip * hip.c1:Inverse()
	local kneeFrame = upper * knee.c0
	poses.LeftKnee = between(rig.lowerBone, kneeFrame:PointToObjectSpace(target))
	local lower = kneeFrame * poses.LeftKnee * knee.c1:Inverse()
	poses.LeftAnkle = (lower * ankle.c0).Rotation:Inverse() * rig.plantedAnkle.Rotation
end

local function pose(rig: any, p: { [string]: number }): { [string]: CFrame }
	local poses: { [string]: CFrame } = {}
	if rig.r15 then
		local scale = rig.scale or 1
		local rootPose = CFrame.new(p.x * scale, p.y * scale, p.z * scale) * angles(0, p.yaw, p.roll)
		if rig.plantedAnkle then
			-- Lean the entire chain about the planted ankle, keeping the support leg long.
			local pivot = rig.root.c0:PointToObjectSpace(rig.plantedAnkle.Position)
			rootPose = CFrame.new(pivot) * angles(0, 0, p.lean) * CFrame.new(-pivot) * rootPose
		end
		poses.Root, poses.RootJoint = rootPose, rootPose
		poses.RightHip = angles(p.hip, -p.yaw * 0.25, 4 * p.weight)
		poses.RightKnee, poses.RightAnkle = angles(p.knee), angles(p.ankle)
		poses.Waist = angles(p.chest, p.twist, p.side)
		poses.Neck = angles(p.head, -p.yaw * 0.35 - p.twist * 0.6, -(p.lean + p.side + p.roll) * 0.45)
		poses.LeftShoulder = angles(p.leftArm, -5 * p.weight, -p.leftSpread)
		poses.RightShoulder = angles(p.rightArm, 6 * p.weight, p.rightSpread)
		poses.LeftElbow, poses.RightElbow = angles(p.leftElbow), angles(p.rightElbow)
		poses.LeftWrist, poses.RightWrist = CFrame.identity, CFrame.identity
		plant(rig, rootPose, poses)
	else
		-- R6 has no knee joints; preserve its support leg and adapt to its joint axes.
		local rotations: { [string]: CFrame } = {
			["Right Hip"] = angles(p.hip * 0.8),
			["Left Hip"] = CFrame.identity,
			["RootJoint"] = angles(p.chest * 0.35, p.yaw * 0.4, (p.lean + p.side) * 0.45),
			["Left Shoulder"] = angles(p.leftArm, 0, -p.leftSpread),
			["Right Shoulder"] = angles(p.rightArm, 0, p.rightSpread),
			["Neck"] = angles(p.head, -p.yaw * 0.4),
		}
		for name, rotation in rotations do
			local bind = rig.bindings[name]
			if bind then
				local basis = bind.c0.Rotation
				poses[name] = basis:Inverse() * rotation * basis
			end
		end
	end
	return poses
end

local Reel = {}
local Lighting = game:GetService("Lighting")
local V, C, CF = Vector3.new, Color3.fromRGB, CFrame.new
local sin, cos, pi = math.sin, math.cos, math.pi
local up = Vector3.yAxis
local function ease(a, b, x)
	local v = math.clamp((x - a) / (b - a), 0, 1)
	return v * v * (3 - 2 * v)
end
local function pulse(t, c, w)
	return ease(c - w * 0.3, c, t) * ease(c + w, c, t)
end
local function add(kind, parent, values)
	local obj = Instance.new(kind)
	for k, v in values do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end
local function puppet(original, folder, base)
	local arch = original.Archivable
	original.Archivable = true
	local model = original:Clone()
	original.Archivable = arch
	model.Name = "ReelAthlete"
	local hum = model:FindFirstChildOfClass("Humanoid")
	local rig = rigFor(model, hum)
	local root = model.HumanoidRootPart
	local head = model.Head
	local links = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = true
			item.CanCollide = false
			item.CanQuery = false
			item.CanTouch = false
			item.LocalTransparencyModifier = 0
			item.CastShadow = true
		elseif
			item:IsA("Motor6D")
			or item:IsA("Weld")
			or item:IsA("AnimationConstraint")
			or item:IsA("RigidConstraint")
		then
			local a, b, c0, c1
			if item:IsA("AnimationConstraint") or item:IsA("RigidConstraint") then
				a, b = item.Attachment0, item.Attachment1
				if a and b then
					c0, c1 = a.CFrame, b.CFrame
					a, b = a.Parent, b.Parent
				end
			else
				a, b, c0, c1 = item.Part0, item.Part1, item.C0, item.C1
			end
			if a and b then
				table.insert(links, { a, b, c0, c1, item.Name })
			end
			item:Destroy()
		elseif
			item:IsA("LuaSourceContainer")
			or item:IsA("BillboardGui")
			or item:IsA("Animator")
			or item:IsA("ParticleEmitter")
			or item:IsA("Trail")
		then
			item:Destroy()
		end
	end
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.EvaluateStateMachine = false
	model.Parent = folder
	local height = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + root.Size.Y / 2
	local function set(t, rest)
		local dt = t - 3.65
		local phase = if t < 0.7
			then 0.063 + 0.18 * ease(-0.06, 0.77, t)
			elseif t < 2.58 then 0.24 + 0.064 * ease(0.7, 1.9, t) + 0.012 * sin(t * 5)
			elseif t < 3.19 then 0.304 + 0.024 * ease(2.58, 3.19, t)
			elseif t < 3.65 then 0.328 + 0.144 * ((t - 3.19) / 0.46) ^ 2.12
			else 0.472 + 0.097 * ease(0.044, 0.276, dt) + 0.25 * ease(0.48, 0.93, dt)
		local p = Motion.sample(phase, Config.KickContact, true)
		-- Lower the pelvis into the strike while keeping the support ankle planted.
		local drive = if rest then 0 else ease(-0.047, 0, dt) ^ 3 * ease(0.205, 0.052, dt)
		p.y -= 0.14 * drive
		p.z -= 0.049 * drive
		local follow = ease(0.05, 0.24, dt) * ease(0.81, 0.45, dt)
		p.hip += 31 * follow
		p.knee += 15 * follow
		local poses = pose(rig, p)
		root.CFrame = base * CF(0, height, 0)
		local seen = { [root] = true }
		for _ = 1, 12 do
			local more = false
			for _, edge in links do
				local a, b, c0, c1, name = table.unpack(edge)
				local joint = c0 * (poses[name] or CFrame.identity) * c1:Inverse()
				if seen[a] and not seen[b] then
					b.CFrame = a.CFrame * joint
					seen[b] = true
					more = true
				elseif seen[b] and not seen[a] then
					a.CFrame = b.CFrame * joint:Inverse()
					seen[a] = true
					more = true
				end
			end
			if not more then
				break
			end
		end
		for _, node in model:GetDescendants() do
			if node:IsA("BasePart") and not seen[node] then
				node.Transparency = 1
			end
		end
	end
	set(3.65, true)
	return model, set, head, model:FindFirstChild("RightFoot") or model["Right Leg"]
end

local function setup(s)
	local char = player.Character
	local camera = workspace.CurrentCamera
	local pg = player.PlayerGui
	local world = Refs.world(1)
	local floor = Refs.kickZoneFloor(world)
	local y = Refs.kickZoneSurface(world)
	local axis = floor.CFrame.LookVector
	local right = floor.CFrame.RightVector
	local basePos = (floor.CFrame * CF(13.45, 0, -floor.Size.Z / 2 + 4.4)).Position
	local base = CF(basePos.X, y + 0.066, basePos.Z) * floor.CFrame.Rotation
	local pos = base.Position
	local group = add("Folder", workspace, { Name = "StudioSuperKickRehearsal" })
	s.group = group
	local model, set, head, foot = puppet(char, group, base)
	local ball = Balls.create("Smooth", Config.ballDiameter(1), 1)
	ball.Parent = group
	local radius = Config.ballDiameter(1) / 2
	local best = -math.huge
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			for h = -1, 1, 2 do
				local d = foot.CFrame * (foot.Size * V(x, h, z) * 0.5) - pos
				local reach = axis:Dot(d) + math.sqrt(math.max(0.002, radius ^ 2 - (d.Y - radius) ^ 2))
				best = math.max(best, reach)
			end
		end
	end
	local start = pos + axis * (best - 0.085) + up * (radius + 0.014) + right * (foot.Position - pos):Dot(right)
	local hit = start - axis * radius
	local function at(x, h, z)
		return pos + right * x + up * h + axis * z
	end
	local magenta = C(255, 1, 90)
	local pink = C(255, 31, 153)
	local red = C(235, 0, 49)
	local sky = C(28, 186, 255)
	local blue = C(21, 53, 255)
	local white = C(255, 232, 248)
	local ink = C(10, 0, 24)
	local image = Art.createPortrait()
	local facePlane
	s.image = image
	if image then
		for _, d in head:GetChildren() do
			if d:IsA("Decal") then
				d:Destroy()
			end
		end
		if head:IsA("MeshPart") then
			head.TextureID = ""
		end
		facePlane = add("Part", group, {
			Name = "PortraitPlane",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
			Size = V(1.09, 1.14, 0.01),
		})
		facePlane:SetAttribute("PartRole", "LocalVisualEffect")
		local surface = add(
			"SurfaceGui",
			facePlane,
			{ CanvasSize = Vector2.new(1024, 1024), LightInfluence = 0, Face = Enum.NormalId.Front }
		)
		add(
			"ImageLabel",
			surface,
			{ BackgroundTransparency = 1, ImageContent = Content.fromObject(image), Size = UDim2.fromScale(1, 1) }
		)
	end
	Art.preload()
	local athlete = add(
		"Highlight",
		group,
		{ Adornee = model, FillColor = magenta, OutlineColor = pink, DepthMode = Enum.HighlightDepthMode.Occluded }
	)
	local orb = add("Highlight", group, {
		Adornee = ball,
		FillColor = sky,
		OutlineColor = white,
		FillTransparency = 0.94,
		DepthMode = Enum.HighlightDepthMode.Occluded,
	})
	local fx = add("Part", group, {
		Name = "BeamAnchor",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		CFrame = base,
		Size = V(0.1, 0.1, 0.1),
	})
	fx:SetAttribute("PartRole", "LocalVisualEffect")
	local source = add("Attachment", fx, {})
	local lamp = add("PointLight", source, { Color = pink, Brightness = 4, Range = 6 })
	local flash = add("BloomEffect", camera, { Threshold = 0.60, Size = 45, Intensity = 1.52 })
	local grade = add("ColorCorrectionEffect", camera, {})
	s.flash = flash
	s.grade = grade
	local gui = add(
		"ScreenGui",
		pg,
		{ Name = "SuperKickFilm", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 2001 }
	)
	s.gui = gui
	local hidden = {}
	local invisible = {}
	local function avoid(item)
		if not item then
			return
		end
		for _, p in item:GetDescendants() do
			if p:IsA("BasePart") then
				invisible[p] = p.LocalTransparencyModifier
			end
		end
	end
	avoid(char)
	avoid(workspace:FindFirstChild("HeldBall"))
	local clientFX = workspace:FindFirstChild("SkippingClientEffects")
	if clientFX then
		avoid(clientFX:FindFirstChild("PetFollowers"))
	end
	local safe = pg:FindFirstChild("SkippingHUD") and pg.SkippingHUD:FindFirstChild("SafeArea")
	local wasVisible = safe and safe.Visible
	local clock, exposure = Lighting.ClockTime, Lighting.ExposureCompensation
	local cf, foc, fov, mode = camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType
	local function conceal(item)
		if item ~= gui and item.Enabled and not item:IsDescendantOf(group) then
			hidden[item] = true
			item.Enabled = false
		end
	end
	s.restore = function()
		for p, alpha in invisible do
			if p.Parent then
				p.LocalTransparencyModifier = alpha
			end
		end
		if safe and safe.Parent then
			safe.Visible = wasVisible
		end
		for q in hidden do
			if q.Parent then
				q.Enabled = true
			end
		end
		Lighting.ClockTime = clock
		Lighting.ExposureCompensation = exposure
		camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType = cf, foc, fov, mode
	end
	for _, item in pg:GetChildren() do
		if item:IsA("ScreenGui") then
			conceal(item)
		end
	end
	for _, item in world:GetDescendants() do
		if item:IsA("BillboardGui") or item:IsA("SurfaceGui") then
			conceal(item)
		end
	end
	local function full(z, col)
		return add("Frame", gui, {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = col,
			BackgroundTransparency = 1,
			ZIndex = z,
		})
	end
	local wash = full(12, white)
	local matte = full(40, Color3.new())
	local counter = {}
	for i = 1, 11 do
		local item = full(60, white)
		item.Position = UDim2.fromScale(0.28 + 0.04 * i, 0)
		item.Size = UDim2.fromScale(0.04, 0.016)
		item.Visible = false
		counter[i] = item
	end
	local lightMap = game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(128, 128) })
	s.lightMap = lightMap
	local rgba = buffer.create(128 * 128 * 4)
	for y = 0, 127 do
		for x = 0, 127 do
			local d = math.sqrt((x - 63.5) ^ 2 + (y - 63.5) ^ 2) / 64
			local a = math.max(0, 1 - d) ^ 3.4
			buffer.writeu32(rgba, 4 * (x + y * 128), 16777215 + math.floor(a * 255) * 16777216)
		end
	end
	lightMap:WritePixelsBuffer(Vector2.zero, Vector2.new(128, 128), rgba)
	local halos = {}
	for i = 1, 13 do
		halos[i] = add("ImageLabel", gui, {
			ImageContent = Content.fromObject(lightMap),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
		})
	end
	local rng = Random.new(771)
	local speed, spots, labels = {}, {}, {}
	for i = 1, 123 do
		local outer = full(4, if i % 3 == 0 then ink else pink)
		outer.AnchorPoint = Vector2.new(0.5, 0.5)
		add("UIGradient", outer, {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.65, 0),
				NumberSequenceKeypoint.new(1, 0.86),
			}),
		})
		speed[i] = { outer, rng:NextNumber(0, 2 * pi), rng:NextNumber(), rng:NextNumber(0.3, 0.96) }
	end
	for i = 1, 10 do
		spots[i] = add(
			"ImageLabel",
			gui,
			{ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9, Visible = false }
		)
	end
	for i = 1, 32 do
		local l = add("TextLabel", gui, {
			Font = Enum.Font.GothamBold,
			Text = ({ "07", "×5", "01", "100", "×", "5", "01", "7" })[i % 8 + 1],
			TextScaled = true,
			TextColor3 = white,
			TextStrokeColor3 = magenta,
			BackgroundTransparency = 1,
			ZIndex = 3,
			AnchorPoint = Vector2.new(0.5, 0.5),
		})
		labels[i] = l
	end
	local beams = {}
	local count = 0
	local function ribbon(a, b, w0, w1, col, opacity, tangent0, tangent1, glare)
		if opacity < 0.015 or w0 + w1 < 0.003 then
			return
		end
		count += 1
		local item = beams[count]
		if not item then
			local aa = add("Attachment", fx, {})
			local bb = add("Attachment", fx, {})
			local strip = add(
				"Beam",
				fx,
				{ Attachment0 = aa, Attachment1 = bb, FaceCamera = true, LightInfluence = 0, Segments = 20 }
			)
			item = { aa, bb, strip }
			beams[count] = item
		end
		local aa, bb, line = item[1], item[2], item[3]
		line.Enabled = true
		local function attach(node, pt, d)
			if not d or d.Magnitude < 0.001 then
				node.WorldCFrame = CF(pt)
				return 0
			end
			local x = d.Unit
			local z = x:Cross(if math.abs(x.Y) > 0.95 then right else up).Unit
			node.WorldCFrame = CFrame.fromMatrix(pt, x, z:Cross(x), z)
			return d.Magnitude
		end
		line.CurveSize0 = attach(aa, a, tangent0)
		line.CurveSize1 = attach(bb, b, tangent1)
		line.Width0, line.Width1 = w0, w1
		line.Color = ColorSequence.new(col)
		line.Transparency = NumberSequence.new(1 - math.clamp(opacity, 0, 1))
		line.LightEmission = if col == ink then 0 else 0.44
		line.Brightness = glare or (if col == ink then 1 else 4)
	end
	local function stroke(a, b, width, col, strength, d, e, solid)
		if solid then
			ribbon(a, b, width * 2.7, 0.024, ink, strength, d, e, 1)
		end
		ribbon(a, b, width * 2, 0.011, col, strength * 0.34, d, e, 5)
		ribbon(a, b, width, 0.01, col, strength, d, e, 3.5)
		ribbon(a, b, width * 0.34, 0.006, white, strength * 0.94, d, e, 5)
	end
	local function arc(center, x, z, rad, angle, length, width, col, alpha, high)
		local b = angle + length
		local function atAngle(a)
			return x * cos(a) + z * sin(a)
		end
		local size = rad * 4 / 3 * math.tan(length * 0.25)
		local p = center + atAngle(angle) * rad
		local q = center + atAngle(b) * rad + up * high
		stroke(
			p,
			q,
			width,
			col,
			alpha,
			atAngle(angle + pi / 2) * size + up * high * 0.28,
			atAngle(b + pi / 2) * size + up * high * 0.28,
			true
		)
	end
	local function bolt(p, q, width, color, t, id, strength)
		local prev = p
		for k = 1, 7 do
			local u = k / 7
			local a = k * 25.8 + id * 22.3 + math.floor(t * 22) * 1.46
			local d = (right * sin(a) + up * cos(2.5 * a) + axis * cos(a)) * 0.34 * sin(pi * u)
			local dest = p:Lerp(q, u) + d
			ribbon(prev, dest, width * (1 - 0.5 * u), width * 0.65, color, strength, nil, nil, 4)
			ribbon(prev, dest, width * 0.34, 0.014, white, strength, nil, nil, 6)
			prev = dest
		end
	end
	local function frame(t, clean)
		for p in invisible do
			if p.Parent then
				p.LocalTransparencyModifier = 1
			end
		end
		if safe and safe.Parent then
			safe.Visible = false
		end
		for _, p in Lighting:GetChildren() do
			if p:IsA("BlurEffect") then
				conceal(p)
			end
		end
		local bitFrame = math.clamp(math.floor(t * 60 + 0.5), 0, 383)
		for i, item in counter do
			item.Visible = s.barcode or false
			item.BackgroundTransparency = 0
			item.BackgroundColor3 = if i == 1 or (i < 11 and bit32.extract(bitFrame, i - 2) == 1)
				then C(255, 255, 255)
				else C(0, 0, 0)
		end
		local dt = t - 3.65
		local fly = math.max(0, dt - 0.058)
		local z = if fly < 0.52 then fly * 13 + fly * fly * 30 else 14.872 + 44.2 * (fly - 0.52)
		local bp = start + axis * z + up * (0.41 * z - 0.00285 * z * z)
		local tangent = (axis + up * (0.41 - 0.0057 * z)).Unit
		local normal = right:Cross(tangent)
		if normal.Y < 0 then
			normal = -normal
		end
		ball:PivotTo(CF(bp) * CFrame.fromAxisAngle(-right, fly * 17.1) * CFrame.Angles(0.08, fly * 1.86, 0.24))
		set(t)
		if facePlane then
			facePlane.CFrame = head.CFrame * CF(0, -0.038, -0.618)
		end
		camera.CameraType = Enum.CameraType.Scriptable
		local eye, target, fovNow, roll
		local focus = head.Position
		local portrait = t >= 2.08 and t < 2.55
		local function orbit(center, a, d, h)
			return center + axis * (cos(a) * d) + right * (sin(a) * d) + up * h
		end
		if clean then
			target = at(0.15, 2.52, 0.38)
			eye = orbit(target, 1.35, 9.3, -1.34)
			fovNow = 42
			roll = 0
		elseif t < 0.69 then
			local u = ease(-0.04, 0.81, t)
			target = at(0.07, 2.49 + u * 1.15, 0.22)
			eye = orbit(target, 3.54 - u * 0.84, 12 - 6.57 * u, -1.6 + 0.88 * u)
			fovNow = 39 - 6 * u
			roll = -6 - 6 * u
		elseif t < 1.23 then
			local u = ease(0.69, 1.26, t)
			target = start - axis * 0.54 + up * 0.26 - right * 0.12
			eye = orbit(target, 0.79 - u * 0.32, 4.92 - 0.93 * u, -0.21 + 0.53 * u)
			fovNow = 35 - 3 * u
			roll = 7 - 12 * u
		elseif t < 2.08 then
			local u = ease(1.17, 2.125, t)
			target = at(0.06, 2.69, 0.06):Lerp(focus - up * 0.56, u)
			eye = orbit(target, 2.09 - 1.92 * u, 9.6 - 5.8 * u, -1.97 + u * 1.55)
			fovNow = 42 - 6 * u
			roll = -12 + 20 * u
		elseif portrait then
			local u = ease(2.07, 2.61, t)
			target = focus + head.CFrame.LookVector * 0.3
			eye = head.CFrame * V(0.28 - 0.49 * u, 0.02, -2.94 + 0.49 * u)
			fovNow = 36 - 4 * u
			roll = 12 - u * 19
		elseif t < 3.29 then
			local u = ease(2.55, 3.38, t)
			target = at(-0.52, 2.56, 0.18)
			eye = orbit(target, 0.59 + 0.89 * u, 9.32 - 1.68 * u, 1.12 - 2.85 * u)
			fovNow = 41 + 6 * u
			roll = 9 - 19 * u
		elseif t < 3.75 then
			local u = ease(3.29, 3.68, t)
			target = start - axis * (1.27 - 0.88 * u) + up * (0.48 - 0.42 * u)
			eye = orbit(target, 1.35 + 0.2 * u, 5.53 - 2.12 * u, -0.34 + 0.21 * u)
			fovNow = 38 - 7 * u
			roll = -10 + 6 * u
		elseif t < 4.24 then
			local u = ease(3.75, 4.29, t)
			target = at(0, 2.56, 1.05 + 5.88 * u)
			eye = orbit(target, 1.44 + 0.44 * u, 8.36 + 9.56 * u, -1.14 + 0.88 * u)
			fovNow = 47 + 6 * u
			roll = -12 + 23 * u
		elseif t < 5.34 then
			local u = ease(4.24, 5.34, t)
			target = bp
			eye = bp - tangent * (5 - 2.47 * sin(u * pi)) + right * (3.25 - 3.54 * u) + normal * 0.39
			fovNow = 48 - 8 * sin(u * pi)
			roll = 23 - 53 * u
		else
			local u = ease(5.34, 6.43, t)
			target = bp + tangent * (0.43 + 2.6 * u)
			eye = bp - tangent * (4.88 + 3.45 * u) + right * (1.5 - u * 1.42) + normal * (0.48 + 2.3 * u)
			fovNow = 46 + 6 * u
			roll = -17 + 17 * u
		end
		local charge = ease(-0.12, 0.33, t) * ease(3.63, 3.36, t)
		local rush = ease(3.655, 3.75, t) * ease(6.37, 5.23, t)
		local slam = pulse(t, 3.728, 0.205)
		local beat = 0
		for _, k in { 0.19, 0.69, 1, 1.25, 1.61, 2.10, 2.58, 2.96, 3.32, 3.74, 4.235, 4.84, 5.34 } do
			beat += pulse(t, k, 0.142)
		end
		if clean then
			beat = 0
			slam = 0
			rush = 0
			charge = 0
		end
		local shake = beat * 0.035 + slam * 0.077
		local jitter = (right * sin(t * 111) + up * cos(t * 165)) * shake
		camera.CFrame = CFrame.lookAt(eye, target + jitter)
			* CFrame.Angles(0, 0, math.rad(roll + beat * 1.6 * sin(87 * t)))
		camera.Focus = CF(target)
		camera.FieldOfView = fovNow + beat * 4 + slam * 6
		local x, ycam = camera.CFrame.RightVector, camera.CFrame.UpVector
		local forward = camera.CFrame.LookVector
		local window = camera.ViewportSize
		local function screen(worldPoint)
			local projected = camera:WorldToViewportPoint(worldPoint)
			return Vector2.new(projected.X, projected.Y)
		end
		local pinkPhase = ease(0.55, 0.92, t) * ease(3.82, 3.65, t)
		local color = sky:Lerp(magenta, pinkPhase)
		local other = blue:Lerp(pink, pinkPhase)
		local night = ease(5.57, 5.25, t)
		local wind = 0.68 + 0.32 * sin(t * 17.7) ^ 2
		local freeze = dt > 0.013 and dt < 0.055
		Lighting.ClockTime = if clean then clock else clock + (1 - clock) * night
		Lighting.ExposureCompensation = if clean then exposure else exposure - 0.72 * night
		flash.Enabled = not clean
		grade.Enabled = not clean
		flash.Intensity = 0.9 + charge * 0.76 + beat * 0.4 + slam * 0.61
		grade.TintColor = C(255, 255, 255):Lerp(C(162, 185, 255):Lerp(C(255, 161, 205), pinkPhase), night * 0.42)
		grade.Contrast = if freeze then 1.65 else 0.12 * night + 0.04
		grade.Saturation = if freeze then -1 else 0.27
		grade.Brightness = if freeze then 0.08 else 0.024 + slam * 0.17
		source.WorldPosition = if dt > 0 then bp + normal * 0.38 else at(1.37, 3, 0.97)
		lamp.Color = if portrait then C(255, 220, 217) else color:Lerp(white, 0.13)
		lamp.Brightness = if clean then 0 elseif portrait then 2.4 else 0.6 + 2.42 * wind + beat * 0.88
		athlete.Enabled = not clean
		athlete.OutlineColor = color
		athlete.FillTransparency = if portrait then 1 else 0.982 - charge * 0.089
		athlete.OutlineTransparency = 0.31 - 0.26 * charge
		orb.Enabled = not clean
		orb.OutlineColor = color
		count = 0
		gui.Enabled = not clean
		if not clean and t >= 3.29 and dt < 0.014 then
			local heat = ease(3.28, 3.54, t) * (0.76 + 0.24 * wind)
			local heel = foot.Position
			local contact = hit + up * 0.17 - forward * 0.59
			for i = 1, 13 do
				local a = i * 2.39 + t * 14.8
				local perp = right * cos(a) + up * sin(a)
				local tip = heel + perp * 0.32 + axis * 0.19
				local c = if i % 3 == 0 then white else color
				ribbon(
					tip,
					tip - axis * (0.77 + i * 0.184) + perp * 0.55,
					0.061 + i % 3 * 0.033,
					0.003,
					c,
					heat * 0.76,
					perp * 0.27,
					-axis * 0.81,
					7
				)
			end
			for i = 1, 5 do
				arc(
					heel + axis * (i * 0.063 - 0.12),
					up,
					right,
					0.35 + i * 0.031,
					t * 21 + 2.4 * i,
					2.77,
					0.039,
					color,
					heat,
					0.08
				)
			end
			for i = 1, 19 do
				local a = i * 2.39 + t * 2.1
				local ray = x * cos(a) + ycam * sin(a)
				local fraction = (t * 4.43 + i * 0.31) % 1
				local anchor = contact + ray * (0.37 + fraction * 1.65)
				ribbon(
					anchor,
					anchor + ray * (0.11 + 0.45 * fraction),
					0.018,
					0.002,
					if i % 2 == 0 then white else color,
					heat * 0.77,
					nil,
					nil,
					6
				)
			end
			if dt >= 0 then
				for i = 1, 25 do
					local a = i * 2.39
					local ray = x * cos(a) + ycam * sin(a)
					local size = if i % 7 == 0 then 1.6 else 0.17 + 0.073 * (i % 9)
					ribbon(
						contact,
						contact + ray * size,
						0.03 + (i % 4) * 0.022,
						0.001,
						if i % 2 == 0 then white else sky,
						1,
						nil,
						nil,
						10
					)
				end
			end
		end
		if not clean and t < 3.65 then
			local coil = charge * (0.48 + 0.52 * ease(0.08, 1.4, t))
			local body = at(0, 2.01, 0)
			local sole = foot.Position
			if portrait then
				body = focus + forward * 4.85
			end
			for i = 1, 13 do
				local wave = (t * 1.71 + i * 0.29) % 1
				arc(
					at(0, 0.05 + 0.25 * wave, 0),
					right,
					axis,
					0.61 + wave * 4.44,
					2.39 * i + t * 6,
					2.54,
					0.041 + 0.047 * wind,
					if i % 3 == 0 then white else color,
					charge * (1 - wave ^ 0.72),
					0.04
				)
			end
			for i = 1, 15 do
				local q = (i * 0.279 + t * 0.95) % 1
				local theta = i * 2.39 + t * (3.26 + i % 4)
				local rad = 1.84 + q * 1.71
				local h = 0.11 + q * 3.94
				local center = at(0, h, 0)
				if portrait then
					center += forward * 4.5
				end
				if t > 1.64 then
					center += forward * (3.94 * ease(1.64, 2.03, t))
				end
				if t < 0.69 then
					center += forward * 3.72
				end
				local vert = up * (0.67 * sin(i * 1.73))
				local width = (0.048 + 0.16 * (i % 4 == 0 and 1 or 0)) * (0.36 + 0.73 * wind)
				arc(
					center,
					right + vert,
					axis,
					rad,
					theta,
					2.95,
					width,
					if i % 3 == 0 then other else color,
					coil,
					1.04
				)
			end
			for i = 1, 15 do
				local a = i * 2.4 + t * 3.1
				local wave = (i * 0.164 + t * 1.95) % 1
				local dir = right * cos(a) + axis * sin(a)
				local p = pos + dir * 1.3 + forward * (if portrait then 7.4 elseif t > 2.55 then 3.86 else 1.86)
				local q = p + dir * (1.73 + wave) + up * (2.9 + wave * 4)
				bolt(p, q, 0.064 + wind * 0.052, color, t, i, charge * (1 - wave * 0.82))
			end
			for i = 1, 14 do
				local w = (i * 0.213 + t * 1.23) % 1
				local mid = body + forward * 3.66 + up * (w * 8 - 3.17)
				if t < 0.69 then
					mid += up * 0.98
				end
				local dir = x + up * (0.34 * sin(i * 0.88))
				stroke(
					mid - dir * 8,
					mid + dir * 9,
					0.035 + 0.13 * (1 - w),
					color,
					charge * wind,
					dir * 6 + up * sin(t * 8 + i),
					dir * 7 - up * cos(t * 10 + i),
					true
				)
			end
			for i = 1, 17 do
				local w = (i * 0.279 + t * 2.17) % 1
				local a = i * 2.51 + t * 4.29
				local dir = right * cos(a) + axis * sin(a)
				local edge = pos
					+ dir * (1.4 + w * 1.3)
					+ forward * (if portrait then 7.4 elseif t > 2.55 then 4.12 else 2.75)
				local apex = edge + up * (1.35 + 4.4 * w) + dir * 1.65
				stroke(
					edge,
					apex,
					0.13 + 0.24 * (1 - w),
					color,
					charge * wind,
					up * 2 - dir * 0.47,
					up * 1.71 + dir * 1.45,
					true
				)
			end
			for i = 1, 6 do
				local a = i * 1.039 + 11 * t
				local r = right * cos(a) + up * sin(a)
				stroke(
					sole + r * 0.24,
					sole - axis * (1.43 + i * 0.28) + r * 1.44,
					0.084,
					color,
					charge,
					r * 1.2,
					-axis * 1.2,
					false
				)
			end
		elseif not clean then
			local age = math.max(0.001, dt)
			local power = ease(0.011, 0.068, age) * ease(0.66, 0.16, age)
			for i = 1, 36 do
				local a = i * 2.393 + t * 0.18
				local ray = x * cos(a) + ycam * sin(a)
				local offset = (0.08 + age * 7)
				local col = if i % 3 == 0 then ink elseif i % 2 == 0 then sky else white
				ribbon(
					hit + ray * offset - forward * 0.27,
					hit + ray * (offset + 1.51 + (i % 7) * 0.98) + forward * 1.15,
					0.016 + i % 6 * 0.026,
					0.002,
					col,
					if freeze then 1 else power,
					nil,
					nil,
					6
				)
			end
			for i = 1, 9 do
				local theta = i * 2.417 + t * 0.8
				local dir = x * cos(theta) + ycam * sin(theta)
				bolt(
					hit + dir * age * 6,
					hit + dir * (1.26 + math.min(age * 21, 6.6)),
					0.08,
					if i % 2 == 0 then sky else pink,
					t,
					i,
					power
				)
			end
			for i = 1, 24 do
				local a = i * 2.39 + t * 0.32
				local d = up * sin(a) + right * cos(a)
				local tip = hit + d * (0.29 + math.min(age * 32, 7.88)) + axis * sin(i * 4.57) * 4.41
				stroke(
					hit + d * 0.25,
					tip,
					0.11 + (i % 5) * 0.045,
					if i % 3 == 0 then sky else magenta,
					power,
					d * 3.5 + axis * 0.46,
					d * 2.14 - axis * 1.5,
					true
				)
			end
			for i = 1, 10 do
				arc(
					hit + axis * (age - 1) * 0.32,
					up,
					right,
					0.43 + age * (7.6 + i * 0.76),
					i * 2.4 + age * 7.7,
					2.9,
					0.13,
					if i % 2 == 0 then sky else pink,
					power,
					0
				)
			end
			for i = 1, 16 do
				local a = i * 2.4 + t * 5.2
				local d = normal * cos(a) + right * sin(a)
				local L = math.min(z * 0.83, 12 + i * 0.54)
				if L > 0.075 then
					if t >= 4.24 and t < 5.34 then
						local dir = x * cos(a) + ycam * sin(a)
						local turn = ycam * cos(a) - x * sin(a)
						stroke(
							bp + dir * 0.39 + forward * 0.06,
							bp + dir * 4.48 + forward * 2.34 + turn * 4.2,
							0.085 + (i % 3) * 0.035,
							if i % 4 == 0 then blue else sky,
							0.83,
							dir * 2.22,
							turn * 4,
							true
						)
					else
						local from = bp - d * 0.28 - tangent * 0.29
						local spread = 0.45 + 1.3 * ease(0.12, 0.6, age)
						stroke(
							from,
							bp - tangent * L + d * spread,
							0.09 + 0.052 * (i % 4),
							if i % 5 == 0 then pink else sky,
							0.95,
							d * spread - tangent * L * 0.27,
							d * spread - tangent * L * 0.36,
							true
						)
					end
				end
			end
			if t >= 4.24 then
				for i = 1, 43 do
					local theta = i * 2.399
					local q = (t * 2.53 + i * 0.347) % 1
					local d = x * cos(theta) + ycam * sin(theta)
					local p = bp + d * (2.21 + i % 4 * 0.59) + forward * (17 - 21 * q)
					ribbon(
						p,
						p + forward * 13,
						0.05 + q * 0.17,
						0,
						if i % 4 == 0 then white else sky,
						rush * 0.74,
						nil,
						nil,
						4
					)
				end
				for i = 1, 14 do
					local q = (t * 1.65 + i * 0.28) % 1
					arc(
						bp + forward * (12 - 14 * q),
						x,
						ycam,
						2.34 + q * 1.3,
						t * 9 + i * 2.3,
						2.72,
						0.092,
						if i % 3 == 0 then blue else sky,
						rush,
						0.53
					)
				end
			end
		end
		for i = count + 1, #beams do
			beams[i][3].Enabled = false
		end
		local point =
			screen(if t < 0.69 or (t >= 1.23 and t < 3.29) then (focus + pos) * 0.5 elseif dt < 0.071 then hit else bp)
		if portrait then
			point = window * 0.5
		end
		if point.X < 0 or point.X > window.X or point.Y < 0 or point.Y > window.Y then
			point = window * 0.5
		end
		local speedPower = math.clamp(0.58 * charge + 0.87 * rush + beat * 0.4 + slam * 0.94, 0, 1)
		for i, entry in speed do
			local f, theta, k, len = table.unpack(entry)
			local a = theta + 0.055 * sin(t * 4.4 + i)
			local u = (k + t * (2 + i % 4 * 0.67)) % 1
			local vec = Vector2.new(cos(a), sin(a))
			local stretch = window.Y * len * (0.35 + 0.55 * u) * (0.41 + 0.59 * speedPower)
			local mid = point + vec * (window.Y * (0.166 + 0.68 * u) + stretch * 0.5)
			f.Size = UDim2.fromOffset(stretch, 0.66 + i % 5 * 0.79)
			f.Position = UDim2.fromOffset(mid.X, mid.Y)
			f.Rotation = math.deg(a)
			f.BackgroundColor3 = if freeze then ink elseif i % 4 == 0 then ink elseif i % 3 == 0 then white else color
			f.BackgroundTransparency = 1 - (if freeze then 1 else speedPower) * math.min(1, 0.32 + sin(u * pi) * 0.61)
		end
		local labelsPower = ease(0.77, 1.31, t) * ease(3.35, 2.81, t)
		for i, lab in labels do
			local a = i * 2.39 + t * 3.4
			local u = (i * 0.123 + t * 0.59) % 1
			local offset = Vector2.new(cos(a), sin(a)) * (0.21 + u * 0.44) * window.Y
			local center = window * 0.5 + offset
			local opacity = labelsPower
				* math.sin(pi * u) ^ 1.55
				* math.clamp((offset.Magnitude / window.Y - 0.21) * 6, 0, 1)
			lab.Visible = opacity > 0.01
			lab.Position = UDim2.fromOffset(center.X, center.Y)
			lab.Size = UDim2.fromOffset(70 + u * 47, 13 + u * 28)
			lab.Rotation = math.deg(a) + 90
			lab.TextTransparency = 1 - opacity * 0.9
			lab.TextStrokeTransparency = 1 - opacity
		end
		for i, h in halos do
			local a = i * 2.396 + t * 3.71
			local u = (i * 0.178 + t * 0.82) % 1
			local p = point + Vector2.new(cos(a), sin(a)) * window.Y * (0.31 + u * 0.36)
			local r = window.Y * (0.99 + 0.49 * u)
			local strength = (0.34 + 0.48 * sin(t * 16.1 + i) ^ 2) * math.max(charge, rush)
			if i == 1 then
				strength = math.min(1, slam * 1.88 + beat * 0.4)
				r = window.Y * 2.53
				p = point
			end
			if portrait and i <= 2 then
				p = screen(head.CFrame * V((if i == 1 then -0.173 else 0.173), 0.059, -0.633))
				r = window.Y * 0.48
				strength = 0.77 * wind
			end
			h.ImageColor3 = if portrait and i <= 2 then C(255, 24, 44) elseif i == 1 then white else color
			h.Size = UDim2.fromOffset(r, r)
			h.Position = UDim2.fromOffset(p.X, p.Y)
			h.ImageTransparency = 1 - strength
		end
		for i, slot in spots do
			slot.Visible = Art.spark ~= nil
			if Art.spark then
				slot.ImageContent = Art.spark
				local p = point
				local r = window.Y * 0.86
				local power = if i < 3 then math.min(1, slam + beat * 0.44) else 0
				if i >= 3 then
					local a = i * 2.4 + t * 3.13
					p = window * 0.5 + Vector2.new(cos(a) * 0.59, sin(a) * 0.41) * window.Y
					power = (0.08 + 0.76 * sin(14 * t + i * 3.34) ^ 6) * charge
					r = window.Y * (0.067 + 0.096 * wind)
				end
				if portrait and i <= 2 then
					p = screen(head.CFrame * V((if i == 1 then -0.173 else 0.173), 0.059, -0.633))
					power = 0.97 * wind
					r = window.Y * 0.31
				end
				slot.ImageColor3 = if portrait then C(255, 73, 109) elseif i % 2 == 0 then color else white
				slot.ImageTransparency = 1 - math.min(1, power)
				slot.Size = UDim2.fromOffset(r * 1.52, r * 0.83)
				slot.Position = UDim2.fromOffset(p.X, p.Y)
				slot.Rotation = if i < 3 then -8 else i * 14 + t * 26
			end
		end
		wash.BackgroundColor3 = if freeze then ink else white
		wash.BackgroundTransparency = 1
			- math.min(0.81, pulse(t, 3.719, 0.071) * 0.68 + beat * 0.115 + pulse(t, 5.344, 0.1) * 0.43)
		matte.BackgroundTransparency = ease(6.41, 6.18, t)
		s.age = t
		s.count = count
		s.gap = ((foot.CFrame:PointToObjectSpace(bp):Abs() - foot.Size * 0.5):Max(Vector3.zero)).Magnitude - radius
		s.last = os.clock()
	end
	s.frame = frame
	s.ball = tostring(start)
	s.rig = tostring(model.Humanoid.RigType)
	s.viewport = tostring(camera.ViewportSize)
end
local live
function Reel.stop()
	local s = live
	if not s then
		return
	end
	live = nil
	RunService:UnbindFromRenderStep("StudioSuperReel")
	if s.restore then
		s.restore()
	end
	for _, key in { "gui", "group", "flash", "grade", "image", "lightMap" } do
		if s[key] then
			s[key]:Destroy()
		end
	end
end
function Reel.seek(t, clean)
	if not live then
		live = {}
		local ok, reason = xpcall(setup, debug.traceback, live)
		if not ok then
			Reel.stop()
			error(reason)
		end
	end
	local s = live
	s.play = nil
	s.barcode = false
	s.t = t
	s.clean = clean
	s.started = os.clock()
	RunService:UnbindFromRenderStep("StudioSuperReel")
	RunService:BindToRenderStep("StudioSuperReel", Enum.RenderPriority.Last.Value - 2, function()
		if live ~= s then
			return
		end
		local now = os.clock()
		if not player.Character or now - s.started > 125 then
			Reel.stop()
			return
		end
		local u = if s.play then (now - s.play) * s.rate else s.t
		if s.barcode then
			u = (s.first + math.max(0, math.floor(u * 60))) / 60
			if u > s.finish / 60 then
				s.barcode = false
				s.play = nil
				s.t = s.finish / 60
				u = s.t
			end
		end
		if u > 6.48 then
			Reel.stop()
			return
		end
		local ok, err = xpcall(s.frame, debug.traceback, math.clamp(u, 0, 6.4), s.clean)
		if not ok then
			Reel.problem = err
			Reel.stop()
			warn(err)
		end
	end)
	return Reel.info()
end
function Reel.record(first, last, ratio)
	Reel.seek(first / 60, false)
	live.first = first
	live.finish = last
	live.barcode = true
	live.play = os.clock() + 0.47
	live.rate = ratio or 0.16
	return Reel.info()
end
function Reel.info()
	local s = live
	return if s
		then {
			t = s.age,
			beams = s.count,
			rig = s.rig,
			point = s.ball,
			view = s.viewport,
			portrait = s.image ~= nil,
			gap = s.gap,
		}
		else Reel.problem or "idle"
end
function Reel.play(rate, delay)
	Reel.seek(0, false)
	live.rate = rate or 1
	live.play = os.clock() + (delay or 0.25)
	return Reel.info()
end
return Reel
