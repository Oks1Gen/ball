--!strict
-- HUD shortcuts. Normal walking/jumping never sends StopTraining.
-- The module owns its connections so the controller can drop them on teardown.
local UserInputService = game:GetService("UserInputService")
local Offers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)

local Input = {}

export type Context = {
	player: Player,
	send: (string, any?, any?) -> (),
	openPanel: (string) -> (),
	closePanel: () -> (),
	panel: () -> string?,
	clearHatch: () -> (),
	snapshot: () -> any?,
	activeEgg: () -> string,
	eggName: (string) -> string,
	hatch: (string, number) -> (),
	buyEgg: (string) -> (),
	previewEgg: () -> string?,
}

export type Handle = {
	destroy: () -> (),
}

function Input.mount(context: Context): Handle
	local player = context.player
	local began = UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed or player:GetAttribute("MapIntroActive") then
			return
		end
		local panel = context.panel()
		local egg = context.activeEgg()
		local eggName = context.eggName(egg)
		local snapshot = context.snapshot()
		local preview = if panel then nil else context.previewEgg()
		local single = input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonY
		local triple = input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonX
		if preview and (preview == "AdminEgg" or Offers.Eggs[preview]) and (single or triple) then
			if single then
				context.buyEgg(preview)
			end
		elseif panel == "Volcanic Inferno Egg" and input.KeyCode == Enum.KeyCode.E then
			context.buyEgg("AdminEgg")
		elseif preview and (single or triple) then
			context.hatch(preview, if triple then 3 else 1)
		elseif input.KeyCode == Enum.KeyCode.Escape and panel then
			context.clearHatch()
			context.closePanel()
		elseif panel == eggName and input.KeyCode == Enum.KeyCode.E then
			context.hatch(egg, 1)
		elseif panel == eggName and input.KeyCode == Enum.KeyCode.R then
			context.hatch(egg, 3)
		elseif
			not panel
			and snapshot
			and snapshot.canThrow
			and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX)
		then
			context.send("Throw")
		elseif not panel and input.KeyCode == Enum.KeyCode.G then
			context.openPanel("Gifts")
		end
	end)
	return {
		destroy = function()
			began:Disconnect()
		end,
	}
end

return Input
