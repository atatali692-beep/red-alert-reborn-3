class_name MinimapView
extends Control
## Stage 9 interactive tactical minimap with Radar Dome gating, offline CRT static/scanlines,
## powered radar sweep indicator, cooldown-gated combat alert pings, and tap-to-jump camera.

const MAX_PINGS: int = 4
const PING_LIFETIME: float = 1.8
const PING_COOLDOWN: float = 3.0
const STATIC_CELLS: int = 18

var world: WorldManager
var units: UnitManager
var buildings: BuildingManager
var camera: CameraManager
var fog: FogManager
var radar_override: bool = false

var _static_time: float = 0.0
var _pings: Array[Dictionary] = []
var _last_ping_time: float = -10.0
var _last_bld_hp: Dictionary = {}


func set_fog(p_fog: FogManager) -> void:
	fog = p_fog


func is_radar_online(player_f: String) -> bool:
	if radar_override:
		return true
	if buildings == null:
		return true
	return buildings.has_active_radar(player_f)


func get_radar_state_label(player_f: String) -> String:
	if is_radar_online(player_f):
		return "ONLINE"
	var has_dome: bool = buildings != null and buildings.has_radar_building(player_f)
	return "LOW PWR" if has_dome else "NO RADAR"


func trigger_radar_ping(world_pos: Vector2, kind: String = "combat") -> bool:
	if _static_time - _last_ping_time < PING_COOLDOWN:
		return false
	if _pings.size() >= MAX_PINGS:
		_pings.remove_at(0)
	var col := Color(1.0, 0.30, 0.28, 0.95) if kind == "combat" else Color(1.0, 0.78, 0.24, 0.95)
	_pings.append({
		"pos": world_pos,
		"age": 0.0,
		"lifetime": PING_LIFETIME,
		"color": col,
	})
	_last_ping_time = _static_time
	return true


func get_active_ping_count() -> int:
	return _pings.size()


func setup(
	p_world: WorldManager,
	p_units: UnitManager,
	p_buildings: BuildingManager,
	p_camera: CameraManager
) -> void:
	world = p_world
	units = p_units
	buildings = p_buildings
	camera = p_camera
	_last_bld_hp.clear()
	_pings.clear()
	_last_ping_time = -10.0


func step_alerts(delta: float, player_f: String) -> void:
	_static_time += delta
	for i in range(_pings.size() - 1, -1, -1):
		_pings[i]["age"] = float(_pings[i]["age"]) + delta
		if float(_pings[i]["age"]) >= float(_pings[i]["lifetime"]):
			_pings.remove_at(i)

	if buildings == null:
		return
	for b in buildings.get_all_buildings():
		var bid: int = int(b["id"])
		if not b["alive"] or str(b["faction"]) != player_f:
			_last_bld_hp.erase(bid)
			continue
		var cur_hp: float = float(b["hp"])
		if _last_bld_hp.has(bid):
			var prev_hp: float = float(_last_bld_hp[bid])
			if cur_hp < prev_hp - 1.0:
				trigger_radar_ping(b["pos"], "combat")
		_last_bld_hp[bid] = cur_hp


func _process(delta: float) -> void:
	var player_f: String = Services.player_faction(self)
	step_alerts(delta, player_f)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if world == null or camera == null:
		return
	var jump_pos := Vector2.ZERO
	var should_jump: bool = false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		jump_pos = event.position
		should_jump = true
	elif event is InputEventScreenTouch and event.pressed:
		jump_pos = event.position
		should_jump = true
	elif event is InputEventScreenDrag:
		jump_pos = event.position
		should_jump = true
	if should_jump:
		var rx: float = jump_pos.x / maxf(1.0, size.x) * float(world.width)
		var ry: float = jump_pos.y / maxf(1.0, size.y) * float(world.height)
		var gx: float = clampf(rx, 0.0, float(world.width - 1))
		var gy: float = clampf(ry, 0.0, float(world.height - 1))
		camera.focus_world_iso(world.grid_to_iso(Vector2(gx, gy)))
		accept_event()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.1, 0.12, 0.92))
	if world == null:
		return
	var player_f: String = Services.player_faction(self)
	if not is_radar_online(player_f):
		_draw_radar_offline(player_f)
		_draw_alert_pings(size.x / float(world.width), size.y / float(world.height), 0.72)
		return
	var cw: float = size.x / float(world.width)
	var ch: float = size.y / float(world.height)
	_draw_terrain_and_fog(cw, ch)
	_draw_entities(cw, ch, player_f)
	_draw_radar_sweep()
	_draw_alert_pings(cw, ch, 1.0)
	_draw_camera_box(cw, ch)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.42, 0.48, 0.56), false, 1.5)


func _draw_terrain_and_fog(cw: float, ch: float) -> void:
	var use_fog: bool = fog != null and fog.enabled
	for y in range(world.height):
		for x in range(world.width):
			var t: int = world.get_terrain(x, y)
			var z: int = world.get_elevation(x, y)
			var col := Color(0.24, 0.34, 0.20)
			if t == WorldManager.TerrainType.WATER:
				col = Color(0.12, 0.38, 0.58)
			elif t == WorldManager.TerrainType.CLIFF:
				col = Color(0.42, 0.38, 0.34)
			elif t == WorldManager.TerrainType.ROAD:
				col = Color(0.44, 0.44, 0.44)
			elif t == WorldManager.TerrainType.BRIDGE:
				col = Color(0.64, 0.62, 0.56)
			elif t == WorldManager.TerrainType.DIRT:
				col = Color(0.44, 0.36, 0.24)
			elif t == WorldManager.TerrainType.RAMP:
				col = Color(0.60, 0.52, 0.38)
			elif t == WorldManager.TerrainType.ORE:
				col = Color(0.88, 0.68, 0.18)
			if z > 0 and t != WorldManager.TerrainType.CLIFF:
				col = col.lightened(float(z) * 0.10)
			if use_fog:
				var f_st: int = fog.get_state(x, y)
				if f_st == FogManager.UNEXPLORED:
					col = Color(0.03, 0.04, 0.06)
				elif f_st == FogManager.EXPLORED:
					col = col.darkened(0.48)
			draw_rect(Rect2(float(x) * cw, float(y) * ch, cw + 0.5, ch + 0.5), col)


func _draw_entities(cw: float, ch: float, player_f: String) -> void:
	var use_fog: bool = fog != null and fog.enabled
	if buildings != null:
		for b in buildings.get_all_buildings():
			if not b["alive"]:
				continue
			var p: Vector2 = b["pos"]
			var is_enemy_b: bool = str(b["faction"]) != player_f
			if use_fog and is_enemy_b and not fog.is_explored_world(p):
				continue
			var col_b := Color(0.95, 0.26, 0.24) if is_enemy_b else Color(0.32, 0.6, 1.0)
			draw_rect(Rect2(p.x * cw - 3.0, p.y * ch - 3.0, 6.5, 6.5), col_b)

	if units != null:
		for u in units.get_all_units():
			if not u["alive"]:
				continue
			var pu: Vector2 = u["pos"]
			var is_enemy_u: bool = str(u["faction"]) != player_f
			if use_fog and is_enemy_u and not fog.is_visible_world(pu):
				continue
			var col_u := Color(1.0, 0.4, 0.36) if is_enemy_u else Color(0.55, 0.85, 1.0)
			draw_circle(Vector2(pu.x * cw, pu.y * ch), 2.4, col_u)


func _draw_radar_sweep() -> void:
	var sx: float = fposmod(_static_time * 38.0, maxf(1.0, size.x))
	draw_rect(Rect2(maxf(0.0, sx - 10.0), 0.0, 10.0, size.y), Color(0.22, 0.82, 0.96, 0.06))
	draw_line(Vector2(sx, 0.0), Vector2(sx, size.y), Color(0.38, 0.92, 1.0, 0.22), 1.2)


func _draw_alert_pings(cw: float, ch: float, alpha_mult: float) -> void:
	for ping in _pings:
		var t: float = clampf(float(ping["age"]) / float(ping["lifetime"]), 0.0, 1.0)
		var p: Vector2 = ping["pos"]
		var center := Vector2(p.x * cw, p.y * ch)
		var col: Color = ping["color"]
		col.a = (1.0 - t) * alpha_mult
		draw_arc(center, lerpf(4.0, 22.0, t), 0.0, TAU, 24, col, 1.8)
		var inner_col: Color = col
		inner_col.a *= 0.65
		draw_arc(center, lerpf(2.0, 11.0, t), 0.0, TAU, 16, inner_col, 1.2)


func _draw_camera_box(cw: float, ch: float) -> void:
	if camera == null:
		return
	var vis: Rect2 = camera.get_visible_iso_rect()
	var c0: Vector2 = world.iso_to_grid(vis.position)
	var c1: Vector2 = world.iso_to_grid(Vector2(vis.end.x, vis.position.y))
	var c2: Vector2 = world.iso_to_grid(vis.end)
	var c3: Vector2 = world.iso_to_grid(Vector2(vis.position.x, vis.end.y))
	var w_max: float = float(world.width)
	var h_max: float = float(world.height)
	var pts := PackedVector2Array([
		Vector2(clampf(c0.x, 0.0, w_max) * cw, clampf(c0.y, 0.0, h_max) * ch),
		Vector2(clampf(c1.x, 0.0, w_max) * cw, clampf(c1.y, 0.0, h_max) * ch),
		Vector2(clampf(c2.x, 0.0, w_max) * cw, clampf(c2.y, 0.0, h_max) * ch),
		Vector2(clampf(c3.x, 0.0, w_max) * cw, clampf(c3.y, 0.0, h_max) * ch),
		Vector2(clampf(c0.x, 0.0, w_max) * cw, clampf(c0.y, 0.0, h_max) * ch),
	])
	draw_polyline(pts, Color(0.95, 0.98, 1.0, 0.88), 1.4)


func _draw_radar_offline(player_f: String) -> void:
	var cw: float = size.x / float(world.width)
	var ch: float = size.y / float(world.height)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.06, 0.08, 0.96))

	# Deterministic lightweight phosphor static grain (zero allocations)
	var frame_seed: float = floor(_static_time * 12.0)
	var gw: float = size.x / float(STATIC_CELLS)
	var gh: float = size.y / float(STATIC_CELLS)
	for i in range(STATIC_CELLS):
		var gx_i: int = int(fposmod(float(i) * 7.0 + frame_seed * 3.0, float(STATIC_CELLS)))
		var gy_i: int = int(fposmod(float(i) * 5.0 + frame_seed * 2.0, float(STATIC_CELLS)))
		var ga: float = 0.05 + 0.08 * absf(sin(frame_seed * 1.9 + float(i) * 2.3))
		draw_rect(
			Rect2(float(gx_i) * gw, float(gy_i) * gh, gw, gh),
			Color(0.36, 0.56, 0.64, ga)
		)

	# Horizontal CRT scanlines & rolling interference bar
	var step_y: float = 6.0
	var lines: int = int(floor(size.y / step_y))
	for i in range(lines):
		var sy: float = float(i) * step_y
		var n: float = absf(sin(_static_time * 9.0 + float(i) * 1.73))
		var alpha: float = 0.06 + n * 0.14
		draw_line(
			Vector2(0.0, sy),
			Vector2(size.x, sy),
			Color(0.28, 0.46, 0.52, alpha),
			2.0
		)
	var band_y: float = fposmod(_static_time * 52.0, maxf(1.0, size.y))
	draw_rect(Rect2(0.0, band_y, size.x, 8.0), Color(0.32, 0.62, 0.72, 0.14))

	if buildings != null:
		for b in buildings.get_all_buildings():
			if b["alive"] and str(b["faction"]) == player_f:
				var bp: Vector2 = b["pos"]
				draw_rect(
					Rect2(bp.x * cw - 2.0, bp.y * ch - 2.0, 4.0, 4.0),
					Color(0.24, 0.52, 0.85, 0.42)
				)

	var label: String = get_radar_state_label(player_f)
	var is_low: bool = label == "LOW PWR"
	var l_col := Color(1.0, 0.72, 0.22, 0.96) if is_low else Color(0.62, 0.86, 0.96, 0.94)
	var badge := Rect2(size.x * 0.5 - 46.0, size.y * 0.5 - 12.0, 92.0, 24.0)
	draw_rect(badge, Color(0.03, 0.05, 0.07, 0.84))
	draw_rect(badge, l_col, false, 1.0)
	if ThemeDB.fallback_font != null:
		draw_string(
			ThemeDB.fallback_font,
			Vector2(size.x * 0.5 - 38.0, size.y * 0.5 + 5.0),
			label,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			14,
			l_col
		)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.32, 0.44, 0.54), false, 1.5)
