--!strict
local P = require(script.Parent.PremiumOfferParts)
local Offers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local Phoenix = {}
local V, C = Vector3.new, Color3.fromRGB

local function fallback(model: Model)
	local amber, cream = C(241, 161, 41), C(255, 218, 112)
	local flame, coal = C(234, 84, 40), C(38, 23, 45)
	P.block(model, "Sunstone body", CFrame.identity, V(1.76, 1.49, 1.51), amber)
	P.block(model, "Ivory chest", CFrame.new(0, -0.31, -0.76), V(1.16, 0.60, 0.12), cream)
	P.block(model, "Gold beak", CFrame.new(0, -0.13, -0.88), V(0.30, 0.24, 0.32), amber, nil, Enum.PartType.Ball)
	P.block(
		model,
		"Rising flame crest",
		CFrame.new(0, 0.82, -0.06) * CFrame.Angles(0, 0, -0.20),
		V(0.36, 0.84, 0.32),
		flame,
		Enum.Material.Neon
	)
	for _, side in { -1, 1 } do
		P.block(model, "Obsidian eye", CFrame.new(side * 0.47, 0.19, -0.77), V(0.29, 0.32, 0.17), coal)
		P.block(model, "Eye catchlight", CFrame.new(side * 0.47 - 0.042, 0.247, -0.86), V(0.074, 0.078, 0.026), cream)
		for i = 1, 3 do
			local from = V(side * 0.83, i * 0.16 - 0.52, 0.13 + i * 0.06)
			local to = V(side * (1.35 + i * 0.18), 0.22 + i * 0.23, 0.51)
			P.rod(model, "Phoenix wing feather", from, to, 0.24, if i == 2 then cream else flame)
		end
	end
end

function Phoenix.install(templates: Instance)
	local id = Offers.SunPet.id
	if templates:FindFirstChild(id) then
		return
	end
	local template = Instance.new("Model")
	template.Name = id
	local ok, failure = pcall(function()
		P.mesh(template, id, CFrame.identity, Vector3.one)
		local light = P.mesh(template, id .. "Glow", CFrame.identity, Vector3.one)
		light.Material, light.CastShadow = Enum.Material.Neon, false
	end)
	if not ok then
		template:ClearAllChildren()
		fallback(template)
		warn("[Sunforge Phoenix] Using part model: " .. tostring(failure))
	end
	template:SetAttribute("MeshReady", true)
	template.Parent = templates
end

return Phoenix
