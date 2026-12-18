extends Control

const UITheme = preload("res://scripts/ui_theme.gd")
const SETTINGS_PATH := "user://che_khabar_settings.cfg"

var sound_toggle: CheckButton

func _ready() -> void:
	var background := ColorRect.new()
	background.color = UITheme.BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "تنظیمات بازی"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	layout.add_child(title)

	var language := Label.new()
	language.text = "زبان فعلی: فارسی"
	language.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(language)

	sound_toggle = CheckButton.new()
	sound_toggle.text = "صدای بازی"
	sound_toggle.button_pressed = _load_sound_setting()
	sound_toggle.toggled.connect(_on_sound_toggled)
	layout.add_child(sound_toggle)

	var note := Label.new()
	note.text = "موسیقی در بازی وجود ندارد. صدای بازی در نسخه فعلی هنوز فعال نشده است؛ این گزینه فقط ذخیره می‌شود."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(note)

	var version := Label.new()
	version.text = "بازی چه خبر | نسخه آزمایشی"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(version)

	var back_button := Button.new()
	back_button.text = "بازگشت"
	back_button.custom_minimum_size = Vector2(0, 54)
	back_button.pressed.connect(_on_back_pressed)
	layout.add_child(back_button)

	UITheme.apply_screen(self)

func _load_sound_setting() -> bool:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		return bool(config.get_value("settings", "sound_enabled", true))
	return true

func _on_sound_toggled(enabled: bool) -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("settings", "sound_enabled", enabled)
	config.save(SETTINGS_PATH)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
