## The colours that carry meaning in the game.
extends RefCounted

const CLAY: StandardMaterial3D = preload("res://assets/materials/clay.tres")

const PLAYERS: Array[Color] = [Color("e8622c"), Color("8b5cd6")]
const FINISHED: Color = Color("f5b829")


## The clay material in one colour, for white models.
static func material(color: Color) -> StandardMaterial3D:
	var result: StandardMaterial3D = CLAY.duplicate()
	result.albedo_color = color
	return result
