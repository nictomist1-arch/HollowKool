extends Enemy

enum BossPhase {PHASE_1, PHASE_2, PHASE_3}

@export var jump_force: float = -380.0
@export var dash_speed: float = 380.0
@export var gravity: float = 900.0

var phase: BossPhase = BossPhase.PHASE_1
var action_cd: float = 1.2
var current_action_time: float = 0.0
var dashing: bool = false

func _ready() -> void:
	max_hp = 30
	move_speed = 72.0
	contact_damage = 1
	chase_range = 9999.0
	super._ready()

func _do_ai(delta: float) -> void:
	if player == null:
		return
	_update_phase()
	action_cd -= delta
	velocity.y += gravity * delta

	if dashing:
		current_action_time -= delta
		if current_action_time <= 0.0:
			dashing = false
			velocity.x = 0.0
	else:
		if action_cd <= 0.0:
			_choose_action()
		else:
			var dir := 1 if player.global_position.x > global_position.x else -1
			velocity.x = dir * move_speed

	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		if collision.get_collider().is_in_group("player"):
			collision.get_collider().take_damage(contact_damage, Vector2(signf(velocity.x) * 180, -120))

func _choose_action() -> void:
	action_cd = 1.4
	var to_player := 1 if player.global_position.x > global_position.x else -1
	var roll := randf()
	if roll < 0.45:
		# Dash attack
		dashing = true
		current_action_time = 0.35 if phase == BossPhase.PHASE_1 else 0.45
		velocity.x = to_player * dash_speed * (1.0 + phase * 0.25)
	elif roll < 0.9:
		# Jump slam
		velocity.y = jump_force
		velocity.x = to_player * 120
	else:
		# Short pause fake-out
		velocity.x = 0

func _update_phase() -> void:
	var hp_ratio := float(hp) / float(max_hp)
	if hp_ratio <= 0.2:
		phase = BossPhase.PHASE_3
	elif hp_ratio <= 0.5:
		phase = BossPhase.PHASE_2
	else:
		phase = BossPhase.PHASE_1

func _die() -> void:
	Globals.boss_is_defeated = true
	Globals.boss_defeated.emit()
	super._die()
