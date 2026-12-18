extends Control

const UITheme = preload("res://scripts/ui_theme.gd")

func _ready() -> void:
	# قفل‌کردن جهت نمایش روی حالت عمودی هنگام اجرای بازی در اندروید.
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	# تصویر باغ سبز؛ بدون آدم، شخصیت یا دکمه بازیکنان.
	var garden := TextureRect.new()
	garden.texture = load("res://assets/garden_bg.svg")
	garden.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	garden.stretch_mode = TextureRect.STRETCH_SCALE
	garden.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(garden)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var margins := MarginContainer.new()
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margins.add_theme_constant_override("margin_left", 22)
	margins.add_theme_constant_override("margin_right", 22)
	margins.add_theme_constant_override("margin_top", 30)
	margins.add_theme_constant_override("margin_bottom", 30)
	center.add_child(margins)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 26)
	margins.add_child(layout)

	var title_panel := PanelContainer.new()
	var title_style := StyleBoxFlat.new()
	title_style.bg_color = Color("#0879D8")
	title_style.border_color = Color("#FFD34E")
	title_style.set_border_width_all(5)
	title_style.set_corner_radius_all(34)
	title_style.content_margin_top = 12
	title_style.content_margin_bottom = 12
	title_panel.add_theme_stylebox_override("panel", title_style)
	layout.add_child(title_panel)

	var title := Label.new()
	title.text = "چه خبر"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color.WHITE)
	title_panel.add_child(title)

	var start_button := Button.new()
	start_button.text = "شروع بازی"
	start_button.custom_minimum_size = Vector2(0, 78)
	start_button.add_theme_font_size_override("font_size", 30)
	start_button.pressed.connect(_on_start_pressed)
	layout.add_child(start_button)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 240
	layout.add_child(spacer)

	var shop_button := Button.new()
	shop_button.text = "دکان"
	shop_button.custom_minimum_size = Vector2(150, 68)
	shop_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	shop_button.add_theme_font_size_override("font_size", 25)
	shop_button.pressed.connect(_show_coin_shop)
	layout.add_child(shop_button)

	UITheme.apply_screen(self)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func _show_coin_shop() -> void:
	var shop := AcceptDialog.new()
	shop.title = "دکان سکه"
	shop.dialog_text = "بسته‌های سکه\n\n۱۰۰ سکه     ۱٬۰۰۰٬۰۰۰ تومان\n۵۰۰ سکه     ۵٬۰۰۰٬۰۰۰ تومان\n۱۰۰۰ سکه     ۱۰٬۰۰۰٬۰۰۰ تومان\n۵۰۰۰ سکه     ۵۰٬۰۰۰٬۰۰۰ تومان\n۱۰۰۰۰ سکه     ۱۰۰٬۰۰۰٬۰۰۰ تومان\n\nخرید واقعی هنوز فعال نشده است."
	shop.min_size = Vector2i(560, 480)
	shop.size = Vector2i(560, 480)
	add_child(shop)
	shop.popup_centered(Vector2i(560, 480))
