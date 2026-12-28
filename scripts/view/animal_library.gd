## Loads the animals from data/animals/ and chooses which ones take part.
extends RefCounted

const Rules := preload("res://scripts/rules/game_rules.gd")
const AnimalData := preload("res://scripts/view/animal_data.gd")

const FOLDER: String = "res://data/animals/"
const ANIMALS_PER_CATEGORY: int = 2


static func load_all() -> Dictionary[StringName, AnimalData]:
	var animals: Dictionary[StringName, AnimalData] = {}
	for file: String in ResourceLoader.list_directory(FOLDER):
		if file.ends_with(".tres"):
			var animal: AnimalData = load(FOLDER + file)
			animals[animal.id] = animal
	return animals


## Two animals of every category. With more animals available the seed decides.
static func choose(all: Dictionary[StringName, AnimalData], game_seed: int) -> Array[Rules.Animal]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = game_seed
	var chosen: Array[Rules.Animal] = []
	for category: int in Rules.Category.values():
		var ids: Array[StringName] = []
		for id: StringName in all:
			if all[id].category == category:
				ids.append(id)
		ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		for i: int in ANIMALS_PER_CATEGORY:
			var id: StringName = ids.pop_at(rng.randi_range(0, ids.size() - 1))
			chosen.append(Rules.Animal.new(id, category))
	return chosen
