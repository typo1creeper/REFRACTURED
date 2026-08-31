class_name FactoryHUD
extends Node2D

const ItemDB := preload("res://scripts/data/item_database.gd")
var world


func setup(owner_world) -> void:
	world = owner_world
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 100


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.player):
		return
	var player: RefracturedPlayer = world.player
	# Integrity plates: normal, empty, then overfix.
	for i in range(0, player.max_integrity, 2):
		var x := 8 + (i / 2) * 16
		var amount := clampi(player.integrity - i, 0, 2)
		draw_rect(Rect2(x, 7, 13, 9), Color("2c2523"), true)
		if amount > 0:
			draw_rect(Rect2(x + 1, 8, 11 if amount == 2 else 5, 7), Color("d7953d"), true)
		draw_rect(Rect2(x, 7, 13, 9), Color("f0c164"), false, 1)
	for i in player.overfix:
		var x := 8 + (player.max_integrity / 2) * 16 + i * 6
		draw_rect(Rect2(x, 8, 5, 7), Color("79c7e5"), true)
	# Character resource/ability.
	draw_rect(Rect2(8, 20, 88, 5), Color("292326"), true)
	var ability_ready := 1.0 - clampf(player.ability_cooldown / 4.0, 0.0, 1.0)
	draw_rect(Rect2(8, 20, 88 * ability_ready, 5), Color("c17a35"), true)
	if player.character_id == "boilerhand":
		draw_rect(Rect2(8, 28, 88, 4), Color("292326"), true)
		draw_rect(Rect2(8, 28, 88 * player.pressure / 100.0, 4), Color("dce3d8"), true)
	# Active item.
	var active: Dictionary = ItemDB.active(player.active_item)
	draw_rect(Rect2(381, 7, 91, 27), Color(0.08, 0.07, 0.08, 0.86), true)
	draw_circle(Vector2(394, 20), 7, active.color)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(405, 18),
		active.name,
		HORIZONTAL_ALIGNMENT_LEFT,
		64,
		7,
		Color("f0dfb3")
	)
	draw_rect(Rect2(405, 22, 61, 5), Color("31272b"), true)
	draw_rect(Rect2(405, 22, 61 * player.active_charge, 5), active.color, true)
	# Run information.
	draw_string(
		ThemeDB.fallback_font,
		Vector2(380, 47),
		"SCRAP %d" % world.scrap,
		HORIZONTAL_ALIGNMENT_LEFT,
		90,
		9,
		Color("f3c55f")
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(380, 59),
		"ROOM %d" % world.rooms_cleared,
		HORIZONTAL_ALIGNMENT_LEFT,
		90,
		8,
		Color("d0b38c")
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(380, 70),
		world.format_time(),
		HORIZONTAL_ALIGNMENT_LEFT,
		90,
		8,
		Color("d0b38c")
	)
	# Minimap.
	draw_minimap()
	# Context prompt and message.
	var prompt: String = world.current_prompt()
	if prompt != "":
		draw_rect(Rect2(92, 237, 296, 22), Color(0.06, 0.05, 0.06, 0.9), true)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(96, 252),
			prompt,
			HORIZONTAL_ALIGNMENT_CENTER,
			288,
			9,
			Color("ffe19a")
		)
	if world.message_time > 0.0:
		draw_rect(Rect2(75, 38, 330, 25), Color(0.06, 0.05, 0.06, 0.88), true)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(80, 55),
			world.message,
			HORIZONTAL_ALIGNMENT_CENTER,
			320,
			10,
			world.message_color
		)
	if world.is_paused:
		draw_rect(Rect2(0, 0, 480, 270), Color(0.02, 0.02, 0.025, 0.78), true)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(0, 120),
			"PAUSED",
			HORIZONTAL_ALIGNMENT_CENTER,
			480,
			24,
			Color("f3dfb0")
		)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(0, 145),
			"ESC / START TO CONTINUE",
			HORIZONTAL_ALIGNMENT_CENTER,
			480,
			10,
			Color("c79b58")
		)
	# Touch overlay is shown only on touchscreen devices.
	if DisplayServer.is_touchscreen_available():
		draw_touch_controls()


func draw_minimap() -> void:
	var origin := Vector2(428, 100)
	for coord: Vector2i in world.rooms:
		var room: Dictionary = world.rooms[coord]
		if not room.visited and coord != world.current_coord:
			continue
		if room.type == "secret" and not room.revealed:
			continue
		var p := origin + Vector2(coord.x, coord.y) * 7.0
		var color := Color("73553b")
		match room.type:
			"treasure":
				color = Color("e8c85e")
			"shop":
				color = Color("5fae77")
			"challenge":
				color = Color("d05c45")
			"boss":
				color = Color("b3453d")
			"secret":
				color = Color("9a76bd")
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(5, 5)), color, true)
		if coord == world.current_coord:
			draw_rect(Rect2(p - Vector2(3, 3), Vector2(7, 7)), Color.WHITE, false, 1)


func draw_touch_controls() -> void:
	draw_circle(Vector2(55, 210), 33, Color(1, 1, 1, 0.06))
	draw_circle(Vector2(330, 210), 33, Color(1, 1, 1, 0.06))
	draw_circle(Vector2(435, 199), 18, Color(0.9, 0.58, 0.2, 0.2))
	draw_circle(Vector2(435, 244), 18, Color(0.4, 0.7, 0.9, 0.2))
	draw_string(
		ThemeDB.fallback_font,
		Vector2(418, 202),
		"SKILL",
		HORIZONTAL_ALIGNMENT_CENTER,
		34,
		7,
		Color.WHITE
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(418, 247),
		"ITEM",
		HORIZONTAL_ALIGNMENT_CENTER,
		34,
		7,
		Color.WHITE
	)
