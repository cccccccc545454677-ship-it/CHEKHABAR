extends Control

const UITheme = preload("res://scripts/ui_theme.gd")

const LevelProgressScript = preload("res://scripts/level_progress.gd")
const TOTAL_LEVELS := 1000
const COLUMNS := 3

func _ready() -> void:
	var background := ColorRect.new()
	background.color = UITheme.BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 14)
	root.add_theme_constant_override("margin_left", 20)
	root.add_theme_constant_override("margin_right", 20)
	root.add_theme_constant_override("margin_top", 28)
	root.add_theme_constant_override("margin_bottom", 20)
	add_child(root)

	var title := Label.new()
	title.text = "انتخاب مرحله"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	root.add_child(title)

	var note := Label.new()
	note.text = "مجموع مراحل: ۱۰۰۰"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 20)
	root.add_child(note)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)

	var unlocked_level := LevelProgressScript.get_unlocked_level()
	for level_number in range(1, TOTAL_LEVELS + 1):
		var button := Button.new()
		button.text = str(level_number)
		button.custom_minimum_size = Vector2(72, 64)
		button.add_theme_font_size_override("font_size", 20)
		button.disabled = level_number > unlocked_level
		if level_number <= unlocked_level:
			button.pressed.connect(_on_level_pressed.bind(level_number))
		grid.add_child(button)

	UITheme.apply_screen(self)

func _on_level_pressed(level_number: int) -> void:
	get_tree().root.set_meta("selected_level", level_number)
	get_tree().change_scene_to_file("res://scenes/question.tscn")
