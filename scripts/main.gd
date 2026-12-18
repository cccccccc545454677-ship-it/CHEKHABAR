extends Control

const UITheme = preload("res://scripts/ui_theme.gd")

func _ready() -> void:
	var background := ColorRect.new()
	background.color = UITheme.BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var layout := VBoxContainer.new()
	layout.set_anchors_preset(Control.PRESET_CENTER)
	layout.position = Vector2(-280, -190)
	layout.size = Vector2(560, 380)
	layout.add_theme_constant_override("separation", 28)
	add_child(layout)

	var title := Label.new()
	title.text = "چه خبر"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "بازی حدس کلمات"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 26)
	layout.add_child(subtitle)

	var start_button := Button.new()
	start_button.text = "شروع بازی"
	start_button.custom_minimum_size = Vector2(0, 76)
	start_button.add_theme_font_size_override("font_size", 30)
	start_button.pressed.connect(_on_start_pressed)
	layout.add_child(start_button)

	var status := Label.new()
	status.name = "Status"
	status.text = "به بازی چه خبر خوش آمدی!"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 20)
	layout.add_child(status)
	UITheme.apply_screen(self)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")
