extends Control

const LevelProgressScript = preload("res://scripts/level_progress.gd")
const STAGES_PATH := "res://data/stages.json"

var selected_letters: Array[String] = []
var answer_label: Label
var status_label: Label
var letter_buttons: Array[Button] = []
var current_level := 1
var target_answer := ""
var target_letters: Array = []
var target_hint := ""
var level_completed := false
var next_button: Button
var score_label: Label
var coins_label: Label

func _ready() -> void:
	current_level = int(get_tree().root.get_meta("selected_level", 1))
	if not _load_stage():
		_show_load_error()
		return
	_build_screen()

func _load_stage() -> bool:
	if not FileAccess.file_exists(STAGES_PATH):
		push_error("فایل مراحل پیدا نشد: " + STAGES_PATH)
		return false

	var parsed = JSON.parse_string(FileAccess.get_file_as_string(STAGES_PATH))
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("stages"):
		push_error("ساختار فایل مراحل معتبر نیست.")
		return false

	for stage in parsed["stages"]:
		if int(stage.get("level", -1)) == current_level:
			target_answer = str(stage.get("answer", ""))
			target_letters = stage.get("letters", [])
			target_hint = str(stage.get("hint", ""))
			if target_answer.is_empty() or typeof(target_letters) != TYPE_ARRAY:
				return false
			if not _letters_can_make_answer():
				push_error("حروف مرحله برای ساخت پاسخ کافی نیست: " + str(current_level))
				return false
			return true

	push_error("برای این شماره هنوز سؤال ثبت نشده است: " + str(current_level))
	return false

func _letters_can_make_answer() -> bool:
	var available := {}
	for value in target_letters:
		var letter := str(value)
		available[letter] = int(available.get(letter, 0)) + 1
	for index in range(target_answer.length()):
		var letter := target_answer.substr(index, 1)
		if int(available.get(letter, 0)) <= 0:
			return false
		available[letter] = int(available[letter]) - 1
	return true

func _show_load_error() -> void:
	var message := Label.new()
	message.text = "بارگذاری مرحله با خطا روبه‌رو شد. لطفاً بازی را دوباره اجرا کن."
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(message)

func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color("#171923")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 20)
	layout.add_theme_constant_override("margin_left", 24)
	layout.add_theme_constant_override("margin_right", 24)
	layout.add_theme_constant_override("margin_top", 42)
	layout.add_theme_constant_override("margin_bottom", 32)
	add_child(layout)

	coins_label = Label.new()
	coins_label.text = "سکه: " + str(Economy.get_balance())
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coins_label.add_theme_font_size_override("font_size", 22)
	layout.add_child(coins_label)

	var shop_button := Button.new()
	shop_button.text = "فروشگاه سکه"
	shop_button.custom_minimum_size = Vector2(0, 48)
	shop_button.pressed.connect(_show_coin_shop)
	layout.add_child(shop_button)

	score_label = Label.new()
	score_label.text = "امتیاز: " + str(LevelProgressScript.get_score())
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 22)
	layout.add_child(score_label)

	var heading := Label.new()
	heading.text = "مرحله " + str(current_level)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 32)
	layout.add_child(heading)

	var prompt := Label.new()
	prompt.text = "حروف را مرتب کن و کلمه را بساز"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 23)
	layout.add_child(prompt)

	answer_label = Label.new()
	answer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer_label.add_theme_font_size_override("font_size", 38)
	layout.add_child(answer_label)
	_update_answer_display()

	var letters_grid := GridContainer.new()
	letters_grid.columns = 3
	letters_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	letters_grid.add_theme_constant_override("h_separation", 12)
	letters_grid.add_theme_constant_override("v_separation", 12)
	layout.add_child(letters_grid)

	for letter_value in target_letters:
		var letter := str(letter_value)
		var button := Button.new()
		button.text = letter
		button.custom_minimum_size = Vector2(82, 70)
		button.add_theme_font_size_override("font_size", 28)
		button.pressed.connect(_on_letter_pressed.bind(letter, button))
		letters_grid.add_child(button)
		letter_buttons.append(button)

	var check_button := Button.new()
	check_button.text = "بررسی جواب"
	check_button.custom_minimum_size = Vector2(0, 64)
	check_button.add_theme_font_size_override("font_size", 24)
	check_button.pressed.connect(_check_answer)
	layout.add_child(check_button)

	var reset_button := Button.new()
	reset_button.text = "پاک کردن"
	reset_button.custom_minimum_size = Vector2(0, 54)
	reset_button.pressed.connect(_reset_answer)
	layout.add_child(reset_button)

	status_label = Label.new()
	status_label.text = "راهنما: " + target_hint
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 19)
	layout.add_child(status_label)

	next_button = Button.new()
	next_button.text = "مرحله بعد"
	next_button.custom_minimum_size = Vector2(0, 60)
	next_button.add_theme_font_size_override("font_size", 24)
	next_button.visible = false
	next_button.pressed.connect(_on_next_pressed)
	layout.add_child(next_button)

	var levels_button := Button.new()
	levels_button.text = "بازگشت به انتخاب مرحله"
	levels_button.custom_minimum_size = Vector2(0, 52)
	levels_button.pressed.connect(_on_levels_pressed)
	layout.add_child(levels_button)

func _on_letter_pressed(letter: String, button: Button) -> void:
	if level_completed or selected_letters.size() >= target_answer.length() or button.disabled:
		return
	selected_letters.append(letter)
	button.disabled = true
	_update_answer_display()

func _update_answer_display() -> void:
	var parts: Array[String] = selected_letters.duplicate()
	for i in range(target_answer.length() - selected_letters.size()):
		parts.append("＿")
	if answer_label:
		answer_label.text = "   ".join(PackedStringArray(parts))

func _check_answer() -> void:
	if level_completed:
		return
	if selected_letters.size() != target_answer.length():
		status_label.text = "اول همه جایگاه‌ها را پر کن."
		return
	var answer := "".join(PackedStringArray(selected_letters))
	if answer == target_answer:
		level_completed = true
		status_label.text = "آفرین! جواب درست است."
		var newly_completed := LevelProgressScript.complete_level(current_level)
		if newly_completed:
			Economy.add_coins(Economy.LEVEL_REWARD, "level_reward_" + str(current_level))
		score_label.text = "امتیاز: " + str(LevelProgressScript.get_score())
		coins_label.text = "سکه: " + str(Economy.get_balance())
		if current_level < 1000:
			next_button.visible = true
		else:
			status_label.text = "تبریک! همه ۱۰۰۰ مرحله را تمام کردی."
	else:
		status_label.text = "جواب درست نیست؛ دوباره تلاش کن."

func _reset_answer() -> void:
	if level_completed:
		return
	selected_letters.clear()
	for button in letter_buttons:
		button.disabled = false
	_update_answer_display()
	status_label.text = "دوباره امتحان کن."

func _on_next_pressed() -> void:
	if not level_completed or current_level >= 1000:
		return
	get_tree().root.set_meta("selected_level", current_level + 1)
	get_tree().change_scene_to_file("res://scenes/question.tscn")

func _on_levels_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func _show_coin_shop() -> void:
	var shop := AcceptDialog.new()
	shop.title = "فروشگاه سکه"
	shop.dialog_text = "بسته‌های سکه:\n۱۰۰ سکه — ۱٬۰۰۰٬۰۰۰ تومان\n۵۰۰ سکه — ۵٬۰۰۰٬۰۰۰ تومان\n۱٬۰۰۰ سکه — ۱۰٬۰۰۰٬۰۰۰ تومان\n۵٬۰۰۰ سکه — ۵۰٬۰۰۰٬۰۰۰ تومان\n۱۰٬۰۰۰ سکه — ۱۰۰٬۰۰۰٬۰۰۰ تومان\n\nپرداخت واقعی هنوز متصل نیست؛ خرید در این نسخه انجام نمی‌شود."
	add_child(shop)
	shop.popup_centered()
