extends CharacterBody3D
class_name PrototypeUnit

@export var move_speed: float = 5.5
@export var stopping_distance: float = 0.25
@export var unit_type: String = "infantry"

var _destination: Vector3
var _has_destination := false
var _selection_ring: MeshInstance3D

func _ready() -> void:
	add_to_group("selectable_unit")
	_destination = global_position
	if unit_type == "armor":
		move_speed = 4.0
	_build_visuals()

func _physics_process(_delta: float) -> void:
	if not _has_destination:
		velocity = Vector3.ZERO
		return

	var offset := _destination - global_position
	offset.y = 0.0
	if offset.length() <= stopping_distance:
		_has_destination = false
		velocity = Vector3.ZERO
		return

	var direction := offset.normalized()
	velocity = direction * move_speed
	look_at(global_position + direction, Vector3.UP)
	move_and_slide()

func move_to(world_position: Vector3) -> void:
	_destination = Vector3(world_position.x, global_position.y, world_position.z)
	_has_destination = true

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
		body_material.albedo_color = Color(0.34, 0.39, 0.28)
		body_material.metallic = 0.42
		ring_radius = 1.55
	else:
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.55
		capsule.height = 1.8
		body_mesh.mesh = capsule
		body_mesh.position.y = 0.95
		body_material.albedo_color = Color(0.16, 0.34, 0.72)
		body_material.metallic = 0.18
	body_material.roughness = 0.55
	body_mesh.material_override = body_material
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
