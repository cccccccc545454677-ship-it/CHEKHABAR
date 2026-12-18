extends RefCounted
class_name LevelProgress

const SAVE_PATH := "user://che_khabar_progress.cfg"
const SECTION := "progress"
const KEY := "unlocked_level"
const MAX_LEVEL := 1000

static func get_unlocked_level() -> int:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err != OK:
		return 1
	return clampi(int(config.get_value(SECTION, KEY, 1)), 1, MAX_LEVEL)

static func is_level_unlocked(level: int) -> bool:
	return level >= 1 and level <= get_unlocked_level()

static func complete_level(level: int) -> void:
	if level < 1 or level > MAX_LEVEL:
		return
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	var current := int(config.get_value(SECTION, KEY, 1))
	var next_unlocked := mini(MAX_LEVEL, maxi(current, level + 1))
	config.set_value(SECTION, KEY, next_unlocked)
	config.save(SAVE_PATH)
