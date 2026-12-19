--!strict
local Analytics = game:GetService("AnalyticsService")
local Http = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Tracker = require(script.Parent.FunnelTracker)

return Tracker.new(
	function()
		return Http:GenerateGUID(false)
	end,
	os.clock,
	function(player, name, id, index, label, key, source)
		if RunService:IsStudio() then
			print("[Ball funnels]", name, index, label, id or "", key or "", source or "")
		elseif name == "Onboarding" then
			Analytics:LogOnboardingFunnelStepEvent(player, index, label)
		else
			local fields = if key
				then {
					[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = key,
					[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = source,
				}
				else nil
			Analytics:LogFunnelStepEvent(player, name, id, index, label, fields)
		end
	end
)
