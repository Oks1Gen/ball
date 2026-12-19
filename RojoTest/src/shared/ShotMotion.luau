--!strict
local Config = require(script.Parent.GameConfig)
local Sequence = require(script.Parent.Core.KickSequence)
local SuperKick = require(script.Parent.Core.SuperKick)
local Motion = {}
Motion.BounceCount = 7
function Motion.contactTime(contact: number, duration: number, windup: number?, superKickSlope: number?)
	return (windup or Config.KickWindup) + duration * SuperKick.timeAt(contact / Motion.BounceCount, superKickSlope)
end
function Motion.position(startPosition: Vector3, distance: number, alpha: number, direction: Vector3?)
	alpha = math.clamp(alpha, 0, 1)
	local segment = alpha * Motion.BounceCount
	local bounce = math.min(Motion.BounceCount - 1, math.floor(segment))
	local phase = segment - bounce
	local height = math.max(1.2, 8 - bounce * 1.05)
	local forward = direction or -Vector3.zAxis
	return startPosition
		+ Vector3.new(0, math.sin(phase * math.pi) * height, 0)
		+ forward * (distance / Config.DistancePerStud * alpha),
		bounce
end

function Motion.returnPosition(landing: Vector3, receiver: Vector3, progress: number): Vector3
	local alpha = Sequence.ease(progress)
	local height = math.clamp((landing - receiver).Magnitude * 0.13, 3, 24)
	return landing:Lerp(receiver, alpha) + Vector3.yAxis * (math.sin(math.pi * alpha) * height)
end

return Motion
