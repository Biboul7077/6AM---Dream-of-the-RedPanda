class_name Nightmare
extends CharacterBody2D

@export var target: Player
@export var stats: EnemyStats

@onready var hurt_component: HurtComponent = $HurtComponent
@onready var damage_component: DamageComponent = $DamageComponent
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var particles_damage: GPUParticles2D = $ParticlesDamage
@onready var state_machine: NodeStateMachine = $StateMachine
@onready var frozen_nodes: Array[Node] = [
	$StateMachine,
	$ContactHitComponent
]

var flash_amount: float = 0.0

@warning_ignore("unused_signal")
signal player_detected
signal nightmare_vanished

func _ready() -> void:
	add_to_group("enemies")
	particles_damage.emitting = false
	hurt_component.hurt.connect(on_hurt)
	TimeManager.timestop_changed.connect(on_timestop_changed)
	damage_component.max_damaged_reached.connect(on_max_damaged_reached)
	on_timestop_changed(TimeManager.timestop)


func _process(_delta: float) -> void:
	flash_amount = max(flash_amount - 0.03, 0.0)
	animated_sprite_2d.material.set_shader_parameter('flash_amount',flash_amount)


func set_target(new_target: Player) -> void:
	if target == new_target:
		return
	var had_target := target != null
	target = new_target
	if new_target != null and not had_target:
		GameManager.mark_player_detected()
	elif new_target == null and had_target:
		GameManager.clear_player_detection()


func on_hurt(hit_damage: int) -> void:
	state_machine.current_node_state.transition.emit("KnockedOut")
	if target:
		particles_damage.rotation = target.get_angle_to(global_position)
	particles_damage.emitting = true
	flash_amount = 1.0
	damage_component.apply_damage(hit_damage)
	await get_tree().create_timer(2.0).timeout


func on_max_damaged_reached() -> void:
	set_target(null)
	nightmare_vanished.emit()
	stats.call_deferred("add_resources_scene",self)
	queue_free()


func on_timestop_changed(stopped: bool) -> void:
	var mode := Node.PROCESS_MODE_DISABLED if stopped else Node.PROCESS_MODE_INHERIT
	for node in frozen_nodes:
		node.process_mode = mode
