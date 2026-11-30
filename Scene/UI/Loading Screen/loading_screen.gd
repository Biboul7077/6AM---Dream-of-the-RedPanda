extends CanvasLayer


@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	pass


func _on_animated_sprite_2d_animation_finished() -> void:
	var fade_tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	fade_tween.tween_interval(0.2)
	fade_tween.tween_property(animated_sprite_2d, "modulate:a", 0.0, 0.15).connect("finished", queue_free)
