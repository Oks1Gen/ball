--!strict
local ServerStorage = game:GetService("ServerStorage")
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.OrbitalEggCatalog)
local EclipseEggBody = require(Shared.EclipseEggBody)
local WorldRefs = require(Shared.WorldRefs)

local Style = {}
local C, V = Color3.fromRGB, Vector3.new

local function anchorAbove(stand: Model, position: Vector3): BasePart
	local old = stand:FindFirstChild("EggSignAnchor", true)
	local anchor: BasePart = if old and old:IsA("BasePart") then old else Instance.new("Part")
	anchor.Name = "EggSignAnchor"
	anchor.Size, anchor.Transparency = V(0.1, 0.1, 0.1), 1
	anchor.CFrame = CFrame.new(position)
	anchor.Anchored, anchor.CastShadow, anchor.CanCollide, anchor.CanTouch, anchor.CanQuery =
		true, false, false, false, false
	anchor:SetAttribute("PartRole", "CaptionAnchor")
	anchor:SetAttribute("Purpose", "Holds the name and current tier of the docked egg")
	anchor.Parent = stand
	for _, item in stand:GetDescendants() do
		if item:IsA("BillboardGui") then
			item.Enabled = false
		end
	end
	return anchor
end

local function caption(stand: Model, center: Vector3, top: number, entry: Catalog.Entry)
	local anchor = anchorAbove(stand, V(center.X, top + 2.45, center.Z))
	local old = anchor:FindFirstChild("EggSign")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Adornee = "EggSign", anchor
	gui.Size = UDim2.fromScale(14.5, 2.6)
	gui.LightInfluence, gui.MaxDistance = 0, 115
	gui:SetAttribute("EggId", entry.id)
	gui.Parent = anchor
	for index, value in { entry.name, entry.rarity } do
		if value == "" then
			break
		end
		local label = Instance.new("TextLabel")
		label.Name = if index == 1 then "Title" else "Rarity"
		label.Size = UDim2.fromScale(1, if index == 1 then 0.58 else 0.42)
		label.Position = UDim2.fromScale(0, if index == 1 then 0 else 0.57)
		label.BackgroundTransparency, label.TextScaled = 1, true
		label.Font, label.Text = Enum.Font.GothamBlack, value
		label.TextColor3 = if index == 1 then entry.color else C(219, 231, 249)
		label.Parent = gui
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness = C(11, 17, 34), 2
		stroke.Parent = label
	end
end

local function mount(
	stand: Model,
	original: Instance?,
	name: string,
	template: Model,
	entry: Catalog.Entry,
	pose: CFrame,
	archive: Folder
)
	if original then
		original:RemoveTag("FloatingDisplayEgg")
		original.Parent = archive
	end
	local visual = template:Clone()
	visual.Name = name
	visual.WorldPivot = CFrame.identity
	if entry.model == "Eclipse" then
		EclipseEggBody.build(visual)
	end
	visual:PivotTo(pose)
	visual:SetAttribute("OrbitalEggTheme", entry.model)
	visual.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	visual.Parent = stand
	visual:AddTag("OrbitalDisplayEgg")
	stand:SetAttribute("DisplayName", entry.name)
	for _, item in stand:GetChildren() do
		if item:IsA("BasePart") and item.Name == "DockingLight" then
			item.Color = entry.color:Lerp(C(48, 64, 96), 0.4)
		end
	end
	local bounds, size = visual:GetBoundingBox()
	caption(stand, pose.Position, bounds.Y + size.Y / 2, entry)
end

function Style.apply(world: Instance): boolean
	local shop = WorldRefs.eggs(world)
	if shop and shop:GetAttribute("OrbitalEggsInstalled") then
		return true
	end
	local lobby = world:FindFirstChild("Lobby")
	local club = lobby and lobby:FindFirstChild("ClubDecor", true)
	local eclipse = club and club:FindFirstChild("PremiumEggStand")
	local templates = script.Parent:FindFirstChild("OrbitalEggTemplates")
	if not shop or not eclipse or not eclipse:IsA("Model") or not templates then
		return false
	end

	local models: { [string]: Model } = {}
	local stands: { Model } = {}
	local centers: { BasePart } = {}
	for index, entry in Catalog.entries do
		local template = templates:FindFirstChild(entry.model)
		local stand = WorldRefs.eggStation(world, entry.id)
		local pad = stand and (stand:FindFirstChild("EggPedestal") or stand:FindFirstChild("Pedestal"))
		if
			not (template and template:IsA("Model") and stand and stand:IsA("Model") and pad and pad:IsA("BasePart"))
		then
			return false
		end
		models[entry.model] = template
		stands[index], centers[index] = stand, pad
	end
	local eclipseTemplate = templates:FindFirstChild(Catalog.eclipse.model)
	local gold = eclipse:FindFirstChild("GoldEgg")
	if not (eclipseTemplate and eclipseTemplate:IsA("Model") and gold and gold:IsA("Model")) then
		return false
	end
	local originalEclipseBox, originalEclipseSize = gold:GetBoundingBox()
	local eclipseBottom = originalEclipseBox.Position - V(0, originalEclipseSize.Y / 2, 0)
	local eclipseAnchor = eclipse:FindFirstChild("EggSignAnchor")
	local eclipseFacing = gold:GetPivot().LookVector
	if eclipseAnchor and eclipseAnchor:IsA("BasePart") then
		eclipseFacing = eclipseAnchor.CFrame.LookVector
	end
	local eclipseFront = V(eclipseFacing.X, 0, eclipseFacing.Z)
	local archive = Instance.new("Folder")
	archive.Name, archive.Parent = "OrbitalEggOriginals", ServerStorage

	-- The inherited station placed Solar Crown at the center. Arrange the five new shells in tier order.
	local slots = table.clone(centers)
	table.sort(slots, function(a, b)
		return a.Position.X > b.Position.X
	end)
	local positions: { Vector3 } = {}
	for i, pad in slots do
		positions[i] = pad.Position
	end
	for index, entry in Catalog.entries do
		local stand, pad = stands[index], centers[index]
		stand:PivotTo(stand:GetPivot() + (positions[index] - pad.Position))
		local _, _, old = WorldRefs.eggStation(world, entry.id)
		local inward = math.clamp((positions[3].X - pad.Position.X) / 98, -0.37, 0.37)
		local horizontal = V(inward, 0, -1).Unit
		local base = pad.Position + V(0, pad.Size.Y / 2 + 0.5, 0)
		local pose = CFrame.lookAt(base, base - horizontal)
		local visualName = if entry.id == "SolarCrown" then "Visual" else "ImportedVisual"
		mount(stand, old, visualName, models[entry.model], entry, pose, archive)
	end
	local eclipseBase = eclipseBottom + V(0, 0.45, 0)
	local eclipsePose = CFrame.lookAt(eclipseBase, eclipseBase - eclipseFront)
	mount(eclipse, gold, "Visual", eclipseTemplate, Catalog.eclipse, eclipsePose, archive)
	eclipse.Name = "EclipseEggStand"
	eclipse:SetAttribute("Purpose", "Decorative display for the Eclipse Egg")
	shop:SetAttribute("OrbitalEggsInstalled", true)
	return true
end

return Style
