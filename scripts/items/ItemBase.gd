extends Area2D

@export var icon: Texture2D
@export var pickup_sfx: AudioStream

func _ready() -> void:
	add_to_group("pickup_item")

	var sprite := get_node_or_null("Sprite2D")
	if sprite and icon:
		sprite.texture = icon
		 # 调试用，检查纹理是否设置成功
		if not has_node("CollisionShape2D"):
			var collision_shape = CollisionShape2D.new()
			collision_shape.shape = RectangleShape2D.new()
			add_child(collision_shape)
			

	# 确保物品位于可见区域，位于宝箱上方，角色下方
	


func on_picked_by_player(player: Node) -> void:
	_apply_to_player(player)
	queue_free()

# 这里是根据不同的掉落物类型（黄油、面粉、牛奶）分别处理玩家加成
func _apply_to_player(player: Node) -> void:
		pass	
