extends CanvasLayer
## Court HUD: current absurd decree, objectives and interaction prompt.

var kingdom = null
var root: Control
var lbl_title: Label
var lbl_obj: Label
var lbl_stats: Label
var lbl_prompt: Label
var panel: Panel
var lbl_panel: Label


func _ready() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var scrim := ColorRect.new()
	scrim.color = Color(0.02, 0.04, 0.04, 0.60)
	scrim.position = Vector2(0, 0)
	scrim.size = Vector2(1280, 120)
	root.add_child(scrim)
	lbl_title = _label(Vector2(24, 16), Vector2(900, 38), 26, Color(0.97, 0.84, 0.50))
	lbl_obj = _label(Vector2(24, 56), Vector2(900, 34), 19, Color(0.72, 0.92, 0.86))
	lbl_stats = _label(Vector2(24, 662), Vector2(1000, 40), 18, Color(0.94, 0.94, 0.90))
	lbl_prompt = _label(Vector2(24, 590), Vector2(1050, 42), 20, Color(1.0, 0.86, 0.48))
	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -300
	panel.offset_top = -180
	panel.offset_right = 300
	panel.offset_bottom = 180
	panel.visible = false
	root.add_child(panel)
	lbl_panel = Label.new()
	lbl_panel.position = Vector2(24, 20)
	lbl_panel.size = Vector2(552, 320)
	panel.add_child(lbl_panel)
	var credit := _label(Vector2(940, 692), Vector2(320, 22), 13, Color(0.60, 0.68, 0.66))
	credit.text = "Made by S M Nazmuz Sakib"
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _label(pos: Vector2, size: Vector2, fs: int, col: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	root.add_child(l)
	return l


func refresh() -> void:
	if kingdom == null: return
	var o: Dictionary = kingdom.current_objective()
	var done: int = int(kingdom.progress.get(str(kingdom.obj_index), 0))
	lbl_title.text = "মহারাজ: অ্যাবসার্ড ব্যুরোক্রেসি  •  ডিক্রি %d/15 — %s" % [
		int(kingdom.data.get("index", 1)), str(kingdom.data.get("name", ""))]
	lbl_obj.text = "লক্ষ্য %d/%d: %s  (%d/%d)" % [
		kingdom.obj_index + 1, kingdom.objectives.size(), str(o.get("text", "")),
		done, int(o.get("count", 1))]
	lbl_stats.text = "৳ %d  •  সুনাম %d  •  আইন %d  •  স্কোর %d  •  %s  |  WASD চলুন  E ইন্টারঅ্যাক্ট  Q ক্যামেরা" % [
		Game.coins, Game.popularity, Game.laws.size(), kingdom.score, Game.rank()]


func set_prompt(text: String) -> void:
	lbl_prompt.text = text


func notify(text: String) -> void:
	lbl_prompt.text = text


func show_summary(success: bool, score: int) -> void:
	panel.visible = true
	lbl_panel.text = ("ডিক্রি সফল!" if success else "ডিক্রি ব্যর্থ") + "\n\n"
	lbl_panel.text += "স্কোর %d  •  মোট ৳%d\n" % [score, Game.coins]
	lbl_panel.text += "পদমর্যাদা: %s\n\n" % Game.rank()
	lbl_panel.text += "[N] পরবর্তী ডিক্রি   [R] আবার   [M] মেনু"
