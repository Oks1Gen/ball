--!strict
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Motion = require(game.ReplicatedStorage.Shared.Core.KickMotion)
local Perfect = require(game.ReplicatedStorage.Shared.Core.PerfectKick)
local Sequence = require(game.ReplicatedStorage.Shared.Core.KickSequence)
local SuperKick = require(game.ReplicatedStorage.Shared.Core.SuperKick)
local Kick = {}
local shots: { [number]: any } = {}
local preparation: any = nil
local active = {}
local rigs: { [Model]: any } = {}

-- Strip our last overlay before Animator evaluates the next walk/run pose.
-- Restore only a transform we still own, so other animation writers are respected.
local function restore(joints)
	for joint, entry in joints do
		if joint.Parent and entry.applied and joint.Transform:FuzzyEq(entry.applied, 0.00001) then
			joint.Transform = entry.base
		end
		entry.applied = nil
	end
end

RunService.PreAnimation:Connect(function()
	for _, joints in active do
		restore(joints)
	end
end)

local function angles(x: number, y: number?, z: number?): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

local function rigFor(character: Model, humanoid: Humanoid): any
	local rig: any = { bindings = {}, r15 = humanoid.RigType == Enum.HumanoidRigType.R15 }
	for _, joint in character:GetDescendants() do
		if joint:IsA("Motor6D") then
			rig.bindings[joint.Name] = { c0 = joint.C0, c1 = joint.C1 }
		elseif joint:IsA("AnimationConstraint") and joint.Attachment0 and joint.Attachment1 then
			rig.bindings[joint.Name] = { c0 = joint.Attachment0.CFrame, c1 = joint.Attachment1.CFrame }
		end
	end
	if rig.r15 then
		local b = rig.bindings
		local root, hip, knee, ankle = b.Root or b.RootJoint, b.LeftHip, b.LeftKnee, b.LeftAnkle
		if root and hip and knee and ankle then
			rig.root = root
			local pelvis = root.c0 * root.c1:Inverse()
			local upper = pelvis * hip.c0 * hip.c1:Inverse()
			local lower = upper * knee.c0 * knee.c1:Inverse()
			rig.plantedAnkle = lower * ankle.c0
			rig.upperBone = (hip.c1:Inverse() * knee.c0).Position
			rig.lowerBone = (knee.c1:Inverse() * ankle.c0).Position
			rig.scale = (rig.upperBone.Magnitude + rig.lowerBone.Magnitude) / 2
		end
	end
	return rig
end

local function between(from: Vector3, to: Vector3): CFrame
	local a, b = from.Unit, to.Unit
	local axis, dot = a:Cross(b), math.clamp(a:Dot(b), -1, 1)
	if axis.Magnitude < 0.00001 then
		return if dot > 0 then CFrame.identity else CFrame.fromAxisAngle(Vector3.xAxis, math.pi)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(dot))
end

-- Two-bone IK keeps the support foot planted while the pelvis shifts and turns.
-- Everything is root-local: the physics root and the player's movement stay untouched.
local function plant(rig: any, rootPose: CFrame, poses: { [string]: CFrame })
	if not rig.plantedAnkle then
		return
	end
	local hip, knee, ankle = rig.bindings.LeftHip, rig.bindings.LeftKnee, rig.bindings.LeftAnkle
	local pelvis = rig.root.c0 * rootPose * rig.root.c1:Inverse()
	local hipFrame = pelvis * hip.c0
	local target = rig.plantedAnkle.Position
	local delta = hipFrame:PointToObjectSpace(target)
	local u, l = rig.upperBone.Magnitude, rig.lowerBone.Magnitude
	local distance = math.clamp(delta.Magnitude, math.abs(u - l) + 0.0001, u + l - 0.0001)
	local direction = delta.Unit
	local forward = Vector3.new(0, 0, -1)
	local bend = forward - direction * forward:Dot(direction)
	if bend.Magnitude < 0.0001 then
		bend = Vector3.xAxis
	end
	local along = (u * u - l * l + distance * distance) / (2 * distance)
	local height = math.sqrt(math.max(0, u * u - along * along))
	poses.LeftHip = between(rig.upperBone, direction * along + bend.Unit * height)
	local upper = hipFrame * poses.LeftHip * hip.c1:Inverse()
	local kneeFrame = upper * knee.c0
	poses.LeftKnee = between(rig.lowerBone, kneeFrame:PointToObjectSpace(target))
	local lower = kneeFrame * poses.LeftKnee * knee.c1:Inverse()
	poses.LeftAnkle = (lower * ankle.c0).Rotation:Inverse() * rig.plantedAnkle.Rotation
end

local function pose(rig: any, p: { [string]: number }): { [string]: CFrame }
	local poses: { [string]: CFrame } = {}
	if rig.r15 then
		local scale = rig.scale or 1
		local rootPose = CFrame.new(p.x * scale, p.y * scale, p.z * scale) * angles(0, p.yaw, p.roll)
		if rig.plantedAnkle then
			-- Lean the entire chain about the planted ankle, keeping the support leg long.
			local pivot = rig.root.c0:PointToObjectSpace(rig.plantedAnkle.Position)
			rootPose = CFrame.new(pivot) * angles(0, 0, p.lean) * CFrame.new(-pivot) * rootPose
		end
		poses.Root, poses.RootJoint = rootPose, rootPose
		poses.RightHip = angles(p.hip, -p.yaw * 0.25, 4 * p.weight)
		poses.RightKnee, poses.RightAnkle = angles(p.knee), angles(p.ankle)
		poses.Waist = angles(p.chest, p.twist, p.side)
		poses.Neck = angles(p.head, -p.yaw * 0.35 - p.twist * 0.6, -(p.lean + p.side + p.roll) * 0.45)
		poses.LeftShoulder = angles(p.leftArm, -5 * p.weight, -p.leftSpread)
		poses.RightShoulder = angles(p.rightArm, 6 * p.weight, p.rightSpread)
		poses.LeftElbow, poses.RightElbow = angles(p.leftElbow), angles(p.rightElbow)
		poses.LeftWrist, poses.RightWrist = CFrame.identity, CFrame.identity
		plant(rig, rootPose, poses)
	else
		-- R6 has no knee joints; preserve its support leg and adapt to its joint axes.
		local rotations: { [string]: CFrame } = {
			["Right Hip"] = angles(p.hip * 0.8),
			["Left Hip"] = CFrame.identity,
			["RootJoint"] = angles(p.chest * 0.35, p.yaw * 0.4, (p.lean + p.side) * 0.45),
			["Left Shoulder"] = angles(p.leftArm, 0, -p.leftSpread),
			["Right Shoulder"] = angles(p.rightArm, 0, p.rightSpread),
			["Neck"] = angles(p.head, -p.yaw * 0.4),
		}
		for name, rotation in rotations do
			local bind = rig.bindings[name]
			if bind then
				local basis = bind.c0.Rotation
				poses[name] = basis:Inverse() * rotation * basis
			end
		end
	end
	return poses
end

local function advance(frame: CFrame, joint: any, offset: CFrame?): CFrame
	return frame * joint.c0 * (offset or CFrame.identity) * joint.c1:Inverse()
end

-- Solve a two-joint chain in the rig's local space. This keeps both feet on
-- their original footprints as the pelvis drops, and the hands at the ball.
local function reach(
	poses: { [string]: CFrame },
	parent: CFrame,
	bindings: any,
	names: { string },
	goal: Vector3,
	hint: Vector3
)
	local a, b, c = bindings[names[1]], bindings[names[2]], bindings[names[3]]
	if not a or not b or not c then
		return
	end
	local first = parent * a.c0
	local delta = first:PointToObjectSpace(goal)
	local upper = (a.c1:Inverse() * b.c0).Position
	local lower = (b.c1:Inverse() * c.c0).Position
	local u, l = upper.Magnitude, lower.Magnitude
	if delta.Magnitude < 0.001 or math.min(u, l) < 0.002 then
		return
	end
	local length = math.clamp(delta.Magnitude, math.abs(u - l) + 0.001, u + l - 0.001)
	local axis = delta.Unit
	local bend = first:VectorToObjectSpace(hint)
	bend -= axis * axis:Dot(bend)
	if bend.Magnitude < 0.001 then
		bend = axis:Cross(if math.abs(axis.Z) > 0.9 then Vector3.xAxis else Vector3.zAxis)
	end
	local along = (length * length + u * u - l * l) / (2 * length)
	local mid = axis * along + bend.Unit * math.sqrt(math.max(0, u * u - along * along))
	local rotation = between(upper, mid)
	local lowerJoint = advance(parent, a, rotation) * b.c0
	poses[names[1]] = rotation
	poses[names[2]] = between(lower, lowerJoint:PointToObjectSpace(first:PointToWorldSpace(axis * length)))
end

local limbs = {
	{ sign = -1, leg = { "LeftHip", "LeftKnee", "LeftAnkle" }, arm = { "LeftShoulder", "LeftElbow", "LeftWrist" } },
	{
		sign = 1,
		leg = { "RightHip", "RightKnee", "RightAnkle" },
		arm = { "RightShoulder", "RightElbow", "RightWrist" },
	},
}

local function hold(rig: any, reference: CFrame, ball: Vector3, bend: number, recoil: number?): { [string]: CFrame }
	local b = rig.bindings
	local origin = b.Root or b.RootJoint
	if not rig.r15 or not origin or not b.Waist then
		if recoil then
			local poses = {}
			for _, name in { "Left Shoulder", "Right Shoulder" } do
				local joint = b[name]
				if joint then
					local basis = joint.c0.Rotation
					poses[name] = basis:Inverse() * angles(75 - 17 * recoil) * basis
				end
			end
			return poses
		end
		return { RootJoint = angles(-28 * bend), ["Right Shoulder"] = angles(-28), ["Left Shoulder"] = angles(-28) }
	end
	local shift = CFrame.new(0, -0.93 * bend * (rig.scale or 1), 0.16 * bend) * angles(-4 * bend)
	local waist = angles(-52 * bend + (if recoil then -4 + 13 * recoil else 0), -9 * bend, 6 * bend)
	local poses = { Root = shift, RootJoint = shift, Waist = waist, Neck = angles(17 * bend) }
	local hips = advance(CFrame.identity, origin, shift)
	local torso = advance(hips, b.Waist, waist)
	local localBall = reference:PointToObjectSpace(ball)
	local neutral = advance(CFrame.identity, origin)
	for _, limb in limbs do
		local leg, sign = limb.leg, limb.sign
		if bend > 0.001 and b[leg[1]] and b[leg[2]] and b[leg[3]] then
			local ankle = advance(advance(neutral, b[leg[1]]), b[leg[2]]) * b[leg[3]].c0
			reach(poses, hips, b, leg, ankle.Position, Vector3.new(sign * 0.17, 0, -1))
			local shin = advance(advance(hips, b[leg[1]], poses[leg[1]]), b[leg[2]], poses[leg[2]])
			poses[leg[3]] = (shin * b[leg[3]].c0).Rotation:Inverse() * ankle.Rotation
		end
		local wrist = localBall + Vector3.new(sign * (0.38 + 0.08 * bend), 0.20 + 0.11 * bend, 0.16 - 0.12 * bend)
		reach(poses, torso, b, limb.arm, wrist, Vector3.new(sign * 0.82, -0.15, 0.52))
	end
	return poses
end

function Kick.prepare(character: Model, phase: number, ball: Vector3, bend: number, weight: number)
	if not preparation or preparation.character ~= character then
		preparation = { character = character }
	end
	preparation.phase, preparation.ball, preparation.bend, preparation.weight = phase, ball, bend, weight
	preparation.recoil = nil
end

function Kick.receive(character: Model, ball: Vector3, weight: number, recoil: number)
	Kick.prepare(character, 0, ball, 0, weight)
	preparation.recoil = recoil
end

function Kick.clearPreparation()
	preparation = nil
end

function Kick.play(
	userId: number,
	started: number,
	perfectCount: number?,
	windup: number?,
	fromPhase: number?,
	rare: boolean?
)
	shots[userId] =
		{ started = started, perfect = perfectCount or 0, windup = windup, from = fromPhase or 0, rare = rare }
end

function Kick.stop(userId: number)
	shots[userId] = nil
end

local function reset(character)
	local joints = active[character]
	if joints then
		restore(joints)
		active[character] = nil
		rigs[character] = nil
	end
end

-- Support classic Motor6D and upgraded AnimationConstraint rigs after Animator evaluation.
RunService.PreSimulation:Connect(function()
	local now = workspace:GetServerTimeNow()
	local seen = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not hum or hum.Health <= 0 then
			continue
		end
		local phase
		local manual = false
		local rareFollow = 0
		local prep = if preparation and preparation.character == character then preparation else nil
		local started = character:GetAttribute("TrainingStarted")
		if character:GetAttribute("TrainingLane") and started then
			phase = (now - started) % Config.TrainingCycle
		elseif shots[player.UserId] then
			local shot = shots[player.UserId]
			manual = shot.windup ~= nil
			if shot.rare then
				local release = now - shot.started - shot.windup
				rareFollow = Sequence.ease(release / 0.085) * (1 - Sequence.ease((release - 0.32) / 0.21))
			end
			phase = if shot.rare
				then SuperKick.pose(now - shot.started, shot.from)
				elseif manual then Sequence.strikePose(now - shot.started, shot.windup, shot.from)
				else Perfect.phase(now - shot.started, shot.perfect)
			if phase >= Motion.Duration then
				shots[player.UserId] = nil
				phase = nil
			end
		elseif prep then
			manual = true
			phase = prep.phase
		end
		if not phase or phase < 0 or phase >= Motion.Duration then
			reset(character)
			continue
		end
		seen[character] = true
		if not active[character] then
			local joints = {}
			for _, joint in character:GetDescendants() do
				if joint:IsA("Motor6D") or joint:IsA("AnimationConstraint") then
					joints[joint] = { base = joint.Transform, applied = nil }
				end
			end
			active[character] = joints
			rigs[character] = rigFor(character, hum)
		end
		local p = Motion.sample(phase, Config.KickContact, manual)
		-- The side shot carries the striking leg through above the support foot.
		p.hip += 39 * rareFollow
		p.knee += 14 * rareFollow
		local rig = rigs[character]
		local poses = pose(rig, p)
		local weight = p.weight
		if prep and prep.weight > 0 then
			local root = character.PrimaryPart
			if root then
				local carried = hold(rig, root.CFrame, prep.ball, prep.bend, prep.recoil)
				for joint in active[character] do
					local name = joint.Name
					poses[name] = (poses[name] or CFrame.identity):Lerp(carried[name] or CFrame.identity, prep.weight)
				end
				weight = math.max(weight, prep.weight)
			end
		end
		for joint, entry in active[character] do
			if not joint.Parent then
				continue
			end
			local offset = poses[joint.Name]
			if offset then
				entry.base = joint.Transform
				entry.applied = entry.base:Lerp(offset, weight)
				joint.Transform = entry.applied
			end
		end
	end
	for character in active do
		if not seen[character] then
			reset(character)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	shots[player.UserId] = nil
end)
return Kick
