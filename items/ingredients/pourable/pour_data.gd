class_name PourData
extends Resource


@export var surface_tension: float = 5
@export_range(1, 2, 0.01) var viscosity: float =  2.0
@export var scale_multiplier: float = 1.0
@export var is_powder: bool = false

@export_category("Visual")
@export var color := Color(0, 0.5, 1, 0.5)
@export var top_texture: Texture2D = null
@export var texture_scale := 1.0
@export var texture_offset := Vector2.ZERO
