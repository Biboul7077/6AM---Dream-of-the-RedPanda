extends NodeState

@export var boss: CharacterBody2D
@export var sprite_2d: Sprite2D

var center_arena: Vector2
var roar_speed: float
var distance: float
var z_axis: float


func _ready() -> void:
	center_arena = boss.global_position + Vector2(0,160)
	z_axis = 0


func _on_process(_delta : float) -> void:
	pass


func _on_physics_process(_delta : float) -> void:
	roar_speed = boss.stats.speed * 1.25

	var direction = (center_arena - boss.global_position).normalized()
	distance = boss.global_position.distance_to(center_arena)

	boss.velocity = direction * roar_speed
	boss.move_and_slide()
	if direction.x != 0:
		sprite_2d.flip_h = direction.x < 0
	print(distance)


func _on_next_transitions() -> void:
	if distance <= 0.625:
		transition.emit("Chase")


func _on_enter() -> void:
	pass


func _on_exit() -> void:
	pass
