class_name GameWorld
extends Node2D
## Seeded floor graph, persistent room state, combat flow, rewards, and run lifecycle.

signal run_ended(won: bool, stats: Dictionary)

const PlayerScript := preload("res://scripts/actors/player.gd")
const EnemyScript := preload("res://scripts/actors/enemy.gd")
const ProjectileScript := preload("res://scripts/combat/enemy_projectile.gd")
const VentScript := preload("res://scripts/world/steam_vent.gd")
const InteractableScript := preload("res://scripts/world/interactable.gd")
const HUDScript := preload("res://scripts/ui/hud.gd")
const ItemDB := preload("res://scripts/data/item_database.gd")

const ROOM_RECT := Rect2(25, 25, 430, 220)
const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]

var character_id := "brass_warden"
var rng := RandomNumberGenerator.new()
var seed_value := 0
var rooms: Dictionary = {}
var current_coord := Vector2i.ZERO
var player: RefracturedPlayer
var enemies: Array[FactoryEnemy] = []
var projectiles: Array[Node] = []
var hazards: Array[SteamVent] = []
var interactables: Array[FactoryInteractable] = []
var scrap := 0
var breach_charges := 1
var rooms_cleared := 0
var run_start_ms := 0
var boss_progress := 0.0
var hostile_time_scale := 1.0
var slow_timer := 0.0
var message := ""
var message_color := Color.WHITE
var message_time := 0.0
var room_clear_processed := false
var challenge_active := false
var boss_defeat_sequence := 0.0
var is_paused := false
var camera: Camera2D
var hud: FactoryHUD
var current_room_seed := 0


func _ready() -> void:
	seed_value = int(Time.get_unix_time_from_system() * 1000.0) ^ int(Time.get_ticks_usec())
	rng.seed = seed_value
	generate_floor()
	player = PlayerScript.new()
	add_child(player)
	player.setup(self, character_id)
	player.equipment_failed.connect(_on_equipment_failed)
	camera = Camera2D.new()
	camera.position = Vector2(240, 135)
	camera.position_smoothing_enabled = true
	add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud = HUDScript.new()
	layer.add_child(hud)
	hud.setup(self)
	run_start_ms = Time.get_ticks_msec()
	load_room(Vector2i.ZERO, Vector2i.ZERO)
	show_message("THE FACTORY — FIND THE ENGINEER", Color("f2bd55"), 2.4)
	queue_redraw()


func _process(delta: float) -> void:
	message_time = maxf(0.0, message_time - delta)
	if slow_timer > 0.0:
		slow_timer -= delta
		hostile_time_scale = 0.42
	else:
		hostile_time_scale = 1.0
	if boss_defeat_sequence > 0.0:
		boss_defeat_sequence -= delta
		if boss_defeat_sequence <= 0.0:
			spawn_boss_rewards()
	cleanup_arrays()
	check_room_clear()
	if Input.is_action_just_pressed("interact"):
		interact_nearest()
	if bool(ProfileManager.data.screen_shake) and camera:
		camera.offset = (
			Vector2(randf_range(-1.3, 1.3), randf_range(-1.3, 1.3))
			if message_time > 0.0 and message.contains("!")
			else Vector2.ZERO
		)
	queue_redraw()


func _draw() -> void:
	# Industrial room floor.
	draw_rect(Rect2(0, 0, 480, 270), Color("171316"), true)
	draw_rect(ROOM_RECT, Color("30251f"), true)
	for x in range(31, 455, 24):
		draw_line(Vector2(x, 25), Vector2(x, 245), Color("382b23"), 1)
	for y in range(31, 245, 24):
		draw_line(Vector2(25, y), Vector2(455, y), Color("382b23"), 1)
	# Deterministic room clutter outside the central combat lanes.
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = current_room_seed
	for i in 10:
		var side := local_rng.randi_range(0, 3)
		var p := Vector2(local_rng.randf_range(39, 441), local_rng.randf_range(39, 231))
		if side % 2 == 0:
			p.y = 38 if side == 0 else 231
		else:
			p.x = 38 if side == 1 else 441
		draw_rect(Rect2(p - Vector2(4, 3), Vector2(8, 6)), Color("57402d"), true)
	# Walls and doors.
	draw_wall(Vector2i.UP)
	draw_wall(Vector2i.DOWN)
	draw_wall(Vector2i.LEFT)
	draw_wall(Vector2i.RIGHT)
	var room: Dictionary = rooms[current_coord]
	draw_string(
		ThemeDB.fallback_font,
		Vector2(28, 263),
		room.type.to_upper(),
		HORIZONTAL_ALIGNMENT_LEFT,
		130,
		8,
		Color("9f7850")
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(160, 263),
		"SEED %d" % abs(seed_value),
		HORIZONTAL_ALIGNMENT_CENTER,
		160,
		7,
		Color("655247")
	)
	if room.type == "boss" and not room.cleared:
		# Workbench and chair establish the arena without blocking the fight.
		draw_rect(Rect2(197, 35, 86, 13), Color("614126"), true)
		draw_rect(Rect2(228, 48, 24, 18), Color("49372d"), true)
	if boss_defeat_sequence > 0.0:
		draw_rect(Rect2(135, 104, 210, 50), Color(0.08, 0.06, 0.06, 0.9), true)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(140, 124),
			"ROBOT ENGINEER: I LOST...",
			HORIZONTAL_ALIGNMENT_CENTER,
			200,
			10,
			Color("e3c095")
		)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(140, 143),
			"BUT I CAN STILL WORK ON YOU—",
			HORIZONTAL_ALIGNMENT_CENTER,
			200,
			9,
			Color("d16c4d")
		)


func draw_wall(direction: Vector2i) -> void:
	var room: Dictionary = rooms[current_coord]
	var neighbor_coord: Vector2i = current_coord + direction
	var has_neighbor: bool = rooms.has(neighbor_coord)
	var neighbor: Dictionary = rooms.get(neighbor_coord, {})
	var secret_hidden: bool = (
		has_neighbor
		and str(neighbor.get("type", "")) == "secret"
		and not bool(neighbor.get("revealed", false))
	)
	var open: bool = has_neighbor and not secret_hidden and bool(room.cleared)
	var wall_color := Color("7b522e")
	var door_color := Color("181719") if open else Color("4d3426")
	if direction == Vector2i.UP or direction == Vector2i.DOWN:
		var y := 25.0 if direction == Vector2i.UP else 245.0
		draw_line(Vector2(25, y), Vector2(214, y), wall_color, 5)
		draw_line(Vector2(266, y), Vector2(455, y), wall_color, 5)
		draw_rect(Rect2(214, y - 3, 52, 6), door_color, true)
		if secret_hidden:
			draw_line(Vector2(233, y), Vector2(247, y), Color("b88a49"), 1)
	else:
		var x := 25.0 if direction == Vector2i.LEFT else 455.0
		draw_line(Vector2(x, 25), Vector2(x, 111), wall_color, 5)
		draw_line(Vector2(x, 159), Vector2(x, 245), wall_color, 5)
		draw_rect(Rect2(x - 3, 111, 6, 48), door_color, true)
		if secret_hidden:
			draw_line(Vector2(x, 128), Vector2(x, 142), Color("b88a49"), 1)


func generate_floor() -> void:
	rooms.clear()
	var cells: Array[Vector2i] = [Vector2i.ZERO]
	var attempts := 0
	while cells.size() < 8 and attempts < 300:
		attempts += 1
		var base: Vector2i = cells[rng.randi_range(0, cells.size() - 1)]
		var candidate: Vector2i = base + DIRECTIONS[rng.randi_range(0, 3)]
		if not cells.has(candidate) and absi(candidate.x) <= 4 and absi(candidate.y) <= 4:
			cells.append(candidate)
	if cells.size() < 8:
		cells = [
			Vector2i.ZERO,
			Vector2i.RIGHT,
			Vector2i(2, 0),
			Vector2i(3, 0),
			Vector2i.DOWN,
			Vector2i(0, 2),
			Vector2i(1, 1),
			Vector2i(2, 1)
		]
	var distances: Dictionary = graph_distances(cells)
	var boss_coord: Vector2i = cells[1]
	for cell: Vector2i in cells:
		if int(distances.get(cell, 0)) > int(distances.get(boss_coord, 0)):
			boss_coord = cell
	var available: Array[Vector2i] = cells.duplicate()
	available.erase(Vector2i.ZERO)
	available.erase(boss_coord)
	# Seeded Fisher-Yates keeps floor generation reproducible.
	for i in range(available.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, i)
		var temporary: Vector2i = available[i]
		available[i] = available[swap_index]
		available[swap_index] = temporary
	var special_types := ["treasure", "shop", "challenge"]
	var assignments: Dictionary = {Vector2i.ZERO: "start", boss_coord: "boss"}
	for i in mini(available.size(), special_types.size()):
		assignments[available[i]] = special_types[i]
	for cell: Vector2i in cells:
		rooms[cell] = make_room(str(assignments.get(cell, "regular")), cell)
	# Secret must touch at least two existing rooms.
	var candidates: Array[Vector2i] = []
	for cell: Vector2i in cells:
		for direction: Vector2i in DIRECTIONS:
			var candidate: Vector2i = cell + direction
			if rooms.has(candidate) or candidates.has(candidate):
				continue
			var adjacent := 0
			for check in DIRECTIONS:
				if rooms.has(candidate + check):
					adjacent += 1
			if adjacent >= 2:
				candidates.append(candidate)
	if not candidates.is_empty():
		var secret: Vector2i = candidates[rng.randi_range(0, candidates.size() - 1)]
		rooms[secret] = make_room("secret", secret)


func make_room(type: String, coord: Vector2i) -> Dictionary:
	return {
		"type": type,
		"coord": coord,
		"visited": false,
		"cleared": type in ["start", "treasure", "shop", "challenge", "secret"],
		"initialized": false,
		"revealed": type != "secret",
		"objects": [],
		"room_seed": rng.randi(),
	}


func graph_distances(cells: Array[Vector2i]) -> Dictionary:
	var distances := {Vector2i.ZERO: 0}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		for direction: Vector2i in DIRECTIONS:
			var next_coord: Vector2i = current + direction
			if cells.has(next_coord) and not distances.has(next_coord):
				distances[next_coord] = int(distances[current]) + 1
				queue.append(next_coord)
	return distances


func load_room(coord: Vector2i, entered_from: Vector2i) -> void:
	if rooms.has(current_coord) and player != null:
		save_current_objects()
	clear_room_nodes()
	current_coord = coord
	var room: Dictionary = rooms[current_coord]
	room.visited = true
	current_room_seed = int(room.room_seed)
	room_clear_processed = bool(room.cleared)
	challenge_active = false
	if entered_from == Vector2i.ZERO:
		player.global_position = Vector2(240, 190) if room.type == "start" else Vector2(240, 135)
	else:
		player.global_position = spawn_for_entry(entered_from)
	if bool(room.initialized):
		restore_objects(room.objects)
	else:
		room.initialized = true
		initialize_room(room)
	rooms[current_coord] = room
	queue_redraw()


func initialize_room(room: Dictionary) -> void:
	match room.type:
		"start":
			spawn_interactable("station", Vector2(80, 75), {"capacity": 2, "price": 0})
		"regular":
			spawn_regular_encounter()
			spawn_vents(1 if rooms_cleared < 2 else 2)
		"treasure":
			spawn_interactable(
				"passive", Vector2(240, 130), {"item_id": ItemDB.random_passive(rng).id}
			)
		"shop":
			spawn_interactable(
				"passive", Vector2(195, 120), {"item_id": ItemDB.random_passive(rng).id, "price": 5}
			)
			spawn_interactable(
				"active", Vector2(285, 120), {"item_id": ItemDB.random_active(rng).id, "price": 7}
			)
			spawn_interactable("station", Vector2(240, 190), {"capacity": 8, "price": 1})
		"challenge":
			spawn_interactable("challenge", Vector2(240, 135))
		"secret":
			spawn_interactable("overfix", Vector2(195, 135), {"capacity": 2})
			spawn_interactable(
				"passive", Vector2(265, 135), {"item_id": ItemDB.random_passive(rng).id}
			)
			spawn_interactable("cat", Vector2(240, 195))
		"boss":
			room.cleared = false
			room_clear_processed = false
			var boss := spawn_enemy("boss", Vector2(240, 92))
			boss.state = "intro"
			boss.state_time = 1.35


func spawn_regular_encounter() -> void:
	var count := rng.randi_range(2, 3)
	var types := ["delivery", "hammer", "welder"]
	for i in count:
		var kind: String = types[rng.randi_range(0, mini(2, rooms_cleared))]
		spawn_enemy(kind, safe_enemy_position(i, count))


func safe_enemy_position(index: int, total: int) -> Vector2:
	var angle := TAU * float(index) / maxf(1.0, float(total)) + rng.randf_range(-0.3, 0.3)
	return Vector2(240, 135) + Vector2.from_angle(angle) * rng.randf_range(75.0, 125.0)


func spawn_vents(count: int) -> void:
	for i in count:
		var pos := Vector2(rng.randf_range(100, 380), rng.randf_range(80, 205))
		if pos.distance_to(player.global_position) < 65:
			pos += Vector2(85, 0)
		var vent: SteamVent = VentScript.new()
		add_child(vent)
		vent.setup(self, pos)
		hazards.append(vent)


func spawn_enemy(kind: String, at: Vector2) -> FactoryEnemy:
	var enemy: FactoryEnemy = EnemyScript.new()
	add_child(enemy)
	enemy.setup(self, kind, at)
	enemies.append(enemy)
	return enemy


func spawn_interactable(kind: String, at: Vector2, options := {}) -> FactoryInteractable:
	var object: FactoryInteractable = InteractableScript.new()
	add_child(object)
	object.setup(self, at, kind, options)
	interactables.append(object)
	return object


func spawn_enemy_projectile(
	at: Vector2, direction: Vector2, speed: float, damage: int, kind: String
) -> void:
	var projectile: EnemyProjectile = ProjectileScript.new()
	add_child(projectile)
	projectile.setup(self, at, direction, speed, damage, kind)
	projectiles.append(projectile)


func resolve_player_position(body: RefracturedPlayer) -> void:
	var p: Vector2 = body.global_position
	var direction := Vector2i.ZERO
	if p.x < ROOM_RECT.position.x:
		direction = Vector2i.LEFT
	elif p.x > ROOM_RECT.end.x:
		direction = Vector2i.RIGHT
	elif p.y < ROOM_RECT.position.y:
		direction = Vector2i.UP
	elif p.y > ROOM_RECT.end.y:
		direction = Vector2i.DOWN
	if direction == Vector2i.ZERO:
		return
	var in_gap: bool = absf(p.y - 135.0) < 24.0 if direction.x != 0 else absf(p.x - 240.0) < 26.0
	var target: Vector2i = current_coord + direction
	var room: Dictionary = rooms[current_coord]
	var can_enter: bool = rooms.has(target) and bool(room.cleared) and in_gap
	if can_enter:
		var target_room: Dictionary = rooms[target]
		can_enter = target_room.type != "secret" or bool(target_room.revealed)
	if can_enter:
		load_room(target, -direction)
		return
	body.global_position.x = clampf(
		body.global_position.x, ROOM_RECT.position.x + 2, ROOM_RECT.end.x - 2
	)
	body.global_position.y = clampf(
		body.global_position.y, ROOM_RECT.position.y + 2, ROOM_RECT.end.y - 2
	)


func spawn_for_entry(side: Vector2i) -> Vector2:
	if side == Vector2i.LEFT:
		return Vector2(41, 135)
	if side == Vector2i.RIGHT:
		return Vector2(439, 135)
	if side == Vector2i.UP:
		return Vector2(240, 41)
	return Vector2(240, 229)


func damage_enemies_arc(
	origin: Vector2,
	direction: Vector2,
	range: float,
	arc: float,
	damage: float,
	source: Node,
	continuous := false
) -> void:
	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.dead:
			continue
		var offset := enemy.global_position - origin
		if (
			offset.length() <= range + enemy.collision_radius()
			and absf(direction.angle_to(offset.normalized())) <= arc * 0.5
		):
			var force := direction * (35.0 if continuous else 60.0)
			enemy.take_damage(damage, source, force)


func damage_enemies_area(
	origin: Vector2, radius: float, damage: float, source: Node, knockback := 80.0
) -> void:
	for enemy in enemies:
		if (
			is_instance_valid(enemy)
			and not enemy.dead
			and enemy.global_position.distance_to(origin) <= radius + enemy.collision_radius()
		):
			enemy.take_damage(
				damage, source, origin.direction_to(enemy.global_position) * knockback
			)


func spawn_delayed_arc(
	origin: Vector2, direction: Vector2, range: float, arc: float, damage: float, delay: float
) -> void:
	var timer: SceneTreeTimer = get_tree().create_timer(delay)
	timer.timeout.connect(
		func():
			if is_instance_valid(self):
				damage_enemies_arc(origin, direction, range, arc, damage, player)
	)


func spawn_steam_cloud(at: Vector2, damage: float) -> void:
	damage_enemies_area(at, 30.0, damage, player, 20.0)


func magnet_burst(origin: Vector2, radius: float) -> void:
	for enemy in enemies:
		if (
			is_instance_valid(enemy)
			and not enemy.dead
			and enemy.global_position.distance_to(origin) <= radius
		):
			enemy.velocity += origin.direction_to(enemy.global_position) * 210.0
			enemy.take_damage(3.0, player)
	show_message("MAGNETIC REVERSAL!", Color("74bee0"))


func slow_hostiles(duration: float) -> void:
	slow_timer = duration
	show_message("LOCAL TIME FRACTURE", Color("b99aea"))


func enemy_defeated(enemy: FactoryEnemy, was_boss: bool) -> void:
	if was_boss:
		boss_progress = 1.0
		boss_defeat_sequence = 2.25
		for other in enemies:
			if is_instance_valid(other) and other != enemy:
				other.queue_free()
		show_message("THE WORKFORCE TURNS", Color("e6a447"), 2.0)
	else:
		var gain := 1 + player.item_count("scrap_dividend")
		scrap += gain
	enemies.erase(enemy)


func summon_for_boss() -> void:
	var live_adds := 0
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.enemy_type != "boss":
			live_adds += 1
	var to_spawn := maxi(0, 2 - live_adds)
	for i in to_spawn:
		spawn_enemy("delivery" if i == 0 else "hammer", Vector2(105 + i * 270, 185))


func check_room_clear() -> void:
	if room_clear_processed or boss_defeat_sequence > 0.0:
		return
	if has_live_enemies():
		return
	var room: Dictionary = rooms[current_coord]
	if room.type == "boss":
		return  # rewards finish the clear after defeat sequence
	if room.type == "challenge" and challenge_active:
		challenge_active = false
		room.cleared = true
		rooms[current_coord] = room
		spawn_interactable("passive", Vector2(240, 135), {"item_id": ItemDB.random_passive(rng).id})
		mark_room_cleared()
	elif room.type == "regular" and not bool(room.cleared):
		room.cleared = true
		rooms[current_coord] = room
		mark_room_cleared()


func mark_room_cleared() -> void:
	room_clear_processed = true
	rooms_cleared += 1
	player.charge_on_room()
	if rooms_cleared % 2 == 0 and rng.randf() < 0.55:
		spawn_interactable("station", Vector2(240, 135), {"capacity": 1, "price": 0})
	show_message("ROOM CLEARED", Color("efc66f"))


func spawn_boss_rewards() -> void:
	var room: Dictionary = rooms[current_coord]
	room.cleared = true
	rooms[current_coord] = room
	room_clear_processed = true
	rooms_cleared += 1
	spawn_interactable("passive", Vector2(205, 135), {"item_id": ItemDB.random_passive(rng).id})
	spawn_interactable("station", Vector2(275, 135), {"capacity": 8, "price": 0})
	spawn_interactable("exit", Vector2(240, 195), {"label": "RETURN TO LOBBY"})
	show_message("RANDOM ITEM • FREE FIX • EXIT BELOW", Color("ffe092"), 3.5)


func start_challenge() -> void:
	challenge_active = true
	room_clear_processed = false
	var room: Dictionary = rooms[current_coord]
	room.cleared = false
	rooms[current_coord] = room
	spawn_enemy("delivery", Vector2(120, 90))
	spawn_enemy("hammer", Vector2(360, 90))
	spawn_enemy("welder", Vector2(240, 195))
	show_message("CHALLENGE STARTED!", Color("e25b42"))


func has_live_enemies() -> bool:
	for enemy in enemies:
		if is_instance_valid(enemy) and not enemy.dead:
			return true
	return false


func interact_nearest() -> void:
	var nearest: FactoryInteractable
	var nearest_distance := INF
	for object in interactables:
		if is_instance_valid(object) and object.can_interact():
			var distance := object.global_position.distance_to(player.global_position)
			if distance < nearest_distance:
				nearest = object
				nearest_distance = distance
	if nearest:
		if nearest.kind == "exit":
			complete_run()
		else:
			nearest.interact()
		return
	try_reveal_secret()


func try_reveal_secret() -> void:
	if breach_charges <= 0:
		return
	var near_direction := Vector2i.ZERO
	if player.global_position.x < 48 and absf(player.global_position.y - 135) < 28:
		near_direction = Vector2i.LEFT
	elif player.global_position.x > 432 and absf(player.global_position.y - 135) < 28:
		near_direction = Vector2i.RIGHT
	elif player.global_position.y < 48 and absf(player.global_position.x - 240) < 30:
		near_direction = Vector2i.UP
	elif player.global_position.y > 222 and absf(player.global_position.x - 240) < 30:
		near_direction = Vector2i.DOWN
	if near_direction == Vector2i.ZERO:
		return
	var target: Vector2i = current_coord + near_direction
	if rooms.has(target) and rooms[target].type == "secret" and not rooms[target].revealed:
		var secret: Dictionary = rooms[target]
		secret.revealed = true
		rooms[target] = secret
		breach_charges -= 1
		show_message("SECRET WALL BREACHED", Color("c69be8"))
		queue_redraw()


func current_prompt() -> String:
	var nearest_distance := INF
	var result := ""
	for object in interactables:
		if is_instance_valid(object) and object.can_interact():
			var distance := object.global_position.distance_to(player.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				result = "E  RETURN TO LOBBY" if object.kind == "exit" else object.prompt()
	if result != "":
		return result
	if breach_charges > 0:
		var near_wall := (
			player.global_position.x < 48
			or player.global_position.x > 432
			or player.global_position.y < 48
			or player.global_position.y > 222
		)
		if near_wall:
			for direction: Vector2i in DIRECTIONS:
				var target: Vector2i = current_coord + direction
				if (
					rooms.has(target)
					and rooms[target].type == "secret"
					and not rooms[target].revealed
				):
					return "E  USE BREACH CHARGE (%d)" % breach_charges
	return ""


func save_current_objects() -> void:
	if not rooms.has(current_coord):
		return
	var saved: Array[Dictionary] = []
	for object in interactables:
		if not is_instance_valid(object):
			continue
		(
			saved
			. append(
				{
					"kind": object.kind,
					"position": object.global_position,
					"item_id": object.item_id,
					"capacity": object.capacity,
					"price": object.price,
					"consumed": object.consumed,
					"active_saved_charge": object.active_saved_charge,
					"label": object.label,
				}
			)
		)
	var room: Dictionary = rooms[current_coord]
	room.objects = saved
	rooms[current_coord] = room


func restore_objects(saved: Array) -> void:
	for data: Dictionary in saved:
		var object: FactoryInteractable = spawn_interactable(data.kind, data.position, data)
		object.consumed = data.consumed
		object.active_saved_charge = data.active_saved_charge


func clear_room_nodes() -> void:
	for list in [enemies, projectiles, hazards, interactables]:
		for node in list:
			if is_instance_valid(node):
				node.queue_free()
	enemies.clear()
	projectiles.clear()
	hazards.clear()
	interactables.clear()


func cleanup_arrays() -> void:
	for i in range(enemies.size() - 1, -1, -1):
		if not is_instance_valid(enemies[i]):
			enemies.remove_at(i)
	for i in range(projectiles.size() - 1, -1, -1):
		if not is_instance_valid(projectiles[i]):
			projectiles.remove_at(i)
	for i in range(hazards.size() - 1, -1, -1):
		if not is_instance_valid(hazards[i]):
			hazards.remove_at(i)
	for i in range(interactables.size() - 1, -1, -1):
		if not is_instance_valid(interactables[i]):
			interactables.remove_at(i)


func state_changed() -> void:
	queue_redraw()


func toggle_pause() -> void:
	is_paused = not is_paused
	if is_instance_valid(hud):
		hud.queue_redraw()
	get_tree().paused = is_paused


func show_message(value: String, color := Color.WHITE, duration := 1.6) -> void:
	message = value
	message_color = color
	message_time = duration


func complete_run() -> void:
	get_tree().paused = false
	run_ended.emit(true, run_stats())


func _on_equipment_failed() -> void:
	get_tree().paused = false
	run_ended.emit(false, run_stats())


func run_stats() -> Dictionary:
	return {
		"rooms": rooms_cleared,
		"boss_progress": boss_progress,
		"time_ms": Time.get_ticks_msec() - run_start_ms,
		"seed": seed_value
	}


func format_time() -> String:
	var total := (Time.get_ticks_msec() - run_start_ms) / 1000
	return "%02d:%02d" % [total / 60, total % 60]
