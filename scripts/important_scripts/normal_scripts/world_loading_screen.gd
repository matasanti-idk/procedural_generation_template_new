extends Control

@onready var progress_bar: ProgressBar = $ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalSignals.update_progress.connect(update_progress_bar)
	GlobalSignals.progress_finished.connect(progress_finished)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func update_progress_bar():
	progress_bar.value += 1
	
func progress_finished():
	progress_bar.value = 100
