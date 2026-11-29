extends Node

signal progress_change(progess)
signal load_finished

var loading_screen : PackedScene = preload("uid://crf6g4stdu620")#loading_transition
var loaded_resources : PackedScene
var scene_path: String
var progess: Array = []
var use_sub_threads: bool = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process(false)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var load_status = ResourceLoader.load_threaded_get_status(scene_path, progess)
	progress_change.emit(progess[0])
	match load_status:
		ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, ResourceLoader.THREAD_LOAD_FAILED:
			set_process(false)
		ResourceLoader.THREAD_LOAD_LOADED:
			loaded_resources = ResourceLoader.load_threaded_get(scene_path)
			get_tree().change_scene_to_packed(loaded_resources)
			load_finished.emit()
	
	

func load_scene(_scene_path : String) -> void:
	scene_path = _scene_path
	var new_load_screen = loading_screen.instantiate()
	add_child(new_load_screen)
	progress_change.connect(new_load_screen._on_progress_changed)
	load_finished.connect(new_load_screen._on_fload_finished)
	
	await new_load_screen.loading_screen_ready
	start_load()
	
func start_load():
	var state = ResourceLoader.load_threaded_request(scene_path, "", use_sub_threads)
	if state == OK:
		set_process(true)
		
		
		
