--!strict
-- Save data contains only JSON values. This module has no engine dependencies.
local Migration = require("./PetMigration")
local Pets = require("./PetProgress")
local Balance = require("./Balance")
local Course = require("./CourseProgress")
local PremiumOffers = require("./PremiumOffers")
local Data = {}
-- Largest whole number represented exactly by a Luau number. Accrual and
-- loading share this cap, so a rejoin cannot change valid live counters.
Data.MaxProgress = 9007199254740991

function Data.bound(value: number): number
	return math.clamp(math.floor(value), 0, Data.MaxProgress)
end

function Data.add(data: any, key: string, amount: number)
	data[key] = Data.bound(data[key] + amount)
end

-- Every runtime path assumes at most 60 pets, so a stored profile with more
-- is trimmed on load instead of breaking the inventory limits later.
local MAX_PETS = 60

function Data.fresh(): any
	return {
		petMaterial = 0,
		challengeProgress = {},
		challengeClaims = {},
		skill = 0,
		wins = 0,
		rebirths = 0,
		best = 0,
		-- Robux spent on this game's products; the ДОНАТ leaderboard ranks it.
		donated = 0,
		tutorialStage = 0,
		tutorialSkill = 0,
		stone = "Pebble",
		stones = { Pebble = true },
		ballCollections = {},
		worldBest = {},
		worldLanes = {},
		worldPractice = {},
		trail = "None",
		trails = { None = true },
		pets = {},
		variants = {},
		indexClaims = {},
		discoveredPets = {}, -- Kinds obtained at least once, independent of stored copies.
		equipped = {},
		world = 1,
		oceanUnlocked = false,
		courseTime = {},
		perks = {},
		passGrants = {}, -- Durable one-time grants, independent of resettable perks.
		receipts = {},
		premiumPetPending = {},
		trainingBoosts = { ["67"] = 0, ["69"] = 0, ["144"] = 0 },
		settings = { sound = 100, music = 100, shake = true, effects = true, upgradeNotices = true },
		-- The strongest upgrade alert already shown per kind; each alert appears once.
		notices = { Training = 0, Rebirth = 0, Ball = 0, Trail = 0 },
		daily = 0,
		dailyCount = 0,
		lastSeen = 0,
		offlineRate = 0,
		offlinePending = 0,
	}
end

function Data.rememberPets(data: any)
	data.discoveredPets = data.discoveredPets or {}
	for _, pet in data.pets do
		data.discoveredPets[pet.id] = true
		Pets.remember(data, pet)
	end
end

function Data.resetProgress(input: any): any
	local fresh = Data.fresh()
	fresh.courseTime.football = 0
	fresh.courseVersion = Course.Version
	fresh.settings = table.clone(input.settings)
	-- Receipts and one-time bundle grants are accounting records, not benefits.
	fresh.receipts = input.receipts
	fresh.passGrants = table.clone(input.passGrants or {})
	if input.perks.StarterPack then
		fresh.passGrants.StarterPack = true
	end
	return fresh
end

function Data.finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function bounded(value: any, fallback: number, maximum: number): number
	return if Data.finite(value) then math.clamp(math.floor(value), 0, maximum) else fallback
end

local function flags(value: any): any
	local result = {}
	if type(value) == "table" then
		for key, enabled in value do
			if type(key) == "string" and #key <= 200 and enabled == true then
				result[key] = true
			end
		end
	end
	return result
end

function Data.changeWorld(data: any, destination: number)
	if destination == data.world then
		return
	end
	data.ballCollections[tostring(data.world)] = { stone = data.stone, stones = data.stones }
	local collection = data.ballCollections[tostring(destination)]
	data.stone = if collection then collection.stone else "Pebble"
	data.stones = if collection then collection.stones else { Pebble = true }
	data.ballCollections[tostring(destination)] = nil
	data.ballWorld = destination
	data.world = destination
end

function Data.unlockLane(data: any, index: number): (boolean, string?)
	local prices = Balance.LanePrices[data.world]
	local price = prices and prices[index]
	local key = tostring(data.world)
	local unlocked = data.worldLanes[key] or 1
	if not price or index <= unlocked then
		return false, nil
	end
	if index ~= unlocked + 1 or (data.worldPractice[key] or 0) < index - 1 then
		return false, "Complete a kick on lane " .. (index - 1) .. " here first"
	end
	if data.wins < price then
		return false, "Need " .. price .. " Wins"
	end
	data.wins -= price
	data.worldLanes[key] = index
	return true, "Training lane unlocked!"
end

local function ballCollection(input: any, catalog: any): any
	local stones = flags(input.stones)
	stones.Pebble = true
	local stone = input.stone
	if type(stone) ~= "string" or not catalog.stones[stone] or not stones[stone] then
		stone = "Pebble"
	end
	return { stone = stone, stones = stones }
end

function Data.normalize(input: any, catalog: any): any
	local data = Data.fresh()
	data.courseVersion = Course.Version
	if type(input) ~= "table" then
		return data
	end
	for _, key in
		{ "petMaterial", "skill", "wins", "rebirths", "best", "donated", "daily", "lastSeen", "offlinePending" }
	do
		data[key] = bounded(input[key], 0, Data.MaxProgress)
	end
	for _, world in { 1, 2 } do
		for _, goal in Balance.Challenges do
			local key = tostring(world) .. ":" .. goal.id
			data.challengeProgress[key] = bounded(
				if type(input.challengeProgress) == "table" then input.challengeProgress[key] else nil,
				0,
				goal.hits
			)
			if type(input.challengeClaims) == "table" and input.challengeClaims[key] == true then
				data.challengeClaims[key] = true
			end
		end
	end
	data.dailyCount = bounded(input.dailyCount, if data.daily > 0 then 1 else 0, 7)
	data.tutorialStage = bounded(input.tutorialStage, 0, 5)
	data.tutorialSkill = bounded(input.tutorialSkill, 0, 30)
	data.offlineRate = if Data.finite(input.offlineRate) then math.clamp(input.offlineRate, 0, Data.MaxProgress) else 0
	local activeBalls = ballCollection(input, catalog)
	local ballWorld = input.ballWorld
	if type(input.ballCollections) == "table" then
		for _, key in { "1", "2", "3" } do
			local collection = input.ballCollections[key]
			if type(collection) == "table" then
				data.ballCollections[key] = ballCollection(collection, catalog)
			end
		end
	end
	if ballWorld == 2 or ballWorld == 3 then
		data.ballCollections[tostring(ballWorld)] = activeBalls
		activeBalls = data.ballCollections["1"] or ballCollection({}, catalog)
	end
	data.stone, data.stones = activeBalls.stone, activeBalls.stones
	data.ballCollections["1"] = nil
	if type(input.worldBest) == "table" then
		for _, key in { "1", "2", "3" } do
			data.worldBest[key] = bounded(input.worldBest[key], 0, Data.MaxProgress)
		end
	end
	for _, key in { "2", "3" } do
		local lanes = if type(input.worldLanes) == "table" then input.worldLanes[key] else nil
		local practiced = if type(input.worldPractice) == "table" then input.worldPractice[key] else nil
		data.worldLanes[key] = math.max(1, bounded(lanes, 1, 7))
		data.worldPractice[key] = bounded(practiced, 0, data.worldLanes[key])
	end
	data.trails = flags(input.trails)
	data.trails.None = true
	if type(input.trail) == "string" and catalog.trails[input.trail] and data.trails[input.trail] then
		data.trail = input.trail
	end
	data.perks, data.receipts = flags(input.perks), flags(input.receipts)
	for id in flags(input.discoveredPets) do
		if catalog.pets[id] then
			data.discoveredPets[id] = true
			local record = if type(input.variants) == "table" then input.variants[id] else nil
			if type(record) == "table" then
				local seen = {}
				for _, key in { "Golden", "Diamond", "Rainbow", "Wind", "Frost", "Flame", "Storm", "Cosmic" } do
					if record[key] == true then
						seen[key] = true
					end
				end
				data.variants[id] = seen
			end
		end
	end
	for key in flags(input.indexClaims) do
		if Pets.Rewards[key] then
			data.indexClaims[key] = true
		end
	end
	data.passGrants = flags(input.passGrants)
	if data.perks.StarterPack then
		data.passGrants.StarterPack = true
	end
	if data.perks.AdminEggPending then
		data.adminEggPendingCount = math.max(1, bounded(input.adminEggPendingCount, 1, Data.MaxProgress))
	end
	local oceanBonusPending = bounded(input.adminEggBonusPendingCount, 0, Data.MaxProgress)
	if oceanBonusPending > 0 then
		data.adminEggBonusPendingCount = oceanBonusPending
	end
	local sunPending = bounded(input.sunVaultPendingCount, 0, Data.MaxProgress)
	if sunPending > 0 then
		data.sunVaultPendingCount = sunPending
	end
	if type(input.premiumPetPending) == "table" then
		for _, id in PremiumOffers.PetOrder do
			local count = bounded(input.premiumPetPending[id], 0, Data.MaxProgress)
			if count > 0 then
				data.premiumPetPending[id] = count
			end
		end
	end
	if type(input.trainingBoosts) == "table" then
		for key in data.trainingBoosts do
			data.trainingBoosts[key] = bounded(input.trainingBoosts[key], 0, 1000000)
		end
	end
	-- New sessions start in Football City. Keep portal access from older saves.
	data.oceanUnlocked = input.oceanUnlocked == true or input.unlockedWorld2 == true
	data.orbitalUnlocked = input.orbitalUnlocked == true
	local savedCourse = input.courseTime
	-- ProfileStore reconciles the empty table before normalization.
	if type(savedCourse) ~= "table" or savedCourse.football == nil then
		data.courseTime.football = Course.timeFromPower(1, data.skill)
		data.orbitalUnlocked = data.orbitalUnlocked or data.oceanUnlocked
		if data.oceanUnlocked and (input.world == 2 or input.world == 3) then
			data.courseTime.ocean = Course.timeFromPower(2, data.skill)
		end
	else
		for _, route in Course.Worlds do
			local value = savedCourse[route.key]
			local previousDuration = if input.courseVersion == Course.Version then route.seconds else route.oldSeconds
			data.courseTime[route.key] = if Data.finite(value)
				then math.clamp(value / previousDuration, 0, 1) * route.seconds
				else 0
		end
	end
	local seen = {}
	if type(input.pets) == "table" then
		for _, pet in ipairs(input.pets) do
			if #data.pets >= MAX_PETS then
				break
			end
			if
				type(pet) == "table"
				and type(pet.uid) == "string"
				and #pet.uid <= 100
				and not seen[pet.uid]
				and type(pet.id) == "string"
				and catalog.pets[pet.id]
			then
				local definition = catalog.pets[pet.id]
				seen[pet.uid] = true
				local safe = table.clone(pet)
				safe.boost = if Data.finite(pet.boost) then math.clamp(pet.boost, 1, 1e9) else 1
				safe.upgradeLevel = bounded(pet.upgradeLevel, 0, Migration.LegacyMaxLevel)
				safe.baseBoost = if Data.finite(pet.baseBoost) then math.clamp(pet.baseBoost, 1, 1e9) else nil
				local migrated = Migration.fields(safe, definition)
				if pet.variantVersion ~= 1 and safe.upgradeLevel > 0 then
					Data.add(data, "petMaterial", Migration.refund(safe.upgradeLevel))
				end
				table.insert(data.pets, {
					uid = pet.uid,
					locked = pet.locked == true,
					xp = bounded(pet.xp, 0, Pets.MaxXP),
					id = pet.id,
					name = definition.name,
					rarity = definition.rarity,
					boost = migrated.boost,
					eggId = migrated.eggId,
					sourceWorld = migrated.sourceWorld,
					balanceVersion = migrated.balanceVersion,
					upgradeLevel = migrated.upgradeLevel,
					baseBoost = migrated.baseBoost,
					form = migrated.form,
					mutation = migrated.mutation,
					craftRevision = migrated.craftRevision,
					variantVersion = migrated.variantVersion,
				})
			end
		end
	end
	-- Older saves have no discovery history: migrate the valid pets they hold.
	Data.rememberPets(data)
	if type(input.equipped) == "table" then
		local equipped = {}
		for _, uid in ipairs(input.equipped) do
			if type(uid) == "string" and seen[uid] and not equipped[uid] and #data.equipped < 3 then
				equipped[uid] = true
				table.insert(data.equipped, uid)
			end
		end
	end
	if type(input.notices) == "table" then
		for key in data.notices do
			local rank = input.notices[key]
			data.notices[key] = if Data.finite(rank) then math.clamp(rank, 0, Data.MaxProgress) else 0
		end
	end
	if type(input.settings) == "table" then
		for _, key in { "sound", "music" } do
			data.settings[key] = bounded(input.settings[key], 100, 100)
		end
		for _, key in { "shake", "effects", "upgradeNotices" } do
			if type(input.settings[key]) == "boolean" then
				data.settings[key] = input.settings[key]
			end
		end
	end
	return data
end

-- The old store is read only. Never import a profile still leased by an old server.
function Data.legacy(record: any, now: number): (any, string?)
	if record == nil then
		return nil, nil
	end
	if type(record) ~= "table" or type(record.data) ~= "table" then
		return nil, "Malformed legacy profile"
	end
	if record.owner ~= nil and (not Data.finite(record.expires) or record.expires > now) then
		return nil, "Legacy profile still has an active session"
	end
	return record.data, nil
end

return Data
