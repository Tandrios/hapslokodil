## The die. It shows the face that the rules have rolled.
extends Node3D

const Rules := preload("res://scripts/rules/game_rules.gd")

const BODY: PackedScene = preload("res://scenes/world/die.scn")
const SIZE: float = 1.4
const PICTURE_SIZE: float = 1.08
const ROLL_TIME: float = 1.1
const NORMALS: Dictionary[int, Vector3] = {
	Rules.Face.LAND: Vector3.UP,
	Rules.Face.WATER: Vector3.DOWN,
	Rules.Face.AIR: Vector3.RIGHT,
	Rules.Face.RAINBOW: Vector3.LEFT,
	Rules.Face.LAUGHING_CROCODILE: Vector3.BACK,
	Rules.Face.TOOTHACHE: Vector3.FORWARD,
}
const TEXTURES: Dictionary[int, Texture2D] = {
	Rules.Face.LAND: preload("res://assets/icons/land.svg"),
	Rules.Face.WATER: preload("res://assets/icons/water.svg"),
	Rules.Face.AIR: preload("res://assets/icons/air.svg"),
	Rules.Face.RAINBOW: preload("res://assets/icons/any_animal.svg"),
	Rules.Face.LAUGHING_CROCODILE: preload("res://assets/icons/laughing_crocodile.svg"),
	Rules.Face.TOOTHACHE: preload("res://assets/icons/toothache.svg"),
}

## Moves gently to show that the die can be tapped.
var inviting: bool = false

var _cube: Node3D = Node3D.new()
var _shadow: MeshInstance3D = MeshInstance3D.new()
var _time: float = 0.0


func _ready() -> void:
	_cube.position.y = SIZE / 2.0
	add_child(_cube)
	# The real shadow of the die would cover the crocodile next to it.
	var body: Node3D = BODY.instantiate()
	(body.get_node(^"Mesh") as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cube.add_child(body)
	add_child(_create_soft_shadow())
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE * PICTURE_SIZE
	for face: int in NORMALS:
		var side: MeshInstance3D = MeshInstance3D.new()
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_texture = TEXTURES[face]
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		side.mesh = quad
		side.material_override = material
		side.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		side.transform = Transform3D(_face_basis(face), NORMALS[face] * (SIZE / 2.0 + 0.005))
		_cube.add_child(side)
	_cube.quaternion = _rotation_showing(Rules.Face.RAINBOW)


func _process(delta: float) -> void:
	_time += delta
	var strength: float = 1.0 if inviting else 0.0
	# Higher in the air gives a smaller shadow.
	_shadow.scale = Vector3.ONE * (1.0 - 0.25 * (_cube.position.y - SIZE / 2.0))
	rotation.y = lerpf(rotation.y, sin(_time * 3.0) * 0.14 * strength, minf(1.0, delta * 8.0))
	var size: float = 1.0 + (0.5 + 0.5 * sin(_time * 3.0)) * 0.05 * strength
	scale = scale.lerp(Vector3.ONE * size, minf(1.0, delta * 8.0))


func roll_to(face: int) -> void:
	var from: Quaternion = _cube.quaternion
	var to: Quaternion = _rotation_showing(face)
	var axis: Vector3 = Vector3(1.0, 0.4, 0.7).normalized()
	var turn: Callable = func(t: float) -> void:
		_cube.quaternion = Quaternion(axis, TAU * 3.0 * t) * from.slerp(to, t)
		_cube.position.y = SIZE / 2.0 + sin(PI * t) * 1.2
	var tween: Tween = create_tween()
	tween.tween_method(turn, 0.0, 1.0, ROLL_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# A small bounce, like a real die that comes to rest.
	tween.tween_property(_cube, "position:y", SIZE / 2.0 + 0.22, 0.09).set_ease(Tween.EASE_OUT)
	tween.tween_property(_cube, "position:y", SIZE / 2.0, 0.11).set_ease(Tween.EASE_IN)
	await tween.finished
	_cube.quaternion = to


func move_to(target: Vector3) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "position", target, 0.45).set_trans(Tween.TRANS_SINE)
	await tween.finished


## The face that points up. Used to test that view and rules agree.
func shown_face() -> int:
	for face: int in NORMALS:
		if (_cube.basis * NORMALS[face]).dot(Vector3.UP) > 0.99:
			return face
	return -1


func _create_soft_shadow() -> MeshInstance3D:
	var fade: GradientTexture2D = GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.offsets = [0.0, 0.62, 1.0]
	fade.gradient.colors = [Color(0.2, 0.12, 0.05, 0.45), Color(0.2, 0.12, 0.05, 0.4), Color(0.2, 0.12, 0.05, 0.0)]
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2(0.5, 0.5)
	fade.fill_to = Vector2(1.0, 0.5)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = fade
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2.ONE * SIZE * 1.4
	_shadow.mesh = plane
	_shadow.material_override = material
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow.position = Vector3(0.0, 0.03, 0.05)
	return _shadow


func _face_basis(face: int) -> Basis:
	var normal: Vector3 = NORMALS[face]
	var up: Vector3 = Vector3.UP if normal.y == 0.0 else Vector3.FORWARD
	return Basis(up.cross(normal), up, normal)


## Turns the face upwards, with its picture upright on the screen.
func _rotation_showing(face: int) -> Quaternion:
	var upright: Basis = Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP)
	return (upright * _face_basis(face).inverse()).get_rotation_quaternion()
