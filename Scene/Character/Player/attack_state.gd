extends NodeState

@export var player: Player
@export var animated_sprite_2d: AnimatedSprite2D
@export var hit_component_collision_shape: CollisionShape2D

@export_group("Timings (secondes)")
@export var attack_speed: float = 0.2
@export var hit_start: float = 0.03
@export var hit_end: float = 0.16
@export var combo_window: float = 0.25
@export var finisher_recovery: float = 0.15
@export var sword_return_speed: float = 0.15
@export var input_buffer: float = 0.2

@export_group("Mouvement pendant l'attaque")
@export_range(0.0, 1.0) var move_factor_swing: float = 0.3
@export_range(0.0, 1.0) var move_factor_recovery: float = 0.8
@export var lunge_speed: float = 80.0
@export var lunge_time: float = 0.08

enum Phase { SWING, RECOVERY, RETURNING }

@onready var animation_player: AnimationPlayer = $"../../AnimatedSprite2D/SwordPivot/Sword/AnimationPlayer"

var attack_combo: int = 0
var attack_combo_max: int = 3

var phase: Phase = Phase.SWING
var phase_time: float = 0.0
var recovery_duration: float = 0.0
var buffer_left: float = 0.0
var aim_direction: Vector2 = Vector2.RIGHT
var hitbox_on: bool = false


func _ready() -> void:
	hit_component_collision_shape.disabled = true


func _on_process(_delta: float) -> void:
	pass


func _on_physics_process(delta: float) -> void:
	phase_time += delta

	if GameInputEvents.attack():
		buffer_left = input_buffer
	else:
		buffer_left = maxf(buffer_left - delta, 0.0)

	_update_movement()

	match phase:
		Phase.SWING:
			_update_swing()
		Phase.RECOVERY:
			_update_recovery()
		Phase.RETURNING:
			_update_returning()


func _on_next_transitions() -> void:
	if phase != Phase.SWING:
		if GameInputEvents.dodge():
			transition.emit("Dodge")
			return
		if GameInputEvents.skill_input() != -1:
			transition.emit("Cast")
			return

	if phase == Phase.RETURNING and phase_time >= sword_return_speed:
		transition.emit("Idle")


func _on_enter() -> void:
	player.is_attacking = true
	buffer_left = 0.0
	attack_combo = 0
	swing(1)


func _on_exit() -> void:
	_set_hitbox(false)
	animation_player.speed_scale = 1.0
	animation_player.play("RESET")
	player.is_attacking = false
	player.can_slash = true


func swing(combo_index: int) -> void:
	attack_combo = combo_index
	phase = Phase.SWING
	phase_time = 0.0
	buffer_left = 0.0
	_set_hitbox(false)

	aim_direction = player.global_position.direction_to(player.get_global_mouse_position())
	player.sword_pivot.global_rotation = aim_direction.angle()
	player.player_facing_direction = GameInputEvents.snap_to_cardinal(aim_direction)

	var anim_name := "slash_" + str(combo_index)
	animation_player.speed_scale = animation_player.get_animation(anim_name).length / attack_speed
	animation_player.play(anim_name)


func _update_swing() -> void:
	_set_hitbox(phase_time >= hit_start and phase_time <= hit_end)

	if phase_time < attack_speed:
		return

	_set_hitbox(false)
	if attack_combo >= attack_combo_max:
		_start_recovery(finisher_recovery)
	elif buffer_left > 0.0:
		swing(attack_combo + 1)
	else:
		_start_recovery(combo_window)


func _update_recovery() -> void:
	if attack_combo < attack_combo_max and buffer_left > 0.0:
		swing(attack_combo + 1)
	elif phase_time >= recovery_duration:
		_start_returning()


func _update_returning() -> void:
	if buffer_left > 0.0:
		swing(1)


func _start_recovery(duration: float) -> void:
	phase = Phase.RECOVERY
	phase_time = 0.0
	recovery_duration = duration


func _start_returning() -> void:
	phase = Phase.RETURNING
	phase_time = 0.0
	animation_player.speed_scale = animation_player.get_animation("return").length / sword_return_speed
	animation_player.play("return")


func _update_movement() -> void:
	var input_dir := GameInputEvents.movement_input()
	if input_dir != Vector2.ZERO:
		player.player_input_direction = input_dir

	var base_speed: float = GameManager.player_stats.speed * GameManager.player_stats.speed_boost
	var factor := move_factor_swing if phase == Phase.SWING else move_factor_recovery
	var move_velocity := input_dir * base_speed * factor

	if phase == Phase.SWING and phase_time < lunge_time:
		move_velocity += aim_direction * lunge_speed

	player.velocity = move_velocity
	player.move_and_slide()


func _set_hitbox(on: bool) -> void:
	if hitbox_on == on:
		return
	hitbox_on = on
	hit_component_collision_shape.set_deferred("disabled", not on)
