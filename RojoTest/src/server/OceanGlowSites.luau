--!strict
-- Mark existing shoreline landmarks for local bioluminescence, including streamed zones.
local Refs = require(game.ReplicatedStorage.Shared.WorldRefs)

local Sites = {}
local TAG = "OceanGlowSite"
local MARKER = "ShoreBioluminescence"
local kinds = { [5] = "Jelly", [6] = "Vent", [7] = "Abyss", [8] = "Pearl" }

type Candidate = { part: BasePart, position: Vector3, localPosition: Vector3, owner: Instance }

local function findCandidates(environment: Instance, field: BasePart, kind: string): { Candidate }
	local candidates: { Candidate } = {}
	for _, part in environment:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end
		local owner = part.Parent
		if not owner then
			continue
		end
		local crystal = owner.Name == "MintCrystals" and part.Name == "Body"
		local jelly = part.Name == "ColonyCap" or part.Name == "CrystalTip"
		local vent = owner.Name == "HydrothermalChimney" and part.Name == "MineralPlume"
		if not (if kind == "Jelly" then jelly elseif kind == "Vent" then vent else crystal) then
			continue
		end
		local height = if vent then 0.1 else part.Size.Y * (if crystal then 0.38 else 0.5)
		local position = part.CFrame:PointToWorldSpace(Vector3.new(0, height, 0))
		local localPosition = field.CFrame:PointToObjectSpace(position)
		if math.abs(localPosition.X) > field.Size.X / 2 + 5 then
			table.insert(candidates, { part = part, position = position, localPosition = localPosition, owner = owner })
		end
	end
	return candidates
end

function Sites.apply(world: Instance)
	for index = 5, 8 do
		local kind = kinds[index]
		local field = Refs.field(world, index)
		local zone = Refs.zone(world, index)
		local environment = zone and zone:FindFirstChild("Environment")
		if not field or not environment then
			continue
		end
		local candidates = findCandidates(environment, field, kind)
		local used: { [Instance]: boolean } = {}
		for _, side in { -1, 1 } do
			for slot, fraction in { 0.13, 0.36, 0.61, 0.86 } do
				local targetZ = field.Size.Z * (0.5 - fraction)
				local targetX = if kind == "Abyss" and (slot + side) % 2 == 0 then 135 else 82
				local best: Candidate? = nil
				local bestScore = math.huge
				for _, candidate in candidates do
					local position = candidate.localPosition
					if position.X * side < 0 or used[candidate.owner] then
						continue
					end
					local score = math.abs(position.Z - targetZ) + math.abs(math.abs(position.X) - targetX) * 0.8
					if kind == "Vent" then
						score -= math.min(position.Y, 50) * 0.37
					end
					if score < bestScore then
						best, bestScore = candidate, score
					end
				end
				if not best then
					continue
				end
				used[best.owner] = true
				local existing = best.part:FindFirstChild(MARKER)
				if existing then
					continue
				end
				local site = Instance.new("Attachment")
				site.Name = MARKER
				site.Position = best.part.CFrame:PointToObjectSpace(best.position)
				site:SetAttribute("GlowKind", kind)
				site:SetAttribute("GlowSide", side)
				site:SetAttribute("GlowPhase", slot * 0.27 + (if side == 1 then 0.15 else 0))
				site:AddTag(TAG)
				site.Parent = best.part
			end
		end
	end
end

return Sites
