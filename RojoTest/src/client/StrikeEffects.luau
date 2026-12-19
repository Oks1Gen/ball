--!strict
local Shapes = require(script.Parent.BallEffectShapes)
local Style = require(game.ReplicatedStorage.Shared.Core.StrikeStyle)
local Debris = game:GetService("Debris")
local Tween = game:GetService("TweenService")
local rgb = Color3.fromRGB
local white = rgb(255, 255, 255)
local ice = rgb(72, 218, 255)
local fire = rgb(255, 92, 18)
local violet = rgb(171, 79, 255)
local gold = rgb(255, 202, 36)
local colors: { [string]: Color3 } =
	{ Wind = rgb(96, 255, 201), Frost = ice, Flame = fire, Storm = violet, Cosmic = rgb(255, 89, 222) }
local tiers = { ice, fire, violet, gold }
local Trio = require(script.Parent.Controllers.TrioAura)
local FX = {}
local function group(name: string, time: number)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = workspace
	Debris:AddItem(folder, time)
	return folder
end
local function shape(parent: Instance, name: string, color: Color3, size: Vector3)
	local p = Shapes.part(parent, name, color)
	p.Material = Enum.Material.Neon
	p.Size = size
	return p
end
local function sparks(host: BasePart, color: Color3, count: number)
	local emit = Instance.new("ParticleEmitter")
	emit.Rate = 0
	emit.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emit.Color = ColorSequence.new(white, color)
	emit.LightEmission = 0.85
	emit.Lifetime = NumberRange.new(0.2, 0.52)
	emit.Size = NumberSequence.new(0.68, 0)
	emit.Speed = NumberRange.new(6, 17)
	emit.SpreadAngle = Vector2.new(78, 78)
	emit.Acceleration = Vector3.new(0, -24, 0)
	emit.Parent = host
	emit:Emit(count)
end
local function burst(parent: Instance, point: Vector3, color: Color3, size: number)
	local p = shape(parent, "ContactFlash", color, Vector3.one * 0.36)
	p.Shape = Enum.PartType.Ball
	p.Position = point
	p.Transparency = 0.23
	sparks(p, color, math.ceil(size * 6))
	Tween:Create(p, TweenInfo.new(0.24), { Size = Vector3.one * size, Transparency = 1 }):Play()
end
local function callout(count: number, tint: Color3)
	local gui = Instance.new("ScreenGui")
	gui.Name = "StrikeCombo"
	gui.DisplayOrder = 14
	gui.ResetOnSpawn = false
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.28)
	label.Size = UDim2.fromOffset(390, 52)
	label.Font = Enum.Font.GothamBlack
	label.Text = if count >= 10 then "SUPER STRIKE!" else "PERFECT!"
	label.TextColor3 = tint
	label.TextSize = 42
	label.Rotation = -5
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = rgb(18, 14, 42)
	stroke.Parent = label
	local shade = label:Clone()
	shade.Rotation = 0
	shade.TextColor3 = rgb(39, 23, 71)
	shade.Position = UDim2.new(0.5, 0, 0.5, 5)
	shade.ZIndex = 1
	shade.Parent = label
	label.ZIndex = 2
	local scale = Instance.new("UIScale")
	scale.Scale = 0.35
	scale.Parent = label
	if count > 1 then
		local sub = Instance.new("TextLabel")
		sub.Name = "ComboCount"
		sub.Size = UDim2.fromOffset(250, 30)
		sub.Position = UDim2.fromOffset(70, 53)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamBlack
		sub.Text = "COMBO  ×" .. count
		sub.TextSize = 22
		sub.TextColor3 = white
		stroke:Clone().Parent = sub
		sub.Parent = label
	end
	label.Parent = gui
	gui.Parent = game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	Tween:Create(scale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(0.79, function()
		if scale.Parent then
			Tween:Create(scale, TweenInfo.new(0.17, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.01 })
				:Play()
		end
	end)
	Debris:AddItem(gui, 1)
end
local function ribbon(root: BasePart, tint: Color3, width: number, life: number)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position = Vector3.yAxis * width
	b.Position = -a.Position
	a.Parent = root
	b.Parent = root
	local trail = Instance.new("Trail")
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.FaceCamera = true
	trail.Color = ColorSequence.new(tint, tint:Lerp(white, 0.4))
	trail.LightEmission = 0.32
	trail.Transparency = NumberSequence.new(0.46, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Lifetime = life
	trail.MaxLength = 14
	trail.Parent = root
end
-- Four cubic arcs per orbit, attached once in the ball's flight frame.
local function path(host: Part, index: number, wind: boolean, tint: Color3)
	local tilt = CFrame.Angles(0, 0, index * 1.05)
	local previous: Attachment? = nil
	local tangent = Vector3.zero
	for i = 0, 4 do
		local a = i * math.pi / 2
		local c, s = math.cos(a), math.sin(a)
		local p = if wind then Vector3.new(0.69 * c, 0.69 * s, i * 0.83) else Vector3.new(c * 0.96, s * 0.56, s * 0.6)
		local derivative = if wind
			then Vector3.new(-0.69 * s, 0.69 * c, 0.53)
			else Vector3.new(-0.96 * s, 0.56 * c, 0.6 * c)
		local node = Instance.new("Attachment")
		node.CFrame = tilt * CFrame.fromMatrix(p, derivative.Unit, Vector3.new(-derivative.Y, derivative.X, 0).Unit)
		node.Parent = host
		if previous then
			local b = Instance.new("Beam")
			b.Attachment0 = previous
			b.Attachment1 = node
			b.CurveSize0 = tangent.Magnitude * 0.5523
			b.CurveSize1 = derivative.Magnitude * 0.5523
			b.Width0 = if wind then 0.085 - 0.017 * (i - 1) else 0.032
			b.Width1 = if wind then 0.085 - 0.017 * i else 0.032
			b.Segments = 8
			b.FaceCamera = true
			b.LightEmission = 0.38
			b.Color = ColorSequence.new(tint, white)
			b.Transparency = NumberSequence.new(0.2, if wind then 0.52 else 0.2)
			b.Parent = host
		end
		previous = node
		tangent = derivative
	end
end
function FX.new(info: any, owner: boolean)
	local combo = info.combo or 0
	local tier = Style.tier(combo)
	local perfect = (info.perfectCount or 0) > 0
	local element = info.element
	local charged = info.trio == true and element ~= nil
	local ring: any = nil
	local pulseAt = -math.huge
	local flightTime = 0
	local tint = colors[element] or tiers[tier] or ice
	local accent = tiers[tier] or tint
	local power = math.clamp(info.feedback and info.feedback.intensity or 0.5, 0, 1)
	local band = if power > 0.8 then gold elseif power > 0.45 then ice else white
	local root: Part? = nil
	local orbit: { Part } = {}
	local bolts: { Part } = {}
	local hit, barrier = false, false
	local glow: Part? = nil
	local function stop()
		if ring then
			ring.destroy()
			ring = nil
		end
		if glow then
			glow:Destroy()
			glow = nil
		end
		if root then
			root:Destroy()
			root = nil
			table.clear(orbit)
			table.clear(bolts)
		end
	end
	local function build()
		local host = shape(workspace, "StrikeWake", tint, Vector3.one * 0.1)
		host.Transparency = 1
		host:SetAttribute("PartRole", "Flight effect origin")
		ribbon(host, colors[element] or band, 0.13 + 0.21 * power, 0.13 + 0.12 * power)
		if tier > 0 then
			ribbon(host, accent, 0.37, 0.1)
		end
		if element == "Flame" or tier == 2 or tier == 4 then
			local plume = Instance.new("ParticleEmitter")
			plume.Texture = "rbxasset://textures/particles/fire_main.dds"
			plume.Color = ColorSequence.new(gold, if tier == 4 then gold else fire)
			plume.LightEmission = 0.75
			plume.LockedToPart = true
			plume.EmissionDirection = Enum.NormalId.Back
			plume.Speed = NumberRange.new(8, 19)
			plume.Lifetime = NumberRange.new(0.1, 0.24)
			plume.Rate = 58
			plume.Size = NumberSequence.new(1.35, 0)
			plume.Parent = host
		end
		if element == "Storm" or tier == 3 then
			for i = 1, 10 do
				bolts[i] = shape(host, "Arc", if i % 2 == 0 then white else violet, Vector3.one * 0.07)
			end
		end
		local count = if element == "Frost" then 6 elseif element == "Cosmic" or element == "Wind" then 3 else 0
		for i = 1, count do
			local dot = shape(host, "Satellite", if i % 2 == 0 then tint else white, Vector3.one * 0.14)
			dot.Shape = Enum.PartType.Ball
			if element == "Frost" then
				dot.Transparency = 1
				dot:SetAttribute("PartRole", "Snowflake anchor")
				local gui = Instance.new("BillboardGui")
				gui.Size = UDim2.fromOffset(19, 19)
				gui.LightInfluence = 0
				gui.Parent = dot
				local snow = Instance.new("TextLabel")
				snow.BackgroundTransparency = 1
				snow.Size = UDim2.fromScale(1, 1)
				snow.Text = "❄"
				snow.TextSize = 17
				snow.TextColor3 = white
				snow.TextStrokeColor3 = ice
				snow.TextStrokeTransparency = 0.2
				snow.Parent = gui
			else
				path(host, i, element == "Wind", if i == 1 then ice else tint)
				ribbon(dot, if i == 1 then ice else tint, 0.055, 0.1)
			end
			orbit[i] = dot
		end
		if charged then
			ring = Trio.mount(host, element, CFrame.identity, if info.world == 2 then 1.53 else 1.29, true)
		end
		root = host
		return host
	end
	local function update(pos: Vector3, dir: Vector3, age: number, contact: number, enabled: boolean)
		if not enabled then
			stop()
			return
		end
		if (tier > 0 or charged) and contact < 0 then
			local aura = glow or shape(workspace, "ComboCharge", if charged then tint else accent, Vector3.one)
			glow = aura
			aura.Shape = Enum.PartType.Ball
			aura.Position = pos
			aura.Size = Vector3.one * (1.15 + 0.14 * tier + 0.11 * math.sin(18 * age))
			aura.Transparency = 0.69 + 0.11 * math.sin(18 * age)
		elseif glow then
			glow:Destroy()
			glow = nil
		end
		if not hit and contact >= 0 then
			hit = true
			if (perfect or charged) and contact < 0.24 then
				local folder = group("PerfectContact", 0.65)
				burst(folder, pos, accent, 2.7 + tier * 0.35)
				Shapes.ring(
					folder,
					Vector3.new(pos.X, (info.groundY or pos.Y - 0.4) + 0.09, pos.Z),
					Vector3.yAxis,
					accent,
					4 + tier * 0.6
				)
				if owner and perfect then
					callout(combo, if tier == 0 then gold else accent)
				end
			end
		end
		if age < 0 then
			return
		end
		local host = root or build()
		local frame = CFrame.lookAt(pos, pos + dir)
		if element == "Wind" then
			frame *= CFrame.Angles(0, 0, age * 6)
		end
		host.CFrame = frame
		if ring then
			flightTime = age
			ring.update(true, age, math.exp(-8 * (age - math.max(0, pulseAt))))
		end
		if not barrier and age > 0.15 then
			barrier = true
			if owner and age < 0.42 and (perfect or power > 0.55) then
				local folder = group("SoundBarrier", 0.56)
				Shapes.ring(folder, pos, dir, white, 3.8)
				Shapes.ring(folder, pos - dir * 0.65, dir, tint, 2.8)
			end
		end
		for i, dot in orbit do
			local a = age * 10 + i * 2 * math.pi / #orbit
			local c, s = math.cos(a), math.sin(a)
			if element == "Cosmic" then
				dot.CFrame = frame * CFrame.Angles(0, 0, i * 1.05) * CFrame.new(c * 0.96, s * 0.56, s * 0.6)
			elseif element == "Wind" then
				dot.CFrame = frame * CFrame.new(c * 0.72, s * 0.72, 0.3 + i * 0.18)
			else
				local u = (age * 1.9 + i / 6) % 1
				dot.CFrame = frame * CFrame.new(c * (0.6 + u), s * 0.75 - u * 0.5, u * 4)
			end
		end
		local last = pos
		for i, arc in bolts do
			local j = (i - 1) % 5 + 1
			if j == 1 then
				last = pos
			end
			local a = math.floor(age * 21) * 1.77 + (if i > 5 then math.pi else 0) + 0.41 * j
			local r = if j % 2 == 1 then 0.78 else 1.16
			local point = frame * Vector3.new(r * math.cos(a), r * math.sin(a), j * 0.64)
			arc.Size = Vector3.new(0.077, 0.077, (point - last).Magnitude)
			arc.CFrame = CFrame.lookAt(last:Lerp(point, 0.5), point)
			last = point
		end
	end
	local function bounce(p: Vector3, n: Vector3, final: boolean, color: Color3)
		pulseAt = flightTime
		local folder = group("PitchImpact", 1.14)
		burst(folder, p + n * 0.22, tint, if final then 4.1 else 1.5)
		Shapes.ring(
			folder,
			p + n * 0.08,
			n,
			tint,
			if final then (if charged then 7 else 5.2) elseif charged then 3.4 else 2.2
		)
		if not final then
			return
		end
		local base = CFrame.lookAt(p, p + n)
		local disk = shape(folder, "Crater", color:Lerp(Color3.new(), 0.57), Vector3.new(0.045, 3.8, 3.8))
		disk.Material = Enum.Material.SmoothPlastic
		disk.Shape = Enum.PartType.Cylinder
		disk.CFrame = base * CFrame.new(0, 0, -0.035) * CFrame.Angles(0, math.pi / 2, 0)
		Tween:Create(
			disk,
			TweenInfo.new(0.48, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.37),
			{ Transparency = 1 }
		):Play()
		for i = 1, 10 do
			local angle = i * math.pi / 5
			local radial = base * CFrame.Angles(0, 0, angle)
			local rim = shape(folder, "RaisedTurf", color:Lerp(Color3.new(), 0.28), Vector3.new(0.72, 1.08, 0.28))
			rim.Material = Enum.Material.SmoothPlastic
			rim.CFrame = radial * CFrame.new(1.87, 0, -0.09) * CFrame.Angles(0, -0.34, 0)
			Tween:Create(
				rim,
				TweenInfo.new(0.46, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.38),
				{ Transparency = 1, Size = Vector3.one * 0.04 }
			):Play()
			if i % 2 == 0 then
				continue
			end
			local chip = shape(folder, "Debris", color, Vector3.new(0.23, 0.18, 0.3))
			chip.Material = Enum.Material.SmoothPlastic
			chip.CFrame = radial
			local time = 0.21 + 0.04 * (i % 4)
			local up = Tween:Create(
				chip,
				TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ CFrame = radial * CFrame.new(2.1, 0, -time * 7) * CFrame.Angles(i, 1, 1) }
			)
			up.Completed:Once(function()
				if chip.Parent then
					Tween:Create(
						chip,
						TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ CFrame = radial * CFrame.new(3.1, 0, 0), Transparency = 1 }
					):Play()
				end
			end)
			up:Play()
		end
	end
	return { update = update, stop = stop, bounce = bounce }
end
return FX
