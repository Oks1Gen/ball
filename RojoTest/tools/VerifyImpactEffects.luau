-- Run in Studio Edit through MCP after Rojo sync. Temporary geometry is removed.
local Effects = require(game.StarterPlayer.StarterPlayerScripts.Client.BallEffects)
local Impact = require(game.StarterPlayer.StarterPlayerScripts.Client.BallImpactEffects)
local camera = assert(workspace.CurrentCamera)
local origin = camera.CFrame.Position + Vector3.new(0, 40, 0)
local assertions = 0
local function check(value, message)
	assert(value, message)
	assertions += 1
end
-- Current trail recipes use particle layers. Only ice and rainbow also
-- spawn individually countable accents.
local expected = { Blue = "FrostSpike", Rainbow = "RainbowStar" }
local host = Instance.new("Folder")
host.Name = "ImpactVerification"
host.Parent = workspace
local ok, result = pcall(function()
	for _, id in { "Red", "White", "Blue", "Purple", "Rainbow" } do
		local weakSize = 0
		for _, strength in { 0.25, 1.2 } do
			local batch = Instance.new("Folder")
			batch.Parent = host
			Impact.bounce(batch, origin, Vector3.new(0.2, 1, 0).Unit, id, strength)
			local count, stars, peak, layers = 0, 0, 0, 0
			local colors = {}
			for _, item in batch:GetDescendants() do
				if item:IsA("BasePart") then
					check(
						item.Anchored and not item.CanCollide and not item.CanTouch and not item.CanQuery,
						"No gameplay physics"
					)
					if item.Name == expected[id] then
						count += 1
					end
				end
				if item:IsA("TextLabel") then
					check(item.Text == "★", "Actual star silhouette")
					colors[tostring(item.TextColor3)] = true
					stars += 1
				end
				if item:IsA("ParticleEmitter") then
					layers += 1
					for _, key in item.Size.Keypoints do
						peak = math.max(peak, key.Value)
					end
				end
				if item:IsA("ParticleEmitter") and string.find(item.Texture, "fire_main", 1, true) then
					check(id == "Red", "Fire only Red")
				end
			end
			check(layers >= 4 and peak > 0, "Missing particle layers: " .. id)
			if strength < 0.5 then
				weakSize = peak
			else
				check(peak > weakSize * 4, "Strong impacts scale up: " .. id)
			end
			if expected[id] then
				check(
					count == (if strength < 0.5 then 4 elseif id == "Blue" then 7 else 8),
					"Weaker impacts use fewer accents: " .. id
				)
			end
			if id == "Rainbow" then
				local colorCount = 0
				for _ in colors do
					colorCount += 1
				end
				check(stars == count and colorCount == count, "Rainbow stars have distinct colors")
			end
			batch:Destroy()
		end
	end
	local ground = Instance.new("Part")
	ground.Size = Vector3.new(20, 1, 20)
	ground.CFrame = CFrame.new(origin)
	ground.Anchored = true
	ground.Parent = host
	-- The ball only ever lands on the pitch: over a part or, past its edge, on
	-- the shot's ground plane. Both kick up turf, never a splash.
	for _, mode in { "Part", "Plane" } do
		local position = origin + (mode == "Part" and Vector3.yAxis * 0.5 or Vector3.new(50, 0, 0))
		local before = {}
		for _, item in workspace:GetChildren() do
			before[item] = true
		end
		local surface, normal, strength = Effects.bounce(position, position.Y - 1, 1, 0.7, "Rainbow", 1)
		local groundY = if mode == "Part" then origin.Y + 0.5 else position.Y - 1
		check(math.abs(surface.Y - groundY) < 0.01, "Contact point " .. mode)
		check(normal:FuzzyEq(Vector3.yAxis, 1e-3), "Pitch normal " .. mode)
		local slow = select(3, Effects.bounce(position, position.Y - 1, 1, 0.7, "None", 0))
		check(strength > slow * 1.4, "Fast shots get a bigger ground impact")
		local found = 0
		for _, item in workspace:GetChildren() do
			if not before[item] and item.Name == "BallEffectBurst" then
				check(item:GetAttribute("Surface") == "Field", "Pitch surface " .. mode)
				check(item:FindFirstChild("ToonDustPuff", true) ~= nil, "Turf puffs " .. mode)
				if item:GetAttribute("TrailStyle") == "Rainbow" then
					check(item:FindFirstChild("RainbowImpact") ~= nil, "Theme and surface both exist")
				end
				found += 1
				item:Destroy()
			end
		end
		check(found == 2, "Surface bursts created")
		task.wait()
	end
	return { assertions = assertions, families = 5, surfaces = 2 }
end)
host:Destroy()
assert(ok, tostring(result))
return result
