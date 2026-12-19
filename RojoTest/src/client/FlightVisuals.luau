--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local Motion = require(Shared.ShotMotion)
local ShotSpin = require(Shared.Core.ShotSpin)
local BallVisuals = require(Shared.BallVisuals)
local ShotFeedback = require(Shared.ShotFeedback)
local Zones = require(Shared.Core.ZoneProgression)
local BallEffects = require(script.Parent.BallEffects)
local Perfect = require(Shared.Core.PerfectKick)
local Pace = require(Shared.Core.FlightPace)
local PerfectAura = require(script.Parent.PerfectKickAura)
local SpeedLines = require(script.Parent.SpeedLines)
local Sequence = require(Shared.Core.KickSequence)
local SuperKick = require(Shared.Core.SuperKick)
local KickCamera = require(script.Parent.KickCamera)
local KickAnimation = require(script.Parent.KickAnimation)
local BallHolder = require(script.Parent.Controllers.BallHolder)
local SuperKickEffects = require(script.Parent.SuperKickEffects)
local SuperKickCinematic = require(script.Parent.SuperKickCinematic)
local SuperKickSound = require(script.Parent.SuperKickSound)
local scenes = { Striker10 = require(script.Parent.Striker10) }
local ReefGoalTransition = require(script.Parent.ReefGoalTransition)
local ReefGoalShot = require(Shared.Core.ReefGoalShot)
local PortalWhoosh = require(Shared.ZoneTransitionSound)
local StrikeEffects = require(script.Parent.StrikeEffects)
local Flight = {}

-- Camera handover --------------------------------------------------------
-- Every scripted takeover has to give the camera back to the character. The
-- saved subject can be nil (the character was not there yet) and a camera
-- without a subject keeps the last scripted position for ever, so the
-- subject is always the character's Humanoid and the saved CFrame is only
-- restored when there is no character at all.
local HANDOFF_TIMEOUT = 2
local HANDOFF_POLL = 0.1
local handoverToken = 0

local function humanoidOf(player: Player?): Humanoid?
	if not player then
		return nil
	end
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return nil
	end
	return humanoid :: Humanoid
end

-- Startup can capture Fixed before the player camera initializes. Neither
-- Fixed nor Scriptable can resume normal character following.
local function followType(saved: any): Enum.CameraType
	local cameraType = saved and saved.cameraType or Enum.CameraType.Custom
	if cameraType == Enum.CameraType.Scriptable or cameraType == Enum.CameraType.Fixed then
		return Enum.CameraType.Custom
	end
	return cameraType
end

-- A script takes the camera over: a pending handover must not attach a
-- subject behind the script's back.
function Flight.claimCamera()
	handoverToken += 1
end

-- Gives the camera back to the character. The subject is the character's
-- Humanoid; when the character is not there yet the subject is attached as
-- soon as it appears (bounded wait). The saved CFrame is only restored when
-- there is no character at all.
function Flight.releaseCamera(player: Player?, saved: any?, fov: number?)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	handoverToken += 1
	local token = handoverToken
	camera.CameraType = followType(saved)
	if fov then
		camera.FieldOfView = fov
	end
	local humanoid = humanoidOf(player)
	if humanoid then
		camera.CameraSubject = humanoid
		return
	end
	-- The character is gone: wait for the respawn and attach the subject as
	-- soon as it shows up.
	task.spawn(function()
		local deadline = os.clock() + HANDOFF_TIMEOUT
		while os.clock() < deadline do
			task.wait(HANDOFF_POLL)
			if token ~= handoverToken then
				return
			end
			local ready = humanoidOf(player)
			if ready then
				camera.CameraSubject = ready
				return
			end
		end
		if token ~= handoverToken then
			return
		end
		-- The character never came back: the camera keeps the frame it was
		-- released with instead of pointing at nothing.
		if saved then
			camera.CFrame = saved.cframe
		end
	end)
end

-- The camera returns to where the character is now: the stale frame the
-- throw started from would fight the camera controller.
local function returnFrame(player: Player?, fallback: CFrame): CFrame
	if not player then
		return fallback
	end
	local character = player.Character
	if not character then
		return fallback
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root == nil then
		return fallback
	end
	return (root :: BasePart).CFrame * CFrame.new(0, 2, -8)
end

function Flight.start(info: any, context: any)
	local feedback = info.feedback or ShotFeedback.profile(0, 1, info.world)
	local timingQuality = feedback.timingQuality or 0
	local perfect = info.perfectCount or 0
	local cameraQuality = math.max(timingQuality, if perfect > 0 then 0.85 else 0)
	local windup = info.windup or Config.KickWindup
	local ball = BallVisuals.create(info.stone, Config.ballDiameter(info.world), info.world)
	ball.Name = "ThrownBall_" .. info.userId
	ball.Parent = workspace
	local audioPart = ball.PrimaryPart or ball:FindFirstChildWhichIsA("BasePart", true)
	local trailDef = Config.find(Config.Trails, info.trail)
	local trailId = trailDef and trailDef.id or "None"
	local color = trailDef and trailDef.color or Color3.fromRGB(240, 255, 255)
	local camera = workspace.CurrentCamera
	local player = context.player or Players.LocalPlayer
	local character = player.Character
	local prep = context.preparation
	local saved: any = if prep
		then prep.saved
		else {
			cameraType = camera.CameraType,
			cframe = camera.CFrame,
			focus = camera.Focus,
			fov = camera.FieldOfView,
			rootPosition = character and character.PrimaryPart and character.PrimaryPart.Position,
		}
	local startView, startFocus, startFov = camera.CFrame, camera.Focus, camera.FieldOfView
	local returnDuration = if context.me then info.returnDuration or 0 else 0
	local cinematic = returnDuration > 0
	local superSlope: number? = info.superKickSlope
	local rare = superSlope ~= nil
	local cutAlpha = if rare then SuperKick.progress((SuperKick.FlightCut - windup) / info.duration, superSlope) else 0
	local landingHold = if rare then SuperKick.LandingHold else Sequence.LandingHold
	local super = not rare and (info.returnDuration or 0) > 0 and perfect >= 2
	local air = if cinematic then context.air else nil
	local ray = if cinematic then (if prep then prep.ray else KickCamera.ray(character)) else nil
	if context.me then
		Flight.claimCamera()
		camera.CameraType = Enum.CameraType.Scriptable
	end
	local started = info.startedAt or workspace:GetServerTimeNow()
	local startPosition = info.startPosition or Vector3.new(-116, 1.8, -0.3)
	ball:PivotTo(CFrame.new(startPosition))
	local direction = info.direction or -Vector3.zAxis
	local right = direction:Cross(Vector3.yAxis).Unit
	local groundY = info.groundY or 0.82
	-- Fast shots pull the camera out to the side and
	-- draw speed lines; slow shots (pace 0) look exactly as before.
	local distance: number, duration: number = info.distance, info.duration
	local reefGoal = info.reefGoal
	local spin =
		ShotSpin.build(duration, Motion.BounceCount, superSlope, if reefGoal then reefGoal.hoverAt - windup else nil)
	local spinAxis = -right
	local stoppedRotation = CFrame.fromAxisAngle(spinAxis, spin.finalAngle)
	-- The portal flight follows the real runway; the result still shows the scored distance.
	local flightDistance = if reefGoal then reefGoal.distance else distance
	local function rarePosition(age: number): Vector3
		local alpha = SuperKick.progress(age / duration, superSlope)
		return (Motion.position(startPosition, flightDistance, alpha, direction))
	end
	local rareEffects = if rare and not context.me then SuperKickEffects.new(info, rarePosition) else nil
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local portalView = if reefGoal
			and context.me
			and playerGui
		then ReefGoalTransition.new(playerGui, reefGoal.destination)
		else nil
	local portalCovered = false
	local portalRevealAt: number? = nil
	local playedPortalPull = false
	local rareCamera: any = nil
	local scene = scenes[info.superKickPreview or "Striker10"]
	if info.superKickPreview and context.me and scene then
		-- Explicit DEV preview only. Never change the saved effects preference.
		context = table.clone(context)
		context.effects = function()
			return true
		end
	end
	local awakening = if rare
			and context.me
			and character
			and playerGui
			and cinematic
			and scene
			and context.effects()
		then scene.new(info, character, playerGui, ball, camera)
		else nil
	-- The legacy portrait and effect pools belong to the fallback only.
	local function ensureFallback()
		if not rareCamera and context.me and character and playerGui then
			rareCamera = SuperKickCinematic.new(playerGui, character, info, rarePosition)
			rareEffects = SuperKickEffects.new(info, rarePosition)
		end
	end
	local pace = Pace.factor(distance / Config.DistancePerStud / math.max(duration, 0.1))
	local portalBrake: { start: Vector3, tangent: Vector3, hover: Vector3, alpha: number, alphaTangent: number, hoverAlpha: number }?
	if reefGoal then
		local t = (reefGoal.hoverAt - ReefGoalShot.Brake - windup) / duration
		local interval = 1 / 120
		local function flightAlpha(progress: number): number
			return if rare then SuperKick.progress(progress, superSlope) else Pace.progress(progress)
		end
		local alpha = flightAlpha(t)
		local previousAlpha = flightAlpha(t - interval / duration)
		local from = Motion.position(startPosition, flightDistance, alpha, direction)
		local previous = Motion.position(startPosition, flightDistance, previousAlpha, direction)
		local hover = reefGoal.position - direction * 11.2 + Vector3.yAxis * 1.65
		local tangent = (from - previous) * (ReefGoalShot.Brake / interval)
		local maxTangent = math.max(0, (hover - from):Dot(direction)) * 2
		local tangentScale = math.min(1, maxTangent / math.max(tangent:Dot(direction), 0.001))
		portalBrake = {
			start = from,
			tangent = tangent * tangentScale,
			hover = hover,
			alpha = alpha,
			alphaTangent = (alpha - previousAlpha) * ReefGoalShot.Brake / interval * tangentScale,
			hoverAlpha = flightAlpha((reefGoal.hoverAt - windup) / duration),
		}
	end
	local speedLines = if context.me and not rare and pace > 0 then SpeedLines.new(color) else nil
	local lastContact = 0
	local kicked = false
	local playedKick = false
	local lastZone = 1
	local zoneCrossings: { any } = info.zoneCrossings or {}
	local zonePulseAt = -math.huge
	-- Earthquake bounces jolt the owner's camera; weaker with every bounce.
	local quakeAt, quakeAmplitude = -math.huge, 0
	local baseFov = saved.fov
	local trailEffect = BallEffects.flight(trailId)
	local strike = StrikeEffects.new(info, context.me)
	local perfectAura = PerfectAura.new(perfect, direction)
	local previousPosition: Vector3? = nil
	local connection: RBXScriptConnection?
	local cameraStep = if context.me then "BallFlightCamera" .. handoverToken else nil
	local returnTween
	local ended = false
	local returning = false
	local rareSound = if superSlope
			and context.me
			and context.cinematicSound
			and context.duckMusic
		then SuperKickSound.new(context.cinematicSound, context.duckMusic, windup, duration, superSlope, returnDuration)
		else nil
	local function stopUpdating()
		if cameraStep then
			RunService:UnbindFromRenderStep(cameraStep)
			cameraStep = nil
		end
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	local function finish(restoreCamera: boolean)
		if ended then
			return
		end
		ended = true
		stopUpdating()
		if returnTween then
			returnTween:Cancel()
		end
		if awakening then
			awakening.destroy()
		end
		ball:Destroy()
		trailEffect.destroy()
		strike.stop()
		perfectAura.destroy()
		if rareEffects then
			rareEffects.destroy()
		end
		if rareCamera then
			rareCamera.destroy()
		end
		if rareSound then
			rareSound.destroy()
		end
		if air then
			air.stop()
		end
		if speedLines then
			speedLines.destroy()
		end
		if portalView then
			portalView.destroy()
		end
		if context.me then
			KickAnimation.clearPreparation()
			KickAnimation.stop(info.userId)
			if restoreCamera then
				Flight.releaseCamera(player, saved, saved.fov)
			end
		end
	end
	saved.cancel = function()
		finish(true)
	end
	if portalView then
		saved.reefGoalResult = portalView.confirm
	end
	local function returnBall(age: number, dt: number)
		if not returning then
			returning = true
			trailEffect.stop()
			strike.stop()
			perfectAura.destroy()
			if speedLines then
				speedLines.destroy()
			end
			context.distance("")
		end
		local progress = math.clamp(age / returnDuration, 0, 1)
		local root = character and character.PrimaryPart
		if not character or not root or not ray then
			finish(true)
			context.finish()
			return
		end
		local approach, reach, absorb, release, catchAge = Sequence.catchPose(age, returnDuration)
		local receiver = (root.CFrame * CFrame.new(0.13, 0.11 + 0.07 * absorb, -1.65 + 0.50 * absorb)).Position
		if reach > 0 and not (awakening and awakening.active() and context.effects()) then
			KickAnimation.receive(character, receiver, reach, absorb)
		end
		local landing = Motion.position(startPosition, distance, 1, direction)
		local position = Motion.returnPosition(landing, receiver, approach)
		local carry = CFrame.new(position) * stoppedRotation
		if release > 0 then
			carry = carry:Lerp(BallHolder.grip(character) or carry, release)
		end
		ball:PivotTo(carry)
		local elapsed = windup + duration + landingHold + age
		local delta = root.Position - (saved.rootPosition or root.Position)
		local finalFrame = saved.cframe + delta
		local finalFocus = saved.focus.Position + delta
		local playing = awakening
			and awakening.frame(elapsed, context.effects(), carry.Position, finalFrame, finalFocus, saved.fov)
		if rare and not playing and context.effects() and (not awakening or awakening.failed()) then
			ensureFallback()
		end
		if rareEffects then
			rareEffects.update(elapsed, carry.Position, not playing and context.effects())
		end
		if air and not playing and super and context.effects() then
			air.catch(carry.Position, direction, catchAge)
		elseif air then
			air.stop()
		end
		if not playing then
			if rareCamera and context.effects() then
				local frame, focus, fov = rareCamera.frame(elapsed, carry.Position, ray, dt)
				local blend = Sequence.ease((progress - 0.80) / 0.20)
				camera.CFrame = frame:Lerp(finalFrame, blend)
				camera.Focus = CFrame.new(focus:Lerp(finalFocus, blend))
				camera.FieldOfView = fov + (saved.fov - fov) * blend
				rareCamera.update(elapsed, camera, true, carry.Position)
			else
				local frame, focus = KickCamera.home(
					carry.Position,
					direction,
					right,
					progress,
					receiver,
					finalFrame,
					finalFocus,
					ray,
					dt
				)
				camera.CFrame, camera.Focus = frame, CFrame.new(focus)
				camera.FieldOfView = baseFov + (saved.fov - baseFov) * Sequence.ease(progress)
				if rareCamera then
					rareCamera.update(elapsed, camera, false)
				end
			end
		end
		if progress >= 1 then
			finish(true)
			context.finish()
			if context.receive then
				context.receive(carry)
			end
		end
	end
	local function update(dt: number)
		if context.me and not context.active() then
			finish(false)
			return
		end
		if context.me then
			local humanoid = humanoidOf(player)
			if
				workspace.CurrentCamera ~= camera
				or player.Character ~= character
				or not humanoid
				or humanoid.Health <= 0
			then
				finish(true)
				context.finish()
				return
			end
		end
		local now = workspace:GetServerTimeNow()
		local elapsed = now - started
		local beforeGoal = if reefGoal then reefGoal.at - elapsed else math.huge
		local hoverAge = if reefGoal then elapsed - reefGoal.hoverAt else -math.huge
		local goalApproach = ReefGoalShot.ease(1 + hoverAge / (ReefGoalShot.Brake + 0.20))
		local pull = ReefGoalShot.pullProgress(hoverAge)
		if beforeGoal <= 0 then
			if not portalView then
				finish(false)
				return
			end
			if not portalCovered then
				portalCovered = true
				portalView.cover(1)
				portalView.charge(0)
				ball.Parent = nil
				trailEffect.stop()
				if rareEffects then
					rareEffects.destroy()
					rareEffects = nil
				end
				if rareCamera then
					rareCamera.destroy()
					rareCamera = nil
				end
				if rareSound then
					rareSound.destroy()
					rareSound = nil
				end
				if speedLines then
					speedLines.destroy()
					speedLines = nil
				end
				if air then
					air.stop()
				end
				context.distance("")
			end
			local root = character and character.PrimaryPart
			if not portalRevealAt and (portalView.canReveal(root) or beforeGoal < -4.2) then
				portalRevealAt = elapsed
				-- Let Roblox resolve the arrival camera and any obstruction under the water.
				Flight.releaseCamera(player, saved, if context.effects() then 60 else saved.fov)
				return
			end
			if portalRevealAt then
				local progress = (elapsed - portalRevealAt) / ReefGoalShot.Reveal
				if context.effects() then
					camera.FieldOfView = 60 + (saved.fov - 60) * ReefGoalShot.ease(progress)
				end
				portalView.cover(1 - progress, true)
				if progress >= 1 then
					finish(true)
					context.finish()
				end
			end
			return
		end
		if portalView and beforeGoal < ReefGoalShot.Cover then
			portalView.cover(1 - beforeGoal / ReefGoalShot.Cover)
		end
		if portalView and goalApproach > 0 and context.effects() then
			portalView.charge(0.38 * goalApproach + 0.62 * pull)
		end
		if portalView and hoverAge >= ReefGoalShot.Hold and not playedPortalPull then
			playedPortalPull = true
			if context.sound then
				context.sound(PortalWhoosh.id, PortalWhoosh.volume, 1.07)
			end
		end
		local sinceKick = elapsed - windup
		local impactAge = sinceKick + (if cinematic and not rare then Sequence.ContactHold else 0)
		local homeAge = sinceKick - duration - landingHold
		local themed = rareSound ~= nil and context.effects() == true
		if rareSound and hoverAge < 0 then
			rareSound.update(elapsed, themed)
		end
		if not reefGoal and cinematic and homeAge >= 0 and lastContact >= Motion.BounceCount then
			returnBall(homeAge, dt)
			return
		end
		local progress = Pace.progress(sinceKick / info.duration)
		-- Visual progress only: contacts and the finish keep the server's times.
		local alpha = if rare then SuperKick.progress(progress, superSlope) else progress
		local shownAlpha = if awakening
				and awakening.active()
				and elapsed >= SuperKick.FlightCut
				and context.effects()
			then SuperKick.slowBounce(alpha, Motion.BounceCount, cutAlpha)
			else alpha
		local position = Motion.position(startPosition, flightDistance, shownAlpha, direction)
		if reefGoal and portalBrake and hoverAge >= -ReefGoalShot.Brake then
			if hoverAge < 0 then
				local weight, tangent = ReefGoalShot.brakeWeights(hoverAge)
				position = portalBrake.start:Lerp(portalBrake.hover, weight) + portalBrake.tangent * tangent
				alpha = portalBrake.alpha
					+ (portalBrake.hoverAlpha - portalBrake.alpha) * weight
					+ portalBrake.alphaTangent * tangent
			else
				position = ReefGoalTransition.drawIn(portalBrake.hover, reefGoal.center, right, pull)
				alpha = portalBrake.hoverAlpha
			end
		end
		if context.me and elapsed >= windup then
			for _, crossing in zoneCrossings do
				if crossing.zone > lastZone and alpha >= crossing.alpha then
					lastZone = crossing.zone
					local age = elapsed - windup - SuperKick.timeAt(crossing.alpha, superSlope) * info.duration
					if age < 0.25 then
						zonePulseAt = elapsed - age
						if context.zone and not rare then
							context.zone(crossing)
						end
					end
				end
			end
		end
		local velocity = previousPosition and (position - previousPosition) / math.max(dt, 1 / 240) or direction
		previousPosition = position
		local contactProgress = if rare then shownAlpha else progress
		local rotation = if sinceKick >= spin.stopTime
			then stoppedRotation
			else CFrame.fromAxisAngle(spinAxis, ShotSpin.angle(spin, sinceKick, contactProgress))
		ball:PivotTo(CFrame.new(position) * rotation)
		local playing = false
		local rareFrame, rareFocus, rareFov
		local enabled = rare and hoverAge < 0 and context.effects()
		if awakening then
			playing = awakening.frame(elapsed, enabled, position)
		end
		if not playing and enabled and ray and (not awakening or awakening.failed()) then
			ensureFallback()
			if rareCamera then
				rareFrame, rareFocus, rareFov = rareCamera.frame(elapsed, position, ray, dt)
			end
		end
		if hoverAge >= 0 and rareEffects then
			rareEffects.destroy()
			rareEffects = nil
		elseif rareEffects then
			rareEffects.update(elapsed, position, not playing and context.effects())
		end
		local wakeOn = not rare
			and context.effects()
			and hoverAge < 0
			and alpha < 1
			and (context.me or (camera.CFrame.Position - position).Magnitude < 110)
		strike.update(
			position,
			if velocity.Magnitude > 0.01 then velocity.Unit else direction,
			sinceKick,
			impactAge,
			wakeOn
		)
		perfectAura.update(position, elapsed, windup, context.effects() == true and not cinematic and not rare)
		if air then
			if rare or hoverAge >= 0 or not context.effects() then
				air.stop()
			elseif sinceKick >= 0.23 and sinceKick < duration then
				air.speed(position, direction, sinceKick, duration - sinceKick)
			elseif impactAge >= 0 then
				air.impact(startPosition, direction, impactAge, math.max(timingQuality, feedback.intensity), super)
			elseif prep and prep.chargeAt then
				if prep.foot and (super or prep.perfectPower) then
					local level = if super then 0.84 + 0.16 * Sequence.ease(elapsed / windup) else 0.80
					air.footCharge(prep.foot, now - prep.chargeAt, level)
				else
					air.charge(startPosition, direction, now - prep.chargeAt, 0.93)
				end
			end
		end
		if impactAge >= 0 and not playedKick and context.me and context.kick then
			playedKick = true
			context.kick(feedback, themed)
		end
		trailEffect.update(
			position,
			velocity,
			elapsed >= windup and hoverAge < 0 and alpha < 1 and context.effects() and not rare,
			feedback.intensity,
			pace
		)
		if elapsed >= windup and not kicked then
			kicked = true
			if not themed and elapsed - windup < 0.25 and trailId ~= "None" and audioPart and context.trailLaunch then
				context.trailLaunch(audioPart, super)
			end
			if not rare and context.effects() and elapsed - windup < 0.3 and (not cinematic or trailId ~= "None") then
				BallEffects.kick(position, direction, color, feedback.intensity, trailId)
			end
		end
		local contacts = math.min(
			Motion.BounceCount - (if reefGoal then 1 else 0),
			math.floor(contactProgress * Motion.BounceCount + 1e-6)
		)
		for contact = lastContact + 1, contacts do
			local landing = Motion.position(startPosition, flightDistance, contact / Motion.BounceCount, direction)
			-- Do not replay old impacts when joining a shot late or after a long frame.
			-- Alpha is clamped at one, so it cannot measure the age of a finished shot.
			if
				elapsed - Motion.contactTime(contact, info.duration, windup, superSlope) < 0.25
				and (context.me or (camera.CFrame.Position - landing).Magnitude < 180)
			then
				context.ripple(Vector3.new(landing.X, groundY, landing.Z), color, feedback.rippleScale)
				if context.effects() and not rare then
					local surface, normal, strength, turf =
						BallEffects.bounce(landing, groundY, contact, feedback.intensity, trailId, pace, super)
					-- The part of the bounce that travels with the ball stays in the frame.
					trailEffect.contact(surface, normal, strength, pace)
					if context.me then
						strike.bounce(surface, normal, contact == Motion.BounceCount, turf)
					end
					if trailId == "Earthquake" then
						quakeAt = elapsed
						quakeAmplitude = 0.42 * math.max(0.25, 1 - (contact - 1) / 7)
					end
				end
				if context.bounce and not themed then
					context.bounce(
						landing,
						trailId,
						contact,
						feedback.intensity,
						if trailId ~= "None" then audioPart else nil
					)
				end
			end
		end
		lastContact = contacts
		if not playing then
			if rareCamera and rareFrame and rareFocus and rareFov then
				camera.CFrame, camera.Focus, camera.FieldOfView = rareFrame, CFrame.new(rareFocus), rareFov
				rareCamera.update(elapsed, camera, true, position)
			elseif cinematic and ray then
				if rareCamera then
					rareCamera.update(elapsed, camera, false)
				end
				context.distance(if sinceKick < 0 then "" else string.format("%d m", math.floor(distance * alpha)))
				local followDuration = if reefGoal then duration + 0.64 else duration
				local frame, focus = KickCamera.follow(position, direction, right, sinceKick, followDuration, ray, dt)
				local effects = context.effects()
				local frameFov = if effects then saved.fov - 7 else saved.fov
				if sinceKick < 0 then
					local move = Sequence.ease(elapsed / (windup * 0.76))
					camera.CFrame = startView:Lerp(frame, move)
					camera.Focus = startFocus:Lerp(CFrame.new(focus), move)
					baseFov = startFov + (frameFov - startFov) * move
					if effects and perfect > 0 then
						baseFov -= 4 * Sequence.ease(elapsed / windup)
					end
				else
					local open = math.sin(math.pi * Sequence.ease(sinceKick / 0.50))
					-- Release the pre-contact zoom continuously, even on a late first frame.
					if effects and perfect > 0 then
						frameFov -= 4 * (1 - Sequence.ease(sinceKick / 0.16))
					end
					if effects and context.shake() then
						local shock = 0.12 * math.exp(-sinceKick * 13) * feedback.intensity
						frame *= CFrame.new(math.sin(sinceKick * 52) * shock, math.sin(sinceKick * 39) * shock * 0.7, 0)
					end
					camera.CFrame, camera.Focus = frame, CFrame.new(focus)
					baseFov = frameFov
						+ (
							if effects
								then (6 + 3 * feedback.intensity) * open + (3 + 5 * pace) * Sequence.ease(
									sinceKick / 0.36
								) * (1 - Sequence.ease((progress - 0.8) / 0.2))
								else 0
						)
				end
				camera.FieldOfView = math.clamp(baseFov, 40, 100)
				if speedLines then
					speedLines.update(camera.CFrame, if effects and sinceKick >= 0 and alpha < 1 then pace else 0)
				end
			elseif context.me then
				-- Distance and camera use the same rendered position.
				context.distance(
					if elapsed < windup then "" else string.format("%d m", math.floor(info.distance * alpha))
				)
				local blend = 1 - math.exp(-dt * (9 + 5 * feedback.intensity))
				local height = position.Y - startPosition.Y
				-- A fast ball is watched from three quarters: impacts slide across the
				-- frame instead of flashing past the lens, and the trail shows its side.
				local cameraPosition = position
					+ right * (7 + 9 * pace)
					- direction * (14 + 6 * feedback.intensity - 3 * pace)
					+ Vector3.new(0, 5.5 + 3 * pace - height * 0.35, 0)
				local shake = context.shake()
						and context.effects()
						and sinceKick >= 0
						and math.sin(sinceKick * (45 - 25 * cameraQuality)) * feedback.shakeAmplitude * math.exp(
							-sinceKick * (5 - 2.8 * cameraQuality)
						)
					or 0
				local sinceQuake = elapsed - quakeAt
				if context.shake() and context.effects() and sinceQuake < 0.6 then
					shake += math.sin(sinceQuake * 58) * quakeAmplitude * math.exp(-sinceQuake * 8)
				end
				local kickDecay = if sinceKick >= 0 then math.exp(-sinceKick * 2.6) else 0
				local roll = if context.shake() and context.effects()
					then math.sin(math.max(0, sinceKick) * 18) * kickDecay * cameraQuality * 0.045
					else 0
				local target = CFrame.lookAt(
					cameraPosition + right * shake * 0.5 + Vector3.new(0, shake, 0),
					position + Vector3.new(0, 0.4, 0)
				) * CFrame.Angles(0, 0, roll)
				if perfect > 0 and elapsed < windup then
					-- Keep the full slow backswing visible before snapping into ball follow.
					target = saved.cframe
						* CFrame.new(0, 0, if context.effects() then -Perfect.charge(elapsed, windup) * 0.75 else 0)
				end
				camera.CFrame = camera.CFrame:Lerp(target, blend)
				if speedLines then
					speedLines.update(
						camera.CFrame,
						if context.effects() and elapsed >= windup and alpha < 1 then pace else 0
					)
				end
				local targetFov = if not context.effects()
					then saved.fov
					elseif elapsed < windup then (if perfect > 0
						then saved.fov - (7 + perfect * 2) * Perfect.charge(elapsed, windup)
						else 68 - timingQuality * 6)
					else feedback.fieldOfView + 6 * pace
				local pulse = context.effects() and Zones.pulse(elapsed - zonePulseAt) or 0
				local timingPulse = if context.effects() and sinceKick >= 0
					then timingQuality * 22 * (1 - math.exp(-sinceKick * 14)) * kickDecay
					else 0
				baseFov += (targetFov - baseFov) * blend
				local perfectPulse = if context.effects() then Perfect.impactFov(sinceKick, perfect) else 0
				camera.FieldOfView = if context.effects()
					then math.clamp(baseFov + pulse + timingPulse + perfectPulse, 35, 105)
					else saved.fov
			end
		end
		if context.me and reefGoal and goalApproach > 0 then
			local frame, focus =
				ReefGoalTransition.approach(position, reefGoal.center, direction, right, pull, hoverAge)
			camera.CFrame = camera.CFrame:Lerp(frame, goalApproach)
			camera.Focus = camera.Focus:Lerp(CFrame.new(focus), goalApproach)
			if context.effects() then
				camera.FieldOfView += (60 - camera.FieldOfView) * goalApproach
			end
			if hoverAge >= -0.18 then
				context.distance("")
			end
		end
		if not reefGoal and rare and not cinematic and homeAge >= 0 then
			finish(false)
		elseif not reefGoal and alpha >= 1 and not cinematic and not rare then
			stopUpdating()
			trailEffect.stop()
			strike.stop()
			perfectAura.destroy()
			if speedLines then
				speedLines.destroy()
			end
			Debris:AddItem(ball, 0.6)
			if context.me then
				-- The camera flies back to the character, not to the stale
				-- frame the throw started from.
				local tween = TweenService:Create(
					camera,
					TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ CFrame = returnFrame(player, saved.cframe), FieldOfView = saved.fov }
				)
				returnTween = tween
				tween:Play()
				task.delay(0.55, function()
					if context.active() then
						Flight.releaseCamera(player, saved)
						context.finish()
					end
				end)
			end
		end
	end
	if cameraStep then
		-- OrbitalAtmosphere projects the planets after this camera pose.
		RunService:BindToRenderStep(cameraStep, Enum.RenderPriority.Camera.Value + 1, update)
	else
		connection = RunService.PreRender:Connect(update)
	end
	return saved
end
return Flight
