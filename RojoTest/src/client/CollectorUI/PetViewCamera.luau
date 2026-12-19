--!strict
local Framing = {}
-- Fit every bounding-box corner to the actual viewport aspect, including depth.
function Framing.fit(camera: Camera, size: Vector3, viewport: Vector2)
	if viewport.X <= 0 or viewport.Y <= 0 then
		return
	end
	local direction = Vector3.new(0.28, 0.15, -1).Unit
	local basis = CFrame.lookAt(direction, Vector3.zero)
	local tanY = math.tan(math.rad(camera.FieldOfView / 2)) * 0.94
	local tanX = tanY * viewport.X / viewport.Y
	local distance = 0
	for _, x in { -1, 1 } do
		for _, y in { -1, 1 } do
			for _, z in { -1, 1 } do
				local point = size * Vector3.new(x, y, z) / 2
				local depth = point:Dot(direction)
				distance = math.max(
					distance,
					depth + math.abs(point:Dot(basis.RightVector)) / tanX,
					depth + math.abs(point:Dot(basis.UpVector)) / tanY
				)
			end
		end
	end
	camera.CFrame = CFrame.lookAt(direction * distance, Vector3.zero)
end

function Framing.fitHatchBody(camera: Camera, center: Vector3, edge: number, viewport: Vector2)
	if viewport.X <= 0 or viewport.Y <= 0 then
		return
	end
	local direction = Vector3.new(0.20, 0.10, -1).Unit
	local focus = center + Vector3.yAxis * (edge * 0.16)
	-- At a square aspect this distance fits the widest ocean pet, Prism Manta.
	-- The extra clearance during the thin roulette pose keeps the fins in frame.
	local distance = edge * 4.8 * math.max(1, viewport.Y / viewport.X)
	camera.CFrame = CFrame.lookAt(focus + direction * distance, focus)
end

return Framing
