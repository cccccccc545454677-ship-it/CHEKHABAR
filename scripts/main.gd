extends Control

const UITheme = preload("res://scripts/ui_theme.gd")

func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)

	var garden := TextureRect.new()
	garden.texture = load("res://assets/garden_bg.svg")
	garden.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	garden.stretch_mode = TextureRect.STRETCH_SCALE
	garden.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(garden)

	# لوگوی بازی در بالای صفحه
	var title_panel := PanelContainer.new()
	title_panel.anchor_left = 0.10
	title_panel.anchor_right = 0.90
	title_panel.anchor_top = 0.045
	title_panel.anchor_bottom = 0.225
	var title_style := StyleBoxFlat.new()
	title_style.bg_color = Color("#0879D8")
	title_style.border_color = Color("#FFD34E")
	title_style.set_border_width_all(6)
	title_style.set_corner_radius_all(46)
	title_style.shadow_color = Color(0, 0, 0, 0.35)
	title_style.shadow_size = 12
	title_panel.add_theme_stylebox_override("panel", title_style)
	add_child(title_panel)

	var title := Label.new()
	title.text = "چه خبر"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_shadow_color", Color("#10245B"))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 5)
	title_panel.add_child(title)

	# دکمه بزرگ و براق شروع بازی
	var start_button := Button.new()
	start_button.text = "شروع بازی"
	start_button.anchor_left = 0.20
	start_button.anchor_right = 0.80
	start_button.anchor_top = 0.285
	start_button.anchor_bottom = 0.405
	start_button.add_theme_font_size_override("font_size", 36)
	start_button.pressed.connect(_on_start_pressed)
	var start_style := StyleBoxFlat.new()
	start_style.bg_color = Color("#FFB800")
	start_style.border_color = Color("#FFF18A")
	start_style.set_border_width_all(5)
	start_style.set_corner_radius_all(48)
	start_style.shadow_color = Color(0, 0, 0, 0.4)
	start_style.shadow_size = 10
	start_button.add_theme_stylebox_override("normal", start_style)
	var start_hover := start_style.duplicate() as StyleBoxFlat
	start_hover.bg_color = Color("#FFD13A")
	start_button.add_theme_stylebox_override("hover", start_hover)
	add_child(start_button)

	# دکمه دکان در گوشه پایین چپ
	var shop_button := Button.new()
	shop_button.text = "🏪\nدکان"
	shop_button.anchor_left = 0.025
	shop_button.anchor_right = 0.255
	shop_button.anchor_top = 0.835
	shop_button.anchor_bottom = 0.975
	shop_button.add_theme_font_size_override("font_size", 25)
	shop_button.pressed.connect(_show_coin_shop)
	var shop_style := StyleBoxFlat.new()
	shop_style.bg_color = Color("#FFD21F")
	shop_style.border_color = Color("#FFF4A0")
	shop_style.set_border_width_all(5)
	shop_style.set_corner_radius_all(100)
	shop_style.shadow_color = Color(0, 0, 0, 0.35)
	shop_style.shadow_size = 8
	shop_button.add_theme_stylebox_override("normal", shop_style)
	shop_button.add_theme_color_override("font_color", Color("#2A1608"))
	add_child(shop_button)

	UITheme.apply_screen(self)
	# بازگرداندن رنگ و ظاهر اختصاصی دکمه‌های صفحه اصلی پس از اعمال تم عمومی
	start_button.add_theme_stylebox_override("normal", start_style)
	start_button.add_theme_color_override("font_color", Color("#FFFFFF"))
	shop_button.add_theme_stylebox_override("normal", shop_style)
	shop_button.add_theme_color_override("font_color", Color("#2A1608"))

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func _show_coin_shop() -> void:
	var shop := AcceptDialog.new()
	shop.title = "دکان سکه"
	shop.dialog_text = "بسته‌های سکه\n\n۱۰۰ سکه     ۱٬۰۰۰٬۰۰۰ تومان\n۵۰۰ سکه     ۵٬۰۰۰٬۰۰۰ تومان\n۱۰۰۰ سکه     ۱۰٬۰۰۰٬۰۰۰ تومان\n۵۰۰۰ سکه     ۵۰٬۰۰۰٬۰۰۰ تومان\n۱۰۰۰۰ سکه     ۱۰۰٬۰۰۰٬۰۰۰ تومان\n\nخرید واقعی هنوز فعال نشده است."
	shop.min_size = Vector2i(560, 480)
	add_child(shop)
	shop.popup_centered(Vector2i(560, 480))
