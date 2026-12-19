--!strict
-- Four by four cells, 256px each. See Assets/UI/Pets/hatch-cinematics-v1.
local Media = {}
local ContentProvider = game:GetService("ContentProvider")
Media.Atlas = "rbxassetid://96671854724460"
-- Only Assets/UI/Pets/hatch-sfx/hatch.ogg. An empty ID disables sound, never the animation.
Media.HatchAudio = "rbxassetid://88763618551254"
Media.CellSize = Vector2.new(256, 256)

function Media.cell(index: number): Vector2
	return Vector2.new(index % 4 * 256, math.floor(index / 4) * 256)
end

function Media.atlasReady(): boolean
	return Media.Atlas ~= "" and ContentProvider:GetAssetFetchStatus(Media.Atlas) == Enum.AssetFetchStatus.Success
end

function Media.preloadAtlas(update: (boolean) -> ()): () -> ()
	if Media.Atlas == "" then
		return function() end
	end
	local active = true
	local connection = ContentProvider:GetAssetFetchStatusChangedSignal(Media.Atlas):Connect(function(status)
		if active and status == Enum.AssetFetchStatus.Success then
			update(true)
		end
	end)
	if Media.atlasReady() then
		update(true)
	else
		task.spawn(function()
			ContentProvider:PreloadAsync({ Media.Atlas })
			if active and Media.atlasReady() then
				update(true)
			end
		end)
	end
	return function()
		active = false
		connection:Disconnect()
	end
end

return Media
