extends Control

const UITheme = preload("res://scripts/ui_theme.gd")

func _ready() -> void:
	var background := ColorRect.new()
	background.color = UITheme.BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	# چیدمان واکنش‌گرا؛ روی گوشی‌های باریک هم از عرض صفحه بیرون نمی‌زند.
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var margins := MarginContainer.new()
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margins.add_theme_constant_override("margin_left", 24)
	margins.add_theme_constant_override("margin_right", 24)
	margins.add_theme_constant_override("margin_top", 32)
	margins.add_theme_constant_override("margin_bottom", 32)
	center.add_child(margins)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 24)
	margins.add_child(layout)

	var title := Label.new()
	title.text = "چه خبر"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "بازی حدس کلمات"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 24)
	layout.add_child(subtitle)

	var description := Label.new()
	description.text = "۱۰۰۰ مرحله سرگرم‌کننده\nکلمه‌ها را پیدا کن و امتیاز بگیر"
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 19)
	layout.add_child(description)

	var start_button := Button.new()
	start_button.text = "شروع بازی"
	start_button.custom_minimum_size = Vector2(0, 68)
	start_button.add_theme_font_size_override("font_size", 27)
	start_button.pressed.connect(_on_start_pressed)
	layout.add_child(start_button)

	var profile_button := Button.new()
	profile_button.text = "پروفایل بازیکن"
	profile_button.custom_minimum_size = Vector2(0, 58)
	profile_button.add_theme_font_size_override("font_size", 22)
	profile_button.pressed.connect(_on_profile_pressed)
	layout.add_child(profile_button)

	var settings_button := Button.new()
	settings_button.text = "تنظیمات"
	settings_button.custom_minimum_size = Vector2(0, 58)
	settings_button.add_theme_font_size_override("font_size", 22)
	settings_button.pressed.connect(_on_settings_pressed)
	layout.add_child(settings_button)

	var status := Label.new()
	status.name = "Status"
	status.text = "به بازی چه خبر خوش آمدی!"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 18)
	layout.add_child(status)

	UITheme.apply_screen(self)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func _on_profile_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/profile.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")
