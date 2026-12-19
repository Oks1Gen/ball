--!strict
local Looks = require(script.Parent.Parent.Modules.PremiumPetEffects)
local Signal = require(game.ReplicatedStorage.Shared.DragonSignal)

local Aura = {}
local WHITE = Color3.new(1, 1, 1)
local GLINT = "rbxassetid://4963436775"

export type Handle = {
	update: (CFrame, number, boolean) -> (),
	hide: () -> (),
	kick: () -> (),
}

local function makeEmitter(
	anchor: Attachment,
	name: string,
	texture: string,
	accent: Color3,
	color: Color3
): ParticleEmitter
	local layer = Instance.new("ParticleEmitter")
	layer.Name = name
	layer.Texture = texture
	layer.Color = ColorSequence.new(accent, color)
	layer.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.16, 0.04),
		NumberSequenceKeypoint.new(0.58, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	layer.SpreadAngle, layer.Rotation = Vector2.new(36, 36), NumberRange.new(-90, 90)
	layer.LightEmission, layer.LightInfluence = 0.68, 0
	layer.Enabled, layer.Parent = false, anchor
	return layer
end

local function size(peak: number, tail: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, peak * 0.25),
		NumberSequenceKeypoint.new(0.19, peak),
		NumberSequenceKeypoint.new(1, tail),
	})
end

function Aura.mount(model: Model, id: string): Handle?
	if id == "AdminDragon" then
		local animate = Signal.bind(model)
		if not animate then
			return nil
		end
		local origin, last = 0, 0
		return {
			update = function(pose, now, enabled)
				last = now
				animate(pose, now - origin, enabled)
			end,
			hide = function()
				animate(model:GetPivot(), 0, false)
			end,
			kick = function()
				origin = last
			end,
		}
	end
	local look = Looks[id]
	local part = model:FindFirstChild("PremiumAura")
	if not look or not part or not part:IsA("BasePart") then
		return nil
	end
	local rest = model:GetPivot():ToObjectSpace(part.CFrame)
	local inlay = model:FindFirstChild("Luminous details")
	local trim = if inlay and inlay:IsA("BasePart") then inlay else nil
	local baseTrim = if trim then trim.Color else WHITE
	local baseAura = part.Color
	local scale = model:GetScale()
	local orbit = Instance.new("Attachment")
	orbit.Name, orbit.Parent = "Orbit", part
	local rim = Instance.new("Attachment")
	rim.Name, rim.Parent = "RimGlints", part

	local motes = makeEmitter(orbit, "ThemedMotes", look.texture, look.accent, look.color)
	motes.Rate, motes.Brightness, motes.Drag = look.rate, 1.65, 0.62
	motes.Speed, motes.Lifetime = NumberRange.new(0.44, 1.10), NumberRange.new(0.70, 1.18)
	motes.Size = size(look.size * scale, look.size * scale * 0.48)
	motes.Acceleration = Vector3.new(0, look.lift, 0)
	motes.RotSpeed = NumberRange.new(-85, 85)

	local glints = makeEmitter(rim, "BrightGlints", GLINT, WHITE:Lerp(look.accent, 0.23), look.accent)
	glints.Rate, glints.Brightness, glints.Drag = 2.8, 2.75, 1.7
	glints.Speed, glints.Lifetime = NumberRange.new(0.20, 0.68), NumberRange.new(0.32, 0.62)
	glints.Size = size(scale * 0.46, 0)
	if look.shimmer then
		motes.LightEmission, motes.Brightness = 1, 0.88
		glints.Size = size(scale * 0.24, 0)
		glints.Brightness = 1.4
	end

	local glow = Instance.new("PointLight")
	glow.Name, glow.Color, glow.Range = "AuraCast", look.color, 5.3 * scale
	glow.Shadows, glow.Enabled, glow.Parent = false, false, orbit

	local phase = #id * 0.29
	local lastTime = 0
	local kickAt = -math.huge

	local function hide()
		if motes.Enabled then
			motes.Enabled, glints.Enabled, glow.Enabled = false, false, false
			motes:Clear()
			glints:Clear()
		end
		kickAt = -math.huge
		part.LocalTransparencyModifier = 1
		if look.shimmer and trim then
			trim.Color, part.Color = baseTrim, baseAura
		end
	end

	return {
		update = function(pose, now, enabled)
			if not enabled then
				hide()
				return
			end
			lastTime = now
			local t = now + phase
			local a = t * look.orbit
			local turn = math.sin(a * 0.72) * (if look.shimmer then 0.11 else 0.31)
			if look.shimmer and trim then
				local mix = (1 + math.sin(a * 1.53)) * 0.5
				local tint = look.color:Lerp(look.accent, mix)
				trim.Color = baseTrim:Lerp(tint, 0.36)
				part.Color = baseAura:Lerp(look.accent:Lerp(look.color, mix), 0.51)
				glow.Color = tint
			end
			part.CFrame = pose * CFrame.new(0, 0.05 * math.sin(t * 2.4), 0) * CFrame.Angles(0, turn, 0) * rest
			-- The hot points travel on the edge of the silhouette, leaving the eyes readable.
			local x, z = math.cos(a), math.sin(a)
			local localPose = part.CFrame:ToObjectSpace(pose)
			local depth = if look.shimmer then 0.62 + 0.52 * z else z * 1.16
			local rimDepth = if look.shimmer then 0.62 - 0.52 * z else -z * 1.16
			orbit.Position = localPose * (Vector3.new(x * 1.46, look.height + 0.45 * z, depth) * scale)
			rim.Position = localPose * (Vector3.new(-x * 1.32, -look.height * 0.35 + 0.60 * x, rimDepth) * scale)
			local pulse = (1 + math.sin(t * 3.1)) * 0.5
			local kick = 1 - math.clamp((now - kickAt) / 0.43, 0, 1)
			part.LocalTransparencyModifier = (0.08 + 0.20 * (1 - pulse)) * (1 - kick)
			glow.Brightness = if look.shimmer then 0.26 + pulse * 0.42 + kick else 0.9 + pulse + kick * 2
			if not motes.Enabled then
				motes.Enabled, glints.Enabled, glow.Enabled = true, true, true
			end
		end,
		hide = hide,
		kick = function()
			if motes.Enabled then
				kickAt = lastTime
				motes:Emit(7)
				glints:Emit(4)
			end
		end,
	}
end

return Aura
