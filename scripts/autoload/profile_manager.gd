extends Node
## Versioned, atomic local profile for meta-progression and settings.

const SAVE_PATH := "user://profile.json"
const TEMP_PATH := "user://profile.tmp"
const SCHEMA_VERSION := 1
const BOILERHAND_PRICE := 12

var data: Dictionary = {}


func _ready() -> void:
	load_profile()


func defaults() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"gears": 0,
		"boilerhand_unlocked": false,
		"engineer_defeated": false,
		"cat_found": false,
		"runs": 0,
		"wins": 0,
		"best_time_ms": 0,
		"screen_shake": true,
		"master_volume": 0.8,
	}


func load_profile() -> void:
	data = defaults()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		for key: Variant in parsed:
			if data.has(key):
				data[key] = parsed[key]
	migrate()


func migrate() -> void:
	data.schema_version = SCHEMA_VERSION
	data.gears = maxi(0, int(data.gears))
	data.runs = maxi(0, int(data.runs))
	data.wins = maxi(0, int(data.wins))
	data.master_volume = clampf(float(data.master_volume), 0.0, 1.0)


func save_profile() -> bool:
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write temporary profile")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	var error := DirAccess.rename_absolute(TEMP_PATH, SAVE_PATH)
	if error != OK:
		push_error("Could not finalize profile: %s" % error_string(error))
		return false
	return true


func award_run(won: bool, rooms_cleared: int, boss_progress: float, elapsed_ms: int) -> int:
	var award := 1 + int(rooms_cleared / 2.0)
	award += int(clampf(boss_progress, 0.0, 1.0) * 2.0)
	if won:
		award += 4
		data.wins = int(data.wins) + 1
		data.engineer_defeated = true
		if int(data.best_time_ms) == 0 or elapsed_ms < int(data.best_time_ms):
			data.best_time_ms = elapsed_ms
	data.runs = int(data.runs) + 1
	data.gears = int(data.gears) + award
	save_profile()
	return award


func can_buy_boilerhand() -> bool:
	return not bool(data.boilerhand_unlocked) and int(data.gears) >= BOILERHAND_PRICE


func buy_boilerhand() -> bool:
	if not can_buy_boilerhand():
		return false
	data.gears = int(data.gears) - BOILERHAND_PRICE
	data.boilerhand_unlocked = true
	return save_profile()


func reset_profile() -> void:
	data = defaults()
	save_profile()
