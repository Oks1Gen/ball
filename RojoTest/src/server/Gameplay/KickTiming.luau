--!strict
local HttpService = game:GetService("HttpService")
local Timing = require(game.ReplicatedStorage.Shared.Core.KickTiming)
local Perfect = require(game.ReplicatedStorage.Shared.Core.PerfectKick)
local Sequence = require(game.ReplicatedStorage.Shared.Core.KickSequence)
local KickTiming = {}

function KickTiming.build(context: any)
	local function cancel(player: Player, requestId: number?)
		local s = context.states[player]
		if s and s.kickTiming and (requestId == nil or s.kickTiming.requestId == requestId) then
			local pending = s.kickTiming
			s.kickTiming = nil
			if pending.pose and s.pose == pending.pose then
				context.releasePose(s)
			end
			context.effect:FireClient(player, "KickCancelled", pending.requestId)
		end
	end
	local function eligible(s: any, root: BasePart?, hum: Humanoid?): boolean
		return root ~= nil
			and hum ~= nil
			and hum.Health > 0
			and os.clock() >= s.busyUntil
			and not s.lane
			and not s.paidRebirthWaiting
	end

	local function valid(player: Player, s: any, root: BasePart?, hum: Humanoid?): boolean
		local pending = s.kickTiming
		return pending.character == player.Character
			and pending.data == s.data
			and pending.world == s.data.world
			and eligible(s, root, hum)
			and (not pending.pose or s.pose == pending.pose)
	end

	local function startPower(player: Player, s: any, root: BasePart, hum: Humanoid)
		local pending = s.kickTiming
		local direction, position = context.preparePose(s, player, root, hum)
		local startedAt = math.max(workspace:GetServerTimeNow(), pending.requestedAt + Sequence.PlaceDuration)
			+ math.clamp(player:GetNetworkPing(), 0.05, 0.25)
		pending.stage = "power"
		pending.token = HttpService:GenerateGUID(false)
		pending.startedAt = startedAt
		pending.pose = s.pose
		context.effect:FireClient(player, "KickReady", {
			token = pending.token,
			startedAt = startedAt,
			requestId = pending.requestId,
			startPosition = position,
			direction = direction,
		})
	end

	local function checkEntry(player: Player, s: any, root: BasePart, hum: Humanoid)
		local pending = s.kickTiming
		if context.inKickZone(player) then
			startPower(player, s, root, hum)
		elseif os.clock() >= pending.retryUntil then
			cancel(player)
			if not pending.byEntry then
				context.publish(player, "Go to the orange KICK ZONE")
			end
		end
	end
	return {
		cancel = cancel,
		validate = function(player: Player)
			local s = context.states[player]
			if not s or not s.kickTiming then
				return
			end
			local root, hum = context.rootFor(player)
			local waitingForEntry = s.kickTiming.stage == "entry"
			if
				not root
				or not hum
				or not valid(player, s, root, hum)
				or (not waitingForEntry and not context.inKickZone(player))
			then
				cancel(player)
			elseif waitingForEntry then
				checkEntry(player, s, root, hum)
			end
		end,
		begin = function(player: Player, requestId: number?, byEntry: boolean?)
			local s = context.states[player]
			if not s then
				return
			end
			if s.kickTiming then
				if s.kickTiming.requestId == requestId then
					return
				end
				cancel(player)
			end
			local root, hum = context.rootFor(player)
			if not root or not hum or not eligible(s, root, hum) or (byEntry == true and s.auto) then
				context.effect:FireClient(player, "KickCancelled", requestId)
				return
			end
			-- A RemoteEvent can arrive before the position update that crossed
			-- the apron. Wait only for server-observed movement into the zone.
			local retry = if requestId then math.clamp(player:GetNetworkPing() * 2 + 0.20, 0.25, 0.65) else 0
			s.kickTiming = {
				stage = "entry",
				requestedAt = workspace:GetServerTimeNow(),
				retryUntil = os.clock() + retry,
				byEntry = byEntry == true,
				character = player.Character,
				data = s.data,
				world = s.data.world,
				requestId = requestId,
			}
			checkEntry(player, s, root, hum)
		end,
		release = function(player: Player, token: string, pressedAt: number)
			local s = context.states[player]
			if not s or not s.kickTiming or s.kickTiming.stage == "entry" or s.kickTiming.token ~= token then
				return
			end
			local pending = s.kickTiming
			local now = workspace:GetServerTimeNow()
			local allowance = math.clamp(player:GetNetworkPing() * 2 + 0.15, 0.2, 1)
			local root, hum = context.rootFor(player)
			if
				not valid(player, s, root, hum)
				or not context.inKickZone(player)
				or not Timing.validRelease(pending.startedAt, pressedAt, now, allowance)
			then
				cancel(player)
				return
			end
			if pending.stage == "power" then
				pending.power = Timing.multiplier(Timing.height(pressedAt - pending.startedAt))
				pending.stage = "accuracy"
				-- Rotate the one-use token: replaying the first press cannot finish stage two.
				pending.token = HttpService:GenerateGUID(false)
				pending.startedAt = now + Timing.AccuracyLead + math.clamp(player:GetNetworkPing(), 0.05, 0.25)
				context.effect:FireClient(player, "KickAccuracyReady", {
					token = pending.token,
					startedAt = pending.startedAt,
					requestId = pending.requestId,
					power = pending.power,
					perfectPower = Perfect.power(pending.power),
				})
				return
			end
			-- Consume before throwing: duplicate/replayed releases cannot create a shot.
			s.kickTiming = nil
			local height = Timing.accuracyHeight(pressedAt - pending.startedAt)
			local accuracy = Timing.accuracyMultiplier(height)
			context.throw(player, nil, Timing.combined(pending.power, accuracy), Perfect.count(pending.power, accuracy))
		end,
	}
end

return KickTiming
