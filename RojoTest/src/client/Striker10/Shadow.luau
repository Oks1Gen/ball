--!nonstrict
-- Local face of the shadow behind the player.
local enc = game:GetService("EncodingService")
local packed
local function inkPlate(s)
	local sz = 1024
	local size = Vector2.new(sz, sz)
	local img = assert(game:GetService("AssetService"):CreateEditableImage({ Size = size }), "Texture budget")
	table.insert(s.plates, img)
	if packed then
		img:WritePixelsBuffer(Vector2.zero, size, enc:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd))
		return img
	end
	local data = buffer.create(sz * sz * 4)
	local function color(hex, alpha)
		return bit32.bor(
			bit32.lshift(alpha or 255, 24),
			bit32.lshift(hex % 256, 16),
			bit32.band(hex, 65280),
			bit32.rshift(hex, 16)
		)
	end
	local function fill(hex, xy, flip, alpha)
		local rgba = color(hex, alpha)
		local x, y = {}, {}
		local low, high = sz, 0
		for j = 1, #xy, 2 do
			local h = xy[j + 1] * sz / 1000
			table.insert(x, (if flip then 1000 - xy[j] else xy[j]) * sz / 1000)
			table.insert(y, h)
			low = math.min(low, h)
			high = math.max(high, h)
		end
		local hits = {}
		for row = math.max(0, math.ceil(low - 0.5)), math.min(sz - 1, math.floor(high - 0.5)) do
			local cy = row + 0.5
			table.clear(hits)
			local a = #y
			for b, v in y do
				if (y[a] > cy) ~= (v > cy) then
					table.insert(hits, x[a] + (cy - y[a]) * (x[b] - x[a]) / (v - y[a]))
				end
				a = b
			end
			table.sort(hits)
			for j = 1, #hits - 1, 2 do
				local to = math.min(sz - 1, math.floor(hits[j + 1] - 0.5))
				local from = math.max(0, math.ceil(hits[j] - 0.5))
				if from <= to then
					local index, width = 4 * (row * sz + from), 4 * (to - from + 1)
					buffer.writeu32(data, index, rgba)
					local n = 4
					while n < width do
						buffer.copy(data, index + n, data, index, math.min(n, width - n))
						n *= 2
					end
				end
			end
		end
	end
	local function pair(c, xy, a)
		fill(c, xy, false, a)
		fill(c, xy, true, a)
	end
	do
		-- broken contour of a second, much larger face in the aura
		pair(0x10001b, {
			501,
			255,
			360,
			219,
			251,
			268,
			166,
			307,
			115,
			219,
			88,
			82,
			52,
			15,
			32,
			220,
			85,
			399,
			188,
			501,
			138,
			420,
			129,
			527,
			253,
			669,
			208,
			631,
			294,
			787,
			420,
			890,
			501,
			942,
		})
		pair(0x410527, { 49, 63, 40, 204, 115, 351, 278, 435, 146, 319, 73, 203 })
		pair(0xff0f67, { 50, 34, 32, 104, 28, 198, 62, 289, 116, 338, 65, 278, 37, 197 })
		pair(0xce085a, { 117, 232, 193, 342, 297, 395, 165, 282, 102, 119 })
		pair(0xff1a68, { 99, 389, 141, 452, 308, 578, 280, 505, 347, 610, 246, 529, 242, 548 })
		pair(0x070215, { 144, 327, 320, 378, 488, 434, 502, 691, 309, 667, 258, 554, 285, 547 })
		pair(0x09031a, { 282, 324, 252, 180, 210, 82, 260, 111, 359, 237, 412, 334 })
		pair(0xca0454, { 215, 93, 260, 116, 306, 211, 266, 168, 302, 281, 257, 178 })
		pair(0xff1754, { 290, 343, 374, 382, 455, 469, 348, 408 })
		pair(0x073658, { 227, 397, 397, 482, 459, 559, 347, 544, 286, 498 })
		pair(0x0effeb, { 233, 416, 369, 482, 438, 542, 360, 533, 300, 503 })
		pair(0xf6ffff, { 292, 461, 388, 506, 366, 529, 338, 514 })
		pair(0x06031a, { 336, 421, 364, 480, 354, 562, 343, 502 })
		pair(0x9c0148, { 263, 533, 311, 583, 417, 597, 304, 559 })
		pair(0x600128, { 265, 603, 416, 674, 502, 685, 502, 830, 346, 778 })
		pair(0x090316, { 251, 577, 330, 639, 424, 678, 502, 691, 502, 807, 421, 797, 347, 744 })
		for j = 0, 6 do
			local x = 301 + 28 * j
			local y = 647 + 50 * math.sin(j * 0.24)
			local l = if j == 1 then 109 else 51 - j * 4
			pair(0xff2571, { x, y, x + 25, y + 9, x + 22, y + l })
			pair(0xffe0f6, { x + 4, y + 2, x + 19, y + 8, x + 13, y + l * 0.55 })
			if j >= 2 then
				pair(0xff216f, { x + 3, y + 79, x + 26, y + 82, x + 15, y + 52 })
			end
		end
		pair(0xda0754, { 388, 277, 431, 332, 470, 321, 496, 457, 459, 354, 443, 363 })
		pair(0xd9114a, { 300, 779, 381, 824, 440, 899, 358, 847 })
		fill(0xff1859, { 500, 198, 531, 292, 500, 399, 469, 292 })
		fill(0x18051e, { 500, 231, 521, 291, 500, 330, 480, 291 })
	end
	packed = enc:CompressBuffer(data, Enum.CompressionAlgorithm.Zstd, 1)
	img:WritePixelsBuffer(Vector2.zero, size, data)
	return img
end

return inkPlate
