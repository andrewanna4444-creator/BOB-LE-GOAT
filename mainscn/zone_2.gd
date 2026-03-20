extends Area2D

@export var camera_path : NodePath  # glisse la Camera2D ici dans l'inspecteur

@onready var camera = get_node(camera_path)
@onready var shape = $CollisionShape2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Bob":
		var rect = shape.shape.get_rect()
		var pos = global_position

		# Limite la caméra aux bords de la zone
		camera.limit_left   = int(pos.x + rect.position.x)
		camera.limit_top    = int(pos.y + rect.position.y)
		camera.limit_right  = int(pos.x + rect.position.x + rect.size.x)
		camera.limit_bottom = int(pos.y + rect.position.y + rect.size.y)
