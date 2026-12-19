--!strict
local CollectionService = game:GetService("CollectionService")

local Glow = {}
local TAG = "OceanGlowSite"
local SOFT_GLOW = "rbxassetid://1075864321" -- The same radial sprite as the game's trails.
local MOTE = "rbxassetid://9918912100" -- Existing Forge OceanAmbientTemplates.JellySpark texture.
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local LURE_COLOR = Color3.fromHex("F8E694")
local PALE_LURE = Color3.fromHex("FFF7CE")
local TAU = math.pi * 2

type Look = {
	color: Color3,
	spark: Color3,
	period: number,
	size: number,
	rate: number,
	fall: boolean,
}
local looks: { [string]: Look } = {
	Jelly = {
		color = Color3.fromHex("E78CFF"),
		spark = Color3.fromHex("FFD1FC"),
		period = 4.2,
		size = 8,
		rate = 3.0,
		fall = true,
	},
	Vent = {
		color = Color3.fromHex("F5A24D"),
		spark = Color3.fromHex("FFE29B"),
		period = 4.8,
		size = 11,
		rate = 4.0,
		fall = false,
	},
	Abyss = {
		color = Color3.fromHex("797FFF"),
		spark = Color3.fromHex("ABD7FB"),
		period = 5.4,
		size = 9,
		rate = 2.6,
		fall = true,
	},
	Pearl = {
		color = Color3.fromHex("58EACF"),
		spark = Color3.fromHex("BDFFDA"),
		period = 4.0,
		size = 12,
		rate = 4.0,
		fall = true,
	},
}

type Visual = {
	root: Attachment,
	image: ImageLabel,
	halo: BillboardGui,
	light: PointLight,
	sparks: ParticleEmitter,
	highlight: Highlight?,
	ventRim: { Part },
	look: Look,
	phase: number,
	on: boolean,
}
export type State = { [Attachment]: Visual }
export type Lure = { core: Part, light: PointLight, halo: BillboardGui, image: ImageLabel, bone: Bone, offset: Vector3 }

function Glow.new(): State
	return {}
end

local function pulse(clock: number, period: number, phase: number): number
	local a = 0.5 + 0.5 * math.sin((clock / period + phase) * TAU)
	return a * a
end

local function sprite(adornee: Instance, tone: Color3, size: number, distance: number): (BillboardGui, ImageLabel)
	local halo = Instance.new("BillboardGui")
	halo.Name = "OceanGlowHalo"
	halo.Adornee = adornee
	halo.Size = UDim2.fromScale(size, size)
	halo.AlwaysOnTop = false
	halo.LightInfluence = 0
	halo.MaxDistance = distance
	halo.Enabled = false
	local image = Instance.new("ImageLabel")
	image.Name = "SoftGlow"
	image.Size = UDim2.fromScale(1, 1)
	image.BackgroundTransparency = 1
	image.Image = SOFT_GLOW
	image.ImageColor3 = tone
	image.ImageTransparency = 1
	image.Parent = halo
	halo.Parent = adornee
	return halo, image
end

local function lamp(parent: Instance, tone: Color3, range: number): PointLight
	local light = Instance.new("PointLight")
	light.Name = "BioluminescentLight"
	light.Color = tone
	light.Range = range
	light.Shadows = false
	light.Enabled = false
	light.Parent = parent
	return light
end

local function hotRim(site: Attachment, root: Attachment, tone: Color3): { Part }
	local strips: { Part } = {}
	local chimney = site.Parent and site.Parent.Parent
	if not chimney then
		return strips
	end
	for _, rim in chimney:GetChildren() do
		if rim:IsA("BasePart") and rim.Name == "MineralRim" then
			local strip = Instance.new("Part")
			strip.Name = "HotMineralSeam"
			strip.Material = Enum.Material.Neon
			strip.Color = tone
			strip.Size = Vector3.new(rim.Size.X * 0.82, 0.14, 0.52)
			strip.CFrame = rim.CFrame * CFrame.new(0, rim.Size.Y / 2 + 0.075, -rim.Size.Z * 0.25)
			strip.Transparency = 1
			strip.Anchored = true
			strip.CanCollide = false
			strip.CanQuery = false
			strip.CanTouch = false
			strip.CastShadow = false
			strip:SetAttribute("PartRole", "VFX carrier")
			strip.Parent = root
			table.insert(strips, strip)
		end
	end
	return strips
end

local function newVisual(site: Attachment, kind: string, look: Look): Visual
	local isVent = kind == "Vent"
	local isBlueJelly = kind == "Jelly" and site:GetAttribute("GlowSide") == 1
	local tone = if isBlueJelly then Color3.fromHex("71CFFF") else look.color
	local root = Instance.new("Attachment")
	root.Name = "BioluminescentLayers"
	local halo, image = sprite(root, tone, look.size, 310)
	local light = lamp(root, tone, if kind == "Pearl" then 26 else 21)
	local ventRim = if isVent then hotRim(site, root, tone) else {}
	local source = Instance.new("Attachment")
	source.Name = "MoteOrigin"
	local host = site.Parent
	if not isVent and host and host:IsA("BasePart") then
		local x = (math.abs(host.CFrame.RightVector.X) * host.Size.X + math.abs(host.CFrame.LookVector.X) * host.Size.Z)
			/ 2
		local side = site:GetAttribute("GlowSide") :: number
		source.Position = site.WorldCFrame:VectorToObjectSpace(Vector3.new(-side * (x + 1.3), 1.2, 0))
	else
		source.Position = Vector3.new(0, 0.8, 0)
	end
	source.Parent = root
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = if isVent then "WarmMineralSparks" else "FallingBioluminescentMotes"
	sparks.Texture = if isVent or kind == "Pearl" then SPARK else MOTE
	sparks.Enabled = false
	sparks.LightInfluence = 0
	sparks.LightEmission = 0.88
	sparks.Brightness = if isVent or kind == "Pearl" then 3 else 2.3
	sparks.Color = ColorSequence.new(look.spark, tone)
	sparks.Lifetime = if look.fall then NumberRange.new(1.6, 2.65) else NumberRange.new(2, 2.8)
	sparks.Speed = if look.fall then NumberRange.new(1.5, 3.5) else NumberRange.new(8, 15)
	sparks.Drag = if isVent then 0.45 else 0.8
	sparks.Acceleration = Vector3.new(0.65, if look.fall then -2.3 else -7, -0.8)
	sparks.SpreadAngle = Vector2.new(30, 30)
	sparks.EmissionDirection = if look.fall then Enum.NormalId.Bottom else Enum.NormalId.Top
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.14),
		NumberSequenceKeypoint.new(0.22, if isVent then 0.95 elseif kind == "Pearl" then 0.75 else 0.57),
		NumberSequenceKeypoint.new(0.7, 0.34),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.88),
		NumberSequenceKeypoint.new(0.2, 0.15),
		NumberSequenceKeypoint.new(0.69, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	})
	sparks.Parent = source
	local highlight = nil
	if not isVent then
		highlight = Instance.new("Highlight")
		highlight.Name = "BioluminescentFacets"
		highlight.Adornee = site.Parent
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.FillColor = tone
		highlight.OutlineColor = look.spark
		highlight.Enabled = false
		highlight.Parent = root
	end
	root.Parent = site
	return {
		root = root,
		image = image,
		halo = halo,
		light = light,
		sparks = sparks,
		highlight = highlight,
		ventRim = ventRim,
		look = look,
		phase = site:GetAttribute("GlowPhase") :: number,
		on = false,
	}
end

local function sleep(visual: Visual)
	if not visual.on then
		return
	end
	visual.on = false
	visual.halo.Enabled = false
	visual.light.Enabled = false
	visual.sparks.Enabled = false
	visual.sparks:Clear()
	if visual.highlight then
		visual.highlight.Enabled = false
	end
	for _, strip in visual.ventRim do
		strip.Transparency = 1
	end
end

function Glow.update(state: State, world: Instance, eye: Vector3, active: boolean, reduced: boolean, clock: number)
	for site, visual in state do
		if not site:IsDescendantOf(world) then
			visual.root:Destroy()
			state[site] = nil
		elseif not active then
			sleep(visual)
		end
	end
	if not active then
		return
	end
	for _, site in CollectionService:GetTagged(TAG) do
		if not site:IsA("Attachment") or not site:IsDescendantOf(world) then
			continue
		end
		local d = (site.WorldPosition - eye).Magnitude
		local visual = state[site]
		if d >= 300 then
			if visual then
				sleep(visual)
			end
			continue
		end
		if not visual then
			local kind = site:GetAttribute("GlowKind") :: string
			local look = looks[kind]
			if not look then
				continue
			end
			visual = newVisual(site, kind, look)
			state[site] = visual
		end
		local fade = math.clamp((300 - d) / 55, 0, 1)
		local wave = if reduced then 0.45 else pulse(clock, visual.look.period, visual.phase)
		visual.on = true
		visual.halo.Enabled = true
		visual.image.ImageTransparency = 1 - (0.36 + 0.37 * wave) * fade
		visual.light.Enabled = d < 175
		visual.light.Brightness = (0.9 + 2.5 * wave) * math.clamp((175 - d) / 45, 0, 1)
		if visual.highlight then
			visual.highlight.Enabled = true
			visual.highlight.FillTransparency = 1 - (0.23 + 0.27 * wave) * fade
			visual.highlight.OutlineTransparency = 1 - (0.25 + 0.47 * wave) * fade
		end
		for _, strip in visual.ventRim do
			strip.Transparency = 1 - (0.52 + 0.39 * wave) * fade
		end
		local particles = not reduced and d < 185
		if visual.sparks.Enabled ~= particles then
			visual.sparks.Enabled = particles
			if not particles then
				visual.sparks:Clear()
			end
		end
		visual.sparks.Rate = visual.look.rate * (0.4 + 1.4 * wave)
	end
end

function Glow.destroy(state: State)
	for _, visual in state do
		visual.root:Destroy()
	end
	table.clear(state)
end

function Glow.newLure(fish: Model, bone: Bone): Lure
	-- From the Anglerfish mesh source. The lure vertices are fully weighted to Body.
	local scale = fish:GetScale()
	local socket = fish:GetPivot():PointToWorldSpace(Vector3.new(2.5, 2.55, 0) * scale)
	local offset = bone.WorldCFrame:PointToObjectSpace(socket)
	local core = Instance.new("Part")
	core.Name = "AnglerLureCore"
	core.Shape = Enum.PartType.Ball
	core.Material = Enum.Material.Neon
	core.Color = LURE_COLOR
	core.Size = Vector3.one * (scale * 0.68)
	core.Transparency = 1
	core.CFrame = CFrame.new(socket)
	core.Anchored = true
	core.CanCollide = false
	core.CanQuery = false
	core.CanTouch = false
	core.CastShadow = false
	core:SetAttribute("PartRole", "VFX carrier")
	local halo, image = sprite(core, LURE_COLOR, scale * 3.65, 310)
	local light = lamp(core, LURE_COLOR, 16)
	local host = fish.PrimaryPart
	local oldLight = host and host:FindFirstChildWhichIsA("PointLight")
	if oldLight then
		oldLight.Enabled = false
	end
	core.Parent = fish
	return { core = core, light = light, halo = halo, image = image, bone = bone, offset = offset }
end

function Glow.updateLure(lure: Lure, clock: number, phase: number, distance: number, reduced: boolean)
	local fade = math.clamp((310 - distance) / 55, 0, 1)
	local wave = if reduced then 0.5 else pulse(clock, 3.65, phase)
	lure.core.CFrame = CFrame.new(lure.bone.TransformedWorldCFrame:PointToWorldSpace(lure.offset))
	lure.core.Color = LURE_COLOR:Lerp(PALE_LURE, wave)
	lure.core.Transparency = 1 - (0.39 + 0.61 * wave) * fade
	lure.halo.Enabled = fade > 0
	lure.image.ImageTransparency = 1 - (0.28 + 0.57 * wave) * fade
	lure.light.Enabled = distance < 175
	lure.light.Brightness = (0.65 + 3.6 * wave) * math.clamp((175 - distance) / 45, 0, 1)
end

function Glow.sleepLure(lure: Lure)
	lure.core.Transparency = 1
	lure.halo.Enabled = false
	lure.light.Enabled = false
end

return Glow
