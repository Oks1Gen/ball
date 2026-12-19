--!strict
-- The follower owns the attachments. All animation runs in its existing update.
local Skins = require(game.ReplicatedStorage.Shared.PetVariantMeshes)
local Aura = {}
local white = Color3.new(1, 1, 1)
export type Handle = {
	update: (CFrame, number, boolean, boolean) -> (),
	hide: () -> (),
}

local function anchor(body: BasePart, name: string)
	local node = Instance.new("Attachment")
	node.Name = name
	node.Parent = body
	return node
end

local function jewel(node: Attachment, form: string, color: Color3)
	local badge = Instance.new("BillboardGui")
	badge.Name = "FormGlint"
	badge.LightInfluence = 0
	badge.MaxDistance = 85
	badge.Enabled = false
	badge.Parent = node
	local shape = Instance.new("TextLabel")
	shape.Size = UDim2.fromScale(1, 1)
	shape.BackgroundTransparency = 1
	shape.TextScaled = true
	shape.Font = Enum.Font.GothamBlack
	shape.Text = if form == "Diamond" then "◆" else "★"
	shape.TextColor3 = white
	shape.TextStrokeTransparency = 0
	shape.TextStrokeColor3 = color
	shape.Parent = badge
	return badge, shape
end

-- Two half ellipses sit low enough to keep the pet's face clear at rest.
local function arc(from: Attachment, to: Attachment, radius: number, form: string, color: Color3)
	local beam = Instance.new("Beam")
	beam.Name = "FormHalo"
	beam.Attachment0, beam.Attachment1 = from, to
	beam.CurveSize0, beam.CurveSize1 = radius * 4 / 3, radius * 4 / 3
	beam.FaceCamera = true
	beam.Segments = if form == "Diamond" then 4 else 16
	beam.Width0, beam.Width1 = 0.07, if form == "Rainbow" then 0.22 else 0.13
	beam.Color = if form == "Rainbow" then Skins.spectrum else ColorSequence.new(color, color:Lerp(white, 0.52))
	beam.LightInfluence, beam.LightEmission = 0, 0.24
	beam.Transparency = NumberSequence.new(0.06, 0.24)
	beam.Enabled = false
	beam.Parent = from
	return beam
end

local function ribbon(node: Attachment, other: Attachment)
	local trail = Instance.new("Trail")
	trail.Name = "PrismRibbon"
	trail.Attachment0 = node
	trail.Attachment1 = other
	trail.Color = Skins.spectrum
	trail.LightInfluence = 0
	trail.LightEmission = 0.25
	trail.Lifetime = 0.64
	trail.MinLength = 0.045
	trail.MaxLength = 4.8
	trail.FaceCamera = true
	trail.Transparency = NumberSequence.new(0.06, 0.82)
	trail.WidthScale = NumberSequence.new(1, 0.12)
	trail.Enabled = false
	trail.Parent = node
	return trail
end

function Aura.mount(model: Model, pet: any): Handle?
	local form = pet.form
	local base = Skins.color(form)
	local body = Skins.body(model)
	local rim = model:FindFirstChild("FormOutline")
	if not base or not body or not rim or not rim:IsA("Highlight") then
		return nil
	end
	local _, size = model:GetBoundingBox()
	local radius = math.clamp(size.X * 0.58, 1.63, 2.46)
	local height = math.clamp(size.Y * 0.35, 0.8, 1.65)
	local diamond = form == "Diamond"
	local rainbow = form == "Rainbow"
	local left = anchor(body, "FormOrbit")
	local right = anchor(body, "FormSatellite")
	local a, star = jewel(left, form, base)
	local b, other = jewel(right, form, base)
	local front = arc(left, right, radius, form, base)
	local back = arc(right, left, radius, form, base)
	local tip = if rainbow then anchor(body, "RibbonEdge") else nil
	local trail = if tip then ribbon(left, tip) else nil
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "FormSparkles"
	motes.Texture = "rbxassetid://4963436775"
	motes.Color = if rainbow then Skins.spectrum else ColorSequence.new(white, base)
	motes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.23, if diamond then 0.6 else 0.46),
		NumberSequenceKeypoint.new(1, 0),
	})
	motes.Transparency = NumberSequence.new(0.03, 0.74)
	motes.Rate = 6
	motes.Lifetime = NumberRange.new(0.38, 0.74)
	motes.Speed = NumberRange.new(0.4, 1.35)
	motes.SpreadAngle = Vector2.new(45, 45)
	motes.RotSpeed = NumberRange.new(-95, 95)
	motes.Acceleration = Vector3.new(0, if diamond then -2 else 1.4, 0)
	motes.LightInfluence = 0
	motes.LightEmission = 0.36
	motes.Brightness = 1.6
	motes.Enabled = false
	motes.Parent = right
	local glow = Instance.new("PointLight")
	glow.Name = "FormLight"
	glow.Range = 5
	glow.Enabled = false
	glow.Parent = left
	local function hide()
		if a.Enabled then
			a.Enabled, b.Enabled, glow.Enabled, motes.Enabled = false, false, false, false
			front.Enabled, back.Enabled = false, false
			motes:Clear()
			if trail then
				trail.Enabled = false
				trail:Clear()
			end
		end
	end
	return {
		hide = hide,
		update = function(pose, now, enabled, snap)
			if not enabled and not a.Enabled and not snap then
				return
			end
			local t = if enabled then now else 0
			local color = if rainbow then assert(Skins.color(form, if enabled then now else nil)) else base
			local shine = if enabled then math.max(0, math.cos(t * 3.2)) ^ 8 else 0
			rim.FillColor = color:Lerp(white, shine * 0.24)
			rim.FillTransparency = (if diamond then 0.52 elseif rainbow then 0.6 else 0.68) - 0.05 * shine
			if not pet.mutation then
				rim.OutlineColor = color
			end
			if rainbow and not pet.mutation then
				body.Color = color:Lerp(white, 0.34)
			end
			if not enabled then
				hide()
				return
			end
			local angle = t * (if rainbow then 2.85 else 1.78)
			local plane = pose * CFrame.new(0, -height + 0.09 * math.sin(t * 2), 0) * CFrame.Angles(0.09, -angle, 0.14)
			left.WorldCFrame = plane * CFrame.new(radius, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			right.WorldCFrame = plane * CFrame.new(-radius, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			if trail and tip then
				tip.WorldPosition = left.WorldPosition + Vector3.yAxis * 0.32
				if snap then
					trail:Clear()
				end
				trail.Enabled = true
			end
			if snap then
				motes:Clear()
			end
			if not a.Enabled then
				a.Enabled, b.Enabled, glow.Enabled, motes.Enabled = true, true, true, true
				front.Enabled, back.Enabled = true, true
				motes:Emit(4)
			end
			glow.Color = color
			glow.Brightness = 0.58 + shine * 0.62
			local pulse = math.sin(t * 4.4) * 0.19
			a.Size = UDim2.fromScale(0.81 + pulse, 1.02 + pulse)
			b.Size = UDim2.fromScale(0.66 - pulse, 0.87 - pulse)
			if rainbow then
				star.TextStrokeColor3 = color
				other.TextStrokeColor3 = color
			end
		end,
	}
end
return Aura
