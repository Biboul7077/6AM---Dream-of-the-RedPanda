extends NodeState

@export var nightmare: Nightmare
@export var animated_sprite_2d: AnimatedSprite2D

@export var attack_range: float = 40.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 6.5

var attack_timer: float = 0.0
var direction

func _ready() -> void:
	pass

func _on_process(_delta: float) -> void:
	pass

func _on_physics_process(delta: float) -> void:
	attack_timer -= delta

func _on_next_transitions() -> void:
	if nightmare.target == null:
		transition.emit("Idle")
	
	if attack_timer <= 0.0:
		transition.emit("Chase")

func _on_enter() -> void:
	attack_timer = attack_cooldown
	nightmare.velocity = Vector2.ZERO
	direction = (nightmare.target.global_position - nightmare.global_position).angle()

func _on_exit() -> void:
	pass
