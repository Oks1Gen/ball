--!strict
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local BallVisuals = require(Shared.BallVisuals)
local Sequence = require(Shared.Core.KickSequence)
local KickAnimation = require(script.Parent.KickAnimation)
local KickCamera = require(script.Parent.KickCamera)
local KickAir = require(script.Parent.KickAir)
local Flight = require(script.Parent.FlightVisuals)

local Scene = {}
local UP = Vector3.yAxis

function Scene.mount(player: Player, options: { effects: () -> boolean, shake: () -> boolean })
	local air = KickAir.mount()
	local state: any = nil

	local function cancel()
		if not state then
			return
		end
		local saved = state.saved
		state = nil
		air.stop()
		KickAnimation.clearPreparation()
		local camera = workspace.CurrentCamera
		if camera and camera.CameraType == Enum.CameraType.Scriptable then
			camera.CFrame, camera.Focus = saved.cframe, saved.focus
			Flight.releaseCamera(player, saved, saved.fov)
		end
	end

	return {
		begin = function(arena: Instance?, held: CFrame, world: number?, stone: string)
			local camera = workspace.CurrentCamera
			local character = player.Character
			local root = character and character.PrimaryPart
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not camera or not character or not root or not humanoid or not arena or state then
				return
			end
			local direction = Config.arenaFrame(arena).LookVector
			local _, position = BallVisuals.kickLaunch(root, humanoid, direction, arena, world, stone)
			state = {
				character = character,
				humanoid = humanoid,
				foot = KickAir.foot(character),
				began = workspace:GetServerTimeNow(),
				direction = direction,
				right = direction:Cross(UP),
				target = position,
				place = position,
				held = held,
				phase = 0,
				ray = KickCamera.ray(character),
				saved = {
					cameraType = camera.CameraType,
					cframe = camera.CFrame,
					focus = camera.Focus,
					fov = camera.FieldOfView,
					rootPosition = root.Position,
				},
			}
			Flight.claimCamera()
			camera.CameraType = Enum.CameraType.Scriptable
		end,
		ready = function(info: any)
			if state then
				state.powerAt = info.startedAt
				state.target = info.startPosition or state.target
			end
		end,
		accuracy = function(info: any)
			if state then
				state.chargeAt = workspace:GetServerTimeNow()
				state.accuracyAt = info.startedAt
				state.fromPhase = state.phase
				state.chargePower = math.clamp((info.power - 0.5) / 1.5, 0, 1)
				state.perfectPower = info.perfectPower == true
			end
		end,
		frame = function(dt: number): CFrame?
			if not state then
				return nil
			end
			local camera = workspace.CurrentCamera
			if not camera or player.Character ~= state.character or state.humanoid.Health <= 0 then
				cancel()
				return nil
			end
			local now = workspace:GetServerTimeNow()
			local age = now - state.began
			local placing = Sequence.ease(age / Sequence.PlaceDuration)
			local powerAge = if state.powerAt then math.max(0, now - state.powerAt) else 0
			local raise = Sequence.ease(powerAge / 0.32)
			local chargeAge = if state.chargeAt then now - state.chargeAt else 0
			local showEffects = options.effects()
			state.place = state.place:Lerp(state.target, 1 - math.exp(-25 * dt))
			local point: Vector3 = state.place
			local ball = state.held:Lerp(CFrame.new(point), placing)
			local phase = if state.accuracyAt
				then Sequence.accuracyPose(now - state.accuracyAt, state.fromPhase)
				else Sequence.powerPose(powerAge) * raise
			state.phase = phase
			KickAnimation.prepare(state.character, phase, ball.Position, placing, 1 - raise)

			local guide = Sequence.ease(powerAge / 0.44)
			local dir: Vector3 = state.direction
			local right: Vector3 = state.right
			local offset = right * 5.7 + dir * (1.1 - 5.3 * guide) + UP * (1.23 + 0.53 * guide)
			local focus = point - dir * (0.64 - guide * 0.48) + UP * (0.75 + guide * 0.15)
			local cameraTarget = KickCamera.aim(point, offset, focus, state.ray, dt)
			local move = Sequence.ease(age / 0.44)
			local shake = 0
			if state.chargeAt and showEffects then
				local level = 0.25 + 0.73 * Sequence.ease(chargeAge / 0.84)
				if state.perfectPower and state.foot then
					air.footCharge(state.foot, chargeAge, level)
				else
					air.charge(point, dir, chargeAge, level * (0.7 + 0.3 * state.chargePower))
				end
				if options.shake() then
					shake = math.exp(-7 * chargeAge) * (0.12 + 0.12 * state.chargePower)
					cameraTarget *= CFrame.new(
						math.sin(chargeAge * 73) * shake,
						math.cos(chargeAge * 60) * shake * 0.5,
						0
					)
				end
			elseif showEffects and powerAge > 0 and state.foot then
				air.footCharge(state.foot, powerAge, raise * 0.18)
			elseif not showEffects then
				air.stop()
			end
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = state.saved.cframe:Lerp(cameraTarget, move)
			camera.Focus = state.saved.focus:Lerp(CFrame.new(focus), move)
			local fov = if showEffects then -7 * move - 2.1 * Sequence.ease(chargeAge / 0.84) else 0
			camera.FieldOfView = math.clamp(state.saved.fov + fov, 40, 95)
			return ball
		end,
		take = function()
			local source = state
			state = nil
			KickAnimation.clearPreparation()
			return source
		end,
		air = air,
		cancel = cancel,
		destroy = function()
			cancel()
			air.destroy()
		end,
	}
end

return Scene
