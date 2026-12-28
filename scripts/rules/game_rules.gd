## The complete rules of one game, without any scenes or visuals.
## The same seed and the same picks always give the same game.
extends RefCounted

enum Category { LAND, WATER, AIR }
enum Face { LAND, WATER, AIR, RAINBOW, LAUGHING_CROCODILE, TOOTHACHE }
enum Phase { ROLL, PICK, GAME_OVER }
enum Effect { PICK_TILE, STEAL_PIECE, SKIP_TURN }

const PLAYER_COUNT: int = 2
const COPIES_PER_ANIMAL: int = 2
## Value of RollResult.category when every animal is good.
const ANY_CATEGORY: int = -1


class Animal:
	var id: StringName
	var category: Category

	func _init(animal_id: StringName, animal_category: Category) -> void:
		id = animal_id
		category = animal_category


class Tile:
	var animal: Animal
	var taken: bool = false

	func _init(tile_animal: Animal) -> void:
		animal = tile_animal


class RollResult:
	var player: int
	var face: Face
	var effect: Effect
	## The category to look for, or ANY_CATEGORY. Only meaningful for PICK_TILE.
	var category: int = ANY_CATEGORY


class PickResult:
	var player: int
	var tile_index: int
	var animal: Animal
	var correct: bool


## Tiles keep their index for the whole game; a taken tile leaves a gap.
var tiles: Array[Tile] = []
## Number of middle pieces of each crocodile.
var pieces: Array[int] = [0, 0]
var current_player: int = 0
var phase: Phase = Phase.ROLL
var stealing_enabled: bool = true

var _wanted_category: int = ANY_CATEGORY
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(animals: Array[Animal], game_seed: int, allow_stealing: bool = true) -> void:
	_rng.seed = game_seed
	stealing_enabled = allow_stealing
	for animal: Animal in animals:
		for copy: int in COPIES_PER_ANIMAL:
			tiles.append(Tile.new(animal))
	_shuffle_tiles()


## Rolls the die for the current player. Returns null when rolling is not allowed now.
func roll() -> RollResult:
	if phase != Phase.ROLL:
		return null
	var faces: Array[Face] = available_faces()
	return apply_face(faces[_rng.randi_range(0, faces.size() - 1)])


## Carries out a rolled face. Separate from roll() so tests can choose the face.
func apply_face(face: Face) -> RollResult:
	if phase != Phase.ROLL or not available_faces().has(face):
		return null
	var result: RollResult = RollResult.new()
	result.player = current_player
	result.face = face
	result.effect = Effect.PICK_TILE
	match face:
		Face.LAND:
			result.category = Category.LAND
		Face.WATER:
			result.category = Category.WATER
		Face.AIR:
			result.category = Category.AIR
		Face.LAUGHING_CROCODILE:
			if stealing_enabled and pieces[_opponent()] > 0:
				result.effect = Effect.STEAL_PIECE
		Face.TOOTHACHE:
			result.effect = Effect.SKIP_TURN

	match result.effect:
		Effect.PICK_TILE:
			_wanted_category = result.category
			phase = Phase.PICK
		Effect.STEAL_PIECE:
			pieces[_opponent()] -= 1
			pieces[current_player] += 1
			_end_turn()
		Effect.SKIP_TURN:
			_end_turn()
	return result


## Turns over one tile. Returns null, and changes nothing, when that is not possible now.
func pick(tile_index: int) -> PickResult:
	if phase != Phase.PICK or tile_index < 0 or tile_index >= tiles.size():
		return null
	var tile: Tile = tiles[tile_index]
	if tile.taken:
		return null
	var result: PickResult = PickResult.new()
	result.player = current_player
	result.tile_index = tile_index
	result.animal = tile.animal
	result.correct = _wanted_category == ANY_CATEGORY or tile.animal.category == _wanted_category
	if result.correct:
		tile.taken = true
		pieces[current_player] += 1
	_end_turn()
	return result


## The faces the die can show now: no category without animals left on the board.
func available_faces() -> Array[Face]:
	var faces: Array[Face] = []
	if _has_tiles_of(Category.LAND):
		faces.append(Face.LAND)
	if _has_tiles_of(Category.WATER):
		faces.append(Face.WATER)
	if _has_tiles_of(Category.AIR):
		faces.append(Face.AIR)
	faces.append_array([Face.RAINBOW, Face.LAUGHING_CROCODILE, Face.TOOTHACHE] as Array[Face])
	return faces


func tiles_left() -> int:
	return tiles_on_board().size()


## The places of all tiles that can still be picked.
func tiles_on_board() -> Array[int]:
	var places: Array[int] = []
	for index: int in tiles.size():
		if not tiles[index].taken:
			places.append(index)
	return places


## The category the current player has to find, or ANY_CATEGORY.
func wanted_category() -> int:
	return _wanted_category


## The winning players: one, or both when equally long. Empty while the game is running.
func winners() -> Array[int]:
	var result: Array[int] = []
	if phase != Phase.GAME_OVER:
		return result
	var longest: int = pieces.max()
	for player: int in PLAYER_COUNT:
		if pieces[player] == longest:
			result.append(player)
	return result


func _opponent() -> int:
	return 1 - current_player


func _end_turn() -> void:
	_wanted_category = ANY_CATEGORY
	if tiles_left() == 0:
		phase = Phase.GAME_OVER
		return
	current_player = _opponent()
	phase = Phase.ROLL


func _has_tiles_of(category: Category) -> bool:
	for tile: Tile in tiles:
		if not tile.taken and tile.animal.category == category:
			return true
	return false


func _shuffle_tiles() -> void:
	for i: int in range(tiles.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var swapped: Tile = tiles[i]
		tiles[i] = tiles[j]
		tiles[j] = swapped
