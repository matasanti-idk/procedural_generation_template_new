extends CanvasLayer

signal loading_screen_ready
@onready var animation_player: AnimationPlayer = $AnimationPlayer




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await animation_player.animation_finished
	
	loading_screen_ready.emit()
func _on_progress_changed(_new_value: float) -> void:
	
	GlobalSignals.update_progress.emit()

func _on_fload_finished() -> void:
	animation_player.play_backwards("transition_load")
	GlobalSignals.progress_finished.emit()
	await animation_player.animation_finished
	queue_free()
