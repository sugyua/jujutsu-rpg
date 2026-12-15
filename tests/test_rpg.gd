extends SceneTree
const RPG = preload("res://scripts/rpg.gd")
const Saves = preload("res://scripts/save_store.gd")
var failures = 0


func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)


func _initialize() -> void:
	var s: Dictionary = RPG.fresh()
	check(RPG.valid(s), "fresh state")
	RPG.grant_xp(s, RPG.xp_needed(1))
	check(s.level == 2 and s.points == 3 and s.skill_points == 1, "level rewards")
	check(RPG.allocate(s, "forca") and s.points == 2, "allocate")
	s.gold = 20
	check(RPG.buy(s, "hp") and s.gold == 5, "purchase")
	s.hp = 10
	check(RPG.consume(s, "hp") and s.hp == 70, "potion")
	s.bag.append({"tier": 2, "power": 9})
	check(RPG.equip(s, 0) and s.equipped.power == 9, "equip")
	var rng = RandomNumberGenerator.new()
	rng.seed = 123
	for i in range(1000):
		check(RPG.valid_item(RPG.roll_item(rng, 3)), "loot")
	var path = "user://test-v001.json"
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	check(Saves.write_state(s, path), "first save")
	s.gold = 99
	check(Saves.write_state(s, path), "second save")
	check(Saves.load_state(path).get("gold") == 99, "restore latest")
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string("broken")
		f.close()
	check(Saves.load_state(path).get("gold") == 5, "backup restore")
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	print("RPG tests: ", failures, " failures")
	quit(1 if failures > 0 else 0)
