extends Node3D
## 3D kingdom built from Blender GLB models. Walk as the Maharaj, E to interact.

var data: Dictionary = {}
var player: CharacterBody3D = null
var cam: Camera3D = null
var hud = null
var interactables: Array = []   # {node, tag, label}
var objectives: Array = []
var obj_index: int = 0
var progress: Dictionary = {}
var running: bool = false
var ended: bool = false
var score: int = 0
var prompt: String = ""
var _hint: float = 0.0
var cam_yaw: float = 0.0


func _ready() -> void:
	data = Game.decree_data(Game.decree)
	objectives = (data.get("objectives", []) as Array).duplicate(true)
	_build_world()
	_build_player()
	hud = load("res://scripts/ui/CourtHUD.gd").new()
	hud.kingdom = self
	add_child(hud)
	running = true
	hud.notify("Decree: %s - Follow the highlighted objective and press E" % str(data.get("name", "")))


func _model(name: String, pos: Vector3, scale: float = 1.0) -> Node3D:
	var packed: PackedScene = load("res://assets/models/%s.glb" % name)
	var inst: Node3D = packed.instantiate() as Node3D
	add_child(inst)
	inst.position = pos
	inst.scale = Vector3(scale, scale, scale)
	return inst


func _add_interactable(name: String, tag: String, label: String, pos: Vector3, scale: float = 1.0) -> void:
	var node := _model(name, pos, scale)
	interactables.append({"node": node, "tag": tag, "label": label})


func _build_world() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 90)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.18, 0.22, 0.17)
	ground.material_override = gm
	add_child(ground)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.10, 0.16, 0.18)
	e.ambient_light_color = Color(0.55, 0.60, 0.60)
	e.ambient_light_energy = 0.7
	env.environment = e
	add_child(env)

	_model("palace", Vector3(0, 0, -16), 1.6)
	_add_interactable("desk", "desk", "Constitution desk", Vector3(-8, 0, -7))
	_add_interactable("flag", "flag", "Royal flag", Vector3(8, 0, -7))
	_add_interactable("highway", "highway", "New highway", Vector3(0, 0, 10), 1.4)
	_add_interactable("arrow", "arrow", "Flying arrow", Vector3(12, 0, 4), 2.0)
	for i in 8:
		var x: float = -18.0 + float(i % 4) * 12.0
		var z: float = -2.0 + float(i / 4) * 14.0
		_model("house", Vector3(x, 0, z), 1.2)
	for i in 10:
		var p := Vector3(-20.0 + float(i % 5) * 10.0, 0, -4.0 + float(i / 5) * 16.0)
		_add_interactable("citizen", "citizen", "Citizen", p, 1.0)
	for i in 3:
		var p := Vector3(-12.0 + float(i) * 10.0, 0, 2.0)
		_add_interactable("tax_collector", "tax_collector", "Tax collector", p, 1.0)
	_add_interactable("comedian", "comedian", "Comedian", Vector3(-6, 0, 12))
	_add_interactable("bhabhi", "bhabhi", "Bhabhi", Vector3(6, 0, 12))
	_add_interactable("king", "advisor", "Advisor", Vector3(-4, 0, -14))
	_add_interactable("king", "enemy_king", "Enemy king", Vector3(18, 0, -12))
	_add_interactable("king", "archer", "Archer", Vector3(14, 0, 6))
	_add_interactable("desk", "palace", "Royal audit", Vector3(0, 0, -12))
	for i in 6:
		var p := Vector3(-10.0 + float(i) * 4.0, 0, 6.0)
		_add_interactable("flag", "coin", "Coin", p, 0.5)


func _build_player() -> void:
	player = CharacterBody3D.new()
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	shape.shape = cap
	player.add_child(shape)
	var king_model: Node3D = (load("res://assets/models/king.glb") as PackedScene).instantiate()
	player.add_child(king_model)
	player.position = Vector3(0, 1, 0)
	add_child(player)
	cam = Camera3D.new()
	cam.position = Vector3(0, 4.0, 8.0)
	cam.rotation_degrees = Vector3(-18, 0, 0)
	player.add_child(cam)
	cam.make_current()


func current_objective() -> Dictionary:
	if obj_index >= objectives.size(): return {}
	return objectives[obj_index] as Dictionary


func target_tag() -> String:
	return str(current_objective().get("target", ""))


func _process(delta: float) -> void:
	if not running or ended: return
	_hint = maxf(0.0, _hint - delta)
	_move_player(delta)
	_update_prompt()
	if Input.is_key_pressed(KEY_E) and _hint <= 0.0 and prompt != "":
		_hint = 0.3
		_interact()
	if hud != null: hud.refresh()


func _move_player(delta: float) -> void:
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): dir.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): dir.z += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): dir.x += 1.0
	if Input.is_key_pressed(KEY_Q): cam_yaw -= 1.5 * delta
	if dir.length_squared() > 0.0:
		dir = dir.normalized().rotated(Vector3.UP, cam_yaw)
		player.velocity = dir * 8.0
		player.look_at(player.position + dir, Vector3.UP)
	else:
		player.velocity = Vector3.ZERO
	player.move_and_slide()


func _nearest() -> Dictionary:
	var best: Dictionary = {}
	var bd := 4.0
	for it in interactables:
		var d: float = (it["node"] as Node3D).position.distance_to(player.position)
		if d < bd:
			bd = d
			best = it
	return best


func _update_prompt() -> void:
	var it := _nearest()
	if it.is_empty():
		prompt = ""
		hud.set_prompt("")
		return
	prompt = str(it["label"])
	var extra := ""
	if str(it["tag"]) == target_tag():
		extra = "  [E] %s" % str(current_objective().get("text", ""))
	hud.set_prompt(prompt + extra)


func _interact() -> void:
	var it := _nearest()
	if it.is_empty(): return
	var tag := str(it["tag"])
	if tag == target_tag():
		_advance()
	else:
		score += 5
		Game.add_xp(5)
		hud.notify("The Maharaj declares: %s" % prompt)


func _advance() -> void:
	var o := current_objective()
	var key := str(obj_index)
	progress[key] = int(progress.get(key, 0)) + 1
	if int(progress[key]) >= int(o.get("count", 1)):
		obj_index += 1
		score += 150
		Sfx.play("law")
		if obj_index >= objectives.size():
			_finish()
		else:
			hud.notify("Objective complete - next target")


func force_action(tag: String) -> bool:
	for it in interactables:
		if str(it["tag"]) == tag:
			var node: Node3D = it["node"]
			player.position = node.position + Vector3(0, 1, 0)
			_interact()
			return true
	return false


func _finish() -> void:
	ended = true
	running = false
	Game.complete_decree(Game.decree, score)
	Sfx.play("win")
	hud.show_summary(true, score)


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed): return
	var k: int = event.keycode
	if k == KEY_R and (ended or not running):
		get_tree().change_scene_to_file("res://scenes/Kingdom.tscn")
	elif k == KEY_M and ended:
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
	elif k == KEY_N and ended and bool(Game.last_result.get("success", false)):
		get_tree().change_scene_to_file("res://scenes/Kingdom.tscn")
