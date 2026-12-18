extends RefCounted
class_name CheKhabarTheme

const BACKGROUND := Color("#7B431F")
const SURFACE := Color("#A86632")
const ACCENT := Color("#20B943")
const TEXT := Color("#FFF2CE")
const MUTED := Color("#D9C39A")

static func apply_screen(root: Control) -> void:
	for node in root.find_children("*", "Button", true, false):
		var button := node as Button
		if button:
			apply_button(button)
	for node in root.find_children("*", "Label", true, false):
		var label := node as Label
		if label:
			label.add_theme_color_override("font_color", TEXT)

static func apply_button(button: Button) -> void:
	var primary := button.text in ["شروع بازی", "بررسی جواب", "مرحله بعد"]
	var normal := StyleBoxFlat.new()
	normal.bg_color = ACCENT if primary else SURFACE
	normal.border_color = Color("#F7C65B")
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(18)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 9
	normal.content_margin_bottom = 9

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#38D65A") if primary else Color("#B9783D")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#159B35") if primary else Color("#81451F")
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#75665A")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", Color("#FFFFFF"))
	button.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	button.add_theme_color_override("font_disabled_color", MUTED)
	button.add_theme_font_size_override("font_size", maxi(button.get_theme_font_size("font_size"), 18))
