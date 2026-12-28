## Chooses tiles for the computer. It only knows tiles that were turned over during the
## game, and forgets some of them, so a young child can win.
extends RefCounted

const Rules := preload("res://scripts/rules/game_rules.gd")

const MEMORY_CHANCE: float = 0.35

var _known: Dictionary[int, int] = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(game_seed: int) -> void:
	_rng.seed = game_seed


## Call this for every tile that is turned over, by either player.
func observe(picked: Rules.PickResult) -> void:
	if picked.correct:
		_known.erase(picked.tile_index)
	elif _rng.randf() < MEMORY_CHANCE:
		_known[picked.tile_index] = picked.animal.category


## Chooses one of the tiles that are still on the board.
func choose(tiles_on_board: Array[int], wanted_category: int) -> int:
	var right: Array[int] = []
	var unknown: Array[int] = []
	for index: int in tiles_on_board:
		if not _known.has(index):
			unknown.append(index)
		elif _known[index] == wanted_category:
			right.append(index)
	var options: Array[int] = tiles_on_board
	if not right.is_empty():
		options = right
	elif wanted_category != Rules.ANY_CATEGORY and not unknown.is_empty():
		options = unknown
	return options[_rng.randi_range(0, options.size() - 1)]
