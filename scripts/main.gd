extends Control

const UITheme = preload("res://scripts/ui_theme.gd")

func _ready() -> void:
	# باغ ساده و روشن؛ بدون شخصیت و نوشته یا دکمه اضافی.
	var sky := ColorRect.new()
	sky.color = Color("#78DDF5")
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sky)

	var garden := ColorRect.new()
	garden.color = Color("#319B42")
	garden.anchor_left = 0.0
	garden.anchor_top = 0.58
	garden.anchor_right = 1.0
	garden.anchor_bottom = 1.0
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
	shop.dialog_text = ""
	shop.min_size = Vector2i(320, 440)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	shop.add_child(content)

	var heading := Label.new()
	heading.text = "بسته‌های سکه"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 24)
	content.add_child(heading)

	var packages := [
		{"coins": 100, "price": "۱٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 500, "price": "۵٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 1000, "price": "۱۰٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 5000, "price": "۵۰٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 10000, "price": "۱۰۰٬۰۰۰٬۰۰۰ تومان"}
	]
	for item in packages:
		var row := Label.new()
		row.text = "%s سکه     %s" % [str(item["coins"]), str(item["price"])]
		row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_theme_font_size_override("font_size", 18)
		content.add_child(row)

	var notice := Label.new()
	notice.text = "خرید واقعی هنوز فعال نشده است."
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(notice)
	add_child(shop)
	shop.popup_centered()
