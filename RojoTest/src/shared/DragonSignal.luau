--!strict
-- The same three travelling colour bands work on a follower and in a ViewportFrame.
local Signal = {}
local C = Color3.fromRGB
local colors = { C(21, 246, 255), C(101, 255, 8), C(255, 52, 220) }
Signal.colors = colors

function Signal.bind(model: Model): ((CFrame, number, boolean) -> ())?
	local tip = model:FindFirstChild("Tip")
	local aura = model:FindFirstChild("PremiumAura")
	if not tip or not tip:IsA("BasePart") or not aura or not aura:IsA("BasePart") then
		return nil
	end
	local edges: { BasePart } = {}
	for index = 1, #colors do
		local edge = model:FindFirstChild("Edge" .. index)
		if not edge or not edge:IsA("BasePart") then
			return nil
		end
		table.insert(edges, edge)
	end
	local pivot = model:GetPivot()
	local rest = pivot:ToObjectSpace(tip.CFrame)
	local trail = pivot:ToObjectSpace(aura.CFrame)
	local scale = model:GetScale()
	return function(pose: CFrame, now: number, enabled: boolean)
		local t = if enabled then now else 0
		for i, edge in edges do
			local phase = (i - 1 - t / 0.8) % 3
			local band = math.floor(phase)
			local f = phase - band
			edge.Color = colors[band + 1]:Lerp(colors[(band + 1) % 3 + 1], f * f * (3 - 2 * f))
		end
		local beat = t % 4
		local shift = if beat < 0.09 then -0.115 elseif beat < 0.16 then 0.054 elseif beat < 0.25 then -0.032 else 0
		tip.CFrame = pose * rest * CFrame.new(if enabled then shift * scale else 0, 0, 0)
		aura.CFrame = pose * trail * CFrame.new(scale * (shift * -1.6 + 0.04 * math.sin(t * 4)), 0, 0)
		aura.LocalTransparencyModifier = if not enabled
			then 1
			elseif beat < 0.25 then 0
			else 0.24 + 0.12 * math.sin(t * 5)
	end
end

return Signal
