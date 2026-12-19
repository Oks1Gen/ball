--!strict
-- Shore props use the same 1.2-stud grid as the Ocean Depths pitch cladding.
local HDStuds = require(script.Parent.HDStuds)

local Models = {}
local GRID = 1.2
local C = Color3.fromHex
local limestone = C("357DAA")
local blue = C("4E9ABB")
local sand = C("E4BC7F")
local bone = C("F6DFAB")
local pink = C("E65F9D")
local seafoam = C("64D8C5")
local brass = C("D29A47")
local basalt = C("344866")
local violet = C("AB83DB")

local function brick(
	m: Model,
	name: string,
	x: number,
	y: number,
	z: number,
	w: number,
	h: number,
	d: number,
	color: Color3
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Material = Enum.Material.SmoothPlastic
	part.Size = Vector3.new(w, h, d) * GRID
	part.CFrame = CFrame.new(Vector3.new(x, y + h / 2, z) * GRID)
	part.Color = color
	HDStuds.apply(part, 4.8)
	part.Parent = m
	return part
end

local function light(part: BasePart, color: Color3, range: number)
	local glow = Instance.new("PointLight")
	glow.Color = color
	glow.Brightness = 0.75
	glow.Range = range
	glow.Parent = part
end

local function branch(m: Model, x: number, y: number, z: number, h: number, color: Color3)
	brick(m, "CoralStem", x, y, z, 1, h, 1, color)
	for _, side in { -1, 1 } do
		local forkY = y + h - (if side == -1 then 2 else 3)
		brick(m, "CoralFork", x + side, forkY, z, 1, 1, 1, color)
		brick(m, "CoralTip", x + side * 2, forkY, z, 1, 2, 1, color:Lerp(Color3.new(1, 1, 1), 0.2))
	end
end

local function crystal(m: Model, x: number, y: number, z: number, h: number, color: Color3)
	brick(m, "CrystalColumn", x, y, z, 2, h, 2, color)
	brick(m, "CrystalTip", x, y + h, z, 1, 1, 1, color:Lerp(Color3.new(1, 1, 1), 0.32))
end

local function shell(m: Model, x: number, y: number, z: number, size: number)
	brick(m, "LowerValve", x, y, z, size - 2, 1, size, bone)
	for _, side in { -1, 1 } do
		brick(m, "FlaredLip", x + side * (size - 1) / 2, y, z - 0.5, 1, 1, size - 2, bone)
	end
	brick(m, "Hinge", x, y + 1, z + size / 2 - 1, size - 2, 2, 2, sand)
	for i = 0, 2 do
		brick(m, "UpperValve", x, y + 3 + i, z + size / 2 - 1 - i, size - math.abs(1 - i) * 2, 1, 2, bone)
	end
	brick(m, "Pearl", x, y + 1, z - 1, 2, 2, 2, C("FEF6F2"))
end

local function cargo(m: Model, x: number, y: number, z: number, color: Color3)
	brick(m, "CrateBody", x, y, z, 4, 3, 4, color)
	for _, side in { -1, 1 } do
		brick(m, "EdgeBand", x + side, y + 3, z, 1, 1, 4, sand)
		brick(m, "EndBand", x + side, y, z - 2.5, 1, 3, 1, sand)
	end
end

type Recipe = (Model) -> ()
local recipes: { [string]: Recipe } = {
	CoralNursery = function(m)
		brick(m, "ReefFoot", 0, 0, 0, 9, 1, 16, limestone)
		brick(m, "HighShelf", 0, 1, 3, 7, 2, 9, blue)
		branch(m, 0, 3, 4, 8, pink)
		branch(m, -1, 1, -4, 5, C("FF925D"))
		branch(m, 1, 3, 0, 4, seafoam)
		crystal(m, 2, 1, -6, 2, C("F3B945"))
	end,
	ShellTerrace = function(m)
		brick(m, "LimestoneBase", 0, 0, 0, 9, 1, 18, blue)
		brick(m, "SandLedge", 0, 1, 3, 7, 2, 10, sand)
		shell(m, 0, 3, 3, 7)
		branch(m, 0, 1, -5, 5, pink)
		crystal(m, -2, 1, -7, 2, seafoam)
	end,
	AmberGrove = function(m)
		brick(m, "GroveFoot", 0, 0, 0, 12, 1, 18, limestone)
		brick(m, "RaisedRootBed", 0, 1, 2, 9, 2, 11, sand)
		for i, z in { -6, 0, 5 } do
			local x = (i % 2) * 2 - 1
			local y = if i == 1 then 1 else 3
			local height = ({ 7, 13, 10 })[i]
			brick(m, "KelpStem", x, y, z, 1, height, 1, C("8D913B"))
			for leaf = 1, math.floor((height - 1) / 2) do
				local side = if leaf % 2 == 0 then 1 else -1
				local leafColor = if leaf % 2 == 0 then brass else C("B9AC43")
				brick(m, "KelpBlade", x + side * 2, y + leaf * 2, z, 3, 1, 2, leafColor)
				brick(m, "KelpCurl", x + side * 3, y + leaf * 2 + 1, z, 1, 1, 1, leafColor)
			end
		end
	end,
	KelpArch = function(m)
		brick(m, "ReefFoot", 0, 0, 0, 14, 1, 18, limestone)
		for _, side in { -1, 1 } do
			brick(m, "Buttress", 0, 1, side * 6, 8, 4, 5, blue)
			brick(m, "ArchShoulder", 0, 5, side * 4.5, 6, 3, 6, limestone)
			branch(m, -2, 5, side * 7, 4, C("C4AF59"))
		end
		brick(m, "ArchCrown", 0, 8, 0, 5, 2, 12, blue)
		crystal(m, 1, 10, 1, 2, seafoam)
	end,
	ExposedHull = function(m)
		local wood = C("865A49")
		brick(m, "SandBed", 0, 0, 0, 19, 1, 34, sand)
		brick(m, "Keel", 0, 1, 0, 5, 2, 30, wood)
		for _, z in { -12, -7, -2, 3, 8, 13 } do
			for _, side in { -1, 1 } do
				brick(m, "HullRibFoot", side * 3.5, 2, z, 3, 2, 2, wood)
				brick(m, "HullRib", side * 5.5, 3, z, 2, 4 + (z + 12) % 3, 2, C("B77651"))
			end
		end
		brick(m, "RemainingStrake", 6, 3, 1, 2, 2, 21, wood)
		brick(m, "BrokenDeck", 0, 3, -9, 8, 1, 6, C("AF7954"))
		cargo(m, 0, 4, -9, wood)
		branch(m, -6, 1, 14, 5, pink)
	end,
	SalvageLoads = function(m)
		brick(m, "SandPocket", 0, 0, 0, 11, 1, 17, sand)
		cargo(m, -2, 1, -4, C("815543"))
		cargo(m, 2, 1, 3, C("476D78"))
		cargo(m, 2, 5, 3, C("A77452"))
		brick(m, "BrokenPlank", -2, 1, 3, 2, 1, 7, C("714E3F"))
		branch(m, 0, 1, 6, 4, C("D58665"))
	end,
	MosaicCourt = function(m)
		brick(m, "CourtFoot", 0, 0, 0, 15, 1, 24, sand)
		for i = -3, 3 do
			brick(m, "MosaicTile", 0, 1, i * 2, 6, 1, 2, if i % 2 == 0 then seafoam else blue)
		end
		for _, z in { -8, 8 } do
			brick(m, "ColumnFoot", 4, 1, z, 4, 1, 4, bone)
			brick(m, "ColumnShaft", 4, 2, z, 2, if z < 0 then 7 else 4, 2, bone)
			brick(m, "ColumnCapital", 4, if z < 0 then 9 else 6, z, 4, 1, 4, seafoam)
		end
		brick(m, "BrokenLintel", 4, 10, -8, 3, 1, 6, bone)
		brick(m, "FallenMasonry", -4, 1, 7, 3, 2, 3, bone)
	end,
	StoneGuardian = function(m)
		brick(m, "SandstoneFoot", 0, 0, 0, 10, 1, 16, sand)
		brick(m, "Pedestal", 0, 1, 0, 8, 2, 9, bone)
		brick(m, "GuardianBody", 0, 3, 0, 4, 6, 5, C("D4BE92"))
		brick(m, "GuardianHead", 0, 9, 0, 4, 3, 4, bone)
		brick(m, "Crown", 0, 12, 0, 5, 1, 5, seafoam)
		for _, side in { -1, 1 } do
			brick(m, "Shoulder", side * 2.5, 5, 0, 1, 3, 3, C("D4BE92"))
			brick(m, "InsetEye", side, 10, -2.5, 1, 1, 1, C("42B7B9"))
		end
		brick(m, "VotiveBlock", 0, 1, -6, 3, 2, 2, seafoam)
	end,
	JellyGrotto = function(m)
		brick(m, "SapphireFoot", 0, 0, 0, 15, 1, 22, basalt)
		brick(m, "InteriorShelf", 3, 1, 0, 6, 2, 16, C("4062A0"))
		for _, z in { -8, 8 } do
			brick(m, "GrottoWall", 3, 3, z, 6, 5, 4, C("486DAF"))
		end
		brick(m, "GrottoLintel", 3, 8, 0, 6, 2, 20, basalt)
		brick(m, "UpperLedge", 4, 10, 2, 4, 1, 12, C("527BB2"))
		for _, z in { -5, 2, 6 } do
			local stem = if z == 2 then 3 else 2
			brick(m, "ColonyStalk", 1, 3, z, 1, stem, 1, violet)
			local cap = brick(m, "ColonyCap", 1, 3 + stem, z, 3, 1, 3, pink)
			if z == 2 then
				light(cap, pink, 15)
			end
		end
		crystal(m, 4, 11, 2, 3, seafoam)
	end,
	SapphireLamps = function(m)
		brick(m, "MineralFoot", 0, 0, 0, 10, 1, 16, basalt)
		brick(m, "MineralStep", 1, 1, 3, 7, 2, 9, C("4B68A9"))
		crystal(m, 1, 3, 4, 5, violet)
		crystal(m, -1, 3, 1, 3, seafoam)
		crystal(m, 0, 1, -5, 4, pink)
		crystal(m, 2, 1, -3, 2, C("EDBE73"))
	end,
	BasaltNeedles = function(m)
		brick(m, "BasaltFoot", 0, 0, 0, 15, 1, 21, basalt)
		brick(m, "BasaltStep", 1, 1, 2, 11, 2, 14, C("405471"))
		for i, z in { -3, 3, 7 } do
			local height = ({ 6, 11, 8 })[i]
			local x = if i == 2 then 2 else 0
			for _, side in { -1, 1 } do
				brick(m, "VentWall", x + side * 1.5, 3, z, 1, height, 4, basalt)
				brick(m, "VentCorner", x, 3, z + side * 1.5, 2, height, 1, basalt)
				brick(m, "MineralLip", x + side * 1.5, 3 + height, z, 1, 1, 4, bone)
			end
		end
		crystal(m, -4, 1, -8, 3, C("E9B453"))
		crystal(m, 2, 1, -8, 2, brass)
	end,
	TubewormBeds = function(m)
		brick(m, "VentFoot", 0, 0, 0, 10, 1, 16, basalt)
		brick(m, "InnerBed", 1, 1, 3, 8, 1, 9, C("495774"))
		for i, point in { { -2, -5 }, { 0, -5 }, { -1, -3 }, { 0, 2 }, { 2, 5 }, { 1, 4 } } do
			local x, z = table.unpack(point)
			local y = if z < 0 then 1 else 2
			local h = 2 + i % 3
			brick(m, "TubewormTube", x, y, z, 1, h, 1, bone)
			brick(m, "TubewormCrown", x, y + h, z, 1, 1, 1, C("F27868"))
		end
		crystal(m, -3, 1, 5, 2, brass)
	end,
	AmmoniteStrata = function(m)
		brick(m, "FossilFoot", 0, 0, 0, 14, 1, 23, basalt)
		brick(m, "LowerStratum", 0, 1, 0, 11, 2, 21, C("435878"))
		brick(m, "FossilWall", 1, 3, 1, 7, 9, 17, basalt)
		brick(m, "CrownStratum", 2, 12, 2, 6, 2, 12, C("4D5980"))
		for _, run in
			{ { 4, 2, 8, 1 }, { 10, 3, 8, 1 }, { 5, 5, 1, 6 }, { 9, 4, 1, 5 }, { 7, 2, 4, 1 }, { 7, 1, 1, 2 } }
		do
			local y, z, depth, height = table.unpack(run)
			brick(m, "AmmoniteRidge", -2.5, y, z, 1, height, depth, bone)
		end
		crystal(m, 1, 14, 3, 2, violet)
	end,
	AbyssalOutcrop = function(m)
		brick(m, "SeafloorFoot", 0, 0, 0, 11, 1, 18, basalt)
		brick(m, "RidgeShelf", 1, 1, 4, 8, 3, 8, C("394E73"))
		brick(m, "RidgeCap", 2, 4, 5, 5, 3, 5, C("495781"))
		crystal(m, 2, 7, 5, 2, C("72A9E6"))
		crystal(m, -2, 1, -6, 3, violet)
		local trace = brick(m, "MineralTrace", -3, 1, -1, 2, 1, 5, C("6295C9"))
		light(trace, C("76AEE9"), 11)
	end,
	PearlShelf = function(m)
		brick(m, "LimestoneFoot", 0, 0, 0, 15, 1, 16, blue)
		brick(m, "CalciteShelf", 0, 1, 2, 12, 2, 11, C("B5D7D3"))
		shell(m, 0, 3, 2, 9)
		shell(m, 3, 1, -5.5, 5)
		crystal(m, -4, 3, 5, 3, seafoam)
	end,
	MintGeode = function(m)
		brick(m, "GeodeFoot", 0, 0, 0, 14, 1, 20, limestone)
		brick(m, "GeodeWall", 3, 1, 2, 6, 7, 13, blue)
		brick(m, "LimestoneVein", 3, 8, 2, 6, 1, 13, bone)
		crystal(m, 3, 9, 4, 5, seafoam)
		crystal(m, 4, 9, -1, 3, C("A2DECE"))
		crystal(m, -2, 1, -5, 4, seafoam)
		light(brick(m, "GeodeCore", -1, 1, 2, 3, 2, 3, C("B6ECE0")), seafoam, 14)
	end,
}

function Models.build(name: string): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = CFrame.identity
	recipes[name](model)
	return model
end

function Models.accent(index: number, plannedGroup: string): Model
	local model = Instance.new("Model")
	local names = {
		"TidePool",
		"YoungKelp",
		"BrokenCargo",
		"VotiveStones",
		"JellyLedge",
		"TubewormPatch",
		"AbyssalVein",
		"PearlPocket",
	}
	model.Name = names[index]
	model.WorldPivot = CFrame.identity
	brick(model, "ShelfFoot", 0, 0, 0, 6, 1, 8, if index <= 4 then blue else basalt)
	if index == 1 then
		if plannedGroup == "ShellTerrace" then
			shell(model, 0, 1, 0, 5)
		else
			branch(model, 0, 1, 1, 5, pink)
			crystal(model, 1, 1, -2, 3, seafoam)
		end
	elseif index == 2 then
		branch(model, 0, 1, 1, 6, brass)
		brick(model, "KelpBase", 0, 1, -2, 2, 3, 1, C("9EA84E"))
	elseif index == 3 then
		cargo(model, 0, 1, 1, C("986854"))
		brick(model, "BrokenPlank", 0, 1, -2, 4, 1, 2, C("764D40"))
	elseif index == 4 then
		brick(model, "VotiveBase", 0, 1, 1, 4, 1, 4, sand)
		brick(model, "StonePost", 0, 2, 1, 2, 4, 2, bone)
		brick(model, "Inset", 0, 4, -0.5, 2, 1, 1, seafoam)
	elseif index == 5 then
		crystal(model, 0, 1, 2, 4, violet)
		crystal(model, 1, 1, -1, 2, pink)
	elseif index == 6 then
		for _, z in { -2, 0, 2 } do
			local h = if z == 0 then 4 else 2
			brick(model, "TubewormTube", 0, 1, z, 1, h, 1, bone)
			brick(model, "TubewormCrown", 0, h + 1, z, 1, 1, 1, C("F27868"))
		end
	elseif index == 7 then
		brick(model, "Stratum", 0, 1, 1, 5, 2, 5, limestone)
		crystal(model, -1, 3, 1, 3, violet)
	else
		shell(model, 0, 1, 1, 5)
		crystal(model, 1, 1, -2, 3, seafoam)
	end
	return model
end

function Models.beacon(color: Color3): Model
	local model = Instance.new("Model")
	model.Name = "ShoreBeacon"
	model.WorldPivot = CFrame.identity
	brick(model, "Mount", 0, 0, 0, 3, 1, 3, limestone)
	brick(model, "Post", 0, 1, 0, 1, 3, 1, basalt)
	local lens = brick(model, "Lens", 0, 4, 0, 2, 1, 2, color:Lerp(Color3.new(1, 1, 1), 0.42))
	brick(model, "Cap", 0, 5, 0, 2, 1, 2, basalt)
	light(lens, color, 10)
	return model
end

return Models
