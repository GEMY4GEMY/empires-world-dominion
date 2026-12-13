extends CharacterBody3D
class_name PrototypeUnit

@export var move_speed: float = 5.5
@export var stopping_distance: float = 0.25

var _destination: Vector3
var _has_destination := false
var _selection_ring: MeshInstance3D

func _ready() -> void:
	add_to_group("selectable_unit")
	_destination = global_position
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
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.55
	capsule.height = 1.8
	body_mesh.mesh = capsule
	body_mesh.position.y = 0.95

	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.16, 0.34, 0.72)
	body_material.metallic = 0.18
	body_material.roughness = 0.55
	body_mesh.material_override = body_material
	add_child(body_mesh)

	var ring := MeshInstance3D.new()
	ring.name = "SelectionRing"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.72
	torus.outer_radius = 0.9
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
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.55
	capsule_shape.height = 1.8
	collision.shape = capsule_shape
	collision.position.y = 0.95
	add_child(collision)
