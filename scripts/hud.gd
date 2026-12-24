extends CanvasLayer

@export var player_path: NodePath
@onready var speed_label: Label = $SpeedLabel
var player: CharacterBody3D

func _ready() -> void:
	if player_path != NodePath():
		player = get_node(player_path)

func _process(_delta: float) -> void:
	if player:
		var h_speed := Vector2(player.velocity.x, player.velocity.z).length()
		speed_label.text = "SPEED: %.1f" % h_speed
