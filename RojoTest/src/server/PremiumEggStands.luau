--!strict
local ServerStorage = game:GetService("ServerStorage")
local Shared = game.ReplicatedStorage.Shared
local Offers = require(Shared.Core.PremiumOffers)
local Refs = require(Shared.WorldRefs)
local OceanEggs = require(Shared.OceanEggCatalog)
local P = require(script.Parent.PremiumOfferParts)
local Studs = require(script.Parent.HDStuds)
local Stands = {}
local V, C = Vector3.new, Color3.fromRGB
local Neon = Enum.Material.Neon
local gold, cream = C(224, 153, 42), C(255, 229, 178)
local dark = C(50, 26, 42)
local MOONWAKE_REVISION = 3

local function disc(
	parent: Instance,
	name: string,
	origin: CFrame,
	y: number,
	diameter: number,
	depth: number,
	color: Color3,
	material: Enum.Material?
): Part
	return P.cylinder(
		parent,
		name,
		origin * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2),
		diameter,
		depth,
		color,
		material
	)
end

local function glowSphere(parent: Instance, name: string, frame: CFrame, size: Vector3, color: Color3): Part
	return P.block(parent, name, frame, size, color, Neon, Enum.PartType.Ball)
end

local function shellBand(parent: Instance, frame: CFrame, startAngle: number, span: number, pearl: boolean)
	local segments = if pearl then 12 else 4
	local color = if pearl then C(207, 220, 245) else gold
	local material = if pearl then Enum.Material.SmoothPlastic else Enum.Material.Metal
	local radius = { 0.57, 1.24, 1.67, 1.80, 1.68, 1.39, 0.94, 0.41 }
	for j, r in radius do
		for i = 1, segments do
			local u = startAngle + (i - 0.5) * span / segments
			local y = 0.38 + (j - 1) * 0.65 + (if pearl then 0.19 * math.sin(u) else 0)
			local plate = frame * CFrame.Angles(0, u, 0) * CFrame.new(0, y, -r)
			local edge = pearl and (j == 3 or j == 6) or not pearl and (j == 3 or j == 5)
			local width = 2 * r * math.tan(span / (2 * segments)) + 0.032
			local tile = P.block(
				parent,
				"Beveled shell tile",
				plate,
				V(width, if pearl then 0.43 else 0.64, 0.14),
				if edge then cream else color,
				material
			)
			if pearl then
				tile:SetAttribute("MoonwakeLayer", if j <= 2 then 1 elseif j <= 5 then 2 else 3)
			end
		end
	end
end

local SUN_CYCLE = 7.8

local function sun(vessel: Model, origin: CFrame)
	local ok, imported = pcall(P.mesh, vessel, "SunCore", origin, Vector3.one)
	local core: BasePart = if ok
		then imported
		else glowSphere(vessel, "Sun core", origin, Vector3.one * 1.53, C(255, 151, 24))
	core.Name, core.Material, core.CastShadow = "Sun core", Neon, false
	P.light(core, C(255, 129, 40), 0.36, 9.8)
	P.motion(core, 1, "SolarCore", SUN_CYCLE, 0)
	local corona = P.model(vessel, "Solar flames", origin)
	local hasFlames, flames = pcall(P.mesh, corona, "SunPhotosphereFlames", origin, Vector3.one)
	if hasFlames then
		flames.Material, flames.CastShadow = Neon, false
	else
		for i = 1, 9 do
			local a = i * math.pi * 2 / 9
			local radial = V(math.cos(a), math.sin(a), (i % 3 - 1) * 0.22)
			P.rod(
				corona,
				"Short solar flame",
				origin * (radial * 0.72),
				origin * (radial * (0.9 + (i % 3) * 0.06)),
				0.087,
				if i % 3 == 0 then C(255, 198, 59) else C(255, 104, 29),
				Neon
			)
		end
	end
	P.motion(corona, 1, "SolarFlames", SUN_CYCLE, 0)
	for i = 1, 7 do
		local a = i * 2.39996
		local dir = V(math.cos(a), (i % 3 - 1) * 0.45, math.sin(a))
		local size = 0.061 + (i % 3) * 0.029
		local spark = P.block(
			vessel,
			"Solar surface spark",
			origin * CFrame.new(dir * 0.91) * CFrame.Angles(0, 0, math.pi / 4),
			V(size, size, size),
			if i % 2 == 0 then cream else C(255, 137, 36),
			Neon
		)
		spark.Transparency = 0.15
		P.motion(
			spark,
			1,
			"RisingSpark",
			1.1 + (i % 4) * 0.14,
			i / 7,
			origin:VectorToWorldSpace(dir * 0.42 + V(0, 0.48, 0))
		)
	end
end

local function goldVault(stand: Model, frame: CFrame)
	local plinth = P.block(stand, "Vault step", frame * CFrame.new(0, 0.29, 0), V(7.8, 0.58, 7.2), dark)
	Studs.apply(plinth, 2.4)
	disc(stand, "Hammered gold plinth bead", frame, 0.62, 6.73, 0.16, gold)
	disc(stand, "Dark enamel platform", frame, 0.79, 6.37, 0.28, dark)
	disc(stand, "Copper inlay", frame, 0.95, 4.95, 0.061, C(177, 82, 44), Enum.Material.Metal)
	P.ring(
		stand,
		"Amber ignition ring",
		frame * CFrame.new(0, 1.004, 0) * CFrame.Angles(math.pi / 2, 0, 0),
		2.30,
		0.077,
		C(255, 143, 56),
		24,
		Neon
	)
	for _, side in { -1, 1 } do
		P.block(stand, "Vault arch footing", frame * CFrame.new(side * 2.85, 0.99, 0.12), V(1.34, 0.53, 2.72), gold)
		local joints = {
			V(side * 3.0, 1.19, 0.01),
			V(side * 3.0, 2.05, 0.01),
			V(side * 2.63, 2.74, 0.01),
			V(side * 2.06, 3.03, 0.01),
		}
		for i = 1, #joints - 1 do
			P.rod(stand, "Gold vault hinge arch", frame * joints[i], frame * joints[i + 1], 0.43, gold)
			P.rod(
				stand,
				"Narrow brass hinge highlight",
				frame * (joints[i] + V(0, 0.15, -0.21)),
				frame * (joints[i + 1] + V(0, 0.15, -0.21)),
				0.092,
				cream
			)
		end
		for i = 1, 4 do
			local u = (i - 2.5) * 0.40
			P.block(
				stand,
				"Recessed solar cell",
				frame * CFrame.new(side * 2.86, 1.25, 0.41 + u),
				V(0.55, 0.075, 0.24),
				dark
			)
			P.block(
				stand,
				"Amber solar cell filament",
				frame * CFrame.new(side * 2.86, 1.295, 0.41 + u),
				V(0.37, 0.04, 0.066),
				C(255, 136, 45),
				Neon
			)
		end
	end
	for i = 1, 10 do
		local angle = i * 2 * math.pi / 10
		disc(
			stand,
			"Engraved brass pin",
			frame * CFrame.new(math.cos(angle) * 2.88, 0, math.sin(angle) * 2.88),
			0.947,
			0.17,
			0.12,
			cream
		)
	end
	local vaultFrame = frame * CFrame.new(0, 1.18, 0)
	local vessel = P.model(stand, "Floating gilded vault", vaultFrame)
	-- Stream the moving shell and inlays together. Otherwise the client can
	-- animate an empty panel before its meshes arrive in their closed pose.
	vessel.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	sun(vessel, vaultFrame * CFrame.new(0, 2.72, 0))
	for i, direction in { V(1, 0, -1), V(-1, 0, -1), V(-1, 0, 1), V(1, 0, 1) } do
		local travel = vaultFrame:VectorToWorldSpace(direction.Unit * 1.41)
		local panel = P.model(vessel, "Gilded clamp panel " .. i, vaultFrame)
		local scale = Vector3.one * 0.92
		local ok, plate = pcall(P.mesh, panel, "SunPlate" .. i, vaultFrame, scale)
		if ok then
			plate.Material = Enum.Material.Metal
			plate.Reflectance = 0.18
			-- The hinge must follow the plate on both sides of replication.
			panel.PrimaryPart = plate
			local hasInlay, inlay = pcall(P.mesh, panel, "SunFiligree" .. i, vaultFrame, scale)
			if hasInlay then
				inlay.Material, inlay.CastShadow = Neon, false
				inlay.Transparency = 0.16
				inlay:SetAttribute("SolarFiligree", true)
			end
		else
			local angle = math.atan2(-direction.X, -direction.Z) - math.pi / 4 + 0.026
			shellBand(panel, vaultFrame, angle, math.pi / 2 - 0.052, false)
			panel.WorldPivot = vaultFrame * CFrame.new(direction.Unit * 1.05 + V(0, 2.45, 0))
		end
		if direction.Z < 0 then
			-- The two diagonals meet at the front seam and travel with the shell.
			local side = direction.X
			local half = CFrame.fromMatrix(V(side * 0.016, 2.66, -1.83), V(0, 0, -side), V(-side, 1, 0).Unit)
			P.block(
				panel,
				"Diamond latch half",
				vaultFrame * half,
				V(0.30, 0.76, 0.76),
				cream,
				Enum.Material.Metal,
				Enum.PartType.Wedge
			)
		end
		panel:SetAttribute("ClampIndex", i)
		P.motion(panel, 1, "GoldPanel", SUN_CYCLE, 0, travel)
	end
	disc(stand, "Sun vault seat light", frame, 1.09, 1.22, 0.13, C(255, 166, 42), Neon)
end

local function pearlShowcase(stand: Model, frame: CFrame, reference: CFrame, referenceSize: Vector3)
	local blue, ivory, lilac = C(31, 83, 121), C(239, 249, 253), C(192, 154, 222)
	local plinth = P.model(stand, "Nautilus pedestal", frame)
	local foundation = disc(plinth, "Deep ocean plinth", frame, 0.27, 7.30, 0.54, blue)
	foundation.CanCollide, foundation.CanQuery = true, true
	disc(plinth, "Sandstone plinth lip", frame, 0.565, 7.08, 0.12, C(231, 211, 165))
	disc(plinth, "Lagoon enamel tier", frame, 0.80, 6.72, 0.38, C(62, 153, 165))
	disc(plinth, "Nacre oyster bed", frame, 1.14, 6.18, 0.31, ivory)
	local seatY = reference.Y - referenceSize.Y / 2 - frame.Y
	local neckHeight = seatY - 1.29
	P.block(
		plinth,
		"Rounded oyster bowl",
		frame * CFrame.new(0, 1.28 + neckHeight * 0.39, 0),
		V(4.44, neckHeight * 0.87, 4.12),
		C(148, 204, 207),
		nil,
		Enum.PartType.Ball
	)
	disc(plinth, "Nacre throat", frame, seatY - 0.43, 2.42, 0.62, C(202, 229, 232))
	disc(plinth, "Mother-of-pearl seat", frame, seatY - 0.016, 2.35, 0.25, ivory)
	for i = 1, 12 do
		local a = i * 2 * math.pi / 12
		P.block(
			plinth,
			"Seed pearl inlay",
			frame * CFrame.new(math.cos(a) * 3.29, 0.86, math.sin(a) * 3.29),
			Vector3.one * 0.24,
			ivory,
			nil,
			Enum.PartType.Ball
		)
	end
	for i, turn in { -1.12, 1.12, -2.13, 2.13, math.pi } do
		local f = frame * CFrame.Angles(0, turn, 0) * CFrame.new(0, 1.28, -0.31)
		local ok = pcall(P.mesh, plinth, "PearlLeaf", f, V(1.22, 1.14 + i * 0.065, 1.11))
		if not ok then
			P.block(
				plinth,
				"Cradle scallop",
				f * CFrame.new(0, 0.66, -1.25) * CFrame.Angles(-0.53, 0, 0),
				V(1.54, 0.43, 2.97),
				lilac,
				nil,
				Enum.PartType.Ball
			)
		end
	end

	local egg = P.model(stand, "Moonwake egg", frame)
	egg.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local ok = pcall(function()
		for i, y in { -0.13, 0.09, 0.34 } do
			local coil = P.mesh(egg, "PearlCoil" .. i, frame * CFrame.new(0, y, 0), V(0.90, 0.91, 0.90))
			coil:SetAttribute("MoonwakeLayer", i)
		end
	end)
	if not ok then
		egg:ClearAllChildren()
		shellBand(egg, frame, 0, 2 * math.pi, true)
	end
	P.block(
		egg,
		"Pearl heart",
		frame * CFrame.new(0, 2.92, 0),
		V(1.18, 0.99, 0.98),
		C(255, 229, 188),
		nil,
		Enum.PartType.Ball
	)
	local size = egg:GetExtentsSize()
	local width = (referenceSize.X + referenceSize.Z) / (size.X + size.Z)
	local scale = V(width, referenceSize.Y / size.Y, width)
	for _, part in egg:GetChildren() do
		if part:IsA("BasePart") then
			local offset = frame:ToObjectSpace(part.CFrame)
			part.Size *= scale
			part.CFrame = frame * CFrame.new(offset.Position * scale) * offset.Rotation
		end
	end
	local box = egg:GetBoundingBox()
	egg:PivotTo(frame + (reference.Position - box.Position))
	egg.WorldPivot = CFrame.new(reference.Position) * frame.Rotation
	P.motion(egg, 2, "Moonwake", 7.6, 0)
end

local function oceanPlane(position: Vector3, heading: Vector3, excluded: { Instance }): CFrame?
	local frame = CFrame.lookAt(position, position + heading)
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances = excluded
	local floor: number? = nil
	for _, x in { -3.65, 0, 3.65 } do
		for _, z in { -3.65, 0, 3.65 } do
			local hit = workspace:Raycast(frame * V(x, 2, z), V(0, -18, 0), ray)
			if not hit or hit.Normal.Y < 0.95 or (floor and math.abs(hit.Position.Y - floor) > 0.08) then
				return nil
			end
			floor = hit.Position.Y
		end
	end
	return frame + V(0, (floor or position.Y) - position.Y, 0)
end

local function archiveOriginal(original: Instance)
	local archive = ServerStorage:FindFirstChild("PremiumEggOriginals") or Instance.new("Folder")
	archive.Name, archive.Parent = "PremiumEggOriginals", ServerStorage
	original.Parent = archive
end

local function retirePearl(stand: Instance)
	local visual = stand:FindFirstChild("Visual")
	if visual then
		visual:RemoveTag("FloatingPearlEgg")
	end
	archiveOriginal(stand)
end

local function text(gui: BillboardGui, name: string, value: string, y: number, size: number, color: Color3)
	local label = Instance.new("TextLabel")
	label.Name, label.Text, label.TextColor3 = name, value, color
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.TextWrapped = true
	label.Font = Enum.Font.GothamBlack
	label.TextStrokeColor3, label.TextStrokeTransparency = dark, 0.06
	label.Position, label.Size = UDim2.fromScale(0, y), UDim2.fromScale(1, size)
	label.Parent = gui
end

local function showOffer(stand: Model, key: string, captionPosition: Vector3, purchaseFrame: CFrame)
	local offer = Offers.Eggs[key]
	local previous = stand:FindFirstChild("PremiumEggCaption")
	local caption = if previous and previous:IsA("BasePart")
		then previous
		else P.anchor(stand, CFrame.new(captionPosition), "Premium egg caption", "PremiumEggCaption")
	local existing = caption:FindFirstChild("PremiumEggSign")
	local roster = table.concat(offer.pets, ",")
	if existing and existing:GetAttribute("Roster") == roster then
		return
	end
	if existing then
		existing:Destroy()
	end
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size = "PremiumEggSign", UDim2.fromScale(11.5, 4)
	gui.MaxDistance, gui.LightInfluence = 80, 0
	gui:SetAttribute("GuaranteedSet", true)
	gui:SetAttribute("Roster", roster)
	gui:SetAttribute("PremiumOffer", key)
	text(gui, "Title", offer.name, 0, 0.30, if offer.world == 1 then cream else C(222, 243, 255))
	local names = Offers.rewardNames(offer)
	local rewards = if #names == 5
		then table.concat(names, "  •  ", 1, 3) .. "\n" .. table.concat(names, "  •  ", 4, 5)
		else table.concat(names, "\n")
	text(gui, "Reward", "All " .. #offer.pets .. " guaranteed\n" .. rewards, 0.31, 0.52, C(255, 232, 183))
	text(gui, "Price", "OFF SALE", 0.85, 0.14, C(147, 252, 152))
	gui:AddTag("PremiumEggSign")
	gui.Parent = caption

	local oldPrompt = stand:FindFirstChild("PremiumPurchase", true)
	if oldPrompt and oldPrompt:IsA("ProximityPrompt") then
		oldPrompt.ActionText = "Get guaranteed pets"
	else
		P.prompt(stand, purchaseFrame, offer.name, "Get guaranteed pets", offer.world, key)
	end
end

local function showEclipse(world: Instance, shop: Instance)
	local name = Offers.Eggs.Eclipse.stand
	local lobby = world:FindFirstChild("Lobby")
	local stand = shop:FindFirstChild(name) or (lobby and lobby:FindFirstChild(name, true))
	local visual = stand and stand:FindFirstChild("Visual")
	if not (stand and stand:IsA("Model") and visual and visual:IsA("Model")) then
		return
	end
	local captionAnchor = stand:FindFirstChild("EggSignAnchor")
	local oldCaption = captionAnchor and captionAnchor:FindFirstChildWhichIsA("BillboardGui")
	if oldCaption then
		oldCaption.Enabled = false
	end
	local box, size = visual:GetBoundingBox()
	local center = box.Position
	local top = center + V(0, size.Y / 2 + 2.85, 0)
	local approach = CFrame.new(center - V(0, size.Y / 2 - 1.7, 0))
	showOffer(stand, "Eclipse", top, approach)
	stand.Parent = shop
	stand:SetAttribute("Purpose", "Display and purchase for the Eclipse Egg")
end

function Stands.apply(world: Instance, index: number)
	local shop = Refs.eggs(world)
	if not shop then
		return
	end
	if index == 3 then
		showEclipse(world, shop)
		return
	end
	local key = if index == 1 then "GildedSunVault" else "MoonwakePearl"
	local previous = shop:FindFirstChild(key)
	local regularStand = if index == 2 then shop:FindFirstChild(OceanEggs.pearl.station) else nil
	if previous and (index == 1 or previous:GetAttribute("ShowcaseRevision") == MOONWAKE_REVISION) then
		if regularStand then
			retirePearl(regularStand)
		end
		if previous:IsA("Model") then
			local box, size = previous:GetBoundingBox()
			local anchor = previous:FindFirstChild("PremiumEggCaption")
			local top = if anchor and anchor:IsA("BasePart")
				then anchor.Position
				else box.Position + V(0, size.Y / 2 + 2.4, 0)
			showOffer(previous, key, top, previous:GetPivot() * CFrame.new(0, 2.4, -4.10))
		end
		return
	end
	local offer = Offers.Eggs[key]
	local origin: CFrame?
	local reference: CFrame?
	local referenceSize: Vector3?
	local original, seat
	if index == 1 then
		local lobby = world:FindFirstChild("Lobby")
		original = lobby and lobby:FindFirstChild("PremiumEggStand", true)
		seat = original and original:FindFirstChild("SeatPad")
		if seat then
			local cf, size
			if seat:IsA("Model") then
				cf, size = seat:GetBoundingBox()
			elseif seat:IsA("BasePart") then
				cf, size = seat.CFrame, seat.Size
			end
			if cf and size then
				local position = cf.Position + V(0, size.Y / 2, 0)
				origin = CFrame.lookAt(position, position + cf.LookVector)
			end
		end
	else
		local archive = ServerStorage:FindFirstChild("PremiumEggOriginals")
		local pearlStand = regularStand or (archive and archive:FindFirstChild(OceanEggs.pearl.station))
		local anchor = pearlStand and pearlStand:FindFirstChild("InteractionAnchor")
		local visual = pearlStand and pearlStand:FindFirstChild("Visual")
		if
			pearlStand
			and pearlStand:IsA("Model")
			and anchor
			and anchor:IsA("BasePart")
			and visual
			and visual:IsA("Model")
		then
			local current = pearlStand:GetPivot()
			local saved = pearlStand:GetAttribute("MoonwakeOriginalPivot")
			local authored: CFrame = if typeof(saved) == "CFrame" then saved else current
			local box, size = visual:GetBoundingBox()
			local referenceBox = box + (authored.Position - current.Position)
			reference = referenceBox
			referenceSize = size
			local excluded = { pearlStand } :: { Instance }
			if previous then
				table.insert(excluded, previous)
			end
			origin = oceanPlane(referenceBox.Position, anchor.CFrame.LookVector, excluded)
		end
	end
	if not origin then
		warn("[Premium Eggs] No level support for " .. offer.name)
		return
	end
	local stand = Instance.new("Model")
	stand.Name = key
	stand.WorldPivot = origin
	if index == 1 then
		goldVault(stand, origin)
	else
		pearlShowcase(stand, origin, assert(reference), assert(referenceSize))
		stand:SetAttribute("ShowcaseRevision", MOONWAKE_REVISION)
	end
	local bounds, size = stand:GetBoundingBox()
	local clearance = if index == 2 then 3.1 else 2.5
	local approach = if index == 1 then -2.75 else -4.10
	showOffer(
		stand,
		key,
		V(origin.X, bounds.Y + size.Y / 2 + clearance, origin.Z),
		origin * CFrame.new(0, 2.4, approach)
	)
	if original then
		if seat then
			seat.Parent = stand
		end
		archiveOriginal(original)
	end
	if regularStand then
		retirePearl(regularStand)
	end
	if previous then
		previous:Destroy()
	end
	stand.Parent = shop
end

return Stands
