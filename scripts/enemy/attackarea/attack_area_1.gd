extends Area2D

@export var spawn_area: Rect2  # 敌人生成区域
@export var knife_enemy: PackedScene  # 敌人预制体
@export var butter_enemy: PackedScene  # 敌人预制体
@export var spawn_interval: float = 2.0  # 敌人刷新间隔
@export var max_enemies: int = 20  # 最多敌人数量

var spawn_timer: float = 0.0
var enemies: Array = []  # 存储当前区域内的敌人
var player : Node = null 

# 当玩家进入区域时触发
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):  # 确保是玩家进入区域
		print("Player entered AttackArea!")
		spawn_timer = spawn_interval  # 启动敌人生成定时器

# 每帧更新生成敌人
func _process(delta: float) -> void:
	if player != null:
		if player.position.x > spawn_area.position.x + spawn_area.size.x:
			_clear_all_enemies()
			
	if enemies.size() < max_enemies:  # 确保不超过最大敌人数量
		spawn_timer -= delta
		if spawn_timer <= 0:
			spawn_enemy()  # 生成敌人
			spawn_timer = spawn_interval  # 重置定时器

# 敌人生成
func spawn_enemy():
	var random_enemy = randi() % 2  
	var enemy_scene: PackedScene
		
	match random_enemy:
		0:
			enemy_scene = knife_enemy
		1:
			enemy_scene = butter_enemy  # 黄油
				
	var enemy = enemy_scene.instantiate()  # 实例化敌
	var random_position = spawn_area.position+Vector2(randf_range(0,spawn_area.size.x),randf_range(0, spawn_area.size.y))
	enemy.position = random_position
	get_tree().current_scene.add_child(enemy)  # 将敌人添加到场景
	enemies.append(enemy)  # 添加敌人到数组
	print("Enemy spawned at: ", enemy.position)

func _clear_all_enemies():
	for enemy in enemies:
		enemy.queue_free()
	enemies.clear()
	print("all enemies have been destroyed")
