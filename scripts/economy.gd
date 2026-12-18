extends Node

const SAVE_PATH := "user://che_khabar_progress.cfg"
const SECTION := "economy"
const BALANCE_KEY := "coin_balance"
const TRANSACTIONS_SECTION := "coin_transactions"

const LEVEL_REWARD := 10

func get_balance() -> int:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	return maxi(0, int(config.get_value(SECTION, BALANCE_KEY, 0)))

func add_coins(amount: int, transaction_id: String) -> bool:
	if amount <= 0 or transaction_id.is_empty():
		return false
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	if bool(config.get_value(TRANSACTIONS_SECTION, transaction_id, false)):
		return false
	var balance := maxi(0, int(config.get_value(SECTION, BALANCE_KEY, 0)))
	config.set_value(SECTION, BALANCE_KEY, balance + amount)
	config.set_value(TRANSACTIONS_SECTION, transaction_id, true)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_error("ذخیره سکه‌ها ناموفق بود.")
		return false
	return true

func spend_coins(amount: int, transaction_id: String) -> bool:
	if amount <= 0 or transaction_id.is_empty():
		return false
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	if bool(config.get_value(TRANSACTIONS_SECTION, transaction_id, false)):
		return false
	var balance := maxi(0, int(config.get_value(SECTION, BALANCE_KEY, 0)))
	if balance < amount:
		return false
	config.set_value(SECTION, BALANCE_KEY, balance - amount)
	config.set_value(TRANSACTIONS_SECTION, transaction_id, true)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_error("ذخیره خرج سکه‌ها ناموفق بود.")
		return false
	return true

func has_transaction(transaction_id: String) -> bool:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	return bool(config.get_value(TRANSACTIONS_SECTION, transaction_id, false))
