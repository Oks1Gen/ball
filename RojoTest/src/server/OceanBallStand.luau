--!strict
local Tags = game:GetService("CollectionService")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local Refs = require(Shared.WorldRefs)
local Visuals = require(Shared.BallVisuals)

local Stand = {}
-- The ocean meshes need a larger fitted diameter to match the visible World1 balls.
local DISPLAY_FILL = 0.585

function Stand.apply(world: Instance): number
	local shop = Refs.balls(world)
	local displays = shop and shop:FindFirstChild("Displays")
	if world.Name ~= "World2" or not displays then
		return 0
	end

	local count = 0
	for _, display in displays:GetChildren() do
		local old = display:FindFirstChild("Ball")
		local top = display:FindFirstChild("DisplayTop")
		local label = display:FindFirstChild("LabelAnchor")
		local id = display:GetAttribute("BallId")
		if typeof(id) ~= "string" and old then
			id = old:GetAttribute("BallId")
		end
		if
			not (typeof(id) == "string" and Config.find(Config.Stones, id) and old and old:IsA("Model"))
			or not (top and top:IsA("BasePart") and label and label:IsA("BasePart"))
		then
			continue
		end
		local fit = Visuals.fitKey(id, 2)
		local diameter = DISPLAY_FILL * math.min(top.Size.X, top.Size.Z)
		if old:GetAttribute("DisplayFit") == fit and old:GetAttribute("DisplayDiameter") == diameter then
			continue
		end
		local ball = Visuals.create(id, diameter, 2)
		ball.Name = "Ball"
		local base = old:GetAttribute("DisplayBaseLocal")
		local oldPivot = old:GetPivot()
		local pivot = if typeof(base) == "CFrame" then top.CFrame * base else oldPivot
		ball:PivotTo(pivot)
		-- Keep the same clearance above the pad through the bob cycle.
		local oldBounds, oldSize = old:GetBoundingBox()
		local bounds, size = ball:GetBoundingBox()
		local oldBottom = oldBounds.Y - oldSize.Y / 2 - oldPivot.Y
		local bottom = bounds.Y - size.Y / 2 - pivot.Y
		pivot += Vector3.new(0, oldBottom - bottom, 0)
		ball:PivotTo(pivot)
		ball:SetAttribute("DisplayDiameter", diameter)
		ball:SetAttribute("DisplayFit", fit)
		ball:SetAttribute("DisplaySlot", display:GetAttribute("DisplaySlot"))
		ball:SetAttribute("DisplayBob", old:GetAttribute("DisplayBob"))
		ball:SetAttribute("DisplayBasePivot", pivot)
		ball:SetAttribute("DisplayBaseLocal", top.CFrame:ToObjectSpace(pivot))
		ball:SetAttribute("DisplayLabelBase", label.Position)
		ball:SetAttribute("DisplayLabelLocal", top.CFrame:PointToObjectSpace(label.Position))
		local link = Instance.new("ObjectValue")
		link.Name = "DisplayLabel"
		link.Value = label
		link.Parent = ball
		old:Destroy()
		ball.Parent = display
		Tags:AddTag(ball, "BallStandPreview")
		count += 1
	end
	require(script.Parent.BallStandSigns).apply(world)
	return count
end

return Stand
