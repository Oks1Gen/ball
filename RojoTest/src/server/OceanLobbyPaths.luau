--!strict
local OceanLobbyPaths = {}

local PEARL = Color3.fromHex("ECEAE6")
local PEARL_SHADE = Color3.fromHex("D2DAE2")
local RIM = Color3.fromHex("2B578A")
local ARROW = Color3.fromHex("3B98B3")
local SHELL_OUTLINE = Color3.fromHex("8190B5")
local SHELL_RIB = Color3.fromHex("8B9BBD")
local CURB_INLAY = Color3.fromHex("AED6E4")
local STUDS_PER_SQUARE = 4

-- One stud per pixel. The 4×4 paving squares still determine the background colors.
local shell = {
	"................",
	"................",
	".....######.....",
	"...##......##...",
	"..#....++....#..",
	".#..+..++..+..#.",
	".#..+..++..+..#.",
	".#...+.++.+...#.",
	"..#..+.++.+..#..",
	"...#.+.++.+.#...",
	"....#..++..#....",
	".....#+..+#.....",
	"......####......",
	".....######.....",
	"................",
	"................",
}

local function tileColor(row: string, column: number, background: Color3): Color3
	local pixel = row:sub(column, column)
	if pixel == "#" then
		return SHELL_OUTLINE
	elseif pixel == "+" then
		return SHELL_RIB
	end
	return background
end

local function canDivide(part: Part): boolean
	return part.Anchored
		and not part.CanCollide
		and not part.CanTouch
		and not part.CanQuery
		and part.MaterialVariant ~= ""
		and #part:GetChildren() == 0
end

local function patch(source: Part, name: string, color: Color3, size: Vector2, center: Vector2, useSource: boolean)
	local part = if useSource then source else source:Clone()
	part.Name = name
	part:SetAttribute("CheckerCell", nil)
	part:SetAttribute("GridX", nil)
	part:SetAttribute("GridZ", nil)
	part.Size = Vector3.new(size.X, source.Size.Y, size.Y)
	part.CFrame = source.CFrame * CFrame.new(center.X, 0, center.Y)
	part.Color = color
	part.Parent = source.Parent
end

local function tileShell(part: Part, origin: CFrame, pitch: number)
	if not canDivide(part) then
		return
	end
	local center = origin:PointToObjectSpace(part.Position)
	local width = math.round(part.Size.X / pitch)
	local depth = math.round(part.Size.Z / pitch)
	local firstColumn = math.round((center.X - part.Size.X / 2) / pitch) + 1
	local firstRow = math.round((center.Z - part.Size.Z / 2) / pitch) + 1
	if firstColumn < 1 or firstRow < 1 or firstColumn + width - 1 > #shell[1] or firstRow + depth - 1 > #shell then
		return
	end

	local gridX = math.floor((firstColumn - 1) / STUDS_PER_SQUARE)
	local gridZ = math.floor((firstRow - 1) / STUDS_PER_SQUARE)
	local background = if (gridX + gridZ) % 2 == 0 then PEARL_SHADE else PEARL
	local firstColor = tileColor(shell[firstRow], firstColumn, background)
	local uniform = true
	for z = 0, depth - 1 do
		for x = 0, width - 1 do
			if tileColor(shell[firstRow + z], firstColumn + x, background) ~= firstColor then
				uniform = false
				break
			end
		end
	end
	if uniform then
		part.Color = firstColor
		return
	end

	-- Existing mosaic strips and whole paving squares share the same lattice.
	-- Only visual surfaces are split, with each strip retaining its original height.
	for z = 0, depth - 1 do
		local row = shell[firstRow + z]
		local x = 0
		while x < width do
			local color = tileColor(row, firstColumn + x, background)
			local stop = x + 1
			while stop < width and tileColor(row, firstColumn + stop, background) == color do
				stop += 1
			end
			patch(
				part,
				"MosaicTile",
				color,
				Vector2.new((stop - x) * pitch, pitch),
				Vector2.new((x + stop - width) * pitch / 2, (z + 0.5 - depth / 2) * pitch),
				stop == width and z == depth - 1
			)
			x = stop
		end
	end
end

local function paintHub(hub: Model)
	local pitch: number? = nil
	local parts = hub:GetChildren()
	for _, part in parts do
		if part:IsA("Part") and part:GetAttribute("CheckerCell") == true then
			pitch = part.Size.X / STUDS_PER_SQUARE
			break
		end
	end
	if not pitch then
		return
	end
	local origin = hub:GetPivot()
	for _, part in parts do
		if part:IsA("Part") and (part.Name == "PavingSurface" or part.Name == "MosaicTile") then
			tileShell(part, origin, pitch)
		end
	end
end

local function inlayCurb(curb: Part)
	local pitch = curb.Size.Z
	local studs = math.round(curb.Size.X / pitch)
	if (studs ~= 3 and studs ~= 4) or math.abs(curb.Size.X - studs * pitch) > 0.001 or not canDivide(curb) then
		return
	end
	patch(curb, "CurbInlay", CURB_INLAY, Vector2.new((studs - 2) * pitch, pitch), Vector2.zero, false)
	for _, side in { -1, 1 } do
		patch(
			curb,
			"PathCurb",
			RIM,
			Vector2.new(pitch, pitch),
			Vector2.new(side * (curb.Size.X - pitch) / 2, 0),
			side == 1
		)
	end
end

function OceanLobbyPaths.apply(world: Instance)
	if world.Name ~= "World2" then
		return
	end
	local lobby = world:FindFirstChild("Lobby")
	local paths = lobby and lobby:FindFirstChild("Paths")
	if not paths then
		return
	end

	for _, path in paths:GetChildren() do
		if path:GetAttribute("HubPath") == true then
			for _, part in path:GetChildren() do
				if not part:IsA("Part") then
					continue
				end
				if part.Name == "PathCurb" then
					part.Color = RIM
					if path.Name == "Hub" then
						inlayCurb(part)
					end
				elseif part.Name == "CurbInlay" then
					part.Color = CURB_INLAY
				elseif part.Name == "PavingSurface" then
					local x, z = part:GetAttribute("GridX"), part:GetAttribute("GridZ")
					if typeof(x) == "number" and typeof(z) == "number" then
						part.Color = if (x + z) % 2 == 0 then PEARL_SHADE else PEARL
					else
						part.Color = PEARL
					end
				end
			end
		end
	end
	local hub = paths:FindFirstChild("Hub")
	if hub and hub:IsA("Model") then
		paintHub(hub)
	end
	local arrows = paths:FindFirstChild("KickPathArrows")
	if arrows then
		for _, ink in arrows:GetDescendants() do
			if ink:IsA("WedgePart") and ink.Name == "Ink" then
				ink.Color = ARROW
			end
		end
	end
end

return OceanLobbyPaths
