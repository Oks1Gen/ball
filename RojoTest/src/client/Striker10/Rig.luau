--!nonstrict
-- Decoded for the local kicker only. The shared packet contains data, never code.
local Shared = game.ReplicatedStorage.Shared
local V, CF = Vector3.new, CFrame.new
local function add(kind, parent, values)
	local obj = Instance.new(kind)
	for k, v in values do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end
-- Rigid segments extracted from the supplied Striker10_R15.blend.
-- Streams are little-endian. Each of the 582 samples contains 15 rigid body
-- transforms, head and boot pivots, camera, ball, vertical FOV and contact gap.
local function unpackStream(name)
	local enc = game:GetService("EncodingService")
	local pieces = {}
	for _, v in Shared.Striker10Data:GetChildren() do
		if v:IsA("StringValue") and v.Name:sub(1, #name) == name then
			pieces[tonumber(v.Name:sub(#name + 1))] = v.Value
		end
	end
	assert(#pieces > 0, "Missing Striker10 stream " .. name)
	return enc:DecompressBuffer(
		enc:Base64Decode(buffer.fromstring(table.concat(pieces))),
		Enum.CompressionAlgorithm.Zstd
	)
end
-- Project the supplied 1450 x 1438 portrait around the rounded front of the head.
-- Limit the angular extent so that the background cannot bleed onto the temples.
local function headUV(p, tex)
	if tex.Y > 0.96 then
		return Vector2.new(tex.X, 19 / 1024)
	end
	local x, y, z = p.X / 0.94, p.Y / 0.94, p.Z / 0.94
	if z < 0.09 then
		return Vector2.new(733 / 1450, 174 / 1438)
	end
	local a = math.atan2(x, z - 0.061)
	local u = 733 + math.clamp(599 * a, -598, 598)
	local v = math.clamp(684 - (y - 4.95) * 1155 + x * 64, 134, 1220)
	if v < 310 then
		u = math.clamp(u, 166 + (310 - v) * 0.68, 1285 - (310 - v) * 0.68)
	elseif v > 1130 then
		u = math.clamp(u, 160 + (v - 1130), 1290 - (v - 1130))
	end
	return Vector2.new(u / 1450, v / 1438)
end

-- Only the lids animate. Restore the exact original samples at the eye reveal.
local function expression(s, assets, kit)
	local dim = Vector2.new(1024, 1024)
	local face = assert(assets:CreateEditableImage({ Size = dim }), "Striker10 portrait allocation")
	table.insert(s.plates, face)
	task.wait()
	local rgba = unpackStream("Portrait")
	assert(buffer.len(rgba) == 4194304, "Invalid portrait data")
	-- The hair samples an unused strip outside the bounds of the facial UVs.
	buffer.copy(rgba, 0, kit, 682 * 4096, 38 * 4096)
	face:WritePixelsBuffer(Vector2.zero, dim, rgba)
	local start, height = 302, 328
	local offset, size = Vector2.new(0, start), Vector2.new(1024, height)
	local original = buffer.create(height * 4096)
	buffer.copy(original, 0, rgba, start * 4096, buffer.len(original))
	local closed = buffer.create(buffer.len(original))
	buffer.copy(closed, 0, original)
	local function smooth(x)
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end
	local function channel(base, skin, dark, mix, ink)
		local value = buffer.readu8(original, base)
		local goal = skin + (dark - skin) * ink
		buffer.writeu8(closed, base, math.clamp(math.floor(value + mix * (goal - value) + 0.5), 0, 255))
	end
	local checkpoint = os.clock()
	for i = 0, 1023 do
		if i % 8 == 0 and os.clock() - checkpoint > 0.004 then
			task.wait()
			checkpoint = os.clock()
		end
		local a = math.abs((i + 0.5) * 1450 / 1024 - 733)
		if a < 590 and a > 76 then
			local left = math.max(0, 320 - a)
			local right = math.max(0, a - 320)
			local upper = 536 + 0.0034 * left * left - 0.00094 * right * right - 0.079 * right
			local outer = smooth((a - 83) / 53) * smooth((589 - a) / 30)
			local t = math.clamp((a - 139) / 392, 0, 1)
			local arc = 685 + 52 * math.sin(math.pi * t) - 74 * t * t
			local thick = (1 + 8.3 * math.sin(math.pi * t) ^ 0.68) * smooth(t * 18) * smooth((1 - t) * 18)
			local r = buffer.readu8(rgba, (628 * 1024 + i) * 4)
			local g = buffer.readu8(rgba, (628 * 1024 + i) * 4 + 1)
			local b = buffer.readu8(rgba, (628 * 1024 + i) * 4 + 2)
			local first = math.max(0, math.floor((upper - 9) * 1024 / 1438) - start - 1)
			for j = first, height - 1 do
				local y = (start + j + 0.5) * 1438 / 1024
				local mix = outer * smooth((y - upper + 9) / 24) * smooth((879 - y) / 40)
				if mix <= 0 then
					continue
				end
				local shade = math.exp(-((y - arc + 39) / 74) ^ 2)
				local ink = smooth((thick - math.abs(y - arc) + 1.2) / 2.4) * smooth(thick)
				local base = (j * 1024 + i) * 4
				channel(base, r - 10 * shade, 27, mix, ink)
				channel(base + 1, g - 35 * shade, 9, mix, ink)
				channel(base + 2, b - 21 * shade, 28, mix, ink)
			end
		end
	end
	local previous
	return Content.fromObject(face),
		function(index)
			local open = index >= 185
			if open ~= previous then
				face:WritePixelsBuffer(offset, size, if open then original else closed)
				previous = open
			end
		end
end

local function build(s)
	local stage = CFrame.identity
	local assets = game:GetService("AssetService")
	local model = s.model
	local data = unpackStream("Shape")
	task.wait()
	local keys = unpackStream("Keys")
	local n = 0
	local function u16()
		local x = buffer.readu16(data, n)
		n += 2
		return x
	end
	local function f32()
		local x = buffer.readf32(data, n)
		n += 4
		return x
	end
	local function vec()
		return V(f32(), f32(), f32())
	end
	local function block(size)
		local b = buffer.create(size)
		buffer.copy(b, 0, data, n, size)
		n += size
		return b
	end
	local function mat(off)
		local r = buffer.readf32
		return CF(
			r(keys, off),
			r(keys, off + 4),
			r(keys, off + 8),
			r(keys, off + 12),
			r(keys, off + 16),
			r(keys, off + 20),
			r(keys, off + 24),
			r(keys, off + 28),
			r(keys, off + 32),
			r(keys, off + 36),
			r(keys, off + 40),
			r(keys, off + 44)
		)
	end
	local parts, offsets = {}, {}
	local checkpoint = os.clock()
	local function yieldIfBusy()
		if os.clock() - checkpoint > 0.003 then
			task.wait()
			checkpoint = os.clock()
		end
	end
	local tris = 0
	for i, name in
		{
			"LowerTorso",
			"UpperTorso",
			"RightUpperArm",
			"RightLowerArm",
			"RightHand",
			"LeftUpperArm",
			"LeftLowerArm",
			"LeftHand",
			"Head",
			"RightUpperLeg",
			"RightLowerLeg",
			"RightFoot",
			"LeftUpperLeg",
			"LeftLowerLeg",
			"LeftFoot",
		}
	do
		local count, faces = u16(), u16()
		local center = vec()
		local mesh = assert(assets:CreateEditableMesh(), "Mesh allocation for " .. name)
		table.insert(s.plates, mesh)
		local vertex, normal, uv = table.create(count), table.create(count), table.create(count)
		for j = 1, count do
			if j % 512 == 0 then
				yieldIfBusy()
			end
			local position = vec()
			normal[j] = mesh:AddNormal(vec())
			local tex = Vector2.new(f32(), f32())
			if i == 9 then
				tex = headUV(position + center, tex)
				if tex.Y < 0.04 and (tex.X < 0.04 or math.abs(tex.X - 453 / 1024) < 0.001) then
					-- The portrait already includes its own pupils and highlights.
					position -= V(0, 0, 0.18)
				end
			end
			vertex[j] = mesh:AddVertex(position)
			uv[j] = mesh:AddUV(tex)
		end
		for j = 1, faces do
			if j % 512 == 0 then
				yieldIfBusy()
			end
			local a, b, c = u16() + 1, u16() + 1, u16() + 1
			local id = mesh:AddTriangle(vertex[a], vertex[b], vertex[c])
			mesh:SetFaceNormals(id, { normal[a], normal[b], normal[c] })
			mesh:SetFaceUVs(id, { uv[a], uv[b], uv[c] })
		end
		mesh:RemoveUnused()
		-- Freeze topology before building the next segment. A growable mesh
		-- reserves space for many more triangles than a hand or foot needs.
		local fixed = assert(
			assets:CreateEditableMeshAsync(Content.fromObject(mesh), { FixedSize = true }),
			"Fixed mesh for " .. name
		)
		s.plates[#s.plates] = fixed
		mesh:Destroy()
		mesh = fixed
		local p =
			assets:CreateMeshPartAsync(Content.fromObject(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box })
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.new(1, 1, 1)
		p.CFrame = stage * mat((i - 1) * 48) * CF(center)
		p:SetAttribute("PartRole", "LocalVisualEffect")
		p:SetAttribute("TriangleCount", faces)
		p.Parent = model
		tris += faces
		parts[i] = p
		offsets[i] = CF(center)
		yieldIfBusy()
	end
	assert(tris == 21716 and buffer.len(keys) == 582 * 920, "Bad Striker10 data")

	local dim = Vector2.new(1024, 720)
	local atlas = assert(assets:CreateEditableImage({ Size = dim }), "Texture allocation")
	table.insert(s.plates, atlas)
	local kit = block(1024 * 720 * 4)
	atlas:WritePixelsBuffer(Vector2.zero, dim, kit)
	assert(n == buffer.len(data))
	local headContent, animateFace = expression(s, assets, kit)
	local content = Content.fromObject(atlas)
	for i, p in parts do
		p.TextureContent = if i == 9 then headContent else content
	end
	local turn = CFrame.Angles(0, math.pi, 0)
	local function pose(index)
		local sample = math.floor(index)
		local offset = sample * 920
		local weight = index - sample
		for k, p in parts do
			local key = offset + (k - 1) * 48
			local transform = mat(key)
			if weight > 0 and sample < 581 then
				transform = transform:Lerp(mat(key + 920), weight)
			end
			p.CFrame = stage * transform * offsets[k]
		end
		animateFace(sample)
		local head = stage * mat(offset + 15 * 48) * turn
		local boot = stage * mat(offset + 16 * 48) * turn
		local camera = stage * mat(offset + 17 * 48)
		local ball = stage * mat(offset + 18 * 48)
		return head, boot, camera, ball, buffer.readf32(keys, offset + 912)
	end
	model.PrimaryPart = parts[1]
	model:SetAttribute("Triangles", tris)
	s.pose = pose
	s.place = function(transform)
		stage = transform
		pose(0)
	end
end

-- Only a local kicker or an explicit preview allocates editable assets.
-- Never share a live model or retain any references to the previous flight.
local Rig = {}
local spare
local building = false
local function dispose(rig)
	rig.model:Destroy()
	for _, resource in rig.plates do
		resource:Destroy()
	end
end

local function park(rig)
	if spare then
		dispose(rig)
		return
	end
	rig.model.Parent = nil
	spare = rig
	rig.timer = task.delay(75, function()
		spare = nil
		dispose(rig)
	end)
end

local function create()
	local rig = { model = add("Model", nil, { Name = "Striker10_R15" }), plates = {} }
	local ok, err = xpcall(build, debug.traceback, rig)
	if not ok then
		dispose(rig)
		error(err)
	end
	return rig
end

function Rig.prepare()
	if spare or building then
		return
	end
	building = true
	task.defer(function()
		local ok, rig = pcall(create)
		building = false
		if ok then
			park(rig)
		end
	end)
end

function Rig.acquire(state, group, transform)
	while building and not state.cancelled do
		task.wait()
	end
	assert(not state.cancelled, "Cancelled")
	local rig = spare
	if rig then
		spare = nil
		task.cancel(rig.timer)
		rig.timer = nil
	else
		rig = create()
	end
	state.releaseRig = function(reuse)
		if reuse then
			park(rig)
		else
			dispose(rig)
		end
	end
	assert(not state.cancelled, "Cancelled")
	rig.place(transform)
	rig.model.Parent = group
	return rig.model, rig.pose
end

return Rig
