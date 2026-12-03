extends NodeState

@export var boss: CharacterBody2D
@export var aggro_component: AggroComponent
@export var particles_sleep: GPUParticles2D


var is_player_detected: bool


func _ready() -> void:
	aggro_component.player_detected.connect(on_player_detected)


func _on_process(_delta : float) -> void:
	pass


func _on_physics_process(_delta : float) -> void:
	pass


func _on_next_transitions() -> void:
	if is_player_detected:
		transition.emit("RoarAttack")


func _on_enter() -> void:
	is_player_detected = false


func _on_exit() -> void:
	TimeManager.pause(&"bossfight")
	particles_sleep.emitting = false


func on_player_detected(target: Player) -> void:
	is_player_detected = true
