extends RefCounted
class_name LevelProgress

const SAVE_PATH := "user://che_khabar_progress.cfg"
const SECTION := "progress"
const KEY := "unlocked_level"
const SCORE_KEY := "total_score"
const COMPLETED_SECTION := "completed_levels"
const MAX_LEVEL := 1000
const POINTS_PER_LEVEL := 10

static func _load_config() -> ConfigFile:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	return config

static func get_unlocked_level() -> int:
	var config := _load_config()
	return clampi(int(config.get_value(SECTION, KEY, 1)), 1, MAX_LEVEL)

static func get_score() -> int:
	var config := _load_config()
	return maxi(0, int(config.get_value(SECTION, SCORE_KEY, 0)))

static func is_level_unlocked(level: int) -> bool:
	return level >= 1 and level <= get_unlocked_level()

static func is_level_completed(level: int) -> bool:
	var config := _load_config()
	return bool(config.get_value(COMPLETED_SECTION, str(level), false))

static func complete_level(level: int) -> bool:
	if level < 1 or level > MAX_LEVEL:
		return false

	var config := _load_config()
	if bool(config.get_value(COMPLETED_SECTION, str(level), false)):
		return false

	config.set_value(COMPLETED_SECTION, str(level), true)
	var current_unlocked := int(config.get_value(SECTION, KEY, 1))
	config.set_value(SECTION, KEY, mini(MAX_LEVEL, maxi(current_unlocked, level + 1)))

	var current_score := int(config.get_value(SECTION, SCORE_KEY, 0))
	config.set_value(SECTION, SCORE_KEY, current_score + POINTS_PER_LEVEL)
	var save_error := config.save(SAVE_PATH)
	if save_error != OK:
		push_error("ذخیره امتیاز و پیشرفت ناموفق بود.")
		return false
	return true
