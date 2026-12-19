--!strict
-- A single solid light inside the shell. Only empty space between the
-- moving fragments can expose it. There is no independent crack pattern.
return function(view: ViewportFrame, size: Vector3)
	local inside = Instance.new("Part")
	inside.Name = "EggInterior"
	inside.Shape = Enum.PartType.Ball
	inside.Material = Enum.Material.Neon
	inside.Color = Color3.new(1, 1, 1)
	inside.Anchored = true
	inside.CanCollide = false
	inside.CanTouch = false
	inside.CanQuery = false
	inside.CastShadow = false
	inside.Size = size * Vector3.new(0.65, 0.78, 0.62)
	inside.Position = Vector3.new(0, -0.045 * size.Y, 0)
	view.Destroying:Once(function()
		inside:Destroy()
	end)
	return function(progress: number, age: number)
		if progress > 0 and age < 0.15 then
			inside.Transparency = math.clamp(age / 0.15, 0, 1)
			inside.Parent = view
		else
			inside.Parent = nil
		end
	end
end
