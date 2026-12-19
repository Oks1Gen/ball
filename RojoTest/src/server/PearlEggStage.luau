--!strict
local ServerStorage = game:GetService("ServerStorage")

local Stage = {}

function Stage.apply(stand: Model, signAnchor: BasePart)
	if stand:FindFirstChild("PearlPedestal") then
		return
	end
	local template = script.Parent:FindFirstChild("PearlEggStageTemplate")
	if not (template and template:IsA("Model")) then
		return
	end
	local seat = assert(stand:FindFirstChild("SeatPad"))
	local cradle = assert(stand:FindFirstChild("ShellCradle"))
	local previousEgg = assert(stand:FindFirstChild("Visual"))
	assert(seat:IsA("Model") or seat:IsA("BasePart"))
	local center = seat:GetPivot()
	local seatWidth = if seat:IsA("Model") then seat:GetExtentsSize().X else seat.Size.X
	local ray = RaycastParams.new()
	ray.ExcludeInstances = { stand }
	local floor = workspace:Raycast(center.Position + Vector3.yAxis, -5 * Vector3.yAxis, ray)
	assert(floor and floor.Normal.Y > 0.95, "Pearl Egg pedestal needs a level surface")

	local copy = template:Clone()
	local pedestal = copy:FindFirstChild("PearlPedestal")
	local visual = copy:FindFirstChild("Visual")
	assert(pedestal and pedestal:IsA("Model") and visual and visual:IsA("Model"), "Invalid Pearl Egg template")
	local egg = visual:FindFirstChild("PearlEgg")
	assert(egg and egg:IsA("MeshPart"), "Pearl Egg mesh is missing")
	copy.WorldPivot = CFrame.identity
	visual.WorldPivot = egg.CFrame
	local width = pedestal:GetExtentsSize().X
	copy:ScaleTo(copy:GetScale() * 0.98 * seatWidth / width)
	copy:PivotTo(CFrame.new(center.X, floor.Position.Y, center.Z) * center.Rotation)

	local backups = ServerStorage:FindFirstChild("WorldBackups")
	if not backups then
		backups = Instance.new("Folder")
		backups.Name = "WorldBackups"
		backups.Parent = ServerStorage
	end
	local original = Instance.new("Folder")
	original.Name = "BeforePearlEggStage"
	original.Parent = backups
	local previousSeat: Instance = seat
	previousSeat.Parent = original
	cradle.Parent = original
	previousEgg.Parent = original
	local eggBox, eggSize = visual:GetBoundingBox()
	local signY = eggBox.Y + eggSize.Y * 0.5 + 2.3
	signAnchor.Position += Vector3.yAxis * (signY - signAnchor.Position.Y)
	signAnchor:SetAttribute("Purpose", "Holds the caption above the floating Pearl Egg")
	pedestal.Parent = stand
	visual.Parent = stand
	visual:AddTag("FloatingPearlEgg")
	copy:Destroy()
end

return Stage
