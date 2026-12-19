--!strict
local Pets = require(game.ReplicatedStorage.Shared.Core.PetProgress)
-- Entry point of the gameplay server.
-- This module owns the remotes, the player states and the shared helpers and
-- hands an explicit context to every gameplay module in the Gameplay folder.
-- The modules never keep state of their own: everything they need is passed
-- in, so the flow of the data stays readable from here.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Config = require(ReplicatedStorage.Shared.GameConfig)
local BallVisuals = require(ReplicatedStorage.Shared.BallVisuals)
local WorldRefs = require(ReplicatedStorage.Shared.WorldRefs)
local BallPurchases = require(ReplicatedStorage.Shared.BallPurchases)
local TrainingMotion = require(ReplicatedStorage.Shared.TrainingMotion)
local Net = require(ReplicatedStorage.Shared.Net)
local Worlds = require(ReplicatedStorage.Shared.Worlds)
local LobbyRankings = require(script.Parent.LobbyRankings)
local AdminService = require(script.Parent.AdminService)
local Commerce = require(script.Parent.Gameplay.Commerce)
local Funnels = require(script.Parent.Gameplay.Funnels)
local FlightStreaming = require(script.Parent.FlightStreaming)
local Profiles = require(script.Parent.Services.ProfileService)
local ProfileData = require(ReplicatedStorage.Shared.Core.ProfileData)
local Tutorial = require(ReplicatedStorage.Shared.Core.Tutorial)
local PetNews = require(ReplicatedStorage.Shared.Core.PetNews)
local Snapshot = require(script.Parent.Gameplay.Snapshot)
local Commands = require(script.Parent.Gameplay.Commands)
local Receipts = require(script.Parent.Gameplay.Receipts)
local Training = require(script.Parent.Gameplay.Training)
local Session = require(script.Parent.Gameplay.Session)
local Throw = require(script.Parent.Gameplay.Throw)
local KickTiming = require(script.Parent.Gameplay.KickTiming)
local Prompts = require(script.Parent.Gameplay.Prompts)
local EggInteraction = require(script.Parent.Gameplay.EggInteraction)
local Lifecycle = require(script.Parent.Gameplay.Lifecycle)
local WorldTravel = require(script.Parent.Gameplay.WorldTravel)

local PetWorkshopStation = require(script.Parent.PetWorkshopStation)
local Game: any = {}
local started = false

function Game.start(map, world2: Instance?, world3: Instance?)
	if started then
		return
	end
	started = true
	local remote = Net.server()
	local action: any = assert(remote:FindFirstChild("Action")) :: RemoteEvent
	local update: any = assert(remote:FindFirstChild("Update")) :: RemoteEvent
	local effect: any = assert(remote:FindFirstChild("Effect")) :: RemoteEvent
	local states: { [Player]: any } = {}
	local admin
	-- The training lanes are cached once per arena: the hot loop then reads a
	-- ready reference instead of walking the arena tree on every tick. A lane
	-- that is missing is reported, because the training would stay silent
	-- otherwise.
	local function laneSet(arena, label: string)
		local set = {}
		local zone = WorldRefs.training(arena)
		for index in Config.Lanes do
			local lane = zone and zone:FindFirstChild("TrainingLane" .. index)
			local pad = lane and lane:FindFirstChild("StartingPad")
			local strip = lane and lane:FindFirstChild("TrainingStrip")
			if not lane then
				warn("[Ball] " .. label .. " has no training lane " .. index)
			elseif not pad then
				warn("[Ball] " .. label .. " training lane " .. index .. " has no starting pad")
			elseif not strip then
				warn("[Ball] " .. label .. " training lane " .. index .. " has no training strip")
			else
				set[index] = { lane = lane, pad = pad, strip = strip }
			end
		end
		return set
	end
	local arenas = { [1] = map, [2] = world2, [3] = world3 }
	local lanes = {}
	for index, arena in arenas do
		lanes[index] = laneSet(arena, arena.Name)
	end
	local function arenaFor(player: Player)
		local state = states[player]
		return (state and arenas[state.data.world]) or map
	end
	local function frameFor(player: Player)
		return Config.arenaFrame(arenaFor(player))
	end
	if RunService:IsStudio() then
		Game.studioState = function(player)
			return states[player]
		end
	end
	local fresh = ProfileData.fresh
	local function rootFor(player: Player): (BasePart?, Humanoid?)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		return root :: BasePart?, hum :: Humanoid?
	end
	local function standingHeight(root: BasePart, hum: Humanoid)
		return root.Size.Y / 2 + (hum.RigType == Enum.HumanoidRigType.R6 and 2 or hum.HipHeight)
	end
	local function releasePose(s: any)
		local pose = s.pose
		if pose then
			if pose.root.Parent then
				pose.root.Anchored = pose.anchored
			end
			if pose.hum.Parent then
				pose.hum.AutoRotate = pose.autoRotate
			end
			s.pose = nil
		end
	end
	local function stopTraining(player: Player, block: boolean?)
		local s = states[player]
		if not s then
			return
		end
		if s.activeShot then
			s.activeShot = nil
			s.busyUntil = 0
			FlightStreaming.stop(player)
			effect:FireClient(player, "ShotCancelled")
		end
		if block then
			s.blockedLane = s.lane
			local root = rootFor(player)
			s.blockedPosition = root and root.Position
		end
		if s.lane then
			s.nextPublish = 0
		end
		s.lane = nil
		s.trainingStarted = nil
		s.trainingSeed = nil
		s.trainingBoostCycle = nil
		s.trainingBoostOffer = nil
		s.trainingBoostMultiplier = nil
		s.trainingPendingBoostCycle = nil
		s.trainingPendingBoostMultiplier = nil
		s.trainingLevelsGained = nil
		s.nextTraining = nil
		s.trainingHit = nil
		s.trainingCycle = nil
		local char = player.Character
		if char then
			char:SetAttribute("TrainingLane", nil)
			char:SetAttribute("TrainingStarted", nil)
			char:SetAttribute("TrainingSeed", nil)
		end
		releasePose(s)
	end
	local function lockPose(s: any, root: BasePart, hum: Humanoid, cf: CFrame)
		releasePose(s)
		s.pose = { root = root, hum = hum, anchored = root.Anchored, autoRotate = hum.AutoRotate }
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = cf
		root.Anchored = true
		hum.AutoRotate = false
	end
	local function laneEntry(s: any, index: number)
		local set = s.lanes and s.lanes[s.data.world]
		return set and set[index]
	end
	local function startTraining(player: Player, index: number)
		local s = states[player]
		local root, hum = rootFor(player)
		if not s or not root or not hum then
			return
		end
		local entry = laneEntry(s, index)
		local lane = entry and entry.lane
		local pad = entry and entry.pad
		if not lane or not pad then
			return
		end
		-- Training is an overlay on normal locomotion. Never anchor, reposition,
		-- zero velocity or take AutoRotate away from the player's movement controller.
		releasePose(s)
		s.lane = index
		s.trainingStarted = workspace:GetServerTimeNow()
		s.trainingSeed = math.random(1, 2147483646)
		s.trainingBoostCycle = nil
		s.trainingBoostOffer = nil
		s.trainingBoostMultiplier = nil
		s.trainingPendingBoostCycle = nil
		s.trainingPendingBoostMultiplier = nil
		s.trainingLevelsGained = 0
		s.trainingHit = 1
		s.trainingCycle = 0
		s.nextTraining = s.trainingStarted + TrainingMotion.hitTime(index, 1)
		s.nextPublish = 0
		local character = player.Character :: Model
		character:SetAttribute("TrainingLane", index)
		character:SetAttribute("TrainingStarted", s.trainingStarted)
		character:SetAttribute("TrainingSeed", s.trainingSeed)
	end
	-- The friend counts live for a minute: every lookup is a web request and
	-- Roblox throttles them, so the same pair is not asked twice in a minute
	-- and the count of a player is reused while it is fresh.
	local FRIEND_TTL = 60
	local friendCounts: { [number]: { count: number, at: number } } = {}
	local friendPairs: { [string]: { friend: boolean, at: number } } = {}

	local function friends(player: Player): number
		local cachedCount = friendCounts[player.UserId]
		if cachedCount and os.clock() - cachedCount.at < FRIEND_TTL then
			return cachedCount.count
		end
		-- The stale entries are dropped here: a player that left must not keep
		-- a row in the cache forever.
		for staleKey, staleEntry in friendCounts do
			if os.clock() - staleEntry.at >= FRIEND_TTL then
				friendCounts[staleKey] = nil
			end
		end
		for staleKey, staleEntry in friendPairs do
			if os.clock() - staleEntry.at >= FRIEND_TTL then
				friendPairs[staleKey] = nil
			end
		end
		local count = 0
		local failed = 0
		for _, p in Players:GetPlayers() do
			if p ~= player then
				-- The pair is keyed by the two user ids in a fixed order: a
				-- friendship is the same from both sides.
				local key = player.UserId < p.UserId and (player.UserId .. ":" .. p.UserId)
					or (p.UserId .. ":" .. player.UserId)
				local pair = friendPairs[key]
				local friend = false
				if pair and os.clock() - pair.at < FRIEND_TTL then
					friend = pair.friend
				else
					local ok, result = pcall(player.IsFriendsWithAsync, player, p.UserId)
					if ok then
						friend = result
						friendPairs[key] = { friend = friend, at = os.clock() }
					else
						-- The request was throttled: the pair is not counted
						-- and the refresh says so once.
						failed += 1
					end
				end
				if friend then
					count += 1
				end
			end
		end
		if failed > 0 then
			warn("[Ball] the friend check of " .. player.Name .. " failed for " .. failed .. " player(s)")
		end
		friendCounts[player.UserId] = { count = count, at = os.clock() }
		return count
	end
	local function multiplier(state: any)
		local d = state.data
		return Config.Balance.trainingMultiplier(
			d,
			BallPurchases.trainingBonus(d),
			state.friends,
			Worlds[d.world].reward
		)
	end
	local function inKickZone(player)
		if player:GetAttribute("AdminFlight") == true or player:GetAttribute("DevPreviewWorld") ~= nil then
			return false
		end
		local p, h = rootFor(player)
		if not p or not h or h.Health <= 0 then
			return false
		end
		return Config.inKickZone(arenaFor(player), p.Position)
	end
	local snapshotContext = {
		states = states,
		multiplier = multiplier,
		inKickZone = inKickZone,
		arenaFor = arenaFor,
	}
	local function publish(player: Player, notice: string?, forceInventory: boolean?)
		local s = states[player]
		if not s or not player.Parent then
			return
		end
		local payload = Snapshot.build(snapshotContext, player, notice, forceInventory)
		Funnels.progress(player, s)
		update:FireClient(player, payload)
		if payload.inventory then
			s.sentInventoryVersion = s.inventoryVersion
		end
		local d = s.data
		local leader: any = player:FindFirstChild("leaderstats")
		if leader then
			leader.Skill.Value = math.floor(d.skill)
			leader.Wins.Value = math.floor(d.wins)
			leader.Rebirths.Value = d.rebirths
		end
		player:SetAttribute("SkippingWorld", d.world)
	end
	local function save(player: Player, release: boolean?, receiptId: string?)
		local s = states[player]
		if not s then
			return false
		end
		if release then
			Profiles:Release(player, s)
			return true
		end
		return Profiles:Save(player, s, receiptId)
	end
	-- The pet list and the equipped slots travel to the client only when they
	-- changed, so the version is bumped by everything that touches them.
	local function equipBest(s: any)
		local d = s.data
		-- All hatch, reserved paid-pet and developer-grant paths equip here.
		ProfileData.rememberPets(d)
		local sorted: { { uid: string, boost: number } } = table.clone(d.pets)
		table.sort(sorted, function(a, b)
			return Pets.boost(a) > Pets.boost(b)
		end)
		d.equipped = {}
		for i = 1, math.min(3, #sorted) do
			table.insert(d.equipped, sorted[i].uid)
		end
		s.inventoryVersion += 1
	end
	local function hatch(player: Player, id: string, count: number?, testing: boolean?)
		local s = states[player]
		local d = s.data
		local egg = Config.find(Config.eggsForWorld(d.world), id)
		local arena = arenas[d.world]
		if not egg or not arena then
			return
		end
		local amount = count == 3 and 3 or 1
		if testing then
			assert(require(script.Parent.AdminAccess).isAuthorized(player.UserId), "Admin hatch requires authorization")
		elseif not s.purchasePolicyReady then
			publish(player, "Checking egg availability. Please try again shortly.")
			return
		elseif player:GetAttribute("DevPreviewWorld") ~= nil or player:GetAttribute("AdminFlight") == true then
			return
		end
		if os.clock() < s.busyUntil then
			publish(player, "Wait for your throw to finish")
			return
		end
		if #d.pets + amount > 60 then
			publish(player, "Pet storage full (60). Delete a pet first.")
			return
		end
		local requiredDistance = Config.eggRequiredDistance(id)
		if not testing and not Config.Balance.shopUnlocked(d, requiredDistance) then
			publish(player, "Reach " .. Config.format(requiredDistance) .. " m with a manual kick here")
			return
		end
		local cost = if testing then 0 else Config.eggCost(egg, d.world)
		if d.wins < cost * amount then
			publish(player, "Need " .. Config.format(cost * amount) .. " Wins")
			return
		end
		if not testing then
			local root, hum = rootFor(player)
			if not root or not hum or hum.Health <= 0 then
				publish(player, "Wait for your character to respawn")
				return
			end
			local destination = EggInteraction.destination(arena, id, standingHeight(root, hum))
			if not destination then
				publish(player, "This egg is unavailable right now")
				return
			end
			stopTraining(player)
			s.stopUntil = os.clock() + 0.6
			root.CFrame = destination
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
		local eggPool = Config.eggPets(id, d.world)
		local repeatHatch = false
		for _, pet in eggPool do
			if d.discoveredPets[pet.id] then
				repeatHatch = true
				break
			end
		end
		d.wins -= cost * amount
		local hatched = {}
		for _ = 1, amount do
			local chosen = if s.paidRandomRestricted then eggPool[1] else Config.rollEggPet(id, nil, d.world)
			local pet = {
				uid = HttpService:GenerateGUID(false),
				id = chosen.id,
				name = chosen.name,
				boost = Config.eggPetBoost(egg, chosen.boost, d.world),
				eggId = id,
				sourceWorld = d.world,
				balanceVersion = Config.Balance.Version,
				upgradeLevel = 0,
				rarity = chosen.rarity,
			}
			table.insert(d.pets, pet)
			table.insert(hatched, pet)
		end
		equipBest(s)
		Tutorial.hatched(d)
		effect:FireClient(player, "Hatch", PetNews.mark(d.pets, hatched :: { any }), repeatHatch)
		publish(player)
	end
	local function purchaseItem(player: Player, list: any, ownedKey: string, equippedKey: string, id: string)
		local s = states[player]
		local d = s.data
		local item = Config.find(list, id)
		if not item then
			return
		end
		if not d[ownedKey][id] then
			if d.wins < item.cost then
				publish(player, "Need " .. Config.format(item.cost) .. " Wins")
				return
			end
			d.wins -= item.cost
			d[ownedKey][id] = true
		end
		d[equippedKey] = id
		publish(player, item.name .. " equipped!")
	end
	local function rebirth(player: Player, skip: boolean?)
		local s = states[player]
		if os.clock() < s.busyUntil then
			publish(player, "Wait for your throw to finish")
			return false
		end
		local level, requiredLevel = Config.rebirthProgress(s.data.skill, s.data.rebirths)
		if not skip and level < requiredLevel then
			publish(player, "Reach Level " .. requiredLevel .. " to rebirth (Level " .. level .. " now)")
			return false
		end
		stopTraining(player, true)
		s.data.skill = 0
		ProfileData.add(s.data, "rebirths", 1)
		-- The Rebirth reveal names the new multiplier; no second text notice.
		effect:FireClient(player, "Rebirth", { rebirths = s.data.rebirths })
		publish(player)
		return true
	end
	local travelContext = {
		states = states,
		arenas = arenas,
		rootFor = rootFor,
		stopTraining = stopTraining,
		publish = publish,
		effect = effect,
	}
	local throw = Throw.build({
		states = states,
		effect = effect,
		FlightStreaming = FlightStreaming,
		publish = publish,
		stopTraining = stopTraining,
		lockPose = lockPose,
		releasePose = releasePose,
		rootFor = rootFor,
		arenaFor = arenaFor,
		frameFor = frameFor,
		inKickZone = inKickZone,
		multiplier = multiplier,
		armReefShot = WorldTravel.reefShot(travelContext),
	})
	if RunService:IsStudio() then
		Game.studioThrow = throw
		Game.studioPublish = publish
	end
	local kickTiming = KickTiming.build({
		states = states,
		effect = effect,
		publish = publish,
		rootFor = rootFor,
		inKickZone = inKickZone,
		preparePose = function(s: any, player: Player, root: BasePart, hum: Humanoid)
			local direction = frameFor(player).LookVector
			local stance, position =
				BallVisuals.kickLaunch(root, hum, direction, arenaFor(player), s.data.world, s.data.stone)
			lockPose(s, root, hum, stance)
			return direction, position
		end,
		releasePose = releasePose,
		throw = throw,
	})
	local receiptContext = {
		states = states,
		Config = Config,
		save = save,
		publish = publish,
		effect = effect,
		equipBest = equipBest,
		rebirth = rebirth,
	}
	local function claimPending(player: Player)
		Receipts.claimPending(receiptContext, player)
	end
	local commerce = Commerce.new({ states = states, save = save, publish = publish, effect = effect })
	Commands.install({
		action = action,
		effect = effect,
		rootFor = rootFor,
		states = states,
		publish = publish,
		kickTiming = kickTiming,
		hatch = hatch,
		purchaseItem = purchaseItem,
		rebirth = rebirth,
		equipBest = equipBest,
		stopTraining = stopTraining,
		claimPending = claimPending,
		promptPurchase = function(player: Player, key: string, source: string)
			commerce:prompt(player, key, source)
		end,
		travelWorld = WorldTravel.build(travelContext),
	})
	Receipts.install(receiptContext)
	Prompts.install({
		states = states,
		Config = Config,
		effect = effect,
		kickTiming = kickTiming,
		publish = publish,
		stopTraining = stopTraining,
		arenaFor = arenaFor,
		rootFor = rootFor,
		promptPurchase = function(player: Player, key: string)
			commerce:prompt(player, key, "Stand")
		end,
	}, map, world2, world3)
	local workshop = { states = states, rootFor = rootFor, arenaFor = arenaFor, effect = effect }
	PetWorkshopStation.connect(workshop, map)
	if world2 then
		PetWorkshopStation.connect(workshop, world2)
	end
	if world3 then
		PetWorkshopStation.connect(workshop, world3)
	end
	-- The training lanes are cached once per arena: the hot loop then reads a
	-- ready reference instead of walking the arena tree on every tick.
	Training.run({
		states = states,
		arenas = arenas,
		Config = Config,
		effect = effect,
		publish = publish,
		startTraining = startTraining,
		stopTraining = stopTraining,
		throw = throw,
		kickTiming = kickTiming,
		inKickZone = inKickZone,
		arenaFor = arenaFor,
		rootFor = rootFor,
		multiplier = multiplier,
	})
	local sessionContext = {
		states = states,
		Config = Config,
		publish = publish,
		stopTraining = stopTraining,
		rootFor = rootFor,
		arenaFor = arenaFor,
		friends = friends,
		Profiles = Profiles,
		LobbyRankings = LobbyRankings,
		FlightStreaming = FlightStreaming,
		lanes = lanes,
		claimPending = claimPending,
		restorePurchases = function(player: Player)
			commerce:restore(player)
		end,
	}
	local function setup(player)
		Session.setup(sessionContext, player)
	end
	admin = AdminService.new({
		save = save,
		states = states,
		map = map,
		remotes = remote,
		effect = effect,
		publish = publish,
		stopTraining = stopTraining,
		rootFor = rootFor,
		arenaFor = arenaFor,
		fresh = fresh,
		equipBest = equipBest,
		hatch = hatch,
		throw = throw,
	})
	if RunService:IsStudio() then
		Game.admin = admin
	end
	Lifecycle.install({
		states = states,
		setup = setup,
		save = save,
		stopTraining = stopTraining,
		friends = friends,
		admin = admin,
		FlightStreaming = FlightStreaming,
	})
	LobbyRankings.start(map, states, world2, world3)
	print("StoneSkipping ready: 7 lanes, 8 biomes, pets, trails, gifts, rebirths")
end

return Game
