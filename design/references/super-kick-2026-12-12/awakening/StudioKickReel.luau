--!nonstrict
-- Local cinematic rehearsal. Only explicitly started in a Studio client.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and RunService:IsClient())
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Shared = game.ReplicatedStorage.Shared
local Refs = require(Shared.WorldRefs)
local Config = require(Shared.GameConfig)
local Balls = require(Shared.BallVisuals)
local Super = require(Shared.Core.SuperKick)
local Motion = require(Shared.Core.KickMotion)
local Art = require(script.Parent.SuperKickArt)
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

local Reel = {}
local Lighting = game:GetService("Lighting")
local V, C, CF = Vector3.new, Color3.fromRGB, CFrame.new
local sin, cos, pi = math.sin, math.cos, math.pi
local up = Vector3.yAxis
local function ease(a, b, x)
	local v = math.clamp((x - a) / (b - a), 0, 1)
	return v * v * (3 - 2 * v)
end
local function pulse(t, c, w)
	return ease(c - w * 0.3, c, t) * ease(c + w, c, t)
end
local function add(kind, parent, values)
	local obj = Instance.new(kind)
	for k, v in values do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end
-- Hand-drawn ink shapes in 1000-unit design space. The left eye and temple
-- are reflected across the brow. The iris, lid and sigils animate independently.
local function inkPlate(s, style)
	local sz = if style == "iris" then 256 elseif style == "spirit" then 1024 else 768
	local size = Vector2.new(sz, sz)
	local img = assert(game:GetService("AssetService"):CreateEditableImage({ Size = size }), "Texture budget")
	table.insert(s.plates, img)
	local data = buffer.create(sz * sz * 4)
	local function color(hex, alpha)
		return bit32.bor(
			bit32.lshift(alpha or 255, 24),
			bit32.lshift(hex % 256, 16),
			bit32.band(hex, 65280),
			bit32.rshift(hex, 16)
		)
	end
	local function fill(hex, xy, flip, alpha)
		local rgba = color(hex, alpha)
		local x, y = {}, {}
		local low, high = sz, 0
		for j = 1, #xy, 2 do
			local h = xy[j + 1] * sz / 1000
			table.insert(x, (if flip then 1000 - xy[j] else xy[j]) * sz / 1000)
			table.insert(y, h)
			low = math.min(low, h)
			high = math.max(high, h)
		end
		local hits = {}
		for row = math.max(0, math.ceil(low - 0.5)), math.min(sz - 1, math.floor(high - 0.5)) do
			local cy = row + 0.5
			table.clear(hits)
			local a = #y
			for b, v in y do
				if (y[a] > cy) ~= (v > cy) then
					table.insert(hits, x[a] + (cy - y[a]) * (x[b] - x[a]) / (v - y[a]))
				end
				a = b
			end
			table.sort(hits)
			for j = 1, #hits - 1, 2 do
				local to = math.min(sz - 1, math.floor(hits[j + 1] - 0.5))
				for px = math.max(0, math.ceil(hits[j] - 0.5)), to do
					buffer.writeu32(data, 4 * (row * sz + px), rgba)
				end
			end
		end
	end
	local function pair(c, xy, a)
		fill(c, xy, false, a)
		fill(c, xy, true, a)
	end
	local function ellipse(c, x, y, rx, ry, mir, a)
		local poly = {}
		for i = 0, 59 do
			local ang = i * pi / 30
			table.insert(poly, x + rx * cos(ang))
			table.insert(poly, y + ry * sin(ang))
		end
		if mir then
			pair(c, poly, a)
		else
			fill(c, poly, false, a)
		end
	end
	local dark = 0x08051a
	if style == "ink" then
		-- shadow under the brow, two strokes for each lash and sharp, raked lids
		pair(0x491133, { 68, 225, 230, 260, 457, 387, 490, 450, 412, 417, 252, 385, 146, 343 }, 105)
		pair(0x270c2e, { 97, 291, 253, 330, 373, 389, 458, 464, 432, 500, 329, 550, 216, 521, 151, 459 }, 170)
		pair(0x100921, { 61, 190, 173, 205, 249, 230, 341, 283, 408, 339, 472, 419, 392, 365, 254, 283, 160, 231 })
		pair(0x69113d, { 101, 206, 228, 228, 322, 278, 385, 332, 269, 270 })
		pair(dark, { 83, 266, 206, 286, 338, 346, 430, 415, 469, 482, 400, 456, 265, 366, 171, 333 })
		pair(dark, {
			84,
			312,
			157,
			327,
			246,
			346,
			344,
			383,
			423,
			437,
			447,
			490,
			414,
			477,
			393,
			508,
			342,
			538,
			281,
			546,
			214,
			527,
			169,
			478,
			130,
			386,
		})
		pair(dark, { 88, 351, 168, 388, 193, 449, 118, 391, 146, 401 })
		pair(dark, { 133, 437, 183, 455, 227, 524, 179, 492, 155, 506, 167, 478 })
		pair(dark, { 189, 488, 237, 522, 241, 565, 222, 535, 201, 535 })
		pair(dark, { 217, 518, 342, 531, 414, 486, 377, 529, 318, 548, 289, 547, 267, 576, 272, 546, 226, 527 })
		pair(0x0b2540, { 147, 356, 258, 379, 365, 421, 421, 466, 394, 503, 333, 530, 278, 536, 209, 509, 175, 467 })
		pair(0x052630, { 179, 393, 305, 411, 389, 456, 394, 494, 350, 514, 312, 530, 251, 521, 214, 492 })
		pair(0x087385, { 200, 482, 254, 520, 327, 528, 371, 514, 338, 532, 268, 536 })
		pair(0x2d0b32, { 167, 559, 205, 549, 256, 567, 206, 558 })
		pair(0x250526, { 141, 545, 183, 521, 191, 527 })
		pair(dark, { 428, 420, 394, 379, 301, 317, 386, 360 })
		pair(dark, { 478, 391, 455, 341, 465, 374 })
		pair(dark, { 444, 327, 473, 357, 457, 333 })
		-- nose, shadow and thin crease
		fill(0x572037, { 501, 515, 476, 594, 494, 604, 518, 585, 489, 591 }, false, 167)
		fill(dark, { 457, 579, 487, 600, 490, 618, 477, 598 })
		fill(dark, { 506, 601, 535, 583, 517, 600 })
		fill(dark, { 381, 674, 473, 690, 540, 691, 614, 670, 558, 700, 460, 701 })
		fill(0x49203a, { 460, 738, 537, 738, 494, 748 })
	elseif style == "lid" then
		pair(0x331330, { 120, 305, 301, 350, 443, 465, 453, 529, 266, 554, 154, 504 }, 148)
		pair(dark, { 99, 369, 207, 436, 320, 480, 433, 495, 455, 524, 363, 525, 276, 512, 172, 462 })
		pair(dark, { 133, 465, 192, 457, 230, 490, 168, 474 })
		pair(dark, { 97, 222, 246, 256, 398, 381, 473, 456, 315, 351 })
		pair(0x220a21, { 443, 561, 367, 558, 238, 522, 368, 551 })
		fill(0x1e0e25, { 463, 598, 493, 607, 532, 590, 494, 618 })
		fill(dark, { 394, 686, 456, 681, 583, 687, 606, 702, 552, 696, 442, 695 })
	elseif style == "curse" then
		-- broken scarlet cheek marks and a crest above the nose
		pair(0x13041c, { 86, 451, 101, 510, 181, 566, 167, 593, 341, 622, 222, 573, 242, 570, 147, 526 })
		pair(0x17091e, { 56, 523, 118, 605, 240, 667, 182, 617, 282, 659, 249, 629, 132, 590 })
		pair(0x24091f, { 114, 636, 166, 686, 216, 713, 186, 709, 212, 768, 159, 710 })
		pair(0xff126c, { 117, 527, 186, 574, 184, 584, 254, 600, 173, 587, 178, 575 })
		pair(0xf90653, { 87, 566, 145, 603, 190, 633, 133, 609 })
		pair(dark, { 425, 209, 449, 259, 472, 262, 499, 322, 449, 286 })
		pair(dark, { 437, 291, 485, 327, 499, 364, 458, 317 })
		fill(dark, { 500, 135, 527, 231, 500, 294, 473, 231 })
		fill(0xed076c, { 500, 155, 514, 230, 500, 269, 486, 230 })
		pair(dark, { 417, 506, 383, 546, 404, 541, 386, 600, 420, 557, 413, 549 })
		pair(0x171028, { 302, 537, 324, 585, 311, 563, 303, 569, 293, 540 })
		-- angular grin with long canines
		fill(dark, {
			311,
			649,
			370,
			666,
			441,
			680,
			518,
			679,
			606,
			664,
			692,
			629,
			642,
			689,
			588,
			725,
			515,
			750,
			450,
			749,
			390,
			714,
			357,
			683,
		})
		fill(0x8c124f, { 371, 683, 478, 705, 597, 681, 654, 655, 591, 717, 503, 741, 458, 737 })
		fill(0xffe6f4, {
			354,
			668,
			433,
			686,
			505,
			690,
			606,
			673,
			660,
			651,
			603,
			692,
			584,
			716,
			582,
			698,
			548,
			706,
			503,
			714,
			450,
			712,
			408,
			701,
			405,
			719,
			388,
			691,
		})
		fill(0xffebfb, { 432, 721, 499, 725, 572, 709, 523, 733, 464, 738 })
		pair(0x270824, { 339, 673, 295, 678, 336, 655, 314, 617, 346, 654 })
		pair(dark, { 380, 743, 436, 774, 449, 790, 398, 762 })
	elseif style == "iris" then
		for i = 0, sz - 1 do
			for j = 0, sz - 1 do
				local x, y = (j + 0.5) / sz * 2 - 1, (i + 0.5) / sz * 2 - 1
				local r = math.sqrt(x * x + y * y)
				if r < 1 then
					local q = math.atan2(y, x)
					local grain = sin(q * 45 + r * 4) * 0.083 + sin(q * 87 - r * 2) * 0.1
					local rim = math.exp(-((r - 0.72) ^ 2) * 530)
					local a = (1 - r) ^ 0.65
					local R = math.clamp(5 + 175 * rim + 190 * a ^ 4, 0, 255)
					local G = math.clamp(47 + 390 * a + grain * 101 + rim * 70, 0, 255)
					local B = math.clamp(90 + 264 * a + grain * 67 + rim * 100, 0, 255)
					buffer.writeu32(
						data,
						(i * sz + j) * 4,
						color(
							math.floor(R) * 65536 + math.floor(G) * 256 + math.floor(B),
							math.floor(255 * ease(1, 0.79, r))
						)
					)
				end
			end
		end
		ellipse(0xafffff, 500, 500, 191, 191, false, 240)
		fill(0x043243, { 500, 177, 550, 462, 548, 553, 500, 824, 450, 562, 449, 470 })
		fill(0xffffff, { 501, 250, 522, 477, 506, 712, 486, 491 })
		ellipse(0xffffff, 358, 366, 76, 73)
		ellipse(0xf0ffff, 304, 516, 28, 28)
		ellipse(0xeeffff, 676, 618, 31, 31)
	elseif style == "spirit" then
		-- broken contour of a second, much larger face in the aura
		pair(0x10001b, {
			501,
			255,
			360,
			219,
			251,
			268,
			166,
			307,
			115,
			219,
			88,
			82,
			52,
			15,
			32,
			220,
			85,
			399,
			188,
			501,
			138,
			420,
			129,
			527,
			253,
			669,
			208,
			631,
			294,
			787,
			420,
			890,
			501,
			942,
		})
		pair(0x410527, { 49, 63, 40, 204, 115, 351, 278, 435, 146, 319, 73, 203 })
		pair(0xff0f67, { 50, 34, 32, 104, 28, 198, 62, 289, 116, 338, 65, 278, 37, 197 })
		pair(0xce085a, { 117, 232, 193, 342, 297, 395, 165, 282, 102, 119 })
		pair(0xff1a68, { 99, 389, 141, 452, 308, 578, 280, 505, 347, 610, 246, 529, 242, 548 })
		pair(0x070215, { 144, 327, 320, 378, 488, 434, 502, 691, 309, 667, 258, 554, 285, 547 })
		pair(0x09031a, { 282, 324, 252, 180, 210, 82, 260, 111, 359, 237, 412, 334 })
		pair(0xca0454, { 215, 93, 260, 116, 306, 211, 266, 168, 302, 281, 257, 178 })
		pair(0xff1754, { 290, 343, 374, 382, 455, 469, 348, 408 })
		pair(0x073658, { 227, 397, 397, 482, 459, 559, 347, 544, 286, 498 })
		pair(0x0effeb, { 233, 416, 369, 482, 438, 542, 360, 533, 300, 503 })
		pair(0xf6ffff, { 292, 461, 388, 506, 366, 529, 338, 514 })
		pair(0x06031a, { 336, 421, 364, 480, 354, 562, 343, 502 })
		pair(0x9c0148, { 263, 533, 311, 583, 417, 597, 304, 559 })
		pair(0x600128, { 265, 603, 416, 674, 502, 685, 502, 830, 346, 778 })
		pair(0x090316, { 251, 577, 330, 639, 424, 678, 502, 691, 502, 807, 421, 797, 347, 744 })
		for j = 0, 6 do
			local x = 301 + 28 * j
			local y = 647 + 50 * math.sin(j * 0.24)
			local l = if j == 1 then 109 else 51 - j * 4
			pair(0xff2571, { x, y, x + 25, y + 9, x + 22, y + l })
			pair(0xffe0f6, { x + 4, y + 2, x + 19, y + 8, x + 13, y + l * 0.55 })
			if j >= 2 then
				pair(0xff216f, { x + 3, y + 79, x + 26, y + 82, x + 15, y + 52 })
			end
		end
		pair(0xda0754, { 388, 277, 431, 332, 470, 321, 496, 457, 459, 354, 443, 363 })
		pair(0xd9114a, { 300, 779, 381, 824, 440, 899, 358, 847 })
		fill(0xff1859, { 500, 198, 531, 292, 500, 399, 469, 292 })
		fill(0x18051e, { 500, 231, 521, 291, 500, 330, 480, 291 })
	end
	img:WritePixelsBuffer(Vector2.zero, size, data)
	return img
end
-- Piecewise speed ramps preserve the contact and the four authored hold poses.
local function stageTime(u)
	if u < 0.65 then
		return 0.69 * u / 0.65
	end
	if u < 1.4 then
		return 0.69 + 0.54 * (u - 0.65) / 0.75
	end
	if u < 2.5 then
		return 1.23 + 0.85 * (u - 1.4) / 1.1
	end
	if u < 4.5 then
		return 2.08 + 0.47 * (u - 2.5) / 2
	end
	if u < 6.1 then
		local v = (u - 4.5) / 1.6
		return 2.55 + 0.74 * (0.5 * v + 0.5 * v ^ 3)
	end
	if u < 6.7 then
		local v = (u - 6.1) / 0.6
		return 3.29 + 0.36 * (0.37 * v + 0.63 * v ^ 2.7)
	end
	if u < 6.85 then
		return 3.65 + 0.1 * (u - 6.7) / 0.15
	end
	if u < 7.9 then
		local v = (u - 6.85) / 1.05
		return 3.75 + 0.49 * (0.38 * v + 0.62 * v ^ 3.1)
	end
	if u < 8.8 then
		return 4.24 + 1.1 * (u - 7.9) / 0.90
	end
	return 5.34 + 1.06 * (u - 8.8) / 0.9
end
local function puppet(original, folder, base)
	local arch = original.Archivable
	original.Archivable = true
	local model = original:Clone()
	original.Archivable = arch
	model.Name = "ReelAthlete"
	local hum = model:FindFirstChildOfClass("Humanoid")
	local rig = rigFor(model, hum)
	local root = model.HumanoidRootPart
	local head = model.Head
	local links = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = true
			item.CanCollide = false
			item.CanQuery = false
			item.CanTouch = false
			item.LocalTransparencyModifier = 0
			item.CastShadow = true
		elseif
			item:IsA("Motor6D")
			or item:IsA("Weld")
			or item:IsA("AnimationConstraint")
			or item:IsA("RigidConstraint")
		then
			local a, b, c0, c1
			if item:IsA("AnimationConstraint") or item:IsA("RigidConstraint") then
				a, b = item.Attachment0, item.Attachment1
				if a and b then
					c0, c1 = a.CFrame, b.CFrame
					a, b = a.Parent, b.Parent
				end
			else
				a, b, c0, c1 = item.Part0, item.Part1, item.C0, item.C1
			end
			if a and b then
				table.insert(links, { a, b, c0, c1, item.Name })
			end
			item:Destroy()
		elseif
			item:IsA("LuaSourceContainer")
			or item:IsA("BillboardGui")
			or item:IsA("Animator")
			or item:IsA("ParticleEmitter")
			or item:IsA("Trail")
		then
			item:Destroy()
		end
	end
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.EvaluateStateMachine = false
	model.Parent = folder
	local height = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + root.Size.Y / 2
	local function set(t, rest)
		local dt = t - 3.65
		local phase = if t < 0.7
			then 0.063 + 0.18 * ease(-0.06, 0.77, t)
			elseif t < 2.58 then 0.24 + 0.064 * ease(0.7, 1.9, t) + 0.012 * sin(t * 5)
			elseif t < 3.19 then 0.304 + 0.024 * ease(2.58, 3.19, t)
			elseif t < 3.65 then 0.328 + 0.144 * ((t - 3.19) / 0.46) ^ 2.12
			else 0.472 + 0.097 * ease(0.044, 0.276, dt) + 0.25 * ease(0.48, 0.93, dt)
		local p = Motion.sample(phase, Config.KickContact, true)
		-- Lower the pelvis into the strike while keeping the support ankle planted.
		local drive = if rest then 0 else ease(-0.047, 0, dt) ^ 3 * ease(0.205, 0.052, dt)
		p.y -= 0.14 * drive
		p.z -= 0.049 * drive
		local follow = ease(0.05, 0.24, dt) * ease(0.81, 0.45, dt)
		p.hip += 31 * follow
		p.knee += 15 * follow
		p.head += (-17 * ease(1.71, 2.1, t) * ease(2.36, 2.18, t) + 7 * ease(2.14, 2.37, t) * ease(2.74, 2.55, t))
		local poses = pose(rig, p)
		root.CFrame = base * CF(0, height, 0)
		local seen = { [root] = true }
		for _ = 1, 12 do
			local more = false
			for _, edge in links do
				local a, b, c0, c1, name = table.unpack(edge)
				local joint = c0 * (poses[name] or CFrame.identity) * c1:Inverse()
				if seen[a] and not seen[b] then
					b.CFrame = a.CFrame * joint
					seen[b] = true
					more = true
				elseif seen[b] and not seen[a] then
					a.CFrame = b.CFrame * joint:Inverse()
					seen[a] = true
					more = true
				end
			end
			if not more then
				break
			end
		end
		for _, node in model:GetDescendants() do
			if node:IsA("BasePart") and not seen[node] then
				node.Transparency = 1
			end
		end
	end
	set(3.65, true)
	return model, set, head, model:FindFirstChild("RightFoot") or model["Right Leg"]
end

local function setup(s)
	local char = player.Character
	local camera = workspace.CurrentCamera
	local pg = player.PlayerGui
	local world = Refs.world(1)
	local floor = Refs.kickZoneFloor(world)
	local y = Refs.kickZoneSurface(world)
	local axis = floor.CFrame.LookVector
	local right = floor.CFrame.RightVector
	local basePos = (floor.CFrame * CF(13.45, 0, -floor.Size.Z / 2 + 4.4)).Position
	local base = CF(basePos.X, y + 0.066, basePos.Z) * floor.CFrame.Rotation
	local pos = base.Position
	local group = add("Folder", workspace, { Name = "StudioSuperKickRehearsal" })
	s.group = group
	local model, set, head, foot = puppet(char, group, base)
	local ball = Balls.create("Smooth", Config.ballDiameter(1), 1)
	ball.Parent = group
	local radius = Config.ballDiameter(1) / 2
	local best = -math.huge
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			for h = -1, 1, 2 do
				local d = foot.CFrame * (foot.Size * V(x, h, z) * 0.5) - pos
				local reach = axis:Dot(d) + math.sqrt(math.max(0.002, radius ^ 2 - (d.Y - radius) ^ 2))
				best = math.max(best, reach)
			end
		end
	end
	local start = pos + axis * (best - 0.085) + up * (radius + 0.014) + right * (foot.Position - pos):Dot(right)
	local hit = start - axis * radius
	local function at(x, h, z)
		return pos + right * x + up * h + axis * z
	end
	local magenta = C(255, 1, 90)
	local pink = C(255, 31, 153)
	local red = C(235, 0, 49)
	local sky = C(28, 186, 255)
	local blue = C(21, 53, 255)
	local white = C(255, 232, 248)
	local ink = C(10, 0, 24)
	local cyan = C(10, 255, 234)
	s.plates = {}
	local image = inkPlate(s, "ink")
	local facePlane
	local eyes = {}
	local function mountPlane(name, w, h, pixels)
		local p = add("Part", group, {
			Name = name,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Transparency = 1,
			Size = V(w, h, 0.01),
		})
		p:SetAttribute("PartRole", "LocalVisualEffect")
		local surface = add(
			"SurfaceGui",
			p,
			{ CanvasSize = Vector2.new(pixels, pixels), LightInfluence = 0, Face = Enum.NormalId.Front }
		)
		return p, surface
	end
	local function stamp(surface, art, z)
		return add("ImageLabel", surface, {
			BackgroundTransparency = 1,
			ImageContent = Content.fromObject(art),
			Size = UDim2.fromScale(1, 1),
			ZIndex = z,
		})
	end
	for _, d in head:GetChildren() do
		if d:IsA("Decal") then
			d:Destroy()
		end
	end
	if head:IsA("MeshPart") then
		head.TextureID = ""
	end
	local surface
	facePlane, surface = mountPlane("Awakening", 1.14, 1.08, 1024)
	local line = stamp(surface, image, 2)
	local shut = stamp(surface, inkPlate(s, "lid"), 3)
	local grin = stamp(surface, inkPlate(s, "curse"), 4)
	local iris = inkPlate(s, "iris")
	for i = 1, 2 do
		local e = stamp(surface, iris, 5)
		e.AnchorPoint = Vector2.new(0.5, 0.5)
		e.Position = UDim2.fromScale(if i == 1 then 0.304 else 0.696, 0.455)
		eyes[i] = e
	end
	local veil, spiritSurface = mountPlane("Shadow", 15, 12, 1024)
	local spirit = stamp(spiritSurface, inkPlate(s, "spirit"), 1)
	local rocks = {}
	for i = 1, 56 do
		local stone = add(if i % 3 == 1 then "WedgePart" else "Part", group, {
			Name = "Fracture",
			Color = if i % 3 == 0 then C(39, 7, 37) else C(9, 4, 29),
			Material = Enum.Material.Slate,
			CastShadow = false,
			Anchored = true,
			CanQuery = false,
			CanTouch = false,
			CanCollide = false,
			Transparency = 1,
		})
		stone:SetAttribute("PartRole", "LocalVisualEffect")
		rocks[i] = stone
	end
	local hair = {}
	for _, v in model:GetChildren() do
		if v:IsA("Accessory") and v:FindFirstChild("Handle") then
			local mesh = v.Handle
			if
				mesh:IsA("MeshPart")
				and (v.AccessoryType == Enum.AccessoryType.Hair or mesh:FindFirstChild("HairAttachment"))
			then
				table.insert(hair, { mesh, mesh.Color, mesh.TextureID })
			end
		end
	end
	Art.preload()
	local athlete = add(
		"Highlight",
		group,
		{ Adornee = model, FillColor = magenta, OutlineColor = pink, DepthMode = Enum.HighlightDepthMode.Occluded }
	)
	local orb = add("Highlight", group, {
		Adornee = ball,
		FillColor = sky,
		OutlineColor = white,
		FillTransparency = 0.94,
		DepthMode = Enum.HighlightDepthMode.Occluded,
	})
	local fx = add("Part", group, {
		Name = "BeamAnchor",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		CFrame = base,
		Size = V(0.1, 0.1, 0.1),
	})
	fx:SetAttribute("PartRole", "LocalVisualEffect")
	local source = add("Attachment", fx, {})
	local lamp = add("PointLight", source, { Color = pink, Brightness = 4, Range = 6 })
	local flash = add("BloomEffect", camera, { Threshold = 0.60, Size = 45, Intensity = 1.52 })
	local grade = add("ColorCorrectionEffect", camera, {})
	s.flash = flash
	s.grade = grade
	local gui = add(
		"ScreenGui",
		pg,
		{ Name = "SuperKickFilm", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 2001 }
	)
	s.gui = gui
	local hidden = {}
	local invisible = {}
	local function avoid(item)
		if not item then
			return
		end
		for _, p in item:GetDescendants() do
			if p:IsA("BasePart") then
				invisible[p] = p.LocalTransparencyModifier
			end
		end
	end
	avoid(char)
	avoid(workspace:FindFirstChild("HeldBall"))
	local clientFX = workspace:FindFirstChild("SkippingClientEffects")
	if clientFX then
		avoid(clientFX:FindFirstChild("PetFollowers"))
	end
	local safe = pg:FindFirstChild("SkippingHUD") and pg.SkippingHUD:FindFirstChild("SafeArea")
	local wasVisible = safe and safe.Visible
	local clock, exposure = Lighting.ClockTime, Lighting.ExposureCompensation
	local cf, foc, fov, mode = camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType
	local function conceal(item)
		if item ~= gui and item.Enabled and not item:IsDescendantOf(group) then
			hidden[item] = true
			item.Enabled = false
		end
	end
	s.restore = function()
		for p, alpha in invisible do
			if p.Parent then
				p.LocalTransparencyModifier = alpha
			end
		end
		if safe and safe.Parent then
			safe.Visible = wasVisible
		end
		for q in hidden do
			if q.Parent then
				q.Enabled = true
			end
		end
		Lighting.ClockTime = clock
		Lighting.ExposureCompensation = exposure
		camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType = cf, foc, fov, mode
	end
	for _, item in pg:GetChildren() do
		if item:IsA("ScreenGui") then
			conceal(item)
		end
	end
	for _, item in world:GetDescendants() do
		if item:IsA("BillboardGui") or item:IsA("SurfaceGui") then
			conceal(item)
		end
	end
	local function full(z, col)
		return add("Frame", gui, {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = col,
			BackgroundTransparency = 1,
			ZIndex = z,
		})
	end
	local wash = full(12, white)
	local matte = full(40, Color3.new())
	local counter = {}
	for i = 1, 12 do
		local item = full(60, white)
		item.Position = UDim2.fromScale(0.28 + 0.04 * i, 0)
		item.Size = UDim2.fromScale(0.04, 0.016)
		item.Visible = false
		counter[i] = item
	end
	local lightMap = game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(128, 128) })
	s.lightMap = lightMap
	local rgba = buffer.create(128 * 128 * 4)
	for y = 0, 127 do
		for x = 0, 127 do
			local d = math.sqrt((x - 63.5) ^ 2 + (y - 63.5) ^ 2) / 64
			local a = math.max(0, 1 - d) ^ 3.4
			buffer.writeu32(rgba, 4 * (x + y * 128), 16777215 + math.floor(a * 255) * 16777216)
		end
	end
	lightMap:WritePixelsBuffer(Vector2.zero, Vector2.new(128, 128), rgba)
	local halos = {}
	for i = 1, 13 do
		halos[i] = add("ImageLabel", gui, {
			ImageContent = Content.fromObject(lightMap),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
		})
	end
	local rng = Random.new(771)
	local speed, spots, labels = {}, {}, {}
	for i = 1, 123 do
		local outer = full(4, if i % 3 == 0 then ink else pink)
		outer.AnchorPoint = Vector2.new(0.5, 0.5)
		add("UIGradient", outer, {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.65, 0),
				NumberSequenceKeypoint.new(1, 0.86),
			}),
		})
		speed[i] = { outer, rng:NextNumber(0, 2 * pi), rng:NextNumber(), rng:NextNumber(0.3, 0.96) }
	end
	for i = 1, 10 do
		spots[i] = add(
			"ImageLabel",
			gui,
			{ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9, Visible = false }
		)
	end
	for i = 1, 52 do
		local l = add("TextLabel", gui, {
			Font = Enum.Font.GothamBlack,
			Text = ({ "07", "×5", "01", "100", "×", "5", "01", "7" })[i % 8 + 1],
			TextScaled = true,
			TextColor3 = white,
			TextStrokeColor3 = magenta,
			BackgroundTransparency = 1,
			ZIndex = 3,
			AnchorPoint = Vector2.new(0.5, 0.5),
		})
		labels[i] = l
	end
	local beams = {}
	local count = 0
	local function ribbon(a, b, w0, w1, col, opacity, tangent0, tangent1, glare)
		if opacity < 0.015 or w0 + w1 < 0.003 then
			return
		end
		count += 1
		local item = beams[count]
		if not item then
			local aa = add("Attachment", fx, {})
			local bb = add("Attachment", fx, {})
			local strip = add(
				"Beam",
				fx,
				{ Attachment0 = aa, Attachment1 = bb, FaceCamera = true, LightInfluence = 0, Segments = 20 }
			)
			item = { aa, bb, strip }
			beams[count] = item
		end
		local aa, bb, line = item[1], item[2], item[3]
		line.Enabled = true
		local function attach(node, pt, d)
			if not d or d.Magnitude < 0.001 then
				node.WorldCFrame = CF(pt)
				return 0
			end
			local x = d.Unit
			local z = x:Cross(if math.abs(x.Y) > 0.95 then right else up).Unit
			node.WorldCFrame = CFrame.fromMatrix(pt, x, z:Cross(x), z)
			return d.Magnitude
		end
		line.CurveSize0 = attach(aa, a, tangent0)
		line.CurveSize1 = attach(bb, b, tangent1)
		line.Width0, line.Width1 = w0, w1
		line.Color = ColorSequence.new(col)
		line.Transparency = NumberSequence.new(1 - math.clamp(opacity, 0, 1))
		line.LightEmission = if col == ink then 0 else 0.44
		line.Brightness = glare or (if col == ink then 1 else 4)
	end
	local function stroke(a, b, width, col, strength, d, e, solid)
		if solid then
			ribbon(a, b, width * 2.7, 0.024, ink, strength, d, e, 1)
		end
		ribbon(a, b, width * 2, 0.011, col, strength * 0.34, d, e, 5)
		ribbon(a, b, width, 0.01, col, strength, d, e, 3.5)
		ribbon(a, b, width * 0.34, 0.006, white, strength * 0.94, d, e, 5)
	end
	local function arc(center, x, z, rad, angle, length, width, col, alpha, high)
		local b = angle + length
		local function atAngle(a)
			return x * cos(a) + z * sin(a)
		end
		local size = rad * 4 / 3 * math.tan(length * 0.25)
		local p = center + atAngle(angle) * rad
		local q = center + atAngle(b) * rad + up * high
		stroke(
			p,
			q,
			width,
			col,
			alpha,
			atAngle(angle + pi / 2) * size + up * high * 0.28,
			atAngle(b + pi / 2) * size + up * high * 0.28,
			true
		)
	end
	local function bolt(p, q, width, color, t, id, strength)
		local prev = p
		for k = 1, 7 do
			local u = k / 7
			local a = k * 25.8 + id * 22.3 + math.floor(t * 22) * 1.46
			local d = (right * sin(a) + up * cos(2.5 * a) + axis * cos(a)) * 0.34 * sin(pi * u)
			local dest = p:Lerp(q, u) + d
			ribbon(prev, dest, width * (1 - 0.5 * u), width * 0.65, color, strength, nil, nil, 4)
			ribbon(prev, dest, width * 0.34, 0.014, white, strength, nil, nil, 6)
			prev = dest
		end
	end
	local function frame(uTime, clean)
		local t = stageTime(uTime)
		for p in invisible do
			if p.Parent then
				p.LocalTransparencyModifier = 1
			end
		end
		if safe and safe.Parent then
			safe.Visible = false
		end
		for _, p in Lighting:GetChildren() do
			if p:IsA("BlurEffect") then
				conceal(p)
			end
		end
		local bitFrame = math.clamp(math.floor(uTime * 60 + 0.5), 0, 581)
		for i, item in counter do
			item.Visible = s.barcode or false
			item.BackgroundTransparency = 0
			item.BackgroundColor3 = if i == 1 or (i < 12 and bit32.extract(bitFrame, i - 2) == 1)
				then C(255, 255, 255)
				else C(0, 0, 0)
		end
		local dt = t - 3.65
		local fly = math.max(0, dt - 0.058)
		local z = if fly < 0.52 then fly * 13 + fly * fly * 30 else 14.872 + 44.2 * (fly - 0.52)
		local bp = start + axis * z + up * (0.41 * z - 0.00285 * z * z)
		local tangent = (axis + up * (0.41 - 0.0057 * z)).Unit
		local normal = right:Cross(tangent)
		if normal.Y < 0 then
			normal = -normal
		end
		ball:PivotTo(CF(bp) * CFrame.fromAxisAngle(-right, fly * 17.1) * CFrame.Angles(0.08, fly * 1.86, 0.24))
		set(t)
		if facePlane then
			facePlane.CFrame = head.CFrame * CF(0, -0.038, -0.618)
		end
		local open = ease(2.97, 3.135, uTime)
		local flame = ease(3.02, 3.21, uTime)
		local omen = ease(3.23, 3.81, uTime)
		local eyePulse = pulse(uTime, 3.14, 0.42)
		local giant = ease(4.49, 4.83, uTime) * ease(6.07, 5.61, uTime)
		local weight = math.max(ease(1.37, 2.38, uTime) * ease(2.87, 2.46, uTime) * 0.44, giant)
		shut.ImageTransparency = open
		line.ImageTransparency = 1 - open
		grin.ImageTransparency = 1 - omen
		for j, e in eyes do
			e.ImageTransparency = 1 - flame
			local r = (0.169 + 0.086 * eyePulse + 0.012 * sin(uTime * 9.38)) * (1 - 0.086 * omen)
			e.Size = UDim2.fromScale(r, r * 1.058 * open)
			e.Rotation = (j * 2 - 3) * (-18 + 18 * omen)
		end
		for _, element in hair do
			local p, c, tex = table.unpack(element)
			if omen > 0.01 then
				p.TextureID = ""
				p.Color = c:Lerp(C(77, 4, 38), omen)
			end
		end
		camera.CameraType = Enum.CameraType.Scriptable
		local eye, target, fovNow, roll
		local focus = head.Position
		local portrait = t >= 2.08 and t < 2.55
		local function orbit(center, a, d, h)
			return center + axis * (cos(a) * d) + right * (sin(a) * d) + up * h
		end
		if clean then
			target = at(0.15, 2.52, 0.38)
			eye = orbit(target, 1.35, 9.3, -1.34)
			fovNow = 42
			roll = 0
		elseif t < 0.69 then
			local u = ease(-0.04, 0.81, t)
			target = at(0.07, 2.49 + u * 1.15, 0.22)
			eye = orbit(target, 3.54 - u * 0.84, 12 - 6.57 * u, -1.6 + 0.88 * u)
			fovNow = 39 - 6 * u
			roll = -6 - 6 * u
		elseif t < 1.23 then
			local u = ease(0.69, 1.26, t)
			target = start - axis * 0.54 + up * 0.26 - right * 0.12
			eye = orbit(target, 0.79 - u * 0.32, 4.92 - 0.93 * u, -0.21 + 0.53 * u)
			fovNow = 35 - 3 * u
			roll = 7 - 12 * u
		elseif t < 2.08 then
			local u = ease(1.17, 2.125, t)
			target = at(0.06, 2.69, 0.06):Lerp(focus - up * 0.56, u)
			eye = orbit(target, 2.09 - 1.92 * u, 9.6 - 5.8 * u, -1.97 + u * 1.55)
			fovNow = 42 - 6 * u
			roll = -12 + 20 * u
		elseif portrait then
			local lift = ease(2.56, 3.54, uTime)
			local creep = ease(2.55, 4.27, uTime)
			local extreme = ease(3.96, 4.48, uTime)
			local angle = 0.31 - 0.52 * creep - 0.06 * extreme
			target = head.CFrame * V(0.152 * extreme, -0.15 + 0.15 * lift, -0.5)
			eye = head.CFrame * V(angle, -0.31 + 0.388 * lift, -3.22 + 0.79 * creep + 0.59 * extreme)
			fovNow = 37 - 4 * creep - 6 * extreme + eyePulse * 4
			roll = 14 - 17 * creep - 9 * extreme
		elseif t < 3.29 then
			local v = ease(4.5, 6.1, uTime)
			local q = ease(4.5, 4.98, uTime)
			target = at(0, 3.42 + 1.02 * q - 1.9 * v, 0)
			eye = orbit(target, 0.22 + 0.89 * v, 8.35 + 6.32 * q - 6.19 * v, -1.92 - 0.93 * q + 1.33 * v)
			fovNow = 48 - 5 * v + 3 * q
			roll = -11 + 20 * v
		elseif t < 3.75 then
			local u = ease(3.29, 3.68, t)
			target = start - axis * (1.27 - 0.88 * u) + up * (0.48 - 0.42 * u)
			eye = orbit(target, 1.35 + 0.2 * u, 5.53 - 2.12 * u, -0.34 + 0.21 * u)
			fovNow = 38 - 7 * u
			roll = -10 + 6 * u
		elseif t < 4.24 then
			local u = ease(3.75, 4.29, t)
			target = at(0, 2.56, 1.05 + 5.88 * u)
			eye = orbit(target, 1.44 + 0.44 * u, 8.36 + 9.56 * u, -1.14 + 0.88 * u)
			fovNow = 47 + 6 * u
			roll = -12 + 23 * u
		elseif t < 5.34 then
			local u = ease(4.24, 5.34, t)
			target = bp
			eye = bp - tangent * (5 - 2.47 * sin(u * pi)) + right * (3.25 - 3.54 * u) + normal * 0.39
			fovNow = 48 - 8 * sin(u * pi)
			roll = 23 - 53 * u
		else
			local u = ease(5.34, 6.43, t)
			target = bp + tangent * (0.43 + 2.6 * u)
			eye = bp - tangent * (4.88 + 3.45 * u) + right * (1.5 - u * 1.42) + normal * (0.48 + 2.3 * u)
			fovNow = 46 + 6 * u
			roll = -17 + 17 * u
		end
		local charge = ease(-0.12, 0.33, t) * ease(3.63, 3.36, t)
		local rush = ease(3.655, 3.75, t) * ease(6.37, 5.23, t)
		local slam = pulse(t, 3.728, 0.205)
		local beat = 0
		for _, k in { 0.19, 0.69, 1, 1.25, 1.61, 2.10, 2.58, 2.96, 3.32, 3.74, 4.235, 4.84, 5.34 } do
			beat += pulse(t, k, 0.142)
		end
		if clean then
			beat = 0
			slam = 0
			rush = 0
			charge = 0
		end
		local shake = (beat * 0.035 + slam * 0.077) * (if portrait then 0.066 else 1) + eyePulse * 0.011
		local jitter = (right * sin(t * 111) + up * cos(t * 165)) * shake
		camera.CFrame = CFrame.lookAt(eye, target + jitter)
			* CFrame.Angles(0, 0, math.rad(roll + beat * 1.6 * sin(87 * t)))
		camera.Focus = CF(target)
		camera.FieldOfView = fovNow + beat * (if portrait then 0.36 else 4) + slam * 6
		local x, ycam = camera.CFrame.RightVector, camera.CFrame.UpVector
		local forward = camera.CFrame.LookVector
		local window = camera.ViewportSize
		local function screen(worldPoint)
			local projected = camera:WorldToViewportPoint(worldPoint)
			return Vector2.new(projected.X, projected.Y)
		end
		local pinkPhase = ease(0.55, 0.92, t) * ease(3.82, 3.65, t)
		local color = sky:Lerp(magenta, pinkPhase)
		local other = blue:Lerp(pink, pinkPhase)
		local night = ease(5.57, 5.25, t)
		local wind = 0.68 + 0.32 * sin(t * 17.7) ^ 2
		local freeze = dt > 0.013 and dt < 0.055
		Lighting.ClockTime = if clean then clock else clock + (1 - clock) * night
		Lighting.ExposureCompensation = if clean then exposure else exposure - 0.72 * night
		flash.Enabled = not clean
		grade.Enabled = not clean
		flash.Intensity = 0.9 + charge * 0.76 + beat * 0.4 + slam * 0.61
		grade.TintColor = C(255, 255, 255):Lerp(
			C(162, 185, 255):Lerp(C(255, 161, 205), pinkPhase),
			night * (if portrait then 0.12 else 0.42)
		)
		grade.Contrast = if freeze then 1.65 else 0.12 * night + 0.04
		grade.Saturation = if freeze then -1 else 0.27
		grade.Brightness = if freeze then 0.08 else 0.024 + slam * 0.17
		source.WorldPosition = if portrait
			then head.Position + head.CFrame.LookVector * 1.48 - up * 0.78
			else if dt > 0 then bp + normal * 0.38 else at(1.37, 3, 0.97)
		lamp.Color = if portrait then C(251, 218, 216):Lerp(C(112, 234, 255), flame * 0.32) else color:Lerp(white, 0.13)
		lamp.Brightness = if clean
			then 0
			elseif portrait then 0.52 + 0.96 * flame + eyePulse
			else 0.6 + 2.42 * wind + beat * 0.88
		athlete.Enabled = not clean
		athlete.OutlineColor = color
		athlete.FillTransparency = if portrait then 1 else 0.982 - charge * 0.089
		athlete.OutlineTransparency = 0.31 - 0.26 * charge
		orb.Enabled = not clean
		orb.OutlineColor = color
		count = 0
		gui.Enabled = not clean
		if not clean and t >= 3.29 and dt < 0.014 then
			local heat = ease(3.28, 3.54, t) * (0.76 + 0.24 * wind)
			local heel = foot.Position
			local contact = hit + up * 0.17 - forward * 0.59
			for i = 1, 13 do
				local a = i * 2.39 + t * 14.8
				local perp = right * cos(a) + up * sin(a)
				local tip = heel + perp * 0.32 + axis * 0.19
				local c = if i % 3 == 0 then white else color
				ribbon(
					tip,
					tip - axis * (0.77 + i * 0.184) + perp * 0.55,
					0.061 + i % 3 * 0.033,
					0.003,
					c,
					heat * 0.76,
					perp * 0.27,
					-axis * 0.81,
					7
				)
			end
			for i = 1, 5 do
				arc(
					heel + axis * (i * 0.063 - 0.12),
					up,
					right,
					0.35 + i * 0.031,
					t * 21 + 2.4 * i,
					2.77,
					0.039,
					color,
					heat,
					0.08
				)
			end
			for i = 1, 19 do
				local a = i * 2.39 + t * 2.1
				local ray = x * cos(a) + ycam * sin(a)
				local fraction = (t * 4.43 + i * 0.31) % 1
				local anchor = contact + ray * (0.37 + fraction * 1.65)
				ribbon(
					anchor,
					anchor + ray * (0.11 + 0.45 * fraction),
					0.018,
					0.002,
					if i % 2 == 0 then white else color,
					heat * 0.77,
					nil,
					nil,
					6
				)
			end
			if dt >= 0 then
				for i = 1, 25 do
					local a = i * 2.39
					local ray = x * cos(a) + ycam * sin(a)
					local size = if i % 7 == 0 then 1.6 else 0.17 + 0.073 * (i % 9)
					ribbon(
						contact,
						contact + ray * size,
						0.03 + (i % 4) * 0.022,
						0.001,
						if i % 2 == 0 then white else sky,
						1,
						nil,
						nil,
						10
					)
				end
			end
		end
		if not clean and t < 3.65 then
			local coil = charge * (0.48 + 0.52 * ease(0.08, 1.4, t))
			local body = at(0, 2.01, 0)
			local sole = foot.Position
			if portrait then
				body = focus + forward * 4.85
			end
			local prevCharge = charge
			charge *= 1 - 0.76 * giant
			for i = 1, 13 do
				local wave = (t * 1.71 + i * 0.29) % 1
				arc(
					at(0, 0.05 + 0.25 * wave, 0),
					right,
					axis,
					0.61 + wave * 4.44,
					2.39 * i + t * 6,
					2.54,
					0.041 + 0.047 * wind,
					if i % 3 == 0 then white else color,
					charge * (1 - wave ^ 0.72),
					0.04
				)
			end
			for i = 1, 15 do
				local q = (i * 0.279 + t * 0.95) % 1
				local theta = i * 2.39 + t * (3.26 + i % 4)
				local rad = 1.84 + q * 1.71
				local h = 0.11 + q * 3.94
				local center = at(0, h, 0)
				if portrait then
					center += forward * 4.5
				end
				if t > 1.64 then
					center += forward * (3.94 * ease(1.64, 2.03, t))
				end
				if t < 0.69 then
					center += forward * 3.72
				end
				local vert = up * (0.67 * sin(i * 1.73))
				local width = (0.048 + 0.16 * (i % 4 == 0 and 1 or 0)) * (0.36 + 0.73 * wind)
				arc(
					center,
					right + vert,
					axis,
					rad,
					theta,
					2.95,
					width,
					if i % 3 == 0 then other else color,
					coil,
					1.04
				)
			end
			for i = 1, 15 do
				local a = i * 2.4 + t * 3.1
				local wave = (i * 0.164 + t * 1.95) % 1
				local dir = right * cos(a) + axis * sin(a)
				local p = pos + dir * 1.3 + forward * (if portrait then 7.4 elseif t > 2.55 then 3.86 else 1.86)
				local q = p + dir * (1.73 + wave) + up * (2.9 + wave * 4)
				bolt(p, q, 0.064 + wind * 0.052, color, t, i, charge * (1 - wave * 0.82))
			end
			for i = 1, 14 do
				local w = (i * 0.213 + t * 1.23) % 1
				local mid = body + forward * 3.66 + up * (w * 8 - 3.17)
				if t < 0.69 then
					mid += up * 0.98
				end
				local dir = x + up * (0.34 * sin(i * 0.88))
				stroke(
					mid - dir * 8,
					mid + dir * 9,
					0.035 + 0.13 * (1 - w),
					color,
					charge * wind,
					dir * 6 + up * sin(t * 8 + i),
					dir * 7 - up * cos(t * 10 + i),
					true
				)
			end
			for i = 1, 17 do
				local w = (i * 0.279 + t * 2.17) % 1
				local a = i * 2.51 + t * 4.29
				local dir = right * cos(a) + axis * sin(a)
				local edge = pos
					+ dir * (1.4 + w * 1.3)
					+ forward * (if portrait then 7.4 elseif t > 2.55 then 4.12 else 2.75)
				local apex = edge + up * (1.35 + 4.4 * w) + dir * 1.65
				stroke(
					edge,
					apex,
					0.13 + 0.24 * (1 - w),
					color,
					charge * wind,
					up * 2 - dir * 0.47,
					up * 1.71 + dir * 1.45,
					true
				)
			end
			for i = 1, 6 do
				local a = i * 1.039 + 11 * t
				local r = right * cos(a) + up * sin(a)
				stroke(
					sole + r * 0.24,
					sole - axis * (1.43 + i * 0.28) + r * 1.44,
					0.084,
					color,
					charge,
					r * 1.2,
					-axis * 1.2,
					false
				)
			end
			charge = prevCharge
		elseif not clean then
			local age = math.max(0.001, dt)
			local power = ease(0.011, 0.068, age) * ease(0.66, 0.16, age)
			for i = 1, 36 do
				local a = i * 2.393 + t * 0.18
				local ray = x * cos(a) + ycam * sin(a)
				local offset = (0.08 + age * 7)
				local col = if i % 3 == 0 then ink elseif i % 2 == 0 then sky else white
				ribbon(
					hit + ray * offset - forward * 0.27,
					hit + ray * (offset + 1.51 + (i % 7) * 0.98) + forward * 1.15,
					0.016 + i % 6 * 0.026,
					0.002,
					col,
					if freeze then 1 else power,
					nil,
					nil,
					6
				)
			end
			for i = 1, 9 do
				local theta = i * 2.417 + t * 0.8
				local dir = x * cos(theta) + ycam * sin(theta)
				bolt(
					hit + dir * age * 6,
					hit + dir * (1.26 + math.min(age * 21, 6.6)),
					0.08,
					if i % 2 == 0 then sky else pink,
					t,
					i,
					power
				)
			end
			for i = 1, 24 do
				local a = i * 2.39 + t * 0.32
				local d = up * sin(a) + right * cos(a)
				local tip = hit + d * (0.29 + math.min(age * 32, 7.88)) + axis * sin(i * 4.57) * 4.41
				stroke(
					hit + d * 0.25,
					tip,
					0.11 + (i % 5) * 0.045,
					if i % 3 == 0 then sky else magenta,
					power,
					d * 3.5 + axis * 0.46,
					d * 2.14 - axis * 1.5,
					true
				)
			end
			for i = 1, 10 do
				arc(
					hit + axis * (age - 1) * 0.32,
					up,
					right,
					0.43 + age * (7.6 + i * 0.76),
					i * 2.4 + age * 7.7,
					2.9,
					0.13,
					if i % 2 == 0 then sky else pink,
					power,
					0
				)
			end
			for i = 1, 16 do
				local a = i * 2.4 + t * 5.2
				local d = normal * cos(a) + right * sin(a)
				local L = math.min(z * 0.83, 12 + i * 0.54)
				if L > 0.075 then
					if t >= 4.24 and t < 5.34 then
						local dir = x * cos(a) + ycam * sin(a)
						local turn = ycam * cos(a) - x * sin(a)
						stroke(
							bp + dir * 0.39 + forward * 0.06,
							bp + dir * 4.48 + forward * 2.34 + turn * 4.2,
							0.085 + (i % 3) * 0.035,
							if i % 4 == 0 then blue else sky,
							0.83,
							dir * 2.22,
							turn * 4,
							true
						)
					else
						local from = bp - d * 0.28 - tangent * 0.29
						local spread = 0.45 + 1.3 * ease(0.12, 0.6, age)
						stroke(
							from,
							bp - tangent * L + d * spread,
							0.09 + 0.052 * (i % 4),
							if i % 5 == 0 then pink else sky,
							0.95,
							d * spread - tangent * L * 0.27,
							d * spread - tangent * L * 0.36,
							true
						)
					end
				end
			end
			if t >= 4.24 then
				for i = 1, 43 do
					local theta = i * 2.399
					local q = (t * 2.53 + i * 0.347) % 1
					local d = x * cos(theta) + ycam * sin(theta)
					local p = bp + d * (2.21 + i % 4 * 0.59) + forward * (17 - 21 * q)
					ribbon(
						p,
						p + forward * 13,
						0.05 + q * 0.17,
						0,
						if i % 4 == 0 then white else sky,
						rush * 0.74,
						nil,
						nil,
						4
					)
				end
				for i = 1, 14 do
					local q = (t * 1.65 + i * 0.28) % 1
					arc(
						bp + forward * (12 - 14 * q),
						x,
						ycam,
						2.34 + q * 1.3,
						t * 9 + i * 2.3,
						2.72,
						0.092,
						if i % 3 == 0 then blue else sky,
						rush,
						0.53
					)
				end
			end
		end
		local depth = (target - eye).Magnitude + 5.25
		local viewHeight = 2 * depth * math.tan(math.rad(camera.FieldOfView * 0.5))
		local back = eye
			+ forward * depth
			+ ycam * (viewHeight * (0.206 + 0.016 * sin(uTime * 2.52)))
			+ x * (viewHeight * 0.063)
		local facing = CFrame.lookAt(back, back - forward, ycam) * CFrame.Angles(0, 0, math.rad(5 * sin(2.7 * uTime)))
		veil.CFrame = facing
		veil.Size = V(1.05, 0.82, 0) * viewHeight * (0.89 + 0.11 * giant) + V(0, 0, 0.01)
		spirit.ImageTransparency = 1 - giant
		spiritSurface.Enabled = giant > 0.01
		if giant > 0.001 then
			for side = -1, 1, 2 do
				local lateral = facing.RightVector * side
				local height = facing.UpVector
				local eyeCore = back + lateral * (veil.Size.X * 0.15) + height * 0.09 - forward * 0.14
				local eyeEnd = eyeCore + lateral * 6.37 + height * (1.71 + sin(uTime * 6) * 0.72)
				stroke(
					eyeCore,
					eyeEnd,
					0.13,
					cyan,
					giant,
					lateral * 2.41 - height * 0.34,
					lateral * 1.66 + height * 1.88,
					false
				)
				for j = 1, 17 do
					local k = j / 17
					local startPt = back + lateral * (1.8 + 1.84 * k) - height * (5.31 - 2.11 * k) + forward * 1.29
					local tip = back
						+ lateral * (7.4 + 5.6 * (1 - k) + 0.45 * sin(k * 31 + uTime * 6))
						+ height * (-5 + 11.8 * k + 1.1 * sin(k * 9.71 + uTime * 3.46))
						+ forward * 0.63
					local out = lateral * 3 + height * 1.08
					local out2 = lateral * (3 - k) + height * (1.9 + 1.77 * k)
					ribbon(startPt, tip, 0.98, 0.004, ink, giant, out, out2, 1)
					ribbon(
						startPt + height * 0.23,
						tip + height * 0.03,
						0.14,
						0.006,
						if j % 5 == 1 then cyan else pink,
						giant,
						out,
						out2,
						6
					)
				end
			end
		end
		if flame > 0.01 and uTime < 6.1 and not clean then
			for side = -1, 1, 2 do
				local p = head.CFrame * V(0.2234 * side, 0.0106, -0.64)
				local d = head.CFrame.RightVector * side
				local h = head.CFrame.UpVector
				for i = 1, 4 do
					local w = i * 0.37 + uTime * 5
					local tip = p
						+ d * (0.63 + 0.182 * i)
						+ h * (0.145 + 0.088 * i + 0.097 * sin(w))
						+ head.CFrame.ZVector * (0.42 + 0.18 * i)
					local bendA = d * 0.35 + h * (0.013 + 0.033 * sin(w))
					local bendB = d * 0.28 + h * (0.29 + 0.233 * cos(w))
					ribbon(
						p,
						tip,
						if i == 1 then 0.032 else 0.013,
						0.001,
						if i == 1 then cyan else C(45, 215, 255),
						flame * (0.83 - 0.106 * i),
						bendA,
						bendB,
						8
					)
				end
				local n = head.CFrame * V(0.364 * side, 0.231, -0.123)
				local arch = d * 0.087 + up * 0.37
				local spike = n + d * (0.08 + 0.38 * omen) + up * (0.44 + 0.32 * omen) + head.CFrame.LookVector * 0.06
				ribbon(n, spike, 0.31, 0.002, ink, omen, d * 0.38 + up * 0.03, arch, 1)
				ribbon(n + up * 0.09, spike, 0.03, 0.002, pink, omen, d * 0.37 + up * 0.073, arch, 6)
			end
		end
		local liftRocks = ease(0.49, 1.82, uTime) * ease(7.86, 7.31, uTime)
		if portrait then
			liftRocks = 0
		end
		for i, stone in rocks do
			if liftRocks < 0.01 then
				stone.Transparency = 1
				continue
			end
			local phi = i * 2.399 + uTime * 0.13
			local dir = axis * cos(phi) + right * sin(phi)
			local radiusR = 2.46 + (i % 13) * 0.38
			local rise = (0.26 + 5.78 * ((i * 0.372) % 1) ^ 1.84) * ease(0.62, 2.41, uTime)
				+ 0.62 * sin(uTime * 2 + phi * 2) * weight
			local blast = math.max(0, uTime - 6.72)
			local center = pos
				+ dir * (radiusR + blast * 4.85)
				+ up * (0.19 + math.abs(rise) + blast * (5 + i % 4) - blast * blast * 7)
			local sz = (0.044 + 0.29 * ((i * 17) % 19 / 18) ^ 2) * liftRocks
			stone.Size = V(sz, sz * 1.29, sz * 0.77)
			stone.CFrame = CF(center)
				* CFrame.Angles(phi * 2.7 + uTime * 0.19 + blast * 7, phi + uTime, i + uTime * 0.68)
			local hidden = (center - eye):Dot(forward) < 2.1 or center.Y < y + 0.15 or (uTime >= 6.1 and uTime < 6.85)
			stone.Transparency = if hidden then 1 else 1 - liftRocks
			if not hidden then
				local corner = stone.CFrame * V(-sz * 0.49, sz * 0.66, sz * 0.4)
				ribbon(
					corner,
					corner + stone.CFrame.RightVector * sz,
					0.018,
					0.009,
					if i % 4 == 0 then cyan else pink,
					liftRocks,
					nil,
					nil,
					4
				)
				if i % 2 == 0 then
					ribbon(corner, corner + up * 0.38, 0.026, 0.004, pink, liftRocks * 0.56, nil, nil, 6)
				end
			end
		end
		if not clean and t < 3.29 and t > 1.17 then
			local val = ease(1.17, 1.38, t) * ease(3.28, 3.12, t)
			for i = 1, 12 do
				local phase = i * 2.399 + uTime * (if portrait then 0.6 else 2.36)
				local first = x * cos(phase) + ycam * sin(phase)
				local second = ycam * cos(phase) - x * sin(phase)
				local row = if portrait
					then focus + forward * 1.56
					elseif giant > 0.12 then at(0, 2.32, -0.61) + forward * 1.16
					else at(0, 3.24, 0) + forward * 1.26
				local rad = if portrait then 1.36 + (i % 3) * 0.51 else 3.4 + (i % 3) * 1.2
				local basePt = row + first * rad
				local endPt = row - first * (rad * 0.71) + second * (rad * 0.78)
				local arc1 = second * rad * 0.98
				local arc2 = -first * rad * 0.74 - second * rad * 0.77
				local width = rad * 0.136
				ribbon(basePt, endPt, width, width * 0.36, ink, val, arc1, arc2, 1)
				ribbon(basePt + first * width * 0.51, endPt, 0.04, 0.016, pink, val, arc1, arc2, 7)
				ribbon(basePt - first * width * 0.41, endPt, 0.064, 0.007, magenta, val, arc1, arc2, 7)
			end
		end
		for i = count + 1, #beams do
			beams[i][3].Enabled = false
		end
		local point =
			screen(if t < 0.69 or (t >= 1.23 and t < 3.29) then (focus + pos) * 0.5 elseif dt < 0.071 then hit else bp)
		if portrait then
			point = window * 0.5
		end
		if point.X < 0 or point.X > window.X or point.Y < 0 or point.Y > window.Y then
			point = window * 0.5
		end
		local speedPower = math.clamp(0.58 * charge + 0.87 * rush + beat * 0.4 + slam * 0.94, 0, 1)
		for i, entry in speed do
			local f, theta, k, len = table.unpack(entry)
			local a = theta + 0.055 * sin(t * 4.4 + i)
			local u = (k + t * (2 + i % 4 * 0.67)) % 1
			local vec = Vector2.new(cos(a), sin(a))
			local stretch = window.Y * len * (0.35 + 0.55 * u) * (0.41 + 0.59 * speedPower)
			local mid = point + vec * (window.Y * (0.166 + 0.68 * u) + stretch * 0.5)
			f.Size = UDim2.fromOffset(stretch, 0.66 + i % 5 * 0.79)
			f.Position = UDim2.fromOffset(mid.X, mid.Y)
			f.Rotation = math.deg(a)
			f.BackgroundColor3 = if freeze then ink elseif i % 4 == 0 then ink elseif i % 3 == 0 then white else color
			f.BackgroundTransparency = 1 - (if freeze then 1 else speedPower) * math.min(1, 0.32 + sin(u * pi) * 0.61)
		end
		local labelsPower = ease(0.77, 1.31, t) * ease(3.35, 2.81, t) * (if portrait then 0.32 else 1)
		speedPower *= 1 - 0.6 * giant
		for i, lab in labels do
			local a = i * 2.39 + uTime * 2.4
			local u = (i * 0.123 + t * 0.59) % 1
			local offset = Vector2.new(cos(a), sin(a)) * ((if portrait then 0.43 else 0.24) + u * 0.54) * window.Y
			local center = window * 0.5 + offset
			local opacity = labelsPower
				* math.sin(pi * u) ^ 1.55
				* math.clamp((offset.Magnitude / window.Y - 0.21) * 6, 0, 1)
			lab.Visible = opacity > 0.01
			lab.Position = UDim2.fromOffset(center.X, center.Y)
			lab.Size = UDim2.fromOffset(window.Y * (0.086 + u * 0.135), window.Y * (0.026 + 0.035 * u))
			lab.Rotation = math.deg(a) + 90
			lab.TextTransparency = 1 - opacity * 0.92
			lab.TextStrokeTransparency = 1 - opacity
		end
		for i, h in halos do
			local a = i * 2.396 + t * 3.71
			local u = (i * 0.178 + t * 0.82) % 1
			local p = point + Vector2.new(cos(a), sin(a)) * window.Y * (0.31 + u * 0.36)
			local r = window.Y * (0.99 + 0.49 * u)
			local strength = (0.34 + 0.48 * sin(t * 16.1 + i) ^ 2) * math.max(charge, rush)
			if i == 1 then
				strength = math.min(1, slam * 1.88 + beat * 0.4)
				r = window.Y * 2.53
				p = point
			end
			if portrait and i <= 2 then
				p = screen(head.CFrame * V((if i == 1 then -0.2234 else 0.2234), 0.0106, -0.639))
				r = window.Y * (0.63 + 0.94 * eyePulse)
				strength = flame * (0.62 + 0.25 * wind)
			end
			h.ImageColor3 = if portrait and i <= 2 then cyan elseif i == 1 then white else color
			h.Size = UDim2.fromOffset(r, r)
			h.Position = UDim2.fromOffset(p.X, p.Y)
			h.ImageTransparency = 1 - strength
		end
		for i, slot in spots do
			slot.Visible = Art.spark ~= nil
			if Art.spark then
				slot.ImageContent = Art.spark
				local p = point
				local r = window.Y * 0.86
				local power = if i < 3 then math.min(1, slam + beat * 0.44) else 0
				if i >= 3 then
					local a = i * 2.4 + t * 3.13
					p = window * 0.5 + Vector2.new(cos(a) * 0.59, sin(a) * 0.41) * window.Y
					power = (0.08 + 0.76 * sin(14 * t + i * 3.34) ^ 6) * charge
					r = window.Y * (0.067 + 0.096 * wind)
				end
				if portrait and i <= 2 then
					p = screen(head.CFrame * V((if i == 1 then -0.2234 else 0.2234), 0.0106, -0.639))
					power = flame * (0.35 + 0.64 * eyePulse)
					r = window.Y * (0.22 + 0.48 * eyePulse)
				end
				slot.ImageColor3 = if portrait then cyan elseif i % 2 == 0 then color else white
				slot.ImageTransparency = 1 - math.min(1, power)
				slot.Size = UDim2.fromOffset(r * 1.52, r * 0.83)
				slot.Position = UDim2.fromOffset(p.X, p.Y)
				slot.Rotation = if i < 3 then -8 else i * 14 + t * 26
			end
		end
		wash.BackgroundColor3 = if freeze then ink else white
		wash.BackgroundTransparency = 1
			- math.min(
				0.81,
				pulse(t, 3.719, 0.071) * 0.68 + beat * 0.115 + eyePulse * 0.134 + pulse(t, 5.344, 0.1) * 0.43
			)
		matte.BackgroundTransparency = ease(6.41, 6.18, t)
		s.age = uTime
		s.count = count
		s.gap = ((foot.CFrame:PointToObjectSpace(bp):Abs() - foot.Size * 0.5):Max(Vector3.zero)).Magnitude - radius
		s.last = os.clock()
	end
	s.frame = frame
	s.ball = tostring(start)
	s.rig = tostring(model.Humanoid.RigType)
	s.viewport = tostring(camera.ViewportSize)
end
local live
function Reel.stop()
	local s = live
	if not s then
		return
	end
	live = nil
	RunService:UnbindFromRenderStep("StudioSuperReel")
	if s.restore then
		s.restore()
	end
	if s.plates then
		for _, v in s.plates do
			v:Destroy()
		end
	end
	for _, key in { "gui", "group", "flash", "grade", "image", "lightMap" } do
		if s[key] then
			s[key]:Destroy()
		end
	end
end
function Reel.seek(t, clean)
	if not live then
		live = {}
		local ok, reason = xpcall(setup, debug.traceback, live)
		if not ok then
			Reel.stop()
			error(reason)
		end
	end
	local s = live
	s.play = nil
	s.barcode = false
	s.t = t
	s.clean = clean
	s.started = os.clock()
	RunService:UnbindFromRenderStep("StudioSuperReel")
	RunService:BindToRenderStep("StudioSuperReel", Enum.RenderPriority.Last.Value - 2, function()
		if live ~= s then
			return
		end
		local now = os.clock()
		if not player.Character or now - s.started > 125 then
			Reel.stop()
			return
		end
		local u = if s.play then (now - s.play) * s.rate else s.t
		if s.barcode then
			u = (s.first + math.max(0, math.floor(u * 60))) / 60
			if u > s.finish / 60 then
				s.barcode = false
				s.play = nil
				s.t = s.finish / 60
				u = s.t
			end
		end
		if u > 9.75 then
			Reel.stop()
			return
		end
		local ok, err = xpcall(s.frame, debug.traceback, math.clamp(u, 0, 9.7), s.clean)
		if not ok then
			Reel.problem = err
			Reel.stop()
			warn(err)
		end
	end)
	return Reel.info()
end
function Reel.record(first, last, ratio)
	Reel.seek(first / 60, false)
	live.first = first
	live.finish = last
	live.barcode = true
	live.play = os.clock() + 0.47
	live.rate = ratio or 0.16
	return Reel.info()
end
function Reel.info()
	local s = live
	return if s
		then {
			t = s.age,
			beams = s.count,
			rig = s.rig,
			point = s.ball,
			view = s.viewport,
			portrait = s.plates ~= nil,
			gap = s.gap,
		}
		else Reel.problem or "idle"
end
function Reel.play(rate, delay)
	Reel.seek(0, false)
	live.rate = rate or 1
	live.play = os.clock() + (delay or 0.25)
	return Reel.info()
end
return Reel
