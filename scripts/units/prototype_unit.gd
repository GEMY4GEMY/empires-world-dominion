extends CharacterBody3D
class_name PrototypeUnit

@export var move_speed: float = 5.5
@export var stopping_distance: float = 0.25
@export var unit_type: String = "infantry"
@export var faction: String = "player"
@export var max_health: float = 100.0
@export var attack_damage: float = 12.0
@export var attack_range: float = 3.0
@export var attack_interval: float = 1.0

var health: float
var _destination: Vector3
var _has_destination := false
var _selection_ring: MeshInstance3D
var _health_bar_root: Node3D
var _health_fill: MeshInstance3D
var _health_fill_material: StandardMaterial3D
var _attack_target: Node3D
var _attack_timer := 0.0
var _ai_scan_timer := 0.0
var _body_material: StandardMaterial3D

func _ready() -> void:
	health = max_health
	if faction == "player":
		add_to_group("player_units")
		add_to_group("selectable_unit")
	else:
		add_to_group("hostile_units")
	_destination = global_position
	if unit_type == "armor":
		move_speed = 4.0
		max_health = 220.0
		health = max_health
		attack_damage = 28.0
		attack_range = 5.5
	_build_visuals()
	_create_health_bar()

func _physics_process(delta: float) -> void:
	_update_health_bar()
	_attack_timer = maxf(0.0, _attack_timer - delta)
	if faction == "hostile" and not is_instance_valid(_attack_target):
		_ai_scan_timer -= delta
		if _ai_scan_timer <= 0.0:
			_ai_scan_timer = 0.5
			_attack_target = _find_nearest_player_unit()

	if is_instance_valid(_attack_target):
		var target_position := _attack_target.global_position
		var offset := target_position - global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance <= attack_range:
			velocity = Vector3.ZERO
			if distance > 0.05:
				look_at(global_position + offset.normalized(), Vector3.UP)
			if _attack_timer <= 0.0:
				_spawn_impact_effect(_attack_target)
				_attack_target.call("take_damage", attack_damage)
				_attack_timer = attack_interval
			return
		if distance > 0.05:
			var direction := offset.normalized()
			velocity = direction * move_speed
			look_at(global_position + direction, Vector3.UP)
			move_and_slide()
		return

	if not _has_destination:
		velocity = Vector3.ZERO
		return
	var move_offset := _destination - global_position
	move_offset.y = 0.0
	if move_offset.length() <= stopping_distance:
		_has_destination = false
		velocity = Vector3.ZERO
		return
	var move_direction := move_offset.normalized()
	velocity = move_direction * move_speed
	look_at(global_position + move_direction, Vector3.UP)
	move_and_slide()

func _find_nearest_player_unit() -> Node3D:
	var nearest: Node3D
	var nearest_distance := INF
	for candidate in get_tree().get_nodes_in_group("player_units"):
		if candidate is Node3D and is_instance_valid(candidate):
			var distance := global_position.distance_to(candidate.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest = candidate
	return nearest

func move_to(world_position: Vector3) -> void:
	_attack_target = null
	_destination = Vector3(world_position.x, global_position.y, world_position.z)
	_has_destination = true

func attack_target(target: Node3D) -> void:
	if not is_instance_valid(target) or not target.is_in_group("hostile_units"):
		return
	_attack_target = target
	_has_destination = false

func take_damage(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	health = maxf(0.0, health - amount)
	_flash_body()
	_update_health_bar()
	if health <= 0.0:
		queue_free()

func _flash_body() -> void:
	if not is_instance_valid(_body_material):
		return
	var original_color := _body_material.albedo_color
	_body_material.albedo_color = Color(1.0, 0.78, 0.62)
	var flash_tween := create_tween()
	flash_tween.tween_property(_body_material, "albedo_color", original_color, 0.14)

func _spawn_impact_effect(target: Node3D) -> void:
	if not is_instance_valid(target):
		return
	var effect := MeshInstance3D.new()
	var impact_mesh := SphereMesh.new()
	var impact_size := 0.48 if unit_type == "armor" else 0.22
	impact_mesh.radius = impact_size
	impact_mesh.height = impact_size * 2.0
	effect.mesh = impact_mesh
	var impact_material := StandardMaterial3D.new()
	impact_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	impact_material.emission_enabled = true
	impact_material.emission = Color(1.0, 0.32, 0.06) if unit_type == "armor" else Color(1.0, 0.82, 0.18)
	impact_material.albedo_color = impact_material.emission
	effect.material_override = impact_material
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	scene_root.add_child(effect)
	effect.global_position = target.global_position + Vector3(0.0, 1.0, 0.0)
	_spawn_projectile_tracer(target, scene_root)
	effect.scale = Vector3.ONE * 0.35
	var impact_tween := create_tween()
	impact_tween.tween_property(effect, "scale", Vector3.ONE * 1.8, 0.16)
	impact_tween.tween_callback(Callable(effect, "queue_free"))

func _spawn_projectile_tracer(target: Node3D, scene_root: Node) -> void:
	var projectile := MeshInstance3D.new()
	var projectile_mesh := SphereMesh.new()
	projectile_mesh.radius = 0.13 if unit_type == "armor" else 0.075
	projectile_mesh.height = projectile_mesh.radius * 2.0
	projectile.mesh = projectile_mesh
	var projectile_material := StandardMaterial3D.new()
	projectile_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	projectile_material.emission_enabled = true
	projectile_material.emission = Color(1.0, 0.38, 0.08) if unit_type == "armor" else Color(1.0, 0.9, 0.42)
	projectile_material.albedo_color = projectile_material.emission
	projectile.material_override = projectile_material
	scene_root.add_child(projectile)
	projectile.global_position = global_position + Vector3(0.0, 1.0, 0.0)
	var destination := target.global_position + Vector3(0.0, 1.0, 0.0)
	var travel_time := clampf(global_position.distance_to(target.global_position) / 45.0, 0.06, 0.18)
	var tracer_tween := create_tween()
	tracer_tween.tween_property(projectile, "global_position", destination, travel_time)
	tracer_tween.tween_callback(Callable(projectile, "queue_free"))

func _create_health_bar() -> void:
	_health_bar_root = Node3D.new()
	_health_bar_root.name = "HealthBar"
	_health_bar_root.position.y = 2.35 if unit_type == "infantry" else 2.0
	add_child(_health_bar_root)

	var background := MeshInstance3D.new()
	var background_mesh := BoxMesh.new()
	background_mesh.size = Vector3(1.9, 0.16, 0.06)
	background.mesh = background_mesh
	var background_material := StandardMaterial3D.new()
	background_material.albedo_color = Color(0.035, 0.035, 0.035, 0.95)
	background_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	background_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	background_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	background.material_override = background_material
	_health_bar_root.add_child(background)

	_health_fill = MeshInstance3D.new()
	var fill_mesh := BoxMesh.new()
	fill_mesh.size = Vector3(1.8, 0.11, 0.075)
	_health_fill.mesh = fill_mesh
	_health_fill.position.z = -0.045
	_health_fill_material = StandardMaterial3D.new()
	_health_fill_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_health_fill_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_health_fill.material_override = _health_fill_material
	_health_bar_root.add_child(_health_fill)
	_update_health_bar()

func _update_health_bar() -> void:
	if not is_instance_valid(_health_fill):
		return
	var ratio := clampf(health / maxf(max_health, 1.0), 0.0, 1.0)
	_health_fill.scale.x = ratio
	_health_fill.position.x = -0.9 * (1.0 - ratio)
	if ratio > 0.6:
		_health_fill_material.albedo_color = Color(0.18, 0.85, 0.25)
	elif ratio > 0.3:
		_health_fill_material.albedo_color = Color(0.95, 0.72, 0.12)
	else:
		_health_fill_material.albedo_color = Color(0.9, 0.12, 0.1)

func set_selected(is_selected: bool) -> void:
	if is_instance_valid(_selection_ring):
		_selection_ring.visible = is_selected

func _build_visuals() -> void:
	var body_mesh := MeshInstance3D.new()
	body_mesh.name = "UnitBody"
	var body_material := StandardMaterial3D.new()
	var ring_radius := 0.9
	if unit_type == "armor":
		var chassis := BoxMesh.new()
		chassis.size = Vector3(2.3, 0.8, 3.0)
		body_mesh.mesh = chassis
		body_mesh.position.y = 0.65
		ring_radius = 1.55
	else:
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.55
		capsule.height = 1.8
		body_mesh.mesh = capsule
		body_mesh.position.y = 0.95
	body_material.albedo_color = Color(0.72, 0.18, 0.16) if faction == "hostile" else (Color(0.34, 0.39, 0.28) if unit_type == "armor" else Color(0.16, 0.34, 0.72))
	body_material.metallic = 0.42 if unit_type == "armor" else 0.12
	body_material.roughness = 0.55
	body_mesh.material_override = body_material
	_body_material = body_material
	add_child(body_mesh)

	if unit_type == "armor":
		var turret := MeshInstance3D.new()
		var turret_mesh := CylinderMesh.new()
		turret_mesh.top_radius = 0.48
		turret_mesh.bottom_radius = 0.58
		turret_mesh.height = 0.48
		turret.mesh = turret_mesh
		turret.position = Vector3(0.0, 1.18, -0.1)
		turret.material_override = body_material
		add_child(turret)
		var barrel := MeshInstance3D.new()
		var barrel_mesh := BoxMesh.new()
		barrel_mesh.size = Vector3(0.16, 0.16, 1.25)
		barrel.mesh = barrel_mesh
		barrel.position = Vector3(0.0, 1.25, -0.9)
		barrel.material_override = body_material
		add_child(barrel)

	var ring := MeshInstance3D.new()
	ring.name = "SelectionRing"
	var torus := TorusMesh.new()
	torus.inner_radius = ring_radius * 0.8
	torus.outer_radius = ring_radius
	ring.mesh = torus
	ring.position.y = 0.08
	ring.visible = false
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color(0.25, 0.9, 1.0)
	ring_material.emission_enabled = true
	ring_material.emission = Color(0.08, 0.55, 0.75)
	ring.material_override = ring_material
	add_child(ring)
	_selection_ring = ring

	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	if unit_type == "armor":
		var box_shape := BoxShape3D.new()
		box_shape.size = Vector3(2.3, 1.5, 3.0)
		collision.shape = box_shape
		collision.position.y = 0.75
	else:
		var capsule_shape := CapsuleShape3D.new()
		capsule_shape.radius = 0.55
		capsule_shape.height = 1.8
		collision.shape = capsule_shape
		collision.position.y = 0.95
	add_child(collision)
