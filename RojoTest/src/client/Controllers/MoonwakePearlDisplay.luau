--!strict
local PearlAura = require(script.Parent.PearlEggAura)

local Moonwake = {}
local TAU = 2 * math.pi
local V, C = Vector3.new, Color3.fromRGB

export type Display = {
	update: (number, number) -> (),
	destroy: () -> (),
}

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Moonwake.bind(egg: Model, base: CFrame): Display?
	local heart = egg:FindFirstChild("Pearl heart")
	if not (heart and heart:IsA("BasePart")) then
		return nil
	end
	local shell: { { part: BasePart, rest: CFrame, layer: number } } = {}
	for _, part in egg:GetChildren() do
		local layer = part:GetAttribute("MoonwakeLayer")
		if part:IsA("BasePart") and type(layer) == "number" then
			table.insert(shell, { part = part, rest = base:ToObjectSpace(part.CFrame), layer = layer })
		end
	end
	if #shell == 0 then
		return nil
	end
	local heartRest = base:ToObjectSpace(heart.CFrame)
	local heartSize, heartColor, heartMaterial = heart.Size, heart.Color, heart.Material
	local effects = Instance.new("Folder")
	effects.Name, effects.Parent = "MoonwakeEffects", egg
	local aura = PearlAura.create(effects, base.Position, egg:GetExtentsSize(), 0.66)
	local wick = Instance.new("Attachment")
	wick.Name, wick.Parent = "PearlLightSource", aura.anchor
	local lamp = Instance.new("PointLight")
	lamp.Name, lamp.Color, lamp.Range = "Pearl light", C(111, 190, 255), 7
	lamp.Shadows, lamp.Brightness, lamp.Parent = false, 0, wick
	heart.Material = Enum.Material.Neon
	local lastCycle: number? = nil

	return {
		update = function(cycle, seconds)
			-- A tide gathers, shakes the closed shell, then breaks through and falls away.
			local a = cycle * TAU
			local charge = smooth((cycle - 0.14) / 0.20) * (1 - smooth((cycle - 0.38) / 0.16))
			local open = smooth((cycle - 0.32) / 0.13) * (1 - smooth((cycle - 0.58) / 0.28))
			local flash = smooth((cycle - 0.409) / 0.031) * (1 - smooth((cycle - 0.44) / 0.18))
			local settle = smooth((cycle - 0.71) / 0.08) * (1 - smooth((cycle - 0.79) / 0.17))
			local shake = math.sin(19 * a) * (0.105 * charge + 0.046 * settle)
			local lift = 0.10 * (1 + math.sin(a)) + 0.42 * open + 0.16 * flash
			local pose = base
				* CFrame.new(shake, lift, 0)
				* CFrame.Angles(0.10 * math.sin(16 * a) * charge, 0.20 * math.sin(a), shake * 0.91)

			local layers = {
				pose
					* CFrame.new(0.19 * open, -0.18 * open, -0.12 * open)
					* CFrame.Angles(0.09 * open, -0.31 * open, 0),
				pose
					* CFrame.new(-0.49 * open, 0.09 * open, 0)
					* CFrame.Angles(-0.16 * open, 0.44 * open, -0.11 * open),
				pose
					* CFrame.new(0.29 * open, 0.71 * open, 0.08 * open)
					* CFrame.Angles(0.14 * open, -0.26 * open, 0.18 * open),
			}
			for _, panel in shell do
				panel.part.CFrame = layers[panel.layer] * panel.rest
			end
			local power = math.min(1, 0.27 * charge + 0.52 * open + 0.60 * flash)
			heart.CFrame = pose * (heartRest + V(0, 0.66 * open, -0.88 * open))
			heart.Size = heartSize * (1 + 0.22 * power)
			heart.Color = heartColor:Lerp(C(93, 214, 255), 0.20 + 0.73 * power)
			aura.update(pose, seconds, power, math.clamp((cycle - 0.42) / 0.40, 0, 1))
			wick.Position = aura.anchor.CFrame:PointToObjectSpace(heart.Position)
			lamp.Brightness = 0.10 + 1.45 * power
			lamp.Color = C(147, 103, 241):Lerp(C(92, 175, 255), power)
			if lastCycle and lastCycle < 0.43 and cycle >= 0.43 and cycle < 0.54 then
				aura.burst()
			end
			lastCycle = cycle
		end,
		destroy = function()
			effects:Destroy()
			heart.CFrame = base * heartRest
			heart.Size, heart.Color, heart.Material = heartSize, heartColor, heartMaterial
			for _, panel in shell do
				panel.part.CFrame = base * panel.rest
			end
		end,
	}
end

return Moonwake
