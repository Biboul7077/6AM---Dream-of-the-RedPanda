extends CanvasLayer

signal finished

## Durée minimale pour que l'horloge aille jusqu'à minuit (secondes).
@export var min_duration: float = 3.0
## Temps passé sur minuit avant le fondu.
@export var midnight_hold: float = 1.0
@export var fade_duration: float = 0.5
@export var bell_sound: AudioStream

@onready var sprite_2d: Sprite2D = $Sprite2D

var target_progress: float = 0.0
var shown_progress: float = 0.0


func _ready() -> void:
	layer = 128
	sprite_2d.frame = 0


func set_progress(value: float) -> void:
	target_progress = clampf(value, target_progress, 1.0)


func _process(delta: float) -> void:
	# On plafonne delta : une image très longue (instanciation) ne fait pas sauter l'animation
	var step := minf(delta, 1.0 / 30.0) / maxf(min_duration, 0.01)
	shown_progress = move_toward(shown_progress, target_progress, step)
	# La dernière image (minuit) n'apparaît qu'à 100 %
	sprite_2d.frame = int(shown_progress * (sprite_2d.hframes - 1))

	if shown_progress >= 1.0:
		set_process(false)
		_strike_midnight()


func _strike_midnight() -> void:
	if bell_sound:
		var player := AudioStreamPlayer.new()
		player.stream = bell_sound
		player.bus = &"SFX"
		# Rattaché à la racine pour que la cloche résonne après la disparition de l'écran
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		player.finished.connect(player.queue_free)
		get_tree().root.add_child(player)
		player.play()

	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ignore_time_scale(true)
	tween.tween_interval(midnight_hold)
	tween.tween_property(sprite_2d, "modulate:a", 0.0, fade_duration)
	await tween.finished
	finished.emit()
	queue_free()
