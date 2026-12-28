## A standing crocodile of loose parts: base, 0 to 12 pieces, head. The origin lies at
## its feet; it grows towards -Z, so upwards on the screen.
extends Node3D

const BASES: Array[PackedScene] = [
	preload("res://scenes/crocodile/base_0.scn"), preload("res://scenes/crocodile/base_1.scn")
]
const HEADS: Array[PackedScene] = [
	preload("res://scenes/crocodile/head_0.scn"), preload("res://scenes/crocodile/head_1.scn")
]
const PIECE: PackedScene = preload("res://scenes/crocodile/piece.scn")
const MEDAL: PackedScene = preload("res://scenes/crocodile/medal.scn")

const MAX_LENGTH: float = 6.1
const BASE_LENGTH: float = 1.2
const HEAD_LENGTH: float = 1.72
const MAX_PIECE_LENGTH: float = 0.55
const MOUTH_REST: float = -0.12
const MOUTH_CLOSED: float = -0.26
const MOUTH_OPEN: float = 0.3

## The crocodile whose turn it is moves along happily.
var active: bool = false
var pieces: Array[Node3D] = []

var _body: Node3D = Node3D.new()
## The models are drawn upright, with x to the right and y up on the screen.
var _figure: Node3D = Node3D.new()
var _head: Node3D
var _medal: Node3D
var _piece_length: float = MAX_PIECE_LENGTH
var _mouth_angle: float = MOUTH_REST
var _time: float = 0.0
var _cheer_height: float = 0.0


## Longest possible piece, so that this number of pieces still fits on the screen.
static func piece_length_for(count: int) -> float:
	return minf(MAX_PIECE_LENGTH, (MAX_LENGTH - BASE_LENGTH - HEAD_LENGTH) / maxf(1.0, count))


func setup(player: int) -> void:
	add_child(_body)
	_figure.rotation.x = -PI / 2.0
	# Both crocodiles look at the board in the middle.
	_figure.scale.x = 1.0 if player == 0 else -1.0
	_body.add_child(_figure)
	_figure.add_child(BASES[player].instantiate())
	_head = HEADS[player].instantiate()
	_head.position.y = BASE_LENGTH
	_figure.add_child(_head)
	_set_mouth(MOUTH_REST)


func _process(delta: float) -> void:
	_time += delta
	var sway: float = sin(_time * 3.0) * 0.07 if active else 0.0
	_head.rotation.z = lerpf(_head.rotation.z, sway, minf(1.0, delta * 6.0))
	_body.position.y = absf(sin(_time * 5.0)) * _cheer_height
	_body.position.x = sin(_time * 5.0) * _cheer_height * 0.15


func length() -> float:
	return BASE_LENGTH + pieces.size() * _piece_length + HEAD_LENGTH


func mouth_position() -> Vector3:
	return _head.to_global(Vector3(0.1, 1.15, 0.5))


func open_mouth() -> void:
	await _move_mouth(MOUTH_OPEN, 0.2)


## Closes the mouth with a few happy bites.
func chew() -> void:
	for bite: int in 2:
		await _move_mouth(MOUTH_CLOSED, 0.09)
		await _move_mouth(MOUTH_OPEN * 0.5, 0.09)
	await _move_mouth(MOUTH_REST, 0.12)


func add_piece() -> void:
	var piece: Node3D = PIECE.instantiate()
	piece.position = _head.position
	piece.scale = Vector3(0.7, 0.05, 0.7)
	_figure.add_child(piece)
	pieces.append(piece)


## Takes off the piece below the head and hands it over.
func release_piece(new_parent: Node3D) -> Node3D:
	var piece: Node3D = pieces.pop_back()
	piece.reparent(new_parent)
	return piece


## Puts all parts in place. Both crocodiles use the same piece length, so their
## lengths can be compared.
func arrange(piece_length: float) -> void:
	_piece_length = piece_length
	var tween: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var y: float = BASE_LENGTH
	for piece: Node3D in pieces:
		var size: Vector3 = Vector3(1.0, piece_length / MAX_PIECE_LENGTH, 1.0)
		tween.tween_property(piece, "position", Vector3(0.0, y, 0.0), 0.35)
		tween.tween_property(piece, "scale", size, 0.35)
		y += piece_length
	tween.tween_property(_head, "position", Vector3(0.0, y, 0.0), 0.35)
	await tween.finished


func shake_head() -> void:
	var tween: Tween = create_tween()
	for angle: float in [0.22, -0.22, 0.18, -0.18, 0.0]:
		tween.tween_property(_body, "rotation:y", angle * 0.2, 0.14)
		tween.parallel().tween_property(_head, "rotation:z", angle, 0.14)
	await tween.finished


func hop_piece(index: int) -> void:
	var piece: Node3D = pieces[index]
	var tween: Tween = create_tween()
	tween.tween_property(piece, "scale:x", 1.35, 0.15).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(piece, "position:z", 0.3, 0.15)
	tween.tween_property(piece, "scale:x", 1.0, 0.2).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(piece, "position:z", 0.0, 0.2)
	await tween.finished


func cheer(is_winner: bool) -> void:
	_cheer_height = 0.45 if is_winner else 0.25
	_move_mouth(MOUTH_OPEN * 0.7, 0.3)
	if is_winner:
		_medal = MEDAL.instantiate()
		_medal.position = Vector3(0.0, -0.3, 0.55)
		_head.add_child(_medal)


func has_medal() -> bool:
	return _medal != null


func _move_mouth(angle: float, time: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_method(_set_mouth, _mouth_angle, angle, time)
	await tween.finished


func _set_mouth(angle: float) -> void:
	_mouth_angle = angle
	(_head.get_node(^"Jaw") as Node3D).rotation.z = -angle
	# The inside of the mouth must not show past the lower jaw.
	(_head.get_node(^"Mouth") as Node3D).scale.x = clampf(remap(angle, -0.26, 0.05, 0.35, 1.0), 0.35, 1.0)
