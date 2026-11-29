class_name Transition extends Node

@export var anim : AnimationPlayer
static var lastAnimation : String = "NA"
static var lastScene
func _ready() -> void:
	match lastAnimation:
		"fade_out_w":
			anim.play("fade_in_w")
		"fade_out_b":
			anim.play("fade_in_b")

func transition(animation : String, scene : String) -> void:
	lastAnimation = animation
	lastScene = scene
	anim.animation_finished.connect(connected)
	anim.play(animation)

func connected(_a) -> void:
	hardTransition(lastScene)

func hardTransition(scene: String) -> void:
	get_tree().change_scene_to_file(scene)
