## Plays a whole game in the real scene by touching the screen, also in wrong places,
## and checks that the view follows the rules. Run through test.sh.
##   -- --computer             plays against the computer instead of with two players
##   -- --screenshots=FOLDER   also saves pictures (needs a virtual screen)
extends SceneTree

const Rules := preload("res://scripts/rules/game_rules.gd")
const Game := preload("res://scripts/view/game.gd")
const CrocodileView := preload("res://scripts/view/crocodile_view.gd")

const GAME_SEED: int = 11
## Height of a Pixel 8 screen, held sideways.
const SCREEN_HEIGHT_MM: float = 64.0
const MIN_TOUCH_MM: float = 15.0

var _game: Game
var _failures: int = 0
var _random: RandomNumberGenerator = RandomNumberGenerator.new()
var _screenshots: String = ""
var _with_computer: bool = false
var _settings_path: String = "user://test_playthrough_together.cfg"


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--screenshots="):
			_screenshots = argument.trim_prefix("--screenshots=")
		if argument == "--computer":
			_with_computer = true
			_settings_path = "user://test_playthrough_computer.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_settings_path))
	_random.seed = 1
	_run()


func _run() -> void:
	# The shape of a Pixel 8 screen; without a display Godot starts with another one.
	root.size = Vector2i(1200, 540)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	_game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_game.first_seed = GAME_SEED
	_game.settings_path = _settings_path
	root.add_child(_game)
	await _wait(0.5)
	_touch(Vector3(-5.8, 0.0, 0.0))
	_check(_game.choosing, "only the two pictures start a game")
	Engine.time_scale = 8.0 if not _screenshots.is_empty() else 20.0
	if _with_computer:
		await _run_with_computer()
	else:
		await _run_together()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_settings_path))
	print("Playthrough %s: %d failures" % ["with computer" if _with_computer else "together", _failures])
	if _failures == 0:
		print("PLAYTHROUGH PASSED")
	quit(0 if _failures == 0 else 1)


func _run_together() -> void:
	await _shot("choice")
	_touch(_game.choice_together.position)
	_check(not _game.choosing and not _game.against_computer, "two players start a game")
	await _wait(0.5)
	await _shot("start")
	_check_sizes()
	await _check_parent_button()
	await _play_game()
	await _shot("end")
	_check_ending()
	_touch(_game.choice_computer.position)
	_check(_game.against_computer and _game.rules.tiles_left() == 12, "a new game starts")


func _run_with_computer() -> void:
	_touch(_game.choice_computer.position)
	_check(_game.against_computer and not _game.choosing, "a game with the computer starts")
	await _play_game()
	await _shot("end_computer")
	_check_ending()
	_touch(_game.choice_together.position)
	_check(not _game.against_computer and _game.rules.tiles_left() == 12, "a new game starts")
	await _wait(0.3)
	await _check_all_lengths()


func _check_ending() -> void:
	_check(_game.choosing and _game.choice_together.visible, "a new game can be chosen")
	for player: int in 2:
		_check(_game.crocodiles[player].has_medal() == _game.rules.winners().has(player), "medal of player %d" % player)


func _play_game() -> void:
	var seen: Dictionary = {}
	for step: int in 400:
		# Tap around while the game or the computer is busy: that must not change anything.
		var spam: int = 0
		while _game.busy and not _game.choosing:
			var state: Array = _state()
			_touch(Vector3(_random.randf_range(-6.0, 3.4), 0.0, _random.randf_range(-3.0, 3.0)))
			_check(_state() == state, "a tap during an animation changes nothing")
			spam += 1
			for face: Rules.Face in [Rules.Face.TOOTHACHE, Rules.Face.LAUGHING_CROCODILE]:
				if _game.die.shown_face() == face and not seen.has("die_%d" % face):
					seen["die_%d" % face] = true
					await _shot("die_%s" % Rules.Face.keys()[face].to_lower())
			if _game._count_label.text == "3" and not seen.has("count"):
				seen["count"] = true
				await _shot("count")
			if _game.against_computer and _game.rules.current_player == 1 and _game.rules.phase == Rules.Phase.PICK and not seen.has("computer"):
				seen["computer"] = true
				await _shot("computer_turn")
			if spam > 9000:
				_check(false, "animation never ends")
				return
			await process_frame
		_check_view()
		if _game.rules.phase == Rules.Phase.GAME_OVER:
			return
		_check(not _game.against_computer or _game.rules.current_player == 0, "the computer plays its own turns")
		if _game.rules.phase == Rules.Phase.ROLL:
			var before: Rules.Phase = _game.rules.phase
			_touch(_game.tiles[_random.randi_range(0, 11)].position)
			_check(_game.rules.phase == before and not _game.busy, "no pick before rolling")
			_touch(_game.die.position + Vector3.UP * 1.5)
			_check(_game.busy, "tapping the die rolls it")
		else:
			if not seen.has(_game.die.shown_face()):
				seen[_game.die.shown_face()] = true
				await _shot("pick_%s" % Rules.Face.keys()[_game.die.shown_face()].to_lower())
			var index: int = _random.randi_range(0, 11)
			while _game.rules.tiles[index].taken:
				_touch(_game._tile_position(index))
				_check(not _game.busy, "tapping an empty place does nothing")
				index = _random.randi_range(0, 11)
			_touch(_game.tiles[index].position)
			_check(_game.busy, "tapping a tile turns it over")
			if step < 14 and not _screenshots.is_empty():
				await _wait(0.6)
				await _shot("open_%d" % step)
	_check(false, "game does not end")


func _state() -> Array:
	return [_game.rules.phase, _game.rules.current_player, _game.rules.pieces.duplicate(), _game.rules.tiles_left()]


func _check_view() -> void:
	for player: int in 2:
		_check(_game.crocodiles[player].pieces.size() == _game.rules.pieces[player], "crocodile %d has the right length" % player)
		_check(_game.crocodiles[player].length() <= CrocodileView.MAX_LENGTH + 0.001, "crocodile fits")
	for index: int in 12:
		_check(_game.tiles[index].visible != _game.rules.tiles[index].taken, "tile %d is right" % index)
	if _game.rules.phase != Rules.Phase.GAME_OVER:
		_check(_game.crocodiles[_game.rules.current_player].active, "active crocodile moves")
		_check(signf(_game.die.position.x) == (-1.0 if _game.rules.current_player == 0 else 1.0), "die lies with the player")
	if _game.rules.phase == Rules.Phase.PICK:
		var face: int = _game.die.shown_face()
		var wanted: int = _game.rules.wanted_category()
		_check(face >= 0 and (wanted == face or wanted == -1 and face >= Rules.Face.RAINBOW), "die shows what to look for")


## Tiles and buttons are at least 15 mm on a Pixel 8.
func _check_sizes() -> void:
	var mm: float = SCREEN_HEIGHT_MM / root.get_visible_rect().size.y
	var sizes: Dictionary[String, Array] = {
		"tile": [_game.tiles[5].position, Vector2(1.54, 1.62)],
		"die": [_game.die.position + Vector3.UP * 1.5, Vector2(1.7, 1.7)],
		"choice": [_game.choice_computer.position, Game.CHOICE_SIZE],
		"parent button": [_game.parent_button.position, Vector2(1.7, 1.7)],
	}
	for part: String in sizes:
		var center: Vector3 = sizes[part][0]
		var half: Vector2 = sizes[part][1] / 2.0
		var a: Vector2 = _game.camera.unproject_position(center - Vector3(half.x, 0.0, half.y))
		var b: Vector2 = _game.camera.unproject_position(center + Vector3(half.x, 0.0, half.y))
		var size: Vector2 = (b - a) * mm
		print("Touch size %s: %.1f x %.1f mm" % [part, size.x, size.y])
		_check(minf(size.x, size.y) >= MIN_TOUCH_MM, "%s is big enough" % part)


func _check_parent_button() -> void:
	_touch(_game.parent_button.position)
	await _wait(2.5)
	_check(not _game.parent_panel.visible, "settings stay closed after 2.5 seconds")
	_touch(_game.parent_button.position, false)
	await _wait(1.0)
	_check(not _game.parent_panel.visible, "letting go cancels")
	_touch(_game.parent_button.position)
	await _wait(3.2)
	_touch(_game.parent_button.position, false)
	_check(_game.parent_panel.visible, "settings open after 3 seconds")
	await _shot("settings")
	var before: Array = _state()
	_touch(_game.die.position + Vector3.UP * 1.5)
	_check(_state() == before and not _game.busy, "the game waits behind the settings")
	await _click(_game.parent_panel.get_node("%Stealing"))
	_check(not _game.rules.stealing_enabled, "stealing is off in this game")
	_check(not Game.Settings.new(_settings_path).stealing_enabled, "stealing off is saved")
	await _click(_game.parent_panel.get_node("%Stealing"))
	_check(_game.rules.stealing_enabled, "stealing is on again")
	await _click(_game.parent_panel.get_node("%Close"))
	_check(not _game.parent_panel.visible, "settings close")


## Shows every number of pieces from 0 to 12 and checks that it stays on the screen.
func _check_all_lengths() -> void:
	var screen: Rect2 = root.get_visible_rect()
	for count: int in 13:
		if count > 0:
			_game.crocodiles[0].add_piece()
			if count % 2 == 0:
				_game.crocodiles[1].add_piece()
			await _game._arrange_crocodiles()
		for crocodile: CrocodileView in _game.crocodiles:
			var top: Vector3 = crocodile.position + Vector3(0.0, 0.5, -crocodile.length())
			for point: Vector3 in [crocodile.position, top]:
				_check(screen.has_point(_game.camera.unproject_position(point)), "%d pieces fit" % count)
	await _shot("longest")


func _touch(target: Vector3, pressed: bool = true) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.position = _game.camera.unproject_position(target)
	event.pressed = pressed
	root.push_input(event, true)


func _click(control: Control) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = control.get_global_rect().get_center()
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame


## Waits in game time, so the speed of the test does not matter.
func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	if _screenshots.is_empty():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [_screenshots, shot_name])


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		if _failures <= 20:
			printerr("FAILED: " + message)
