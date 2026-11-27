extends Node
## Verifies Blender GLB models and the 3D world instantiate.
var world
var t := 0.0
var reported := false

func _ready() -> void:
	Game.decree = 1
	world = (load("res://scenes/Kingdom.tscn") as PackedScene).instantiate()
	add_child(world)

func _process(delta: float) -> void:
	t += delta
	if reported or t < 2.0: return
	reported = true
	var n: int = world.interactables.size()
	var objs: int = world.objectives.size()
	var ok: bool = n >= 25 and objs >= 2 and world.player != null and world.cam != null
	print("[CITY3D] interactables=%d objectives=%d ok=%s" % [n, objs, ok])
	print("[CITY3D] %s" % ("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)
