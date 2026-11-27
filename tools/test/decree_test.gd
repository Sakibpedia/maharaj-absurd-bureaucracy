extends Node
## Plays one decree through the real interaction hook (DECREE=1..15).
var world
var t := 0.0
var idx := 1
var reported := false
var fails := 0

func _ready() -> void:
	var env := OS.get_environment("DECREE")
	idx = int(env) if env != "" else 1
	Game.decree = idx
	world = (load("res://scenes/Kingdom.tscn") as PackedScene).instantiate()
	add_child(world)

func _ck(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("[DECREE] FAIL D%d %s" % [idx, what])

func _process(delta: float) -> void:
	t += delta
	if t > 60.0:
		print("[DECREE] FAIL D%d timeout" % idx)
		get_tree().quit(1)
	if reported or t < 2.0 or not world.running: return
	reported = true
	_ck(world.interactables.size() >= 25, "world built")
	for oi in world.objectives.size():
		var o: Dictionary = world.objectives[oi]
		var tag := str(o.get("target", ""))
		var count := int(o.get("count", 1))
		for i in count:
			if not world.force_action(tag):
				_ck(false, "missing target %s" % tag)
	_ck(world.obj_index >= world.objectives.size(), "all objectives done")
	_ck(bool(Game.last_result.get("success", false)), "decree successful")
	if fails == 0:
		print("[DECREE] PASS D%d - %d objectives, %d interactables" % [
			idx, world.objectives.size(), world.interactables.size()])
		get_tree().quit(0)
	else:
		get_tree().quit(1)
