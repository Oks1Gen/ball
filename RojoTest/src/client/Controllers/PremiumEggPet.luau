--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- A single untextured mesh above the open shell. Never move it through the core.
local Shared = game.ReplicatedStorage.Shared
local Offers = require(Shared.Core.PremiumOffers)
local Visuals = require(Shared.PetVisuals)
local Preload = require(script.Parent.Parent.Modules.PetPreload)
local Preview = {}
export type Handle = {
	update: (number, number, number) -> (),
	destroy: () -> (),
}

local BLACK = Color3.new(0, 0, 0)

local function silhouette(body: MeshPart, pearl: boolean): MeshPart
	local pet = body:Clone()
	pet:ClearAllChildren()
	pet.Name = "PetSilhouette"
	pet.TextureID = ""
	pet.Material, pet.Color, pet.Reflectance = Enum.Material.Neon, BLACK, 0
	pet.Anchored, pet.CastShadow = true, false
	pet.CanCollide, pet.CanTouch, pet.CanQuery = false, false, false
	local rim = Instance.new("Highlight")
	rim.DepthMode = Enum.HighlightDepthMode.Occluded
	rim.FillColor, rim.FillTransparency = BLACK, 0
	rim.OutlineColor = if pearl then P.Ice else P.Honey
	rim.Parent = pet
	return pet
end

function Preview.bind(node: PVInstance, pearl: boolean, base: Vector3): Handle
	local roster = Offers.Eggs[if pearl then "MoonwakePearl" else "GildedSunVault"].pets
	-- Measured from the stationary motion origin, including the raised pearl lid.
	local center = base + Vector3.yAxis * (if pearl then 5.85 else 4.2)
	local pet: MeshPart? = nil
	local size = Vector3.zero
	local requested = ""
	local function clear()
		if pet then
			pet:Destroy()
			pet = nil
		end
	end
	return {
		destroy = clear,
		update = function(now, cycle, open)
			local camera = workspace.CurrentCamera
			if not camera or (camera.CFrame.Position - base).Magnitude > 55 then
				clear()
				return
			end
			local id = roster[cycle % #roster + 1]
			if requested ~= id then
				clear()
				requested = id
				Preload.reward(id)
			end
			-- Shrink away when looking down the egg axis, where both shapes would overlap.
			local eye = camera.CFrame.Position - base
			local slope = math.abs(eye.Y) / math.max(eye.Magnitude, 0.01)
			local scale = open * math.clamp((0.72 - slope) / 0.24, 0, 1)
			if scale < 0.04 then
				clear()
				return
			end
			if not pet then
				local template = Visuals.template(id)
				local body = template and template:FindFirstChild("Body")
				if not body or not body:IsA("MeshPart") then
					return
				end
				size = body.Size * (2.05 / math.max(body.Size.X, body.Size.Y, body.Size.Z))
				pet = silhouette(body, pearl)
			end
			local part = pet :: MeshPart
			local point = center + Vector3.yAxis * (0.09 * math.sin(now * 3) - 0.3 * (1 - scale))
			part.Size = size * scale
			part.CFrame = CFrame.lookAt(point, point + Vector3.new(eye.X, 0, eye.Z))
				* CFrame.Angles(0, 0.32 * math.sin(now * 1.67), 0)
			part.Parent = node
		end,
	}
end
return Preview
