--!strict
local ModelArt = require(script.Parent.OceanTrainingModel)
local Meshes = script.Parent.PremiumOfferMeshes
local Parts = {}
local cached: { [string]: MeshPart } = {}
local V, C = Vector3.new, Color3.fromRGB

function Parts.model(parent: Instance, name: string, pivot: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = pivot
	model.Parent = parent
	return model
end

function Parts.block(
	parent: Instance,
	name: string,
	frame: CFrame,
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Name, part.CFrame, part.Size, part.Color = name, frame, size, color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CastShadow = part.Material ~= Enum.Material.Neon and part.Material ~= Enum.Material.Glass
	part.Parent = parent
	return part
end

function Parts.mesh(parent: Instance, asset: string, frame: CFrame, scale: Vector3): MeshPart
	local template = cached[asset]
	if not template then
		local source = Meshes:FindFirstChild(asset)
		assert(source and source:IsA("StringValue"), "Missing premium mesh: " .. asset)
		template = ModelArt.createPart(source, asset, CFrame.identity, Vector3.one)
		cached[asset] = template
	end
	local part = template:Clone()
	part.Size = template.Size * scale
	part.CFrame = frame * CFrame.new(template.Position * scale)
	part.Parent = parent
	return part
end

function Parts.rod(
	parent: Instance,
	name: string,
	a: Vector3,
	b: Vector3,
	width: number,
	color: Color3,
	material: Enum.Material?
): Part
	return Parts.block(parent, name, CFrame.lookAt((a + b) / 2, b), V(width, width, (b - a).Magnitude), color, material)
end

function Parts.cylinder(
	parent: Instance,
	name: string,
	frame: CFrame,
	diameter: number,
	depth: number,
	color: Color3,
	material: Enum.Material?
): Part
	return Parts.block(parent, name, frame, V(depth, diameter, diameter), color, material, Enum.PartType.Cylinder)
end

function Parts.ring(
	parent: Instance,
	name: string,
	frame: CFrame,
	radius: number,
	width: number,
	color: Color3,
	segments: number,
	material: Enum.Material?
)
	for index = 1, segments do
		local a = index * math.pi * 2 / segments
		local b = (index + 1) * math.pi * 2 / segments
		Parts.rod(
			parent,
			name,
			frame * V(math.cos(a) * radius, math.sin(a) * radius, 0),
			frame * V(math.cos(b) * radius, math.sin(b) * radius, 0),
			width,
			color,
			material
		)
	end
end

function Parts.motion(node: PVInstance, world: number, kind: string, period: number, phase: number?, travel: Vector3?)
	local origin = node:GetPivot()
	node:SetAttribute("MotionOrigin", origin)
	node:SetAttribute("MotionKind", kind)
	node:SetAttribute("MotionPeriod", period)
	node:SetAttribute("MotionPhase", phase or 0)
	node:SetAttribute("MotionWorld", world)
	if travel then
		node:SetAttribute("MotionTravel", travel)
		if kind == "Flow" then
			node:PivotTo(origin + travel * ((phase or 0) % 1))
		end
	end
	node:AddTag("PremiumOfferMotion")
end

function Parts.anchor(parent: Instance, frame: CFrame, purpose: string, name: string?): Part
	local part = Parts.block(parent, name or "PremiumPurchaseAnchor", frame, V(0.1, 0.1, 0.1), C(255, 255, 255))
	part.Transparency = 1
	part.CastShadow = false
	part:SetAttribute("PartRole", "InteractionAnchor")
	part:SetAttribute("Purpose", purpose)
	return part
end

function Parts.prompt(parent: Instance, frame: CFrame, title: string, action: string, world: number, key: string)
	local anchor = Parts.anchor(parent, frame, "Proximity entry for " .. title)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PremiumPurchase"
	prompt.ObjectText = title
	prompt.ActionText = action
	prompt.MaxActivationDistance = 11
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("PremiumOffer", key)
	prompt:SetAttribute("PremiumWorld", world)
	prompt:AddTag("PremiumPurchasePrompt")
	prompt.Parent = anchor
	return prompt
end

function Parts.light(parent: BasePart, color: Color3, brightness: number, range: number)
	local light = Instance.new("PointLight")
	light.Name = "WarmDisplayGlow"
	light.Color, light.Brightness, light.Range = color, brightness, range
	light.Parent = parent
	return light
end

return Parts
