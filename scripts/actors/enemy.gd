class_name FactoryEnemy
extends CharacterBody2D
## Delivery Walker, Hammer Robot, Welder Robot, and Robot Engineer state machines.

var world
var player: RefracturedPlayer
var enemy_type := "delivery"
var integrity := 5.0
var max_integrity := 5.0
var state := "move"
var state_time := 0.0
var action_cooldown := 0.5
var contact_cooldown := 0.0
var target_direction := Vector2.RIGHT
var dead := false
var phase_two := false
var flash := 0.0
var scald := 0.0
var marked_hits := 0
var move_scale := 1.0


func setup(owner_world, kind: String, at: Vector2) -> void:
	world = owner_world
	player = world.player
	enemy_type = kind
	global_position = at
	match enemy_type:
		"delivery":
			max_integrity = 6.0
		"hammer":
			max_integrity = 8.0
		"welder":
			max_integrity = 13.0
		"boss":
			max_integrity = 72.0
	integrity = max_integrity
	state_time = world.rng.randf_range(0.15, 0.65)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if dead or not is_instance_valid(player):
		return
	var scaled: float = delta * float(world.hostile_time_scale)
	state_time -= scaled
	action_cooldown -= scaled
	contact_cooldown -= delta
	flash = maxf(0.0, flash - delta)
	match enemy_type:
		"delivery":
			process_delivery(scaled)
		"hammer":
			process_hammer(scaled)
		"welder":
			process_welder(scaled)
		"boss":
			process_boss(scaled)
	move_and_slide()
	global_position.x = clampf(global_position.x, 31.0, 449.0)
	global_position.y = clampf(global_position.y, 31.0, 239.0)
	if (
		global_position.distance_to(player.global_position) < collision_radius() + 9.0
		and contact_cooldown <= 0.0
	):
		player.take_damage(1 if enemy_type != "boss" else 2, global_position, "contact")
		contact_cooldown = 0.45
	queue_redraw()


func process_delivery(_delta: float) -> void:
	if state == "move":
		velocity = global_position.direction_to(player.global_position) * 53.0 * move_scale
		if action_cooldown <= 0.0:
			state = "telegraph"
			state_time = 0.62
			target_direction = global_position.direction_to(player.global_position)
	elif state == "telegraph":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			state = "dash"
			state_time = 0.30
	elif state == "dash":
		velocity = target_direction * 220.0 * move_scale
		if state_time <= 0.0:
			state = "recover"
			state_time = 0.65
	elif state == "recover":
		velocity = velocity.move_toward(Vector2.ZERO, 500.0 * _delta)
		if state_time <= 0.0:
			state = "move"
			action_cooldown = 1.0


func process_hammer(_delta: float) -> void:
	var distance := global_position.distance_to(player.global_position)
	if state == "move":
		var direction := global_position.direction_to(player.global_position)
		velocity = direction * (35.0 if distance > 115.0 else -26.0) * move_scale
		if action_cooldown <= 0.0:
			state = "windup"
			state_time = 0.82
			target_direction = direction
	elif state == "windup":
		velocity = Vector2.ZERO
		target_direction = global_position.direction_to(player.global_position)
		if state_time <= 0.0:
			world.spawn_enemy_projectile(
				global_position + target_direction * 13.0, target_direction, 150.0, 1, "nail"
			)
			state = "recover"
			state_time = 0.65
	elif state == "recover":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			state = "move"
			action_cooldown = 1.25


func process_welder(_delta: float) -> void:
	if state == "move":
		velocity = global_position.direction_to(player.global_position) * 25.0 * move_scale
		if action_cooldown <= 0.0 and global_position.distance_to(player.global_position) < 115.0:
			state = "mask"
			state_time = 0.9
			target_direction = global_position.direction_to(player.global_position)
	elif state == "mask":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			state = "weld"
			state_time = 1.15
	elif state == "weld":
		velocity = Vector2.ZERO
		target_direction = target_direction.rotated(0.28 * _delta)
		if point_in_attack(player.global_position, 82.0, 0.76):
			player.take_damage(1, global_position, "hazard")
		if state_time <= 0.0:
			state = "recover"
			state_time = 0.8
	elif state == "recover":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			state = "move"
			action_cooldown = 1.2


func process_boss(delta: float) -> void:
	if not phase_two and integrity <= max_integrity * 0.5:
		phase_two = true
		state = "summon"
		state_time = 1.1
		velocity = Vector2.ZERO
		world.show_message("RECALLED WORKFORCE", Color("e5a544"))
	if state == "intro":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			state = "choose"
		return
	if state == "choose" or state == "move":
		velocity = global_position.direction_to(player.global_position) * 30.0 * move_scale
		if action_cooldown <= 0.0:
			var distance := global_position.distance_to(player.global_position)
			var pick: int = int(world.rng.randi_range(0, 2))
			if distance < 75.0:
				pick = 2
			if pick == 0:
				state = "boss_dash_warn"
				state_time = 0.6
			elif pick == 1:
				state = "boss_nails_warn"
				state_time = 0.78
			else:
				state = "boss_weld_warn"
				state_time = 0.78
			target_direction = global_position.direction_to(player.global_position)
	elif state == "boss_dash_warn":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			state = "boss_dash"
			state_time = 0.34
	elif state == "boss_dash":
		velocity = target_direction * 230.0 * move_scale
		if state_time <= 0.0:
			boss_recover(0.55)
	elif state == "boss_nails_warn":
		velocity = Vector2.ZERO
		target_direction = global_position.direction_to(player.global_position)
		if state_time <= 0.0:
			for angle in [-0.22, 0.0, 0.22]:
				world.spawn_enemy_projectile(
					global_position, target_direction.rotated(angle), 155.0, 1, "nail"
				)
			boss_recover(0.6)
	elif state == "boss_weld_warn":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			state = "boss_weld"
			state_time = 1.2
	elif state == "boss_weld":
		velocity = Vector2.ZERO
		target_direction = target_direction.rotated(0.48 * delta)
		if point_in_attack(player.global_position, 105.0, 0.72):
			player.take_damage(2, global_position, "hazard")
		if state_time <= 0.0:
			boss_recover(0.7)
	elif state == "summon":
		velocity = Vector2.ZERO
		if state_time <= 0.0:
			world.summon_for_boss()
			boss_recover(0.8)
	elif state == "recover":
		velocity = velocity.move_toward(Vector2.ZERO, 450.0 * delta)
		if state_time <= 0.0:
			state = "move"
			action_cooldown = 0.85 if phase_two else 1.15


func boss_recover(duration: float) -> void:
	state = "recover"
	state_time = duration


func point_in_attack(point: Vector2, range: float, arc: float) -> bool:
	var offset := point - global_position
	return (
		offset.length() <= range
		and absf(target_direction.angle_to(offset.normalized())) <= arc * 0.5
	)


func take_damage(amount: float, source: Node = null, impulse := Vector2.ZERO) -> void:
	if dead:
		return
	integrity -= amount
	flash = 0.1
	velocity += impulse
	if source is RefracturedPlayer:
		source.charge_on_damage(amount)
		if source.item_count("magnetized_nails") > 0:
			marked_hits += 1
			if marked_hits >= 3:
				integrity -= 1.0 * source.item_count("magnetized_nails")
				marked_hits = 0
	if integrity <= 0.0:
		die(source)
	queue_redraw()


func die(source: Node) -> void:
	dead = true
	if source is RefracturedPlayer:
		source.charge_on_kill()
	world.enemy_defeated(self, enemy_type == "boss")
	queue_free()


func collision_radius() -> float:
	match enemy_type:
		"delivery":
			return 9.0
		"hammer":
			return 11.0
		"welder":
			return 14.0
		_:
			return 18.0


func _draw() -> void:
	if flash > 0.0:
		draw_circle(Vector2.ZERO, collision_radius(), Color.WHITE)
		return
	match enemy_type:
		"delivery":
			draw_delivery()
		"hammer":
			draw_hammer()
		"welder":
			draw_welder()
		"boss":
			draw_boss()
	if state.contains("warn") or state in ["telegraph", "windup", "mask"]:
		draw_line(Vector2.ZERO, target_direction * 40.0, Color(1, 0.35, 0.18, 0.75), 2)
	if enemy_type == "boss":
		draw_rect(Rect2(-24, -29, 48, 3), Color("291d1c"), true)
		draw_rect(
			Rect2(-24, -29, 48 * maxf(0.0, integrity / max_integrity), 3), Color("dd7743"), true
		)


func draw_delivery() -> void:
	draw_rect(Rect2(-7, -10, 14, 16), Color("a87337"), true)
	draw_circle(Vector2(0, -9), 6, Color("c29a54"))
	draw_line(Vector2(-5, 5), Vector2(-7, 12), Color("6e4d35"), 3)
	draw_line(Vector2(5, 5), Vector2(7, 12), Color("6e4d35"), 3)
	if state == "telegraph":
		draw_circle(
			Vector2.ZERO, 13 + sin(Time.get_ticks_msec() * 0.02) * 2, Color(1, 0.55, 0.2, 0.2)
		)


func draw_hammer() -> void:
	draw_rect(Rect2(-14, -8, 28, 14), Color("7a7770"), true)
	draw_rect(Rect2(-10, -11, 20, 4), Color("b77b35"), true)
	draw_line(Vector2(-7, 6), Vector2(-9, 13), Color("554439"), 3)
	draw_line(Vector2(7, 6), Vector2(9, 13), Color("554439"), 3)
	if state == "windup":
		draw_line(Vector2.ZERO, -target_direction * 18, Color("d9d7c8"), 3)


func draw_welder() -> void:
	draw_circle(Vector2(0, 3), 14, Color("825332"))
	draw_rect(Rect2(-10, -13, 20, 15), Color("5e4c43"), true)
	draw_rect(Rect2(-7, -9, 14, 4), Color("26282b"), true)
	if state == "weld":
		var end := target_direction * 82.0
		var side := target_direction.orthogonal() * 29.0
		draw_colored_polygon(
			PackedVector2Array([target_direction * 10, end + side, end - side]),
			Color(1, 0.44, 0.12, 0.32)
		)


func draw_boss() -> void:
	draw_circle(Vector2(0, -6), 11, Color("bc8252"))
	draw_rect(Rect2(-15, 4, 30, 25), Color("704530"), true)
	draw_rect(Rect2(-18, 8, 8, 18), Color("9c9c8e"), true)
	draw_circle(Vector2(13, 10), 7, Color("c08435"))
	draw_rect(Rect2(-7, -11, 14, 5), Color("44342d"), true)
	if state in ["boss_weld", "boss_weld_warn"]:
		draw_welder_cone()


func draw_welder_cone() -> void:
	if state != "boss_weld":
		return
	var end := target_direction * 105.0
	var side := target_direction.orthogonal() * 38.0
	draw_colored_polygon(
		PackedVector2Array([target_direction * 12, end + side, end - side]),
		Color(1, 0.35, 0.08, 0.28)
	)
