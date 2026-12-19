--!strict
local Sequence = require(game.ReplicatedStorage.Shared.Core.KickSequence)

local Camera = {}

type Occlusion = { params: RaycastParams, pull: number }

function Camera.aim(point: Vector3, offset: Vector3, focus: Vector3, ray: Occlusion, dt: number): CFrame
	local eye = point + offset
	local path = eye - focus
	local length = path.Magnitude
	local hit = workspace:Raycast(focus, path, ray.params)
	local target = if hit and hit.Normal.Y < 0.65
		then math.clamp(length - hit.Distance + 0.4, 0, math.max(0, length - 4))
		else 0
	-- Filter only the obstruction correction to keep the view attached to
	-- the ball across edges and posts.
	local step = (target - ray.pull) * (1 - math.exp(-15 * dt))
	ray.pull += math.clamp(step, -12 * dt, 24 * dt)
	if length > 0.001 then
		eye -= path / length * math.min(ray.pull, math.max(0, length - 4))
	end
	return CFrame.lookAt(eye, focus)
end

function Camera.ray(character: Model?): Occlusion
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	params.FilterDescendantsInstances = if character then { character } else {}
	return { params = params, pull = 0 }
end

-- Offset the eye around the moving ball. Interpolating between absolute
-- camera positions can put the lens inside the ball at a cut or a bounce.
function Camera.follow(
	position: Vector3,
	direction: Vector3,
	right: Vector3,
	sinceKick: number,
	duration: number,
	ray: Occlusion,
	dt: number
): (CFrame, Vector3)
	local behind = -direction
	local up = Vector3.yAxis
	local launch = Sequence.ease(sinceKick / 0.26)
	local final = Sequence.ease((sinceKick - duration + 0.64) / 0.64)
	local angle = math.rad(68 - 49 * launch + 55 * final)
	local radius = 5.6 + 5.1 * launch + 0.55 * final
	local height = 0.95 + 2.0 * launch - 0.35 * final
	local offset = (right * math.sin(angle) + behind * math.cos(angle)) * radius + up * height
	local focus = position + direction * (1.25 * launch - 1.72 * final) + up * 0.37
	return Camera.aim(position, offset, focus, ray, dt), focus
end

function Camera.home(
	position: Vector3,
	direction: Vector3,
	right: Vector3,
	progress: number,
	receiver: Vector3,
	final: CFrame,
	finalFocus: Vector3,
	ray: Occlusion,
	dt: number
): (CFrame, Vector3)
	local a = Sequence.ease(progress / 0.28)
	local angle = math.rad(74 + 87 * a)
	local offset = (right * math.sin(angle) - direction * math.cos(angle)) * (11.25 + 0.7 * a)
		+ Vector3.yAxis * (2.6 + 1.25 * a)
	local focus = position + direction * (-0.47 - 1.93 * a) + Vector3.yAxis * 0.37
	-- Stay near the side angle through the catch, then continue behind the player.
	local arrive = Sequence.ease((progress - 0.73) / 0.27) ^ 1.35
	if arrive > 0 then
		local towardFinal = (final.Position - receiver)
		offset = offset:Lerp(towardFinal, arrive) + right * (8 * math.sin(arrive * math.pi))
		focus = focus:Lerp(finalFocus, arrive)
	end
	if progress >= 1 then
		return final, finalFocus
	end
	return Camera.aim(position, offset, focus, ray, dt), focus
end

return Camera
