class_name RefracturedPlayer
extends CharacterBody2D
## Shared player shell with composed-feeling character kits and item runtime.

signal equipment_failed
signal integrity_changed
signal item_changed

const ItemDB := preload("res://scripts/data/item_database.gd")
const CREAM := Color("f1ddad")
const BRASS := Color("c88837")

var world
var character_id := "brass_warden"
var aim := Vector2.RIGHT
var move_input := Vector2.ZERO
var move_speed := 112.0
var max_integrity := 8  # half-units
var integrity := 8
var overfix := 0
var invulnerability := 0.0
var attack_cooldown := 0.0
var ability_cooldown := 0.0
var attacking_visual := 0.0
var combo := 0
var combo_window := 0.0
var pressure := 100.0
var scald_tick := 0.0
var passive_items: Dictionary = {}
var active_item := "pneumatic_harness"
var active_charge := 1.0
var active_max := 1.0
var active_value := 1.0
var slow_world_timer := 0.0
var damage_flash := 0.0
var parry_window := 0.0
var stats_damage_dealt := 0.0

# Touch state
var touch_move_index := -1
var touch_aim_index := -1
var touch_move_origin := Vector2.ZERO
var touch_move_pos := Vector2.ZERO
var touch_aim_origin := Vector2.ZERO
var touch_aim_pos := Vector2.ZERO
var touch_firing := false


func setup(owner_world, id: String) -> void:
	world = owner_world
	character_id = id
	if id == "boilerhand":
		max_integrity = 6
		integrity = 6
		active_item = "emergency_boiler"
		active_charge = 0.25
	else:
		max_integrity = 8
		integrity = 8
		active_item = "pneumatic_harness"
		active_charge = 1.0
	queue_redraw()


func _physics_process(delta: float) -> void:
	invulnerability = maxf(0.0, invulnerability - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	ability_cooldown = maxf(0.0, ability_cooldown - delta)
	attacking_visual = maxf(0.0, attacking_visual - delta)
	combo_window = maxf(0.0, combo_window - delta)
	damage_flash = maxf(0.0, damage_flash - delta)
	parry_window = maxf(0.0, parry_window - delta)
	slow_world_timer = maxf(0.0, slow_world_timer - delta)
	read_controls()
	var speed_bonus := 1.0 + 0.10 * item_count("mercury_boots")
	velocity = velocity.move_toward(move_input * move_speed * speed_bonus, 900.0 * delta)
	move_and_slide()
	if is_instance_valid(world):
		world.resolve_player_position(self)
	process_character_attack(delta)
	process_active_charge(delta)
	queue_redraw()


func read_controls() -> void:
	var keyboard_move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_move_index >= 0:
		move_input = (touch_move_pos - touch_move_origin).limit_length(34.0) / 34.0
	else:
		move_input = keyboard_move
	var stick_aim := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if touch_aim_index >= 0 and touch_aim_pos.distance_to(touch_aim_origin) > 4.0:
		aim = (touch_aim_pos - touch_aim_origin).normalized()
	elif stick_aim.length() > 0.25:
		aim = stick_aim.normalized()
	elif get_viewport().get_mouse_position().distance_to(global_position) > 3.0:
		aim = global_position.direction_to(get_global_mouse_position())
	if Input.is_action_just_pressed("character_ability"):
		use_character_ability()
	if Input.is_action_just_pressed("active_item"):
		use_active_item()


func process_character_attack(delta: float) -> void:
	var firing := Input.is_action_pressed("primary_attack") or touch_firing
	if character_id == "brass_warden":
		if firing and attack_cooldown <= 0.0:
			warden_attack()
	else:
		pressure = minf(100.0, pressure + (28.0 + 6.0 * item_count("double_shift")) * delta)
		scald_tick -= delta
		if firing and pressure > 1.0:
			pressure = maxf(0.0, pressure - 35.0 * delta)
			attacking_visual = 0.08
			if scald_tick <= 0.0:
				boiler_attack()
				scald_tick = maxf(0.06, 0.16 - 0.018 * item_count("overwound_spring"))


func warden_attack() -> void:
	combo = combo + 1 if combo_window > 0.0 else 1
	if combo > 3:
		combo = 1
	combo_window = 0.55
	var speed_scale := 1.0 + 0.12 * item_count("overwound_spring")
	attack_cooldown = (0.23 if combo < 3 else 0.38) / speed_scale
	attacking_visual = attack_cooldown
	var range := 35.0 + 3.0 * item_count("piercing_needle")
	var arc := 1.35 if combo < 3 else 2.1
	var damage := modified_damage(2.0 if combo < 3 else 3.5)
	world.damage_enemies_arc(global_position, aim, range, arc, damage, self)
	var split_stacks := item_count("split_lens")
	if combo == 3 and split_stacks > 0:
		var side_damage := damage * (0.55 + 0.12 * (split_stacks - 1))
		world.damage_enemies_arc(global_position, aim.rotated(0.65), range, 0.75, side_damage, self)
		world.damage_enemies_arc(
			global_position, aim.rotated(-0.65), range, 0.75, side_damage, self
		)
	var echo_stacks := item_count("boilers_echo")
	if echo_stacks > 0:
		world.spawn_delayed_arc(
			global_position, aim, range, arc, damage * (0.35 + 0.1 * echo_stacks), 0.18
		)


func boiler_attack() -> void:
	var split := item_count("split_lens")
	var damage := modified_damage(0.72)
	var range := 72.0 + 5.0 * item_count("piercing_needle")
	if split <= 0:
		world.damage_enemies_arc(global_position, aim, range, 0.78, damage, self, true)
	else:
		var jet_damage := damage * (0.7 + 0.1 * (split - 1))
		world.damage_enemies_arc(
			global_position, aim.rotated(-0.34), range, 0.42, jet_damage, self, true
		)
		world.damage_enemies_arc(
			global_position, aim.rotated(0.34), range, 0.42, jet_damage, self, true
		)
	var echo_stacks := item_count("boilers_echo")
	if echo_stacks > 0 and world.rng.randf() < minf(0.75, 0.18 + 0.09 * echo_stacks):
		world.spawn_steam_cloud(global_position + aim * 35.0, damage * (0.4 + 0.1 * echo_stacks))


func modified_damage(base: float) -> float:
	var result := base * (1.0 + 0.22 * item_count("compressed_aether"))
	if item_count("faulty_regulator") > 0:
		var missing := 1.0 - float(integrity) / maxf(1.0, float(max_integrity))
		result *= 1.0 + missing * 0.35 * item_count("faulty_regulator")
	return result


func use_character_ability() -> void:
	if ability_cooldown > 0.0:
		return
	var recharge_scale := 1.0 + 0.25 * item_count("double_shift")
	if character_id == "brass_warden":
		parry_window = 0.5
		ability_cooldown = 4.0 / recharge_scale
	else:
		if pressure < 15.0:
			return
		var power := pressure / 100.0
		pressure = 0.0
		world.damage_enemies_area(
			global_position, 54.0, modified_damage(3.0 + power * 4.0), self, 190.0
		)
		velocity -= aim * 55.0
		ability_cooldown = 3.5 / recharge_scale
	attacking_visual = 0.25


func take_damage(half_units: int, source_position: Vector2, damage_kind := "normal") -> bool:
	if invulnerability > 0.0:
		return false
	var incoming := global_position.direction_to(source_position)
	if parry_window > 0.0 and aim.dot(incoming) > 0.1:
		parry_window = 0.0
		invulnerability = 0.25
		velocity = -incoming * 180.0
		world.damage_enemies_arc(global_position, aim, 58.0, 1.7, modified_damage(6.0), self)
		world.show_message("PISTON RIPOSTE!", Color("ffd25e"))
		return false
	# Warden's unique plate only reduces heavy frontal hits; melee has no class-wide defense.
	if (
		character_id == "brass_warden"
		and attacking_visual <= 0.0
		and aim.dot(incoming) > 0.65
		and half_units >= 2
	):
		half_units -= 1
	var heat_stacks := item_count("heat_shielding")
	if damage_kind == "hazard" and heat_stacks > 0:
		half_units = maxi(1, half_units - heat_stacks)
		if heat_stacks > 1:
			world.damage_enemies_area(global_position, 34.0, 0.75 * (heat_stacks - 1), self, 25.0)
	var remaining := half_units
	if overfix > 0:
		var used := mini(overfix, remaining)
		overfix -= used
		remaining -= used
	if remaining > 0:
		integrity = maxi(0, integrity - remaining)
	invulnerability = 0.95
	damage_flash = 0.2
	velocity = -incoming * 105.0
	integrity_changed.emit()
	if integrity <= 0:
		equipment_failed.emit()
	queue_redraw()
	return true


func repair(amount: int) -> int:
	var used := mini(amount, max_integrity - integrity)
	integrity += used
	integrity_changed.emit()
	return used


func add_overfix(amount: int) -> int:
	var old := overfix
	overfix = mini(4, overfix + amount)
	integrity_changed.emit()
	return overfix - old


func add_passive(id: String) -> void:
	passive_items[id] = item_count(id) + 1
	if id == "reinforced_plating":
		if max_integrity < 16:
			max_integrity += 2
			integrity += 2
		else:
			add_overfix(1)
	item_changed.emit()


func item_count(id: String) -> int:
	return int(passive_items.get(id, 0))


func equip_active(id: String, preserved_charge := -1.0) -> Dictionary:
	var previous := {"id": active_item, "charge": active_charge}
	active_item = id
	active_charge = (
		preserved_charge if preserved_charge >= 0.0 else (1.0 if id == "pneumatic_harness" else 0.0)
	)
	item_changed.emit()
	return previous


func process_active_charge(delta: float) -> void:
	if active_item == "pneumatic_harness":
		active_charge = minf(1.0, active_charge + delta / 3.0)


func charge_on_damage(amount: float) -> void:
	stats_damage_dealt += amount
	if active_item == "emergency_boiler":
		active_charge = minf(1.0, active_charge + amount / 35.0)


func charge_on_kill() -> void:
	if active_item == "pocket_magneto":
		active_charge = minf(1.0, active_charge + 0.28)


func charge_on_room() -> void:
	if active_item == "chronometer":
		active_charge = minf(1.0, active_charge + 0.34)


func use_active_item() -> void:
	if active_charge < 0.999:
		return
	match active_item:
		"pneumatic_harness":
			velocity = (move_input.normalized() if move_input.length() > 0.1 else aim) * 310.0
			invulnerability = maxf(invulnerability, 0.22)
			active_charge = 0.0
		"emergency_boiler":
			if not world.has_live_enemies():
				return
			world.damage_enemies_area(global_position, 65.0, modified_damage(5.0), self, 240.0)
			velocity += aim * 80.0
			active_charge = 0.0
		"pocket_magneto":
			if not world.has_live_enemies():
				return
			world.magnet_burst(global_position, 130.0)
			active_charge = 0.0
		"chronometer":
			if not world.has_live_enemies():
				return
			world.slow_hostiles(4.0)
			active_charge = 0.0
	item_changed.emit()


func _draw() -> void:
	var flash := damage_flash > 0.0 and int(Time.get_ticks_msec() / 60) % 2 == 0
	if flash:
		return
	if character_id == "brass_warden":
		draw_warden()
	else:
		draw_boilerhand()
	draw_line(Vector2.ZERO, aim * 16.0, Color(1, 0.83, 0.4, 0.55), 1)
	if invulnerability > 0.0:
		draw_arc(Vector2.ZERO, 14, 0, TAU, 20, Color(1, 1, 1, 0.26), 1)


func draw_warden() -> void:
	draw_circle(Vector2(0, -3), 7, Color("d0a04f"))
	draw_rect(Rect2(-8, 3, 16, 12), Color("9b6532"), true)
	draw_rect(Rect2(-5, -5, 10, 3), Color("3d2a24"), true)
	var sword_dir := aim.rotated(-0.55 if attacking_visual > 0.0 else 0.25)
	draw_line(aim * 5, sword_dir * 24, Color("e6e0c9"), 3)
	draw_line(sword_dir * 8, sword_dir * 10 + sword_dir.orthogonal() * 7, BRASS, 2)
	if parry_window > 0.0:
		draw_arc(aim * 7, 14, aim.angle() - 0.75, aim.angle() + 0.75, 8, Color("ffdc78"), 3)


func draw_boilerhand() -> void:
	draw_circle(Vector2(0, -3), 7, Color("b9854c"))
	draw_rect(Rect2(-8, 3, 16, 12), Color("76503a"), true)
	draw_circle(Vector2(-8, 7), 5, Color("c38437"))
	draw_line(aim * 3, aim * 18, Color("aeb6b0"), 5)
	if attacking_visual > 0.0:
		var end := aim * 63.0
		var side := aim.orthogonal() * 22.0
		var poly := PackedVector2Array([aim * 14, end + side, end - side])
		draw_colored_polygon(poly, Color(0.83, 0.91, 0.86, 0.27))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if Rect2(398, 178, 74, 44).has_point(event.position):
				use_character_ability()
				return
			if Rect2(398, 224, 74, 42).has_point(event.position):
				use_active_item()
				return
			if event.position.x < 210 and touch_move_index < 0:
				touch_move_index = event.index
				touch_move_origin = event.position
				touch_move_pos = event.position
			elif touch_aim_index < 0:
				touch_aim_index = event.index
				touch_aim_origin = event.position
				touch_aim_pos = event.position
				touch_firing = true
		else:
			if event.index == touch_move_index:
				touch_move_index = -1
			if event.index == touch_aim_index:
				touch_aim_index = -1
				touch_firing = false
	elif event is InputEventScreenDrag:
		if event.index == touch_move_index:
			touch_move_pos = event.position
		if event.index == touch_aim_index:
			touch_aim_pos = event.position
