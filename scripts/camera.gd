class_name SceneCamera
extends Camera3D


const RAY_LENGTH: int = 14
@export var dist_offset: float = 0.8

signal mouse_click(pos: Vector3)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var p: Vector2 = event.position
		var ray_origin := project_ray_origin(p) + project_ray_normal(p) * dist_offset
		var ray_end := ray_origin + project_ray_normal(p) * RAY_LENGTH
		
		var space_state := get_world_3d().direct_space_state
		var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
		
		query.collide_with_areas = true
		query.collide_with_bodies = false
		
		var result := space_state.intersect_ray(query)
		
		if result:
			var hit_point: Vector3 = result.position
			var dist := randf()
			var click_pos := ray_origin.lerp(hit_point, dist)
			mouse_click.emit(click_pos)
