extends Area2D  # 用于最后一个房间的区域检测

@export var boss_scene: PackedScene  # Boss 预制体
@onready var boss_spawn_area:= self  # 用来检测 Boss 出现的区域
@onready var boss_spawn_point : Marker2D = $"../BossSpawnPoint"

var boss_instance: Node = null  # 存储 Boss 实例

# 当玩家进入最后一个房间时生成 Boss
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and boss_instance == null:  # 确保玩家进入房间且 Boss 没有被生成
		spawn_boss()  # 生成 Boss

# 生成 Boss 并将其添加到场景
func spawn_boss():
	boss_instance = boss_scene.instantiate()  # 实例化 Boss 预制体
	boss_instance.global_position = boss_spawn_point.global_position  # 将 Boss 放置在房间内的指定位置
	get_tree().current_scene.add_child(boss_instance)  # 将 Boss 添加到场景
	print("Boss spawned in the final room!")
