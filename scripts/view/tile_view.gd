## One tile. The animal sits on the underside until the tile turns over.
extends Node3D

const Rules := preload("res://scripts/rules/game_rules.gd")
const AnimalData := preload("res://scripts/view/animal_data.gd")

const SIZE: Vector3 = Vector3(1.54, 0.2, 1.62)
const BACK: PackedScene = preload("res://scenes/tiles/back.scn")
const HABITATS: Dictionary[int, PackedScene] = {
	Rules.Category.LAND: preload("res://scenes/tiles/land.scn"),
	Rules.Category.WATER: preload("res://scenes/tiles/water.scn"),
	Rules.Category.AIR: preload("res://scenes/tiles/air.scn"),
}
const FLIP_TIME: float = 0.45

## Moves gently to show that the tile can be tapped.
var inviting: bool = false

var _body: Node3D = Node3D.new()
var _model: Node3D
var _time: float = 0.0


func setup(animal: AnimalData, index: int) -> void:
	_time = index * 0.7
	_body.position.y = SIZE.y / 2.0
	add_child(_body)
	var back: Node3D = BACK.instantiate()
	back.rotation.x = -PI / 2.0
	_body.add_child(back)
	# After turning over, the picture stands upright on the screen and faces the players.
	var underside: Basis = Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN)
	var habitat: Node3D = HABITATS[animal.category].instantiate()
	habitat.basis = underside
	_body.add_child(habitat)
	_model = animal.model.instantiate()
	_model.transform = Transform3D(underside, Vector3(0.0, -SIZE.y / 2.0, 0.0))
	_model.visible = false
	_body.add_child(_model)


func _process(delta: float) -> void:
	_time += delta
	var target: float = (0.5 + 0.5 * sin(_time * 3.0)) if inviting else 0.0
	position.y = lerpf(position.y, target * 0.12, minf(1.0, delta * 8.0))


## Shows which tile the computer is about to turn over.
func point_out() -> void:
	var tween: Tween = create_tween()
	for angle: float in [0.09, -0.09, 0.0]:
		tween.tween_property(_body, "rotation:y", angle, 0.12)
	await tween.finished


func open() -> void:
	_model.visible = true
	await _flip(PI)


func close() -> void:
	await _flip(0.0)
	_model.visible = false


## A silly wiggle for a wrong animal.
func wiggle() -> void:
	var tween: Tween = create_tween()
	for angle: float in [0.25, -0.25, 0.2, -0.2, 0.0]:
		tween.tween_property(_body, "rotation:y", angle, 0.12)
	await tween.finished


## Hands over the whole card with the animal, so a crocodile can eat it.
func release_card(new_parent: Node3D) -> Node3D:
	_body.reparent(new_parent)
	visible = false
	return _body


func _flip(angle: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_body, "position:y", 1.0, FLIP_TIME / 2.0).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_body, "rotation:z", angle, FLIP_TIME)
	tween.tween_property(_body, "position:y", SIZE.y / 2.0, FLIP_TIME / 2.0)
	await tween.finished
