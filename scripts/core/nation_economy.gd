extends Node

signal changed(state: Dictionary)

const DAY_LENGTH_SECONDS := 15.0
const BUILDING_DATA := {
	"industrial": {"treasury": 2500, "steel": 100},
	"residential": {"treasury": 1800, "steel": 20},
	"commercial": {"treasury": 2200, "steel": 35},
	"agricultural": {"treasury": 1600, "steel": 15},
	"military": {"treasury": 3200, "steel": 150}
}

var treasury: int = 12000
var population: int = 85000
var food: int = 1800
var steel: int = 650
var industrial_districts: int = 1
var residential_districts: int = 0
var commercial_districts: int = 0
var agricultural_districts: int = 0
var military_bases: int = 0
var infantry_units: int = 0
var armored_units: int = 0

var _day_timer: float = 0.0

func _process(delta: float) -> void:
	_day_timer += delta
	if _day_timer >= DAY_LENGTH_SECONDS:
		_day_timer -= DAY_LENGTH_SECONDS
		_advance_day()

func _daily_income() -> int:
	return 450 + industrial_districts * 120 + commercial_districts * 220

func _daily_upkeep() -> int:
	return 180 + industrial_districts * 35 + residential_districts * 40 + commercial_districts * 50 + agricultural_districts * 25 + military_bases * 130

func _advance_day() -> void:
	treasury += _daily_income() - _daily_upkeep()
	food += 130 + agricultural_districts * 220 - int(ceil(float(population) / 1000.0))
	steel += 15 + industrial_districts * 20
	food = maxi(food, 0)
	_emit_changed()

func place_building(building_type: String) -> bool:
	if not BUILDING_DATA.has(building_type):
		return false
	var cost: Dictionary = BUILDING_DATA[building_type]
	var money_cost := int(cost["treasury"])
	var steel_cost := int(cost["steel"])
	if treasury < money_cost or steel < steel_cost:
		return false
	treasury -= money_cost
	steel -= steel_cost
	match building_type:
		"industrial":
			industrial_districts += 1
		"residential":
			residential_districts += 1
			population += 1200
		"commercial":
			commercial_districts += 1
		"agricultural":
			agricultural_districts += 1
		"military":
			military_bases += 1
	_emit_changed()
	return true

func recruit_unit(unit_type: String) -> bool:
	if military_bases <= 0:
		return false
	match unit_type:
		"infantry":
			if treasury < 500 or steel < 25 or population < 100:
				return false
			treasury -= 500
			steel -= 25
			population -= 100
			infantry_units += 1
		"armor":
			if treasury < 1400 or steel < 80 or population < 250:
				return false
			treasury -= 1400
			steel -= 80
			population -= 250
			armored_units += 1
		_:
			return false
	_emit_changed()
	return true

func can_build_industrial_district() -> bool:
	return treasury >= int(BUILDING_DATA["industrial"]["treasury"]) and steel >= int(BUILDING_DATA["industrial"]["steel"])

func place_industrial_district() -> bool:
	return place_building("industrial")

func get_state() -> Dictionary:
	return {
		"treasury": treasury,
		"population": population,
		"food": food,
		"steel": steel,
		"industrial_districts": industrial_districts,
		"residential_districts": residential_districts,
		"commercial_districts": commercial_districts,
		"agricultural_districts": agricultural_districts,
		"military_bases": military_bases,
		"infantry_units": infantry_units,
		"armored_units": armored_units,
		"daily_income": _daily_income(),
		"daily_upkeep": _daily_upkeep()
	}

func restore_state(data: Dictionary) -> void:
	treasury = int(data.get("treasury", treasury))
	population = int(data.get("population", population))
	food = int(data.get("food", food))
	steel = int(data.get("steel", steel))
	industrial_districts = maxi(1, int(data.get("industrial_districts", industrial_districts)))
	residential_districts = maxi(0, int(data.get("residential_districts", residential_districts)))
	commercial_districts = maxi(0, int(data.get("commercial_districts", commercial_districts)))
	agricultural_districts = maxi(0, int(data.get("agricultural_districts", agricultural_districts)))
	military_bases = maxi(0, int(data.get("military_bases", military_bases)))
	infantry_units = maxi(0, int(data.get("infantry_units", infantry_units)))
	armored_units = maxi(0, int(data.get("armored_units", armored_units)))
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
	restore_state(parsed)
	return true

func _emit_changed() -> void:
	changed.emit(get_state())
