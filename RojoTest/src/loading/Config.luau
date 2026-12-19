--!strict
return {
	-- Explicit version avoids Studio's cached failed request from before sharing.
	Icon = "https://www.roblox.com/asset/?id=102041729127586&version=1",
	TiltDegrees = 5,
	TiltPeriod = 3.6,
	FadeTime = 0.3,
	-- Mirrors Shared.Palette before ReplicatedStorage is available.
	Colors = {
		Top = Color3.fromHex("3DF314"),
		Bottom = Color3.fromHex("03564A"),
		Placeholder = Color3.fromHex("76FE24"),
		Track = Color3.fromHex("110F1B"),
		Fill = Color3.fromHex("25EEC5"),
		Ink = Color3.fromHex("040008"),
		Text = Color3.new(1, 1, 1),
	},
}
