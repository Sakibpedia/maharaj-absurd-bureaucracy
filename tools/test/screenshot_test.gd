extends Node
## Real 3D gameplay frames: menu|kingdom|summary
var mode := "menu"
var scene_node = null

func _ready() -> void:
	mode = OS.get_environment("SHOT_MODE")
	if mode == "": mode = "menu"
	call_deferred("_setup")
	await get_tree().create_timer(3.0).timeout
	if mode == "summary" and scene_node != null:
		scene_node._finish()
	await get_tree().create_timer(0.8).timeout
	_capture()

func _setup() -> void:
	if mode == "menu":
		scene_node = (load("res://scenes/MainMenu.tscn") as PackedScene).instantiate()
	else:
		Game.decree = 5
		scene_node = (load("res://scenes/Kingdom.tscn") as PackedScene).instantiate()
	add_child(scene_node)

func _capture() -> void:
	var img: Image = get_viewport().get_texture().get_image()
	var path := "res://docs/images/gameplay-%s.png" % mode
	img.save_png(path)
	print("[SHOT] saved %s (%dx%d)" % [path, img.get_width(), img.get_height()])
	get_tree().quit()
