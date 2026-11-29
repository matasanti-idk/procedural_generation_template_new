extends Node2D

@export var temp_noise_text: NoiseTexture2D
@export var elevation_noise_text: NoiseTexture2D
@export var height_noise_text: NoiseTexture2D
@onready var layer_0: TileMapLayer = $layer_0


const source_id = 0
var width: int = 32
var length: int = 32
var rng = RandomNumberGenerator.new()
var water_range: float = 0.213
var land_range: float = 0.33
var temp_noise
var elevation_noise
var height_noise
var seeds = 0

const temps_vars = [0.858,0.703, 0.568]

func _ready() -> void:
	FileData.debugger_print("tiles keys: [color=green]%s[/color]" % [GlobalIdLib.tiles_dictionary.keys()])
	temp_noise = temp_noise_text
	elevation_noise = elevation_noise_text
	height_noise = height_noise_text
	
	seed_generator()
	
	temp_noise.noise.seed = seeds+2
	elevation_noise.noise.seed = seeds+1
	height_noise.noise.seed = seeds
	#temp_noise.noise.seed = -292948669+2
	#elevation_noise.noise.seed = -292948669+1
	#height_noise.noise.seed = -292948669
	#world_generation()
	FileData.save_to_file()
	pass



func seed_generator() -> void:
	FileData.debugger_print(Globaldata.seeds_list)
	if Globaldata.did_they_continue and Globaldata.can_they_continue:
		FileData.LOAD_FROM_FILE_DIC(FileData.SAVE_PATH, null, Globaldata.save_data)
		seeds = Globaldata.save_data[1]
		FileData.debugger_print(Globaldata.seeds_list)
		FileData.debugger_print(seeds)
		FileData.debugger_print("[color=green] was able to load seed from file successfuly[/color]")
		return


	seeds = rng.randi_range(-999999999, 999999999)
	Globaldata.save_data[1].append(seeds)
	FileData.debugger_print(Globaldata.save_data[1])
	FileData.debugger_print(seeds)
	
	
	
	
	
func world_generation(chunk_cord_x,chunk_cord_y,move_chunk) -> void:
	# Get individual X and Y coordinates
	
	var global_x = move_chunk.x
	var global_y = move_chunk.y
	move_local_x( global_x)
	move_local_y( global_y)
	for x in width:
		for y in length:
			var temp_value: float = temp_noise.noise.get_noise_2d(x+chunk_cord_x,y+chunk_cord_y)
			var height_value: float = height_noise.noise.get_noise_2d(x+chunk_cord_x,y+chunk_cord_y)
			var elevation_value: float = elevation_noise.noise.get_noise_2d(x+chunk_cord_x,y+chunk_cord_y)
			#var ID
			type_tile_check(temp_value,elevation_value,x,y,0,chunk_cord_x,chunk_cord_y,height_value)
	#FileData.debugger_print("Passed Procedrucarl Generation: map size %s" % [width * length], "green")
	#FileData.debugger_print("Total cells set: %s" % [cells_set], "yellow")
	#FileData.debugger_print("Layer cell count: %s" % [layer_0.get_used_cells().size()], "yellow")
	#FileData.debugger_print("land cell placed: %s sand cell placed: %s water cell placed: %s" % [cells_land_set, cells_sand_set, cells_water_set], "yellow")
	#FileData.debugger_print("layer visable: %s" % [layer_0.visible], "yellow")


func type_tile_check(temp_value, elevation_value, x, y, ID,chunk_cord_x, chunk_cord_y, height_value):

	if height_value > land_range:
		ID = 100
		Globaldata.cells_land_set += 1
	elif height_value < water_range:
		ID = 300
		Globaldata.cells_water_set += 1
	else:
		ID = 200
		Globaldata.cells_sand_set += 1
	place_tiles(temp_value,elevation_value,x+chunk_cord_x,y+chunk_cord_y,ID)

func temp_check(temp_num: float, x: int, y: int, prefix: int) -> int:
	var ID_num: int
	if temp_num >= 0.718:
		ID_num = 10
	elif temp_num > 0.474 && temp_num <= 0.717:
		ID_num = 20
	elif temp_num > 0.315 && temp_num <= 0.475:
		ID_num = 30
	else:
		ID_num = 40
		#FileData.debugger_print('ERROR out of bounds noise value could not process in "temp_check" Stirng ID generated was %s' % [prefix], "red", "temp_value: %s" % [temp_num], "yellow")
	return prefix + ID_num

func elevation_check(elevation_num: float, x: int, y: int, prefix: int) -> int:
	var ID_num: int
	if elevation_num >= 0.718:
		ID_num = 1
	elif elevation_num > 0.474 && elevation_num <= 0.717:
		ID_num = 2
	elif elevation_num > 0.315 && elevation_num <= 0.475:
		ID_num = 3
	else:
		ID_num = 4
		#FileData.debugger_print('ERROR out of bounds noise value could not process in "elevation_check" Stirng ID generated was %s' % [prefix], "red", "elevation_value: %s" % [elevation_num], "yellow")
	return prefix + ID_num
func place_tiles(temp_value:float, el_value:float, x:int, y: int, prefix: int) -> void:
	var tile_data
	tile_data = temp_check(temp_value, x, y, prefix)
	tile_data = elevation_check(el_value, x, y, tile_data)

	var atls_cord = GlobalIdLib.tiles_dictionary.get(tile_data)
	layer_0.set_cell(Vector2i(x,y),source_id,atls_cord)
	Globaldata.cells_set += 1
