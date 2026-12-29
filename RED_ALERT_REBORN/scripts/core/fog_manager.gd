class_name FogManager
extends Node
## Stage 9 3-state Fog of War / Shroud tracker backed by a flat PackedByteArray
## with a lazy-synced FORMAT_R8 ImageTexture for single-draw-call GPU shader rendering.

const UNEXPLORED: int = 0
const EXPLORED: int = 1
const VISIBLE: int = 2
const UPDATE_INTERVAL: float = 0.25

const R8_UNEXPLORED: int = 0
const R8_EXPLORED: int = 128
const R8_VISIBLE: int = 255

var enabled: bool = true
var width: int = 0
var height: int = 0
var texture_upload_count: int = 0

var _cells: PackedByteArray = PackedByteArray()
var _r8_bytes: PackedByteArray = PackedByteArray()
var _fog_image: Image = null
var _fog_texture: ImageTexture = null
var _update_timer: float = 0.0
var _dirty: bool = true
var _tex_dirty: bool = true


func setup(map_width: int, map_height: int) -> void:
	width = maxi(1, map_width)
	height = maxi(1, map_height)
	var total: int = width * height
	_cells.resize(total)
	_cells.fill(UNEXPLORED)
	_r8_bytes.resize(total)
	_r8_bytes.fill(R8_UNEXPLORED)
	_fog_image = Image.create_from_data(width, height, false, Image.FORMAT_R8, _r8_bytes)
	_fog_texture = null
	texture_upload_count = 0
	_update_timer = 0.0
	_dirty = true
	_tex_dirty = true


func reveal_all() -> void:
	if _cells.is_empty():
		return
	_cells.fill(VISIBLE)
	_dirty = true
	_tex_dirty = true


func toggle_enabled() -> bool:
	enabled = not enabled
	_dirty = true
	_tex_dirty = true
	return enabled


func set_enabled(value: bool) -> void:
	enabled = value
	_dirty = true
	_tex_dirty = true


func consume_dirty() -> bool:
	var was_dirty: bool = _dirty
	_dirty = false
	return was_dirty


func sync_fog_texture() -> bool:
	if _cells.is_empty() or not _tex_dirty:
		return false
	var total: int = _cells.size()
	for i in range(total):
		var st: int = int(_cells[i])
		if st == VISIBLE:
			_r8_bytes[i] = R8_VISIBLE
		elif st == EXPLORED:
			_r8_bytes[i] = R8_EXPLORED
		else:
			_r8_bytes[i] = R8_UNEXPLORED
	_fog_image = Image.create_from_data(width, height, false, Image.FORMAT_R8, _r8_bytes)
	if _fog_texture == null:
		_fog_texture = ImageTexture.create_from_image(_fog_image)
	else:
		_fog_texture.update(_fog_image)
	texture_upload_count += 1
	_tex_dirty = false
	return true


func get_fog_texture() -> ImageTexture:
	if _fog_texture == null or _tex_dirty:
		sync_fog_texture()
	return _fog_texture


func get_fog_image() -> Image:
	if _fog_image == null or _tex_dirty:
		sync_fog_texture()
	return _fog_image


func get_r8_bytes() -> PackedByteArray:
	if _tex_dirty:
		sync_fog_texture()
	return _r8_bytes


func get_state(x: int, y: int) -> int:
	if not enabled:
		return VISIBLE
	if x < 0 or y < 0 or x >= width or y >= height:
		return UNEXPLORED
	return int(_cells[y * width + x])


func is_visible_cell(x: int, y: int) -> bool:
	return get_state(x, y) == VISIBLE


func is_explored_cell(x: int, y: int) -> bool:
	return get_state(x, y) >= EXPLORED


func is_visible_world(pos: Vector2) -> bool:
	if not enabled:
		return true
	return is_visible_cell(int(round(pos.x)), int(round(pos.y)))


func is_explored_world(pos: Vector2) -> bool:
	if not enabled:
		return true
	return is_explored_cell(int(round(pos.x)), int(round(pos.y)))


func step(
	dt: float,
	units: UnitManager,
	buildings: BuildingManager,
	player_faction: String
) -> void:
	if not enabled or _cells.is_empty():
		return
	_update_timer -= dt
	if _update_timer > 0.0:
		return
	_update_timer = UPDATE_INTERVAL
	update_vision(units, buildings, player_faction, true)


func update_vision(
	units: UnitManager,
	buildings: BuildingManager,
	player_faction: String,
	force: bool = false
) -> void:
	if not enabled or _cells.is_empty():
		return
	if not force and _update_timer > 0.0:
		return
	_update_timer = UPDATE_INTERVAL

	# Demote currently visible cells back to explored (shroud stays lifted)
	var total: int = _cells.size()
	for i in range(total):
		if _cells[i] == VISIBLE:
			_cells[i] = EXPLORED

	if buildings != null:
		for b in buildings.get_all_buildings():
			if not b["alive"] or str(b["faction"]) != player_faction:
				continue
			_stamp_circle(b["pos"], float(b.get("sight_range", 6.0)))

	if units != null:
		for u in units.get_all_units():
			if not u["alive"] or str(u["faction"]) != player_faction:
				continue
			_stamp_circle(u["pos"], float(u.get("sight_range", 6.0)))

	_dirty = true
	_tex_dirty = true


func count_state(target_state: int) -> int:
	var c: int = 0
	for i in range(_cells.size()):
		if int(_cells[i]) == target_state:
			c += 1
	return c


func _stamp_circle(center: Vector2, radius: float) -> void:
	var r: float = maxf(1.0, radius)
	var r2: float = r * r
	var min_x: int = maxi(0, int(floor(center.x - r)))
	var max_x: int = mini(width - 1, int(ceil(center.x + r)))
	var min_y: int = maxi(0, int(floor(center.y - r)))
	var max_y: int = mini(height - 1, int(ceil(center.y + r)))
	for y in range(min_y, max_y + 1):
		var dy: float = float(y) - center.y
		var dy2: float = dy * dy
		var row_off: int = y * width
		for x in range(min_x, max_x + 1):
			var dx: float = float(x) - center.x
			if dx * dx + dy2 <= r2:
				_cells[row_off + x] = VISIBLE
