--!strict
-- Screen samples from the reference clip. See design/palette.html for coordinates.
local hex = Color3.fromHex
local P = {
	Ink = hex("040008"),
	Deep = hex("110F1B"),
	Panel = hex("222232"),
	Slot = hex("3D404F"),
	Pearl = hex("E2E5F1"),
	White = hex("FDFCFF"),

	EarthShade = hex("6C4436"),
	Earth = hex("805339"),
	Clay = hex("8C522C"),
	Leaf = hex("30D401"),
	Grass = hex("3DF314"),
	Lime = hex("76FE24"),

	Midnight = hex("0F1634"),
	Navy = hex("002882"),
	Cobalt = hex("0353EC"),
	Blue = hex("21A5FA"),
	Paving = hex("A1BDE5"),
	Stone = hex("C0CAEC"),

	Ruby = hex("ED0C2B"),
	Red = hex("FB4449"),
	Tangerine = hex("F16E00"),
	Amber = hex("FB9F00"),
	Gold = hex("FEB31E"),
	Honey = hex("FFE78A"),

	Coral = hex("E9463D"),
	Orange = hex("FFA42E"),
	Yellow = hex("EEC22A"),
	Citron = hex("B8E642"),
	Spring = hex("6CEF70"),
	Mint = hex("2EEEB1"),

	Trench = hex("00443C"),
	Sea = hex("03564A"),
	Teal = hex("0CAA9C"),
	Lagoon = hex("22D5BC"),
	Foam = hex("25EEC5"),
	Ice = hex("96F7FF"),

	Void = hex("23004B"),
	Galaxy = hex("370075"),
	Indigo = hex("3C16DC"),
	Violet = hex("6443F9"),
	Lilac = hex("A069FE"),
	Plasma = hex("FF93F1"),

	Nebula = hex("F000F2"),
	Pink = hex("EE23AF"),
	Rose = hex("F97DCC"),
	Peach = hex("FEB88B"),
	Cream = hex("F6EFCB"),
	Cyan = hex("6AFDFF"),

	Brick = hex("622D4C"),
	Steel = hex("7792A9"),
	Track = hex("263854"),
	Azure = hex("036AF8"),
	Glass = hex("7FB1DA"),
	Spark = hex("FDEACF"),
}

return table.freeze(P)
