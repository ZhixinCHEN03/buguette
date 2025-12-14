# ButterItem.gd
# 黄油：增加玩家移动速度 / Increase player movement speed / augmente la vitesse
extends "res://scripts/items/ItemBase.gd"

@export var bonus_speed: float = 20.0   # 每个黄油加多少移动速度


func _apply_to_player(player: Node) -> void:
	if not player or not is_instance_valid(player):
		return

	if player.move_speed:
		player.move_speed += bonus_speed
		print("Player move_speed increased to: ", player.move_speed)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		on_picked_by_player(body)
