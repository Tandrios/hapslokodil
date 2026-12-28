## Six example animals for the rule tests.
extends RefCounted

const Rules := preload("res://scripts/rules/game_rules.gd")


static func create() -> Array[Rules.Animal]:
	return [
		Rules.Animal.new(&"land_a", Rules.Category.LAND),
		Rules.Animal.new(&"land_b", Rules.Category.LAND),
		Rules.Animal.new(&"water_a", Rules.Category.WATER),
		Rules.Animal.new(&"water_b", Rules.Category.WATER),
		Rules.Animal.new(&"air_a", Rules.Category.AIR),
		Rules.Animal.new(&"air_b", Rules.Category.AIR),
	]
