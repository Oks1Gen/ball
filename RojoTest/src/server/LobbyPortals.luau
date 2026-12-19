--!strict
local ServerStorage = game:GetService("ServerStorage")
local Refs = require(game.ReplicatedStorage.Shared.WorldRefs)

local Portals = {}
local C = Color3.fromRGB
local MINT = C(132, 249, 235)
local WHITE_WATER = C(216, 255, 249)
local WATER_TEXTURE = "rbxassetid://12781828706" -- Flowing water used by the bathyscaphe hatch.
local BUBBLE_TEXTURE = "rbxassetid://14425843511" -- Ocean Depths' transparent ambient bubbles.

local STONE = {
	Platform = C(23, 112, 124),
	Step = C(41, 136, 146),
	PillarFoot = C(54, 152, 162),
	Pillar = C(123, 213, 215),
	Lintel = C(15, 73, 104),
	Crest = C(38, 128, 144),
}

local function sign(portal: Model, title: string)
	local lintel = portal:FindFirstChild("Lintel")
	local caption = lintel and lintel:FindFirstChild("Caption")
	local name = caption and caption:FindFirstChild("Line1")
	local subtitle = caption and caption:FindFirstChild("Line2")
	if name and name:IsA("TextLabel") then
		name.Text = title
		name.TextColor3 = Color3.fromRGB(243, 252, 255)
		name.Position = UDim2.fromScale(0.05, 0.10)
		name.Size = UDim2.fromScale(0.90, 0.80)
	end
	if subtitle and subtitle:IsA("TextLabel") then
		subtitle.Visible = false
	end
end

local function waterFace(veil: BasePart)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "WaterSurface"
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(456, 540)
	gui.LightInfluence = 0.08
	gui.MaxDistance = 150
	gui.Parent = veil

	local membrane = Instance.new("Frame")
	membrane.Name = "DeepWater"
	membrane.AnchorPoint = Vector2.new(0.5, 0.5)
	membrane.Position = UDim2.fromScale(0.5, 0.5)
	membrane.Size = UDim2.fromScale(0.93, 0.99)
	membrane.BorderSizePixel = 0
	membrane.BackgroundColor3 = Color3.new(1, 1, 1)
	membrane.Parent = gui

	local curve = Instance.new("UICorner")
	curve.CornerRadius = UDim.new(0.5, 0)
	curve.Parent = membrane

	local depth = Instance.new("UIGradient")
	depth.Rotation = 90
	depth.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C(24, 173, 186)),
		ColorSequenceKeypoint.new(0.30, C(8, 84, 112)),
		ColorSequenceKeypoint.new(0.69, C(3, 37, 58)),
		ColorSequenceKeypoint.new(1, C(7, 85, 97)),
	})
	depth.Parent = membrane

	local foam = Instance.new("UIStroke")
	foam.Color = WHITE_WATER
	foam.Thickness = 7
	foam.Transparency = 0.04
	foam.Parent = membrane
end

local function waterCurrents(veil: BasePart)
	local anchor = Instance.new("Part")
	anchor.Name = "WaterCurrents"
	anchor.Size = Vector3.one * 0.15
	anchor.CFrame = veil.CFrame * CFrame.new(0, 0, -0.46) * CFrame.Angles(0, 0, math.rad(16))
	anchor.Transparency = 1
	anchor.Anchored, anchor.CastShadow = true, false
	anchor.CanCollide, anchor.CanTouch, anchor.CanQuery = false, false, false
	anchor:SetAttribute("PartRole", "EffectAnchor")
	anchor:SetAttribute("Purpose", "Rotating water ribbons in the Ocean Depths portal")

	for _, side in { -1, 1 } do
		local outer = Instance.new("Attachment")
		outer.Name = "Rim"
		outer.CFrame = CFrame.new(-2.87 * side, 2.45 * side, 0)
			* CFrame.Angles(0, 0, math.rad(if side == 1 then -112 else 68))
		outer.Parent = anchor
		local inner = Instance.new("Attachment")
		inner.Name = "Center"
		inner.CFrame = CFrame.new(0.15 * side, 0.28 * side, 0)
			* CFrame.Angles(0, 0, math.rad(if side == 1 then 37 else 217))
		inner.Parent = anchor
		local ribbon = Instance.new("Beam")
		ribbon.Name = "WaterRibbon"
		ribbon.Attachment0, ribbon.Attachment1 = outer, inner
		ribbon.CurveSize0, ribbon.CurveSize1 = 2.9, 2.45
		ribbon.Width0, ribbon.Width1 = 1.24, 0.08
		ribbon.Segments = 16
		ribbon.FaceCamera = true
		ribbon.Texture = WATER_TEXTURE
		ribbon.TextureMode = Enum.TextureMode.Stretch
		ribbon.TextureSpeed = 1.1
		ribbon.Color = ColorSequence.new(MINT, C(28, 149, 180))
		ribbon.LightEmission = 0.58
		ribbon.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.86),
			NumberSequenceKeypoint.new(0.24, 0.24),
			NumberSequenceKeypoint.new(0.71, 0.42),
			NumberSequenceKeypoint.new(1, 1),
		})
		ribbon.Parent = anchor
	end

	anchor:AddTag("OceanLobbyWaterCurrents")
	anchor.Parent = veil
end

local function makeOcean(portal: Model)
	for _, part in portal:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end
		local color = STONE[part.Name]
		if color then
			part.Color = color
		elseif part.Material == Enum.Material.Neon then
			part.Color = MINT
			part.Transparency = 0.28
		end
	end

	local veil = portal:FindFirstChild("Veil") :: BasePart
	veil.Color = C(4, 56, 73)
	veil.Transparency = 0.18
	veil:SetAttribute("PartRole", "PortalBarrier")
	veil:SetAttribute("Purpose", "Solid boundary behind the water portal and anchor for its visual layers")
	waterFace(veil)
	waterCurrents(veil)

	for _, effect in portal:GetDescendants() do
		if effect:IsA("PointLight") then
			effect.Color = MINT
			effect.Brightness = 0.75
		elseif effect:IsA("ParticleEmitter") then
			-- The clone retains the original ring, pull and rising particle timing and sizes.
			if effect.Name == "PortalRing" then
				effect.Color = ColorSequence.new(C(86, 232, 224))
				effect.Brightness = 0.84
				effect.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.1, 0.60),
					NumberSequenceKeypoint.new(1, 0.75),
				})
			elseif effect.Name == "PortalCore" then
				effect.Color = ColorSequence.new(C(5, 56, 75))
				effect.Transparency = NumberSequence.new(0.94)
			elseif effect.Name == "PortalPull" then
				effect.Color = ColorSequence.new(C(76, 222, 241))
				effect.Brightness = 1.05
				effect.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.36),
					NumberSequenceKeypoint.new(1, 1),
				})
			elseif effect.Name == "PortalMotes" then
				effect.Texture = BUBBLE_TEXTURE
				effect.Color = ColorSequence.new(WHITE_WATER, MINT)
				effect.LightEmission = 0.36
				effect.Brightness = 1.18
				effect.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.3, 0.58, 0.12),
					NumberSequenceKeypoint.new(1, 0),
				})
				effect.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.30),
					NumberSequenceKeypoint.new(0.73, 0.19),
					NumberSequenceKeypoint.new(1, 1),
				})
			end
		end
	end

	sign(portal, "OCEAN DEPTHS")
	portal:SetAttribute("PortalDestination", 2)
	portal:SetAttribute("Purpose", "Entrance from Football City to Ocean Depths")
end

local function landingFrame(ocean: Instance, foundation: BasePart, platform: BasePart): CFrame?
	local lobby = ocean:FindFirstChild("Lobby")
	local geometry = lobby and lobby:FindFirstChild("Geometry")
	if not geometry then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { geometry }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(foundation.Position + Vector3.yAxis * 3, -Vector3.yAxis * 8, params)
	if not hit then
		return nil
	end
	return foundation.CFrame + Vector3.yAxis * (hit.Position.Y + platform.Size.Y * 0.5 - 0.05 - foundation.Position.Y)
end

function Portals.apply(first: Instance, second: Instance?): boolean
	if not second or second:GetAttribute("OceanDepthsPreview") ~= true then
		return false
	end
	local source, hatch = Refs.portal(first), Refs.portal(second)
	if not source or not hatch then
		return false
	end
	if source:GetAttribute("PortalDestination") == 2 and hatch:GetAttribute("PortalDestination") == 3 then
		return true
	end
	local foundation, platform = hatch:FindFirstChild("Foundation"), source:FindFirstChild("Platform")
	local sourceDecor, oceanDecor = source.Parent, hatch.Parent
	if
		not (
			sourceDecor
			and oceanDecor
			and foundation
			and foundation:IsA("BasePart")
			and platform
			and platform:IsA("BasePart")
		) or hatch.Name ~= "BathyscapheHatch"
	then
		return false
	end
	local placement = landingFrame(second, foundation, platform)
	if not placement then
		return false
	end

	local ocean = source:Clone()
	makeOcean(ocean)
	local archive = ServerStorage:FindFirstChild("LobbyPortalArchive")
	if not archive then
		archive = Instance.new("Folder")
		archive.Name = "LobbyPortalArchive"
		archive.Parent = ServerStorage
	end
	for _, model in { source, ocean } do
		local zone = model:FindFirstChild("TravelZone")
		if zone then
			zone:Destroy()
		end
	end
	source:PivotTo(placement * platform.CFrame:ToObjectSpace(source:GetPivot()))
	sign(source, "ORBITAL STATION")
	source:SetAttribute("PortalDestination", 3)
	source:SetAttribute("Purpose", "Entrance from Ocean Depths to Orbital Station")
	hatch.Parent = archive
	source.Parent = oceanDecor
	ocean.Parent = sourceDecor
	return true
end

return Portals
