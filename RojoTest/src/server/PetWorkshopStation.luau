--!strict
-- The egg stand and the two corners of NorthPath share the same local layout
-- in all three lobbies. Never move the path, the stand or the Free chest.
local Refs = require(game.ReplicatedStorage.Shared.WorldRefs)
local Station = {}
local REVISION = 5
local themes = { World1 = "City", World2 = "Ocean", World3 = "Orbital" }
local navy = Color3.fromRGB(19, 30, 59)
local white = Color3.fromRGB(229, 244, 255)
local gold = Color3.fromRGB(255, 179, 23)
local violet = Color3.fromRGB(183, 74, 255)
local cyan = Color3.fromRGB(40, 225, 255)
local pink = Color3.fromRGB(255, 48, 177)

local function piece(
	parent: Model,
	name: string,
	cf: CFrame,
	size: Vector3,
	color: Color3,
	shape: Enum.PartType,
	neon: boolean?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CastShadow = not neon
	part.Shape, part.Size, part.CFrame = shape, size, cf
	part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Color, part.Parent = color, parent
	return part
end

local function symbol(parent: Model, pivot: CFrame, mutation: boolean)
	local icon = Instance.new("Model")
	icon.Name = "Symbol"
	icon.WorldPivot = pivot
	if mutation then
		-- Two continuous intertwined rails. The crosspieces sit inside both rails.
		local function point(i: number, sign: number): Vector3
			local angle = i * math.pi / 6
			return Vector3.new(sign * 1.04 * math.cos(angle), (i - 6) * 0.235, sign * 0.41 * math.sin(angle))
		end
		local function rod(a: Vector3, b: Vector3, d: number, color: Color3)
			local frame = CFrame.lookAt((a + b) * 0.5, b) * CFrame.Angles(0, math.pi / 2, 0)
			piece(
				icon,
				"Helix",
				pivot * frame,
				Vector3.new((b - a).Magnitude + 0.045, d, d),
				color,
				Enum.PartType.Cylinder
			).CastShadow =
				false
		end
		for i = 0, 12 do
			for _, side in { -1, 1 } do
				local color = if side == 1 then cyan else pink
				local a = point(i, side)
				piece(icon, "Joint", pivot * CFrame.new(a), Vector3.one * 0.32, color, Enum.PartType.Ball).CastShadow =
					false
				if i < 12 then
					rod(a, point(i + 1, side), 0.32, color)
				end
			end
			if i % 2 == 0 then
				rod(point(i, -1), point(i, 1), 0.14, white)
			end
		end
	else
		for _, height in { -0.53, 0.53 } do
			for _, side in { -1, 1 } do
				local cf = pivot * CFrame.new(0.61 * side, height, 0) * CFrame.Angles(0, 0, -side * math.rad(32))
				piece(icon, "GoldEdge", cf, Vector3.new(1.63, 0.59, 0.46), gold, Enum.PartType.Block).CastShadow = false
				piece(
					icon,
					"Light",
					cf,
					Vector3.new(1.46, 0.29, 0.48),
					Color3.fromRGB(255, 230, 74),
					Enum.PartType.Block,
					true
				)
			end
		end
	end
	icon.Parent = parent
end

local function podium(model: Model, floor: CFrame, theme: string, mutation: boolean)
	local chamber = Instance.new("Model")
	chamber.Name = if mutation then "MutationChamber" else "FormChamber"
	chamber.WorldPivot = floor
	local tint = if mutation then violet else gold
	local body = if theme == "City"
		then Color3.fromRGB(15, 95, 65)
		elseif theme == "Ocean" then Color3.fromRGB(18, 97, 162)
		else navy
	local trim = if theme == "Ocean" then Color3.fromRGB(222, 133, 66) elseif theme == "Orbital" then white else tint
	local function disk(name: string, y: number, d: number, h: number, c: Color3, lit: boolean?): Part
		return piece(
			chamber,
			name,
			floor * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2),
			Vector3.new(h, d, d),
			c,
			Enum.PartType.Cylinder,
			lit
		)
	end
	local base = disk("Base", 0.15, 7.3, 0.3, navy)
	base.CanCollide, base.CanQuery = true, true
	disk("Foot", 0.37, 7.16, 0.14, trim)
	local drum = disk("Drum", 0.76, 6.94, 0.64, body)
	drum.CanCollide, drum.CanQuery = true, true
	disk("Rim", 1.17, 6.86, 0.18, tint, true)
	disk("Lip", 1.32, 6.66, 0.12, trim)
	local plate = disk("Plate", 1.4, 6.25, 0.12, if theme == "Ocean" then cyan else white)
	plate.CanCollide, plate.CanQuery = true, true
	disk("Halo", 1.475, 4.95, 0.05, tint, true)
	local pad = disk("Pad", 1.51, 4.51, 0.06, if theme == "City" then body else navy)
	pad.CanCollide, pad.CanQuery = true, true
	for i = 1, 12 do
		local cf = floor * CFrame.Angles(0, i * math.pi / 6, 0)
		if theme == "Ocean" then
			piece(chamber, "Pearl", cf * CFrame.new(0, 0.76, 3.46), Vector3.one * 0.46, white, Enum.PartType.Ball)
		elseif theme == "Orbital" then
			piece(
				chamber,
				"DockLight",
				cf * CFrame.new(0, 0.76, 3.46),
				Vector3.new(1.14, 0.19, 0.08),
				cyan,
				Enum.PartType.Block,
				true
			)
		else
			piece(
				chamber,
				"StadiumStripe",
				cf * CFrame.new(0, 0.76, 3.46) * CFrame.Angles(0, 0, 0.37),
				Vector3.new(0.29, 0.5, 0.09),
				white,
				Enum.PartType.Block
			)
		end
	end
	symbol(chamber, floor * CFrame.new(0, 8.85, 0), mutation)
	local anchor = Instance.new("Attachment")
	anchor.Name = "Interaction"
	anchor.CFrame = base.CFrame:ToObjectSpace(floor * CFrame.new(0, 2.1, 0))
	anchor.Parent = base
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "WorkshopPrompt"
	prompt.ActionText = if mutation then "Mutate Pet" else "Upgrade Form"
	prompt.ObjectText = if mutation then "Mutations" else "Forms"
	prompt.MaxActivationDistance = 9.5
	prompt.RequiresLineOfSight = false
	prompt.Parent = anchor
	chamber:SetAttribute("WorkshopMode", if mutation then "Mutation" else "Fusion")
	chamber:AddTag("PetWorkshopShowpiece")
	chamber.Parent = model
end

function Station.install(world: Instance): Model?
	local lobby = world:FindFirstChild("Lobby")
	local eggs = Refs.eggs(world)
	local stand = eggs and eggs:FindFirstChild("EggStand")
	if not lobby or not stand or not stand:IsA("Model") then
		return nil
	end
	local theme = themes[world.Name] or "City"
	-- Top of the visible lawn/deck, 5.34 studs before EggPlaza's edging.
	local origin = stand:GetPivot() * CFrame.new(0, -0.19375, -21.8595)
	local geometry = lobby:FindFirstChild("Geometry")
	local old = Refs.workshop(world) or (geometry and geometry:FindFirstChild("PetWorkshop"))
	if
		old
		and old:IsA("Model")
		and old:GetAttribute("WorkshopVisualRevision") == REVISION
		and old:GetAttribute("WorkshopTheme") == theme
		and old:FindFirstChild("FormChamber")
		and old:FindFirstChild("MutationChamber")
	then
		old:PivotTo(origin)
		old.Parent = lobby
		return old
	end
	local model = Instance.new("Model")
	model.Name = "PetWorkshop"
	model.WorldPivot = origin
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model:SetAttribute("LayoutKey", "PetWorkshop")
	model:SetAttribute("WorkshopTheme", theme)
	model:SetAttribute("WorkshopVisualRevision", REVISION)
	-- Looking towards +Z (the eggs), increasing X is the player's left.
	podium(model, origin * CFrame.new(10.8, 0, 0), theme, false)
	podium(model, origin * CFrame.new(-10.8, 0, 0), theme, true)
	if old then
		old:Destroy()
	end
	model.Parent = lobby
	return model
end

function Station.connect(context: any, world: Instance)
	local model = Refs.workshop(world)
	if not model then
		return
	end
	for _, chamber in model:GetChildren() do
		local prompt = chamber:FindFirstChild("WorkshopPrompt", true)
		if not prompt or not prompt:IsA("ProximityPrompt") then
			continue
		end
		local anchor = prompt.Parent :: Attachment
		local mode = chamber:GetAttribute("WorkshopMode")
		prompt.Triggered:Connect(function(player: Player)
			local state = context.states[player]
			local root, humanoid = context.rootFor(player)
			-- Studio's map preview moves the character without changing the saved
			-- world. Only use its server-set destination for opening the window.
			local preview = game:GetService("RunService"):IsStudio() and player:GetAttribute("DevPreviewWorld")
			local arena = if type(preview) == "number" then Refs.world(preview) else context.arenaFor(player)
			if
				state
				and root
				and humanoid
				and humanoid.Health > 0
				and arena == world
				and (root.Position - anchor.WorldPosition).Magnitude <= prompt.MaxActivationDistance + 2
				and os.clock() >= (state.workshopPromptAt or 0)
			then
				state.workshopPromptAt = os.clock() + 1
				context.effect:FireClient(player, "OpenWorkshop", mode)
			end
		end)
	end
end
return Station
