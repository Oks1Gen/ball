--!strict
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Shared
local SuperKick = require(Shared.Core.SuperKick)
local ease = require(Shared.Core.KickSequence).ease

local Reveal = {}
local CREAM = Color3.fromRGB(255, 248, 234)
local GOLD = Color3.fromRGB(255, 209, 76)
local INK = Color3.fromRGB(14, 9, 20)

local function label(parent: Frame, name: string, value: string, size: number, y: number, color: Color3)
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(0, y)
	text.Size = UDim2.new(1, 0, 0, size + 8)
	text.Font = Enum.Font.GothamBlack
	text.TextSize = size
	text.Text = value
	text.TextColor3 = color
	text.ZIndex = 24
	text.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = INK
	stroke.Thickness = 2.5
	stroke.Parent = text
	return text, stroke
end

function Reveal.new(gui: ScreenGui): (number, Vector2) -> ()
	local holder = Instance.new("Frame")
	holder.Name = "RarityReveal"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(680, 104)
	holder.Parent = gui

	local scale = Instance.new("UIScale")
	scale.Parent = holder
	local player = Players.LocalPlayer
	local russian = player and string.sub(string.lower(player.LocaleId), 1, 2) == "ru"
	local title, titleStroke =
		label(holder, "Title", if russian then "СУПЕРУДАР" else "SUPER KICK", 54, 0, CREAM)
	local oddsFormat = if russian then "1 К %d" else "1 IN %d"
	local odds, oddsStroke = label(holder, "Odds", string.format(oddsFormat, SuperKick.Odds), 24, 62, GOLD)

	return function(age: number, view: Vector2)
		holder.Visible = age >= 0.04 and age < SuperKick.RevealDuration
		if not holder.Visible then
			return
		end
		local appear = ease((age - 0.04) / 0.15)
		local fade = ease((age - (SuperKick.RevealDuration - 0.17)) / 0.17)
		local peak = (1 - ease(math.max(0, age - SuperKick.RevealLock) / 0.24)) * appear
		scale.Scale = math.max(0.35, view.Y / 900 * (0.91 + 0.09 * appear + 0.06 * peak - 0.10 * fade))
		holder.Position = UDim2.fromScale(0.5, 0.205 + 0.026 * (1 - appear) - 0.018 * fade)
		title.TextTransparency = 1 - appear * (1 - fade)
		odds.TextTransparency = 1 - ease((age - 0.13) / 0.15) * (1 - fade)
		titleStroke.Transparency, oddsStroke.Transparency = title.TextTransparency, odds.TextTransparency
	end
end

return Reveal
