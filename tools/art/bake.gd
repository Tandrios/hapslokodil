## Builds all models from art.gd and saves them, so the game only has to load them.
##   godot --headless --path . --script res://tools/art/bake.gd
extends SceneTree

const Clay := preload("res://tools/art/clay.gd")
const Art := preload("res://tools/art/art.gd")
const MATERIAL_PATH: String = "res://assets/materials/clay.tres"
const GRAIN_PATH: String = "res://assets/materials/grain.res"

var _material: StandardMaterial3D
var _triangles: int = 0


func _initialize() -> void:
	Clay.make_grain()
	for folder: String in ["assets/materials", "scenes/animals", "scenes/crocodile", "scenes/tiles", "scenes/world"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + folder))
	ResourceSaver.save(Clay.grain, GRAIN_PATH, ResourceSaver.FLAG_COMPRESS)
	_material = StandardMaterial3D.new()
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.albedo_texture = load(GRAIN_PATH)
	_material.roughness = 1.0
	ResourceSaver.save(_material, MATERIAL_PATH)
	_material = load(MATERIAL_PATH)
	for animal: String in ["lion", "elephant", "shark", "octopus", "parrot", "butterfly"]:
		_bake(Callable(Art, animal).call(), "animals/" + animal)
	for player: int in 3:
		_bake(Art.croc_base(player), "crocodile/base_%d" % player)
		_bake(Art.croc_head(player), "crocodile/head_%d" % player)
	_bake(Art.croc_piece(0.55, 0), "crocodile/piece")
	_bake(Art.medal(), "crocodile/medal")
	_bake(Art.choice(1), "world/choice_together")
	_bake(Art.choice(Art.ROBOT), "world/choice_computer")
	for tile: String in ["land", "water", "air", "back"]:
		_bake(Art.tile(tile), "tiles/" + tile)
	for part: String in ["island", "board", "frame", "pad", "die"]:
		_bake(Callable(Art, part).call(), "world/" + part)
	quit()


func _bake(source: Node3D, path: String) -> void:
	_triangles = 0
	var result: Node3D = _merge(source)
	result.name = path.get_file().to_pascal_case()
	for child: Node in result.find_children("*", "", true, false):
		child.owner = result
	var scene: PackedScene = PackedScene.new()
	scene.pack(result)
	var error: Error = ResourceSaver.save(scene, "res://scenes/%s.scn" % path, ResourceSaver.FLAG_COMPRESS)
	print("%s: %d triangles, %s" % [path, _triangles, error_string(error)])
	source.free()
	result.free()


## Joins all shapes of one moving part into one mesh, with the colours in the corners.
func _merge(source: Node3D) -> Node3D:
	var result: Node3D = Node3D.new()
	if not source.name.is_empty():
		result.name = source.name
	result.transform = source.transform
	var vertices: PackedVector3Array = []
	var normals: PackedVector3Array = []
	var uvs: PackedVector2Array = []
	var colors: PackedColorArray = []
	var indices: PackedInt32Array = []
	for child: Node in source.get_children():
		var shape: MeshInstance3D = child as MeshInstance3D
		if shape == null:
			result.add_child(_merge(child))
			continue
		if shape.mesh.get_surface_count() == 0:
			continue
		var arrays: Array = shape.mesh.surface_get_arrays(0)
		var first: int = vertices.size()
		for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			vertices.append(shape.transform * vertex)
			colors.append((shape.material_override as StandardMaterial3D).albedo_color)
		normals.append_array(arrays[Mesh.ARRAY_NORMAL])
		uvs.append_array(arrays[Mesh.ARRAY_TEX_UV])
		for index: int in arrays[Mesh.ARRAY_INDEX]:
			indices.append(first + index)
	if indices.is_empty():
		return result
	var joined: Array = []
	joined.resize(Mesh.ARRAY_MAX)
	joined[Mesh.ARRAY_VERTEX] = vertices
	joined[Mesh.ARRAY_NORMAL] = normals
	joined[Mesh.ARRAY_TEX_UV] = uvs
	joined[Mesh.ARRAY_COLOR] = colors
	joined[Mesh.ARRAY_INDEX] = indices
	_triangles += indices.size() / 3
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, joined)
	mesh.surface_set_material(0, _material)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = "Mesh"
	instance.mesh = mesh
	result.add_child(instance)
	return result
