## Tests every rule and exception from CLAUDE.md. Run through test.sh.
extends SceneTree

const Rules := preload("res://scripts/rules/game_rules.gd")
const ComputerPlayer := preload("res://scripts/rules/computer_player.gd")
const Settings := preload("res://scripts/view/settings.gd")
const AnimalData := preload("res://scripts/view/animal_data.gd")
const AnimalLibrary := preload("res://scripts/view/animal_library.gd")
const TestAnimals := preload("res://tests/test_animals.gd")

const CATEGORY_FACES: Dictionary[int, int] = {
	Rules.Face.LAND: Rules.Category.LAND,
	Rules.Face.WATER: Rules.Category.WATER,
	Rules.Face.AIR: Rules.Category.AIR,
}

var _failures: int = 0
var _checks: int = 0


func _initialize() -> void:
	var count: int = 0
	for method: Dictionary in get_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_"):
			var before: int = _checks
			call(method_name)
			check(_checks > before, method_name + " checked something")
			count += 1
	print("%d tests, %d checks, %d failures" % [count, _checks, _failures])
	if _failures == 0 and count > 0:
		print("TESTS PASSED")
	quit(0 if _failures == 0 and count > 0 else 1)


func check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAILED: " + message)


func new_game(game_seed: int = 1, stealing: bool = true) -> Rules:
	return Rules.new(TestAnimals.create(), game_seed, stealing)


## First tile on the board that is (or is not) of the category; -1 if there is none.
func find_tile(game: Rules, category: int, matching: bool = true) -> int:
	for i: int in game.tiles.size():
		if not game.tiles[i].taken and (game.tiles[i].animal.category == category) == matching:
			return i
	return -1


## Lets the current player take one tile of the category.
func take(game: Rules, category: int) -> void:
	game.apply_face(Rules.Face.RAINBOW)
	game.pick(find_tile(game, category))


func skip(game: Rules) -> void:
	game.apply_face(Rules.Face.TOOTHACHE)


func order(game: Rules) -> Array[StringName]:
	var ids: Array[StringName] = []
	for tile: Rules.Tile in game.tiles:
		ids.append(tile.animal.id)
	return ids


func test_setup() -> void:
	var game: Rules = new_game()
	check(game.tiles.size() == 12 and game.tiles_left() == 12, "12 closed tiles")
	check(game.pieces == [0, 0], "crocodiles start without pieces")
	check(game.current_player == 0, "player 0 (the child) starts")
	check(game.phase == Rules.Phase.ROLL, "game starts with a roll")
	check(game.winners().is_empty(), "no winner at the start")
	for animal: Rules.Animal in TestAnimals.create():
		check(order(game).count(animal.id) == 2, "%s lies there twice" % animal.id)


func test_shuffle_follows_seed() -> void:
	check(order(new_game(5)) == order(new_game(5)), "same seed gives same order")
	var orders: Dictionary = {}
	for game_seed: int in 50:
		orders[order(new_game(game_seed))] = true
	check(orders.size() >= 49, "different seeds give different orders")


func test_category_face_with_right_animal() -> void:
	for face: int in CATEGORY_FACES:
		var game: Rules = new_game()
		var rolled: Rules.RollResult = game.apply_face(face)
		check(rolled.effect == Rules.Effect.PICK_TILE, "category face asks for a tile")
		check(rolled.category == CATEGORY_FACES[face], "face asks for its own category")
		var index: int = find_tile(game, CATEGORY_FACES[face])
		var picked: Rules.PickResult = game.pick(index)
		check(picked.correct and picked.player == 0, "right animal is correct")
		check(game.pieces == [1, 0], "crocodile grows one piece")
		check(game.tiles[index].taken and game.tiles_left() == 11, "tile is taken")
		check(game.current_player == 1 and game.phase == Rules.Phase.ROLL, "other player rolls")


func test_category_face_with_wrong_animal() -> void:
	for face: int in CATEGORY_FACES:
		var game: Rules = new_game()
		var before: Array[StringName] = order(game)
		game.apply_face(face)
		var index: int = find_tile(game, CATEGORY_FACES[face], false)
		var picked: Rules.PickResult = game.pick(index)
		check(not picked.correct, "wrong animal is not correct")
		check(picked.animal == game.tiles[index].animal, "result tells which animal to show")
		check(game.pieces == [0, 0] and game.tiles_left() == 12, "nothing is gained")
		check(order(game) == before, "tile stays in the same place")
		check(game.current_player == 1 and game.phase == Rules.Phase.ROLL, "other player rolls")


func test_rainbow_accepts_every_animal() -> void:
	for category: int in Rules.Category.values():
		var game: Rules = new_game()
		var rolled: Rules.RollResult = game.apply_face(Rules.Face.RAINBOW)
		check(rolled.category == Rules.ANY_CATEGORY, "rainbow asks for any animal")
		check(game.pick(find_tile(game, category)).correct, "every animal is good")
		check(game.pieces == [1, 0], "crocodile grows one piece")


func test_laughing_crocodile_steals() -> void:
	var game: Rules = new_game()
	take(game, Rules.Category.LAND)
	var rolled: Rules.RollResult = game.apply_face(Rules.Face.LAUGHING_CROCODILE)
	check(rolled.effect == Rules.Effect.STEAL_PIECE and rolled.player == 1, "player 1 steals")
	check(game.pieces == [0, 1], "one piece moves over")
	check(game.tiles_left() == 11, "tiles do not change")
	check(game.current_player == 0 and game.phase == Rules.Phase.ROLL, "other player rolls")


func test_laughing_crocodile_is_rainbow_without_pieces() -> void:
	var game: Rules = new_game()
	take(game, Rules.Category.LAND)
	skip(game)
	# Player 0 has a piece, the opponent has none.
	var rolled: Rules.RollResult = game.apply_face(Rules.Face.LAUGHING_CROCODILE)
	check(rolled.effect == Rules.Effect.PICK_TILE, "nothing to steal: pick a tile")
	check(rolled.category == Rules.ANY_CATEGORY, "any animal is good")
	check(game.pick(find_tile(game, Rules.Category.AIR)).correct, "pick succeeds")
	check(game.pieces == [2, 0], "crocodile grows one piece")


func test_laughing_crocodile_is_rainbow_when_stealing_is_off() -> void:
	var game: Rules = new_game(1, false)
	take(game, Rules.Category.LAND)
	var rolled: Rules.RollResult = game.apply_face(Rules.Face.LAUGHING_CROCODILE)
	check(rolled.effect == Rules.Effect.PICK_TILE, "stealing is off: pick a tile")
	check(rolled.category == Rules.ANY_CATEGORY, "any animal is good")
	check(game.pieces == [1, 0], "nothing is stolen")


func test_toothache_skips_turn() -> void:
	var game: Rules = new_game()
	var rolled: Rules.RollResult = game.apply_face(Rules.Face.TOOTHACHE)
	check(rolled.effect == Rules.Effect.SKIP_TURN, "turn is skipped")
	check(game.pieces == [0, 0] and game.tiles_left() == 12, "nothing changes")
	check(game.current_player == 1 and game.phase == Rules.Phase.ROLL, "other player rolls")


func test_die_leaves_out_empty_categories() -> void:
	for face: int in CATEGORY_FACES:
		var game: Rules = new_game()
		for i: int in 4:
			check(game.available_faces().has(face), "face possible while animals are left")
			take(game, CATEGORY_FACES[face])
		check(not game.available_faces().has(face), "face impossible when animals are gone")
		check(game.available_faces().size() == 5, "other faces stay possible")
		check(game.apply_face(face) == null, "impossible face is refused")


func test_die_is_fair() -> void:
	var game: Rules = new_game(3)
	_check_fair(game, 6)
	for i: int in 4:
		take(game, Rules.Category.WATER)
	_check_fair(game, 5)


func _check_fair(game: Rules, face_count: int) -> void:
	var counts: Dictionary = {}
	var rolls: int = 1000 * face_count
	for i: int in rolls:
		var face: int = game.roll().face
		counts[face] = counts.get(face, 0) + 1
		# Undo the roll, so the board stays the same.
		game.phase = Rules.Phase.ROLL
		game.pieces = [0, 0]
	check(counts.size() == face_count, "%d different faces" % face_count)
	for face: int in counts:
		check(absi(counts[face] - 1000) < 150, "face %d comes up fairly: %d" % [face, counts[face]])


func test_impossible_actions_change_nothing() -> void:
	var game: Rules = new_game()
	check(game.pick(0) == null, "no pick before rolling")
	game.apply_face(Rules.Face.RAINBOW)
	check(game.roll() == null, "no second roll")
	check(game.pick(-1) == null and game.pick(12) == null, "no pick outside the board")
	check(game.phase == Rules.Phase.PICK and game.current_player == 0, "still the same turn")
	game.pick(4)
	check(game.pick(5) == null, "no second pick")
	game.apply_face(Rules.Face.RAINBOW)
	check(game.pick(4) == null, "no pick of a taken tile")
	check(game.phase == Rules.Phase.PICK and game.current_player == 1, "player may pick again")
	check(game.pieces == [1, 0] and game.tiles_left() == 11, "nothing else changed")


func test_game_ends_with_last_tile_and_longest_wins() -> void:
	for winner: int in 2:
		var game: Rules = new_game()
		while game.tiles_left() > 0:
			check(game.phase == Rules.Phase.ROLL, "game goes on while tiles are left")
			if game.current_player == winner:
				game.apply_face(Rules.Face.RAINBOW)
				game.pick(find_tile(game, -1, false))
			else:
				skip(game)
		check(game.phase == Rules.Phase.GAME_OVER, "game ends with the last tile")
		check(game.winners() == [winner], "longest crocodile wins")
		check(game.pieces[winner] == 12, "a crocodile can have 12 pieces")
		check(game.roll() == null and game.pick(0) == null, "nothing possible after the end")


func test_equal_length_both_win() -> void:
	var game: Rules = new_game()
	while game.tiles_left() > 0:
		game.apply_face(Rules.Face.RAINBOW)
		game.pick(find_tile(game, -1, false))
	check(game.pieces == [6, 6], "both crocodiles have 6 pieces")
	check(game.winners() == [0, 1], "both players win")


func test_animal_files() -> void:
	var all: Dictionary[StringName, AnimalData] = AnimalLibrary.load_all()
	check(all.size() >= 6, "at least six animals")
	for id: StringName in all:
		check(not id.is_empty() and all[id].model != null and all[id].sound != null, "%s is complete" % id)
	for game_seed: int in 20:
		var chosen: Array[Rules.Animal] = AnimalLibrary.choose(all, game_seed)
		var ids: Dictionary = {}
		var per_category: Array[int] = [0, 0, 0]
		for animal: Rules.Animal in chosen:
			ids[animal.id] = true
			per_category[animal.category] += 1
			check(all[animal.id].category == animal.category, "category of %s" % animal.id)
		check(ids.size() == 6 and per_category == [2, 2, 2], "two different animals per category")


func test_settings() -> void:
	var path: String = "user://test_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	check(Settings.new(path).stealing_enabled, "stealing is on by default")
	var settings: Settings = Settings.new(path)
	settings.stealing_enabled = false
	settings.save()
	check(not Settings.new(path).stealing_enabled, "setting is remembered")
	var file: ConfigFile = ConfigFile.new()
	file.load(path)
	check(file.get_value("meta", "version") == Settings.VERSION, "version is stored")
	file.set_value("meta", "version", Settings.VERSION + 1)
	file.save(path)
	check(Settings.new(path).stealing_enabled, "unknown version gives the defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_computer_uses_what_it_has_seen() -> void:
	var remembered: int = 0
	for game_seed: int in 200:
		var game: Rules = new_game(game_seed)
		var computer: ComputerPlayer = ComputerPlayer.new(game_seed)
		game.apply_face(Rules.Face.LAND)
		var seen: int = find_tile(game, Rules.Category.WATER)
		computer.observe(game.pick(seen))
		if computer.choose(game.tiles_on_board(), Rules.Category.WATER) == seen:
			remembered += 1
	# It remembers about one in three; by luck it can also find the tile.
	check(remembered > 55 and remembered < 110, "remembers about a third: %d of 200" % remembered)


func test_computer_does_not_peek() -> void:
	var right: int = 0
	for game_seed: int in 1200:
		var game: Rules = new_game(game_seed)
		var index: int = ComputerPlayer.new(game_seed + 5000).choose(game.tiles_on_board(), Rules.Category.AIR)
		if game.tiles[index].animal.category == Rules.Category.AIR:
			right += 1
	check(right > 330 and right < 470, "guesses like anyone else: %d of 1200" % right)


func test_computer_only_picks_tiles_on_the_board() -> void:
	var game: Rules = new_game()
	var computer: ComputerPlayer = ComputerPlayer.new(1)
	while game.tiles_left() > 0:
		game.apply_face(Rules.Face.RAINBOW)
		var index: int = computer.choose(game.tiles_on_board(), game.wanted_category())
		check(not game.tiles[index].taken, "tile is still there")
		computer.observe(game.pick(index))
