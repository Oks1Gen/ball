-- Studio Edit baker for export_hatch_facets.py. Returns native UnionOperations
-- for a serialized model, without editing the place or depending on mesh IDs.
return function(egg)
	assert(not game:GetService("RunService"):IsRunning(), "Use Studio Edit")
	local Geometry = game:GetService("GeometryService")
	local function vector(v)
		return Vector3.new(v[1], v[2], v[3])
	end

	local function wedge(parts, center, right, up, back, height, length, color)
		if math.min(height, length) < 0.001 then
			return
		end
		local part = Instance.new("WedgePart")
		part.Size = Vector3.new(0.008, height, length)
		part.CFrame = CFrame.fromMatrix(center, right, up, back)
		part.Color = color
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		table.insert(parts, part)
	end

	local function consolidate(parts, parent, site)
		local anchor = Instance.new("Part")
		anchor.Size = Vector3.one * 0.001
		anchor.Position = site
		local ok, results = pcall(function()
			return Geometry:UnionAsync(anchor, parts, {
				SplitApart = false,
				CollisionFidelity = Enum.CollisionFidelity.Box,
				RenderFidelity = Enum.RenderFidelity.Precise,
			})
		end)
		anchor:Destroy()
		if not ok then
			for _, part in parts do
				part.Parent = parent
			end
			warn("[Orbital shell bake] Union failed: " .. tostring(results))
			return
		end
		for _, piece in results do
			piece.Name = "Shell"
			piece.UsePartColor = false
			piece.Anchored, piece.CanCollide, piece.CanTouch, piece.CanQuery, piece.CastShadow =
				true, false, false, false, false
			piece.Parent = parent
		end
		for _, part in parts do
			part:Destroy()
		end
	end

	local model = Instance.new("Model")
	model.Name = egg.name
	model:SetAttribute("IntactBounds", vector(egg.size))
	for index, group in egg.groups do
		local site = vector(group.site)
		local piece = Instance.new("Model")
		piece.Name = tostring(index)
		piece.WorldPivot = CFrame.new(site)
		piece.Parent = model
		local parts = {}
		for _, face in group.faces do
			local a, b, c = vector(face[1]), vector(face[2]), vector(face[3])
			local ab, ac, bc = b - a, c - a, c - b
			if ab:Dot(ab) > math.max(ac:Dot(ac), bc:Dot(bc)) then
				a, c = c, a
			elseif ac:Dot(ac) > math.max(ab:Dot(ab), bc:Dot(bc)) then
				a, b = b, a
			end
			ab, ac, bc = b - a, c - a, c - b
			local normal = ac:Cross(ab)
			if normal.Magnitude > 1e-8 then
				local right, back = normal.Unit, bc.Unit
				local up = bc:Cross(right).Unit
				local height = math.abs(ab:Dot(up))
				local color = Color3.fromRGB(table.unpack(face[4]))
				wedge(parts, (a + b) / 2, right, up, back, height, math.abs(ab:Dot(back)), color)
				wedge(parts, (a + c) / 2, -right, up, -back, height, math.abs(ac:Dot(back)), color)
			end
			if #parts >= 160 then
				consolidate(parts, piece, site)
				table.clear(parts)
				task.wait()
			end
		end
		if #parts > 0 then
			consolidate(parts, piece, site)
		end
	end
	model.WorldPivot = CFrame.identity
	return model
end
