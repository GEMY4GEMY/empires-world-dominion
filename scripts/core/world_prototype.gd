extends Node3D

const CAMERA_SCRIPT := preload("res://scripts/camera/free_strategy_camera.gd")
const UNIT_SCRIPT := preload("res://scripts/units/prototype_unit.gd")
const ECONOMY_SCRIPT := preload("res://scripts/core/nation_economy.gd")

var selected_unit: Node3D
var status_label: Label
var economy: Node
var economy_labels: Dictionary = {}

func _ready() -> void:
	_create_environment()
	_create_ground()
	_create_test_city()
	_create_camera()
	_create_test_units()
	_create_hud()
	_create_economy()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_handle_world_click(event.position)
		get_viewport().set_input_as_handled()

func _handle_world_click(screen_position: Vector2) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return

	var ray_origin := camera.project_ray_origin(screen_position)
	var ray_direction := camera.project_ray_normal(screen_position)
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_direction * 1000.0)
	query.collision_mask = 3
	var hit := get_world_3d().direct_space_state.intersect_ray(query)

	if hit.is_empty():
		return

	var collider: Object = hit.get("collider")
	if collider is Node3D and collider.is_in_group("selectable_unit"):
		_select_unit(collider as Node3D)
	elif collider is Node3D and (collider as Node3D).is_in_group("ground"):
		if is_instance_valid(selected_unit):
			selected_unit.call("move_to", hit.get("position", Vector3.ZERO))
			_set_status("Move order issued.")
		else:
			_set_status("Select a unit first.")

func _select_unit(unit: Node3D) -> void:
	if is_instance_valid(selected_unit):
		selected_unit.call("set_selected", false)

	selected_unit = unit
	selected_unit.call("set_selected", true)
	_set_status("Selected: Field Unit")

func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message

func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.65
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)

func _create_ground() -> void:
	var ground_body := StaticBody3D.new()
	ground_body.name = "Ground"
	ground_body.add_to_group("ground")
	ground_body.collision_layer = 1
	add_child(ground_body)

	var ground := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(240.0, 240.0)
	ground.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.19, 0.27, 0.20)
	material.roughness = 1.0
	ground.material_override = material
	ground_body.add_child(ground)

	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(240.0, 0.2, 240.0)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.1
	ground_body.add_child(floor_collision)

func _create_test_city() -> void:
	var city := Node3D.new()
	city.name = "TestCity"
	add_child(city)

	var road_material := StandardMaterial3D.new()
	road_material.albedo_color = Color(0.12, 0.14, 0.16)
	road_material.roughness = 0.95
	_add_box(city, "MainRoad", Vector3(0.0, 0.04, 0.0), Vector3(150.0, 0.08, 9.0), road_material)
	_add_box(city, "CrossRoad", Vector3(0.0, 0.045, 0.0), Vector3(9.0, 0.09, 150.0), road_material)

	var building_colors: Array[Color] = [
		Color(0.55, 0.61, 0.67),
		Color(0.67, 0.62, 0.52),
		Color(0.42, 0.52, 0.59),
		Color(0.72, 0.72, 0.68)
	]
	var index := 0
	for x in range(-3, 4):
		for z in range(-3, 4):
			if abs(x) <= 1 or abs(z) <= 1:
				continue
			var height := 4.0 + float(abs(x * 3 + z * 5) % 5) * 1.8
			var width := 5.0 + float(abs(x + z * 2) % 3)
			var material := StandardMaterial3D.new()
			material.albedo_color = building_colors[index % building_colors.size()]
			material.roughness = 0.85
			_add_box(
				city,
				"Building_%02d" % index,
				Vector3(float(x) * 15.0, height * 0.5, float(z) * 15.0),
				Vector3(width, height, width),
				material
			)
			index += 1

func _add_box(parent: Node3D, node_name: String, position: Vector3, size: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	instance.mesh = box
	instance.position = position
	instance.material_override = material
	parent.add_child(instance)

func _create_camera() -> void:
	# Build the complete hierarchy before entering the scene tree so @onready paths resolve.
	var rig := Node3D.new()
	rig.name = "CameraRig"

	var pitch_pivot := Node3D.new()
	pitch_pivot.name = "PitchPivot"
	rig.add_child(pitch_pivot)

	var camera := Camera3D.new()
	camera.name = "Camera3D"
	pitch_pivot.add_child(camera)

	rig.set_script(CAMERA_SCRIPT)
	add_child(rig)

func _create_test_units() -> void:
	var units_root := Node3D.new()
	units_root.name = "TestUnits"
	add_child(units_root)

	var spawn_positions: Array[Vector3] = [
		Vector3(-5.0, 0.0, 15.0),
		Vector3(0.0, 0.0, 17.5),
		Vector3(5.0, 0.0, 15.0)
	]

	for spawn_position in spawn_positions:
		var unit := CharacterBody3D.new()
		unit.set_script(UNIT_SCRIPT)
		unit.position = spawn_position
		unit.collision_layer = 2
		unit.collision_mask = 1
		units_root.add_child(unit)


func _create_economy() -> void:
	economy = Node.new()
	economy.name = "NationEconomy"
	economy.set_script(ECONOMY_SCRIPT)
	add_child(economy)
	economy.connect("changed", Callable(self, "_refresh_economy_hud"))
	_create_economy_panel()
	_refresh_economy_hud(economy.call("get_state"))

func _create_economy_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "EconomyHUD"
	add_child(layer)

	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -310.0
	panel.offset_right = -20.0
	panel.offset_top = 20.0
	panel.offset_bottom = 330.0
	layer.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = "NATION OVERVIEW"
	heading.add_theme_font_size_override("font_size", 18)
	column.add_child(heading)

	for key in ["treasury", "population", "food", "steel", "income", "upkeep", "industry"]:
		var value_label := Label.new()
		value_label.text = key.capitalize() + ": --"
		column.add_child(value_label)
		economy_labels[key] = value_label

	var build_button := Button.new()
	build_button.text = "Build Industrial District (2,500)"
	build_button.pressed.connect(_on_build_industry_pressed)
	column.add_child(build_button)

	var save_button := Button.new()
	save_button.text = "Save Campaign"
	save_button.pressed.connect(_on_save_pressed)
	column.add_child(save_button)

	var load_button := Button.new()
	load_button.text = "Load Campaign"
	load_button.pressed.connect(_on_load_pressed)
	column.add_child(load_button)

func _refresh_economy_hud(state: Dictionary) -> void:
	if economy_labels.is_empty():
		return
	economy_labels["treasury"].text = "Treasury: " + str(state["treasury"])
	economy_labels["population"].text = "Population: " + str(state["population"])
	economy_labels["food"].text = "Food: " + str(state["food"])
	economy_labels["steel"].text = "Steel: " + str(state["steel"])
	economy_labels["income"].text = "Daily income: " + str(state["daily_income"])
	economy_labels["upkeep"].text = "Daily upkeep: " + str(state["daily_upkeep"])
	economy_labels["industry"].text = "Industrial districts: " + str(state["industrial_districts"])

func _on_build_industry_pressed() -> void:
	if economy.call("build_industrial_district"):
		_set_status("Industrial district commissioned.")
	else:
		_set_status("Not enough treasury to build an industrial district.")

func _on_save_pressed() -> void:
	if economy.call("save_game"):
		_set_status("Campaign saved on this computer.")
	else:
		_set_status("Save failed. Check write permissions.")

func _on_load_pressed() -> void:
	if economy.call("load_game"):
		_set_status("Campaign loaded.")
	else:
		_set_status("No valid local save was found.")

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	var title := Label.new()
	title.position = Vector2(24.0, 20.0)
	title.add_theme_font_size_override("font_size", 20)
	title.text = "EMPIRES: WORLD DOMINION  |  PROTOTYPE 0.2"
	layer.add_child(title)

	var help := Label.new()
	help.position = Vector2(24.0, 54.0)
	help.add_theme_font_size_override("font_size", 14)
	help.text = "WASD: Move Camera  |  Right Mouse: Orbit  |  Wheel: Zoom  |  Q/E: Rotate  |  R/F: Elevation  |  HOME: Overview"
	layer.add_child(help)

	status_label = Label.new()
	status_label.position = Vector2(24.0, 82.0)
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.text = "Left-click a blue unit to select it, then left-click open ground to move."
	layer.add_child(status_label)
