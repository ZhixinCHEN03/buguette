extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackArea  # 攻击区域
@export var move_speed: float = 50.0
@export var attack_damage: int = 10
@export var max_health: int =50

var is_dead: bool = false
var attack_timer: float = 0.0
var attack_cooldown: float = 1.0
var health : int

# 敌人的当前状态
enum EnemyState { IDLE, WALK, ATTACK, DEAD }
var state: EnemyState = EnemyState.WALK

func _ready():
	if anim:
		anim.play("walk")
	health = max_health

func _process(delta):
	if is_dead:
		return
	if attack_timer > 0:
		attack_timer -= delta
	if state == EnemyState.WALK:
		_walk_around()
	elif state == EnemyState.ATTACK:
		_attack_player()

# 敌人巡逻
func _walk_around():
	velocity = Vector2(move_speed,0)
	move_and_slide()  # 举个例子，简单的水平行走

	# 假设敌人接近玩家时攻击
	if position.distance_to(get_node("/root/Game/player").position) < 10:
		state = EnemyState.ATTACK
		anim.play("attack")

# 攻击玩家
func _attack_player():
	if attack_timer <= 0:
		attack_area.position = position
		attack_timer = attack_cooldown
		# 判断玩家是否在攻击区域内并造成伤害
		if attack_area.get_overlapping_bodies().has(get_node("Player")):
			get_node("/root/Game/player").take_damage(attack_damage)

# 受伤
func take_damage(damage: int):
	if is_dead:
		return
	health -= damage
	if health <= 0:
		state = EnemyState.DEAD
		anim.play("death")
		queue_free()  # 销毁敌人


func _on_body_entered(body: Node2D) -> void:
	
	if body == null:
		return

	if body.has_method("take_damage"):
		body.take_damage(attack_damage)
