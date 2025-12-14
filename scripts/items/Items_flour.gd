# FlourItem.gd
# 面粉：增加玩家攻击力 / Increase player attack damage / augmente les dégâts
extends "res://scripts/items/ItemBase.gd"

@export var bonus_attack: int = 5   # 每个面粉加多少攻击力


func _apply_to_player(player: Node) -> void:
	if not player or not is_instance_valid(player):
		return

	if player.attack_damage:
		player.attack_damage += bonus_attack
		print("Player attack increased to: ", player.attack_damage)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		on_picked_by_player(body)
