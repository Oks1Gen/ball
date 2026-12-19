--!strict
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TAG = "OceanLobbyWaterCurrents"
local SPEED = math.rad(250)

RunService.PreRender:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local angle = math.rad(16) + os.clock() * SPEED
	for _, anchor in CollectionService:GetTagged(TAG) do
		local veil = anchor.Parent
		if
			anchor:IsA("BasePart")
			and veil
			and veil:IsA("BasePart")
			and anchor:IsDescendantOf(workspace)
			and (camera.CFrame.Position - veil.Position).Magnitude < 120
		then
			anchor.CFrame = veil.CFrame * CFrame.new(0, 0, -0.46) * CFrame.Angles(0, 0, angle)
		end
	end
end)
