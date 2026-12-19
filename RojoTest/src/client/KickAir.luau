--!strict
local Shapes = require(script.Parent.BallEffectShapes)
local Sequence = require(game.ReplicatedStorage.Shared.Core.KickSequence)

local Air = {}
local PALE = Color3.fromRGB(247, 252, 255)
local WARM = Color3.fromRGB(255, 231, 167)
local BLUE = Color3.fromRGB(39, 122, 202)
local CYAN = Color3.fromRGB(99, 226, 255)
local UP = Vector3.yAxis
local fades = {}
for level = 0, 16 do
	local opacity = level / 16
	fades[level + 1] = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.22, 1 - opacity),
		NumberSequenceKeypoint.new(0.65, 1 - opacity * 0.82),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function ribbon(host: BasePart, tint: Color3, emission: number?)
	local a = Instance.new("Attachment")
	a.Parent = host
	local b = Instance.new("Attachment")
	b.Parent = host
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a, b
	beam.FaceCamera = true
	beam.Segments = 7
	beam.LightEmission = emission or 0.85
	beam.Color = ColorSequence.new(tint)
	beam.Enabled = false
	beam.Parent = a
	return { a = a, b = b, beam = beam, opacity = -1 }
end

local function place(layer: any, start: Vector3, finish: Vector3, width: number, opacity: number, curve: number)
	local axis = (finish - start).Unit
	local tangent = (axis + UP * 0.36).Unit
	local entryUp = if math.abs(tangent.Y) > 0.90 then Vector3.zAxis else UP
	local exitUp = if math.abs(axis.Y) > 0.90 then Vector3.zAxis else UP
	layer.a.CFrame = CFrame.fromMatrix(start, tangent, (entryUp - tangent * tangent:Dot(entryUp)).Unit)
	layer.b.CFrame = CFrame.fromMatrix(finish, axis, (exitUp - axis * axis:Dot(exitUp)).Unit)
	local beam: Beam = layer.beam
	beam.Width0, beam.Width1 = width * 0.30, width
	beam.CurveSize0, beam.CurveSize1 = curve, curve * 0.55
	local index = math.clamp(math.round(opacity * 16), 0, 16)
	if index ~= layer.opacity then
		layer.opacity = index
		beam.Transparency = fades[index + 1]
	end
	beam.Enabled = true
end

function Air.foot(character: Model): BasePart?
	local foot = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")
	return if foot and foot:IsA("BasePart") then foot else nil
end

function Air.mount()
	local host = Shapes.part(workspace, "KickAir", PALE)
	host.Transparency = 1
	host.Size = Vector3.one * 0.06
	local light = Instance.new("PointLight")
	light.Color = WARM
	light.Range = 5.25
	light.Brightness = 0
	light.Enabled = false
	light.Parent = host
	local charge, impact, sparks = table.create(5), table.create(9), table.create(8)
	for i = 1, 5 do
		charge[i] = ribbon(host, WARM)
	end
	for i = 1, 9 do
		impact[i] = ribbon(host, PALE)
	end
	for i = 1, 8 do
		sparks[i] = ribbon(host, if i % 3 == 0 then PALE else BLUE, 0.24)
	end
	local mode = ""
	local function stop()
		if mode == "" then
			return
		end
		for _, layer in charge do
			layer.beam.Enabled = false
		end
		for _, layer in impact do
			layer.beam.Enabled = false
		end
		for _, layer in sparks do
			layer.beam.Enabled = false
		end
		light.Enabled = false
		mode = ""
	end
	return {
		stop = stop,
		destroy = function()
			host:Destroy()
		end,
		charge = function(position: Vector3, forward: Vector3, age: number, level: number)
			if mode ~= "charge" then
				stop()
				mode = "charge"
				light.Color = WARM
				light.Enabled = true
			end
			host.CFrame = CFrame.new(position)
			light.Brightness = level * 2
			local right = forward:Cross(UP)
			local radius = 1.72 - level * 0.35
			for index, layer in charge do
				local angle = age * (2.6 + level * 1.8) + index * math.pi * 2 / #charge
				local start = right * (math.cos(angle - 1.1) * radius)
					+ forward * (math.sin(angle - 1.1) * radius)
					+ UP * (-0.26 + math.sin(angle * 1.6) * 0.2)
				local finish = right * (math.cos(angle) * radius)
					+ forward * (math.sin(angle) * radius)
					+ UP * (0.33 + math.sin(angle * 1.6) * 0.2)
				place(layer, start, finish, 0.10 + level * 0.09, level * 0.78, 0.64)
			end
		end,
		footCharge = function(foot: BasePart, age: number, level: number)
			if mode ~= "foot" then
				stop()
				mode = "foot"
				light.Color = CYAN
				light.Enabled = true
			end
			host.CFrame = foot.CFrame
			light.Brightness = level * 1.7
			local radius = 0.38 + level * 0.32
			for index, layer in sparks do
				local angle = age * (5.5 + 3.2 * level) + index * math.pi / 4
				local axis = Vector3.new(math.cos(angle), 0, math.sin(angle))
				local tangent = Vector3.new(-math.sin(angle), 0.44, math.cos(angle))
				local rise = (index - 1) * 0.105 - 0.16
				local start = axis * radius + UP * rise
				local finish = start + tangent * (0.29 + level * 0.27)
				place(layer, start, finish, 0.07 + 0.16 * level, 0.24 + 0.64 * level, 0.22)
			end
		end,
		impact = function(position: Vector3, forward: Vector3, age: number, power: number, super: boolean?)
			if age >= 0.38 then
				stop()
				return
			end
			if mode ~= "impact" then
				stop()
				mode = "impact"
				for i, layer in impact do
					layer.beam.Color = ColorSequence.new(if super and i % 3 ~= 0 then CYAN else PALE)
				end
			end
			host.CFrame = CFrame.new(position)
			local right = forward:Cross(UP)
			local t = math.clamp(age / 0.38, 0, 1)
			local wave = Sequence.ease(t)
			local strength = (0.75 + 0.55 * math.clamp(power, 0, 1)) * (if super then 1.45 else 1)
			for index, layer in impact do
				local angle = (index - 1) * math.pi * 2 / #impact + 0.14
				local radial = right * math.cos(angle) + UP * (math.sin(angle) * 0.46)
				local axis = (forward * (1.0 + (index % 3) * 0.3) + radial * 0.83).Unit
				local start = -forward * 0.32 + radial * (0.16 + wave * 0.77) + axis * (0.1 + wave * 3.2)
				local finish = start + axis * ((1.35 + (index % 4) * 0.3 + math.sin(t * math.pi)) * strength)
				place(layer, start, finish, strength * 0.15 * (1 - 0.53 * t), (1 - t) ^ 0.62, 0.56)
			end
		end,
		speed = function(position: Vector3, direction: Vector3, age: number, remaining: number)
			if mode ~= "speed" then
				stop()
				mode = "speed"
			end
			host.CFrame = CFrame.new(position)
			local right = direction:Cross(UP)
			local fade = Sequence.ease(remaining / 0.18)
			for index, layer in sparks do
				local travel = (age * 3.6 + index * 0.17) % 1
				local angle = index * 2.4 + age * 1.3
				local start = right * (math.cos(angle) * (0.76 + 0.56 * travel))
					+ UP * (math.sin(angle) * (0.46 + 0.53 * travel))
					- direction * (0.2 + travel * 10.5)
				local finish = start - direction * (2.2 + 3.8 * travel)
				place(layer, start, finish, 0.06, math.sin(travel * math.pi) * fade * 0.82, 0)
			end
		end,
		catch = function(position: Vector3, forward: Vector3, age: number)
			if age < 0 or age >= 0.19 then
				stop()
				return
			end
			if mode ~= "catch" then
				stop()
				mode = "catch"
			end
			host.CFrame = CFrame.new(position)
			local right = forward:Cross(UP)
			local t = age / 0.19
			for index, layer in sparks do
				local angle = index * math.pi / 4
				local axis = right * math.cos(angle) + UP * math.sin(angle)
				local start = axis * (0.53 + 0.74 * t)
				place(layer, start, start + axis * 0.30, 0.1, (1 - t) * 0.8, 0)
			end
		end,
	}
end

return Air
