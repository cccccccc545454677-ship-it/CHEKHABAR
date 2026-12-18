extends Control

const UITheme = preload("res://scripts/ui_theme.gd")
const LevelProgressScript = preload("res://scripts/level_progress.gd")
const SAVE_PATH := "user://che_khabar_progress.cfg"

var name_input: LineEdit
var info_label: Label

func _ready() -> void:
	var background := ColorRect.new()
	background.color = UITheme.BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margins := MarginContainer.new()
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margins.add_theme_constant_override("margin_left", 20)
	margins.add_theme_constant_override("margin_right", 20)
	margins.add_theme_constant_override("margin_top", 28)
	margins.add_theme_constant_override("margin_bottom", 28)
	scroll.add_child(margins)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 16)
	margins.add_child(layout)

	var title := Label.new()
	title.text = "پروفایل بازیکن"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	layout.add_child(title)

	var avatar := Label.new()
	avatar.text = "👤"
	avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar.add_theme_font_size_override("font_size", 64)
	layout.add_child(avatar)

	var profile_card := _make_card()
	layout.add_child(profile_card)
	var profile_content := VBoxContainer.new()
	profile_content.add_theme_constant_override("separation", 10)
	profile_card.add_child(profile_content)

	var name_title := Label.new()
	name_title.text = "نام بازیکن"
	name_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	profile_content.add_child(name_title)

	name_input = LineEdit.new()
	name_input.placeholder_text = "نام خود را وارد کن"
	name_input.text = _load_player_name()
	name_input.max_length = 24
	name_input.custom_minimum_size.y = 48
	name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	profile_content.add_child(name_input)

	var save_button := Button.new()
	save_button.text = "ذخیره نام"
	save_button.custom_minimum_size.y = 50
	save_button.pressed.connect(_save_player_name)
	profile_content.add_child(save_button)

	var stats_card := _make_card()
	layout.add_child(stats_card)
	var stats := VBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	stats_card.add_child(stats)

	var stats_title := Label.new()
	stats_title.text = "آمار بازی"
	stats_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_title.add_theme_font_size_override("font_size", 22)
	stats.add_child(stats_title)

	info_label = Label.new()
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.add_theme_font_size_override("font_size", 19)
	stats.add_child(info_label)
	_refresh_stats()

	var back_button := Button.new()
	back_button.text = "بازگشت به صفحه اصلی"
	back_button.custom_minimum_size.y = 54
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	layout.add_child(back_button)

	UITheme.apply_screen(self)

func _make_card() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UITheme.SURFACE
	style.corner_radius_top_left = 16
	style.corner_radius_top_right = 16
	style.corner_radius_bottom_left = 16
	style.corner_radius_bottom_right = 16
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _load_player_name() -> String:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	return str(config.get_value("profile", "player_name", "بازیکن"))

func _save_player_name() -> void:
	var player_name := name_input.text.strip_edges()
	if player_name.is_empty():
		info_label.text = "لطفاً یک نام وارد کن."
		return
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("profile", "player_name", player_name)
	var error := config.save(SAVE_PATH)
	if error != OK:
		info_label.text = "ذخیره نام ناموفق بود."
		return
	info_label.text = "نام بازیکن ذخیره شد.\n" + _stats_text()

func _stats_text() -> String:
	var completed := 0
	for level in range(1, 1001):
		if LevelProgressScript.is_level_completed(level):
			completed += 1
	return "مراحل تکمیل‌شده: %d از ۱۰۰۰\nامتیاز کل: %d\nموجودی سکه: %d" % [completed, LevelProgressScript.get_score(), Economy.get_balance()]

func _refresh_stats() -> void:
	info_label.text = _stats_text()
