extends Node2D
## Application shell: menus, character unlock, settings, run results, and lobby trophy.

const GameWorldScene := preload("res://scripts/game/game_world.gd")
const BG := Color("171316")
const PANEL := Color("2d2525")
const BRASS := Color("d89b3c")
const CREAM := Color("f2dfb0")
const MUTED := Color("9b7f65")

var screen := "menu"
var selected_character := "brass_warden"
var world
var result_data: Dictionary = {}
var notice := ""
var notice_timer := 0.0
var buttons: Array[Dictionary] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	queue_redraw()


func _process(delta: float) -> void:
	if notice_timer > 0.0:
		notice_timer -= delta
		queue_redraw()


func _draw() -> void:
	if screen == "game":
		return
	draw_rect(Rect2(0, 0, 480, 270), BG)
	_draw_factory_backdrop()
	buttons.clear()
	match screen:
		"menu":
			_draw_menu()
		"select":
			_draw_character_select()
		"settings":
			_draw_settings()
		"results":
			_draw_results()
	if notice_timer > 0.0:
		text_center(notice, 254, 9, Color("ffcf6a"))


func _draw_factory_backdrop() -> void:
	for x in range(0, 481, 48):
		draw_line(Vector2(x, 0), Vector2(x, 270), Color("21191a"), 1)
	for y in range(6, 270, 32):
		draw_line(Vector2(0, y), Vector2(480, y), Color("20191a"), 1)
	draw_circle(Vector2(430, 38), 23, Color("2f261f"))
	draw_arc(Vector2(430, 38), 18, 0, TAU, 16, BRASS, 3)
	for i in 8:
		var a := i * TAU / 8.0
		draw_line(
			Vector2(430, 38) + Vector2.from_angle(a) * 17,
			Vector2(430, 38) + Vector2.from_angle(a) * 23,
			BRASS,
			3
		)


func _draw_menu() -> void:
	text_center("REFRACTURED", 50, 30, CREAM)
	text_center("THE FACTORY — VERSION 0.1", 70, 10, BRASS)
	button(Rect2(174, 94, 132, 28), "START RUN", "start")
	button(Rect2(174, 130, 132, 24), "SETTINGS", "settings")
	button(Rect2(174, 162, 132, 24), "QUIT", "quit")
	text_center("GEARS  %d" % int(ProfileManager.data.gears), 209, 10, Color("f0bb54"))
	if bool(ProfileManager.data.engineer_defeated):
		draw_rect(Rect2(38, 190, 68, 48), Color("35271e"), true)
		draw_rect(Rect2(38, 190, 68, 48), BRASS, false, 2)
		draw_line(Vector2(51, 221), Vector2(92, 200), Color("bfc1c2"), 7)
		draw_circle(Vector2(91, 201), 8, Color("6c7175"))
		text_at("ENGINEER", Vector2(42, 250), 8, MUTED)
	if bool(ProfileManager.data.cat_found):
		draw_circle(Vector2(412, 225), 11, Color("90938e"))
		draw_circle(Vector2(412, 211), 9, Color("a8aaa5"))
		draw_colored_polygon(
			PackedVector2Array([Vector2(404, 207), Vector2(405, 197), Vector2(411, 204)]),
			Color("8b8e89")
		)
		draw_colored_polygon(
			PackedVector2Array([Vector2(420, 207), Vector2(419, 197), Vector2(413, 204)]),
			Color("8b8e89")
		)
		draw_circle(Vector2(409, 210), 2, Color("151718"))
		draw_circle(Vector2(415, 210), 2, Color("151718"))
		text_at("SECRET FOREMAN", Vector2(374, 250), 7, MUTED)
	text_center("WASD move  •  Mouse aim/attack  •  Space ability  •  Q active", 265, 8, MUTED)


func _draw_character_select() -> void:
	text_center("SELECT CHARACTER", 28, 20, CREAM)
	character_card(Rect2(34, 52, 190, 154), "brass_warden", true)
	character_card(
		Rect2(256, 52, 190, 154), "boilerhand", bool(ProfileManager.data.boilerhand_unlocked)
	)
	button(Rect2(34, 226, 88, 24), "BACK", "back")
	if selected_character == "boilerhand" and not bool(ProfileManager.data.boilerhand_unlocked):
		button(Rect2(292, 216, 118, 32), "UNLOCK 12", "buy_boiler")
	else:
		button(Rect2(292, 216, 118, 32), "ENTER", "play")


func character_card(rect: Rect2, id: String, unlocked: bool) -> void:
	var selected := selected_character == id
	draw_rect(rect, Color("352c28") if unlocked else Color("262326"), true)
	draw_rect(rect, BRASS if selected else Color("5d4b3c"), false, 2 if selected else 1)
	var center := Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y + 45)
	if id == "brass_warden":
		draw_circle(center, 18, Color("b87934"))
		draw_rect(Rect2(center + Vector2(-15, 11), Vector2(30, 33)), Color("9a6231"), true)
		draw_line(center + Vector2(20, -8), center + Vector2(35, 40), Color("d7d9d4"), 5)
		text_center_in("BRASS WARDEN", rect, 86, 13, CREAM)
		text_center_in("STARTING CHARACTER", rect, 104, 8, BRASS)
		text_lines(
			["Piston sword combo", "Passive frontal guard", "SPACE: timed riposte", "Integrity: 4"],
			rect.position + Vector2(12, 121),
			9
		)
	else:
		draw_circle(center, 18, Color("6f5137"))
		draw_rect(Rect2(center + Vector2(-16, 10), Vector2(32, 34)), Color("a16a32"), true)
		draw_line(center + Vector2(13, 20), center + Vector2(38, 15), Color("d9ddd4"), 7)
		text_center_in("BOILERHAND", rect, 86, 13, CREAM if unlocked else MUTED)
		text_center_in("UNLOCKED" if unlocked else "LOCKED — 12 GEARS", rect, 104, 8, BRASS)
		text_lines(
			["Steamcaster cone", "Scalding buildup", "SPACE: overpressure", "Integrity: 3"],
			rect.position + Vector2(12, 121),
			9,
			CREAM if unlocked else MUTED
		)
	buttons.append({"rect": rect, "action": "select_" + id})


func _draw_settings() -> void:
	text_center("SETTINGS", 40, 24, CREAM)
	button(
		Rect2(140, 82, 200, 30),
		"SCREEN SHAKE: %s" % ("ON" if ProfileManager.data.screen_shake else "OFF"),
		"shake"
	)
	button(
		Rect2(140, 122, 200, 30),
		"VOLUME: %d%%" % int(float(ProfileManager.data.master_volume) * 100.0),
		"volume"
	)
	button(Rect2(140, 180, 200, 28), "BACK", "back_menu")
	text_center("Controller and touch controls are detected automatically.", 235, 9, MUTED)


func _draw_results() -> void:
	var won: bool = result_data.get("won", false)
	text_center(
		"FACTORY SECURED" if won else "EQUIPMENT FAILED",
		44,
		23,
		Color("ffd06a") if won else Color("e46f55")
	)
	text_center(
		(
			"%s  •  %d rooms  •  %s"
			% [
				result_data.get("character", ""),
				int(result_data.get("rooms", 0)),
				format_time(int(result_data.get("time_ms", 0)))
			]
		),
		76,
		10,
		CREAM
	)
	draw_rect(Rect2(128, 99, 224, 76), PANEL, true)
	draw_rect(Rect2(128, 99, 224, 76), Color("684c32"), false, 1)
	text_center("PERSISTENT GEARS AWARDED", 120, 10, MUTED)
	text_center("+%d" % int(result_data.get("award", 0)), 151, 28, BRASS)
	button(Rect2(112, 204, 118, 30), "AGAIN", "again")
	button(Rect2(250, 204, 118, 30), "MENU", "menu")


func button(rect: Rect2, label: String, action: String) -> void:
	draw_rect(rect, PANEL, true)
	draw_rect(rect, Color("785a37"), false, 1)
	text_center_in(label, rect, int(rect.size.y * 0.66), 11, CREAM)
	buttons.append({"rect": rect, "action": action})


func _unhandled_input(event: InputEvent) -> void:
	if screen == "game":
		if event.is_action_pressed("pause") and is_instance_valid(world):
			world.toggle_pause()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		activate_at(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		activate_at(event.position)
	elif event.is_action_pressed("ui_cancel"):
		if screen == "menu":
			get_tree().quit()
		else:
			screen = "menu"
			queue_redraw()


func activate_at(pos: Vector2) -> void:
	for info in buttons:
		if (info.rect as Rect2).has_point(pos):
			do_action(info.action)
			return


func do_action(action: String) -> void:
	match action:
		"start":
			screen = "select"
		"settings":
			screen = "settings"
		"quit":
			get_tree().quit()
		"back", "back_menu", "menu":
			screen = "menu"
		"select_brass_warden":
			selected_character = "brass_warden"
		"select_boilerhand":
			selected_character = "boilerhand"
		"buy_boiler":
			if ProfileManager.buy_boilerhand():
				notice = "BOILERHAND UNLOCKED"
			else:
				notice = "NOT ENOUGH GEARS"
			notice_timer = 2.0
		"play", "again":
			if (
				selected_character == "boilerhand"
				and not bool(ProfileManager.data.boilerhand_unlocked)
			):
				notice = "BOILERHAND IS LOCKED"
				notice_timer = 2.0
			else:
				start_run()
		"shake":
			ProfileManager.data.screen_shake = not bool(ProfileManager.data.screen_shake)
			ProfileManager.save_profile()
		"volume":
			var value := float(ProfileManager.data.master_volume) + 0.1
			if value > 1.01:
				value = 0.0
			ProfileManager.data.master_volume = value
			ProfileManager.save_profile()
	queue_redraw()


func start_run() -> void:
	if is_instance_valid(world):
		world.queue_free()
	world = GameWorldScene.new()
	world.character_id = selected_character
	world.run_ended.connect(_on_run_ended)
	add_child(world)
	screen = "game"
	queue_redraw()


func _on_run_ended(won: bool, stats: Dictionary) -> void:
	if is_instance_valid(world):
		world.queue_free()
	world = null
	var award: int = ProfileManager.award_run(
		won, int(stats.rooms), float(stats.boss_progress), int(stats.time_ms)
	)
	result_data = stats.duplicate()
	result_data.won = won
	result_data.award = award
	result_data.character = "BRASS WARDEN" if selected_character == "brass_warden" else "BOILERHAND"
	screen = "results"
	queue_redraw()


func text_at(value: String, pos: Vector2, size := 10, color := CREAM) -> void:
	draw_string(ThemeDB.fallback_font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func text_center(value: String, y: float, size := 10, color := CREAM) -> void:
	draw_string(
		ThemeDB.fallback_font, Vector2(0, y), value, HORIZONTAL_ALIGNMENT_CENTER, 480, size, color
	)


func text_center_in(value: String, rect: Rect2, local_y: float, size := 10, color := CREAM) -> void:
	draw_string(
		ThemeDB.fallback_font,
		Vector2(rect.position.x, rect.position.y + local_y),
		value,
		HORIZONTAL_ALIGNMENT_CENTER,
		rect.size.x,
		size,
		color
	)


func text_lines(lines: Array[String], start: Vector2, size := 9, color := CREAM) -> void:
	for i in lines.size():
		text_at(lines[i], start + Vector2(0, i * 12), size, color)


func format_time(ms: int) -> String:
	var total := ms / 1000
	return "%02d:%02d" % [total / 60, total % 60]
