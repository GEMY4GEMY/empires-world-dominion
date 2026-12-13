extends Node3D
class_name FreeStrategyCamera

## Free strategy camera: orbit, pan, pitch, zoom, and overview reset.
## Attach to a Node3D with a PitchPivot/Camera3D child hierarchy.

@export var move_speed: float = 24.0
@export var fast_move_multiplier: float = 2.0
@export var rotation_speed: float = 1.8
@export var mouse_sensitivity: float = 0.004
@export var zoom_step: float = 4.0
@export var min_zoom: float = 8.0
@export var max_zoom: float = 55.0
@export var min_pitch_degrees: float = 18.0
@export var max_pitch_degrees: float = 78.0
@export var start_pitch_degrees: float = 48.0
@export var start_zoom: float = 30.0

@onready var pitch_pivot: Node3D = $PitchPivot
@onready var camera: Camera3D = $PitchPivot/Camera3D

var _orbiting := false
var _pitch_radians: float

func _ready() -> void:
	_pitch_radians = deg_to_rad(start_pitch_degrees)
	pitch_pivot.rotation.x = -_pitch_radians
	camera.position = Vector3(0.0, 0.0, start_zoom)
	camera.current = true

func _process(delta: float) -> void:
	_handle_keyboard_motion(delta)
	_handle_keyboard_rotation(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_orbiting = event.pressed
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _orbiting else Input.MOUSE_MODE_VISIBLE
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_zoom(camera.position.z - zoom_step)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_zoom(camera.position.z + zoom_step)

	elif event is InputEventMouseMotion and _orbiting:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_pitch_radians = clamp(
			_pitch_radians - event.relative.y * mouse_sensitivity,
			deg_to_rad(min_pitch_degrees),
			deg_to_rad(max_pitch_degrees)
		)
		pitch_pivot.rotation.x = -_pitch_radians

	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_HOME:
			reset_overview()

func _handle_keyboard_motion(delta: float) -> void:
	var input_2d := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	)
	if input_2d.length_squared() <= 0.001:
		return

	input_2d = input_2d.normalized()
	var forward := -global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := global_transform.basis.x
	right.y = 0.0
	right = right.normalized()

	var speed := move_speed
	if Input.is_key_pressed(KEY_SHIFT):
		speed *= fast_move_multiplier
	global_position += (right * input_2d.x + forward * input_2d.y) * speed * delta

func _handle_keyboard_rotation(delta: float) -> void:
	var rotation_input := float(Input.is_key_pressed(KEY_E)) - float(Input.is_key_pressed(KEY_Q))
	rotate_y(rotation_input * rotation_speed * delta)

	var height_input := float(Input.is_key_pressed(KEY_R)) - float(Input.is_key_pressed(KEY_F))
	if absf(height_input) > 0.0:
		_set_zoom(camera.position.z - height_input * move_speed * delta)

func _set_zoom(value: float) -> void:
	camera.position.z = clamp(value, min_zoom, max_zoom)

func reset_overview() -> void:
	global_position = Vector3.ZERO
	rotation.y = 0.0
	_pitch_radians = deg_to_rad(start_pitch_degrees)
	pitch_pivot.rotation.x = -_pitch_radians
	_set_zoom(start_zoom)
