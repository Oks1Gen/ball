--!strict
local React = require(game.ReplicatedStorage.Packages.React)
local Run = game:GetService("RunService")
local U = require(script.Parent.Components)

-- Keep one TextLabel so wrapping, centering and the dark outline still span the whole name.
local frames: { [string]: { string } } = {}
local count = 48
for _, form in { "Diamond", "Golden", "Rainbow" } do
	local cycle = {}
	for frame = 1, count do
		local letters = {}
		for i = 1, #form do
			local u = ((i - 1) / #form - frame / count) % 1
			local shine = (0.5 + 0.5 * math.cos(u * math.pi * 2)) ^ 3
			local color = if form == "Rainbow"
				then Color3.fromHSV(u, 0.72, 1)
				elseif form == "Golden" then Color3.fromRGB(255, 173, 16)
					:Lerp(Color3.fromRGB(255, 253, 174), shine)
				else Color3.fromRGB(49, 199, 255):Lerp(Color3.fromRGB(218, 255, 255), shine)
			table.insert(letters, string.format('<font color="#%s">%s</font>', color:ToHex(), form:sub(i, i)))
		end
		cycle[frame] = table.concat(letters)
	end
	frames[form] = cycle
end
local listeners: { [(number) -> ()]: boolean } = {}
local clock: RBXScriptConnection? = nil
local function subscribe(draw: (number) -> ())
	listeners[draw] = true
	if not clock then
		local last = 0
		clock = Run.Heartbeat:Connect(function()
			local index = math.floor(os.clock() * 20) % count + 1
			if index == last then
				return
			end
			last = index
			for update in listeners do
				update(index)
			end
		end)
	end
	return function()
		listeners[draw] = nil
		if not next(listeners) and clock then
			clock:Disconnect()
			clock = nil
		end
	end
end

local function shimmer(p: any)
	local cycle = frames[p.Form]
	local suffix = p.Text:sub(#p.Form + 1):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	local binding, setText = React.useBinding(cycle[1] .. suffix)
	React.useEffect(function(): (() -> ())?
		local function draw(index: number)
			setText(cycle[index] .. suffix)
		end
		draw(1)
		if p.StaticEffects then
			return nil
		end
		return subscribe(draw)
	end, { p.Form, suffix, p.StaticEffects == true } :: { any })
	local label = table.clone(p)
	label.Text = binding
	label.RichText = true
	return React.createElement(U.Label, label)
end

return function(p: any)
	return React.createElement(if frames[p.Form] then shimmer else U.Label, p)
end
