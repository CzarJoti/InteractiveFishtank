extends Node3D

@export var sub_viewport: SubViewport

@export var lights: Array[Light3D]

@onready var _texture: Texture2D = ImageTexture.new() 

var time_per_frame: float = 0.06
var elapsed: float = 0.0

func _ready() -> void:
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for light in lights:
		light.light_projector = _texture

func _process(delta: float) -> void:
		elapsed += delta
		if elapsed >= time_per_frame:
			_texture.set_image(sub_viewport.get_texture().get_image())
			elapsed = 0.0
