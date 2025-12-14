extends Node2D

@export var speed: float = 500.0  # 小豆子的飞行速度
@export var damage: int = 20  # 小豆子的伤害

@onready var sprite: Sprite2D = $Sprite2D  # 小豆子的图像
@onready var collision: CollisionShape2D = $CollisionShape2D  # 小豆子的碰撞体

var direction: Vector2  # 小豆子的飞行方向

func _ready():
	# 计算小豆子的飞行方向
	var player = get_node("Player")
	direction = (player.position - position).normalized()  # 向玩家的方向飞行

func _process(delta):
	# 按照方向移动
	position += direction * speed * delta

	# 碰撞检测（这里可以进一步优化，比如使用 Area2D）
	if is_instance_valid(collision) and collision.get_overlapping_bodies():
		for body in collision.get_overlapping_bodies():
			if body.is_in_group("player"):
				body.take_damage(damage)  # 给玩家造成伤害
				queue_free()  # 小豆子命中后销毁
