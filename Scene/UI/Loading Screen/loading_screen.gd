extends CanvasLayer


@onready var sprite_2d: Sprite2D = $Sprite2D
var progress_value: float = 0.0
var progress_value_max: float = 99.0

func _ready() -> void:
	pass

func update_load_progress(progress: float) -> void:
	progress_value = progress * progress_value_max
	sprite_2d.hframes = int(progress_value/3)

func loading_complete() -> void:
	progress_value = progress_value_max
	sprite_2d.hframes = int(progress_value/3)
	var fade_tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	fade_tween.tween_interval(0.2)
	fade_tween.tween_property(sprite_2d, "modulate:a", 0.0, 0.15).connect("finished", queue_free)
