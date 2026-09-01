class_name FactoryInteractable
extends Node2D

const ItemDB := preload("res://scripts/data/item_database.gd")

var world
var kind := "passive"
var item_id := ""
var capacity := 0  # half-units
var price := 0
var consumed := false
var active_saved_charge := -1.0
var label := ""
var pulse := 0.0


func setup(owner_world, at: Vector2, object_kind: String, options := {}) -> void:
	world = owner_world
	global_position = at
	kind = object_kind
	item_id = str(options.get("item_id", ""))
	capacity = int(options.get("capacity", 0))
	price = int(options.get("price", 0))
	label = str(options.get("label", ""))
	queue_redraw()


func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()


func can_interact() -> bool:
	return (
		not consumed
		and is_instance_valid(world.player)
		and global_position.distance_to(world.player.global_position) < 28.0
	)


func prompt() -> String:
	if consumed:
		return ""
	match kind:
		"passive":
			var item := ItemDB.passive(item_id)
			return (
				"E  TAKE %s%s" % [item.name.to_upper(), "  %d SCRAP" % price if price > 0 else ""]
			)
		"active":
			var item := ItemDB.active(item_id)
			return (
				"E  SWAP FOR %s%s"
				% [item.name.to_upper(), "  %d SCRAP" % price if price > 0 else ""]
			)
		"station":
			return (
				"E  FIX EQUIPMENT%s  •  %s LEFT"
				% ["  1 SCRAP" if price > 0 else "", halves(capacity)]
			)
		"overfix":
			return "E  OVERFIX  •  %s LEFT" % halves(capacity)
		"challenge":
			return "E  START FACTORY CHALLENGE"
		"cat":
			return "E  PET THE SECRET FOREMAN"
		"exit":
			return "E  RETURN TO LOBBY"
		_:
			return "E  INTERACT"


func interact() -> void:
	if not can_interact():
		return
	if price > 0 and kind in ["passive", "active"]:
		if world.scrap < price:
			world.show_message("NOT ENOUGH SCRAP", Color("e97151"))
			return
		world.scrap -= price
		price = 0
	match kind:
		"passive":
			var item := ItemDB.passive(item_id)
			world.player.add_passive(item_id)
			world.show_message("%s — %s" % [item.name.to_upper(), item.desc], item.color)
			consumed = true
		"active":
			var active := ItemDB.active(item_id)
			var previous: Dictionary = world.player.equip_active(item_id, active_saved_charge)
			item_id = previous.id
			active_saved_charge = previous.charge
			world.show_message("%s — %s" % [active.name.to_upper(), active.desc], active.color)
		"station":
			repair_normal()
		"overfix":
			repair_overfix()
		"challenge":
			consumed = true
			world.start_challenge()
		"cat":
			ProfileManager.data.cat_found = true
			ProfileManager.save_profile()
			world.show_message("PURRR... SECRET FOREMAN FOUND!", Color("d8d3c9"), 2.2)
	world.state_changed()
	queue_redraw()


func repair_normal() -> void:
	if capacity <= 0:
		return
	if world.player.integrity >= world.player.max_integrity:
		world.show_message("EQUIPMENT ALREADY SOUND", Color("d4be82"))
		return
	if price > 0 and world.scrap <= 0:
		world.show_message("FIXING COSTS 1 SCRAP", Color("e97151"))
		return
	if price > 0:
		world.scrap -= 1
	var used: int = world.player.repair(1)
	capacity -= used
	world.show_message("EQUIPMENT FIXED +%s" % halves(used), Color("ffe07a"))
	if capacity <= 0:
		consumed = true


func repair_overfix() -> void:
	if capacity <= 0:
		return
	var used: int = world.player.add_overfix(1)
	if used <= 0:
		world.show_message("OVERFIX CAP REACHED", Color("a8d7ed"))
		return
	capacity -= used
	world.show_message("OVERFIX +%s" % halves(used), Color("8bcde9"))
	if capacity <= 0:
		consumed = true


func halves(value: int) -> String:
	return "%d" % (value / 2) if value % 2 == 0 else "%d.5" % (value / 2)


func _draw() -> void:
	if consumed:
		if kind in ["station", "overfix"]:
			draw_station(true)
		return
	match kind:
		"passive", "active":
			draw_pedestal()
		"station", "overfix":
			draw_station(false)
		"challenge":
			draw_challenge()
		"cat":
			draw_cat()
		"exit":
			draw_exit()
	if can_interact():
		draw_arc(Vector2.ZERO, 18 + sin(pulse * 4.0), 0, TAU, 20, Color(1, 0.82, 0.36, 0.65), 1)


func draw_pedestal() -> void:
	draw_rect(Rect2(-11, 4, 22, 8), Color("59402d"), true)
	draw_rect(Rect2(-8, 0, 16, 5), Color("876239"), true)
	var item := ItemDB.passive(item_id) if kind == "passive" else ItemDB.active(item_id)
	draw_circle(Vector2(0, -8), 7, item.color)
	if kind == "active":
		draw_rect(Rect2(-4, -12, 8, 8), Color(item.color, 0.75), false, 2)
	if price > 0:
		draw_string(
			ThemeDB.fallback_font,
			Vector2(-11, 25),
			"%d$" % price,
			HORIZONTAL_ALIGNMENT_CENTER,
			22,
			8,
			Color("f2c15b")
		)


func draw_station(empty: bool) -> void:
	draw_rect(Rect2(-17, -23, 34, 43), Color("71502f"), true)
	draw_rect(Rect2(-14, -20, 28, 37), Color("372d29"), true)
	draw_circle(Vector2(0, -10), 7, Color("d0973d") if not empty else Color("3b3431"))
	draw_line(Vector2(-12, 8), Vector2(12, 8), Color("9c6b33"), 3)
	for i in 4:
		var lit := capacity > i * 2
		var bulb_color := Color("87cbea") if kind == "overfix" else Color("ffd361")
		draw_circle(Vector2(-12 + i * 8, 14), 3, bulb_color if lit else Color("302b29"))
	if price > 0 and not empty:
		draw_string(
			ThemeDB.fallback_font,
			Vector2(-18, 29),
			"1$ / HALF",
			HORIZONTAL_ALIGNMENT_CENTER,
			36,
			7,
			Color("edc36b")
		)


func draw_challenge() -> void:
	draw_rect(Rect2(-14, -14, 28, 28), Color("5e2525"), true)
	draw_rect(Rect2(-10, -10, 20, 20), Color("d25139"), false, 2)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-6, 6),
		"!",
		HORIZONTAL_ALIGNMENT_CENTER,
		12,
		16,
		Color("ffe09a")
	)


func draw_cat() -> void:
	# Gray-and-white placeholder based on Egor's reference photos; no source photo is shipped.
	draw_circle(Vector2(0, 2), 10, Color("8d908c"))
	draw_circle(Vector2(0, -8), 9, Color("a7aaa5"))
	draw_colored_polygon(
		PackedVector2Array([Vector2(-8, -13), Vector2(-7, -23), Vector2(-1, -16)]), Color("8d908c")
	)
	draw_colored_polygon(
		PackedVector2Array([Vector2(8, -13), Vector2(7, -23), Vector2(1, -16)]), Color("8d908c")
	)
	draw_circle(Vector2(-3, -9), 2, Color("17191a"))
	draw_circle(Vector2(3, -9), 2, Color("17191a"))
	draw_rect(Rect2(-4, -5, 8, 7), Color("e6e2d7"), true)
	draw_line(Vector2(8, 5), Vector2(16, 1 + sin(pulse * 2.0) * 3), Color("8d908c"), 3)


func draw_exit() -> void:
	draw_circle(Vector2.ZERO, 15 + sin(pulse * 3.0) * 2, Color(0.3, 0.75, 0.62, 0.26))
	draw_arc(Vector2.ZERO, 14, 0, TAU, 16, Color("6ed3af"), 3)
	draw_line(Vector2(-6, 0), Vector2(7, 0), Color("d9f2d8"), 2)
	draw_line(Vector2(3, -4), Vector2(7, 0), Color("d9f2d8"), 2)
	draw_line(Vector2(3, 4), Vector2(7, 0), Color("d9f2d8"), 2)
