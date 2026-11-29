extends Node2D
@onready var cordinates: Label = $cordinates
@onready var area_2d_2: Area2D = $Cam_Movement/Area2D2
@onready var area_2d: Area2D = $Area2D
@onready var cam_movement: Cam_Movement = $Cam_Movement
@export var chunk_size: int = 4
@onready var chunk_system_test: Node2D = $"."
@onready var pmg: Node2D = $Area2D/pmg
@onready var generated_layer: TileMapLayer = $Area2D/pmg/layer_0



const CHUNK_SPACING := Vector2(512.0, 512.0)

var grid_center := Vector2.ZERO
var chunks: Array[Area2D] = []
var generated_chunks: Dictionary = {}

func _ready() -> void:
	process_priority = 1
	chunk_size_check()
	mpficc()
	_sync_generated_chunks()
	Globaldata.did_loading_finished = true

func chunk_size_check() -> void:
	FileData.debugger_print("starting child nodes: [color=green]%s[/color]" % [area_2d.get_children()])
	if chunk_size > 16:
		FileData.debugger_print("[color=yellow] Out of bound chunk size: [/color][color=red]%s[/color]" % [chunk_size])
		chunk_size = 16
		FileData.debugger_print(" Chunk size was set to max limit: [color=green]%s[/color]" % [chunk_size])
	#chunk_size = maxi(chunk_size, 1)

	var center_index := floori(chunk_size / 2.0)
	for row in range(chunk_size):
		for column in range(chunk_size):
			if row == center_index and column == center_index:
				continue

			var chunk_copy := area_2d.duplicate(Node.DUPLICATE_SCRIPTS | Node.DUPLICATE_SIGNALS ) as Area2D
			var duplicated_generator := chunk_copy.get_node_or_null("pmg")
			if duplicated_generator != null:
				chunk_copy.remove_child(duplicated_generator)
				duplicated_generator.free()
			chunk_copy.position = Vector2(
				column - center_index,
				row - center_index
			) * CHUNK_SPACING
			chunks.append(chunk_copy)
	FileData.debugger_print("[color=green] Chunks created: [/color]%s" % [chunks])
	for chunk in chunks:
		area_2d.add_child(chunk)
	FileData.debugger_print(" Chunk loaded [color=green]%s[/color]" % [chunk_size * chunk_size])
	FileData.debugger_print("post chunk generation child nodes: [color=green]%s[/color]" % [area_2d.get_children()])

func _process(_delta: float) -> void:
	move_chunk()
	#FileData.debugger_print(cam_movement.global_position)

func move_chunk() -> void:
	var area2d2_position := area_2d_2.global_position
	var center_index := floori(chunk_size / 2.0)
	var chunk_center_offset := Vector2(
		(chunk_size - 1) / 2.0 - center_index,
		(chunk_size - 1) / 2.0 - center_index
	) * CHUNK_SPACING
	var snapped_center := area2d2_position - chunk_center_offset
	var next_grid_center := Vector2(
		roundf(snapped_center.x / CHUNK_SPACING.x),
		roundf(snapped_center.y / CHUNK_SPACING.y)
	) * CHUNK_SPACING
	
	if next_grid_center != grid_center or area_2d.global_position != next_grid_center:
		grid_center = next_grid_center
		area_2d.global_position = next_grid_center
		_sync_generated_chunks()
	#cordinates.text.replace("",cord)

func mpficc() -> void:
	var center_index := floori(chunk_size / 2.0)
	var grid_center_offset := Vector2(
		(chunk_size +1) / 2.0 - center_index,
		(chunk_size +1) / 2.0 - center_index
	) * CHUNK_SPACING 
	
	cam_movement.global_position= cam_movement.global_position + grid_center_offset
	area_2d_2.global_position = cam_movement.global_position
	move_chunk()


func _on_h_slider_value_changed(value: float) -> void:
	_clear_chunk_markers()
	chunk_size = int(value)
	chunk_size_check()
	mpficc()
	_sync_generated_chunks()

func _clear_chunk_markers() -> void:
	for chunk in chunks:
		if is_instance_valid(chunk):
			area_2d.remove_child(chunk)
			chunk.queue_free()
	chunks.clear()

func _sync_generated_chunks() -> void:
	if generated_layer.tile_set == null:
		push_error("Cannot generate chunks without a TileSet on layer_0.")
		return

	var tile_size := generated_layer.tile_set.tile_size
	if tile_size.x <= 0 or tile_size.y <= 0:
		push_error("Cannot generate chunks with a zero-sized TileSet cell.")
		return

	var desired_chunks: Dictionary = {}
	var chunk_world_positions: Array[Vector2] = [area_2d.global_position]
	for chunk in chunks:
		chunk_world_positions.append(chunk.global_position)

	var chunk_world_size := Vector2(
		int(pmg.get("width")) * tile_size.x,
		int(pmg.get("length")) * tile_size.y
	)
	for world_position in chunk_world_positions:
		var chunk_origin := Vector2i(
			floori((world_position.x - chunk_world_size.x * 0.5) / tile_size.x),
			floori((world_position.y - chunk_world_size.y * 0.5) / tile_size.y)
		)
		desired_chunks[chunk_origin] = true

	for origin_key in generated_chunks.keys():
		var chunk_origin: Vector2i = origin_key
		if not desired_chunks.has(chunk_origin):
			_remove_generated_chunk(chunk_origin)

	for origin_key in desired_chunks.keys():
		var chunk_origin: Vector2i = origin_key
		if not generated_chunks.has(chunk_origin):
			generate_chunk(chunk_origin)
	call_percentage()

func _remove_generated_chunk(chunk_origin: Vector2i) -> void:
	var chunk_width: int = int(pmg.get("width"))
	var chunk_length: int = int(pmg.get("length"))
	for x in range(chunk_width):
		for y in range(chunk_length):
			generated_layer.erase_cell(chunk_origin + Vector2i(x, y))
	generated_chunks.erase(chunk_origin)

func generate_chunk(chunk_origin: Vector2i) -> void:
	pmg.global_position = Vector2.ZERO
	pmg.call("world_generation", chunk_origin.x, chunk_origin.y, Vector2.ZERO)
	generated_chunks[chunk_origin] = true

func call_percentage():
	if Globaldata.cells_set > 0:
		FileData.debugger_print("land percent", "white", float(Globaldata.cells_land_set) / Globaldata.cells_set * 100.0)
		FileData.debugger_print("sand percent", "white", float(Globaldata.cells_sand_set) / Globaldata.cells_set * 100.0)
		FileData.debugger_print("water percent", "white", float(Globaldata.cells_water_set) / Globaldata.cells_set * 100.0)
	FileData.debugger_print("total tile placed history : land: %s sand: %s water: %s total set: %s" % [Globaldata.cells_land_set, Globaldata.cells_sand_set, Globaldata.cells_water_set, Globaldata.cells_set])
