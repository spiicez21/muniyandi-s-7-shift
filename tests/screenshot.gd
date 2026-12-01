extends Node
## Opens the service scene, waits for customers, saves user://screenshot.png, quits.
## Run (windowed, not headless): godot --path . res://tests/screenshot.tscn

const WAIT: float = 9.0


func _ready() -> void:
	get_parent().remove_child.call_deferred(self)
	get_tree().root.add_child.call_deferred(self)
	var scene: String = OS.get_environment("SHOT_SCENE")
	get_tree().change_scene_to_file.call_deferred(scene if scene != "" else "res://scenes/service.tscn")
	await get_tree().create_timer(WAIT).timeout
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("user://screenshot.png")
	print("saved ", ProjectSettings.globalize_path("user://screenshot.png"))
	get_tree().quit()
