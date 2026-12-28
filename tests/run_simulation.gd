## Plays 1000 random games, half of them without stealing and half of them against
## the computer. Run through test.sh.
extends SceneTree

const Rules := preload("res://scripts/rules/game_rules.gd")
const ComputerPlayer := preload("res://scripts/rules/computer_player.gd")
const TestAnimals := preload("res://tests/test_animals.gd")

const GAME_COUNT: int = 1000
const MAX_TURNS: int = 10000


class GameLog:
	var error: String = ""
	var events: Array[int] = []
	var turns: int = 0
	var winners: Array[int] = []


func _initialize() -> void:
	var failures: int = 0
	var turns: Array[int] = []
	var wins: Array[int] = [0, 0]
	var ties: int = 0
	var computer_results: Array[int] = [0, 0, 0]
	for game_seed: int in GAME_COUNT:
		var played: GameLog = _play(game_seed)
		if played.error.is_empty() and _play(game_seed).events != played.events:
			played.error = "replay with the same seed is different"
		if not played.error.is_empty():
			failures += 1
			printerr("FAILED: game %d: %s" % [game_seed, played.error])
			continue
		turns.append(played.turns)
		if _with_computer(game_seed):
			computer_results[2 if played.winners.size() == 2 else played.winners[0]] += 1
		if played.winners.size() == 2:
			ties += 1
		else:
			wins[played.winners[0]] += 1
	turns.sort()
	print("%d games, %d failures" % [GAME_COUNT, failures])
	if failures == 0:
		print("Turns: min %d, median %d, max %d" % [turns[0], turns[turns.size() / 2], turns[-1]])
		print("Wins: first player %d, second player %d, both %d" % [wins[0], wins[1], ties])
		print("Against the computer: random player wins %d, computer %d, both %d" % computer_results)
		print("SIMULATION PASSED")
	quit(0 if failures == 0 else 1)


func _with_computer(game_seed: int) -> bool:
	return game_seed % 4 >= 2


## Plays one game with random taps, including taps that are not allowed.
func _play(game_seed: int) -> GameLog:
	var played: GameLog = GameLog.new()
	var game: Rules = Rules.new(TestAnimals.create(), game_seed, game_seed % 2 == 0)
	var player: RandomNumberGenerator = RandomNumberGenerator.new()
	player.seed = game_seed + 1000000
	var computer: ComputerPlayer = ComputerPlayer.new(game_seed)
	while game.phase != Rules.Phase.GAME_OVER:
		if game.phase == Rules.Phase.ROLL:
			played.turns += 1
			if played.turns > MAX_TURNS:
				played.error = "game does not end"
				return played
			played.events.append(game.roll().face)
		else:
			var index: int = player.randi_range(-1, 12)
			var computer_plays: bool = _with_computer(game_seed) and game.current_player == 1
			if computer_plays:
				index = computer.choose(game.tiles_on_board(), game.wanted_category())
			var picked: Rules.PickResult = game.pick(index)
			if picked != null:
				computer.observe(picked)
			elif computer_plays:
				played.error = "computer picked an impossible tile"
				return played
			played.events.append(index if picked != null else -2)
		if game.pieces[0] + game.pieces[1] + game.tiles_left() != 12:
			played.error = "pieces and tiles are not 12 together"
			return played
		if game.pieces.min() < 0:
			played.error = "negative number of pieces"
			return played
	played.winners = game.winners()
	if game.tiles_left() != 0 or played.winners.is_empty():
		played.error = "game ended wrongly"
	return played
