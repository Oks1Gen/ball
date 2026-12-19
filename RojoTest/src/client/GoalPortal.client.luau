--!strict
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Visual = require(game.ReplicatedStorage.Shared.GoalPortalVisual)

type Frame = (number, boolean, boolean, number) -> ()
type Opening = { frame: Frame? }
local openings: { [BasePart]: Opening } = {}
local function track(part: Instance)
	if part:IsA("BasePart") then
		openings[part] = {}
	end
end
CollectionService:GetInstanceAddedSignal(Visual.Tag):Connect(track)
CollectionService:GetInstanceRemovedSignal(Visual.Tag):Connect(function(part)
	if part:IsA("BasePart") then
		openings[part] = nil
	end
end)
for _, part in CollectionService:GetTagged(Visual.Tag) do
	track(part)
end

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 30 then
		return
	end
	elapsed %= 1 / 30
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local hud = playerGui:FindFirstChild("SkippingHUD")
	local motion = not hud or hud:GetAttribute("ReducedMotion") ~= true
	local transition = playerGui:FindFirstChild("ReefGoalTransition")
	local charge = transition and transition:GetAttribute("PortalCharge")
	local now = if motion then os.clock() else 0
	for part, opening in openings do
		local offset = part.CFrame:PointToObjectSpace(camera.CFrame.Position)
		local visible = offset.Magnitude < 340
		local frame = opening.frame
		if not frame and visible then
			frame = Visual.bind(part)
			opening.frame = frame
		end
		if frame then
			frame(now, offset.Z >= 0, visible, if motion and typeof(charge) == "number" then charge else 0)
		end
	end
end)
