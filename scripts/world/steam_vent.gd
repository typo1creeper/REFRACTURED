class_name SteamVent
extends Node2D
## Telegraphing faction-neutral Factory hazard.

var world
var wall_direction := Vector2.ZERO
var timer := 0.0
var phase := "idle"
var phase_time := 1.5
var hit_ids: Dictionary = {}
var offset_seed := 0.0


func setup(owner_world, at: Vector2, direction := Vector2.ZERO) -> void:
	world = owner_world
	global_position = at
	wall_direction = direction
	offset_seed = world.rng.randf() * 2.0
	phase_time = world.rng.randf_range(1.0, 2.4)


func _physics_process(delta: float) -> void:
	phase_time -= delta
	if phase_time <= 0.0:
		match phase:
			"idle":
				phase = "warn"
				phase_time = 0.85
			"warn":
				phase = "active"
				phase_time = 0.72
				hit_ids.clear()
			"active":
				phase = "idle"
				phase_time = world.rng.randf_range(1.8, 3.1)
		queue_redraw()
	if phase == "active":
		apply_damage()
	queue_redraw()


func apply_damage() -> void:
	if in_steam(world.player.global_position):
		world.player.take_damage(1, global_position, "hazard")
	for enemy: FactoryEnemy in world.enemies:
		if not is_instance_valid(enemy) or enemy.dead:
			continue
		var key: int = enemy.get_instance_id()
		if not hit_ids.has(key) and in_steam(enemy.global_position):
			hit_ids[key] = true
			enemy.take_damage(1.4, null, global_position.direction_to(enemy.global_position) * 35.0)


func in_steam(point: Vector2) -> bool:
	if wall_direction == Vector2.ZERO:
		return point.distance_to(global_position) < 24.0
	var local := point - global_position
	return (
		local.dot(wall_direction) > 0.0
		and local.dot(wall_direction) < 72.0
		and absf(local.dot(wall_direction.orthogonal())) < 20.0
	)


func _draw() -> void:
	if wall_direction == Vector2.ZERO:
		draw_circle(Vector2.ZERO, 9, Color("4c3b30"))
		draw_circle(Vector2.ZERO, 6, Color("171719"))
	else:
		draw_rect(Rect2(-8, -8, 16, 16), Color("654528"), true)
	if phase == "warn":
		if wall_direction == Vector2.ZERO:
			draw_circle(Vector2.ZERO, 22, Color(1, 0.56, 0.16, 0.18))
			draw_arc(Vector2.ZERO, 22, 0, TAU, 18, Color("ff9f43"), 2)
		else:
			draw_line(Vector2.ZERO, wall_direction * 70.0, Color(1, 0.55, 0.15, 0.45), 4)
	elif phase == "active":
		if wall_direction == Vector2.ZERO:
			for i in 5:
				var a := i * TAU / 5.0 + Time.get_ticks_msec() * 0.001
				draw_circle(Vector2.from_angle(a) * (7 + i * 3), 7, Color(0.88, 0.92, 0.83, 0.48))
		else:
			var end := wall_direction * 70.0
			var side := wall_direction.orthogonal() * 20.0
			draw_colored_polygon(
				PackedVector2Array([Vector2.ZERO, end + side, end - side]),
				Color(0.9, 0.94, 0.86, 0.43)
			)
