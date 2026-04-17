extends CharacterBody2D

signal damaged(amount: int, hp_left: int)
signal died

enum PlayerState {IDLE, RUN, JUMP, DASH, ATTACK}

@onready var weapon_controller: Node2D = $Weapon
@onready var dash_particles: CPUParticles2D = $DashParticles

const SPEED := 160.0
const JUMP_VELOCITY := -300.0
const GRAVITY := 850.0
const WALL_SLIDE_SPEED := 75.0
const DASH_SPEED := 460.0
const DASH_TIME := 0.15
const DASH_IFRAMES := 0.5
const DASH_COOLDOWN := 1.0
const MAX_JUMPS := 2

var max_hp: int = 5
var hp: int = 5
var max_mana: int = 5
var mana: int = 3

var facing: int = 1
var jumps_left: int = MAX_JUMPS
var current_state: PlayerState = PlayerState.IDLE
var dash_timer: float = 0.0
var dash_cd_timer: float = 0.0
var invincibility_timer: float = 0.0
var attack_timer: float = 0.0
var attack_locked: bool = false

func _ready() -> void:
	Globals.soul_collected.connect(_on_soul_collected)
	weapon_controller.weapon_switched.connect(_on_weapon_switched)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("weapon_1"):
		weapon_controller.switch_weapon(1)
	elif event.is_action_pressed("weapon_2"):
		weapon_controller.switch_weapon(2)
	elif event.is_action_pressed("weapon_3"):
		weapon_controller.switch_weapon(3)

func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_handle_meta_inputs()
	_apply_gravity(delta)
	_handle_movement(delta)
	_handle_combat(delta)
	_update_state()
	move_and_slide()

func _update_timers(delta: float) -> void:
	if dash_cd_timer > 0.0:
		dash_cd_timer -= delta
	if dash_timer > 0.0:
		dash_timer -= delta
		if dash_timer <= 0.0:
			attack_locked = false
	if invincibility_timer > 0.0:
		invincibility_timer -= delta
	if attack_timer > 0.0:
		attack_timer -= delta
		if attack_timer <= 0.0:
			attack_locked = false

func _handle_meta_inputs() -> void:
	if Input.is_action_just_pressed("map_toggle"):
		MapManager.toggle_full_map()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor() and current_state != PlayerState.DASH:
		velocity.y += GRAVITY * delta
	elif is_on_floor():
		jumps_left = MAX_JUMPS

func _handle_movement(_delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	if axis != 0:
		facing = 1 if axis > 0 else -1
		$Body.scale.x = facing

	if current_state == PlayerState.DASH:
		velocity.y = 0
		velocity.x = facing * DASH_SPEED
		return

	if Input.is_action_just_pressed("dash") and dash_cd_timer <= 0.0:
		_start_dash()
		return

	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			jumps_left = MAX_JUMPS - 1
		elif is_on_wall():
			velocity.y = JUMP_VELOCITY
			velocity.x = -facing * SPEED
			jumps_left = MAX_JUMPS - 1
		elif jumps_left > 0:
			velocity.y = JUMP_VELOCITY
			jumps_left -= 1

	if is_on_wall() and not is_on_floor() and velocity.y > 0:
		velocity.y = min(velocity.y, WALL_SLIDE_SPEED)

	if not attack_locked:
		velocity.x = axis * SPEED
	else:
		velocity.x *= 0.85

func _handle_combat(_delta: float) -> void:
	if Input.is_action_just_pressed("attack") and not attack_locked:
		var did_attack := weapon_controller.attack(self, facing, global_position)
		if did_attack:
			current_state = PlayerState.ATTACK
			attack_locked = true
			attack_timer = 0.16

func _start_dash() -> void:
	current_state = PlayerState.DASH
	dash_timer = DASH_TIME
	dash_cd_timer = DASH_COOLDOWN
	invincibility_timer = DASH_IFRAMES
	attack_locked = true
	dash_particles.emitting = true

func _update_state() -> void:
	if current_state == PlayerState.DASH and dash_timer > 0.0:
		return
	if current_state == PlayerState.ATTACK and attack_timer > 0.0:
		return
	if not is_on_floor():
		current_state = PlayerState.JUMP
	elif absf(velocity.x) > 10.0:
		current_state = PlayerState.RUN
	else:
		current_state = PlayerState.IDLE

func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if invincibility_timer > 0.0:
		return
	hp -= amount
	velocity += knockback
	damaged.emit(amount, hp)
	Globals.player_damaged.emit(amount, hp)
	if hp <= 0:
		died.emit()
		Globals.player_died.emit()
		_respawn()

func _respawn() -> void:
	hp = max_hp
	mana = min(max_mana, mana)
	global_position = Vector2(120, 350)

func _on_soul_collected(amount: int) -> void:
	mana = clampi(mana + amount, 0, max_mana)

func _on_weapon_switched(_weapon_id: int) -> void:
	pass
