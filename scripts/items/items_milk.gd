# MilkItem.gd
# 牛奶：回复生命值 / Heal player / soigne le joueur
extends "res://scripts/items/ItemBase.gd"

@export var heal_amount: int = 25   # 每个牛奶回复多少 HP



func _apply_to_player(player: Node) -> void:
	if not player or not is_instance_valid(player):
		return

	if player.health :
		player.health = min(player.health + heal_amount, player.max_health)
		print("Player health: ", player.health, "/", player.max_health)

# Replace with function body.


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		on_picked_by_player(body)
