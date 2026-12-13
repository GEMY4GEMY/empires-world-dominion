extends Node3D

const CAMERA_SCRIPT := preload("res://scripts/camera/free_strategy_camera.gd")
const UNIT_SCRIPT := preload("res://scripts/units/prototype_unit.gd")
const ECONOMY_SCRIPT := preload("res://scripts/core/nation_economy.gd")

var selected_unit: Node3D
var status_label: Label
var economy: Node
var economy_labels: Dictionary = {}
var placement_mode := ""
var placed_building_count := 0
var placed_building_positions: Array[Vector3] = []
var placed_building_types: Array[String] = []
var units_root: Node3D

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
	if collider is Node3D and (collider as Node3D).is_in_group("hostile_units"):
		if is_instance_valid(selected_unit):
			selected_unit.call("attack_target", collider as Node3D)
			_set_status("Attack order issued.")
		else:
			_set_status("Select one of your units before choosing an enemy.")
	elif collider is Node3D and collider.is_in_group("selectable_unit"):
		_select_unit(collider as Node3D)
	elif collider is Node3D and (collider as Node3D).is_in_group("ground"):
		if not placement_mode.is_empty():
			_place_building(placement_mode, hit.get("position", Vector3.ZERO))
		elif is_instance_valid(selected_unit):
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
	units_root = Node3D.new()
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
		unit.set("faction", "player")
		units_root.add_child(unit)
	_spawn_hostile_unit(Vector3(58.0, 0.0, 48.0), "infantry")
	_spawn_hostile_unit(Vector3(64.0, 0.0, 54.0), "armor")

func _spawn_hostile_unit(spawn_position: Vector3, kind: String) -> void:
	var enemy := CharacterBody3D.new()
	enemy.set_script(UNIT_SCRIPT)
	enemy.position = spawn_position
	enemy.collision_layer = 2
	enemy.collision_mask = 1
	enemy.set("unit_type", kind)
	enemy.set("faction", "hostile")
	units_root.add_child(enemy)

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
	panel.offset_bottom = 520.0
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

	var building_options := [
		["industrial", "Build Industrial (2,500 / 100 steel)"],
		["residential", "Build Residential (1,800 / 20 steel)"],
		["commercial", "Build Commercial (2,200 / 35 steel)"],
		["agricultural", "Build Farm (1,600 / 15 steel)"],
		["military", "Build Military Base (3,200 / 150 steel)"]
	]
	for option in building_options:
		var build_button := Button.new()
		build_button.text = option[1]
		build_button.pressed.connect(_on_building_button_pressed.bind(option[0]))
		column.add_child(build_button)

	var army_heading := Label.new()
	army_heading.text = "ARMY RECRUITMENT"
	army_heading.add_theme_font_size_override("font_size", 16)
	column.add_child(army_heading)

	var infantry_button := Button.new()
	infantry_button.text = "Recruit Infantry (500 / 25 steel)"
	infantry_button.pressed.connect(_on_recruit_pressed.bind("infantry"))
	column.add_child(infantry_button)

	var armor_button := Button.new()
	armor_button.text = "Recruit Armor (1,400 / 80 steel)"
	armor_button.pressed.connect(_on_recruit_pressed.bind("armor"))
	column.add_child(armor_button)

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
	economy_labels["industry"].text = "Industry: " + str(state["industrial_districts"]) + " | Homes: " + str(state["residential_districts"]) + " | Shops: " + str(state["commercial_districts"]) + " | Farms: " + str(state["agricultural_districts"]) + " | Bases: " + str(state["military_bases"]) + " | Infantry: " + str(state["infantry_units"]) + " | Armor: " + str(state["armored_units"])

func _on_recruit_pressed(unit_type: String) -> void:
	if not economy.call("recruit_unit", unit_type):
		_set_status("Recruitment requires a military base and sufficient treasury, steel, and population.")
		return
	var spawn_position := _get_recruitment_position()
	var unit := CharacterBody3D.new()
	unit.set_script(UNIT_SCRIPT)
	unit.position = spawn_position
	unit.collision_layer = 2
	unit.collision_mask = 1
	unit.set("unit_type", unit_type)
	unit.set("faction", "player")
	unit.add_to_group("campaign_unit")
	units_root.add_child(unit)
	_set_status(unit_type.capitalize() + " unit recruited and deployed.")

func _get_recruitment_position() -> Vector3:
	for i in range(placed_building_types.size()):
		if placed_building_types[i] == "military":
			var p: Vector3 = placed_building_positions[i]
			var army_state: Dictionary = economy.call("get_state")
			var deployed_count := int(army_state["infantry_units"]) + int(army_state["armored_units"])
			return p + Vector3(7.0 + float(deployed_count % 3) * 2.0, 0.0, 0.0)
	return Vector3(18.0, 0.0, 18.0)

func _on_building_button_pressed(building_type: String) -> void:
	placement_mode = building_type
	var descriptions := {
		"industrial": "Industrial district: 2,500 treasury + 100 steel.",
		"residential": "Residential district: 1,800 treasury + 20 steel.",
		"commercial": "Commercial district: 2,200 treasury + 35 steel.",
		"agricultural": "Farm: 1,600 treasury + 15 steel.",
		"military": "Military base: 3,200 treasury + 150 steel."
	}
	_set_status("BUILD MODE: click an open site. " + descriptions.get(building_type, ""))

func _place_building(building_type: String, world_position: Vector3) -> void:
	if not _is_build_site_clear(world_position):
		_set_status("Invalid site: avoid roads, existing blocks, and other buildings.")
		return
	if not economy.call("place_building", building_type):
		_set_status("Insufficient treasury or steel for this building.")
		placement_mode = ""
		return
	_spawn_building(building_type, world_position)
	placement_mode = ""
	_set_status(building_type.capitalize() + " building placed. Resources deducted.")

func _on_save_pressed() -> void:
	var save_data := {
		"version": 3,
		"economy": economy.call("get_state"),
		"buildings": [],
		"army": []
	}
	for unit in units_root.get_children():
		if unit is Node3D and unit.is_in_group("campaign_unit"):
			save_data["army"].append({
				"type": str(unit.get("unit_type")),
				"x": unit.position.x,
				"z": unit.position.z
			})
	for i in range(placed_building_positions.size()):
		var building_position: Vector3 = placed_building_positions[i]
		save_data["buildings"].append({
			"type": placed_building_types[i],
			"x": building_position.x,
			"z": building_position.z
		})
	var file := FileAccess.open("user://empires_campaign.json", FileAccess.WRITE)
	if file == null:
		_set_status("Save failed. Check write permissions.")
		return
	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()
	_set_status("Campaign, economy, and all building types saved.")

func _on_load_pressed() -> void:
	if not FileAccess.file_exists("user://empires_campaign.json"):
		_set_status("No saved campaign found.")
		return
	var file := FileAccess.open("user://empires_campaign.json", FileAccess.READ)
	if file == null:
		_set_status("Could not open campaign save.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		_set_status("Save file is invalid.")
		return
	var save_data: Dictionary = parsed
	var economy_data: Variant = save_data.get("economy", {})
	if not economy_data is Dictionary:
		_set_status("Save file has no valid economy data.")
		return
	economy.call("restore_state", economy_data)
	_clear_placed_buildings()
	var buildings: Variant = save_data.get("buildings", [])
	if buildings is Array:
		for item in buildings:
			if item is Dictionary:
				var building_type := str(item.get("type", "industrial"))
				if not ["industrial", "residential", "commercial", "agricultural", "military"].has(building_type):
					continue
				var restored_position := Vector3(float(item.get("x", 0.0)), 0.0, float(item.get("z", 0.0)))
				_spawn_building(building_type, restored_position)
	else:
		var legacy_buildings: Variant = save_data.get("industrial_buildings", [])
		if legacy_buildings is Array:
			for item in legacy_buildings:
				if item is Dictionary:
					_spawn_building("industrial", Vector3(float(item.get("x", 0.0)), 0.0, float(item.get("z", 0.0))))
	var saved_army: Variant = save_data.get("army", [])
	if saved_army is Array:
		for soldier in units_root.get_children():
			if soldier.is_in_group("campaign_unit"):
				soldier.queue_free()
		for item in saved_army:
			if item is Dictionary:
				var unit_type := str(item.get("type", "infantry"))
				if not ["infantry", "armor"].has(unit_type):
					continue
				var unit := CharacterBody3D.new()
				unit.set_script(UNIT_SCRIPT)
				unit.position = Vector3(float(item.get("x", 18.0)), 0.0, float(item.get("z", 18.0)))
				unit.collision_layer = 2
				unit.collision_mask = 1
				unit.set("unit_type", unit_type)
				unit.set("faction", "player")
				unit.add_to_group("campaign_unit")
				units_root.add_child(unit)
	_set_status("Campaign, buildings, and army roster loaded.")

func _clear_placed_buildings() -> void:
	for child in get_children():
		if child is Node3D and child.name.begins_with("Building_"):
			child.queue_free()
	placed_building_positions.clear()
	placed_building_types.clear()
	placed_building_count = 0

func _spawn_building(building_type: String, world_position: Vector3) -> void:
	placed_building_count += 1
	placed_building_positions.append(Vector3(world_position.x, 0.0, world_position.z))
	placed_building_types.append(building_type)
	var building := Node3D.new()
	building.name = "Building_%s_%02d" % [building_type, placed_building_count]
	building.position = Vector3(world_position.x, 0.0, world_position.z)
	add_child(building)

	var building_colors := {
		"industrial": Color(0.42, 0.48, 0.53),
		"residential": Color(0.78, 0.61, 0.42),
		"commercial": Color(0.30, 0.58, 0.72),
		"agricultural": Color(0.34, 0.58, 0.30),
		"military": Color(0.43, 0.48, 0.35)
	}
	var building_sizes := {
		"industrial": Vector3(7.0, 3.2, 6.0),
		"residential": Vector3(5.0, 5.5, 5.0),
		"commercial": Vector3(6.0, 4.2, 6.0),
		"agricultural": Vector3(8.0, 0.7, 8.0),
		"military": Vector3(8.0, 3.8, 7.0)
	}
	var size: Vector3 = building_sizes[building_type]
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	body.mesh = mesh
	body.position.y = size.y * 0.5
	var material := StandardMaterial3D.new()
	material.albedo_color = building_colors[building_type]
	material.metallic = 0.18 if building_type == "industrial" else 0.0
	material.roughness = 0.78
	body.material_override = material
	building.add_child(body)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(size.x + 0.5, 0.3, size.z + 0.5)
	roof.mesh = roof_mesh
	roof.position.y = size.y + 0.15
	var roof_material := StandardMaterial3D.new()
	roof_material.albedo_color = building_colors[building_type].darkened(0.28)
	roof.material_override = roof_material
	building.add_child(roof)

func _is_build_site_clear(world_position: Vector3) -> bool:
	var x := world_position.x
	var z := world_position.z
	if absf(x) < 7.0 or absf(z) < 7.0:
		return false
	if absf(x) > 105.0 or absf(z) > 105.0:
		return false
	for block_x in range(-3, 4):
		for block_z in range(-3, 4):
			if abs(block_x) <= 1 or abs(block_z) <= 1:
				continue
			var block_center := Vector3(float(block_x) * 15.0, 0.0, float(block_z) * 15.0)
			if Vector2(x, z).distance_to(Vector2(block_center.x, block_center.z)) < 9.0:
				return false
	for existing_position in placed_building_positions:
		if Vector2(x, z).distance_to(Vector2(existing_position.x, existing_position.z)) < 10.0:
			return false
	return true

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	var title := Label.new()
	title.position = Vector2(24.0, 20.0)
	title.add_theme_font_size_override("font_size", 20)
	title.text = "EMPIRES: WORLD DOMINION  |  MILITARY PROTOTYPE 0.5"
	layer.add_child(title)

	var help := Label.new()
	help.position = Vector2(24.0, 54.0)
	help.add_theme_font_size_override("font_size", 14)
	help.text = "WASD: Camera  |  Right Mouse: Orbit  |  Wheel: Zoom  |  Select friendly unit, then click enemy to attack or ground to move."
	layer.add_child(help)

	status_label = Label.new()
	status_label.position = Vector2(24.0, 82.0)
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.text = "Left-click a blue unit to select it, then left-click open ground to move."
	layer.add_child(status_label)
