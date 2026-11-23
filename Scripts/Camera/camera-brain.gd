class_name CameraBrain extends Camera2D

@export var currentTarget : Node2D
@export var toffset : Vector2 = Vector2.ZERO
var targetPosition = Vector2.ZERO
var outPosition = Vector2.ZERO

func _process(dt: float) -> void:
	if currentTarget != null:
		targetPosition = currentTarget.global_position
	postProcessing(dt)
	position = outPosition

func postProcessing(_dt: float) -> void:
	outPosition = targetPosition + toffset
