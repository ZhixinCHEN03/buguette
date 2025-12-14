extends CharacterBody2D
# 玩家：WASD 移动 + J 近战 + 自动拾取道具
# 增加状态机：idle / run / attack
# 三个关键切换函数：
#   run_to_idle()
#   idle_to_attack()
#   move_to_attack()

# --------------------
# 状态机定义 / State machine
# --------------------
const STATE_IDLE   := "idle"
const STATE_RUN    := "run"
const STATE_ATTACK := "attack"

var state: String = STATE_IDLE        # 当前状态 / current state

@onready var anim : AnimatedSprite2D = $AnimatedSprite2D
var _move_input: Vector2 = Vector2.ZERO
# --------------------
# 基础属性 / Basic stats
# --------------------
@export var move_speed: float = 150.0
@export var max_health: int = 100
var health: int

# 攻击参数
@export var attack_damage: int = 25         # 近战伤害
@export var attack_cooldown: float = 0.4    # 攻击冷却
@export var attack_duration: float = 0.71  # 攻击判定生效时间

var _attack_cd_timer: float = 0.0           # 冷却计时器
var _attack_active_time: float = 0.0        # 当前攻击生效剩余时间
var _attack_active: bool = false            # 攻击 hitbox 是否生效
var is_dead: bool = false

# 输入缓存

var _attack_pressed: bool = false

# 朝向（用于决定攻击方向 & AttackArea 位置）
var _facing_dir: int = -1   # 1 = 向右, -1 = 向左
var _attack_offset_x:float
# --------------------
# 节点引用 / Nodes
# --------------------

@onready var attack_area: Area2D = $AttackArea
@onready var pickup_area: Area2D = $PickupArea
@onready var sfx_player: AudioStreamPlayer2D = $SFXPlayer

# 动画名常量
const ANIM_IDLE   := "idle"
const ANIM_RUN    := "run"
const ANIM_ATTACK := "attack"

# 音效（可选）
@export var sfx_attack: AudioStream
@export var sfx_pickup: AudioStream
@export var sfx_death: AudioStream

var player : Node2D



func _ready() -> void:
	player = get_node("/root/Game/player")
	health = max_health
	add_to_group("player")

	if anim:
		anim.play(ANIM_IDLE)
	
	if attack_area:
		_attack_offset_x = attack_area.position.x
	else:
		_attack_offset_x = 0.0


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	_read_input()
	_update_attack_timers(delta)
	_update_state_machine(delta)
	_apply_movement(delta)
	_update_animation()


# --------------------
# 输入读取 / Input handling
# --------------------
func _read_input() -> void:
	var dir := Vector2.ZERO
	if Input.is_action_pressed("left"):
		dir.x -= 1.0
	if Input.is_action_pressed("right"):
		dir.x += 1.0
	if Input.is_action_pressed("up"):
		dir.y -= 1.0
	if Input.is_action_pressed("down"):
		dir.y += 1.0

	if dir != Vector2.ZERO:
		dir = dir.normalized()

	_move_input = dir
	_attack_pressed = Input.is_action_just_pressed("attack")

	# 更新朝向（只根据水平输入）
	if _move_input.x < 0:
		_facing_dir = 1
	elif _move_input.x > 0:
		_facing_dir = -1

	# 根据朝向翻转角色 & AttackArea
	if anim:
		anim.flip_h = (_facing_dir == -1)
	if attack_area:
		attack_area.position.x = abs(attack_area.position.x) * _facing_dir


# --------------------
# 攻击计时 / Attack timers
# --------------------
func _update_attack_timers(delta: float) -> void:
	if _attack_cd_timer > 0.0:
		_attack_cd_timer -= delta

	if _attack_active:
		_attack_active_time -= delta
		if _attack_active_time <= 0.0:
			_attack_active = false


# --------------------
# 状态机更新 / State machine update
# --------------------
func _update_state_machine(_delta: float) -> void:
	match state:
		STATE_IDLE:
			if _attack_pressed and _attack_cd_timer <= 0.0:
				state = STATE_ATTACK
				_start_attack()
			elif _move_input != Vector2.ZERO:
				# idle → run
				state = STATE_RUN
			# idle 状态不直接设置速度，交给 _apply_movement

		STATE_RUN:
			if _attack_pressed and _attack_cd_timer <= 0.0:
				state = STATE_ATTACK
				_start_attack()
			elif _move_input == Vector2.ZERO:
				run_to_idle()
			# 跑步中正常继续移动

		STATE_ATTACK:
			# 攻击期间不允许状态由输入直接改变
			# 当攻击完全结束（没有攻击生效且冷却结束）再退回 idle / run
			if not _attack_active and _attack_cd_timer <= 0.0:
				# 如果此时还有移动输入 → 回到 run，否则 idle
				if _move_input != Vector2.ZERO:
					state = STATE_RUN
				else:
					state = STATE_IDLE


# --------------------
# 三个关键状态切换函数 / Transition functions
# --------------------

# 1) run → idle：松开方向键、速度归零、播放 idle 动画
func run_to_idle() -> void:
	state = STATE_IDLE
	velocity = Vector2.ZERO


# 2) idle → attack：静止时进行攻击
func idle_to_attack() -> void:
	state = STATE_ATTACK
	_start_attack()


# 3) move → attack：跑步中切入攻击（可以设计成滑步攻击）
func move_to_attack() -> void:
	state = STATE_ATTACK
	_start_attack()
	# 这里可以选择额外保留一点移动惯性，例如：
	# velocity = _move_input * move_speed * 0.5
	# 也可以完全停下，只由攻击动作表现


# 共用的攻击开始逻辑
func _start_attack() -> void:
	_attack_cd_timer = attack_cooldown
	_attack_active = true
	_attack_active_time = attack_duration
	
	if anim:
		anim.play("attack")

	_play_sfx(sfx_attack)
	
func _handle_attack() -> void:
	if Input.is_action_just_pressed("attack") and _attack_cd_timer <= 0.0:
		state = STATE_ATTACK
		_start_attack()


# --------------------
# 移动应用 / Movement application
# --------------------
func _apply_movement(_delta: float) -> void:
	if state == STATE_ATTACK:
		# 攻击期间是否允许轻微移动？
		# 如果你想攻击时完全站定，就这样：
		velocity = Vector2.ZERO
	else:
		velocity = _move_input * move_speed

	move_and_slide()


# --------------------
# 动画逻辑 / Animation logic
# --------------------
func _update_animation() -> void:
	if anim == null:
		return

	if is_dead:
		if anim.sprite_frames and anim.sprite_frames.has_animation("death"):
			if anim.animation != "death":
				anim.play("death")
		return
	
	match state:	
		STATE_IDLE:
			if anim.sprite_frames and anim.sprite_frames.has_animation("idle"):
				if anim.animation != "idle":
					anim.play("idle")
		STATE_RUN:
			if anim.sprite_frames and anim.sprite_frames.has_animation("run"):
				if anim.animation != "run":
					anim.play("run")
		
		STATE_ATTACK:
			pass


# --------------------
# AttackArea 命中回调 / Melee hitbox
# --------------------
func _on_AttackArea_body_entered(body: Node) -> void:
	if not _attack_active:
		return
	if body == null:
		return

	if body.has_method("take_damage"):
		body.take_damage(attack_damage)


# --------------------
# 自动拾取掉落物 / Auto pickup (如果你在用)
# --------------------
func _on_PickupArea_body_entered(body: Node) -> void:
	if body == null:
		return
	if body.is_in_group("pickup_item"):
		_play_sfx(sfx_pickup)
		if body.has_method("on_picked_by_player"):
			body.on_picked_by_player(self)
		else:
			body.queue_free()


# --------------------
# 受伤 & 死亡（预留） / Damage & death
# --------------------
func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		_die()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_play_sfx(sfx_death)
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("death"):
		anim.play("death")
	# TODO: 通知 GameManager 玩家死亡


# --------------------
# 播放音效工具函数 / SFX helper
# --------------------
func _play_sfx(stream: AudioStream) -> void:
	if sfx_player == null or stream == null:
		return
	sfx_player.stream = stream
	sfx_player.play()


func _on_AnimatedSprite2D_animation_finished() -> void:
	if anim.animation == "attack":
		if _move_input != Vector2.ZERO:
			state = STATE_RUN
		else:
			state = STATE_IDLE # Replace with function body.
			
			
			
			

@onready var health_label: Label = $CanvasLayer/HealthLabel  # 获取 UI 中的血量标签
@onready var speed_label: Label = $CanvasLayer/SpeedLabel    # 获取 UI 中的速度标签
@onready var attack_label: Label = $CanvasLayer/AttackLabel  # 获取 UI 中的攻击力标签

  # 最大血量
# 更新 UI 中的血量、速度和攻击力文本
func _update_ui():
	health_label.text = "Health: " + str(health) + "/" + str(max_health)
	speed_label.text = "Speed: " + str(move_speed)
	attack_label.text = "Attack: " + str(attack_damage)


# 每帧调用的函数
func _process(delta: float) -> void:
	# 更新 UI
	_update_ui()


#func _has_variable(variable: string) -> bool:
# 其他玩家的逻辑代码（如移动、攻击等）...

func _process_1(delte):
	if player != null:
		var direction = (player.position -position).normalized()
		velocity = direction * move_speed
		move_and_slide()
