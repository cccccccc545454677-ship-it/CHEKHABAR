extends Control

const UITheme = preload("res://scripts/ui_theme.gd")
const LevelProgressScript = preload("res://scripts/level_progress.gd")
const TOTAL_LEVELS := 1000
const COLUMNS := 3
const LEVELS_PER_PAGE := 100

var current_page := 0
var unlocked_level := 1
var grid: GridContainer
var page_label: Label
var previous_button: Button
var next_button: Button

func _ready() -> void:
	unlocked_level = LevelProgressScript.get_unlocked_level()

	var background := ColorRect.new()
	background.color = UITheme.BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var margins := MarginContainer.new()
	margins.add_theme_constant_override("margin_left", 18)
	margins.add_theme_constant_override("margin_right", 18)
	margins.add_theme_constant_override("margin_top", 22)
	margins.add_theme_constant_override("margin_bottom", 18)
	margins.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(margins)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margins.add_child(content)

	var title := Label.new()
	title.text = "انتخاب مرحله"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	content.add_child(title)

	var note := Label.new()
	note.text = "مجموع مراحل: ۱۰۰۰  |  بازشده: %d" % unlocked_level
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 18)
	content.add_child(note)

	var page_controls := HBoxContainer.new()
	page_controls.add_theme_constant_override("separation", 10)
	content.add_child(page_controls)

	previous_button = Button.new()
	previous_button.text = "صفحه قبل"
	previous_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous_button.custom_minimum_size.y = 48
	previous_button.pressed.connect(_on_previous_page)
	page_controls.add_child(previous_button)

	page_label = Label.new()
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_controls.add_child(page_label)

	next_button = Button.new()
	next_button.text = "صفحه بعد"
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.custom_minimum_size.y = 48
	next_button.pressed.connect(_on_next_page)
	page_controls.add_child(next_button)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)

	grid = GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)

	var back_button := Button.new()
	back_button.text = "بازگشت به صفحه اصلی"
	back_button.custom_minimum_size.y = 50
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	content.add_child(back_button)

	UITheme.apply_screen(self)
	_refresh_page()

func _refresh_page() -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()

	var first_level := current_page * LEVELS_PER_PAGE + 1
	var last_level: int = mini(first_level + LEVELS_PER_PAGE - 1, TOTAL_LEVELS)
	for level_number in range(first_level, last_level + 1):
		var button := Button.new()
		button.text = str(level_number)
		button.custom_minimum_size = Vector2(0, 58)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 19)
		button.disabled = level_number > unlocked_level
		if level_number <= unlocked_level:
			button.pressed.connect(_on_level_pressed.bind(level_number))
		grid.add_child(button)

	var total_pages := int(ceil(float(TOTAL_LEVELS) / LEVELS_PER_PAGE))
	page_label.text = "صفحه %d از %d" % [current_page + 1, total_pages]
	previous_button.disabled = current_page == 0
	next_button.disabled = (current_page + 1) * LEVELS_PER_PAGE >= unlocked_level or current_page >= total_pages - 1

func _on_previous_page() -> void:
	if current_page > 0:
		current_page -= 1
		_refresh_page()

func _on_next_page() -> void:
	var last_unlocked_page := int((unlocked_level - 1) / LEVELS_PER_PAGE)
	if current_page < last_unlocked_page:
		current_page += 1
		_refresh_page()

func _on_level_pressed(level_number: int) -> void:
	get_tree().root.set_meta("selected_level", level_number)
	get_tree().change_scene_to_file("res://scenes/question.tscn")
