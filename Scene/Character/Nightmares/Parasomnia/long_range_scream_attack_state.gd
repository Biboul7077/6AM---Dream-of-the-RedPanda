extends NodeState

@export var boss: CharacterBody2D
@export var sprite_2d: Sprite2D

const BULLET_PARASOMNIA = preload("uid://biqxftje40ni7")
var bullet_instance: CharacterBody2D
var bullet_speed: float = 300
var direction: Vector2
var error_margin: Vector2

func _ready() -> void:
	bullet_instance = BULLET_PARASOMNIA.instantiate()

func _on_process(_delta : float) -> void:
	pass


func _on_physics_process(_delta : float) -> void:
	for i in range(3):
		error_margin = Vector2i(randf_range(-15,15),randf_range(-15,15))
		direction = (boss.global_position - boss.target.global_position).normalized()
		bullet_instance.velocity = direction * bullet_speed
		get_tree().add_child(bullet_instance)
		await get_tree().create_timer(0.5).timeout


func _on_next_transitions() -> void:
	pass


func _on_enter() -> void:
	pass


func _on_exit() -> void:
	pass
