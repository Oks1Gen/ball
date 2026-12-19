-- Run in Studio Play (Client). No profile requests or inventory changes.
local player = game.Players.LocalPlayer
local shared = game.ReplicatedStorage.Shared
local visuals = require(shared.PetVisuals)
local skins = require(shared.PetVariantMeshes)
local fx = require(player.PlayerScripts.Client.Controllers.PetFormAura)
local counts = { templates = 0, world = 0, portrait = 0, mutated = 0 }
local templates = shared:WaitForChild("PetTemplates")
assert(templates:GetAttribute("Ready"), "Wait for pet template hydration")
for _, src in templates:GetChildren() do
	counts.templates += 1
	local body = assert(skins.body(src))
	local original = body.Color
	for _, form in { "Golden", "Diamond", "Rainbow" } do
		local pet = { form = form }
		local m = assert(visuals.follower(src.Name), src.Name)
		visuals.applyVariant(m, pet)
		local a = assert(fx.mount(m, pet))
		a.update(m:GetPivot(), 1, true, true)
		local c = m.FormOutline.FillColor
		a.update(m:GetPivot(), 2, true, false)
		assert(m.FormOutline.FillColor ~= c, src.Name)
		assert(m:FindFirstChild("FormLight", true).Enabled and m:FindFirstChild("FormHalo", true).Enabled)
		assert((m:FindFirstChild("PrismRibbon", true) ~= nil) == (form == "Rainbow"))
		a.update(m:GetPivot(), 3, false, false)
		assert(not m:FindFirstChild("FormLight", true).Enabled and m.FormOutline.Enabled)
		assert(not m:FindFirstChild("FormHalo", true).Enabled)
		counts.world += 1
		m:Destroy()
		local u = assert(visuals.create(src.Name))
		local frame = Instance.new("ViewportFrame")
		visuals.applyVariant(u, pet, true)
		assert(u:FindFirstChild("FormGlaze", true) and skins.portrait(frame, form))
		u:Destroy()
		frame:Destroy()
		counts.portrait += 1
		pet.mutation = "Storm"
		local mm = assert(visuals.follower(src.Name))
		visuals.applyVariant(mm, pet)
		local h = assert(fx.mount(mm, pet))
		h.update(mm:GetPivot(), 2, true, true)
		assert(mm.FormOutline.OutlineColor == Color3.fromRGB(175, 120, 255))
		h.hide()
		mm:Destroy()
		counts.mutated += 1
	end
	assert(body.Color == original and not src:FindFirstChild("FormGlaze", true))
	if counts.templates % 8 == 0 then
		task.wait()
	end
end
assert(counts.templates > 0)
return counts
