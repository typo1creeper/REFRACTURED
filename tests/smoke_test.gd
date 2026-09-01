extends SceneTree
## Headless runtime smoke test. Run with:
## godot --headless --path . --script res://tests/smoke_test.gd

const WorldScript := preload("res://scripts/game/game_world.gd")


func _initialize() -> void:
	call_deferred("run_test")


func run_test() -> void:
	var world := WorldScript.new()
	world.character_id = "brass_warden"
	root.add_child(world)
	await process_frame
	await process_frame
	assert(world.rooms.size() >= 8)
	assert(world.player.integrity == 8)
	assert(world.rooms[Vector2i.ZERO].type == "start")
	var room_types: Array[String] = []
	for room: Dictionary in world.rooms.values():
		room_types.append(room.type)
	for required in ["start", "treasure", "shop", "challenge", "boss"]:
		assert(required in room_types)
	world.player.add_passive("reinforced_plating")
	assert(world.player.max_integrity == 10)
	world.player.take_damage(1, Vector2.ZERO)
	assert(world.player.integrity == 9)
	world.queue_free()
	print("PASS: Godot runtime smoke test")
	quit(0)
