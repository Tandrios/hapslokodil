## Shows the game and passes taps to the rules. The rules decide, this only follows.
## One unit is about 1 cm on a Pixel 8.
extends Node3D

const Rules := preload("res://scripts/rules/game_rules.gd")
const Palette := preload("res://scripts/view/palette.gd")
const Settings := preload("res://scripts/view/settings.gd")
const AnimalData := preload("res://scripts/view/animal_data.gd")
const AnimalLibrary := preload("res://scripts/view/animal_library.gd")
const TileView := preload("res://scripts/view/tile_view.gd")
const DieView := preload("res://scripts/view/die_view.gd")
const CrocodileView := preload("res://scripts/view/crocodile_view.gd")
const ParentPanel := preload("res://scripts/view/parent_panel.gd")

const COLUMNS: int = 4
const ROWS: int = 3
const TILE_STEP: Vector2 = Vector2(1.72, 1.82)
const VIEW_SIZE: Vector2 = Vector2(14.0, 6.4)
const CROCODILE_X: float = 5.8
const CROCODILE_Z: float = 3.15
const SIDE_X: float = 4.36
const SIDE_Z: float = 1.0
const TOUCH_SIZE: float = 1.7
const WRONG_TIME: float = 2.0
const PARENT_HOLD_TIME: float = 3.0

## Set these before the scene starts to replay a game in a test.
var first_seed: int = -1
var settings_path: String = "user://settings.cfg"

var rules: Rules
var tiles: Array[TileView] = []
var crocodiles: Array[CrocodileView] = []
var die: DieView
## True while an animation runs; taps do nothing then.
var busy: bool = true

var _animals: Dictionary[StringName, AnimalData] = {}
var _settings: Settings
var _parent_touch: int = -1
var _parent_time: float = 0.0
var _time: float = 0.0
var _turn_material: StandardMaterial3D = StandardMaterial3D.new()
var _pads: Array[MeshInstance3D] = []

@onready var camera: Camera3D = %Camera
@onready var replay_button: Node3D = %Replay
@onready var parent_button: Node3D = %ParentButton
@onready var parent_panel: ParentPanel = %ParentPanel
@onready var _count_label: Label3D = %CountLabel
@onready var _pieces_root: Node3D = %Pieces


func _ready() -> void:
	_settings = Settings.new(settings_path)
	_animals = AnimalLibrary.load_all()
	parent_panel.stealing_changed.connect(_on_stealing_changed)
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()
	(%Frame as MeshInstance3D).material_override = _turn_material
	_pads = [%PadLeft, %PadRight]
	for player: int in Rules.PLAYER_COUNT:
		_pads[player].material_override = Palette.material(Palette.PLAYERS[player])
	start_game(first_seed if first_seed >= 0 else randi())


func _process(delta: float) -> void:
	_time += delta
	replay_button.scale = Vector3.ONE * (1.0 + 0.06 * sin(_time * 4.0))
	if _parent_touch >= 0:
		_parent_time += delta
		if _parent_time >= PARENT_HOLD_TIME:
			_parent_touch = -1
			parent_panel.open(_settings.stealing_enabled)
	var held: float = _parent_time / PARENT_HOLD_TIME if _parent_touch >= 0 else 0.0
	parent_button.rotation.y = -held * TAU


func _unhandled_input(event: InputEvent) -> void:
	var touch: InputEventScreenTouch = event as InputEventScreenTouch
	if touch == null:
		return
	if not touch.pressed:
		if touch.index == _parent_touch:
			_parent_touch = -1
		return
	if parent_panel.visible:
		return
	if _is_touched(touch.position, parent_button.position, Vector2.ONE * TOUCH_SIZE):
		_parent_touch = touch.index
		_parent_time = 0.0
		return
	if not busy:
		_on_tap(touch.position)


func start_game(game_seed: int) -> void:
	print("Game seed: %d" % game_seed)
	busy = true
	rules = Rules.new(
		AnimalLibrary.choose(_animals, game_seed), game_seed, _settings.stealing_enabled
	)
	for child: Node in _pieces_root.get_children():
		child.queue_free()
	tiles.clear()
	crocodiles.clear()
	replay_button.visible = false
	_count_label.visible = false
	for index: int in rules.tiles.size():
		var tile: TileView = TileView.new()
		tile.setup(_animals[rules.tiles[index].animal.id], index)
		tile.position = _tile_position(index)
		_pieces_root.add_child(tile)
		tiles.append(tile)
	for player: int in Rules.PLAYER_COUNT:
		var crocodile: CrocodileView = CrocodileView.new()
		crocodile.setup(Palette.PLAYERS[player])
		crocodile.position = Vector3(_side(player) * CROCODILE_X, 0.0, CROCODILE_Z)
		_pieces_root.add_child(crocodile)
		crocodiles.append(crocodile)
	die = DieView.new()
	die.position = _side_position(rules.current_player)
	_pieces_root.add_child(die)
	_show_turn()
	_wait_for_tap()


func _on_tap(point: Vector2) -> void:
	match rules.phase:
		Rules.Phase.ROLL:
			if _is_touched(point, die.position + Vector3.UP * DieView.SIZE, Vector2.ONE * TOUCH_SIZE):
				_play_roll()
		Rules.Phase.PICK:
			for index: int in tiles.size():
				if _is_touched(point, _tile_position(index), TILE_STEP):
					var picked: Rules.PickResult = rules.pick(index)
					if picked != null:
						_play_pick(picked)
					return
		Rules.Phase.GAME_OVER:
			if _is_touched(point, replay_button.position, Vector2.ONE * 2.6):
				start_game(randi())


func _play_roll() -> void:
	_block_taps()
	var rolled: Rules.RollResult = rules.roll()
	await die.roll_to(rolled.face)
	match rolled.effect:
		Rules.Effect.STEAL_PIECE:
			await _show_steal(rolled.player)
			await _next_turn()
		Rules.Effect.SKIP_TURN:
			await crocodiles[rolled.player].shake_head()
			await _pause(0.5)
			await _next_turn()
	_wait_for_tap()


func _play_pick(picked: Rules.PickResult) -> void:
	_block_taps()
	var tile: TileView = tiles[picked.tile_index]
	await tile.open()
	if picked.correct:
		await _pause(0.6)
		await _show_meal(tile, crocodiles[picked.player])
	else:
		await tile.wiggle()
		await _pause(WRONG_TIME - 0.6)
		await tile.close()
	if rules.phase == Rules.Phase.GAME_OVER:
		await _show_ending()
	else:
		await _next_turn()
	_wait_for_tap()


func _show_meal(tile: TileView, crocodile: CrocodileView) -> void:
	var animal: Node3D = tile.release_animal(_pieces_root)
	tile.vanish()
	crocodile.open_mouth()
	await _fly(animal, crocodile.mouth_position(), 0.35)
	animal.queue_free()
	crocodile.add_piece()
	crocodile.chew()
	await _arrange_crocodiles()
	await _pause(0.3)


func _show_steal(player: int) -> void:
	var piece: Node3D = crocodiles[1 - player].release_piece(_pieces_root)
	crocodiles[1 - player].shake_head()
	crocodiles[player].open_mouth()
	await _fly(piece, crocodiles[player].mouth_position(), 0.5)
	piece.queue_free()
	crocodiles[player].add_piece()
	crocodiles[player].chew()
	await _arrange_crocodiles()
	await _pause(0.5)


func _show_ending() -> void:
	die.visible = false
	for player: int in Rules.PLAYER_COUNT:
		crocodiles[player].active = false
		_set_turn_color(player)
		_count_label.position = _side_position(player) + Vector3.UP * 0.5
		_count_label.modulate = Palette.PLAYERS[player]
		_count_label.text = "0"
		_count_label.visible = true
		for index: int in crocodiles[player].pieces.size():
			_count_label.text = str(index + 1)
			await crocodiles[player].hop_piece(index)
			await _pause(0.2)
		await _pause(0.9)
	_count_label.visible = false
	var winners: Array[int] = rules.winners()
	for player: int in Rules.PLAYER_COUNT:
		crocodiles[player].cheer(winners.has(player))
		_pads[player].visible = winners.has(player)
	_turn_material.albedo_color = Color("ffc928")
	await _pause(1.5)
	replay_button.visible = true


func _next_turn() -> void:
	_show_turn()
	await die.move_to(_side_position(rules.current_player))


func _show_turn() -> void:
	_set_turn_color(rules.current_player)
	for player: int in Rules.PLAYER_COUNT:
		crocodiles[player].active = player == rules.current_player


func _set_turn_color(player: int) -> void:
	_turn_material.albedo_color = Palette.PLAYERS[player]
	for other: int in Rules.PLAYER_COUNT:
		_pads[other].visible = other == player


func _block_taps() -> void:
	busy = true
	die.inviting = false
	for tile: TileView in tiles:
		tile.inviting = false


func _wait_for_tap() -> void:
	busy = false
	die.inviting = rules.phase == Rules.Phase.ROLL
	for index: int in tiles.size():
		tiles[index].inviting = rules.phase == Rules.Phase.PICK and not rules.tiles[index].taken


func _arrange_crocodiles() -> void:
	var longest: int = maxi(crocodiles[0].pieces.size(), crocodiles[1].pieces.size())
	var piece_length: float = CrocodileView.piece_length_for(longest)
	crocodiles[0].arrange(piece_length)
	await crocodiles[1].arrange(piece_length)


func _fly(node: Node3D, target: Vector3, end_scale: float) -> void:
	var from: Vector3 = node.global_position
	var from_scale: Vector3 = node.scale
	var move: Callable = func(t: float) -> void:
		node.global_position = from.lerp(target, t) + Vector3.UP * sin(PI * t) * 1.5
		node.scale = from_scale.lerp(from_scale * end_scale, t)
	var tween: Tween = create_tween()
	tween.tween_method(move, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	await tween.finished


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _on_stealing_changed(enabled: bool) -> void:
	_settings.stealing_enabled = enabled
	_settings.save()
	rules.stealing_enabled = enabled


func _side(player: int) -> float:
	return -1.0 if player == 0 else 1.0


func _side_position(player: int) -> Vector3:
	return Vector3(_side(player) * SIDE_X, 0.0, SIDE_Z)


func _tile_position(index: int) -> Vector3:
	var column: float = index % COLUMNS - (COLUMNS - 1) / 2.0
	var row: float = floorf(float(index) / COLUMNS) - (ROWS - 1) / 2.0
	return Vector3(column * TILE_STEP.x, 0.0, row * TILE_STEP.y)


## Whether the screen point lies on a rectangle around a point in the world.
func _is_touched(point: Vector2, center: Vector3, size: Vector2) -> bool:
	var origin: Vector3 = camera.project_ray_origin(point)
	var direction: Vector3 = camera.project_ray_normal(point)
	var hit: Vector3 = origin + direction * ((center.y - origin.y) / direction.y)
	return absf(hit.x - center.x) <= size.x / 2.0 and absf(hit.z - center.z) <= size.y / 2.0


## Keeps the whole game in view on every screen shape.
func _fit_camera() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	camera.size = maxf(VIEW_SIZE.y, VIEW_SIZE.x * view.y / view.x)
