## The settings for the parent. Text is fine here: the child does not need this.
extends CanvasLayer

signal stealing_changed(enabled: bool)

const ON_COLOR: Color = Color("3d9b4f")
const OFF_COLOR: Color = Color("8a8f96")

@onready var _stealing: Button = %Stealing
@onready var _close: Button = %Close


func _ready() -> void:
	visible = false
	_stealing.toggled.connect(_on_stealing_toggled)
	_close.pressed.connect(hide)


func open(stealing_enabled: bool) -> void:
	_stealing.set_pressed_no_signal(stealing_enabled)
	_show_stealing(stealing_enabled)
	show()


func _on_stealing_toggled(enabled: bool) -> void:
	_show_stealing(enabled)
	stealing_changed.emit(enabled)


func _show_stealing(enabled: bool) -> void:
	_stealing.text = "Stukken van elkaar pakken: %s" % ("aan" if enabled else "uit")
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = ON_COLOR if enabled else OFF_COLOR
	style.set_corner_radius_all(16)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		_stealing.add_theme_stylebox_override(state, style)
