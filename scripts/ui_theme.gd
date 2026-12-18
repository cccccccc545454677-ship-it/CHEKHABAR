extends RefCounted
class_name CheKhabarTheme

const BACKGROUND := Color("#101827")
const SURFACE := Color("#1B2940")
const ACCENT := Color("#22C7A9")
const TEXT := Color("#F4F7FB")
const MUTED := Color("#A9B8CC")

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
	normal.corner_radius_top_left = 14
	normal.corner_radius_top_right = 14
	normal.corner_radius_bottom_left = 14
	normal.corner_radius_bottom_right = 14
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 9
	normal.content_margin_bottom = 9

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#35D9BA") if primary else Color("#293B57")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#159C86") if primary else Color("#142136")
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#273247")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", Color("#08221E") if primary else TEXT)
	button.add_theme_color_override("font_hover_color", TEXT)
	button.add_theme_color_override("font_disabled_color", MUTED)
	button.add_theme_font_size_override("font_size", maxi(button.get_theme_font_size("font_size"), 18))
