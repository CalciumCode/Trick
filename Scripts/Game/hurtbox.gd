class_name HurtBox extends Area2D

@export var source: Actor

func takeDamage(box: HitBox) -> void:
	source.loseCandy(box.damage)
	source.stun(box.s)
	var disp = box.position - source.position
	source.velocity += disp * box.kb
	pass
