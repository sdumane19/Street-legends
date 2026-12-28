extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const CAR_SCRIPT = preload("res://scripts/car_controller.gd")
const MOBILE_CONTROLS_SCRIPT = preload("res://scripts/mobile_controls.gd")
const PEDESTRIAN_SCRIPT = preload("res://scripts/pedestrian.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_car.gd")
const LOAD_SHEDDING_SCRIPT = preload("res://scripts/load_shedding_manager.gd")
const TRAFFIC_SIGNALS_SCRIPT = preload("res://scripts/traffic_signals.gd")
const DAY_NIGHT_SCRIPT = preload("res://scripts/day_night_manager.gd")
const CITY_JOBS_SCRIPT = preload("res://scripts/city_jobs.gd")
const STORY_MISSIONS_SCRIPT = preload("res://scripts/story_missions.gd")
const DEALERSHIP_SCRIPT = preload("res://scripts/vehicle_dealership.gd")
const CHARACTER_CREATOR_SCRIPT = preload("res://scripts/character_creator.gd")
const CLOTHING_STORE_SCRIPT = preload("res://scripts/clothing_store.gd")
const PROPERTY_HOME_SCRIPT = preload("res://scripts/property_home.gd")
const VEHICLE_WORKSHOP_SCRIPT = preload("res://scripts/vehicle_workshop.gd")
const VEHICLE_REPAIR_SCRIPT = preload("res://scripts/vehicle_repair_shop.gd")
const FUEL_STATION_SCRIPT = preload("res://scripts/fuel_station.gd")
const POLICE_PATROL_SCRIPT = preload("res://scripts/police_patrol_car.gd")
const AMBULANCE_SCRIPT = preload("res://scripts/ambulance_car.gd")
const AIRPORT_TRAVEL_SCRIPT = preload("res://scripts/airport_travel.gd")
const PUBLIC_SAFETY_SCRIPT = preload("res://scripts/public_safety_station.gd")
const SHOPPING_MALL_SCRIPT = preload("res://scripts/shopping_mall.gd")
const JUSTICE_CENTRE_SCRIPT = preload("res://scripts/justice_centre.gd")
const METRO_PATROL_SCRIPT = preload("res://scripts/metro_patrol_car.gd")
const MOSHATE_SECURITY_SCRIPT = preload("res://scripts/moshate_security_car.gd")
const DETENTION_SCRIPT = preload("res://scripts/detention_facility.gd")
const OPENING_SEQUENCE_SCRIPT = preload("res://scripts/opening_sequence.gd")
const CITY_EVENTS_SCRIPT = preload("res://scripts/city_events.gd")
const SIDE_ACTIVITIES_SCRIPT = preload("res://scripts/side_activities.gd")
const ACHIEVEMENT_MANAGER_SCRIPT = preload("res://scripts/achievement_manager.gd")
const EMOTE_CONTROLLER_SCRIPT = preload("res://scripts/emote_controller.gd")
const COLLECTIBLE_TOKENS_SCRIPT = preload("res://scripts/collectible_tokens.gd")
const LANDMARK_DISCOVERY_SCRIPT = preload("res://scripts/landmark_discovery.gd")
const CITY_COMPASS_SCRIPT = preload("res://scripts/city_compass.gd")
const PLAYER_STATS_SCRIPT = preload("res://scripts/player_stats_panel.gd")
const PAUSE_MENU_SCRIPT = preload("res://scripts/pause_menu.gd")
const PRODUCTION_SPLASH_SCRIPT = preload("res://scripts/production_splash.gd")
const WEATHER_MANAGER_SCRIPT = preload("res://scripts/weather_manager.gd")
const CITY_BUS_SCRIPT = preload("res://scripts/city_bus.gd")
const DISTRICT_SIGNS_SCRIPT = preload("res://scripts/district_signs.gd")
const PARKING_ZONES_SCRIPT = preload("res://scripts/parking_zones.gd")
const CITY_RADIO_SCRIPT = preload("res://scripts/city_radio.gd")
const GPS_WAYPOINTS_SCRIPT = preload("res://scripts/gps_waypoints.gd")
const MINIMAP_HUD_SCRIPT = preload("res://scripts/minimap_hud.gd")
const VEHICLE_DASHBOARD_SCRIPT = preload("res://scripts/vehicle_dashboard.gd")
const TRANSPORT_HUBS_SCRIPT = preload("res://scripts/transport_hubs.gd")
const MARKET_STALLS_SCRIPT = preload("res://scripts/market_stalls.gd")
const STREET_FURNITURE_SCRIPT = preload("res://scripts/street_furniture.gd")
const BUS_SHELTERS_SCRIPT = preload("res://scripts/bus_shelters.gd")
const CITY_BILLBOARDS_SCRIPT = preload("res://scripts/city_billboards.gd")
const CROSSWALKS_SCRIPT = preload("res://scripts/crosswalks.gd")
const STOREFRONTS_SCRIPT = preload("res://scripts/storefronts.gd")
const SHOP_INTERACTIONS_SCRIPT = preload("res://scripts/shop_interactions.gd")

func _ready() -> void:
	_build_environment()
	_spawn_day_night_manager()
	_build_city_block()
	_build_outer_district()
	_build_expanded_neighbourhoods()
	_spawn_traffic_signals()
	var controls := CanvasLayer.new()
	controls.set_script(MOBILE_CONTROLS_SCRIPT)
	add_child(controls)
	var power_events := CanvasLayer.new()
	power_events.name = "LoadSheddingManager"
	power_events.set_script(LOAD_SHEDDING_SCRIPT)
	add_child(power_events)
	_spawn_player()
	_spawn_pedestrians()
	_spawn_traffic()
	_spawn_city_jobs()
	_spawn_story_missions()
	_spawn_vehicle_dealership()
	_spawn_character_creator()
	_spawn_clothing_store()
	_spawn_property_home()
	_spawn_vehicle_workshop()
	_spawn_vehicle_repair_shop()
	_spawn_fuel_station()
	_spawn_hospital()
	_spawn_airport()
	_spawn_public_safety_station()
	_spawn_shopping_mall()
	_spawn_justice_centre()
	_spawn_city_patrols()
	_spawn_detention_facility()
	_spawn_side_activities()
	_spawn_city_events()
	_spawn_achievement_manager()
	_spawn_emote_controller()
	_spawn_production_splash()
	_spawn_opening_sequence()
	_spawn_collectible_tokens()
	_spawn_landmark_discovery()
	_spawn_city_compass()
	_spawn_player_stats()
	_spawn_pause_menu()
	_spawn_weather_manager()
	_spawn_city_bus()
	_spawn_district_signs()
	_spawn_parking_zones()
	_spawn_city_radio()
	_spawn_gps_waypoints()
	_spawn_minimap_hud()
	_spawn_vehicle_dashboard()
	_spawn_transport_hubs()
	_spawn_market_stalls()
	_spawn_street_furniture()
	_spawn_bus_shelters()
	_spawn_city_billboards()
	_spawn_crosswalks()
	_spawn_storefronts()
	_spawn_shop_interactions()

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat

func _add_box(box_size: Vector3, position: Vector3, color: Color, solid: bool = true) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = box_size
	mesh_instance.mesh = box
	mesh_instance.position = position
	mesh_instance.material_override = _material(color)
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		body.position = position
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.22, 0.38)
	sky_mat.sky_horizon_color = Color(0.72, 0.62, 0.48)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.86)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	world_env.add_to_group("day_night_environment")
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	sun.add_to_group("day_night_sun")
	add_child(sun)

func _build_city_block() -> void:
	# The road foundation now has collision so the player and car stay on the street.
	_add_box(Vector3(150, 0.5, 150), Vector3(0, -0.3, 0), Color(0.12, 0.14, 0.16), true)
	_add_box(Vector3(18, 0.12, 150), Vector3(0, 0.02, 0), Color(0.075, 0.08, 0.09), false)
	_add_box(Vector3(150, 0.12, 18), Vector3(0, 0.03, 0), Color(0.075, 0.08, 0.09), false)
	_add_box(Vector3(5, 0.22, 150), Vector3(-11.5, 0.08, 0), Color(0.42, 0.42, 0.40), false)
	_add_box(Vector3(5, 0.22, 150), Vector3(11.5, 0.08, 0), Color(0.42, 0.42, 0.40), false)
	_add_box(Vector3(150, 0.22, 5), Vector3(0, 0.08, -11.5), Color(0.42, 0.42, 0.40), false)
	_add_box(Vector3(150, 0.22, 5), Vector3(0, 0.08, 11.5), Color(0.42, 0.42, 0.40), false)
	for i in range(-6, 7):
		_add_box(Vector3(0.22, 0.025, 3.0), Vector3(0, 0.105, float(i) * 7.0), Color(0.88, 0.82, 0.62), false)
		_add_box(Vector3(3.0, 0.025, 0.22), Vector3(float(i) * 7.0, 0.11, 0), Color(0.88, 0.82, 0.62), false)
	for i in range(6):
		_add_box(Vector3(0.8, 0.035, 5.5), Vector3(-8.4 + float(i) * 1.65, 0.14, -9.0), Color(0.92, 0.91, 0.82), false)
		_add_box(Vector3(0.8, 0.035, 5.5), Vector3(8.4 - float(i) * 1.65, 0.14, 9.0), Color(0.92, 0.91, 0.82), false)
	var building_colors := [Color(0.55, 0.48, 0.39), Color(0.32, 0.39, 0.47), Color(0.58, 0.57, 0.52), Color(0.36, 0.34, 0.32)]
	var lots := [Vector3(-31, 0, -31), Vector3(31, 0, -31), Vector3(-31, 0, 31), Vector3(31, 0, 31), Vector3(-55, 0, 0), Vector3(55, 0, 0), Vector3(0, 0, -55), Vector3(0, 0, 55)]
	for i in range(lots.size()):
		var height := 9.0 + float((i * 7) % 5) * 3.0
		_add_box(Vector3(15, height, 15), lots[i] + Vector3(0, height * 0.5, 0), building_colors[i % building_colors.size()])
		_add_building_windows(lots[i], height, 15.0, 15.0)
	_add_box(Vector3(12, 4, 8), Vector3(-21, 2, -22), Color(0.58, 0.28, 0.16))
	_add_box(Vector3(12, 4, 8), Vector3(21, 2, 22), Color(0.18, 0.34, 0.38))
	_add_streetlight(Vector3(-13.8, 0, -13.8))
	_add_streetlight(Vector3(13.8, 0, 13.8))
	_add_streetlight(Vector3(-13.8, 0, 13.8))
	_add_streetlight(Vector3(13.8, 0, -13.8))

func _build_outer_district() -> void:
	# A second ring of streets connects the starter block to a wider neighbourhood.
	for axis in [-1.0, 1.0]:
		_add_box(Vector3(11, 0.10, 150), Vector3(axis * 45.0, 0.015, 0), Color(0.075, 0.08, 0.09), false)
		_add_box(Vector3(150, 0.10, 11), Vector3(0, 0.02, axis * 45.0), Color(0.075, 0.08, 0.09), false)
		_add_box(Vector3(2.4, 0.025, 150), Vector3(axis * 38.2, 0.09, 0), Color(0.42, 0.42, 0.40), false)
		_add_box(Vector3(2.4, 0.025, 150), Vector3(axis * 51.8, 0.09, 0), Color(0.42, 0.42, 0.40), false)
		_add_box(Vector3(150, 0.025, 2.4), Vector3(0, 0.10, axis * 38.2), Color(0.42, 0.42, 0.40), false)
		_add_box(Vector3(150, 0.025, 2.4), Vector3(0, 0.10, axis * 51.8), Color(0.42, 0.42, 0.40), false)
	for i in range(-9, 10):
		_add_box(Vector3(0.18, 0.025, 2.2), Vector3(-45.0, 0.09, float(i) * 7.5), Color(0.88, 0.82, 0.62), false)
		_add_box(Vector3(2.2, 0.025, 0.18), Vector3(float(i) * 7.5, 0.10, 45.0), Color(0.88, 0.82, 0.62), false)
	var outer_lots := [
		Vector3(-62, 0, -62), Vector3(62, 0, -62),
		Vector3(-62, 0, 62), Vector3(62, 0, 62)
	]
	var outer_colors := [Color(0.42, 0.36, 0.30), Color(0.30, 0.40, 0.43), Color(0.48, 0.43, 0.34), Color(0.34, 0.36, 0.42)]
	for i in range(outer_lots.size()):
		var height := 11.0 + float(i % 3) * 4.0
		_add_box(Vector3(17, height, 17), outer_lots[i] + Vector3(0, height * 0.5, 0), outer_colors[i])
		_add_building_windows(outer_lots[i], height, 17.0, 17.0)
		_add_box(Vector3(7.0, 0.12, 0.12), outer_lots[i] + Vector3(0, height * 0.72, -8.56), Color(0.88, 0.72, 0.42), false)
	_add_park_area()
	# New civic district pads and connecting roads extend the playable neighbourhood.
	_add_box(Vector3(44,0.5,36), Vector3(-91,-0.3,-24), Color(0.24,0.26,0.28), true)
	_add_box(Vector3(34,0.5,28), Vector3(91,-0.3,-24), Color(0.24,0.26,0.28), true)
	_add_box(Vector3(11,0.10,55), Vector3(-91,0.015,21), Color(0.075,0.08,0.09), false)
	_add_box(Vector3(11,0.10,55), Vector3(91,0.015,21), Color(0.075,0.08,0.09), false)

func _add_building_windows(center: Vector3, building_height: float, building_width: float, building_depth: float) -> void:
	var floors := maxi(2, int(building_height / 3.2))
	var columns := maxi(2, int(building_width / 3.0))
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(1.0, 0.68, 0.28)
	window_material.emission_enabled = true
	window_material.emission = Color(1.0, 0.48, 0.16)
	window_material.emission_energy_multiplier = 1.1
	window_material.roughness = 0.35
	for face in range(4):
		for floor_index in range(floors):
			for column in range(columns):
				var window := MeshInstance3D.new()
				var pane := BoxMesh.new()
				pane.size = Vector3(0.82, 0.9, 0.10) if face < 2 else Vector3(0.10, 0.9, 0.82)
				window.mesh = pane
				var across := (float(column) - float(columns - 1) * 0.5) * 2.7
				var height := 1.9 + float(floor_index) * 2.8
				if face == 0:
					window.position = center + Vector3(across, height, -building_depth * 0.5 - 0.06)
				elif face == 1:
					window.position = center + Vector3(across, height, building_depth * 0.5 + 0.06)
				elif face == 2:
					window.position = center + Vector3(-building_width * 0.5 - 0.06, height, across)
				else:
					window.position = center + Vector3(building_width * 0.5 + 0.06, height, across)
				window.material_override = window_material
				window.visible = false
				window.add_to_group("city_power_lights")
				window.add_to_group("city_night_lights")
				window.set_meta("night_active", false)
				window.set_meta("power_available", true)
				add_child(window)

func _add_park_area() -> void:
	_add_box(Vector3(18, 0.16, 18), Vector3(60, 0.10, 0), Color(0.16, 0.29, 0.17), false)
	for i in range(6):
		var x := 54.0 + float(i % 3) * 5.5
		var z := -5.5 + float(i / 3) * 11.0
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.16
		trunk_mesh.bottom_radius = 0.22
		trunk_mesh.height = 2.2
		trunk.mesh = trunk_mesh
		trunk.position = Vector3(x, 1.2, z)
		trunk.material_override = _material(Color(0.25, 0.16, 0.10))
		add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.25
		crown_mesh.height = 2.5
		crown.mesh = crown_mesh
		crown.position = Vector3(x, 2.8, z)
		crown.material_override = _material(Color(0.12, 0.31, 0.16))
		add_child(crown)

func _add_streetlight(pos: Vector3) -> void:
	_add_box(Vector3(0.18, 5.2, 0.18), pos + Vector3(0, 2.6, 0), Color(0.12, 0.13, 0.14))
	_add_box(Vector3(1.1, 0.16, 0.18), pos + Vector3(0.45, 5.1, 0), Color(0.12, 0.13, 0.14))
	_add_box(Vector3(0.45, 0.16, 0.45), pos + Vector3(0.9, 5.0, 0), Color(0.92, 0.78, 0.48), false)
	var lamp := OmniLight3D.new()
	lamp.name = "StreetLampLight"
	lamp.position = pos + Vector3(0.9, 4.85, 0)
	lamp.light_color = Color(1.0, 0.78, 0.48)
	lamp.light_energy = 1.15
	lamp.omni_range = 11.0
	lamp.visible = false
	lamp.add_to_group("city_power_lights")
	lamp.add_to_group("city_street_lamps")
	lamp.add_to_group("city_night_lights")
	lamp.set_meta("night_active", false)
	lamp.set_meta("power_available", true)
	add_child(lamp)

func _spawn_day_night_manager() -> void:
	var manager := Node.new()
	manager.name = "DayNightManager"
	manager.set_script(DAY_NIGHT_SCRIPT)
	add_child(manager)

func _spawn_traffic_signals() -> void:
	var signals := Node3D.new()
	signals.name = "TrafficSignals"
	signals.set_script(TRAFFIC_SIGNALS_SCRIPT)
	add_child(signals)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, -2.5)
	add_child(player)
	var car := CharacterBody3D.new()
	car.name = "StarterCar"
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(0, 0.65, -5.5)
	car.set("driver", player)
	add_child(car)

func _spawn_pedestrians() -> void:
	# Keep pedestrians on the sidewalks, away from the central road lanes.
	var routes := [
		[Vector3(-13.4, 0.15, -7.0), Vector3(-13.4, 0.15, 7.0)],
		[Vector3(13.4, 0.15, 7.0), Vector3(13.4, 0.15, -7.0)],
		[Vector3(-7.0, 0.15, -13.4), Vector3(7.0, 0.15, -13.4)],
		[Vector3(7.0, 0.15, 13.4), Vector3(-7.0, 0.15, 13.4)],
		[Vector3(-24.0, 0.15, -19.0), Vector3(-24.0, 0.15, -27.0)],
		[Vector3(24.0, 0.15, 19.0), Vector3(24.0, 0.15, 27.0)],
		[Vector3(-116.0,0.15,-8.0),Vector3(-116.0,0.15,8.0)],
		[Vector3(116.0,0.15,8.0),Vector3(116.0,0.15,-8.0)],
		[Vector3(-8.0,0.15,116.0),Vector3(8.0,0.15,116.0)],
		[Vector3(8.0,0.15,-116.0),Vector3(-8.0,0.15,-116.0)],
		[Vector3(-142.0,0.15,-20.0),Vector3(-142.0,0.15,-35.0)],
		[Vector3(142.0,0.15,20.0),Vector3(142.0,0.15,35.0)]
	]
	for i in range(routes.size()):
		var pedestrian := Node3D.new()
		pedestrian.name = "Pedestrian_%02d" % (i + 1)
		pedestrian.set_script(PEDESTRIAN_SCRIPT)
		add_child(pedestrian)
		pedestrian.call("setup", routes[i][0], routes[i][1], 0.9 + float(i % 3) * 0.18)

func _spawn_traffic() -> void:
	# Four lightweight ambient cars loop along the straight roads.
	var traffic_routes := [
		[Vector3(-3.4, 0.15, 68.0), Vector3(-3.4, 0.15, -68.0), Color(0.12, 0.38, 0.72), 9.0],
		[Vector3(3.4, 0.15, -68.0), Vector3(3.4, 0.15, 68.0), Color(0.72, 0.18, 0.08), 8.2],
		[Vector3(-68.0, 0.15, 3.4), Vector3(68.0, 0.15, 3.4), Color(0.68, 0.62, 0.34), 8.7],
		[Vector3(68.0, 0.15, -3.4), Vector3(-68.0, 0.15, -3.4), Color(0.18, 0.48, 0.32), 9.4],
		[Vector3(-118.0,0.15,-3.4),Vector3(118.0,0.15,-3.4),Color(0.76,0.68,0.42),8.6],
		[Vector3(118.0,0.15,3.4),Vector3(-118.0,0.15,3.4),Color(0.28,0.36,0.48),8.9],
		[Vector3(-3.4,0.15,-118.0),Vector3(-3.4,0.15,118.0),Color(0.20,0.46,0.34),8.1],
		[Vector3(3.4,0.15,118.0),Vector3(3.4,0.15,-118.0),Color(0.56,0.22,0.14),8.4]
	]
	for i in range(traffic_routes.size()):
		var traffic_car := Node3D.new()
		traffic_car.name = "TrafficCar_%02d" % (i + 1)
		traffic_car.set_script(TRAFFIC_SCRIPT)
		add_child(traffic_car)
		traffic_car.call("setup", traffic_routes[i][0], traffic_routes[i][1], traffic_routes[i][2], traffic_routes[i][3])


	# Calm ambient police patrols follow the outer district roads; they do not chase the player.
	var patrol_routes := [
		[Vector3(-45.0,0.15,-68.0),Vector3(-45.0,0.15,68.0)],
		[Vector3(45.0,0.15,68.0),Vector3(45.0,0.15,-68.0)]
	]
	for i in range(patrol_routes.size()):
		var patrol := Node3D.new()
		patrol.name = "PolicePatrol_%02d" % (i + 1)
		patrol.set_script(POLICE_PATROL_SCRIPT)
		add_child(patrol)
		patrol.call("setup",patrol_routes[i][0],patrol_routes[i][1],Color(0.82,0.84,0.86),7.0 + float(i) * 0.5)

func _spawn_city_jobs() -> void:
	var jobs := Node3D.new()
	jobs.name = "CityJobs"
	jobs.set_script(CITY_JOBS_SCRIPT)
	add_child(jobs)

func _spawn_vehicle_dealership() -> void:
	var dealer := Node3D.new()
	dealer.name = "VehicleDealership"
	dealer.set_script(DEALERSHIP_SCRIPT)
	add_child(dealer)

func _spawn_character_creator() -> void:
	var creator := Node3D.new()
	creator.name = "CharacterCreator"
	creator.set_script(CHARACTER_CREATOR_SCRIPT)
	add_child(creator)

func _spawn_clothing_store() -> void:
	var store := Node3D.new()
	store.name = "ClothingStore"
	store.set_script(CLOTHING_STORE_SCRIPT)
	add_child(store)

func _spawn_property_home() -> void:
	var home := Node3D.new()
	home.name = "PropertyHome"
	home.set_script(PROPERTY_HOME_SCRIPT)
	add_child(home)

func _spawn_vehicle_workshop() -> void:
	var workshop := Node3D.new()
	workshop.name = "VehicleWorkshop"
	workshop.set_script(VEHICLE_WORKSHOP_SCRIPT)
	add_child(workshop)

func _spawn_vehicle_repair_shop() -> void:
	var repair_shop := Node3D.new()
	repair_shop.name = "VehicleRepairShop"
	repair_shop.set_script(VEHICLE_REPAIR_SCRIPT)
	add_child(repair_shop)

func _spawn_fuel_station() -> void:
	var fuel_station := Node3D.new()
	fuel_station.name = "FuelStation"
	fuel_station.set_script(FUEL_STATION_SCRIPT)
	add_child(fuel_station)


func _spawn_hospital() -> void:
	var hospital := Node3D.new()
	hospital.name = "CityHospital"
	hospital.set_script(preload("res://scripts/hospital_services.gd"))
	add_child(hospital)


func _spawn_airport() -> void:
	var airport := Node3D.new()
	airport.name = "AirportTravel"
	airport.set_script(AIRPORT_TRAVEL_SCRIPT)
	add_child(airport)


func _spawn_public_safety_station() -> void:
	var station := Node3D.new()
	station.name = "PublicSafetyStation"
	station.set_script(PUBLIC_SAFETY_SCRIPT)
	add_child(station)


func _spawn_shopping_mall() -> void:
	var mall := Node3D.new()
	mall.name = "GrandCityMall"
	mall.set_script(SHOPPING_MALL_SCRIPT)
	add_child(mall)


func _spawn_justice_centre() -> void:
	var justice := Node3D.new()
	justice.name = "CityJusticeCentre"
	justice.set_script(JUSTICE_CENTRE_SCRIPT)
	add_child(justice)


func _spawn_city_patrols() -> void:
	var metro_routes := [
		[Vector3(-91.0,0.15,46.0),Vector3(-91.0,0.15,-4.0)],
		[Vector3(91.0,0.15,-4.0),Vector3(91.0,0.15,46.0)]
	]
	for i in range(metro_routes.size()):
		var metro := Node3D.new()
		metro.name = "MetroPolice_%02d" % (i+1)
		metro.set_script(METRO_PATROL_SCRIPT)
		add_child(metro)
		metro.call("setup",metro_routes[i][0],metro_routes[i][1],Color(0.06,0.10,0.16),7.5)
	var security_routes := [
		[Vector3(-91.0,0.15,48.0),Vector3(-91.0,0.15,-6.0)],
		[Vector3(91.0,0.15,-6.0),Vector3(91.0,0.15,48.0)]
	]
	for i in range(security_routes.size()):
		var security := Node3D.new()
		security.name = "MoshateSecurity_%02d" % (i+1)
		security.set_script(MOSHATE_SECURITY_SCRIPT)
		add_child(security)
		security.call("setup",security_routes[i][0],security_routes[i][1],Color(0.12,0.14,0.16),6.5)


func _spawn_detention_facility() -> void:
	var facility := Node3D.new()
	facility.name = "CityDetentionFacility"
	facility.set_script(DETENTION_SCRIPT)
	add_child(facility)


func _spawn_story_missions() -> void:
	var story := Node3D.new()
	story.name = "StoryMissions"
	story.set_script(STORY_MISSIONS_SCRIPT)
	add_child(story)

func _spawn_side_activities() -> void:
	var activities := Node3D.new()
	activities.name = "SideActivities"
	activities.set_script(SIDE_ACTIVITIES_SCRIPT)
	add_child(activities)

func _spawn_city_events() -> void:
	var events := CanvasLayer.new()
	events.name = "CityEvents"
	events.set_script(CITY_EVENTS_SCRIPT)
	add_child(events)

func _spawn_achievement_manager() -> void:
	var achievements := CanvasLayer.new()
	achievements.name = "AchievementManager"
	achievements.set_script(ACHIEVEMENT_MANAGER_SCRIPT)
	add_child(achievements)

func _spawn_emote_controller() -> void:
	var emotes := CanvasLayer.new()
	emotes.name = "EmoteController"
	emotes.set_script(EMOTE_CONTROLLER_SCRIPT)
	add_child(emotes)

func _spawn_opening_sequence() -> void:
	var intro := CanvasLayer.new()
	intro.name = "OpeningSequence"
	intro.set_script(OPENING_SEQUENCE_SCRIPT)
	add_child(intro)

func _spawn_collectible_tokens() -> void:
	var tokens := Node3D.new()
	tokens.name = "CollectibleTokens"
	tokens.set_script(COLLECTIBLE_TOKENS_SCRIPT)
	add_child(tokens)

func _spawn_landmark_discovery() -> void:
	var discoveries := CanvasLayer.new()
	discoveries.name = "LandmarkDiscovery"
	discoveries.set_script(LANDMARK_DISCOVERY_SCRIPT)
	add_child(discoveries)

func _spawn_city_compass() -> void:
	var compass := CanvasLayer.new()
	compass.name = "CityCompass"
	compass.set_script(CITY_COMPASS_SCRIPT)
	add_child(compass)

func _spawn_player_stats() -> void:
	var stats := CanvasLayer.new()
	stats.name = "PlayerStatsPanel"
	stats.set_script(PLAYER_STATS_SCRIPT)
	add_child(stats)

func _spawn_pause_menu() -> void:
	var pause_menu := CanvasLayer.new()
	pause_menu.name = "PauseMenu"
	pause_menu.set_script(PAUSE_MENU_SCRIPT)
	add_child(pause_menu)

func _spawn_production_splash() -> void:
	var splash := CanvasLayer.new()
	splash.name = "LockedVisionProductionSplash"
	splash.set_script(PRODUCTION_SPLASH_SCRIPT)
	add_child(splash)

func _build_expanded_neighbourhoods() -> void:
	# Extend the walkable city floor beyond the original downtown block.
	_add_box(Vector3(280,0.5,280),Vector3(0,-0.29,0),Color(0.18,0.20,0.19),true)
	for axis in [-1.0,1.0]:
		_add_box(Vector3(12,0.12,280),Vector3(axis*120.0,0.04,0),Color(0.075,0.08,0.09),false)
		_add_box(Vector3(280,0.12,12),Vector3(0,0.04,axis*120.0),Color(0.075,0.08,0.09),false)
		_add_box(Vector3(2.5,0.035,280),Vector3(axis*113.2,0.12,0),Color(0.42,0.42,0.40),false)
		_add_box(Vector3(2.5,0.035,280),Vector3(axis*126.8,0.12,0),Color(0.42,0.42,0.40),false)
		_add_box(Vector3(280,0.035,2.5),Vector3(0,0.12,axis*113.2),Color(0.42,0.42,0.40),false)
		_add_box(Vector3(280,0.035,2.5),Vector3(0,0.12,axis*126.8),Color(0.42,0.42,0.40),false)
	var lots := [
		Vector3(-153,0,-153),Vector3(153,0,-153),Vector3(-153,0,153),Vector3(153,0,153),
		Vector3(-174,0,-72),Vector3(174,0,-72),Vector3(-174,0,72),Vector3(174,0,72),
		Vector3(-72,0,-174),Vector3(72,0,-174),Vector3(-72,0,174),Vector3(72,0,174)
	]
	var colours := [Color(0.46,0.38,0.29),Color(0.30,0.38,0.42),Color(0.42,0.43,0.39),Color(0.34,0.33,0.38)]
	for i in range(lots.size()):
		var h := 8.0 + float((i*5)%5)*2.2
		_add_box(Vector3(16,h,16),lots[i]+Vector3(0,h*0.5,0),colours[i%colours.size()])
		_add_building_windows(lots[i],h,16.0,16.0)
	# Small green pocket parks create visual breaks between residential blocks.
	for park_pos in [Vector3(-150,0.08,0),Vector3(150,0.08,0),Vector3(0,0.08,150)]:
		_add_box(Vector3(20,0.16,18),park_pos,Color(0.14,0.27,0.15),false)
		for offset in [Vector3(-6,0,0),Vector3(6,0,0)]:
			_add_box(Vector3(0.35,2.2,0.35),park_pos+offset+Vector3(0,1.1,0),Color(0.25,0.16,0.10),false)
			_add_box(Vector3(2.2,2.2,2.2),park_pos+offset+Vector3(0,2.7,0),Color(0.12,0.30,0.15),false)

func _spawn_weather_manager() -> void:
	var weather := Node.new()
	weather.name = "WeatherManager"
	weather.set_script(WEATHER_MANAGER_SCRIPT)
	add_child(weather)

func _spawn_city_bus() -> void:
	var bus := Node3D.new()
	bus.name = "CityBus_01"
	bus.set_script(CITY_BUS_SCRIPT)
	add_child(bus)

func _spawn_district_signs() -> void:
	var signs := Node3D.new()
	signs.name = "DistrictSigns"
	signs.set_script(DISTRICT_SIGNS_SCRIPT)
	add_child(signs)

func _spawn_parking_zones() -> void:
	var parking := Node3D.new()
	parking.name = "PublicParkingZones"
	parking.set_script(PARKING_ZONES_SCRIPT)
	add_child(parking)

func _spawn_city_radio() -> void:
	var radio := CanvasLayer.new()
	radio.name = "CityRadio"
	radio.set_script(CITY_RADIO_SCRIPT)
	add_child(radio)

func _spawn_gps_waypoints() -> void:
	var gps := CanvasLayer.new()
	gps.name = "GPSWaypoints"
	gps.set_script(GPS_WAYPOINTS_SCRIPT)
	add_child(gps)

func _spawn_minimap_hud() -> void:
	var minimap := CanvasLayer.new()
	minimap.name = "MiniMapHUD"
	minimap.set_script(MINIMAP_HUD_SCRIPT)
	add_child(minimap)

func _spawn_vehicle_dashboard() -> void:
	var dashboard := CanvasLayer.new()
	dashboard.name = "VehicleDashboard"
	dashboard.set_script(VEHICLE_DASHBOARD_SCRIPT)
	add_child(dashboard)

func _spawn_transport_hubs() -> void:
	var hubs := Node3D.new()
	hubs.name = "TransportHubs"
	hubs.set_script(TRANSPORT_HUBS_SCRIPT)
	add_child(hubs)

func _spawn_market_stalls() -> void:
	var market := Node3D.new()
	market.name = "StreetMarket"
	market.set_script(MARKET_STALLS_SCRIPT)
	add_child(market)

func _spawn_street_furniture() -> void:
	var furniture := Node3D.new()
	furniture.name = "StreetFurniture"
	furniture.set_script(STREET_FURNITURE_SCRIPT)
	add_child(furniture)

func _spawn_bus_shelters() -> void:
	var shelters := Node3D.new()
	shelters.name = "CityBusShelters"
	shelters.set_script(BUS_SHELTERS_SCRIPT)
	add_child(shelters)

func _spawn_city_billboards() -> void:
	var boards := Node3D.new()
	boards.name = "CityBillboards"
	boards.set_script(CITY_BILLBOARDS_SCRIPT)
	add_child(boards)

func _spawn_crosswalks() -> void:
	var crossings := Node3D.new()
	crossings.name = "PedestrianCrossings"
	crossings.set_script(CROSSWALKS_SCRIPT)
	add_child(crossings)

func _spawn_storefronts() -> void:
	var stores := Node3D.new()
	stores.name = "DistrictStorefronts"
	stores.set_script(STOREFRONTS_SCRIPT)
	add_child(stores)

func _spawn_shop_interactions() -> void:
	var shops := Node3D.new()
	shops.name = "ShopInteractions"
	shops.set_script(SHOP_INTERACTIONS_SCRIPT)
	add_child(shops)
