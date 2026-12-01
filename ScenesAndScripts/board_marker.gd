extends Node3D

@export var cameraAnchor : Marker3D

var selected : bool = false

func _ready() -> void:
	pass
	
func _process(_delta: float) -> void:
	if cameraAnchor:
		rotation = cameraAnchor.rotation
