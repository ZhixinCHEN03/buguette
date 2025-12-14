extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@export var move_speed: float = 100.0
@export var throw_interval: float = 10.0  # 每 10 秒丢小豆子
@export var bean_damage: int = 20
@export var time_seconds: int = 0
var last_throw_time: float = 0.0

# 绑定投掷小豆子的预制体
@export var bean_projectile_scene: PackedScene  # 小豆子预制体

func _ready():
	if anim:
		anim.play("walk")
	last_throw_time = time_seconds  # 初始化时间

func _process(delta):
	# 让 Boss 随机移动
	_move_randomly(delta)

	# 每 10 秒丢一次小豆子
	if time_seconds - last_throw_time >= throw_interval:
		_throw_bean()
		last_throw_time = time_seconds

# 随机移动
func _move_randomly(delta):
	var direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	velocity = direction * move_speed
	move_and_slide()

# 丢小豆子
func _throw_bean():
	# 实例化小豆子
	var bean = bean_projectile_scene.instantiate()  # 假设你有一个 `BeanProjectile` 预制体
	bean.position = position  # 设置小豆子的起始位置为 Boss 的位置
	get_tree().current_scene.add_child(bean)  # 将物品加入当前场景
	anim.play("throw")  # 播放投掷动画
