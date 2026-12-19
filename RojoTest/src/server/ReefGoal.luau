--!strict
local Shared = game.ReplicatedStorage.Shared
local Refs = require(Shared.WorldRefs)
local BallVisuals = require(Shared.BallVisuals)
local PortalVisual = require(Shared.GoalPortalVisual)
local template = script.Parent:WaitForChild("ReefGoalTemplate")

local ReefGoal = {}
local HALF_WIDTH = 33
local REAR_FOOT = 12
local WATER_HEIGHT = 17.6
local WATER_WIDTH = 53.95

local function groundedPose(field: BasePart, finish: BasePart): CFrame?
	if field.Size.X / 2 < HALF_WIDTH + 0.2 then
		return nil
	end
	local finishZ = field.CFrame:PointToObjectSpace(finish.Position).Z
	local z = math.max(finishZ + 2.42, -field.Size.Z / 2 + REAR_FOOT + 0.6)
	if z + 4.2 > field.Size.Z / 2 then
		return nil
	end
	local pose = field.CFrame * CFrame.new(0, field.Size.Y / 2, z)
	local ray = RaycastParams.new()
	ray.RespectCanCollide = true
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { field }
	local groundY: number? = nil
	for side = -1, 1, 2 do
		for _, pad in
			{
				{ x = 29.4, half = 3.6, near = 4.2, far = -3 },
				{ x = 27.6, half = 2.4, near = -7.2, far = -12 },
			}
		do
			for _, x in { pad.x - pad.half, pad.x, pad.x + pad.half } do
				for _, depth in { pad.near, (pad.near + pad.far) / 2, pad.far } do
					local point = pose:PointToWorldSpace(Vector3.new(x * side, 2, depth))
					local hit = workspace:Raycast(point, Vector3.new(0, -4, 0), ray)
					if not hit or hit.Normal.Y < 0.98 or (groundY and math.abs(hit.Position.Y - groundY) > 0.06) then
						return nil
					end
					groundY = hit.Position.Y
				end
			end
		end
	end
	return if groundY then pose + Vector3.yAxis * (groundY - pose.Position.Y) else nil
end

local function decorate(model: Model)
	local hardware = model:FindFirstChild("Hardware")
	assert(hardware, "Reef goal template needs its hardware")
	for _, plate in hardware:GetChildren() do
		if plate:IsA("BasePart") and plate.Name == "IndigoNameplate" then
			local gui = Instance.new("SurfaceGui")
			gui.Name = "DestinationSign"
			gui.Face = if plate.Position.Z > 0 then Enum.NormalId.Back else Enum.NormalId.Front
			gui.CanvasSize = Vector2.new(820, 90)
			gui.LightInfluence = 0.2
			gui.Brightness = 1.25
			gui.Parent = plate
			local title = Instance.new("TextLabel")
			title.Name = "Destination"
			title.Size = UDim2.fromScale(0.92, 0.8)
			title.Position = UDim2.fromScale(0.04, 0.1)
			title.BackgroundTransparency = 1
			title.Text = "OCEAN DEPTHS"
			title.Font = Enum.Font.GothamBlack
			title.TextColor3 = Color3.fromRGB(255, 240, 199)
			title.TextScaled = true
			title.Parent = gui
		end
	end

	local crest = BallVisuals.create("Smooth", 4.66, 1)
	crest.Name = "PearlFootballCrest"
	crest:PivotTo(CFrame.new(0, 23.88, 0) * CFrame.Angles(0.23, -0.21, 0.24))
	crest.Parent = model

	local water = Instance.new("Part")
	water.Name = "WaterSurface"
	water.Size = Vector3.new(WATER_WIDTH, WATER_HEIGHT, 0.06)
	water.Position = Vector3.new(0, WATER_HEIGHT / 2 + 0.06, 0.22)
	water.Anchored, water.CastShadow = true, false
	water.CanCollide, water.CanTouch, water.CanQuery = false, false, false
	water.Transparency = 1
	water:SetAttribute("PartRole", "EffectAnchor")
	water:SetAttribute("Purpose", "Supports both faces of the reef goal's animated water")
	water.Parent = model
end

function ReefGoal.apply(world: Instance): Model?
	local zone = Refs.zone(world, 8)
	local field = Refs.field(world, 8)
	local finish = Refs.finish(world)
	local environment = zone and zone:FindFirstChild("Environment")
	if not (environment and field and field:IsA("BasePart") and finish) then
		return nil
	end
	local existing = Refs.reefGoal(world)
	if existing then
		local water = existing:FindFirstChild("WaterSurface")
		if water and water:IsA("BasePart") then
			water:RemoveTag("ReefGoalWater")
			PortalVisual.install(water, false)
		end
		return existing
	end
	local pose = groundedPose(field, finish)
	if not pose then
		warn("[ReefGoal] The finish field does not fully support the four footings")
		return nil
	end
	assert(template:IsA("Model"), "Missing ReefGoalTemplate")
	local model = template:Clone()
	model.Name = "ReefGoal"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.WorldPivot = CFrame.identity
	decorate(model)
	PortalVisual.install(model.WaterSurface :: BasePart, false)
	model:PivotTo(pose)
	model.Parent = environment
	return model
end

return ReefGoal
