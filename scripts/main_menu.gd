extends Control

const MAP_SCENE := "res://scenes/map.tscn"
const FUTURE_SCENE := "res://scenes/explorer_chart.tscn"

@onready var set_sail_button: Button = %SetSailButton
@onready var future_button: Button = %FutureButton
@onready var notice: Label = %Notice

func _ready() -> void:
	set_sail_button.pressed.connect(_open_scene.bind(MAP_SCENE))
	future_button.pressed.connect(_open_scene.bind(FUTURE_SCENE))
	var painted_button := future_button.duplicate(0) as Button
	painted_button.name = "PaintedPassageButton"
	painted_button.text = "Parchment Harbor · 3D"
	future_button.get_parent().add_child(painted_button)
	future_button.get_parent().move_child(painted_button, future_button.get_index() + 1)
	painted_button.pressed.connect(_open_scene.bind("res://scenes/painted_passage.tscn"))
	set_sail_button.grab_focus()

func _open_scene(path: String) -> void:
	if path.is_empty() or not ResourceLoader.exists(path):
		notice.text = "Those waters are not yet charted."
		return
	get_tree().change_scene_to_file(path)
