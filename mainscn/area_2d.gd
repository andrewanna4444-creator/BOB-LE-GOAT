extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Bob":
		var cam = get_tree().get_first_node_in_group("camera")
		if cam == null:
			return

		var shape = $CollisionShape2D
		var half = shape.shape.size / 2
		var pos = global_position

		cam.limit_left   = int(pos.x - half.x)
		cam.limit_top    = int(pos.y - half.y)
		cam.limit_right  = int(pos.x + half.x)
		cam.limit_bottom = int(pos.y + half.y)
