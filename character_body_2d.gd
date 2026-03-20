extends CharacterBody2D

const VITESSE = 200.0
var direction = Vector2.RIGHT

func _ready():
	velocity = direction * VITESSE
	$Area2D.body_entered.connect(_on_body_entered)

func _physics_process(delta):
	move_and_slide()

func _on_body_entered(body):
	if body.name == "Bob":
		body._on_projectile_touche(self)
