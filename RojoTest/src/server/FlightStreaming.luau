--!strict
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local Motion = require(Shared.ShotMotion)
local Sequence = require(Shared.Core.KickSequence)
local SuperKick = require(Shared.Core.SuperKick)
local Streaming = {}
local active = {}
local UPDATE_INTERVAL = 0.075
local LOOK_AHEAD_TIME = 0.45
-- Leave most of the configured 384-stud streaming radius around the ball itself.
local MAX_LEAD = 144

function Streaming.stop(player)
	local stop = active[player]
	if stop then
		stop()
	end
end

-- Keep the apron loaded and stream one corridor ahead of the owner's camera.
function Streaming.start(
	player: Player,
	info: {
		windup: number?,
		startedAt: number,
		duration: number,
		startPosition: Vector3,
		distance: number,
		direction: Vector3,
		returnDuration: number?,
		superKickSlope: number?,
		reefGoal: { distance: number, at: number, hoverAt: number, center: Vector3 }?,
	},
	isActive: () -> boolean
)
	local windup = info.windup or Config.KickWindup
	local returnDuration = info.returnDuration or 0
	local landingHold = if info.superKickSlope then SuperKick.LandingHold else Sequence.LandingHold
	local reef = info.reefGoal
	local endAt = info.startedAt
		+ (
			if reef
				then reef.at + 3.6
				else windup + info.duration + (if returnDuration > 0 then landingHold + returnDuration else 0.65)
		)
	Streaming.stop(player)
	if not workspace.StreamingEnabled then
		return
	end
	local focus = Instance.new("Part")
	focus.Name = "FlightStreaming_" .. player.UserId
	focus.Size = Vector3.one
	focus.Anchored = true
	focus.Transparency = 1
	focus.CanCollide = false
	focus.CanTouch = false
	focus.CanQuery = false
	focus.CastShadow = false
	focus.Archivable = false
	focus:SetAttribute("PartRole", "StreamingFocus")
	focus:SetAttribute("Purpose", "Keeps the area ahead of the shot camera streamed")
	local distance = if reef then reef.distance else info.distance
	local landing = Motion.position(info.startPosition, distance, 1, info.direction)
	local returnAt = windup + info.duration + landingHold
	local function outbound(elapsed: number): Vector3
		local alpha = SuperKick.progress((elapsed - windup) / info.duration, info.superKickSlope)
		return (Motion.position(info.startPosition, distance, alpha, info.direction))
	end
	local function position()
		local elapsed = workspace:GetServerTimeNow() - info.startedAt
		if reef and elapsed >= reef.hoverAt then
			return reef.center
		end
		local now: Vector3
		local ahead: Vector3
		if not reef and returnDuration > 0 and elapsed >= returnAt then
			local root = player.Character and player.Character.PrimaryPart
			local receiver = if root then root.Position else info.startPosition
			local age = elapsed - returnAt
			local approach = Sequence.catchPose(age, returnDuration)
			local aheadApproach = Sequence.catchPose(age + LOOK_AHEAD_TIME, returnDuration)
			now = Motion.returnPosition(landing, receiver, approach)
			ahead = Motion.returnPosition(landing, receiver, aheadApproach)
		else
			now = outbound(elapsed)
			ahead = outbound(math.min(elapsed + LOOK_AHEAD_TIME, if reef then reef.hoverAt else returnAt))
		end
		local offset = ahead - now
		-- Cap the lead so the current shot remains within the focus's buffer.
		return if offset.Magnitude > MAX_LEAD then now + offset.Unit * MAX_LEAD else ahead
	end
	focus.Position = position()
	focus.Parent = workspace
	player:AddReplicationFocus(focus)
	local connection
	local function stop()
		if active[player] ~= stop then
			return
		end
		active[player] = nil
		connection:Disconnect()
		if player.Parent then
			player:RemoveReplicationFocus(focus)
		end
		focus:Destroy()
	end
	active[player] = stop
	local sinceUpdate = 0
	connection = RunService.Heartbeat:Connect(function(dt)
		sinceUpdate += dt
		if sinceUpdate < UPDATE_INTERVAL then
			return
		end
		sinceUpdate = 0
		if not player.Parent or not isActive() or workspace:GetServerTimeNow() >= endAt then
			stop()
		else
			local nextPosition = position()
			if (nextPosition - focus.Position).Magnitude >= 2 then
				focus.Position = nextPosition
			end
		end
	end)
end

return Streaming
