--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local dress = require(script.Parent.PetMutationSkin)
-- All changes are local to the visual clone. The source meshes and their
-- baked face textures don't need to be readable by EditableMesh.
local Skins = {}
local white = Color3.new(1, 1, 1)
local colors: { [string]: Color3 } = {
	Golden = P.Gold,
	Diamond = P.Blue,
	Rainbow = P.Pink,
}
local mutations: { [string]: Color3 } = {
	Wind = P.Foam,
	Frost = P.Ice,
	Flame = P.Orange,
	Storm = P.Lilac,
	Cosmic = P.Honey,
}

local function bands(values: { Color3 }): ColorSequence
	local points = {}
	for i, color in values do
		table.insert(points, ColorSequenceKeypoint.new((i - 1) / (#values - 1), color))
	end
	return ColorSequence.new(points)
end
Skins.spectrum = bands({
	P.Red,
	P.Orange,
	P.Honey,
	P.Mint,
	P.Cyan,
	P.Lilac,
	P.Pink,
})
local gradients: { [string]: ColorSequence } = {
	Golden = bands({
		P.Tangerine,
		P.Gold,
		P.Cream,
		P.Amber,
		P.Orange,
		P.Honey,
	}),
	Diamond = bands({
		P.Indigo,
		P.Blue,
		P.Cyan,
		P.Ice,
		P.Azure,
		P.Violet,
	}),
	Rainbow = Skins.spectrum,
}

function Skins.body(model: Model): BasePart?
	local body = model:FindFirstChild("Body", true) or model:FindFirstChild("SunforgePhoenix", true)
	return if body and body:IsA("BasePart") then body else model:FindFirstChildWhichIsA("BasePart", true)
end

function Skins.color(form: string, time: number?): Color3?
	if form == "Rainbow" and time then
		return Color3.fromHSV((time * 0.19 + 0.87) % 1, 0.87, 1)
	end
	return colors[form]
end

-- ViewportFrames don't render Highlight or particles. A translucent copy of
-- just the body lays colour over dark albedo instead of multiplying it away.
local function glaze(body: MeshPart, color: Color3)
	local coat = body:Clone()
	coat:ClearAllChildren()
	coat.Name = "FormGlaze"
	coat.TextureID = ""
	coat.Color = color
	coat.Material = Enum.Material.SmoothPlastic
	coat.Reflectance = 0
	coat.Transparency = 0.63
	coat.CastShadow = false
	coat.Size = body.Size * 1.004
	coat.Parent = body.Parent
end

function Skins.apply(model: Model, pet: any, portrait: boolean)
	local form = pet.form
	local color = colors[form]
	local mutation = mutations[pet.mutation]
	local body = Skins.body(model)
	if color and body and not mutation then
		local tone = if portrait and form == "Rainbow" then white else color
		body.Material = if form == "Golden" then Enum.Material.Metal else Enum.Material.SmoothPlastic
		body.Reflectance = if form == "Diamond" then 0.19 else 0.09
		body.Color = tone:Lerp(white, if portrait then 0.45 else 0.22)
		if form == "Diamond" then
			body.Color = P.Azure
		end
		if portrait and body:IsA("MeshPart") then
			glaze(body, if form == "Golden" then P.Honey else tone)
		end
		-- Simple fallback pets are assembled from separate coloured parts.
		if not body:IsA("MeshPart") then
			for _, p in model:GetChildren() do
				if p:IsA("BasePart") and (p.Name == "Ear" or p.Name == "Wing" or p.Name == "Foot") then
					p.Color = tone
				end
			end
		end
	end
	if body and (color or mutation) then
		dress(model, body, pet, color, portrait)
	end
	if not portrait and (color or mutation) then
		-- A single Highlight avoids depth conflicts on a mutated form.
		local rim = Instance.new("Highlight")
		rim.Name = if color then "FormOutline" else "MutationOutline"
		rim.DepthMode = Enum.HighlightDepthMode.Occluded
		rim.FillColor = color or mutation
		rim.OutlineColor = mutation or rim.FillColor
		rim.FillTransparency = if color then 0.68 else 0.92
		rim.OutlineTransparency = if color then 0 else 0.15
		rim.Parent = model
	end
end

function Skins.portrait(view: ViewportFrame, form: string): UIGradient?
	local sequence = gradients[form]
	if not sequence then
		return nil
	end
	local gradient = Instance.new("UIGradient")
	gradient.Name = "FormSheen"
	gradient.Color = sequence
	gradient.Rotation = if form == "Rainbow" then 67 else 32
	gradient.Parent = view
	return gradient
end
return Skins
