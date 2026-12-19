--!strict
local Pets = require(game.ReplicatedStorage.Shared.Core.PetProgress)
-- The Update payload has two independent parts.
-- `data` carries the progress that changes on every tick and travels with it.
-- `inventory` carries the pet list and the equipped slots and is sent only
-- when the inventory changed, so 60 pets are not re-sent 2.5 times a second.
-- This module reads the state it is given and never mutates it: the caller
-- owns the inventory versions.
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local AdminAccess = require(script.Parent.Parent.AdminAccess)
local ReturnRewards = require(game.ReplicatedStorage.Shared.Core.ReturnRewards)
local Course = require(game.ReplicatedStorage.Shared.Core.CourseProgress)

local Snapshot = {}

export type Context = {
	states: { [Player]: any },
	multiplier: (any) -> number,
	inKickZone: (Player) -> boolean,
	arenaFor: (Player) -> any,
}

function Snapshot.build(context: Context, player: Player, notice: string?, forceInventory: boolean?): any
	local s = context.states[player]
	local d = s.data
	local level, rebirthRequiredLevel, rebirthProgress = Config.rebirthProgress(d.skill, d.rebirths)
	local view = table.clone(d)
	local synergy = Pets.bonuses(d)
	local arena = context.arenaFor(player)
	local distance =
		Config.shotDistance(Course.power(d) * (if synergy then synergy.power or 1 else 1), 1, d.world, arena)
	if synergy and synergy.distance then
		distance = math.min(math.floor(distance * synergy.distance), Config.shotLimit(d.world, arena))
	end
	view.receipts = nil
	view.passGrants = nil
	view.pets = nil
	view.equipped = nil
	view.variants = nil
	view.ballCollections = nil
	local payload: any = {
		data = view,
		welcome = { claimed = s.welcomeClaimed == true, skill = d.offlinePending },
		dailyReward = ReturnRewards.calendar(d, os.time()),
		level = level,
		multiplier = context.multiplier(s),
		canThrow = context.inKickZone(player) and os.clock() >= s.busyUntil,
		throwReady = os.clock() >= s.busyUntil,
		rebirthRequiredLevel = rebirthRequiredLevel,
		rebirthProgress = rebirthProgress,
		rebirthReady = level >= rebirthRequiredLevel,
		training = s.lane,
		trainingStarted = s.trainingStarted,
		trainingSeed = s.trainingSeed,
		trainingLevelsGained = s.trainingLevelsGained or 0,
		shotDistance = distance,
		courseProgress = Course.fraction(d, d.world),
		auto = s.auto,
		friendBoost = s.friends * 10,
		elapsed = math.floor(os.clock() - s.joined),
		gifts = s.gifts,
		notice = notice,
		nextLevel = Config.threshold(math.min(level + 1, rebirthRequiredLevel), d.rebirths),
		levelStart = Config.threshold(level, d.rebirths),
		isAdmin = AdminAccess.isAuthorized(player.UserId),
		paidRandomRestricted = s.paidRandomRestricted ~= false,
		purchasePolicyReady = s.purchasePolicyReady == true,
	}
	-- The inventory travels only when it changed. A forced snapshot sends it
	-- anyway, so a client that lost its cache can ask for the pets again.
	if forceInventory or s.inventoryVersion ~= s.sentInventoryVersion then
		payload.inventory = { pets = d.pets, equipped = d.equipped, variants = d.variants }
	end
	return payload
end

return Snapshot
