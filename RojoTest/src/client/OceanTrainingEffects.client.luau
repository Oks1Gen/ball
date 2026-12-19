--!strict
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Ambience = require(script.Parent.Modules.OceanTrainingAmbience)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local TAG = "OceanTrainingVisuals"
local VIEW_DISTANCE = 105
local TAU = math.pi * 2
type Jelly = { model: Model, rest: CFrame }
type Goal = {
	scenery: Model,
	emitters: { ParticleEmitter },
	jellies: { Jelly },
	water: Beam?,
	ambience: Ambience.State?,
	active: boolean,
}
local goals: { [Instance]: Goal } = {}

local function register(model: Instance)
	local scenery = model:FindFirstChild("GoalScenery")
	if not (scenery and scenery:IsA("Model") and model:IsDescendantOf(workspace)) then
		return
	end
	local goal: Goal = { scenery = scenery, emitters = {}, jellies = {}, active = false }
	for _, item in scenery:GetDescendants() do
		if item:IsA("ParticleEmitter") then
			table.insert(goal.emitters, item)
		elseif item:IsA("Beam") and item.Name == "WaterRibbon" then
			goal.water = item
		elseif item:IsA("Model") and item.Name == "MoonJelly" then
			local rest = item:GetAttribute("RestPose")
			if typeof(rest) == "CFrame" then
				table.insert(goal.jellies, { model = item, rest = rest })
			end
		end
	end
	goals[model] = goal
end

local function poseRibbon(water: Beam, time: number)
	local tail, head = water.Attachment0, water.Attachment1
	if not (tail and head) then
		return
	end
	local radius, sweep = 2.92, 3.08
	local plane = CFrame.Angles(0.31, 0, -0.22)
	local angle = time * 0.68
	local function pose(a: number): CFrame
		local c, s = math.cos(a), math.sin(a)
		return plane * CFrame.fromMatrix(Vector3.new(c, 0, s) * radius, Vector3.new(-s, 0, c), Vector3.yAxis)
	end
	tail.CFrame, head.CFrame = pose(angle), pose(angle + sweep)
	local handle = 4 / 3 * radius * math.tan(sweep / 4)
	water.CurveSize0, water.CurveSize1 = handle, handle
end

CollectionService:GetInstanceAddedSignal(TAG):Connect(register)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(model)
	local goal = goals[model]
	if goal and goal.ambience then
		Ambience.destroy(goal.ambience)
	end
	goals[model] = nil
end)
for _, model in CollectionService:GetTagged(TAG) do
	register(model)
end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 20 or next(goals) == nil then
		return
	end
	elapsed = 0
	local camera = workspace.CurrentCamera
	local hud = playerGui:FindFirstChild("SkippingHUD")
	local allowed = not hud or hud:GetAttribute("ReducedMotion") ~= true
	local time = workspace:GetServerTimeNow()
	for model, goal in goals do
		local origin = goal.scenery:GetPivot()
		local active = allowed
			and camera ~= nil
			and (camera.CFrame.Position - origin.Position).Magnitude < VIEW_DISTANCE
		local installed = false
		if active and not goal.ambience and model:IsA("Model") and model:FindFirstChild("ReferenceDecoration") then
			local tier = model:GetAttribute("ReferenceLane")
			if typeof(tier) == "number" then
				goal.ambience = Ambience.create(model, goal.scenery, tier)
				installed = goal.ambience ~= nil
			end
		end
		if active ~= goal.active or installed then
			goal.active = active
			local fallbackActive = active and goal.ambience == nil
			for _, emitter in goal.emitters do
				emitter.Enabled = fallbackActive
				if not fallbackActive then
					emitter:Clear()
				end
			end
			if goal.water then
				goal.water.Enabled = fallbackActive
			end
			if goal.ambience then
				Ambience.setActive(goal.ambience, active)
			end
			if not active then
				for _, jelly in goal.jellies do
					jelly.model:PivotTo(origin * jelly.rest)
				end
			end
		end
		if not active then
			continue
		end
		for i, jelly in goal.jellies do
			local phase = time * TAU / (4 + i * 0.55) + i * 1.14
			jelly.model:PivotTo(origin * jelly.rest * CFrame.new(0, math.sin(phase) * 0.18, 0))
		end
		if goal.ambience then
			Ambience.step(goal.ambience, time)
		elseif goal.water then
			poseRibbon(goal.water, time)
		end
	end
end)
