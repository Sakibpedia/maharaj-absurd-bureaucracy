extends Control
## Decree select for Maharaj: Absurd Bureaucracy.

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.08, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := Label.new()
	title.text = "MAHARAJ: ABSURD BUREAUCRACY"
	title.position = Vector2(60, 40)
	title.size = Vector2(1100, 66)
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(0.96, 0.80, 0.42))
	add_child(title)
	var sub := Label.new()
	sub.text = "Absurd bureaucracy - 15 decrees - 200 citizens - 90% tax"
	sub.position = Vector2(62, 106)
	sub.size = Vector2(900, 36)
	sub.add_theme_font_size_override("font_size", 21)
	sub.add_theme_color_override("font_color", Color(0.70, 0.90, 0.84))
	add_child(sub)
	var info := Label.new()
	info.text = "Coins %d - Reputation %d - Rank: %s - Laws %d" % [
		Game.coins, Game.popularity, Game.rank(), Game.laws.size()]
	info.position = Vector2(62, 150)
	info.size = Vector2(1000, 34)
	info.add_theme_font_size_override("font_size", 18)
	add_child(info)
	for i in Game.DECREE_COUNT:
		var idx := i + 1
		var b := Button.new()
		b.position = Vector2(62 + (i % 5) * 230, 215 + (i / 5) * 118)
		b.size = Vector2(214, 96)
		var locked: bool = idx > Game.unlocked
		var done: bool = Game.records.has(str(idx))
		var mark := "[LOCKED]" if locked else ("[DONE]" if done else "[OPEN]")
		b.text = "%02d  %s\n%s" % [idx, str(Game.NAMES_EN[i]), mark]
		b.disabled = locked
		b.add_theme_font_size_override("font_size", 17)
		if not locked:
			b.pressed.connect(_start.bind(idx))
		add_child(b)
	var help := Label.new()
	help.text = "WASD move - E interact / advance objective - Q rotate camera - Goal: complete each decree by interacting with highlighted people and objects"
	help.position = Vector2(62, 600)
	help.size = Vector2(1100, 36)
	help.add_theme_font_size_override("font_size", 18)
	add_child(help)
	var credit := Label.new()
	credit.text = "Made by S M Nazmuz Sakib"
	credit.position = Vector2(62, 682)
	credit.add_theme_font_size_override("font_size", 15)
	add_child(credit)


func _start(idx: int) -> void:
	Game.decree = idx
	Sfx.play("ui")
	get_tree().change_scene_to_file("res://scenes/Kingdom.tscn")
