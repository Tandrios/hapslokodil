## One tile. The animal sits on the underside until the tile turns over.
extends Node3D

const Palette := preload("res://scripts/view/palette.gd")
const AnimalData := preload("res://scripts/view/animal_data.gd")

const SIZE: Vector3 = Vector3(1.52, 0.2, 1.62)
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
	_add_box(SIZE, Vector3.ZERO, Palette.TILE_BACK)
	_add_box(Vector3(0.5, 0.04, 0.5), Vector3(0.0, SIZE.y / 2.0, 0.0), Palette.TILE_DOT)
	_add_box(
		Vector3(SIZE.x - 0.1, 0.04, SIZE.z - 0.1),
		Vector3(0.0, -SIZE.y / 2.0, 0.0),
		Palette.CATEGORIES[animal.category]
	)
	_model = animal.model.instantiate()
	# After turning over, the animal stands upright on the screen and faces the players.
	_model.transform = Transform3D(
		Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN), Vector3(0.0, -SIZE.y / 2.0, 0.0)
	)
	_model.visible = false
	_body.add_child(_model)


func _process(delta: float) -> void:
	_time += delta
	var target: float = (0.5 + 0.5 * sin(_time * 3.0)) if inviting else 0.0
	position.y = lerpf(position.y, target * 0.12, minf(1.0, delta * 8.0))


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


## Hands over the animal, so it can move to a crocodile.
func release_animal(new_parent: Node3D) -> Node3D:
	_model.reparent(new_parent)
	return _model


func vanish() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector3.ONE * 0.01, 0.25)
	await tween.finished
	visible = false


func _flip(angle: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_body, "position:y", 1.0, FLIP_TIME / 2.0).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_body, "rotation:z", angle, FLIP_TIME)
	tween.tween_property(_body, "position:y", SIZE.y / 2.0, FLIP_TIME / 2.0)
	await tween.finished


func _add_box(size: Vector3, box_position: Vector3, color: Color) -> void:
	var box: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	box.mesh = mesh
	box.material_override = Palette.material(color)
	box.position = box_position
	_body.add_child(box)
