extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@export var move_speed: float = 50.0
@export var explode_damage: int = 5
var is_dead: bool = false
var is_exploding : bool = false
var explode_timer : float = 1.0

enum EnemyState{IDLE,WALK,EXPLODE,DEAD}
var state : EnemyState = EnemyState.WALK


# 初始化敌人
func _ready():
	if anim:
		anim.play("walk")

# 每帧移动
func _process(delta:float):
	if is_dead:
		return
	if state == EnemyState.WALK:
		_move_towards_player()
	elif state == EnemyState.EXPLODE:
		_explode()
	

# 向玩家冲刺
func _move_towards_player():
	var player = get_node("/root/Game/player")
	if not is_instance_valid(player):  # 确保 player 节点有效
		print("Player node not found or invalid!")
	var direction = (player.position - position).normalized()
	velocity = direction * move_speed
	move_and_slide()

	if position.distance_to(player.position) < 10 and not is_exploding:  # 当靠近玩家时爆炸
		is_exploding = true
		state = EnemyState.EXPLODE
		anim.play("explode")
		_explode()

# 爆炸并造成伤害
func _explode():
	var player = get_node("/root/Game/player")
	if player != null and position.distance_to(get_node("/root/Game/player").position) < 5:
		player.take_damage(explode_damage)
	state = EnemyState.DEAD
	queue_free()  # 爆炸后销毁敌人
