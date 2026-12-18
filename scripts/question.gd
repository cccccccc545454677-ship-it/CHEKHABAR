extends Control

const UITheme = preload("res://scripts/ui_theme.gd")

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
var hint_letter_button: Button
var hint_remove_button: Button
var hint_answer_button: Button
const HINT_ONE_LETTER_COST := 20
const HINT_REMOVE_EXTRA_COST := 40
const HINT_FULL_ANSWER_COST := 100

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
	background.color = UITheme.BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margins := MarginContainer.new()
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margins.add_theme_constant_override("margin_left", 16)
	margins.add_theme_constant_override("margin_right", 16)
	margins.add_theme_constant_override("margin_top", 20)
	margins.add_theme_constant_override("margin_bottom", 24)
	scroll.add_child(margins)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 14)
	margins.add_child(layout)

	var header := _make_card()
	layout.add_child(header)
	var header_content := VBoxContainer.new()
	header_content.add_theme_constant_override("separation", 8)
	header.add_child(header_content)

	var heading := Label.new()
	heading.text = "چه خبر؟"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 30)
	header_content.add_child(heading)

	var stage_label := Label.new()
	stage_label.text = "مرحله %d از ۱۰۰۰" % current_level
	stage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_label.add_theme_font_size_override("font_size", 20)
	header_content.add_child(stage_label)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	layout.add_child(stats)

	var score_card := _make_card()
	score_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(score_card)
	score_label = Label.new()
	score_label.text = "امتیاز: " + str(LevelProgressScript.get_score())
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 19)
	score_card.add_child(score_label)

	var coins_card := _make_card()
	coins_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(coins_card)
	coins_label = Label.new()
	coins_label.text = "سکه: " + str(Economy.get_balance())
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coins_label.add_theme_font_size_override("font_size", 19)
	coins_card.add_child(coins_label)

	var shop_button := Button.new()
	shop_button.text = "فروشگاه سکه"
	shop_button.custom_minimum_size = Vector2(0, 48)
	shop_button.pressed.connect(_show_coin_shop)
	layout.add_child(shop_button)

	var prompt_card := _make_card()
	layout.add_child(prompt_card)
	var prompt_content := VBoxContainer.new()
	prompt_content.add_theme_constant_override("separation", 8)
	prompt_card.add_child(prompt_content)

	var prompt := Label.new()
	prompt.text = "حروف را مرتب کن و کلمه را بساز"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 21)
	prompt_content.add_child(prompt)

	answer_label = Label.new()
	answer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer_label.add_theme_font_size_override("font_size", 34)
	answer_label.add_theme_color_override("font_color", UITheme.ACCENT)
	prompt_content.add_child(answer_label)
	_update_answer_display()

	var letters_card := _make_card()
	layout.add_child(letters_card)
	var letters_content := VBoxContainer.new()
	letters_content.add_theme_constant_override("separation", 10)
	letters_card.add_child(letters_content)

	var letters_title := Label.new()
	letters_title.text = "حروف را لمس کن یا روی آن‌ها بکش"
	letters_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letters_title.add_theme_font_size_override("font_size", 20)
	letters_content.add_child(letters_title)

	var wheel := Control.new()
	wheel.custom_minimum_size = Vector2(300, 300)
	wheel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	letters_content.add_child(wheel)

	var circle := Panel.new()
	circle.position = Vector2(10, 10)
	circle.size = Vector2(280, 280)
	var circle_style := StyleBoxFlat.new()
	circle_style.bg_color = Color("#A95D26")
	circle_style.border_color = Color("#E7B45A")
	circle_style.set_border_width_all(5)
	circle_style.set_corner_radius_all(140)
	circle.add_theme_stylebox_override("panel", circle_style)
	wheel.add_child(circle)

	var letter_count := maxi(1, target_letters.size())
	for index in range(target_letters.size()):
		var letter := str(target_letters[index])
		var button := Button.new()
		button.text = letter
		button.size = Vector2(66, 66)
		button.add_theme_font_size_override("font_size", 29)
		var angle := -PI / 2.0 + (TAU * float(index) / float(letter_count))
		button.position = Vector2(150 + cos(angle) * 92 - 33, 150 + sin(angle) * 92 - 33)
		wheel.add_child(button)
		letter_buttons.append(button)

	var hints_card := _make_card()
	layout.add_child(hints_card)
	var hints_content := VBoxContainer.new()
	hints_content.add_theme_constant_override("separation", 9)
	hints_card.add_child(hints_content)

	var hints_title := Label.new()
	hints_title.text = "راهنماها"
	hints_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hints_title.add_theme_font_size_override("font_size", 21)
	hints_content.add_child(hints_title)

	hint_letter_button = Button.new()
	hint_letter_button.text = "نمایش یک حرف  |  ۲۰ سکه"
	hint_letter_button.custom_minimum_size.y = 50
	hint_letter_button.pressed.connect(_use_one_letter_hint)
	hints_content.add_child(hint_letter_button)

	hint_remove_button = Button.new()
	hint_remove_button.text = "حذف حروف اضافی  |  ۴۰ سکه"
	hint_remove_button.custom_minimum_size.y = 50
	hint_remove_button.pressed.connect(_use_remove_extra_hint)
	hints_content.add_child(hint_remove_button)

	hint_answer_button = Button.new()
	hint_answer_button.text = "نمایش پاسخ کامل  |  ۱۰۰ سکه"
	hint_answer_button.custom_minimum_size.y = 50
	hint_answer_button.pressed.connect(_use_full_answer_hint)
	hints_content.add_child(hint_answer_button)

	var check_button := Button.new()
	check_button.text = "بررسی جواب"
	check_button.custom_minimum_size = Vector2(0, 60)
	check_button.add_theme_font_size_override("font_size", 23)
	check_button.pressed.connect(_check_answer)
	layout.add_child(check_button)

	var reset_button := Button.new()
	reset_button.text = "پاک کردن پاسخ"
	reset_button.custom_minimum_size = Vector2(0, 50)
	reset_button.pressed.connect(_reset_answer)
	layout.add_child(reset_button)

	status_label = Label.new()
	status_label.text = "راهنما: " + target_hint
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 18)
	layout.add_child(status_label)

	next_button = Button.new()
	next_button.text = "ادامه"
	next_button.custom_minimum_size = Vector2(0, 58)
	next_button.add_theme_font_size_override("font_size", 23)
	next_button.visible = false
	next_button.pressed.connect(_on_next_pressed)
	layout.add_child(next_button)

	var levels_button := Button.new()
	levels_button.text = "بازگشت به انتخاب مرحله"
	levels_button.custom_minimum_size = Vector2(0, 50)
	levels_button.pressed.connect(_on_levels_pressed)
	layout.add_child(levels_button)

	UITheme.apply_screen(self)
	_refresh_hint_buttons()

func _make_card() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UITheme.SURFACE
	style.corner_radius_top_left = 16
	style.corner_radius_top_right = 16
	style.corner_radius_bottom_left = 16
	style.corner_radius_bottom_right = 16
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _refresh_hint_buttons() -> void:
	var letter_used := Economy.has_transaction("hint_letter_level_" + str(current_level))
	var remove_used := Economy.has_transaction("hint_remove_level_" + str(current_level))
	var answer_used := Economy.has_transaction("hint_answer_level_" + str(current_level))

	hint_letter_button.disabled = level_completed or letter_used
	hint_remove_button.disabled = level_completed or remove_used
	hint_answer_button.disabled = level_completed or answer_used

	hint_letter_button.text = "نمایش یک حرف  |  استفاده شد" if letter_used else "نمایش یک حرف  |  ۲۰ سکه"
	hint_remove_button.text = "حذف حروف اضافی  |  استفاده شد" if remove_used else "حذف حروف اضافی  |  ۴۰ سکه"
	hint_answer_button.text = "نمایش پاسخ کامل  |  استفاده شد" if answer_used else "نمایش پاسخ کامل  |  ۱۰۰ سکه"

func _use_one_letter_hint() -> void:
	if level_completed:
		return
	var index := selected_letters.size()
	if index >= target_answer.length():
		status_label.text = "جای خالی باقی نمانده است."
		return

	# راهنمای حرف فقط وقتی اجرا شود که حروف قبلی، ابتدای پاسخ درست باشند.
	for i in range(selected_letters.size()):
		if selected_letters[i] != target_answer.substr(i, 1):
			status_label.text = "اول حروف اشتباه را پاک کن، سپس از این راهنما استفاده کن."
			return

	var wanted := target_answer.substr(index, 1)
	var matching_button: Button
	for button in letter_buttons:
		if not button.disabled and button.text == wanted:
			matching_button = button
			break
	if matching_button == null:
		status_label.text = "حرف موردنیاز در حروف باقی‌مانده پیدا نشد."
		return

	var id := "hint_letter_level_" + str(current_level)
	if not Economy.spend_coins(HINT_ONE_LETTER_COST, id):
		status_label.text = "سکه کافی نیست یا این راهنما قبلاً استفاده شده است."
		return

	selected_letters.append(wanted)
	matching_button.disabled = true
	coins_label.text = "سکه: " + str(Economy.get_balance())
	_update_answer_display()
	status_label.text = "یک حرف نمایش داده شد."
	_refresh_hint_buttons()

func _use_remove_extra_hint() -> void:
	if level_completed:
		return
	var id := "hint_remove_level_" + str(current_level)
	if not Economy.spend_coins(HINT_REMOVE_EXTRA_COST, id):
		status_label.text = "سکه کافی نیست یا این راهنما قبلاً استفاده شده است."
		return
	var needed := {}
	for index in range(target_answer.length()):
		var letter := target_answer.substr(index, 1)
		needed[letter] = int(needed.get(letter, 0)) + 1
	for chosen in selected_letters:
		needed[chosen] = int(needed.get(chosen, 0)) - 1
	for button in letter_buttons:
		if button.disabled:
			continue
		var letter := button.text
		if int(needed.get(letter, 0)) > 0:
			needed[letter] = int(needed[letter]) - 1
		else:
			button.disabled = true
	coins_label.text = "سکه: " + str(Economy.get_balance())
	status_label.text = "حروف اضافی حذف شدند."
	_refresh_hint_buttons()

func _use_full_answer_hint() -> void:
	if level_completed:
		return
	var id := "hint_answer_level_" + str(current_level)
	if not Economy.spend_coins(HINT_FULL_ANSWER_COST, id):
		status_label.text = "سکه کافی نیست یا این راهنما قبلاً استفاده شده است."
		return
	selected_letters.clear()
	for index in range(target_answer.length()):
		selected_letters.append(target_answer.substr(index, 1))
	for button in letter_buttons:
		button.disabled = true
	coins_label.text = "سکه: " + str(Economy.get_balance())
	_update_answer_display()
	_complete_current_level("پاسخ کامل نمایش داده شد؛ مرحله حل شد.")
	_refresh_hint_buttons()

func _complete_current_level(message: String) -> void:
	if level_completed:
		return
	var newly_completed := Economy.complete_level(current_level)
	if not newly_completed:
		status_label.text = "ثبت مرحله ناموفق بود؛ دوباره تلاش کن."
		return
	level_completed = true
	status_label.text = "تبریک! پایان مرحله %d\nبسیار عالی!\n%s\nجایزه: ۱۰ سکه و ۱۰ امتیاز" % [current_level, message]
	score_label.text = "امتیاز: " + str(LevelProgressScript.get_score())
	coins_label.text = "سکه: " + str(Economy.get_balance())
	if current_level < 1000:
		next_button.visible = true
	else:
		status_label.text = "تبریک! همه ۱۰۰۰ مرحله را تمام کردی.\nجایزه: ۱۰ سکه و ۱۰ امتیاز"

var drag_active := false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			drag_active = true
			_select_letter_at(event.position)
		else:
			drag_active = false
	elif event is InputEventScreenDrag and drag_active:
		_select_letter_at(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_active = true
			_select_letter_at(event.position)
		else:
			drag_active = false
	elif event is InputEventMouseMotion and drag_active:
		_select_letter_at(event.position)

func _select_letter_at(position: Vector2) -> void:
	for button in letter_buttons:
		if not button.disabled and button.get_global_rect().has_point(position):
			_on_letter_pressed(button.text, button)
			return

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
		_complete_current_level("آفرین! جواب درست است.")
		_refresh_hint_buttons()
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
	shop.dialog_text = ""
	shop.min_size = Vector2i(340, 520)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	shop.add_child(content)

	var balance := Label.new()
	balance.text = "موجودی فعلی: %d سکه" % Economy.get_balance()
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	balance.add_theme_font_size_override("font_size", 21)
	content.add_child(balance)

	var intro := Label.new()
	intro.text = "بسته موردنظرت را انتخاب کن"
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.add_theme_font_size_override("font_size", 18)
	content.add_child(intro)

	var packages := [
		{"coins": 100, "price": "۱٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 500, "price": "۵٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 1000, "price": "۱۰٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 5000, "price": "۵۰٬۰۰۰٬۰۰۰ تومان"},
		{"coins": 10000, "price": "۱۰۰٬۰۰۰٬۰۰۰ تومان"}
	]

	for item in packages:
		var row := _make_card()
		content.add_child(row)
		var row_layout := HBoxContainer.new()
		row_layout.add_theme_constant_override("separation", 8)
		row.add_child(row_layout)

		var package_label := Label.new()
		package_label.text = "%s سکه\n%s" % [str(item["coins"]), str(item["price"])]
		package_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		package_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		package_label.add_theme_font_size_override("font_size", 17)
		row_layout.add_child(package_label)

		var buy_button := Button.new()
		buy_button.text = "به‌زودی"
		buy_button.disabled = true
		buy_button.custom_minimum_size = Vector2(90, 48)
		row_layout.add_child(buy_button)

	var notice := Label.new()
	notice.text = "پرداخت واقعی هنوز به فروشگاه متصل نشده است.\nفعلاً خرید غیرفعال است و هیچ پولی دریافت نمی‌شود."
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_font_size_override("font_size", 15)
	content.add_child(notice)

	add_child(shop)
	shop.popup_centered()
