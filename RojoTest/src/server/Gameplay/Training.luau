--!strict
-- The training loop runs ten times a second for every player in the server.
-- The lane models and their playable strips are cached in the player state when
-- the player joins, so the tick never builds a lane name and never walks the
-- arena tree again.
local TrainingMotion = require(game.ReplicatedStorage.Shared.TrainingMotion)
local Area = require(game.ReplicatedStorage.Shared.TrainingArea)
local Data = require(game.ReplicatedStorage.Shared.Core.ProfileData)
local Boost = require(game.ReplicatedStorage.Shared.Core.TrainingBoost)
local Course = require(game.ReplicatedStorage.Shared.Core.CourseProgress)
local Balance = require(game.ReplicatedStorage.Shared.Core.Balance)
local PremiumOffers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local WorldRefs = require(game.ReplicatedStorage.Shared.WorldRefs)

local Tutorial = require(game.ReplicatedStorage.Shared.Core.Tutorial)

local Training = {}

export type Context = {
	states: { [Player]: any },
	arenas: { [number]: any },
	Config: any,
	effect: RemoteEvent,
	publish: (Player, string?) -> (),
	startTraining: (Player, number) -> (),
	stopTraining: (Player, boolean?) -> (),
	throw: (Player, number?) -> (),
	kickTiming: any,
	inKickZone: (Player) -> boolean,
	arenaFor: (Player) -> any,
	rootFor: (Player) -> (any, any),
	multiplier: (any) -> number,
}

function Training.run(context: Context)
	for world, prices in Balance.LanePrices do
		local arena = context.arenas[world]
		local zone = arena and WorldRefs.training(arena)
		for index = 2, #prices do
			local upgrade = PremiumOffers.lane(world, index) ~= nil
			local lane = zone and zone:FindFirstChild("TrainingLane" .. (if upgrade then index - 1 else index))
			local pad = lane and lane:FindFirstChild("StartingPad")
			if not pad or not pad:IsA("BasePart") then
				continue
			end
			local price = prices[index]
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "UnlockTrainingLane"
			prompt.ActionText = "Unlock • " .. context.Config.format(price) .. " Wins"
			prompt.ObjectText = if upgrade then "64x Skill upgrade" else "Training lane " .. index
			prompt.MaxActivationDistance = 10
			prompt.RequiresLineOfSight = false
			prompt:SetAttribute("TrainingWorld", world)
			prompt:SetAttribute("TrainingIndex", index)
			prompt:AddTag("TrainingLaneUnlock")
			prompt.Parent = pad
			prompt.Triggered:Connect(function(player)
				local s = context.states[player]
				local root, hum = context.rootFor(player)
				if
					not s
					or s.data.world ~= world
					or not root
					or not hum
					or hum.Health <= 0
					or os.clock() < s.busyUntil
					or (root.Position - pad.Position).Magnitude > 12
					or player:GetAttribute("AdminFlight")
					or player:GetAttribute("DevPreviewWorld")
				then
					return
				end
				local _, notice = Data.unlockLane(s.data, index)
				if notice then
					context.publish(player, notice)
				end
			end)
		end
	end
	task.spawn(function()
		while true do
			task.wait(0.1)
			for player, s in context.states do
				if player:GetAttribute("AdminFlight") == true or player:GetAttribute("DevPreviewWorld") ~= nil then
					context.kickTiming.cancel(player)
					continue
				end
				context.kickTiming.validate(player)
				local pos, hum = context.rootFor(player)
				local laneIndex = nil
				if pos and hum and hum.Health > 0 and os.clock() >= s.busyUntil then
					local lanes = s.lanes and s.lanes[s.data.world]
					for i, def in context.Config.Lanes do
						local entry = lanes and lanes[i]
						local strip = entry and entry.strip
						if strip then
							if Area.contains(strip, pos.Position) then
								if Balance.trainingLaneUnlocked(s.data, i, def.rebirths) then
									laneIndex = i
								else
									if os.clock() > (s.lockNotice or 0) then
										local note = if PremiumOffers.lane(s.data.world, i)
											then "Unlock this premium lane at its entrance"
											elseif
												Balance.LanePrices[s.data.world]
											then "Unlock this lane at its starting pad"
											else "Need " .. Balance.laneRebirthRequirement(
												s.data.world,
												i,
												def.rebirths
											) .. " rebirths for this lane"
										context.publish(player, note)
										s.lockNotice = os.clock() + 4
									end
								end
								break
							end
						end
					end
				end
				if
					s.blockedLane
					and (
						laneIndex ~= s.blockedLane
						or (pos and s.blockedPosition and Area.repositioned(s.blockedPosition, pos.Position))
					)
				then
					s.blockedLane = nil
					s.blockedPosition = nil
				end
				if s.lane and laneIndex ~= s.lane then
					context.stopTraining(player)
				end
				if laneIndex and laneIndex ~= s.blockedLane and not s.lane and os.clock() >= (s.stopUntil or 0) then
					context.startTraining(player, laneIndex)
				end
				local serverNow = workspace:GetServerTimeNow()
				local contacts = 0
				while s.lane and s.nextTraining and serverNow >= s.nextTraining and contacts < 8 do
					local gainMultiplier = Balance.trainingLaneMultiplier(s.data, context.Config.Lanes, s.lane)
						* context.multiplier(s)
					local cycleGain = gainMultiplier
						* context.Config.Balance.TrainingSkillPerSecond
						* context.Config.TrainingCycle
					local gain, remainder = TrainingMotion.reward(cycleGain, s.lane, s.gainRemainder)
					s.gainRemainder = remainder
					if s.trainingHit == 1 then
						local free = s.trainingPendingBoostCycle == s.trainingCycle
						local multiplier = Boost.beginCycle(s, s.trainingCycle)
						if multiplier and not free then
							context.effect:FireClient(player, "TrainingBoost", {
								seed = s.trainingSeed,
								started = s.trainingStarted,
								cycle = s.trainingCycle,
								multiplier = multiplier,
							})
						end
					end
					local boosted = s.trainingBoostCycle == s.trainingCycle
					local boostMultiplier = if boosted then s.trainingBoostMultiplier else nil
					gain = Boost.reward(gain, s.trainingBoostCycle, s.trainingCycle, boostMultiplier)
					local beforeLevel = context.Config.level(s.data.skill, s.data.rebirths)
					Data.add(s.data, "skill", gain)
					Course.add(s.data, TrainingMotion.contactInterval(s.lane, s.trainingHit, s.trainingCycle))
					Tutorial.train(s.data, gain)
					local gainedLevels = math.max(0, context.Config.level(s.data.skill, s.data.rebirths) - beforeLevel)
					s.trainingLevelsGained = (s.trainingLevelsGained or 0) + gainedLevels
					context.effect:FireClient(player, "Train", {
						gain = gain,
						lane = s.lane,
						hit = s.trainingHit,
						boosted = boosted,
						boostMultiplier = boostMultiplier,
					})
					s.trainingHit += 1
					contacts += 1
					s.nextPublish = 0
					if s.trainingHit > TrainingMotion.hitCount(s.lane) then
						if Balance.LanePrices[s.data.world] and not PremiumOffers.lane(s.data.world, s.lane) then
							local key = tostring(s.data.world)
							s.data.worldPractice[key] = math.max(s.data.worldPractice[key] or 0, s.lane)
						end
						s.trainingHit = 1
						s.trainingCycle += 1
					end
					s.nextTraining = s.trainingStarted
						+ s.trainingCycle * context.Config.TrainingCycle
						+ TrainingMotion.hitTime(s.lane, s.trainingHit)
				end
				if
					s.auto
					and not s.kickTiming
					and not laneIndex
					and context.inKickZone(player)
					and os.clock() >= s.busyUntil
				then
					context.throw(player)
				end
				if os.clock() >= (s.nextPublish or 0) then
					s.nextPublish = os.clock() + 0.4
					context.publish(player)
				end
			end
		end
	end)
end

return Training
