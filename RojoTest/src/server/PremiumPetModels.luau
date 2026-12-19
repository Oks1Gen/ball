--!strict
local Offers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local Parts = require(script.Parent.PremiumOfferParts)
local Models = {}

function Models.install(templates: Instance)
	-- AdminEgg has its own receipt queue. Only share the model loader.
	local ids = table.clone(Offers.PetOrder)
	table.insert(ids, 1, "AdminDragon")
	for _, id in ids do
		if templates:FindFirstChild(id) then
			continue
		end
		local model = Instance.new("Model")
		model.Name = id
		local ok, failure = pcall(function()
			local body = Parts.mesh(model, id .. "Body", CFrame.identity, Vector3.one)
			body.Name = "Body"
			if id == "AdminDragon" or Offers.isSunOrPearlPet(id) then
				-- The exported cube is centered at (0, 0, 1.05) in Blender.
				-- Mesh bounds also include asymmetric fins, tails and crests.
				local center = Instance.new("Attachment")
				center.Name = "HatchBodyCenter"
				center.Position = body.CFrame:PointToObjectSpace(Vector3.new(0, 1.05, 0))
				center.Parent = body
			end
			local inlay = Parts.mesh(model, id .. "Glow", CFrame.identity, Vector3.one)
			inlay.Name, inlay.Material, inlay.CastShadow = "Luminous details", Enum.Material.Neon, false
			local aura = Parts.mesh(model, id .. "Aura", CFrame.identity, Vector3.one)
			aura.Name, aura.Material, aura.CastShadow = "PremiumAura", Enum.Material.Neon, false
			if id == "AdminDragon" then
				local function detail(name: string, tint: Color3)
					local part = Parts.mesh(model, id .. name, CFrame.identity, Vector3.one)
					part.Name, part.Color = name, tint
					part.Material, part.CastShadow = Enum.Material.Neon, false
				end
				detail("Tip", Color3.new(1, 1, 1))
				for index, color in require(game.ReplicatedStorage.Shared.DragonSignal).colors do
					detail("Edge" .. index, color)
				end
			end
		end)
		if ok then
			model:SetAttribute("MeshReady", true)
			model.Parent = templates
		else
			model:Destroy()
			warn("[Premium Pets] " .. id .. ": " .. tostring(failure))
		end
	end
end

return Models
