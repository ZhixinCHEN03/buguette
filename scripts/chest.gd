extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D  # 获取动画节点
@onready var sfx_player: AudioStreamPlayer = $SFXPlayer   # 音效节点
@onready var 宝箱 : Label = $"CanvasLayer/包厢打开"
@onready var item_info_label: Label = $"CanvasLayer/物品生成"

@export var sfx_open: AudioStream  # 宝箱打开音效
@export var item_milk_scene: PackedScene  # 牛奶掉落物预制体
@export var item_butter_scene: PackedScene  # 黄油掉落物预制体
@export var item_flour_scene: PackedScene  # 面粉掉落物预制体


var is_opening: bool = false  # 宝箱是否正在打开

# --------------------------
# 宝箱打开的函数
# --------------------------
func open_chest():
	if is_opening:
		return  # 如果宝箱已经在打开，跳过

	is_opening = true
	anim.play("open")  # 播放打开动画
	_play_sfx(sfx_open)  # 播放打开音效
	宝箱.text = "open"
	# 等待动画完成后触发掉落物生成
	await anim.animation_finished  # 等待动画结束
	drop_items()  # 掉落物生成
		

# --------------------------
# 掉落物生成函数
# --------------------------
func drop_items():
		# 随机选择掉落物品
		var random_item = randi() % 3  # 生成 0, 1 或 2，分别对应牛奶、黄油、面粉
		var item_scene: PackedScene
		var item_name: String
		
		match random_item:
			0:
				item_scene = item_milk_scene  # 牛奶
				item_name = "Milk"
			1:
				item_scene = item_butter_scene  # 黄油
				item_name = "Butter"
				
			2:
				item_scene = item_flour_scene  # 面粉
				item_name = "Flour"
		
		var item = item_scene.instantiate()  # 实例化物品
		item.global_position = global_position + Vector2(0, +1)
		item.z_index = 5 # 设置物品在宝箱上方，角色下方
		await get_tree().create_timer(0.5)
		get_tree().current_scene.add_child(item)  # 将物品加入当前场景
		item_info_label.text = "Item Dropped:" +item_name+ "at" +str(item.global_position)
# --------------------------
# 播放音效的工具函数
# --------------------------
func _play_sfx(stream: AudioStream) -> void:
	if sfx_player == null or stream == null:
		return
	sfx_player.stream = stream
	sfx_player.play()

# --------------------------
# 监听玩家接触宝箱的信号
# --------------------------
func _on_body_entered(body: Node) -> void:
	# 仅当玩家接触宝箱时触发
	if body.is_in_group("player"):  # 确保是玩家接触
		open_chest()  # 打开宝箱
		
		
