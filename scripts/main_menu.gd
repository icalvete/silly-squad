class_name MainMenu
extends Control

## Menú inicial para configurar la prueba.

const LEVELS := [
	{"name": "1. Pathfinding", "scene": "res://scenes/levels/level_pathfinding.tscn"},
	{"name": "2. Laberinto", "scene": "res://scenes/levels/level_maze.tscn"},
]

@onready var level_option: OptionButton = $VBoxContainer/LevelContainer/LevelOption
@onready var slider: HSlider = $VBoxContainer/SliderContainer/HSlider
@onready var count_label: Label = $VBoxContainer/SliderContainer/CountLabel
@onready var start_button: Button = $VBoxContainer/StartButton


func _ready() -> void:
	_setup_levels()
	slider.value_changed.connect(_on_slider_changed)
	start_button.pressed.connect(_on_start_pressed)
	_update_count_label(int(slider.value))


func _setup_levels() -> void:
	level_option.clear()
	for level in LEVELS:
		level_option.add_item(level.name)


func _on_slider_changed(value: float) -> void:
	_update_count_label(int(value))


func _update_count_label(count: int) -> void:
	if count == 1:
		count_label.text = "1 criatura"
	else:
		count_label.text = str(count) + " criaturas"


func _on_start_pressed() -> void:
	var selected_index := level_option.selected
	if selected_index < 0 or selected_index >= LEVELS.size():
		selected_index = 0

	GameConfig.creature_count = int(slider.value)
	GameConfig.current_level = selected_index
	get_tree().change_scene_to_file(LEVELS[selected_index].scene)
