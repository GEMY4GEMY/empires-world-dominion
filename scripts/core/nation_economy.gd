extends Node

signal changed(state: Dictionary)

const DAY_LENGTH_SECONDS := 15.0
const INDUSTRY_COST := 2500
const INDUSTRY_STEEL_COST := 100

var treasury: int = 12000
var population: int = 85000
var food: int = 1800
var steel: int = 650
var industrial_districts: int = 1

var _day_timer: float = 0.0

func _process(delta: float) -> void:
	_day_timer += delta
	if _day_timer >= DAY_LENGTH_SECONDS:
		_day_timer -= DAY_LENGTH_SECONDS
		_advance_day()

func _advance_day() -> void:
	var income := 450 + industrial_districts * 120
	var upkeep := 180 + industrial_districts * 35
	treasury += income - upkeep
	food += 130 - int(ceil(float(population) / 1000.0))
	steel += 15
	food = maxi(food, 0)
	_emit_changed()

func build_industrial_district() -> bool:
	if treasury < INDUSTRY_COST:
		return false
	treasury -= INDUSTRY_COST
	industrial_districts += 1
	_emit_changed()
	return true

func can_build_industrial_district() -> bool:
	return treasury >= INDUSTRY_COST and steel >= INDUSTRY_STEEL_COST

func place_industrial_district() -> bool:
	if not can_build_industrial_district():
		return false
	treasury -= INDUSTRY_COST
	steel -= INDUSTRY_STEEL_COST
	industrial_districts += 1
	_emit_changed()
	return true

func get_state() -> Dictionary:
	return {
		"treasury": treasury,
		"population": population,
		"food": food,
		"steel": steel,
		"industrial_districts": industrial_districts,
		"daily_income": 450 + industrial_districts * 120,
		"daily_upkeep": 180 + industrial_districts * 35
	}

func restore_state(data: Dictionary) -> void:
	treasury = int(data.get("treasury", treasury))
	population = int(data.get("population", population))
	food = int(data.get("food", food))
	steel = int(data.get("steel", steel))
	industrial_districts = maxi(1, int(data.get("industrial_districts", industrial_districts)))
	_emit_changed()

func save_game() -> bool:
	var file := FileAccess.open("user://empires_save.json", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(get_state(), "\t"))
	file.close()
	return true

func load_game() -> bool:
	if not FileAccess.file_exists("user://empires_save.json"):
		return false
	var file := FileAccess.open("user://empires_save.json", FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return false
	var data: Dictionary = parsed
	treasury = int(data.get("treasury", treasury))
	population = int(data.get("population", population))
	food = int(data.get("food", food))
	steel = int(data.get("steel", steel))
	industrial_districts = maxi(1, int(data.get("industrial_districts", industrial_districts)))
	_emit_changed()
	return true

func _emit_changed() -> void:
	changed.emit(get_state())
