--!strict
local Shared = game.ReplicatedStorage.Shared
local Shot = require(Shared.Core.ReefGoalShot)
local Refs = require(Shared.WorldRefs)

local Transition = {}

function Transition.new(playerGui: PlayerGui, destination: number?)
	local gui = Instance.new("ScreenGui")
	gui.Name = "ReefGoalTransition"
	gui.DisplayOrder = 320
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ResetOnSpawn = false
	gui.Parent = playerGui

	local water = Instance.new("Frame")
	water.Name = "Water"
	water.Size = UDim2.fromScale(1, 1)
	water.BackgroundColor3 = Color3.new(1, 1, 1)
	water.BorderSizePixel = 0
	water.Visible = false
	water.Parent = gui
	local gradient = Instance.new("UIGradient")
	local space = destination == 3
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, if space then Color3.fromRGB(14, 14, 45) else Color3.fromRGB(12, 77, 123)),
		ColorSequenceKeypoint.new(0.48, if space then Color3.fromRGB(70, 57, 149) else Color3.fromRGB(19, 145, 171)),
		ColorSequenceKeypoint.new(0.64, if space then Color3.fromRGB(148, 107, 230) else Color3.fromRGB(65, 206, 211)),
		ColorSequenceKeypoint.new(1, if space then Color3.fromRGB(218, 200, 255) else Color3.fromRGB(172, 249, 238)),
	})
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.37, 0),
		NumberSequenceKeypoint.new(0.51, 0.14),
		NumberSequenceKeypoint.new(0.62, 0.67),
		NumberSequenceKeypoint.new(0.76, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = water
	local foam = Instance.new("Frame")
	foam.Name = "WaveEdge"
	foam.Size = UDim2.fromScale(1, 1)
	foam.BackgroundColor3 = if space then Color3.fromRGB(217, 195, 255) else Color3.fromRGB(166, 250, 242)
	foam.BorderSizePixel = 0
	foam.Parent = water
	local edge = Instance.new("UIGradient")
	edge.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 1),
		NumberSequenceKeypoint.new(0.56, 0.22),
		NumberSequenceKeypoint.new(0.66, 0.85),
		NumberSequenceKeypoint.new(0.76, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	edge.Parent = foam

	local confirmed = false
	local arrival: Vector3? = nil
	return {
		confirm = function(position: Vector3?)
			confirmed = true
			arrival = position
		end,
		cover = function(progress: number, revealing: boolean?)
			local amount = Shot.ease(progress)
			local side = if revealing then -1 else 1
			water.Visible = progress > 0
			water.Active = progress > 0.3
			gradient.Rotation = if revealing then 196 else 16
			edge.Rotation = gradient.Rotation
			gradient.Offset = Vector2.new(side * (-0.94 + 1.88 * amount), 0)
			edge.Offset = gradient.Offset
			foam.BackgroundTransparency = 0.25 + 0.75 * (2 * amount - 1) ^ 2
		end,
		charge = function(strength: number)
			gui:SetAttribute("PortalCharge", strength)
		end,
		canReveal = function(root: BasePart?): boolean
			if not confirmed then
				return false
			end
			if not arrival then
				return true
			end
			local world = Refs.world(destination or 2)
			return root ~= nil
				and (root.Position - arrival).Magnitude < 8
				and Refs.kickZoneFloor(world) ~= nil
				and Refs.field(world, 1) ~= nil
		end,
		destroy = function()
			gui:Destroy()
		end,
	}
end

function Transition.drawIn(start: Vector3, center: Vector3, right: Vector3, pull: number): Vector3
	local arc = 4 * pull * (1 - pull)
	return start:Lerp(center, pull) + (right * 1.55 + Vector3.yAxis * 0.75) * arc
end

function Transition.approach(
	ball: Vector3,
	center: Vector3,
	direction: Vector3,
	right: Vector3,
	pull: number,
	hoverAge: number
): (CFrame, Vector3)
	local drift = Shot.ease((hoverAge + 0.23) / (Shot.Hold + 0.23))
	local eye = ball
		- direction * (15.2 - 1.4 * drift - 5.4 * pull)
		- right * (5.0 - 1.3 * drift - 1.9 * pull)
		+ Vector3.yAxis * (3.6 - 0.48 * drift - 0.95 * pull)
	local focus = ball:Lerp(center, 0.21 + 0.06 * drift + 0.32 * pull) + Vector3.yAxis * 0.58
	return CFrame.lookAt(eye, focus), focus
end

return Transition
