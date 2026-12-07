extends Node3D

@export var camera: SceneCamera
@export var particle_scene: PackedScene

func _ready() -> void:
	camera.mouse_click.connect(_on_mouse_click)
	
func _on_mouse_click(pos: Vector3) -> void:
	var emitter := particle_scene.instantiate() as Node3D
	get_tree().current_scene.add_child(emitter)
	emitter.global_position = pos
