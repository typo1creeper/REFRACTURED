class_name EnemyProjectile
extends Node2D

var world
var direction := Vector2.RIGHT
var speed := 150.0
var damage := 1
var lifetime := 4.0
var kind := "nail"
var embedded := 0.0


func setup(
	owner_world,
	at: Vector2,
	dir: Vector2,
	move_speed: float,
	hit_damage: int,
	projectile_kind: String
) -> void:
	world = owner_world
	global_position = at
	direction = dir.normalized()
	speed = move_speed
	damage = hit_damage
	kind = projectile_kind
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	if embedded > 0.0:
		embedded -= delta
		if embedded <= 0.0:
			queue_free()
		return
	var scaled: float = delta * float(world.hostile_time_scale)
	global_position += direction * speed * scaled
	lifetime -= scaled
	if global_position.distance_to(world.player.global_position) < 10.0:
		world.player.take_damage(damage, global_position, "projectile")
		queue_free()
		return
	if (
		global_position.x < 27
		or global_position.x > 453
		or global_position.y < 27
		or global_position.y > 243
	):
		embedded = 0.35
		global_position.x = clampf(global_position.x, 27.0, 453.0)
		global_position.y = clampf(global_position.y, 27.0, 243.0)
		queue_redraw()
	if lifetime <= 0.0:
		queue_free()


func _draw() -> void:
	draw_line(Vector2(-8, 0), Vector2(7, 0), Color("d5d2bd"), 2)
	draw_line(Vector2(-7, -3), Vector2(-7, 3), Color("8c765a"), 2)
