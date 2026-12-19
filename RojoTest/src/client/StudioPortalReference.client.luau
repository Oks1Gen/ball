--!strict
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Actions = game:GetService("ContextActionService")
local Storage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Shared = Storage.Shared
local Refs = require(Shared.WorldRefs)
local BallVisuals = require(Shared.BallVisuals)
local Whoosh = require(Shared.ZoneTransitionSound)
local Success = require(Shared.NotificationSounds).Success
local Gate = require(script.Parent.Modules.PortalReferenceGate)
local ReefGoalShot = require(Shared.Core.ReefGoalShot)
local ReefGoalTransition = require(script.Parent.ReefGoalTransition)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CAMERA_BIND = "StudioPortalReferenceCamera"
local INPUT_BIND = "StudioPortalReferenceControls"
local HOVER = 2.28
local ARRIVAL = ReefGoalShot.entryTime(HOVER)
local TOTAL = ARRIVAL + 2.99
local active = false
local cancelled = false

local trigger = Instance.new("BindableEvent")
trigger.Name = "Play"
trigger.Parent = script

local function smooth(progress: number): number
	local x = math.clamp(progress, 0, 1)
	return x * x * (3 - 2 * x)
end

local function playCue(parent: Instance, cue: { id: string, volume: number }, speed: number)
	local sound = Instance.new("Sound")
	sound.SoundId = cue.id
	sound.Volume = cue.volume * 0.7
	sound.PlaybackSpeed = speed
	sound.Parent = parent
	sound:Play()
end

local function sceneLayers(): (ScreenGui, TextLabel)
	local gui = Instance.new("ScreenGui")
	gui.Name = "StudioPortalReferenceView"
	gui.DisplayOrder = 240
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	local title = Instance.new("TextLabel")
	title.Name = "ArrivalTitle"
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.fromScale(0.5, 0.085)
	title.Size = UDim2.fromScale(0.7, 0.07)
	title.BackgroundTransparency = 1
	title.Text = "OCEAN DEPTHS"
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextTransparency = 1
	title.TextColor3 = Color3.fromRGB(234, 255, 250)
	title.ZIndex = 2
	title.Parent = gui
	local limits = Instance.new("UITextSizeConstraint")
	limits.MaxTextSize = 54
	limits.Parent = title
	local outline = Instance.new("UIStroke")
	outline.Color = Color3.fromRGB(11, 67, 95)
	outline.Thickness = 2
	outline.Transparency = 1
	outline.Parent = title
	gui.Parent = playerGui
	return gui, title
end

local function copyAvatar(character: Model, arrive: CFrame, parent: Instance): (Model, CFrame)
	local archivable = character.Archivable
	character.Archivable = true
	local actor = character:Clone()
	character.Archivable = archivable
	assert(actor, "Не удалось снять копию персонажа.")
	actor.Name = "PortalReferenceActor"
	for _, obj in actor:GetDescendants() do
		if obj:IsA("BaseScript") or obj:IsA("BillboardGui") or obj:IsA("Tool") or obj:IsA("Sound") then
			obj:Destroy()
		elseif obj:IsA("BasePart") then
			obj.Anchored, obj.CanCollide, obj.CanTouch, obj.CanQuery = true, false, false, false
			obj.LocalTransparencyModifier = 0
		end
	end
	local root = actor:FindFirstChild("HumanoidRootPart")
	local humanoid = actor:FindFirstChildOfClass("Humanoid")
	assert(root and root:IsA("BasePart") and humanoid, "Риг игрока ещё не загружен.")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local hip = if humanoid.RigType == Enum.HumanoidRigType.R6 then 2 else humanoid.HipHeight
	local offset = root.CFrame:ToObjectSpace(actor:GetPivot())
	local pose = (arrive + Vector3.yAxis * (hip + root.Size.Y * 0.5 + 0.04)) * offset
	actor:PivotTo(pose)
	actor.Parent = parent
	return actor, pose
end

local function sampleShot(goal: CFrame, elapsed: number): (Vector3, CFrame)
	local progress = math.clamp(elapsed / HOVER, 0, 1)
	local distance = 81 * (1 - progress) ^ 1.16
	local bounce = math.abs(math.sin((elapsed - 0.21) * math.pi / 0.69))
	local height = 0.69 + bounce * 1.28 * (1 - progress)
	local curve = smooth((elapsed - 1.82) / (HOVER - 1.82))
	local localX = -2.7 * (1 - progress) + 0.79 * math.sin(math.pi * progress)
	local pos = goal:PointToWorldSpace(Vector3.new(localX, height + 5.2 * curve, 0.22 + distance + 8.8 * curve))
	local eye = pos + Vector3.new(-2.2 * (1 - progress), 2.35 - 1.3 * curve, 9.9 - 3.65 * curve)
	local aim = goal:PointToWorldSpace(Vector3.new(0, 3.3 + 5.2 * curve, math.max(0, distance - 16)))
	return pos, CFrame.lookAt(eye, aim)
end

local function shotTrail(ball: Model)
	local head = Instance.new("Part")
	head.Name = "TrailCarrier"
	head.Size = Vector3.one * 0.18
	head.Transparency = 1
	head.Anchored, head.CanCollide, head.CanTouch, head.CanQuery = true, false, false, false
	head:SetAttribute("PartRole", "EffectAnchor")
	head:SetAttribute("Purpose", "Carries the Studio portal preview ball trail")
	head.Parent = ball
	local left, right = Instance.new("Attachment"), Instance.new("Attachment")
	left.Position, right.Position = Vector3.new(-0.36, 0, 0), Vector3.new(0.36, 0, 0)
	left.Parent, right.Parent = head, head
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = left, right
	trail.Color = ColorSequence.new(Color3.fromRGB(231, 255, 240), Color3.fromRGB(31, 220, 198))
	trail.Transparency = NumberSequence.new(0.22, 1)
	trail.WidthScale = NumberSequence.new(0.9, 0)
	trail.Lifetime = 0.25
	trail.LightEmission = 0.85
	trail.FaceCamera = true
	trail.Parent = head
end

type Stage = { goal: CFrame, goalWidth: number, exit: CFrame, arrive: CFrame }

local function run()
	if active then
		cancelled = true
		return
	end
	local camera, character = workspace.CurrentCamera, player.Character
	if
		not camera
		or not character
		or camera.CameraType == Enum.CameraType.Scriptable
		or not character:GetAttribute("SpawnReady")
		or player:GetAttribute("MapIntroActive") == true
	then
		return
	end
	local remote = Storage:WaitForChild("StudioPortalReference", 5)
	if not remote or not remote:IsA("RemoteFunction") then
		warn("[PortalReference] Сервер превью ещё не запущен.")
		return
	end
	if active then
		return
	end
	active, cancelled = true, false
	playerGui:SetAttribute("StudioPortalReferencePhase", "Preparing")

	local savedType, savedPose, savedFocus, savedFov =
		camera.CameraType, camera.CFrame, camera.Focus, camera.FieldOfView
	local savedGui: { [ScreenGui]: boolean } = {}
	local hiddenParts: { [BasePart]: number } = {}
	local hiddenFx: { [any]: boolean } = {}
	local actors: Folder? = nil
	local cues: Folder? = nil
	local view: ScreenGui? = nil
	local transition: (() -> ())? = nil
	local goalGate: Gate.Handle? = nil
	local exitGate: Gate.Handle? = nil
	local hasCamera = false
	local connection = player.CharacterRemoving:Connect(function()
		cancelled = true
	end)

	local ok, problem = pcall(function()
		local prepared = table.pack(remote:InvokeServer("prepare"))
		local stage = prepared[1] :: Stage?
		assert(stage, prepared[2] or "Сцена превью недоступна.")
		local deadline = os.clock() + 5
		local sourceZone, destination, exitOriginal
		repeat
			if cancelled then
				return false
			end
			sourceZone = Refs.zone(Refs.world(1), 8)
			local second = Refs.world(2)
			destination = second and second:FindFirstChild("Lobby")
			exitOriginal = Refs.portal(second)
			if
				sourceZone
				and sourceZone:FindFirstChild("Environment")
				and Refs.field(Refs.world(1), 8)
				and destination
				and destination:FindFirstChild("Environment")
				and exitOriginal
				and Refs.spawn(second)
				and Refs.field(second, 1)
			then
				break
			end
			task.wait(0.08)
		until os.clock() >= deadline
		assert(
			sourceZone
				and destination
				and exitOriginal
				and sourceZone:FindFirstChild("Environment")
				and destination:FindFirstChild("Environment")
				and Refs.field(Refs.world(2), 1),
			"Финиш или лобби не загрузились на клиенте."
		)
		if cancelled or workspace.CurrentCamera ~= camera or camera.CameraType == Enum.CameraType.Scriptable then
			return false
		end

		local installed = Refs.reefGoal(Refs.world(1))
		local surface = installed and installed:FindFirstChild("WaterSurface")
		local source = if surface and surface:IsA("BasePart")
			then nil
			else Gate.build(sourceZone.Environment, stage.goal, true, stage.goalWidth)
		goalGate = source
		local exit = Gate.build(destination.Environment, stage.exit, false)
		exitGate = exit
		for _, node in exitOriginal:GetDescendants() do
			if node:IsA("BasePart") then
				hiddenParts[node] = node.LocalTransparencyModifier
				node.LocalTransparencyModifier = 1
			elseif
				node:IsA("ParticleEmitter")
				or node:IsA("Beam")
				or node:IsA("SurfaceGui")
				or node:IsA("BillboardGui")
				or node:IsA("Light")
			then
				local effect: any = node
				hiddenFx[effect] = effect.Enabled
				effect.Enabled = false
			end
		end

		local stageActors = Instance.new("Folder")
		stageActors.Name = "StudioPortalReferenceActors"
		stageActors.Parent = workspace
		actors = stageActors
		local stageCues = Instance.new("Folder")
		stageCues.Name = "StudioPortalReferenceCues"
		stageCues.Parent = SoundService
		cues = stageCues
		local shot = BallVisuals.create("Smooth", 1.38, 1)
		shotTrail(shot)
		shot.Parent = stageActors
		local actor, arrivalPose = copyAvatar(character, stage.arrive, stageActors)

		for _, node in playerGui:GetChildren() do
			if node:IsA("ScreenGui") then
				savedGui[node] = node.Enabled
				node.Enabled = false
			end
		end
		local gui, title = sceneLayers()
		view = gui
		local water = ReefGoalTransition.new(playerGui)
		transition = water.destroy
		Actions:BindActionAtPriority(INPUT_BIND, function()
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value + 100, table.unpack(Enum.PlayerActions:GetEnumItems()))
		savedPose, savedFocus, savedFov = camera.CFrame, camera.Focus, camera.FieldOfView
		hasCamera = true
		camera.CameraType = Enum.CameraType.Scriptable
		local start = os.clock()
		local whooshed, landed = false, false
		local finished = false
		local hovered = sampleShot(stage.goal, HOVER)
		local center = if surface and surface:IsA("BasePart")
			then surface.Position
			else stage.goal:PointToWorldSpace(Vector3.new(0, if source then source.height * 0.5 else 8.2, 0.69))
		local ground = stage.arrive.Position
		local arriveDirection = stage.arrive.LookVector
		local cameraEnd = CFrame.lookAt(ground + Vector3.new(2.6, 6.6, 11.9), ground + Vector3.new(-13.3, 3.05, -23))

		RunService:BindToRenderStep(CAMERA_BIND, Enum.RenderPriority.Camera.Value + 16, function()
			local t = os.clock() - start
			if cancelled or t >= TOTAL then
				finished = true
				return
			end
			if t < ARRIVAL then
				local pos, pose = sampleShot(stage.goal, math.min(t, HOVER))
				local pull = ReefGoalShot.pullProgress(t - HOVER)
				local blend = ReefGoalShot.ease(1 + (t - HOVER) / (ReefGoalShot.Brake + 0.20))
				if t >= HOVER then
					pos = ReefGoalTransition.drawIn(hovered, center, stage.goal.RightVector, pull)
				end
				local spin = math.min(t, HOVER)
				shot:PivotTo(CFrame.new(pos) * CFrame.Angles(spin * 17 + pull * 1.8, spin * 2.2, spin * 0.56))
				local follow, focus = ReefGoalTransition.approach(
					pos,
					center,
					stage.goal.LookVector,
					stage.goal.RightVector,
					pull,
					t - HOVER
				)
				camera.CFrame = pose:Lerp(follow, blend)
				camera.Focus = CFrame.new(pos:Lerp(focus, blend))
				camera.FieldOfView = 65 - 5 * blend
				if source then
					source.update(t, pull)
				end
				water.charge(0.38 * blend + 0.62 * pull)
				water.cover((t - ARRIVAL + ReefGoalShot.Cover) / ReefGoalShot.Cover)
				if t >= HOVER + ReefGoalShot.Hold and not whooshed then
					whooshed = true
					playerGui:SetAttribute("StudioPortalReferencePhase", "Crossing")
					playCue(stageCues, Whoosh, 0.95)
				end
			else
				local age = t - ARRIVAL
				local ease = smooth(age / 0.53)
				camera.CFrame = cameraEnd + Vector3.new(-0.4 * (1 - ease), 0.72 * (1 - ease), 1.18 * (1 - ease))
				camera.Focus = CFrame.new(ground + arriveDirection * (7 + ease * 3))
				camera.FieldOfView = 70 - 3 * (1 - ease)
				water.charge(0)
				water.cover(1 - age / ReefGoalShot.Reveal, true)
				title.TextTransparency = 1 - smooth((age - 0.20) / 0.31) * (1 - smooth((age - 2.32) / 0.37))
				local stroke = title:FindFirstChildWhichIsA("UIStroke")
				if stroke then
					stroke.Transparency = title.TextTransparency
				end
				actor:PivotTo(arrivalPose + arriveDirection * (0.50 * smooth(age / 0.27)))
				exit.update(t, 0)
				if not landed then
					landed = true
					shot.Parent = nil
					playerGui:SetAttribute("StudioPortalReferencePhase", "Arrived")
					playCue(stageCues, Success, 0.80)
				end
			end
		end)
		playerGui:SetAttribute("StudioPortalReferencePhase", "Chase")
		task.delay(8, function()
			finished = true
		end)
		repeat
			task.wait()
		until finished or cancelled
		shot:Destroy()
		return true
	end)

	RunService:UnbindFromRenderStep(CAMERA_BIND)
	Actions:UnbindAction(INPUT_BIND)
	connection:Disconnect()
	if transition then
		transition()
	end
	if hasCamera and camera.Parent and workspace.CurrentCamera == camera then
		camera.CFrame, camera.Focus, camera.FieldOfView = savedPose, savedFocus, savedFov
		camera.CameraType = savedType
	end
	for gui, enabled in savedGui do
		if gui.Parent then
			gui.Enabled = enabled
		end
	end
	for node, value in hiddenParts do
		node.LocalTransparencyModifier = value
	end
	for node, enabled in hiddenFx do
		node.Enabled = enabled
	end
	local instances: { Instance? } =
		{ view, actors, cues, if goalGate then goalGate.model else nil, if exitGate then exitGate.model else nil }
	for _, inst in instances do
		if inst then
			inst:Destroy()
		end
	end
	playerGui:SetAttribute("StudioPortalReferencePhase", if ok then "Idle" else "Failed")
	if not ok then
		warn("[PortalReference] " .. tostring(problem))
	end
	pcall(function()
		remote:InvokeServer("release")
	end)
	active, cancelled = false, false
end

trigger.Event:Connect(run)
Actions:BindActionAtPriority("StudioPortalReferenceShortcut", function(_, state)
	if Input:GetFocusedTextBox() then
		return Enum.ContextActionResult.Pass
	end
	if state == Enum.UserInputState.Begin then
		task.spawn(run)
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.High.Value + 100, Enum.KeyCode.F4)
