extends Button

class_name UnitButton

signal unit_selected(unit : PackedScene, sprite : SpriteFrames)

@export var unit_scene : PackedScene
@export var sprite : SpriteFrames

func _on_pressed() -> void:
	unit_selected.emit(unit_scene, sprite)
