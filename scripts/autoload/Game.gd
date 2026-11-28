extends Node
## Global state for Maharaj: Absurd Bureaucracy.

signal state_changed

const DECREE_COUNT := 15
const SAVE_PATH := "user://absurd_bureaucracy.cfg"
const NAMES := [
	"name_country", "count_citizens", "split_religions", "ban_comedians", "write_constitution",
	"tax_ninety", "buy_highway", "hire_collectors", "husband_tax", "stop_inflation",
	"bhabhi_commander", "flying_arrow", "fish_archery", "enemy_king", "final_audit"
]
const NAMES_BN := [
	"নতুন দেশের নাম", "২০০ নাগরিক গণনা", "ধর্ম ভাগ", "কমেডিয়ান নিষিদ্ধ", "সংবিধান লেখা",
	"৯০% কর", "হাইওয়ে কেনা", "কর্মচারী নিয়োগ", "স্বামীর কর", "মুদ্রাস্ফীতি",
	"ভাভি সেনাপতি", "উড়ন্ত তীর", "মাছের চোখে তীর", "শত্রু রাজা", "চূড়ান্ত হিসাব"
]

const NAMES_EN := [
	"Name the new country", "Count 200 citizens", "Split by religion", "Ban stand-up comedians",
	"Write the constitution", "90% tax", "Buy the highway", "Hire tax collectors",
	"Tax the husbands", "Stop inflation", "Bhabhi as commander", "Flying arrow rule",
	"Fish-eye archery", "Enemy king", "Final audit"
]

const TRANS := {
	"দুই নাগরিকের কাছে নতুন দেশের নাম শুনুন": "Ask two citizens to name the new country",
	"মহারাজের উপদেষ্টার সাথে পরামর্শ করুন": "Consult the Maharaj's advisor",
	"নাগরিক গণনা করুন": "Count the citizens",
	"গণনা ফি সংগ্রহ করুন": "Collect the counting fee",
	"দুই ধর্মের নাগরিকের কথা শুনুন": "Listen to citizens of two religions",
	"নতুন পতাকা উত্তোলন করুন": "Raise the new flag",
	"কমেডিয়ানের কৌতুক শুনুন": "Listen to the comedian's joke",
	"কমেডিয়ান নিষিদ্ধ ঘোষণা করুন": "Declare comedians banned",
	"সংবিধানে তিনটি আইন লিখুন": "Write three laws in the constitution",
	"মন্ত্রীর অনুমোদন নিন": "Get the minister's approval",
	"৯০% কর লিখুন": "Write the 90% tax law",
	"কর সংগ্রহ করুন": "Collect taxes",
	"হাইওয়ে কেনুন": "Buy the highway",
	"টোল সংগ্রহ করুন": "Collect tolls",
	"দুই কর সংগ্রাহক নিয়োগ করুন": "Hire two tax collectors",
	"কর্মচারীদের দায়িত্ব লিখুন": "Write the staff duties",
	"স্বামীদের কাছ থেকে কর আদায় করুন": "Collect tax from the husbands",
	"সংগৃহীত কর তুলুন": "Pick up the collected tax",
	"দাম বৃদ্ধির অভিযোগ শুনুন": "Hear complaints about rising prices",
	"মুদ্রাস্ফীতি নিয়ন্ত্রণ আইন লিখুন": "Write an inflation control law",
	"ভাভিকে সেনাপতি বানান": "Appoint Bhabhi as commander",
	"সেনা পতাকা উত্তোলন করুন": "Raise the army flag",
	"তীরন্দাজের কাছ থেকে উপদেশ নিন": "Get advice from the archer",
	"উড়ন্ত তীর না তোলার আইন ঘোষণা করুন": "Declare the 'never pick up a flying arrow' law",
	"মাছের চোখে তীর চালনা করুন": "Shoot arrows at the fish's eye",
	"শত্রু রাজার প্রশ্নের উত্তর দিন": "Answer the enemy king's question",
	"প্রাসাদ রক্ষা করুন": "Defend the palace",
	"চূড়ান্ত হিসাব লিখুন": "Write the final audit",
	"রাজকোষ গণনা করুন": "Count the royal treasury",
	"রাজ্য উদ্ঘাটন করুন": "Inaugurate the kingdom",
}


func en(text: String) -> String:
	return str(TRANS.get(text, text))

var decree: int = 1
var unlocked: int = 1
var coins: int = 500
var popularity: int = 50
var laws: Array = []
var records: Dictionary = {}
var settings: Dictionary = {"sfx": true}
var last_result: Dictionary = {}


func _ready() -> void:
	load_game()


func decree_data(idx: int) -> Dictionary:
	var i: int = clampi(idx, 1, DECREE_COUNT) - 1
	var objs: Array = []
	var add := func(t: String, target: String, n: int, text: String) -> void:
		objs.append({"type": t, "target": target, "count": n, "progress": 0, "text": en(text)})
	match i:
		0:
			add.call("talk", "citizen", 2, "দুই নাগরিকের কাছে নতুন দেশের নাম শুনুন")
			add.call("talk", "advisor", 1, "মহারাজের উপদেষ্টার সাথে পরামর্শ করুন")
		1:
			add.call("talk", "citizen", 3, "নাগরিক গণনা করুন")
			add.call("collect", "coin", 2, "গণনা ফি সংগ্রহ করুন")
		2:
			add.call("talk", "citizen", 2, "দুই ধর্মের নাগরিকের কথা শুনুন")
			add.call("guard", "flag", 1, "নতুন পতাকা উত্তোলন করুন")
		3:
			add.call("talk", "comedian", 1, "কমেডিয়ানের কৌতুক শুনুন")
			add.call("write", "desk", 1, "কমেডিয়ান নিষিদ্ধ ঘোষণা করুন")
		4:
			add.call("write", "desk", 3, "সংবিধানে তিনটি আইন লিখুন")
			add.call("talk", "advisor", 1, "মন্ত্রীর অনুমোদন নিন")
		5:
			add.call("write", "desk", 1, "৯০% কর লিখুন")
			add.call("collect", "coin", 3, "কর সংগ্রহ করুন")
		6:
			add.call("build", "highway", 1, "হাইওয়ে কেনুন")
			add.call("collect", "coin", 2, "টোল সংগ্রহ করুন")
		7:
			add.call("talk", "tax_collector", 2, "দুই কর সংগ্রাহক নিয়োগ করুন")
			add.call("write", "desk", 1, "কর্মচারীদের দায়িত্ব লিখুন")
		8:
			add.call("talk", "tax_collector", 2, "স্বামীদের কাছ থেকে কর আদায় করুন")
			add.call("collect", "coin", 3, "সংগৃহীত কর তুলুন")
		9:
			add.call("talk", "citizen", 2, "দাম বৃদ্ধির অভিযোগ শুনুন")
			add.call("write", "desk", 1, "মুদ্রাস্ফীতি নিয়ন্ত্রণ আইন লিখুন")
		10:
			add.call("talk", "bhabhi", 1, "ভাভিকে সেনাপতি বানান")
			add.call("guard", "flag", 1, "সেনা পতাকা উত্তোলন করুন")
		11:
			add.call("talk", "archer", 1, "তীরন্দাজের কাছ থেকে উপদেশ নিন")
			add.call("guard", "arrow", 1, "উড়ন্ত তীর না তোলার আইন ঘোষণা করুন")
		12:
			add.call("guard", "arrow", 3, "মাছের চোখে তীর চালনা করুন")
		13:
			add.call("talk", "enemy_king", 1, "শত্রু রাজার প্রশ্নের উত্তর দিন")
			add.call("guard", "palace", 1, "প্রাসাদ রক্ষা করুন")
		14:
			add.call("write", "desk", 2, "চূড়ান্ত হিসাব লিখুন")
			add.call("collect", "coin", 3, "রাজকোষ গণনা করুন")
			add.call("guard", "palace", 1, "রাজ্য উদ্ঘাটন করুন")
	return {
		"index": i + 1, "name": NAMES_EN[i], "key": NAMES[i],
		"objectives": objs,
		"reward": 150 + i * 40,
	}


func add_xp(amount: int) -> void:
	coins += amount
	save_game()
	state_changed.emit()


func spend(cost: int) -> bool:
	if coins < cost: return false
	coins -= cost
	save_game()
	state_changed.emit()
	return true


func complete_decree(idx: int, score: int) -> void:
	var d := decree_data(idx)
	coins += int(d.get("reward", 0)) + score
	if idx >= unlocked and idx < DECREE_COUNT:
		unlocked = idx + 1
	decree = clampi(idx + 1, 1, DECREE_COUNT)
	last_result = {"success": true, "score": score}
	records[str(idx)] = {"score": score}
	save_game()
	state_changed.emit()


func fail_decree(reason: String) -> void:
	last_result = {"success": false, "reason": reason}
	state_changed.emit()


func rank() -> String:
	if records.size() >= 12: return "Grand Maharaj"
	if records.size() >= 6: return "Royal Bureaucrat"
	return "New Ruler"


func save_game() -> void:
	var cf := ConfigFile.new()
	cf.set_value("progress", "decree", decree)
	cf.set_value("progress", "unlocked", unlocked)
	cf.set_value("progress", "records", records)
	cf.set_value("kingdom", "coins", coins)
	cf.set_value("kingdom", "popularity", popularity)
	cf.set_value("kingdom", "laws", laws)
	cf.set_value("settings", "values", settings)
	cf.save(SAVE_PATH)


func load_game() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK: return
	decree = clampi(int(cf.get_value("progress", "decree", 1)), 1, DECREE_COUNT)
	unlocked = clampi(int(cf.get_value("progress", "unlocked", 1)), 1, DECREE_COUNT)
	records = cf.get_value("progress", "records", {})
	coins = int(cf.get_value("kingdom", "coins", 500))
	popularity = int(cf.get_value("kingdom", "popularity", 50))
	laws = cf.get_value("kingdom", "laws", [])
	settings = cf.get_value("settings", "values", settings)
