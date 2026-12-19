--!strict
local Pets = {}
Pets.MaxLevel = 50
Pets.Rewards = { ["25"] = 5, ["50"] = 10, ["75"] = 20, ["100"] = 40 } :: { [string]: number }
Pets.Synergies = {
	Frost = { rgb = { 102, 228, 255 }, skill = 1.15, label = "+15% Skill" },
	Flame = { rgb = { 255, 140, 66 }, power = 1.15, label = "+15% Power" },
	Storm = { rgb = { 184, 153, 255 }, wins = 1.15, label = "+15% Wins" },
	Wind = { rgb = { 125, 255, 177 }, distance = 1.1, label = "+10% Distance" },
	Cosmic = { rgb = { 255, 137, 231 }, skill = 1.1, power = 1.1, distance = 1.1, wins = 1.1, label = "+10% All" },
} :: { [string]: any }
function Pets.threshold(level: number): number
	return (level - 1) * (level + 4)
end
Pets.MaxXP = Pets.threshold(Pets.MaxLevel)
function Pets.level(pet: any): number
	return math.clamp(math.floor((math.sqrt(25 + 4 * (pet.xp or 0)) - 3) / 2), 1, Pets.MaxLevel)
end
function Pets.boost(pet: any): number
	return 1 + math.max(0, pet.boost - 1) * (1 + 0.01 * (Pets.level(pet) - 1))
end
function Pets.find(data: any, uid: string): any
	for _, p in data.pets do
		if p.uid == uid then
			return p
		end
	end
	return nil
end
function Pets.team(data: any, slots: { string }?): (number, string?, number)
	local add = 0
	local match: string? = nil
	local lowest, weak = math.huge, 0
	local ids = slots or data.equipped
	for i, id in ids do
		local p = Pets.find(data, id)
		if not p then
			return 0, nil, 0
		end
		local boost = Pets.boost(p)
		add += boost - 1
		if boost < lowest then
			lowest, weak = boost, i
		end
		if i == 1 then
			match = p.mutation
		elseif match ~= p.mutation then
			match = nil
		end
	end
	return add, if #ids == 3 and match and Pets.Synergies[match] then match else nil, weak
end
function Pets.bonuses(data: any): any
	local _, id = Pets.team(data)
	return if id then Pets.Synergies[id] else nil
end
function Pets.compare(data: any, uid: string): (number, number, string?, string?)
	local add, active, weak = Pets.team(data)
	local nextTeam = table.clone(data.equipped)
	local at = table.find(nextTeam, uid)
	local removed: string? = nil
	if at then
		table.remove(nextTeam, at)
	elseif #nextTeam < 3 then
		table.insert(nextTeam, uid)
	elseif weak > 0 then
		removed = nextTeam[weak]
		nextTeam[weak] = uid
	end
	local after, new = Pets.team(data, nextTeam)
	local function value(n: number, synergy: string?): number
		return (1 + n) * (if synergy then Pets.Synergies[synergy].skill or 1 else 1)
	end
	return value(add, active), value(after, new), removed, new
end
function Pets.replace(data: any, uid: string, expected: string): boolean
	if #data.equipped ~= 3 or table.find(data.equipped, uid) or not Pets.find(data, uid) then
		return false
	end
	local _, _, weak = Pets.team(data)
	if weak == 0 or data.equipped[weak] ~= expected then
		return false
	end
	data.equipped[weak] = uid
	return true
end
function Pets.earn(data: any, team: { string }, perfect: number): (boolean, { any })
	local changed = false
	local levels = {}
	for _, uid in team do
		local pet = Pets.find(data, uid)
		if pet and (pet.xp or 0) < Pets.MaxXP then
			local before = Pets.level(pet)
			pet.xp = math.min(Pets.MaxXP, (pet.xp or 0) + 1 + perfect)
			changed = true
			if Pets.level(pet) > before then
				table.insert(levels, { uid = uid, name = pet.name, level = Pets.level(pet) })
			end
		end
	end
	return changed, levels
end
function Pets.remember(data: any, pet: any)
	data.variants = data.variants or {}
	if (pet.form and pet.form ~= "Normal") or pet.mutation then
		local seen = data.variants[pet.id] or {}
		if pet.form and pet.form ~= "Normal" then
			seen[pet.form] = true
		end
		if pet.mutation then
			seen[pet.mutation] = true
		end
		data.variants[pet.id] = seen
	end
end
-- Egg pools shared between worlds count only once.
function Pets.count(config: any, seen: any): (number, number)
	local ids = {}
	local got, total = 0, 0
	for world = 1, 3 do
		for _, egg in config.eggsForWorld(world) do
			for _, pet in config.eggPets(egg.id, world) do
				if not ids[pet.id] then
					ids[pet.id] = true
					total += 1
					if seen[pet.id] then
						got += 1
					end
				end
			end
		end
	end
	return got, total
end
function Pets.claim(data: any, config: any, key: string): number
	local reward = Pets.Rewards[key]
	if not reward or data.indexClaims[key] then
		return 0
	end
	local got, total = Pets.count(config, data.discoveredPets)
	if total == 0 or got * 100 < total * assert(tonumber(key)) then
		return 0
	end
	data.indexClaims[key] = true
	return reward
end
return Pets
