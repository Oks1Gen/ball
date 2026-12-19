--!strict
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")

local data = script.Parent.OceanTrainingMeshes
local Signs = require(script.Parent.TrainingLaneSigns)
local ModelArt = {}
local OPTIONS = { CollisionFidelity = Enum.CollisionFidelity.Box }

local function import(source: StringValue, name: string, origin: CFrame, scale: Vector3): MeshPart
	local center = source:GetAttribute("Center")
	assert(typeof(center) == "Vector3", "Missing lane mesh center")
	local compressed = EncodingService:Base64Decode(buffer.fromstring(source.Value))
	local bytes = EncodingService:DecompressBuffer(compressed, Enum.CompressionAlgorithm.Zstd)
	local vertexCount = buffer.readu16(bytes, 0)
	local normalCount = buffer.readu16(bytes, 2)
	local colorCount = buffer.readu16(bytes, 4)
	local faceCount = buffer.readu16(bytes, 6)
	local cornerColors = source:GetAttribute("CornerColors") == true
	local stride = if cornerColors then 18 else 13
	local vertexOffset = 8
	local normalOffset = vertexOffset + vertexCount * 6
	local colorOffset = normalOffset + normalCount * 3
	local faceOffset = colorOffset + colorCount * 3
	assert(buffer.len(bytes) == faceOffset + faceCount * stride, "Invalid lane mesh data")
	local editable = assert(AssetService:CreateEditableMesh(), "Lane mesh memory unavailable")
	local ok, part = pcall(function()
		local vertices, normals, colors = table.create(vertexCount), table.create(normalCount), table.create(colorCount)
		for i = 1, vertexCount do
			local offset = vertexOffset + (i - 1) * 6
			vertices[i] = editable:AddVertex(
				Vector3.new(
					buffer.readi16(bytes, offset),
					buffer.readi16(bytes, offset + 2),
					buffer.readi16(bytes, offset + 4)
				) / 1000
			)
		end
		for i = 1, normalCount do
			local offset = normalOffset + (i - 1) * 3
			local normal = Vector3.new(
				buffer.readi8(bytes, offset),
				buffer.readi8(bytes, offset + 1),
				buffer.readi8(bytes, offset + 2)
			)
			normals[i] = editable:AddNormal(if normal.Magnitude > 0 then normal.Unit else Vector3.yAxis)
		end
		for i = 1, colorCount do
			local offset = colorOffset + (i - 1) * 3
			colors[i] = editable:AddColor(
				Color3.fromRGB(
					buffer.readu8(bytes, offset),
					buffer.readu8(bytes, offset + 1),
					buffer.readu8(bytes, offset + 2)
				),
				1
			)
		end
		local faceNormals, faceColors = table.create(3), table.create(3)
		for i = 0, faceCount - 1 do
			local offset = faceOffset + i * stride
			local face = editable:AddTriangle(
				vertices[buffer.readu16(bytes, offset) + 1],
				vertices[buffer.readu16(bytes, offset + 2) + 1],
				vertices[buffer.readu16(bytes, offset + 4) + 1]
			)
			local flatColor = if cornerColors then nil else colors[buffer.readu8(bytes, offset + 12) + 1]
			for corner = 1, 3 do
				faceNormals[corner] = normals[buffer.readu16(bytes, offset + 4 + corner * 2) + 1]
				faceColors[corner] = flatColor or colors[buffer.readu16(bytes, offset + 10 + corner * 2) + 1]
			end
			editable:SetFaceNormals(face, faceNormals)
			editable:SetFaceColors(face, faceColors)
			if i % 1000 == 999 then
				task.wait()
			end
		end
		editable:RemoveUnused()
		local result, content = AssetService:CreateDataModelContentAsync(Content.fromObject(editable))
		assert(result == Enum.CreateContentResult.Success, "Lane mesh content: " .. tostring(result))
		return AssetService:CreateMeshPartAsync(content, OPTIONS)
	end)
	editable:Destroy()
	if not ok then
		error(part)
	end
	part.Name = name
	part.Anchored, part.CastShadow = true, name ~= "Glow" and name ~= "RailGlow"
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Color, part.Material = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
	part.Size *= scale
	part.CFrame = origin * CFrame.new(center * scale)
	if name == "Glow" then
		part.Material = Enum.Material.Neon
	elseif name == "RailGlow" then
		part.Material, part.Transparency = Enum.Material.Neon, 1
	elseif name == "Pearl" then
		part.Reflectance = 0.13
	elseif name:sub(1, 5) == "Jelly" then
		part.Reflectance, part.Transparency = 0.09, 0.08
	end
	return part
end

ModelArt.createPart = import

local function cleanFallback(lane: Model, scenery: Model, detail: Model)
	local rails = lane:FindFirstChild("LaneTrimFallback")
	if rails then
		rails:Destroy()
	end
	local origin = scenery:GetPivot()
	local jellies = {}
	local pearl = detail:FindFirstChild("Pearl")
	for _, object in scenery:GetDescendants() do
		if object:IsA("Model") and object.Name == "MoonJelly" then
			local side = origin:PointToObjectSpace(object:GetPivot().Position).X
			jellies[if side < -1 then "JellyLeft" elseif side > 1 then "JellyRight" else "JellyCenter"] = object
		elseif object:IsA("BasePart") and object:GetAttribute("ReferenceFallback") == true then
			if object:FindFirstChildWhichIsA("Attachment") or object:FindFirstChildWhichIsA("Light") then
				object.Transparency, object.CastShadow = 1, false
				object:SetAttribute("PartRole", "TrainingEffectAnchor")
				object:SetAttribute("Purpose", "Hosts the existing training lane lights and particles")
				if object.Name == "TrainingPearl" and pearl and pearl:IsA("BasePart") then
					object.CFrame = pearl.CFrame
					local light = object:FindFirstChildWhichIsA("PointLight")
					if light then
						light.Enabled = false
					end
				elseif object.Name == "HotVentMouth" then
					local p = origin:PointToObjectSpace(object.Position)
					local position = if p.X < -1
						then Vector3.new(-2.87, 5.34, 1.35)
						elseif p.X > 1 then Vector3.new(2.87, 4.79, 1.42)
						else Vector3.new(0.13, 7.21, 1.66)
					object.CFrame = origin * CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2)
				end
			else
				object:Destroy()
			end
		end
	end
	for name, dancer in jellies do
		local jelly = detail:FindFirstChild(name)
		if jelly and jelly:IsA("BasePart") then
			jelly.Parent = dancer
		end
	end
end

function ModelArt.apply(lane: Model)
	local index = lane:GetAttribute("ReferenceLane")
	local scale = lane:GetAttribute("ReferenceScale")
	local scenery = lane:FindFirstChild("GoalScenery")
	if typeof(index) ~= "number" or typeof(scale) ~= "Vector3" or not scenery or not scenery:IsA("Model") then
		return
	end
	local detail = Instance.new("Model")
	detail.Name = "ReferenceDecoration"
	local origin = lane:GetPivot()
	local prefix = "Lane" .. index
	local ok, err = pcall(function()
		local required = { "Sculpture", "Railwork", "RailOrnaments", "RailGlow" }
		for _, label in required do
			local source = data:FindFirstChild(prefix .. label)
			assert(source and source:IsA("StringValue"), "Missing " .. prefix .. label)
			import(source, label, origin, scale).Parent = detail
		end
		for _, label in { "Pearl", "Glow", "JellyCenter", "JellyLeft", "JellyRight" } do
			local source = data:FindFirstChild(prefix .. label)
			if source and source:IsA("StringValue") then
				import(source, label, origin, scale).Parent = detail
			end
		end
	end)
	if not ok or not lane:IsDescendantOf(workspace) then
		detail:Destroy()
		if not ok then
			warn("[OceanTrainingModel] " .. lane:GetFullName() .. " " .. tostring(err))
		end
		return
	end
	detail.WorldPivot = origin
	local bounds, size = detail:GetBoundingBox()
	local crestTop = bounds.Position.Y + size.Y / 2 + (if index == 5 then 0.19 else 0)
	lane:SetAttribute("ReferenceCrestTop", crestTop)
	cleanFallback(lane, scenery, detail)
	detail.Parent = lane
	local owner = lane.Parent
	if owner then
		Signs.alignOceanCrest(owner, crestTop)
	end
end

return ModelArt
