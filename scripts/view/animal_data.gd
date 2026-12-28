## One animal. Every .tres file in data/animals/ takes part without code changes.
extends Resource

const Rules := preload("res://scripts/rules/game_rules.gd")

@export var id: StringName
@export var category: Rules.Category
## Faces +Z with +Y up, and fits in 1.3 x 1.3.
@export var model: PackedScene
## Optional until the game gets sound.
@export var sound: AudioStream
