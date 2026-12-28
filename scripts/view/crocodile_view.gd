## A crocodile of loose parts: tail, 0 to 12 pieces, head. The origin is the tip of
## the tail; it grows towards -Z, so upwards on the screen.
extends Node3D

const Palette := preload("res://scripts/view/palette.gd")

const HEAD: PackedScene = preload("res://scenes/crocodile/head.tscn")
const PIECE: PackedScene = preload("res://scenes/crocodile/piece.tscn")
const TAIL: PackedScene = preload("res://scenes/crocodile/tail.tscn")
const CROWN: PackedScene = preload("res://scenes/crocodile/crown.tscn")

const MAX_LENGTH: float = 6.2
const END_LENGTH: float = 1.0
const MAX_PIECE_LENGTH: float = 0.7

## The crocodile whose turn it is moves along happily.
var active: bool = false
var pieces: Array[Node3D] = []

var _color: Color
var _body: Node3D = Node3D.new()
var _head: Node3D
var _crown: Node3D
var _piece_length: float = MAX_PIECE_LENGTH
var _time: float = 0.0
var _cheer_height: float = 0.0


## Longest possible piece, so that this number of pieces still fits on the screen.
static func piece_length_for(count: int) -> float:
	return minf(MAX_PIECE_LENGTH, (MAX_LENGTH - 2.0 * END_LENGTH) / maxf(1.0, count))


func setup(color: Color) -> void:
	_color = color
	add_child(_body)
	var tail: Node3D = _create_part(TAIL)
	tail.position.z = -END_LENGTH / 2.0
	_body.add_child(tail)
	_head = _create_part(HEAD)
	_head.position.z = -END_LENGTH * 1.5
	_body.add_child(_head)


func _process(delta: float) -> void:
	_time += delta
	var sway: float = sin(_time * 3.0) * 0.06 if active else 0.0
	_head.rotation.y = lerpf(_head.rotation.y, sway * 2.0, minf(1.0, delta * 6.0))
	_body.position.y = absf(sin(_time * 5.0)) * _cheer_height
	_body.position.x = sin(_time * 5.0) * _cheer_height * 0.15


func length() -> float:
	return 2.0 * END_LENGTH + pieces.size() * _piece_length


func mouth_position() -> Vector3:
	return _head.global_position + Vector3(0.0, 0.5, -0.3)


func open_mouth() -> void:
	await _move_jaws(0.45, 0.2)


## Closes the mouth with a few happy bites.
func chew() -> void:
	for bite: int in 2:
		await _move_jaws(0.0, 0.09)
		await _move_jaws(0.3, 0.09)
	await _move_jaws(0.0, 0.09)


func add_piece() -> void:
	var piece: Node3D = _create_part(PIECE)
	piece.position = _head.position + Vector3(0.0, 0.0, END_LENGTH / 2.0)
	piece.scale = Vector3(0.6, 0.6, 0.05)
	_body.add_child(piece)
	pieces.append(piece)


## Takes off the piece behind the head and hands it over.
func release_piece(new_parent: Node3D) -> Node3D:
	var piece: Node3D = pieces.pop_back()
	piece.reparent(new_parent)
	return piece


## Puts all parts in place. Both crocodiles use the same piece length, so their
## lengths can be compared.
func arrange(piece_length: float) -> void:
	_piece_length = piece_length
	var tween: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var z: float = -END_LENGTH
	for piece: Node3D in pieces:
		tween.tween_property(piece, "position", Vector3(0.0, 0.0, z - piece_length / 2.0), 0.35)
		tween.tween_property(piece, "scale", Vector3(1.0, 1.0, piece_length), 0.35)
		z -= piece_length
	tween.tween_property(_head, "position", Vector3(0.0, 0.0, z - END_LENGTH / 2.0), 0.35)
	await tween.finished


func shake_head() -> void:
	var tween: Tween = create_tween()
	for angle: float in [0.35, -0.35, 0.3, -0.3, 0.0]:
		tween.tween_property(_body, "rotation:y", angle * 0.25, 0.14)
		tween.parallel().tween_property(_head, "rotation:y", angle, 0.14)
	await tween.finished


func hop_piece(index: int) -> void:
	var piece: Node3D = pieces[index]
	var tween: Tween = create_tween()
	tween.tween_property(piece, "position:y", 0.6, 0.15).set_ease(Tween.EASE_OUT)
	tween.tween_property(piece, "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN)
	await tween.finished


func cheer(is_winner: bool) -> void:
	_cheer_height = 0.45 if is_winner else 0.25
	_move_jaws(0.35, 0.3)
	if is_winner:
		_crown = CROWN.instantiate()
		_crown.position = Vector3(0.0, 0.6, 0.42)
		_head.add_child(_crown)


func has_crown() -> bool:
	return _crown != null


func _move_jaws(angle: float, time: float) -> void:
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_head.get_node(^"JawL"), "rotation:y", angle, time)
	tween.tween_property(_head.get_node(^"JawR"), "rotation:y", -angle, time)
	await tween.finished


func _create_part(scene: PackedScene) -> Node3D:
	var part: Node3D = scene.instantiate()
	for node: Node in part.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node
		match mesh.material_override.resource_name:
			"skin":
				mesh.material_override = Palette.material(_color)
			"skin_dark":
				mesh.material_override = Palette.material(_color.darkened(0.25))
	return part
