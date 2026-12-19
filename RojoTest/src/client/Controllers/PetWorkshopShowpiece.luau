--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- The server owns the pads. Local previews share their fixed shop orientation.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Visuals = require(game.ReplicatedStorage.Shared.PetVisuals)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local FormAura = require(script.Parent.PetFormAura)
local MutationAura = require(script.Parent.PetMutationAura)
local Showpiece = {}
local TAG = "PetWorkshopShowpiece"
local CYCLE = 4.5
local RADIUS = 120
local colors: { [string]: Color3 } = {
	Golden = P.Gold,
	Diamond = P.Blue,
	Rainbow = P.Pink,
	Storm = P.Lilac,
	Flame = P.Orange,
	Frost = P.Ice,
	Cosmic = P.Honey,
	Wind = P.Foam,
}
type Sequence = { { string } }
local examples: { [string]: { [string]: Sequence } } = {
	City = {
		Fusion = { { "CloverBunny", "Golden" }, { "GlacierDragon", "Diamond" }, { "BloomFox", "Rainbow" } },
		Mutation = {
			{ "BloomFox", "Storm" },
			{ "OrbitAxolotl", "Flame" },
			{ "SnowyPenguin", "Frost" },
			{ "SkyPegasus", "Wind" },
			{ "MoonOwl", "Cosmic" },
		},
	},
	Ocean = {
		Fusion = { { "OceanReefTurtle", "Diamond" }, { "OceanShellSnail", "Golden" }, { "OceanRubyKoi", "Rainbow" } },
		Mutation = {
			{ "OceanPebbleCrab", "Frost" },
			{ "OceanDeepManta", "Storm" },
			{ "OceanTideShark", "Wind" },
			{ "OceanRubyKoi", "Flame" },
			{ "OceanShellSnail", "Cosmic" },
		},
	},
	Orbital = {
		Fusion = { { "OrbitAxolotl", "Rainbow" }, { "SkyPegasus", "Golden" }, { "RiftWyrm", "Diamond" } },
		Mutation = {
			{ "GlacierDragon", "Cosmic" },
			{ "DuskMoth", "Storm" },
			{ "InfernoPhoenix", "Flame" },
			{ "RiftWyrm", "Wind" },
			{ "OrbitAxolotl", "Frost" },
		},
	},
}
type Preview = {
	model: Model,
	scale: number,
	form: FormAura.Handle?,
	mutation: MutationAura.Handle?,
}
type Display = {
	rotation: CFrame,
	icon: Model,
	origin: Vector3,
	mode: string,
	items: Sequence,
	cache: { [number]: Preview },
	current: Preview?,
	folder: Folder,
	signs: { SurfaceGui },
	prompt: ProximityPrompt,
	strokes: { UIStroke },
	light: PointLight,
	reward: any?,
	resultAt: number,
	outcome: string,
	near: boolean,
	approach: number,
	visible: boolean,
}

local function register(chamber: Model): Display?
	local base = chamber:FindFirstChild("Base")
	local icon = chamber:FindFirstChild("Symbol")
	local mode = chamber:GetAttribute("WorkshopMode")
	local workshop = chamber.Parent
	if not (base and base:IsA("BasePart") and icon and icon:IsA("Model") and workshop) then
		return nil
	end
	local theme = workshop:GetAttribute("WorkshopTheme")
	if type(theme) ~= "string" or type(mode) ~= "string" or not examples[theme] or not examples[theme][mode] then
		return nil
	end
	local mutation = mode == "Mutation"
	-- The cylinder's local X is vertical. Its LookVector faces the approach
	-- from spawn. Turn the two displays slightly inward towards NorthPath.
	local rotation = CFrame.lookAt(Vector3.zero, base.CFrame.LookVector)
		* CFrame.Angles(0, if mutation then -0.42 else 0.42, 0)
	local folder = Instance.new("Folder")
	folder.Name = "WorkshopPreview"
	folder.Parent = chamber
	local drum = chamber:FindFirstChild("Drum") :: BasePart
	local word = if mutation then "MUTATIONS" else "FORMS"
	local signs, strokes = {}, {}
	-- Each letter sits on a solid tangent facet inset into the drum.
	-- Ocean's pearls project farther than the stadium stripes or dock lights.
	local drumRadius = drum.Size.Y / 2
	local radius = drumRadius + (if theme == "Ocean" then 0.26 else 0.14)
	local depth = radius - drumRadius + 0.14
	local widths = { M = 0.75, I = 0.31, O = 0.64, T = 0.54, S = 0.55 }
	local angles = {}
	local arc = 0
	for i = 1, #word do
		local width = widths[word:sub(i, i)] or 0.61
		local angle = 2 * math.atan(width / (2 * radius))
		angles[i] = angle
		arc += angle
	end
	for side, yaw in { 0, math.pi } do
		local cursor = yaw - arc / 2
		for i, angle in angles do
			local panel = Instance.new("Part")
			panel.Name = (if side == 1 then "PathLetter" else "EggLetter") .. i
			panel.Anchored = true
			panel.CanCollide, panel.CanTouch, panel.CanQuery = false, false, false
			panel.CastShadow = false
			panel.Color = P.Panel
			panel.Material = Enum.Material.SmoothPlastic
			panel.Size = Vector3.new(2 * radius * math.tan(angle / 2) + 0.005, drum.Size.X + 0.16, depth)
			panel.CFrame = CFrame.new(drum.Position)
				* rotation
				* CFrame.Angles(0, cursor + angle / 2, 0)
				* CFrame.new(0, 0, -radius + depth / 2)
			cursor += angle
			panel.Parent = folder
			local sign = Instance.new("SurfaceGui")
			sign.Name = "StationName"
			sign.Face = Enum.NormalId.Front
			sign.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sign.PixelsPerStud = 100
			sign.LightInfluence = 0
			sign.MaxDistance = RADIUS
			sign.Enabled = false
			sign.Parent = panel
			local face = Instance.new("TextLabel")
			face.Font = Enum.Font.GothamBlack
			face.TextColor3 = Color3.new(1, 1, 1)
			face.TextSize = 68
			face.Text = word:sub(i, i)
			face.BackgroundTransparency = 1
			face.Size = UDim2.fromScale(1, 1)
			face.Parent = sign
			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 2
			stroke.Parent = face
			table.insert(signs, sign)
			table.insert(strokes, stroke)
		end
	end
	local light = Instance.new("PointLight")
	light.Range = 8
	light.Enabled = false
	light.Parent = base:FindFirstChild("Interaction")
	return {
		rotation = rotation,
		icon = icon,
		origin = base.Position - Vector3.yAxis * 0.15,
		mode = mode,
		items = examples[theme][mode],
		cache = {},
		current = nil,
		folder = folder,
		signs = signs,
		prompt = base:FindFirstChild("WorkshopPrompt", true) :: ProximityPrompt,
		strokes = strokes,
		light = light,
		reward = nil,
		resultAt = -100,
		outcome = "",
		near = false,
		approach = -100,
		visible = false,
	}
end

local function preview(d: Display, index: number): Preview?
	local cached = d.cache[index]
	if cached then
		return cached
	end
	local pet = d.reward
	if index ~= 0 then
		local id, variant = unpack(d.items[index])
		pet = {
			id = id,
			form = if d.mode == "Fusion" then variant else "Normal",
			mutation = if d.mode == "Mutation" then variant else nil,
		}
	end
	local def = if index == 0 then Config.pet(pet.id) else nil
	local model = Visuals.create(if def and def.visual then def.visual else pet.id, 4.35)
	if not model then
		return nil
	end
	Visuals.applyVariant(model, pet)
	local _, size = model:GetBoundingBox()
	local diameter = math.max(size.X, size.Y, size.Z)
	if diameter > 4.8 then
		model:ScaleTo(model:GetScale() * 4.8 / diameter)
		_, size = model:GetBoundingBox()
	end
	model:SetAttribute("FollowerWidth", size.X)
	model:SetAttribute("FollowerHeight", size.Y)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CastShadow = false
		end
	end
	local entry: Preview = {
		model = model,
		scale = model:GetScale(),
		form = FormAura.mount(model, pet),
		mutation = if pet.mutation then MutationAura.mount(model, pet.mutation) else nil,
	}
	d.cache[index] = entry
	return entry
end

local function clear(d: Display)
	for _, item in d.cache do
		item.model:Destroy()
	end
	table.clear(d.cache)
	d.current = nil
	d.visible = false
	d.light.Enabled = false
	for _, sign in d.signs do
		sign.Enabled = false
	end
end

local function draw(d: Display, now: number, enabled: boolean, root: BasePart?)
	local rotation = d.rotation
	local near = root ~= nil and (root.Position - d.origin).Magnitude < 11
	if near and not d.near then
		d.approach = now
	end
	d.near = near
	local age = now - d.resultAt
	local result = enabled and age < 1.6
	local fail = result and d.outcome == "Fail"
	local t = if enabled then now else 0
	-- Reserve slot zero for the actual upgraded UID through the reveal and menu close.
	local personal = d.reward ~= nil and age < 20
	local phase = if personal then (if enabled then age else 3) elseif enabled then t % CYCLE else 3
	local index = if personal then 0 else math.floor(t / CYCLE) % #d.items + 1
	local item = preview(d, index)
	if not d.visible then
		d.visible = true
		for _, sign in d.signs do
			sign.Enabled = true
		end
	end
	local hop = if enabled then math.sin(math.pi * math.clamp((now - d.approach) / 0.55, 0, 1)) else 0
	local wave = math.sin(t * 3)
	local bob = if d.mode == "Mutation" then 0.21 * wave else 0.36 * math.max(wave, 0) ^ 2
	local twist = if d.mode == "Mutation" then 0.50 * math.sin(t * 2.15) else 0
	d.icon:PivotTo(
		CFrame.new(d.origin + Vector3.yAxis * (8.85 + bob + hop * 0.68)) * rotation * CFrame.Angles(0, twist, 0)
	)
	if not item then
		return
	end
	local switched = item ~= d.current
	if switched then
		if d.current then
			if d.current.form then
				d.current.form.hide()
			end
			if d.current.mutation then
				d.current.mutation.hide()
			end
			d.current.model.Parent = nil
		end
		d.current = item
		item.model.Parent = d.folder
	end
	local variant = if personal then d.outcome else d.items[index][2]
	local caption = "Preview: " .. variant
	if d.prompt.ObjectText ~= caption then
		d.prompt.ObjectText = caption
	end
	local color = if variant == "Rainbow" and enabled then Color3.fromHSV(t * 0.38 % 1, 0.78, 1) else colors[variant]
	local burst = if result then math.max(0, 1 - age / 1.1) elseif enabled then math.max(0, 1 - phase / 0.88) else 0
	local accent = if fail then P.Red elseif result then colors[d.outcome] or color else color
	d.light.Color = accent
	d.light.Enabled = enabled and not fail
	d.light.Brightness = 0.28 + (if near then 0.48 else 0) + 1.55 * burst
	for _, border in d.strokes do
		border.Color = if result then accent else (if d.mode == "Mutation" then colors.Storm else colors.Golden)
	end
	local lift = 0.16 * math.sin(t * 2.7) + 0.29 * burst
	local frame = CFrame.new(d.origin + Vector3.yAxis * (4.46 + lift)) * rotation
	local scale = math.clamp(math.min(phase / 0.28, ((if personal then 20 else CYCLE) - phase) / 0.32), 0.05, 1)
	scale = scale * scale * (3 - 2 * scale) + 0.095 * burst
	if math.abs(item.model:GetScale() - item.scale * scale) > 0.001 then
		item.model:ScaleTo(item.scale * scale)
	end
	local pose = frame * CFrame.Angles(0.13, 0, 0.045 * wave)
	item.model:PivotTo(pose)
	local active = enabled and scale > 0.6 and not fail
	if item.form then
		item.form.update(pose, now, active, switched)
	end
	if item.mutation then
		item.mutation.update(pose, now, active, switched)
	end
end

function Showpiece.mount(effectsEnabled: () -> boolean): (any) -> ()
	local displays: { [Model]: Display } = {}
	local function add(instance: Instance)
		if instance:IsA("Model") and instance:IsDescendantOf(workspace) and not displays[instance] then
			local display = register(instance)
			if display then
				displays[instance] = display
			end
		end
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(instance)
		if not instance:IsA("Model") then
			return
		end
		local d = displays[instance]
		if not d then
			return
		end
		displays[instance] = nil
		clear(d)
		d.folder:Destroy()
		d.light:Destroy()
	end)
	for _, instance in CollectionService:GetTagged(TAG) do
		add(instance)
	end
	local last = 0
	RunService.PreRender:Connect(function()
		local now = os.clock()
		local camera = workspace.CurrentCamera
		if not camera or now - last < 1 / 40 then
			return
		end
		last = now
		local char = Players.LocalPlayer.Character
		local root = char and char.PrimaryPart
		local enabled = effectsEnabled()
		for _, d in displays do
			if (camera.CFrame.Position - d.origin).Magnitude < RADIUS then
				draw(d, now, enabled, root)
			elseif d.visible then
				clear(d)
			end
		end
	end)
	return function(result: any)
		local char = Players.LocalPlayer.Character
		if not char or type(result) ~= "table" or type(result.outcome) ~= "string" then
			return
		end
		for _, d in displays do
			if d.mode == result.kind and (char:GetPivot().Position - d.origin).Magnitude < 18 then
				local old = d.cache[0]
				if old then
					if d.current == old then
						d.current = nil
					end
					old.model:Destroy()
					d.cache[0] = nil
				end
				d.reward = if result.outcome ~= "Fail" then result.pet else nil
				d.resultAt, d.outcome = os.clock(), result.outcome
			end
		end
	end
end
return Showpiece
