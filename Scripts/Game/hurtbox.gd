class_name HurtBox extends Area2D

@export var source: Actor

func take_damage(box: HitBox) -> void:
	source.lose_candy(box.damage)
	source.stun(box.stun)
	source.velocity += (box.position - source.position).normalized() * box.kb
	print("ouch")
