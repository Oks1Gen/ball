--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- Equipped pets follow the player as small world models.
-- The follower list is rebuilt only when the equipped set changes, so the
-- render loop never allocates a model.
local PetVisuals = require(game.ReplicatedStorage.Shared.PetVisuals)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local PetFlameEffects = require(script.Parent.PetFlameEffects)
local PremiumAura = require(script.Parent.PremiumPetAura)
local FormAura = require(script.Parent.PetFormAura)
local MutationAura = require(script.Parent.PetMutationAura)

local TeamEffects = require(script.Parent.PetTeamEffects)
local Progress = require(game.ReplicatedStorage.Shared.Core.PetProgress)
local Followers = {}
local C = Color3.fromRGB
local white, dark = C(255, 255, 255), P.Midnight
local TAU = 2 * math.pi

export type Context = {
	effectsFolder: Folder,
	effects: (() -> boolean)?,
}

export type Handle = {
	refresh: ({ string }, { any }) -> (),
	update: (BasePart?, number) -> (),
	kick: () -> (),
	levelUp: ({ any }) -> (),
	destroy: () -> (),
}

function Followers.mount(context: Context): Handle
	local followers: { Model } = {}
	local signature = ""
	local teamFx: any = nil
	local rowWidth = 0
	local models: { [string]: Model } = {}
	local fire: { [Model]: PetFlameEffects.Handle } = {}
	local auras: { [Model]: PremiumAura.Handle } = {}
	local forms: { [Model]: FormAura.Handle } = {}
	local mutations: { [Model]: MutationAura.Handle } = {}
	local bases: { [Model]: CFrame } = {}
	local lastFrame: number? = nil
	local lastRoot: BasePart? = nil
	local stride = 0
	local runBlend = 0
	local missingRoot = false

	local function makePart(name: string, size: Vector3, color: Color3, parent: Instance): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = parent
		return p
	end

	local function petModel(def: any): Model
		local imported = PetVisuals.follower(def.visual or def.id)
		if imported then
			imported:SetAttribute("ImportedVisual", true)
			imported.Parent = context.effectsFolder
			return imported
		end
		local m = Instance.new("Model")
		m.Name = "Pet_" .. def.id
		local body = makePart("Body", Vector3.new(2.4, 2.2, 2.2), def.color, m)
		local function piece(name: string, size: Vector3, pos: Vector3, color: Color3)
			local p = makePart(name, size, color, m)
			p.Position = pos
			return p
		end
		local earHeight = def.id == "Bunny" and 2.2 or 0.7
		for _, side in { -1, 1 } do
			piece("Ear", Vector3.new(0.6, earHeight, 0.6), Vector3.new(side * 0.8, 1 + earHeight / 2, 0), def.color)
			local eye = piece("Eye", Vector3.new(0.55, 0.7, 0.13), Vector3.new(side * 0.55, 0.22, -1.13), white)
			eye.Shape = Enum.PartType.Ball
			local pupil = piece("Pupil", Vector3.new(0.24, 0.4, 0.12), Vector3.new(side * 0.55, 0.16, -1.22), dark)
			pupil.Shape = Enum.PartType.Ball
		end
		piece("Nose", Vector3.new(0.3, 0.2, 0.14), Vector3.new(0, -0.3, -1.16), P.EarthShade)
		if def.id == "Dragon" then
			for _, side in { -1, 1 } do
				local wing = piece(
					"Wing",
					Vector3.new(1.5, 0.2, 1.8),
					Vector3.new(side * 1.8, 0.3, 0.4),
					def.color:Lerp(white, 0.25)
				)
				wing.CFrame *= CFrame.Angles(0, 0, side * 0.4)
			end
		end
		m.PrimaryPart = body
		m:ScaleTo(PetVisuals.FollowerBodyWidth / body.Size.X)
		m.Parent = context.effectsFolder
		return m
	end

	local function clear()
		if teamFx then
			teamFx.destroy()
			teamFx = nil
		end
		for _, model in followers do
			local effect = fire[model]
			if effect then
				effect.destroy()
			end
			model:Destroy()
		end
		followers = {}
		models = {}
		fire = {}
		auras = {}
		forms = {}
		mutations = {}
		bases = {}
		signature = ""
		rowWidth = 0
	end

	return {
		refresh = function(equipped: { string }, pets: { any })
			local parts = {}
			local inventory: { [string]: any } = {}
			local importedReady: { [string]: boolean } = {}
			for _, pet in pets do
				inventory[pet.uid] = pet
			end
			for _, id in equipped do
				local pet = inventory[id]
				local def = pet and Config.pet(pet.id)
				local template = def and PetVisuals.template(def.visual or def.id)
				importedReady[id] = template ~= nil and template:GetAttribute("MeshReady") == true
				table.insert(
					parts,
					id
						.. ":"
						.. (pet and (pet.id .. ":" .. tostring(pet.form) .. ":" .. tostring(pet.mutation) .. ":" .. math.floor(
							Progress.level(pet) / 10
						)) or "missing")
						.. (if importedReady[id] then ":mesh" else "")
				)
			end
			local key = table.concat(parts, ",")
			if key == signature then
				return
			end
			signature = key
			if teamFx then
				teamFx.destroy()
			end
			local previous = models
			models = {}
			followers = {}
			for _, id in equipped do
				local pet = inventory[id]
				local def = pet and Config.pet(pet.id)
				if def and not models[id] then
					local retained = previous[id]
					local model: Model
					if
						retained
						and retained:GetAttribute("PetId") == def.id
						and (retained:GetAttribute("ImportedVisual") == true) == importedReady[id]
						and retained:GetAttribute("VariantKey")
							== tostring(pet.form) .. ":" .. tostring(pet.mutation)
					then
						model = retained
						previous[id] = nil
					else
						model = petModel(def)
						PetVisuals.applyVariant(model, pet)
						model:SetAttribute("PetId", def.id)
						local _, size = model:GetBoundingBox()
						model:SetAttribute("FollowerWidth", size.X)
						model:SetAttribute("FollowerHeight", size.Y)
						local form = FormAura.mount(model, pet)
						if form then
							forms[model] = form
						end
						local mutation = pet.mutation and MutationAura.mount(model, pet.mutation)
						if mutation then
							mutations[model] = mutation
						end
						if def.id == "FlameCat" then
							fire[model] = PetFlameEffects.mount(model, mutation ~= nil)
						end
						local aura = PremiumAura.mount(model, def.id)
						if aura then
							auras[model] = aura
						end
					end
					models[id] = model
					table.insert(followers, model)
				end
			end
			for _, model in previous do
				local effect = fire[model]
				if effect then
					effect.destroy()
				end
				fire[model], auras[model], bases[model] = nil, nil, nil
				forms[model] = nil
				mutations[model] = nil
				model:Destroy()
			end
			teamFx = TeamEffects.mount(followers, { pets = pets, equipped = equipped })
			rowWidth = math.max(0, #followers - 1) * 0.65
			for _, model in followers do
				rowWidth += (model:GetAttribute("FollowerWidth") :: number?) or 2
			end
		end,
		update = function(root: BasePart?, now: number)
			if not root then
				if teamFx then
					teamFx.update(false, now)
				end
				lastRoot, lastFrame = nil, nil
				runBlend, stride = 0, 0
				table.clear(bases)
				missingRoot = true
				for _, effect in fire do
					effect.hide()
				end
				for _, aura in auras do
					aura.hide()
				end
				for _, form in forms do
					form.hide()
				end
				for _, mutation in mutations do
					mutation.hide()
				end
				for _, model in followers do
					if not fire[model] then
						for _, part in model:GetDescendants() do
							if part:IsA("BasePart") then
								part.LocalTransparencyModifier = 1
							end
						end
					end
				end
				return
			end
			if missingRoot then
				missingRoot = false
				for _, model in followers do
					if not fire[model] then
						for _, part in model:GetDescendants() do
							if part:IsA("BasePart") then
								part.LocalTransparencyModifier = 0
							end
						end
					end
				end
			end
			local dt = lastFrame and math.clamp(now - lastFrame, 0, 0.1) or 1 / 60
			lastFrame = now
			local rootChanged = lastRoot ~= root
			lastRoot = root
			local velocity = root.AssemblyLinearVelocity
			local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
			local moving = math.clamp((speed - 1.5) / 10.5, 0, 1)
			runBlend += (moving - runBlend) * (1 - math.exp(-dt * 16))
			stride = (stride + dt * (1.65 + 0.45 * moving)) % 1
			local followAlpha = 1 - math.exp(-dt * 10)
			local enabled = not context.effects or context.effects()
			if teamFx then
				teamFx.update(enabled, now)
			end
			local edge = -rowWidth / 2
			for i, model in followers do
				local width = (model:GetAttribute("FollowerWidth") :: number?) or 2
				local x = edge + width / 2
				edge += width + 0.65
				local height = (model:GetAttribute("FollowerHeight") :: number?) or 2.8
				local target = root.CFrame * CFrame.new(x, -0.9 + (height - 2.8) / 2, 4.5)
				local effect = fire[model]
				if effect and speed < 1.5 then
					local position = target.Position
					target = CFrame.lookAt(position, Vector3.new(root.Position.X, position.Y, root.Position.Z))
				end
				local previous = bases[model]
				local snap = rootChanged or not previous or (previous.Position - target.Position).Magnitude > 60
				local base = if previous and not snap then previous:Lerp(target, followAlpha) else target
				bases[model] = base

				-- Layer the gait on the smoothed formation so following does not damp each hop.
				local phase = stride * TAU + (i - 1) * 0.85
				local idle = math.sin(now * 3 + i)
				local hop = (0.5 - 0.5 * math.cos(phase)) ^ 0.8
				local lift = idle * 0.07 * (1 - runBlend) + hop * 0.5 * runBlend
				local pitch = (math.cos(phase) * 0.07 - 0.035) * runBlend
				local roll = idle * 0.018 * (1 - runBlend) + math.sin(phase) * 0.15 * runBlend
				local yaw = math.sin(phase) * 0.08 * runBlend
				if effect then
					if snap then
						model:PivotTo(base)
					end
					local effectLift, effectPitch = effect.update(now, enabled)
					lift += effectLift
					pitch += effectPitch
				end
				local pose = (base + Vector3.yAxis * lift) * CFrame.Angles(pitch, yaw, roll)
				model:PivotTo(pose)
				local form = forms[model]
				local mutation = mutations[model]
				if mutation then
					mutation.update(pose, now + i * 0.53, enabled, snap)
				end
				if form then
					form.update(pose, now, enabled, snap)
				end
				local aura = auras[model]
				if aura then
					aura.update(pose, now, enabled)
				end
			end
		end,
		levelUp = function(levels)
			task.delay(0.25, function()
				if context.effects and not context.effects() then
					return
				end
				for _, info in levels do
					local model = models[info.uid]
					if model then
						TeamEffects.flash(model, info.level)
					end
				end
			end)
		end,
		kick = function()
			if context.effects and not context.effects() then
				return
			end
			if teamFx then
				teamFx.kick()
			end
			for _, effect in fire do
				effect.kick()
			end
			for _, aura in auras do
				aura.kick()
			end
		end,
		destroy = clear,
	}
end

return Followers
