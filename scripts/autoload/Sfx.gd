extends Node
## Tiny procedural sound bank.
const RATE := 22050
var _s: Dictionary = {}

func _ready() -> void:
	_s["ui"] = _tone(660.0, 0.08, 0.3)
	_s["coin"] = _tone(990.0, 0.12, 0.3)
	_s["law"] = _tone(330.0, 0.2, 0.3)
	_s["win"] = _tone(880.0, 0.35, 0.35)

func play(name: String) -> void:
	if not bool(Game.settings.get("sfx", true)): return
	var st: AudioStream = _s.get(name)
	if st == null: return
	var p := AudioStreamPlayer.new()
	p.stream = st
	p.volume_db = -8.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _tone(freq: float, dur: float, amp: float) -> AudioStreamWAV:
	var n := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var env: float = 1.0 - float(i) / float(n)
		var v := sin(TAU * freq * t) * env * amp
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w
