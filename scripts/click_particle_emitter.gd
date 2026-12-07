extends GPUParticles3D

func _ready() -> void:
	one_shot = true
	explosiveness = 1.0
	emitting = true
	finished.connect(queue_free)
