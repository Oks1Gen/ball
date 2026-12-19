--!strict
local Progress = require(game.ReplicatedStorage.Shared.Core.PetProgress)
local Trio = require(script.Parent.TrioAura)
local Effects = {}
local gold = Color3.fromRGB(255, 215, 68)
local function caption(body: BasePart, text: string, offset: number)
	local gui = Instance.new("BillboardGui")
	gui.Name = "PetRank"
	gui.Size = UDim2.fromOffset(168, 31)
	gui.StudsOffsetWorldSpace = Vector3.new(0, offset, 0)
	gui.MaxDistance = 60
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = text
	label.TextColor3 = gold
	label.TextStrokeTransparency = 0
	label.TextSize = 19
	label.Font = Enum.Font.GothamBlack
	label.Parent = gui
	gui.Parent = body
	return gui, label
end
local function part(model: Model): BasePart?
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end
function Effects.flash(model: Model, level: number)
	local body = part(model)
	if not body then
		return
	end
	local gui, label = caption(body, "LEVEL UP!  " .. level, 2)
	gui.Name = "PetLevelUp"
	gui.AlwaysOnTop = true
	local ti = TweenInfo.new(1.45, Enum.EasingStyle.Quad)
	local tween = game:GetService("TweenService")
	tween:Create(gui, ti, { StudsOffsetWorldSpace = Vector3.new(0, 4, 0) }):Play()
	tween
		:Create(
			label,
			TweenInfo.new(0.44, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 1),
			{ TextTransparency = 1, TextStrokeTransparency = 1 }
		)
		:Play()
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Rate = 0
	sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), gold)
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.68, 0)
	sparks.Speed = NumberRange.new(3, 6)
	sparks.Lifetime = NumberRange.new(0.45, 0.9)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Parent = body
	sparks:Emit(22)
	game:GetService("Debris"):AddItem(gui, 1.5)
	game:GetService("Debris"):AddItem(sparks, 1)
end
function Effects.mount(models: { Model }, pets: any)
	local objects: { Instance } = {}
	local beams: { Beam } = {}
	local badges: { BillboardGui } = {}
	local previous: Attachment? = nil
	local bonus = Progress.bonuses(pets)
	local rings: { any } = {}
	local kicked = -math.huge
	for i, model in models do
		local body = part(model)
		if not body then
			continue
		end
		local pet = Progress.find(pets, pets.equipped[i])
		local rank = math.floor(Progress.level(pet) / 10)
		if rank > 0 then
			local badge = caption(body, string.rep("★", rank), model:GetExtentsSize().Y / 2 + 0.38)
			table.insert(objects, badge)
			table.insert(badges, badge)
		end
		if not bonus then
			continue
		end
		local size = model:GetExtentsSize()
		local center = body.CFrame:ToObjectSpace(model:GetPivot())
		local plane = center * CFrame.new(0, -size.Y * 0.41, 0) * CFrame.Angles(math.pi / 2, 0, 0)
		table.insert(rings, Trio.mount(body, pet.mutation, plane, math.max(size.X, size.Z) * 0.61, false))
		local point = Instance.new("Attachment")
		point.Name = "TeamNode"
		point.Position = plane.Position
		point.Parent = body
		table.insert(objects, point)
		if previous then
			local beam = Instance.new("Beam")
			beam.Name = "Synergy"
			beam.Attachment0 = previous
			beam.Attachment1 = point
			beam.FaceCamera = true
			beam.LightEmission = 0.7
			beam.LightInfluence = 0
			beam.Segments = 14
			local tint = Color3.fromRGB(bonus.rgb[1], bonus.rgb[2], bonus.rgb[3])
			beam.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tint),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, tint),
			})
			beam.Transparency = NumberSequence.new(0.15)
			beam.Enabled = false
			beam.Parent = point
			table.insert(beams, beam)
		end
		previous = point
	end
	return {
		kick = function()
			kicked = os.clock()
		end,
		destroy = function()
			for _, ring in rings do
				ring.destroy()
			end
			for _, v in objects do
				v:Destroy()
			end
		end,
		update = function(on: boolean, t: number)
			local surge = math.exp(-5 * (os.clock() - kicked))
			for _, ring in rings do
				ring.update(on, t, surge)
			end
			for _, badge in badges do
				badge.Enabled = on
			end
			for i, b in beams do
				b.Enabled = on
				if on then
					local wave = math.sin(t * 4 - i * 1.6)
					b.Width0 = 0.19 + 0.094 * wave + 0.2 * surge
					b.Width1 = 0.19 - 0.094 * wave + 0.2 * surge
					b.CurveSize0 = wave * 0.55
					b.CurveSize1 = -wave * 0.55
				end
			end
		end,
	}
end
return Effects
