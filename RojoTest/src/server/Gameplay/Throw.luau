--!strict
local StrikeStyle = require(game.ReplicatedStorage.Shared.Core.StrikeStyle)
local Pets = require(game.ReplicatedStorage.Shared.Core.PetProgress)
-- The shot: aim, kick, fly the stone through the bounces and pay the reward
-- on the last contact. The distance, the award and the skill gain are all
-- computed here, never taken from the client.
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local BallVisuals = require(game.ReplicatedStorage.Shared.BallVisuals)
local Worlds = require(game.ReplicatedStorage.Shared.Worlds)
local Refs = require(game.ReplicatedStorage.Shared.WorldRefs)
local ShotFeedback = require(game.ReplicatedStorage.Shared.ShotFeedback)
local ShotMotion = require(game.ReplicatedStorage.Shared.ShotMotion)
local Data = require(game.ReplicatedStorage.Shared.Core.ProfileData)
local Course = require(game.ReplicatedStorage.Shared.Core.CourseProgress)
local Zones = require(game.ReplicatedStorage.Shared.Core.ZoneProgression)
local ShotZones = require(script.Parent.ShotZones)
local Timing = require(game.ReplicatedStorage.Shared.Core.KickTiming)
local Perfect = require(game.ReplicatedStorage.Shared.Core.PerfectKick)
local Sequence = require(game.ReplicatedStorage.Shared.Core.KickSequence)
local SuperKick = require(game.ReplicatedStorage.Shared.Core.SuperKick)
local ReefGoalShot = require(game.ReplicatedStorage.Shared.Core.ReefGoalShot)
local Challenges = require(game.ReplicatedStorage.Shared.Core.Challenges)
local Tutorial = require(game.ReplicatedStorage.Shared.Core.Tutorial)

local Access = require(script.Parent.Parent.AdminAccess)

local Throw = {}

export type Context = {
	states: { [Player]: any },
	effect: RemoteEvent,
	FlightStreaming: any,
	publish: (Player, string?) -> (),
	stopTraining: (Player, boolean?) -> (),
	lockPose: (any, any, any, CFrame) -> (),
	releasePose: (any) -> (),
	rootFor: (Player) -> (any, any),
	arenaFor: (Player) -> any,
	frameFor: (Player) -> any,
	inKickZone: (Player) -> boolean,
	multiplier: (any) -> number,
	rollSuperKick: (() -> number)?,
	armReefShot: ((Player, () -> boolean) -> (() -> Vector3?)?)?,
}

local function reefCrossing(
	arena: Instance,
	start: Vector3,
	direction: Vector3,
	distance: number,
	ballRadius: number
): { alpha: number, position: Vector3, center: Vector3 }?
	local surface = Refs.shotPortalSurface(arena)
	if not surface then
		return nil
	end
	local frame = surface.CFrame
	local localStart = frame:PointToObjectSpace(start)
	local travel = frame:VectorToObjectSpace(direction) * (distance / Config.DistancePerStud)
	local alpha, x =
		ReefGoalShot.crossing(localStart.X, localStart.Z, travel.X, travel.Z, surface.Size.X / 2, ballRadius)
	if not alpha or not x or alpha <= (ShotMotion.BounceCount - 1) / ShotMotion.BounceCount then
		return nil
	end
	return {
		alpha = alpha,
		position = frame:PointToWorldSpace(Vector3.new(x, -surface.Size.Y * 0.17, 0)),
		center = frame.Position,
	}
end

function Throw.build(context: Context): (Player, number?, number?, number?) -> ()
	local random = Random.new()
	local roll = context.rollSuperKick or function(): number
		return random:NextInteger(1, SuperKick.Odds)
	end
	return function(player: Player, adminDistance: number?, timingMultiplier: number?, perfectCount: number?)
		local s = context.states[player]
		if not s or s.paidRebirthWaiting or os.clock() < s.busyUntil then
			return
		end
		if not context.inKickZone(player) then
			context.publish(player, "Go to the orange KICK ZONE")
			return
		end
		local d = s.data
		local trail = Config.find(Config.Trails, d.trail)
		if adminDistance then
			assert(Access.isAuthorized(player.UserId), "Admin throw requires authorization")
		end
		local timing = if adminDistance
			then 1
			else math.clamp(timingMultiplier or 1, Timing.MinCombined, Timing.MaxCombined)
		s.kickTiming = nil
		local perfect = if adminDistance then 0 else math.clamp(perfectCount or 0, 0, 2)
		local cinematic = timingMultiplier ~= nil and adminDistance == nil
		local team = table.clone(d.equipped)
		local synergy = if not adminDistance then Pets.bonuses(d) else nil
		local shotPower = Course.power(d) * (if synergy then synergy.power or 1 else 1)
		local feedback = ShotFeedback.profile(shotPower, 1, d.world, timing, perfect)
		context.stopTraining(player)
		local root, hum = context.rootFor(player)
		if not root or not hum then
			return
		end
		local direction = context.frameFor(player).LookVector
		-- Keep the authoritative launch position; only turn towards the course.
		local arena = context.arenaFor(player)
		local stance, startPosition, groundY = BallVisuals.kickLaunch(root, hum, direction, arena, d.world, d.stone)
		local limit = Config.shotLimit(d.world, arena, startPosition)
		local referenceStart = if d.world == 2 then startPosition else nil
		local distance = adminDistance or Config.shotDistance(shotPower, timing, d.world, arena, referenceStart)
		distance =
			math.min(if synergy and synergy.distance then math.floor(distance * synergy.distance) else distance, limit)
		local baseDuration = Config.shotDuration(distance, d.world, feedback.intensity)
		local duration = if cinematic then Sequence.flightDuration(baseDuration, perfect) else baseDuration
		local windup = if cinematic then Sequence.windup(perfect) else Perfect.windup(perfect)
		local superKickSlope: number? = nil
		local preview = if cinematic
				and s.nextSuperKick
				and Access.isAuthorized(player.UserId)
			then SuperKick.scene(s.nextSuperKick)
			else nil
		if cinematic and (preview or SuperKick.winsRoll(roll())) then
			distance, superKickSlope = SuperKick.flight(distance, duration, limit)
			duration = SuperKick.FlightDuration
			windup = SuperKick.Windup
		end
		local landingHold = if superKickSlope then SuperKick.LandingHold else Sequence.LandingHold
		local returnDuration = if cinematic then Sequence.returnDuration(distance / Config.DistancePerStud) else 0
		context.lockPose(s, root, hum, stance)
		local startedAt = workspace:GetServerTimeNow()
		local shot = {}
		local character = player.Character
		s.activeShot = shot
		if preview then
			s.nextSuperKick = nil
		end
		local function isCurrent(): boolean
			return context.states[player] == s
				and s.data == d
				and s.activeShot == shot
				and player.Character == character
				and hum.Health > 0
		end
		-- World1 scores from a fixed reference but launches from the player's actual
		-- spot on the apron. A max-range shot uses the remaining physical runway
		-- to reach the physical gate plane, with its original score and rewards.
		local canEnterReef = cinematic and superKickSlope == nil and (d.world == 1 or d.world == 2)
		local reefDistance = if canEnterReef
			then ReefGoalShot.flightDistance(distance, Config.shotLimit(d.world, arena), limit)
			else distance
		local crossing = if canEnterReef and context.armReefShot
			then reefCrossing(arena, startPosition, direction, reefDistance, Config.ballDiameter(d.world) / 2)
			else nil
		local hoverAt = if crossing then windup + duration * SuperKick.timeAt(crossing.alpha, superKickSlope) else 0
		local reefAt = ReefGoalShot.entryTime(hoverAt)
		local commitReef = if crossing and context.armReefShot then context.armReefShot(player, isCurrent) else nil
		local shotCycle = windup + duration + (if cinematic then landingHold + returnDuration + 0.12 else 0.7)
		s.busyUntil = os.clock() + shotCycle
		if commitReef then
			s.busyUntil = os.clock() + reefAt + 3.6
		end
		-- Keep the player at the launch spot through the over-the-shoulder hold.
		local poseTime = if superKickSlope then windup + duration + landingHold + returnDuration else windup + 0.48
		task.delay(poseTime, function()
			if commitReef or context.states[player] ~= s or s.activeShot ~= shot then
				return
			end
			if s.pose and s.pose.root == root and not s.lane then
				context.releasePose(s)
			end
			if superKickSlope then
				s.activeShot = nil
			end
		end)
		local award = math.max(1, math.floor(distance / Config.Balance.WinsPerDistance))
		award = math.floor(
			award
				* trail.boost
				* (d.perks.DoubleWins and 2 or 1)
				* (1 + s.friends * 0.1)
				* Worlds[d.world].winsReward
				* (if synergy then synergy.wins or 1 else 1)
		)
		local manual = cinematic and not preview
		s.perfectCombo = StrikeStyle.nextCombo(s.perfectCombo, perfect, manual)
		local info = {
			combo = if manual then s.perfectCombo else 0,
			trio = synergy ~= nil and not preview,
			element = if not adminDistance and not preview then StrikeStyle.element(d) else nil,
			userId = player.UserId,
			distance = distance,
			duration = duration,
			feedback = feedback,
			windup = windup,
			perfectCount = perfect,
			timingMultiplier = timing,
			stone = d.stone,
			trail = d.trail,
			world = d.world,
			startedAt = startedAt,
			startPosition = startPosition,
			direction = direction,
			groundY = groundY,
			returnDuration = returnDuration,
			superKickSlope = superKickSlope,
			superKickPreview = if preview then preview.id else nil,
			reefGoal = if crossing and commitReef
				then {
					position = crossing.position,
					center = crossing.center,
					hoverAt = hoverAt,
					at = reefAt,
					distance = reefDistance,
					destination = d.world + 1,
				}
				else nil,
		}
		info.zoneCrossings = ShotZones.crossings(arena, info)
		local skillMultiplier = Config.Balance.trainingMultiplier(d, 0, s.friends, Worlds[d.world].reward)
		context.FlightStreaming.start(player, info, function()
			return context.states[player] == s
				and s.data == d
				and player.Character == character
				and hum.Health > 0
				and os.clock() < s.busyUntil
		end)
		context.effect:FireAllClients("Throw", info)
		context.publish(player)
		-- Preview uses the live pose, streaming and release clock, but cannot
		-- grant skill, wins, course time, challenges or a personal record.
		if preview then
			return
		end
		for contact = 1, ShotMotion.BounceCount do
			local delay = if commitReef and contact == ShotMotion.BounceCount
				then reefAt
				else ShotMotion.contactTime(contact, duration, windup, superKickSlope)
			task.delay(delay, function()
				if not isCurrent() then
					return
				end
				local gain = Config.shotBounceGain(skillMultiplier)
				Data.add(d, "skill", gain)
				context.effect:FireClient(
					player,
					"ShotBounce",
					{ gain = gain, contact = contact, distance = distance * contact / ShotMotion.BounceCount }
				)
				if contact == ShotMotion.BounceCount then
					if not superKickSlope and not commitReef then
						s.activeShot = nil
					end
					local zone = Zones.reached(info.zoneCrossings, 1)
					local zoneMultiplier = Zones.multiplier(zone)
					local finalAward = Zones.award(award, zone)
					if info.world == 2 and distance == limit then
						local field = Refs.field(arena, 8)
						local goal = field and field.CFrame:PointToObjectSpace(startPosition)
						if goal and math.abs(goal.X) <= field.Size.X / 2 then
							arena:SetAttribute("OceanPearlOpenedUntil", workspace:GetServerTimeNow() + 8)
						end
					end
					Data.add(d, "wins", finalAward)
					if not adminDistance then
						Course.add(d, shotCycle)
						local changed, levels = Pets.earn(d, team, perfect)
						if changed then
							s.inventoryVersion += 1
						end
						if #levels > 0 then
							context.effect:FireClient(player, "PetLevelUp", levels)
						end
					end
					if cinematic and not superKickSlope then
						local key = tostring(info.world)
						d.worldBest[key] = Data.bound(math.max(d.worldBest[key] or 0, distance))
					end
					Tutorial.shot(d, timingMultiplier ~= nil and adminDistance == nil)
					local ready =
						Challenges.shot(d, info.world, zone, timing, timingMultiplier ~= nil and adminDistance == nil)
					if ready then
						context.effect:FireClient(
							player,
							"ProgressionReward",
							{ message = "Challenge ready! " .. ready, success = true }
						)
					end
					local record = not adminDistance and distance > d.best
					d.best = Data.bound(math.max(d.best, distance))
					context.effect:FireClient(player, "Result", {
						wins = finalAward,
						personalBest = record,
						distance = distance,
						zone = zone,
						zoneMultiplier = zoneMultiplier,
						superKickStartedAt = if superKickSlope then startedAt else nil,
					})
					context.publish(
						player,
						"+" .. Config.format(finalAward) .. " WINS • " .. Config.format(distance) .. " m"
					)
					if commitReef then
						context.FlightStreaming.stop(player)
						local arrival = commitReef()
						if isCurrent() then
							context.releasePose(s)
							s.activeShot = nil
							s.busyUntil = os.clock() + 0.23
							context.effect:FireClient(
								player,
								"ReefGoalArrival",
								{ startedAt = startedAt, position = arrival }
							)
							context.publish(
								player,
								if arrival then nil else Worlds[info.world + 1].name .. " could not load. Try again."
							)
						end
					elseif crossing and not Course.canTravel(d, info.world + 1) then
						context.publish(player, "Keep practicing to unlock " .. Worlds[info.world + 1].name)
					end
				else
					context.publish(player)
				end
			end)
		end
	end
end

return Throw
