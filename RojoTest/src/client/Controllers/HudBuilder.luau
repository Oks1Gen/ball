--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- Builds the legacy HUD once. The layout module moves the same instances
-- between the landscape board and the portrait column, so nothing here knows
-- about the window size.
local Kit = require(script.Parent.HudKit)
local Layout = require(script.Parent.Parent.Modules.HudLayout)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Assets = require(script.Parent.Parent.UIAssets)
local MarketplaceCatalog = require(script.Parent.Parent.Modules.MarketplaceCatalog)

local Builder = {}
local yellow = P.Gold
local function caption(button: TextButton): TextLabel
	return assert(Kit.captionOf(button))
end

export type Context = {
	canvas: Frame,
	send: (string, any?, any?) -> (),
	openPanel: (string) -> (),
	snapshot: () -> any?,
}

export type Refs = {
	hud: Frame,
	auto: TextButton,
	throwButton: TextButton,
	levelFill: Frame,
	levelText: TextLabel,
	maxText: TextLabel,
	skillText: TextLabel,
	multiText: TextLabel,
	levelUpText: TextLabel,
	rebirthText: TextLabel,
	winsText: TextLabel,
	friendText: TextLabel,
	distanceText: TextLabel,
	powerText: TextLabel,
	bestText: TextLabel,
	tutorial: TextLabel,
	rebirthPercent: TextLabel,
}

function Builder.build(context: Context): Refs
	local canvas = context.canvas
	local send = context.send
	local spec = Layout.landscape()
	local function at(name: string): Layout.Entry
		local item = spec.elements[name]
		assert(item, "Missing layout entry: " .. name)
		return item
	end

	local hudItem = at("HUD")
	local hud = Kit.frame(canvas, "HUD", hudItem.x, hudItem.y, hudItem.w, hudItem.h)
	hud.BackgroundTransparency = 1

	local autoItem = at("AutoThrow")
	local auto = Kit.button(
		hud,
		"AutoThrow",
		"AUTO KICK",
		autoItem.x,
		autoItem.y,
		autoItem.w,
		autoItem.h,
		P.Ruby,
		29,
		function()
			local snapshot = context.snapshot()
			if snapshot and snapshot.data.perks.AutoThrow then
				send("Auto")
			else
				context.openPanel("Shop")
			end
		end
	)
	caption(auto).Position = UDim2.fromOffset(3, 5)
	caption(auto).Size = UDim2.fromOffset(autoItem.w - 6, 32)
	Kit.icon(auto, "Wins", (autoItem.w - 72) / 2, -28, 72, 72)
	Kit.text(auto, "Price", "", 48, 35, 52, 22, 18, yellow)
	Kit.icon(auto, "Robux", 103, 36, 21, 21)
	Kit.text(auto, "Amount", "...", 128, 35, 30, 22, 18, yellow)

	local starterItem = at("StarterPack")
	local starter = Kit.button(
		hud,
		"StarterPack",
		"",
		starterItem.x,
		starterItem.y,
		starterItem.w,
		starterItem.h,
		P.Gold,
		18,
		function()
			send("Product", "StarterPack")
		end
	)
	Kit.visualOf(starter).BackgroundTransparency = 1
	Kit.hide(starter, "Studs")
	Kit.hide(starter, "UIStroke")
	Kit.hide(hud, "StarterPackShadow")
	local rays = Kit.burst(Kit.visualOf(starter), Assets.Sunburst)
	rays.Position = UDim2.fromOffset(-38, -53)
	rays.Size = UDim2.fromOffset(195, 195)
	rays.ImageTransparency = 0.25
	rays.ZIndex = 1
	Kit.icon(starter, "Pets", 8, -10, 104, 104, P.Lilac)
	Kit.icon(starter, "Skill", -16, -16, 64, 64)
	Kit.icon(starter, "Rebirth", 76, -20, 58, 58)
	Kit.text(starter, "Caption2", "STARTER PACK", -5, 74, 129, 20, 13)

	local skillItem = at("DoubleSkill")
	local skillOffer = Kit.button(
		hud,
		"DoubleSkill",
		"+2× SKILL",
		skillItem.x,
		skillItem.y,
		skillItem.w,
		skillItem.h,
		P.Lime,
		23,
		function()
			send("Product", "DoubleSkill")
		end
	)
	caption(skillOffer).Position = UDim2.fromOffset(3, 12)
	caption(skillOffer).Size = UDim2.fromOffset(119, 25)
	Kit.icon(skillOffer, "Skill", 25, -27, 76, 76)
	Kit.text(skillOffer, "Price", "", 17, 42, 43, 15, 14, yellow)
	Kit.icon(skillOffer, "Robux", 64, 40, 17, 17)
	Kit.text(skillOffer, "Amount", "...", 85, 42, 20, 15, 14, yellow)

	local winsItem = at("DoubleWins")
	local winsOffer = Kit.button(
		hud,
		"DoubleWins",
		"2× WINS",
		winsItem.x,
		winsItem.y,
		winsItem.w,
		winsItem.h,
		P.Gold,
		23,
		function()
			send("Product", "DoubleWins")
		end
	)
	caption(winsOffer).Position = UDim2.fromOffset(3, 9)
	caption(winsOffer).Size = UDim2.fromOffset(119, 27)
	Kit.icon(winsOffer, "Wins", 26, -24, 74, 74)
	Kit.text(winsOffer, "Price", "", 13, 42, 43, 15, 14, yellow)
	Kit.icon(winsOffer, "Robux", 60, 40, 17, 17)
	Kit.text(winsOffer, "Amount", "...", 81, 42, 30, 15, 14, yellow)

	local throwItem = at("Throw")
	local throwButton = Kit.button(
		hud,
		"Throw",
		"KICK",
		throwItem.x,
		throwItem.y,
		throwItem.w,
		throwItem.h,
		Color3.new(1, 1, 1),
		29,
		function()
			send("Throw")
		end
	)

	local kickGradient = Kit.visualOf(throwButton):FindFirstChildOfClass("UIGradient")
	if kickGradient then
		kickGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, P.Honey),
			ColorSequenceKeypoint.new(0.55, P.Gold),
			ColorSequenceKeypoint.new(1, P.Tangerine),
		})
	end

	local skillTextItem = at("Skill")
	local skillText = Kit.text(
		hud,
		"Skill",
		"0 SKILL",
		skillTextItem.x,
		skillTextItem.y,
		skillTextItem.w,
		skillTextItem.h,
		skillTextItem.text,
		P.Orange
	)
	skillText.TextXAlignment = Enum.TextXAlignment.Left
	local skillIconItem = at("SkillIcon")
	Kit.icon(hud, "Skill", skillIconItem.x, skillIconItem.y, skillIconItem.w, skillIconItem.h)

	local multiItem = at("Multiplier")
	local multiText = Kit.text(
		hud,
		"Multiplier",
		"×1 Multiplier",
		multiItem.x,
		multiItem.y,
		multiItem.w,
		multiItem.h,
		multiItem.text,
		yellow
	)
	multiText.TextXAlignment = Enum.TextXAlignment.Left
	local levelUpItem = at("LevelUp")
	local levelUpText =
		Kit.text(hud, "LevelUp", "", levelUpItem.x, levelUpItem.y, levelUpItem.w, levelUpItem.h, levelUpItem.text)
	levelUpText.Visible = false

	local levelItem = at("LevelBar")
	local levelBase = Kit.frame(hud, "LevelBar", levelItem.x, levelItem.y, levelItem.w, levelItem.h, P.Slot)
	Kit.corner(levelBase, 9)
	Kit.stroke(levelBase, 3)
	Kit.pattern(levelBase, P.Track)
	local levelFill = Kit.frame(levelBase, "Progress", 0, 0, 0, levelItem.h, Color3.new(1, 1, 1))
	levelFill.Size = UDim2.fromScale(0, 1)
	Kit.corner(levelFill, 8)
	local fillGradient = Instance.new("UIGradient")
	fillGradient.Rotation = 90
	fillGradient.Color = ColorSequence.new(P.Cyan, P.Azure)
	fillGradient.Parent = levelFill
	Kit.pattern(levelFill, P.Blue)
	local levelTextItem = at("LevelBar/Level")
	local levelText = Kit.text(
		levelBase,
		"Level",
		"Level 1",
		levelTextItem.x,
		levelTextItem.y,
		levelTextItem.w,
		levelTextItem.h,
		levelTextItem.text
	)
	levelText.TextXAlignment = Enum.TextXAlignment.Left
	levelText.ZIndex = 3
	local maxItem = at("LevelBar/Maximum")
	local maxText = Kit.text(levelBase, "Maximum", "0 / 2", maxItem.x, maxItem.y, maxItem.w, maxItem.h, maxItem.text)
	maxText.TextXAlignment = Enum.TextXAlignment.Right
	maxText.ZIndex = 3

	for _, offer in
		{
			{ product = "Skill10M", color = P.Gold },
			{ product = "Skill100M", color = P.Red },
			{ product = "Skill1B", color = P.Lilac },
		}
	do
		local item = at(offer.product)
		local b = Kit.button(
			hud,
			offer.product,
			"+" .. Config.format(assert(Config.Products[offer.product].skill)),
			item.x,
			item.y,
			item.w,
			item.h,
			offer.color,
			36,
			function()
				send("Product", offer.product)
			end
		)
		Kit.icon(b, "Skill", (item.w - 84) / 2, -12, 84, 84)
		caption(b).ZIndex = 3
		Kit.icon(b, "Robux", item.w - 54, 44, 22, 22)
		Kit.text(b, "Price", "...", item.w - 30, 44, 30, 23, 18, P.Lime)
	end

	local rebirthIconItem = at("RebirthIcon")
	Kit.icon(hud, "Rebirth", rebirthIconItem.x, rebirthIconItem.y, rebirthIconItem.w, rebirthIconItem.h)
	local rebirthItem = at("RebirthCount")
	local rebirthText = Kit.text(
		hud,
		"RebirthCount",
		"0",
		rebirthItem.x,
		rebirthItem.y,
		rebirthItem.w,
		rebirthItem.h,
		rebirthItem.text,
		P.Ice
	)
	rebirthText.TextXAlignment = Enum.TextXAlignment.Left

	local winsIconItem = at("WinsIcon")
	Kit.icon(hud, "Wins", winsIconItem.x, winsIconItem.y, winsIconItem.w, winsIconItem.h)
	local winsCountItem = at("WinsCount")
	local winsText = Kit.text(
		hud,
		"WinsCount",
		"0",
		winsCountItem.x,
		winsCountItem.y,
		winsCountItem.w,
		winsCountItem.h,
		winsCountItem.text,
		yellow
	)
	winsText.TextXAlignment = Enum.TextXAlignment.Left

	local friendItem = at("FriendBoost")
	local friendText = Kit.text(
		hud,
		"FriendBoost",
		"Friend Boost +0%",
		friendItem.x,
		friendItem.y,
		friendItem.w,
		friendItem.h,
		friendItem.text
	)
	friendText.TextXAlignment = Enum.TextXAlignment.Left

	local distanceItem = at("Distance")
	local distanceText = Kit.text(
		hud,
		"Distance",
		"",
		distanceItem.x,
		distanceItem.y,
		distanceItem.w,
		distanceItem.h,
		distanceItem.text,
		yellow
	)
	local powerItem = at("HitDistance")
	local powerText = Kit.text(
		hud,
		"HitDistance",
		"HIT: 60 m",
		powerItem.x,
		powerItem.y,
		powerItem.w,
		powerItem.h,
		powerItem.text,
		P.Pearl
	)
	local bestItem = at("Best")
	local bestText = Kit.text(hud, "Best", "", bestItem.x, bestItem.y, bestItem.w, bestItem.h, bestItem.text)
	bestText.TextXAlignment = Enum.TextXAlignment.Right
	local hintItem = at("Hint")
	local tutorial = Kit.text(
		hud,
		"Hint",
		"Walk or stand on a training lane to gain Skill",
		hintItem.x,
		hintItem.y,
		hintItem.w,
		hintItem.h,
		hintItem.text
	)
	tutorial.TextTransparency = 0.15

	local percentItem = at("RebirthProgress")
	local rebirthPercent = Kit.text(
		hud,
		"RebirthProgress",
		"0%",
		percentItem.x,
		percentItem.y,
		percentItem.w,
		percentItem.h,
		percentItem.text
	)
	rebirthPercent.Visible = false

	return {
		hud = hud,
		auto = auto,
		throwButton = throwButton,
		levelFill = levelFill,
		levelText = levelText,
		maxText = maxText,
		skillText = skillText,
		multiText = multiText,
		levelUpText = levelUpText,
		rebirthText = rebirthText,
		winsText = winsText,
		friendText = friendText,
		distanceText = distanceText,
		powerText = powerText,
		bestText = bestText,
		tutorial = tutorial,
		rebirthPercent = rebirthPercent,
	}
end

function Builder.updateCommerce(refs: Refs, data: any, phoneLandscape: boolean)
	for _, key in { "AutoThrow", "DoubleSkill", "DoubleWins", "Skill10M", "Skill100M", "Skill1B" } do
		local node = refs.hud:FindFirstChild(key, true)
		if not node or not node:IsA("GuiObject") then
			continue
		end
		local body = Kit.visualOf(node)
		local amountOffer = key == "AutoThrow" or key == "DoubleSkill" or key == "DoubleWins"
		local text = body:FindFirstChild(if amountOffer then "Amount" else "Price")
		local icon = body:FindFirstChild("RobuxIcon")
		local prefix = amountOffer and body:FindFirstChild("Price")
		if prefix and prefix:IsA("GuiObject") then
			prefix.Visible = false
		end
		local label = MarketplaceCatalog.label(key, data)
		local numeric = tonumber(label) ~= nil
		local width = node.Size.X.Offset
		local compactAuto = key == "AutoThrow" and phoneLandscape
		local boardUnitsPerPixel = if compactAuto then node.Size.Y.Offset / 44 else 1
		local left = if compactAuto then 36 * boardUnitsPerPixel else 0
		local y = if compactAuto
			then 25 * boardUnitsPerPixel
			elseif key == "AutoThrow" then 35
			elseif amountOffer then 41
			else 43
		local numericWidth = if compactAuto then 47 * boardUnitsPerPixel else 62
		local numericStart = math.floor((width + left - numericWidth) / 2)
		local iconSize = if compactAuto then 12 * boardUnitsPerPixel else 18
		local autoOwned = key == "AutoThrow" and data.perks.AutoThrow
		if icon and icon:IsA("GuiObject") then
			icon.Visible = numeric and not autoOwned
			icon.Position = UDim2.fromOffset(numericStart, y + 1)
			icon.Size = UDim2.fromOffset(iconSize, iconSize)
		end
		if text and text:IsA("TextLabel") then
			text.Text = label
			text.Visible = not autoOwned
			text.TextSize = if compactAuto
				then math.ceil((if numeric then 11 else 10) * boardUnitsPerPixel)
				elseif numeric then 18
				else 14
			text.Position = UDim2.fromOffset(if numeric then numericStart + iconSize + 4 else left + 4, y)
			text.Size = UDim2.fromOffset(
				if numeric then numericWidth - iconSize - 4 else width - left - 8,
				if compactAuto then 15 * boardUnitsPerPixel else 22
			)
		end
	end
	local starter = refs.hud:FindFirstChild("StarterPack", true)
	local caption2 = starter and Kit.visualOf(starter):FindFirstChild("Caption2")
	if caption2 and caption2:IsA("TextLabel") then
		caption2.Text = data.perks.StarterPack and "PACK OWNED" or "STARTER PACK"
	end
end

return Builder
