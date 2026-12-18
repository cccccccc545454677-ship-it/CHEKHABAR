extends Control

const LevelProgressScript = preload("res://scripts/level_progress.gd")
const SAMPLE_ANSWER := "سیب"
const LETTERS := ["س", "ی", "ب", "ا", "ر"]

var selected_letters: Array[String] = []
var answer_label: Label
var status_label: Label
var letter_buttons: Array[Button] = []
var current_level := 1

func _ready() -> void:
	current_level = int(get_tree().root.get_meta("selected_level", 1))
	var background := ColorRect.new()
	background.color = Color("#171923")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 24)
	layout.add_theme_constant_override("margin_left", 24)
	layout.add_theme_constant_override("margin_right", 24)
	layout.add_theme_constant_override("margin_top", 50)
	layout.add_theme_constant_override("margin_bottom", 40)
	add_child(layout)

	var heading := Label.new()
	heading.text = "مرحله " + str(current_level)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 32)
	layout.add_child(heading)

	var prompt := Label.new()
	prompt.text = "حروف را مرتب کن و کلمه را بساز"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 24)
	layout.add_child(prompt)

	answer_label = Label.new()
	answer_label.text = "＿  ＿  ＿"
	answer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer_label.add_theme_font_size_override("font_size", 42)
	layout.add_child(answer_label)

	var letters_grid := GridContainer.new()
	letters_grid.columns = 3
	letters_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	letters_grid.add_theme_constant_override("h_separation", 14)
	letters_grid.add_theme_constant_override("v_separation", 14)
	layout.add_child(letters_grid)

	for letter in LETTERS:
		var button := Button.new()
		button.text = letter
		button.custom_minimum_size = Vector2(90, 76)
		button.add_theme_font_size_override("font_size", 30)
		button.pressed.connect(_on_letter_pressed.bind(letter, button))
		letters_grid.add_child(button)
		letter_buttons.append(button)

	var check_button := Button.new()
	check_button.text = "بررسی جواب"
	check_button.custom_minimum_size = Vector2(0, 68)
	check_button.add_theme_font_size_override("font_size", 25)
	check_button.pressed.connect(_check_answer)
	layout.add_child(check_button)

	var reset_button := Button.new()
	reset_button.text = "پاک کردن"
	reset_button.custom_minimum_size = Vector2(0, 56)
	reset_button.pressed.connect(_reset_answer)
	layout.add_child(reset_button)

	status_label = Label.new()
	status_label.text = "یک کلمه سه‌حرفی بساز."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 20)
	layout.add_child(status_label)

func _on_letter_pressed(letter: String, button: Button) -> void:
	if selected_letters.size() >= 3 or button.disabled:
		return
	selected_letters.append(letter)
	button.disabled = true
	_update_answer_display()

func _update_answer_display() -> void:
	var shown := "  ".join(selected_letters)
	for i in range(3 - selected_letters.size()):
		shown += "  ＿"
	answer_label.text = shown

func _check_answer() -> void:
	if selected_letters.size() != 3:
		status_label.text = "اول سه حرف را انتخاب کن."
		return
	var answer := "".join(selected_letters)
	if answer == SAMPLE_ANSWER:
		status_label.text = "آفرین! جواب درست است."
		LevelProgressScript.complete_level(current_level)
	else:
		status_label.text = "جواب درست نیست؛ دوباره تلاش کن."

func _reset_answer() -> void:
	selected_letters.clear()
	for button in letter_buttons:
		button.disabled = false
	_update_answer_display()
	status_label.text = "دوباره امتحان کن."
