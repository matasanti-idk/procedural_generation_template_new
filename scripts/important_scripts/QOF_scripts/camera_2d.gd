class_name Cam_Movement extends Camera2D
@onready var camera_2d: Camera2D = $"."
var y = 0
@export var speed = 500
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
 
 
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var direction = Input.get_vector("mv_left", "mv_right", "mv_up", "mv_down")
	global_position += direction.normalized() * speed * delta
