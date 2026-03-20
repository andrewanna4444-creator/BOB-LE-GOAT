extends CharacterBody2D
const VITESSE_MIN = 300.0
const VITESSE_MAX = 400.0
const TEMPS_SPRINT = 2.0
const GRAVITE    = 980.0
const FORCE_SAUT = -400.0
const FORCE_WALL_JUMP_Y = -400.0
const FORCE_WALL_JUMP_X = 350.0
const COYOTE_TIME = 0.12
const FRICTION = 1800.0
const FORCE_GRAPPIN = 500.0
const FORCE_REBOND = -500.0
const PORTEE_GRAPPIN = 80.0

@onready var sprite = $AnimatedSprite2D
@onready var rayon = $RayCast2D
@onready var ligne_grappin = $Line2D

var anim_courante = ""
var wall_jump_timer = 0.0
var wall_jump_dir = 0
var coyote_timer = 0.0
var sprint_timer = 0.0
var grappin_actif = false
var grappin_dir = 0

func _ready():
	rayon.enabled = true
	rayon.target_position = Vector2(PORTEE_GRAPPIN, 0)
	ligne_grappin.visible = false

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVITE * delta

	if is_on_floor():
		coyote_timer = COYOTE_TIME
		grappin_actif = false
	else:
		coyote_timer -= delta

	if wall_jump_timer > 0:
		wall_jump_timer -= delta

	# Grappin
	if Input.is_action_just_pressed("grappin") and not grappin_actif:
		var dir_sprite = -1 if sprite.flip_h else 1
		rayon.target_position = Vector2(PORTEE_GRAPPIN * dir_sprite, 0)
		rayon.force_raycast_update()
		if rayon.is_colliding():
			grappin_actif = true
			grappin_dir = dir_sprite

	if grappin_actif:
		if rayon.is_colliding():
			ligne_grappin.visible = true
			ligne_grappin.clear_points()
			ligne_grappin.add_point(Vector2.ZERO)
			ligne_grappin.add_point(to_local(rayon.get_collision_point()))
		velocity.x = grappin_dir * FORCE_GRAPPIN
		velocity.y = move_toward(velocity.y, 0, 600 * delta)
		if is_on_wall():
			velocity.x = -grappin_dir * FORCE_WALL_JUMP_X
			velocity.y = FORCE_REBOND
			grappin_actif = false
			ligne_grappin.visible = false
	else:
		ligne_grappin.visible = false

	# Saut
	if Input.is_action_just_pressed("up"):
		if coyote_timer > 0:
			velocity.y = FORCE_SAUT
			coyote_timer = 0
		elif is_on_wall():
			velocity.x = 0
			velocity.y = FORCE_WALL_JUMP_Y
			velocity.x = get_wall_normal().x * FORCE_WALL_JUMP_X
			wall_jump_timer = 0.4
			wall_jump_dir = get_wall_normal().x

	if Input.is_action_just_released("up"):
		if velocity.y < 0:
			velocity.y *= 0.4

	# Mouvement horizontal
	var dir = Input.get_axis("left", "right")

	if wall_jump_timer <= 0 and not grappin_actif:
		if dir != 0:
			sprint_timer = min(sprint_timer + delta, TEMPS_SPRINT)
			var vitesse_courante = lerp(VITESSE_MIN, VITESSE_MAX, sprint_timer / TEMPS_SPRINT)
			velocity.x = dir * vitesse_courante
		else:
			sprint_timer = 0.0
			if is_on_floor():
				velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	# Flip
	if is_on_wall() and not is_on_floor():
		sprite.flip_h = get_wall_normal().x < 0
	elif wall_jump_timer > 0:
		sprite.flip_h = wall_jump_dir < 0
	else:
		if dir > 0:
			sprite.flip_h = false
		elif dir < 0:
			sprite.flip_h = true

	# Animations
	if grappin_actif:
		_jouer("jump")
	elif is_on_wall() and not is_on_floor():
		_jouer("wall_jump")
	elif wall_jump_timer > 0:
		_jouer("walljump")
	elif not is_on_floor():
		if velocity.y < 0:
			_jouer("jump")
		else:
			_jouer("fall")
	elif dir != 0:
		_jouer("run")
	else:
		anim_courante = ""
		sprite.play("default")

	if position.y > 400:
		get_tree().reload_current_scene()

	move_and_slide()

func _jouer(nom):
	if anim_courante != nom:
		anim_courante = nom
		sprite.play(nom)
