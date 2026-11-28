class_name EnemyStats
extends Resource


@export var maximum_damage = 5.0
@export var speed = 110.0
@export var money = [3,2,0]


var keocoin_scene = preload("uid://bnq0hq4fcsv3k")
var chrononshard_scene = preload("uid://b15xvras5iasp")


func reset_stats() -> void:
	maximum_damage = 5.0
	speed = 110.0


func add_resources_scene(enemy: Node2D) -> void:
	var parent := enemy.get_parent()

	for coin_type in money.size():
		for i in money[coin_type]:
			var keocoin := keocoin_scene.instantiate() as Node2D
			keocoin.coin_type = coin_type
			parent.add_child(keocoin)
			keocoin.global_position = enemy.global_position \
					+ Vector2(randi_range(-20, 20), randi_range(-20, 20))

	var shard := chrononshard_scene.instantiate() as Node2D
	parent.add_child(shard)
	shard.global_position = enemy.global_position
