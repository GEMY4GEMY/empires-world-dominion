extends Node3D

const CAMERA_SCRIPT := preload("res://scripts/camera/free_strategy_camera.gd")

func _ready() -> void:
	_create_environment()
	_create_ground()
	_create_test_city()
	_create_camera()
	_create_hud()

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
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(240.0, 240.0)
	ground.mesh = mesh

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.19, 0.27, 0.20)
	material.roughness = 1.0
	ground.material_override = material
	add_child(ground)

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

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	var label := Label.new()
	label.position = Vector2(24.0, 20.0)
	label.add_theme_font_size_override("font_size", 20)
	label.text = "EMPIRES: WORLD DOMINION  |  PROTOTYPE 0.1"
	layer.add_child(label)

	var help := Label.new()
	help.position = Vector2(24.0, 54.0)
	help.add_theme_font_size_override("font_size", 14)
	help.text = "WASD: Move  |  Right Mouse: Orbit  |  Wheel: Zoom  |  Q/E: Rotate  |  R/F: Elevation  |  HOME: Overview"
	layer.add_child(help)
