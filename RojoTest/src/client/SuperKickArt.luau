--!nonstrict
-- The supplied portrait is loaded for the close-up. Other textures are cached per client.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local ease = require(game.ReplicatedStorage.Shared.Core.KickSequence).ease

local Art = { rain = {}, spark = nil :: Content? }
local started = false
local PORTRAIT_SIZE = Vector2.new(1024, 1024)

local function editable(size: Vector2)
	local ok, image = pcall(function()
		return AssetService:CreateEditableImage({ Size = size })
	end)
	return if ok then image else nil
end

function Art.createPortrait(): EditableImage?
	local image = editable(PORTRAIT_SIZE)
	if not image then
		return nil
	end
	local encoded = script.Parent.SuperKickFacePixels.Value
	local ok = pcall(function()
		local data = EncodingService:Base64Decode(buffer.fromstring(encoded))
		local pixels = EncodingService:DecompressBuffer(data, Enum.CompressionAlgorithm.Zstd)
		image:WritePixelsBuffer(Vector2.zero, PORTRAIT_SIZE, pixels)
	end)
	if not ok then
		image:Destroy()
		return nil
	end
	return image
end

local function fogTexture(kind)
	local w, h = 144, 112
	local img = editable(Vector2.new(w, h))
	if not img then
		return nil
	end
	local bytes = buffer.create(w * h * 4)
	local function lob(x, y, px, py, rx, ry)
		return 1 - math.sqrt(((x - px) / rx) ^ 2 + ((y - py) / ry) ^ 2)
	end
	for y = 0, h - 1 do
		local yy = (y + 0.5) / h
		for x = 0, w - 1 do
			local xx = (x + 0.5) / w
			local R, G, B, A = 0, 0, 0, 0
			local function lay(r, g, b, a)
				a = math.clamp(a, 0, 1)
				local clear = 1 - a
				R, G, B, A = r * a + R * clear, g * a + G * clear, b * a + B * clear, a + A * clear
			end
			if kind == "dust" then
				local outer = math.max(
					lob(xx, yy, 0.38, 0.54, 0.30, 0.34),
					lob(xx, yy, 0.59, 0.54, 0.31, 0.34),
					lob(xx, yy, 0.49, 0.32, 0.17, 0.22),
					lob(xx, yy, 0.76, 0.65, 0.18, 0.22)
				)
				local light = math.max(
					lob(xx, yy, 0.40, 0.49, 0.25, 0.26),
					lob(xx, yy, 0.58, 0.48, 0.27, 0.29),
					lob(xx, yy, 0.73, 0.60, 0.18, 0.21)
				)
				lay(183, 169, 186, ease((outer + 0.11) * 3.15) * 0.79)
				lay(254, 241, 233, ease((light + 0.14) * 2.38) * 0.94)
				lay(255, 251, 231, ease((lob(xx, yy, 0.52, 0.41, 0.23, 0.22) + 0.10) * 1.47) * 0.41)
			elseif kind == "spark" then
				local dx, dy = math.abs(xx - 0.5), math.abs(yy - 0.5)
				local glow = math.exp(-(dx * dx + dy * dy) * 37) * 0.57
				local cross = math.max(1 - dx * 2.12 - dy * 38, 1 - dy * 2.06 - dx * 42)
				lay(255, 60, 109, glow)
				lay(255, 230, 238, ease(cross * 7))
				lay(255, 255, 245, ease(cross * 2.3))
			elseif kind == "symbol" then
				local px = (xx - 0.50) / 0.415
				local py = (yy - 0.50) / 0.415
				local d = 1 - math.sqrt(px * px + py * py)
				local edge = ease(d * 39)
				lay(20, 5, 19, edge)
				local side = ease(lob(xx, yy, 0.53, 0.40, 0.26, 0.22) * 1.25)
				lay(161, 48, 70, edge * side * 0.65)
				for n = 1, 4 do
					local theta = n * 1.56
					local rx = (xx - 0.50) * math.cos(theta) + (yy - 0.50) * math.sin(theta)
					local ry = -(xx - 0.50) * math.sin(theta) + (yy - 0.50) * math.cos(theta)
					local seam = math.max(0, 1 - math.abs(ry - (rx - 0.15) ^ 2 * 0.56 + 0.024) * 54)
					lay(249, 182, 183, math.min(0.57, edge * seam * math.max(0, rx) * 2))
				end
			else
				local curlMid = 0.55 + 0.35 * math.sin((xx + 0.11) * math.pi) - 0.12 * xx
				local curlSpread = 0.021 + (0.18 * math.sin(math.pi * math.clamp(xx / 0.78, 0, 1))) ^ 2 * 3.1
				local tipShape =
					math.min((xx - 0.041) * 7, (0.80 - xx) * 3, (curlSpread - math.abs(yy - curlMid)) * 5.5)
				local curlTop = 0.15 + 0.41 * math.sin(xx * math.pi * 0.73)
				local curve2 = 0.014 + 0.255 * math.max(0, math.sin(xx * 3.2)) ^ 2
				local topShape = math.min((xx - 0.06) * 6, (0.68 - xx) * 2.4, (curve2 - math.abs(yy - curlTop)) * 4.4)
				local inkField = math.max(
					tipShape,
					topShape,
					lob(xx, yy, 0.657, 0.522, 0.31, 0.329),
					lob(xx, yy, 0.501, 0.414, 0.240, 0.292),
					lob(xx, yy, 0.468, 0.638, 0.237, 0.25)
				)
				local redField = math.max(
					lob(xx, yy, 0.664, 0.50, 0.257, 0.253),
					lob(xx, yy, 0.535, 0.432, 0.226, 0.224),
					lob(xx, yy, 0.512, 0.581, 0.212, 0.205),
					lob(xx, yy, 0.379, 0.49, 0.176, 0.155)
				)
				local redCurl = 0.48 + 0.142 * math.sin(xx * math.pi * 1.42)
				local hotTail =
					math.min((xx - 0.185) * 4, (0.62 - xx) * 2.2, ((0.021 + 0.095 * xx) - math.abs(yy - redCurl)) * 5.6)
				local core =
					math.max(lob(xx, yy, 0.666, 0.47, 0.184, 0.181), lob(xx, yy, 0.529, 0.475, 0.190, 0.119), hotTail)
				local shine = math.max(
					lob(xx, yy, 0.66, 0.422, 0.129, 0.088),
					lob(xx, yy, 0.598, 0.512, 0.137, 0.072),
					lob(xx, yy, 0.476, 0.437, 0.124, 0.080)
				)
				local p = kind == "pink"
				lay(19, 3, 24, ease((inkField + 0.028) * 11) * 0.98)
				lay(p and 106 or 111, 7, p and 72 or 36, ease((redField + 0.050) * 7) * 0.91)
				lay(255, p and 27 or 15, p and 134 or 55, ease((redField - 0.020) * 6.8) * 0.91)
				lay(255, p and 87 or 48, p and 194 or 97, ease((core + 0.032) * 4.7) * 0.90)
				lay(255, p and 148 or 121, p and 218 or 161, ease((shine + 0.078) * 3.9) * 0.70)
				lay(255, 183, 206, ease(lob(xx, yy, 0.656, 0.398, 0.109, 0.044) * 1.48) * 0.68)
			end
			local at = (y * w + x) * 4
			if A > 0.001 then
				buffer.writeu8(bytes, at, math.clamp(math.floor(R / A + 0.5), 0, 255))
				buffer.writeu8(bytes, at + 1, math.clamp(math.floor(G / A + 0.5), 0, 255))
				buffer.writeu8(bytes, at + 2, math.clamp(math.floor(B / A + 0.5), 0, 255))
				buffer.writeu8(bytes, at + 3, math.clamp(math.floor(A * 255 + 0.5), 0, 255))
			end
		end
	end
	img:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), bytes)
	return Content.fromObject(img)
end
local function hatching(layer)
	local w, h = 576, 352
	local pixels = buffer.create(w * h * 4)
	local function ink(x, y, a)
		local i = ((y % h) * w + (x % w)) * 4
		local old = buffer.readu8(pixels, i + 3) / 255
		buffer.writeu8(pixels, i, 17)
		buffer.writeu8(pixels, i + 1, 5)
		buffer.writeu8(pixels, i + 2, 15)
		buffer.writeu8(pixels, i + 3, math.floor((old + (1 - old) * a) * 255 + 0.5))
	end
	local rng = Random.new(18475 + 164 * layer)
	for _ = 1, if layer == 1 then 25 else 32 do
		local centerX, centerY = rng:NextNumber(0, w), rng:NextNumber(0, h)
		local slope = rng:NextNumber(0.28, 0.42)
		for _ = 1, rng:NextInteger(3, 6) do
			local x = centerX + rng:NextNumber(-28, 32)
			local y = math.floor(centerY + rng:NextNumber(-35, 38))
			local length = math.floor(rng:NextNumber(28, if layer == 1 then 110 else 87))
			local width = rng:NextNumber(0.8, if layer == 1 then 2.25 else 1.35)
			local alpha = rng:NextNumber(0.44, if layer == 1 then 0.93 else 0.72)
			for dy = 0, length do
				local f = dy / length
				local half = width * 0.49 * math.max(0.16, math.sin(math.pi * f) ^ 0.39)
				local center = x + dy * slope
				local left, right = center - half, center + half
				local opacity = alpha * math.min(1, (f + 0.018) * 27, (1.018 - f) * 25)
				for ix = math.floor(left - 0.65), math.ceil(right + 0.65) do
					local cover = math.clamp(math.min(right, ix + 0.5) - math.max(left, ix - 0.5), 0, 1)
					if cover > 0 then
						ink(ix, y + dy, cover * opacity)
					end
				end
			end
		end
	end
	local image = editable(Vector2.new(w, h))
	if not image then
		return nil
	end
	image:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), pixels)
	return Content.fromObject(image)
end

function Art.sparkOnly()
	if not Art.spark then
		Art.spark = fogTexture("spark")
	end
	return Art.spark
end

function Art.preload()
	if started then
		return
	end
	started = true
	task.spawn(function()
		for _, kind in { "red", "pink", "dust", "spark", "symbol" } do
			local image = Art[kind] or fogTexture(kind)
			if not image then
				return -- The geometric and ink-stroke fallbacks remain available.
			end
			Art[kind] = image
			task.wait()
		end
		for i = 1, 2 do
			local image = hatching(i)
			if not image then
				return
			end
			Art.rain[i] = image
			task.wait()
		end
	end)
end

return Art
