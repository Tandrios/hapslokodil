## The colours that carry meaning in the game.
extends RefCounted

const Rules := preload("res://scripts/rules/game_rules.gd")

const PLAYERS: Array[Color] = [Color("f0592b"), Color("8b5cd6")]
## Same colours as the matching faces of the die.
const CATEGORIES: Dictionary[int, Color] = {
	Rules.Category.LAND: Color("5cb85c"),
	Rules.Category.WATER: Color("3f9be0"),
	Rules.Category.AIR: Color("ffd45c"),
}
const TILE_BACK: Color = Color("fff3dc")
const TILE_DOT: Color = Color("e6cfa3")


static func material(color: Color) -> StandardMaterial3D:
	var result: StandardMaterial3D = StandardMaterial3D.new()
	result.albedo_color = color
	return result
