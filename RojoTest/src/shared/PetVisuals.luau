--!strict
local Visuals = {}
-- Imported pets share a 1.8-stud body width. Match the existing Watermelon
-- follower scale without shrinking bodies to fit wings, ears or decorations.
Visuals.FollowerBodyWidth = 2.8 * 1.8 / 2.14

-- MeshSize is engine-owned and cannot be hydrated by Rojo's property writes.
-- Hydrate a few templates at a time without making the map wait for the assets.
function Visuals.prepare()
	local run = game:GetService("RunService")
	assert(not run:IsRunning() or run:IsServer(), "Prepare pet meshes on the server")
	local assets = game:GetService("AssetService")
	local templates = script.Parent:WaitForChild("PetTemplates")
	local models = templates:GetChildren()
	local nextIndex, remaining = 1, #models
	templates:SetAttribute("Ready", remaining == 0)
	local function prepareModel(model: Instance)
		for _, part in model:GetDescendants() do
			if part:IsA("MeshPart") and part.MeshSize.Magnitude == 0 then
				local loaded = assets:CreateMeshPartAsync(Content.fromUri(part.MeshId))
				local size, frame, texture = part.Size, part.CFrame, part.TextureID
				local applied, failure = pcall(part.ApplyMesh, part, loaded)
				loaded:Destroy()
				assert(applied, failure)
				part.Size, part.CFrame, part.TextureID = size, frame, texture
				assert(part.MeshSize.Magnitude > 0, "Pet mesh has no dimensions")
			end
		end
	end
	for _ = 1, math.min(3, remaining) do
		task.defer(function()
			while nextIndex <= #models do
				local model = models[nextIndex]
				nextIndex += 1
				local ok, failure = pcall(function()
					prepareModel(model)
					return true
				end)
				model:SetAttribute("MeshReady", ok)
				if not ok then
					warn("[PetVisuals] " .. model.Name .. ": " .. tostring(failure))
				end
				remaining -= 1
			end
			if remaining == 0 then
				templates:SetAttribute("Ready", true)
			end
		end)
	end
end

function Visuals.template(id: string): Model?
	local templates = script.Parent:FindFirstChild("PetTemplates")
	local template = templates and templates:FindFirstChild(id)
	return if template and template:IsA("Model") then template else nil
end

function Visuals.create(id: string, diameter: number?): Model?
	local template = Visuals.template(id)
	if not template or template:GetAttribute("MeshReady") ~= true then
		return nil
	end
	local model = template:Clone()
	model.Name = "Pet_" .. id
	model:SetAttribute("PetId", id)
	local cf, size = model:GetBoundingBox()
	-- Center without inheriting a mesh part's import rotation.
	model.WorldPivot = CFrame.new(cf.Position)
	model:ScaleTo(model:GetScale() * (diameter or 2.8) / math.max(size.X, size.Y, size.Z))
	model:PivotTo(CFrame.identity)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		end
	end
	return model
end

function Visuals.follower(id: string): Model?
	local template = Visuals.template(id)
	if not template or template:GetAttribute("MeshReady") ~= true then
		return nil
	end
	local _, size = template:GetBoundingBox()
	return Visuals.create(id, math.max(size.X, size.Y, size.Z) * Visuals.FollowerBodyWidth / 1.8)
end

function Visuals.preview(parent, id, x, y, width, height): ViewportFrame?
	local model = Visuals.create(id, 2.8)
	if not model then
		return nil
	end
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "PetPreview"
	viewport.BackgroundTransparency = 1
	viewport.Position = UDim2.fromOffset(x, y)
	viewport.Size = UDim2.fromOffset(width, height)
	viewport.Ambient = Color3.new(0.8, 0.8, 0.8)
	viewport.LightColor = Color3.new(1, 1, 1)
	viewport.LightDirection = Vector3.new(-1, -1, -1)
	viewport.Active = false
	local world = Instance.new("WorldModel")
	world.Parent = viewport
	model.Parent = world
	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	local aspect = math.max(0.1, width / height)
	local distance = 1.65 / (math.tan(math.rad(17.5)) * math.min(1, aspect))
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.3, -distance), Vector3.zero)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	viewport.Parent = parent
	return viewport
end

function Visuals.applyVariant(model: Model, pet: any, portrait: boolean?)
	if not pet then
		return
	end
	require(script.Parent.PetVariantMeshes).apply(model, pet, portrait == true)
	model:SetAttribute("VariantKey", tostring(pet.form) .. ":" .. tostring(pet.mutation))
end
return Visuals
