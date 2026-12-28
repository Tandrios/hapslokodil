## Renders the app icon from the game models. Needs a (virtual) screen:
##   xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/art/render_icon.gd
extends SceneTree

const Clay := preload("res://tools/art/clay.gd")
const Art := preload("res://tools/art/art.gd")
const FOLDER: String = "res://assets/icons/app/"


func _initialize() -> void:
	Clay.make_grain()
	var foreground: Image = await _render(_crocodile(), true)
	var background: Image = await _render(_landscape(), false)
	foreground.save_png(FOLDER + "foreground.png")
	background.save_png(FOLDER + "background.png")
	var whole: Image = background.duplicate()
	whole.convert(Image.FORMAT_RGBA8)
	whole.blend_rect(foreground, Rect2i(0, 0, 432, 432), Vector2i.ZERO)
	# Without the outer edge that Android cuts off from adaptive icons.
	whole = whole.get_region(Rect2i(66, 66, 300, 300))
	whole.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	whole.save_png(FOLDER + "icon.png")
	var silhouette: Image = foreground.duplicate()
	for y: int in 432:
		for x: int in 432:
			silhouette.set_pixel(x, y, Color(1.0, 1.0, 1.0, foreground.get_pixel(x, y).a))
	silhouette.save_png(FOLDER + "monochrome.png")
	quit()


func _crocodile() -> Node3D:
	var root_node: Node3D = Node3D.new()
	var figure: Node3D = Node3D.new()
	figure.rotation.z = -0.62
	figure.position = Vector3(-0.5, -0.62, 0.0)
	root_node.add_child(figure)
	var head: Node3D = Art.croc_head(0)
	(head.get_node(^"Jaw") as Node3D).rotation.z = -0.32
	figure.add_child(head)
	for index: int in 4:
		var piece: Node3D = Art.croc_piece(0.55, index)
		piece.position.y = -0.55 * (index + 1)
		figure.add_child(piece)
	return root_node


func _landscape() -> Node3D:
	var root_node: Node3D = Node3D.new()
	var ground: Clay = Clay.new(Clay.rrect(Vector2.ZERO, Vector2(5.0, 5.0), 0.1), 0.02, 0.05, -1.0)
	ground.add(root_node, "fbd05c", 0.4)
	ground.decal(root_node, Clay.oval(Vector2(0.75, 0.95), 0.5, 0.5), "f7a23c", 0.01, 0.2)
	ground.decal(root_node, Clay.curve([[-3, -0.9], [-1, -0.65], [0.3, -0.95], [1.4, -0.7], [3, -0.9], [3, -3, 1], [-3, -3, 1]]), "3f9fce", 0.02, 0.2)
	ground.decal(root_node, Clay.curve([[-3, -1.25], [-1.2, -1.1], [0.2, -1.3], [1.6, -1.1], [3, -1.3], [3, -3, 1], [-3, -3, 1]]), "2e84b5", 0.03, 0.2)
	return root_node


func _render(model: Node3D, transparent: bool) -> Image:
	var view: SubViewport = SubViewport.new()
	view.size = Vector2i(432, 432)
	view.transparent_bg = transparent
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	view.add_child(model)
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.3
	camera.position.z = 8.0
	view.add_child(camera)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -32.0, 0.0)
	sun.light_energy = 0.63
	sun.light_specular = 0.0
	view.add_child(sun)
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.38
	view.add_child(world)
	for frame: int in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = view.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	view.queue_free()
	return image
