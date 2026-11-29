class_name HurtBox extends Area2D

@export var source: Actor

func take_damage(box: HitBox) -> void:
	print(source.iframes)
	if source.iframes > 0 or source.h > box.h:
		return
	source.velocity += (source.global_position - box.global_position).normalized() * box.kb
	source.stun(box.stun)
	source.lose_candy(box.damage)
	source.iframes = box.iframes

func take_damageNH(damage: int, stun: float, iframes: float):
	if source.iframes > 0:
		return
	source.stun(stun)
	source.lose_candy(damage)
	source.iframes = iframes
