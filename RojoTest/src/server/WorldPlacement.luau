--!strict
local Shared = game.ReplicatedStorage.Shared
local Refs = require(Shared.WorldRefs)
local OrbitalCourse = require(Shared.OrbitalCourse)
local Hierarchy = require(script.Parent.MapHierarchy)

local Placement = { OceanOffset = Vector3.new(12288, 0, 0) }

local function alignCourse(world: Instance, targetX: number)
	local field = Refs.field(world, 1)
	if not field or not field:IsA("BasePart") then
		return
	end
	local deltaX = targetX - field.Position.X
	if math.abs(deltaX) > 0.001 then
		Hierarchy.offset(world, Vector3.new(deltaX, 0, 0))
	end
end

-- Translate saved authored maps before their builders add runtime objects.
-- The first field is also the builder's anchor, so a second call is a no-op.
function Placement.apply(first: Instance)
	local ocean = Refs.world(2)
	local firstField = Refs.field(first, 1)
	if ocean and ocean:GetAttribute("OceanDepthsPreview") == true and firstField then
		alignCourse(ocean, firstField.Position.X + Placement.OceanOffset.X)
	end
	local orbital = Refs.world(3)
	if orbital and orbital:GetAttribute("OrbitalStation") == true then
		alignCourse(orbital, OrbitalCourse.Origin.X)
	end
end

return Placement
