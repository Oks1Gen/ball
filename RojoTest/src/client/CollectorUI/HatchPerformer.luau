--!strict
local Shared = game.ReplicatedStorage.Shared
local Visuals = require(Shared.PetVisuals)
local Config = require(Shared.GameConfig)
local Sequence = require(Shared.Core.HatchSequence)
local Steps = require(script.Parent.HatchSteps)
local Eclipse = require(script.Parent.HatchEclipse)
local Score = require(script.Parent.HatchScore)
local Cracks = require(script.Parent.HatchCracks)
local Shell = require(script.Parent.HatchShell)
local Themes = require(script.Parent.HatchThemes)
local Roulette = require(script.Parent.HatchRoulette)

local Performer = {}
local step, pulse = Themes.step, Themes.pulse
local sin, cos, pi = math.sin, math.cos, math.pi
local at, scale = UDim2.fromOffset, UDim2.fromScale
local lens = math.tan(math.rad(12))
local white, ink = Color3.new(1, 1, 1), Color3.fromHex("150e28")
local centre = Vector2.new(0.5, 0.5)
local function frame(parent: Instance, name: string, z: number, c: Color3?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = if c then 0 else 1
	f.BackgroundColor3 = c or white
	f.AnchorPoint = centre
	f.BorderSizePixel = 0
	f.ZIndex = z
	f.Parent = parent
	return f
end
Performer.frame = frame
local function round(f: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = f
end
Performer.round = round
local function glow(parent: Instance, z: number, c: Color3)
	local o = Instance.new("ImageLabel")
	o.Name = "Bloom"
	o.AnchorPoint = centre
	o.BackgroundTransparency = 1
	o.Image = "rbxasset://textures/particles/smoke_main.dds"
	o.ImageColor3 = c
	o.ZIndex = z
	o.Parent = parent
	return o
end
Performer.glow = glow
local function label(parent: Instance, name: string, z: number)
	local o = Instance.new("TextLabel")
	o.Name = name
	o.Font = Enum.Font.GothamBlack
	o.AnchorPoint = centre
	o.BackgroundTransparency = 1
	o.ZIndex = z
	o.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromHex("130e20")
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = o
	return function(text: string, x: number, y: number, h: number, c: Color3, opacity: number, width: number)
		o.Visible = opacity > 0.01
		if not o.Visible then
			return
		end
		o.Text = text
		o.Position = at(x, y)
		o.Size = at(width, h * 1.35)
		o.TextSize = math.max(1, math.min(h, width / math.max(1, #text * 0.68)))
		o.TextColor3 = c
		o.TextTransparency = 1 - opacity
		stroke.Thickness = math.max(1.7, o.TextSize * 0.099)
		stroke.Transparency = 1 - opacity
	end
end
Performer.label = label
local function viewport(parent: Instance, m: Model, z: number)
	local view = Instance.new("ViewportFrame")
	view.Name = m.Name
	view.BackgroundTransparency = 1
	view.LightColor = Color3.fromRGB(255, 244, 225)
	view.LightDirection = Vector3.new(0.42, -0.8, 0.65)
	view.Ambient = Color3.fromRGB(195, 202, 228)
	view.ZIndex = z
	local camera = Instance.new("Camera")
	camera.FieldOfView = 24
	camera.Parent = view
	view.CurrentCamera = camera
	m.Parent = view
	view.Parent = parent
	return view, camera
end
local function shell(
	parent: Instance,
	source: Model,
	world: number,
	id: string,
	key: { number },
	single: boolean,
	rank: number
)
	local egg = source:Clone()
	local aura = egg:FindFirstChild("LocalAura")
	if aura then
		aura:Destroy()
	end
	local accents = egg:FindFirstChild("Accents")
	if accents and accents:IsA("Model") then
		local rest = accents:GetAttribute("HatchRestPivot")
		if typeof(rest) == "CFrame" then
			accents:PivotTo(egg:GetPivot() * rest)
		end
	end
	local cf, size = egg:GetBoundingBox()
	egg.PrimaryPart = nil
	egg.WorldPivot = cf
	egg:PivotTo(CFrame.identity)
	local d = size.Y * 1.53 / (2 * lens)
	local eye = CFrame.lookAt(Vector3.new(0, d * 0.095, -d), Vector3.zero)
	local view, camera = viewport(parent, egg, 9)
	view.AnchorPoint = centre
	local illuminate = Cracks(view, size)
	local pixels = 0
	local redraw: (() -> ())? = nil
	local fragments = Shell.bind(egg, source, size, world, id, key, single, view, function()
		if redraw then
			redraw()
		end
	end)
	parent.Destroying:Once(function()
		redraw = nil
		fragments.destroy()
		egg:Destroy()
	end)
	local function draw(
		x: number,
		y: number,
		h: number,
		yaw: number,
		tilt: number,
		age: number,
		gap: number,
		progress: number
	)
		view.Position = at(x, y)
		local edge = (if age >= -0.15 then 2.45 else 1.53) * h
		if edge > pixels then
			pixels = math.ceil(edge / 96) * 96
			view.Size = at(pixels, pixels)
		end
		camera.FieldOfView = math.deg(2 * math.atan(lens * pixels / (1.53 * h * (1 - 0.39 * step(age, 0, 0.53)))))
		camera.CFrame = CFrame.Angles(0, yaw, 0) * eye * CFrame.Angles(0, 0, tilt)
		view.ImageTransparency = step(age, 0.19, 0.66)
		local function fracture()
			if fragments.ready() then
				egg.Parent = nil
				illuminate(progress, age)
				fragments.draw(age, camera.CFrame, gap, progress, rank)
			end
		end
		redraw = if gap > 0 or age >= 0 then fracture else nil
		if redraw then
			redraw()
		end
	end
	return draw, math.clamp(size.X / size.Y, 0.54, 0.79)
end
local function animal(parent: Instance, pet: any)
	local def = Config.pet(pet.id)
	local id = (def and def.visual) or pet.id
	local view: ViewportFrame? = nil
	local camera: Camera? = nil
	local eye = CFrame.identity
	local target = 0
	local colorFill = 1
	local function mount()
		local model = Visuals.create(id, 3)
		if not model then
			return
		end
		Visuals.applyVariant(model, pet, true)
		local cf, size = model:GetBoundingBox()
		model.PrimaryPart = nil
		model.WorldPivot = CFrame.new(cf.Position)
		model:PivotTo(CFrame.identity)
		local d = math.max(size.X, size.Y) * 1.58 / (2 * lens)
		eye = CFrame.lookAt(Vector3.new(0, d * 0.093, -d), Vector3.zero)
		view, camera = viewport(parent, model, 12)
		if view then
			view.AnchorPoint = centre
			if not pet.mutation then
				require(Shared.PetVariantMeshes).portrait(view, pet.form)
			end
		end
	end
	local function pose(x: number, y: number, h: number, yaw: number, tilt: number, light: number, warming: boolean)
		local v, c = view, camera
		if not v or not c then
			return
		end
		-- Warm at reveal resolution. A tiny preview can select a low-resolution
		-- texture until the first few visible frames of the full-size pet.
		v.ImageTransparency = if warming then 0.998 else 1 - light
		v.ZIndex = if warming then 2 else 12
		v.Visible = h > 0
		if not v.Visible then
			return
		end
		v.Position = at(x, y)
		-- Keep the warm render target through the reveal and bounce. The lens
		-- compensates for the remaining scale without reallocating every frame.
		if h * 1.58 > target then
			target = math.ceil(h * 1.58 / 128) * 128
			v.Size = at(target, target)
		end
		c.FieldOfView = math.deg(2 * math.atan(lens * target / (h * 1.58)))
		local brightness = (0.8 + 0.2 * light) * (0.045 + 0.955 * colorFill)
		v.ImageColor3 = Color3.new(brightness, brightness, brightness)
		c.CFrame = CFrame.Angles(0, yaw, 0) * eye * CFrame.Angles(0, 0, tilt)
	end
	local waiting = false
	local lastWarm = false
	local lastX, lastY, lastH, lastYaw, lastTilt, lastLight = 0, 0, 0, 0, 0, 0
	return function(
		x: number,
		y: number,
		h: number,
		yaw: number,
		tilt: number,
		light: number,
		warming: boolean,
		fill: number?
	)
		colorFill = fill or 1
		if not view then
			if h <= 0 then
				return
			end
			lastX, lastY, lastH, lastYaw, lastTilt, lastLight = x, y, h, yaw, tilt, light
			lastWarm = warming
			if waiting then
				return
			end
			mount()
			if not view then
				local template = Visuals.template(id)
				if template and template:GetAttribute("MeshReady") == nil then
					waiting = true
					local signal = template:GetAttributeChangedSignal("MeshReady"):Once(function()
						waiting = false
						if parent.Parent then
							mount()
							pose(lastX, lastY, lastH, lastYaw, lastTilt, lastLight, lastWarm)
						end
					end)
					parent.Destroying:Once(function()
						signal:Disconnect()
					end)
				end
				return
			end
		end
		pose(x, y, h, yaw, tilt, light, warming)
	end
end
local palette = { "FFFFFF", "53FFA3", "50DAFF", "D584FF", "FFCE36", "FF659E", "FF5467" }
function Performer.color(k: number): Color3
	return Color3.fromHex(palette[k])
end
-- Use the same slot renderer for the centre and the two earlier reveals.
function Performer.new(parent: Frame, scene: any, pet: any, side: number, key: { number }, chance: string)
	local hero = side == 0
	local rank = Sequence.tierOf(pet.rarity)
	local single = #scene.sorted == 1
	local group = frame(parent, "Slot" .. side, if hero then 8 else 7)
	group.Size = scale(1, 1)
	group.Position = scale(0.5, 0.5)
	local shells = frame(group, "Shell", 9)
	shells.Size, shells.Position = group.Size, group.Position
	local drawShell = shell(shells, scene.source, scene.world, scene.id, key, single, rank)
	local pose = animal(group, pet)
	local eclipse = if hero and (rank == 4 or rank == 5) then Eclipse(Performer, group, rank, single) else nil
	local beat = if hero then Score.revealDelay(rank) else 0.34
	local shadow = glow(group, 3, ink)
	local aura = glow(group, 4, white)
	local flare = glow(group, 14, white)
	local name = label(group, "PetName", 16)
	local tier = label(group, "Rarity", 16)
	local skill = label(group, "Skill", 16)
	local badge = label(group, "Discovery", 16)
	local info = Roulette.badge(pet)
	local boost = "×" .. Config.formatBoost(pet.boost) .. " Skill"
	local subtitle = string.upper(pet.rarity) .. (if chance == "" then "" else "   ·   " .. chance)
	local sparks = {}
	for _ = 1, (if hero then 32 else 15) do
		local ray = frame(group, "Ray", 6, white)
		round(ray)
		table.insert(sparks, ray)
	end
	-- Two mirrored rows of tapered facets unfold behind the rarest pets.
	local fan = {}
	if hero and rank >= 4 then
		for _ = 1, 16 do
			local shard = frame(group, "Crystal", 7, white)
			shard.Visible = false
			local gradient = Instance.new("UIGradient")
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, white),
				ColorSequenceKeypoint.new(0.48, Performer.color(rank)),
				ColorSequenceKeypoint.new(0.5, Performer.color(rank):Lerp(white, 0.4)),
				ColorSequenceKeypoint.new(1, white),
			})

			gradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.16, 0),
				NumberSequenceKeypoint.new(0.84, 0),
				NumberSequenceKeypoint.new(1, 1),
			})
			gradient.Rotation = 90
			gradient.Parent = shard
			table.insert(fan, shard)
		end
	end
	local released = false
	return function(s: Steps.State, w: number, h: number, final: number)
		local t = s.time
		local age = Steps.age(s, rank)
		local k = math.min(rank, Steps.tier(s))
		local light = Performer.color(k)
		local elapsed = t - (s.hits[math.min(#s.hits, rank)] or 0)
		local jump = pulse(elapsed, 0, 0.32) ^ 2
		local bob = sin(t * 2.65 + side)
		local dim = if hero then 1 else 0.53 + 0.47 * step(final, 0.1, 0.72)
		local x = w * (0.5 + side * 0.30)
		local unit = if single then math.min(h * 0.156, w * 0.26) else math.min(h * 0.14, w * 0.115)
		local y = h * 0.53 - unit * 0.07 * bob
		local size = unit * (2.68 + 0.13 * (k - 1) + 0.22 * jump)
		local flash = pulse(age, -0.045, 0.22) ^ 2 + 0.85 * pulse(age, beat - 0.06, 0.24) ^ 2
		local a = step(age, 0, 0.5)
		shadow.Position = at(x, h * 0.765)
		shadow.Size = at(unit * (3 - 0.15 * bob), unit * 0.48)
		shadow.ImageTransparency = 0.35 + 0.17 * jump
		aura.Position = at(x, y)
		aura.ImageColor3 = light
		aura.Size = at(size * 1.98, size * 1.98)
		aura.ImageTransparency = 1 - (0.37 + 0.065 * k + 0.13 * jump) * dim
		flare.Position = aura.Position
		flare.Size = at(size * 2, size * 2)
		flare.ImageTransparency = 1 - 0.92 * flash
		if age < 0.67 then
			local shake = sin(21 * elapsed) * math.exp(-elapsed * 6)
			local progress = 0.18 * (k - 1) + 0.16 * step(elapsed, 0, 0.23)
			progress = math.min(1, progress + (1 - progress) * step(age, -0.18, 0))
			local gap = 0.045 * progress + 0.023 * step(age, -0.17, 0.085)
			local yaw = 0.15 * sin(t * 2.4 + side) + 0.48 * jump * (if k % 2 == 0 then -1 else 1)
			drawShell(
				x + unit * 0.12 * shake,
				y - unit * (0.26 * jump + 0.56 * (1 - step(t, 0, 0.35))),
				size,
				yaw,
				0.055 * bob + 0.28 * shake,
				age,
				gap,
				progress
			)
		elseif not released then
			shells:Destroy()
			released = true
		end
		local fill = step(age, beat - 0.07, beat + 0.105)
		local pop = pulse(age, beat - 0.06, 0.4) ^ 2
		local petY = y - unit * (0.13 + 0.28 * pulse(age, 0, beat + 0.2))
		local petSize = unit * (if hero then 2.73 else 2.31)
		for i, shard in fan do
			local j = (i - 1) % 8
			local unfold = step(age - beat, 0.015 * j, 0.24 + 0.015 * j)
			shard.Visible = unfold > 0
			if shard.Visible then
				local dir = if i <= 8 then -1 else 1
				local angle = math.rad(-59 + j * 10 + 3 * bob)
				local extent = unit * unfold * (1 + 0.1 * pop) * (if rank >= 5 then 1 else 0.89)
				local length = extent * (1.15 + 0.09 * j + 0.26 * (j % 2))
				local distance = 0.48 * extent + 0.5 * length
				shard.Position = at(x + dir * cos(angle) * distance, petY + sin(angle) * distance)
				shard.Size = at(length, 0.115 * extent)
				shard.Rotation = math.deg(angle) * dir
				shard.BackgroundTransparency = 0.11 + 0.13 * (j % 2)
			end
		end
		local turn = -0.58 * (1 - step(age, 0, beat + 0.15))
			+ 0.13 * sin(t * 1.8)
			+ side * 0.38 * (1 - step(final, 0, 0.65))
		pose(
			x,
			petY,
			petSize * (if age < 0 then 1 else 0.34 + 0.66 * a + 0.14 * pop),
			turn,
			0.055 * bob,
			step(age, 0, 0.18),
			age < 0,
			fill * dim
		)
		if eclipse then
			eclipse(x, petY, unit, age)
		end
		local strength = math.max(jump * 0.74, pulse(age, -0.06, 0.79), pop, if age < 0 then 0.08 * k else 0.12 * dim)
		for i, ray in sparks do
			local angle = i * 2 * pi / #sparks + t * 0.48
			local v = (i * 0.618 + t * 0.7) % 1
			local radius = size * (0.35 + 0.32 * v + 0.32 * pulse(age, 0, 0.74))
			ray.Position = at(x + cos(angle) * radius, y + sin(angle) * radius)
			ray.Size = at(size * (0.025 + 0.17 * strength) * (if i % 3 == 0 then 1 else 0.42), size * 0.006)
			ray.Rotation = math.deg(angle)
			ray.BackgroundTransparency = 1 - strength * sin(pi * v)
			ray.BackgroundColor3 = if i % 2 == 0 then white else light
		end
		local alpha = step(age, beat + 0.03, beat + 0.25) * dim
		local column = w * (if single then 0.82 else 0.29)
		name(pet.name, x, h * 0.117, h * (if hero then 0.073 else 0.058), white, alpha, column)
		tier(subtitle, x, h * 0.193, h * 0.039, light, alpha, column)
		skill(boost, x, h * 0.806, h * 0.041, Color3.fromHex("80FF9A"), alpha, column)
		if info then
			badge(info, x, h * 0.252, h * 0.031, Color3.fromHex("92FFAC"), alpha, column)
		end
	end
end
return Performer
