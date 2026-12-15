extends RefCounted
## Independent RPG rules. XP curve inspired by the existing Destinia progression module.
const MAX_LEVEL = 20
const ATTRS = ["forca", "agilidade", "vitalidade", "energia", "controle"]
const ATTR_NAMES = ["Força", "Agilidade", "Vitalidade", "Energia", "Controle"]
const RARITIES = ["Comum", "Incomum", "Raro", "Épico", "Lendário", "Grau especial"]
const WEIGHTS = [5500, 2500, 1200, 600, 180, 20]
const NAMES = [
	"Luvas simples",
	"Luvas reforçadas",
	"Luvas de feiticeiro",
	"Punhos selados",
	"Punhos lendários",
	"Punhos de grau especial"
]


static func fresh() -> Dictionary:
	return {
		"version": 1,
		"level": 1,
		"xp": 0,
		"gold": 0,
		"points": 0,
		"skill_points": 0,
		"attrs": {"forca": 3, "agilidade": 3, "vitalidade": 3, "energia": 3, "controle": 3},
		"hp": 115,
		"ea": 65,
		"potions_hp": 3,
		"potions_ea": 3,
		"bag": [],
		"equipped": {},
		"kills": 0,
		"spell_level": 1,
		"x": 120.0,
		"y": 220.0,
		"map_id": "training",
		"quests": {},
		"quest_progress": {},
		"bosses_defeated": [],
		"boss_kills": 0,
		"audio_on": false,
		"music_on": false
	}


## Saves antigos (v1, sem mapas/missoes/chefoes) ganham os campos novos
## com valor inicial, sem apagar nada. XP cap 20, atributos e
## raridades nao mudam.
static func ensure_progress(s: Dictionary) -> Dictionary:
	if not s.has("map_id") or not s["map_id"] is String:
		s["map_id"] = "training"
	if not s.has("quests") or not s["quests"] is Dictionary:
		s["quests"] = {}
	if not s.has("quest_progress") or not s["quest_progress"] is Dictionary:
		s["quest_progress"] = {}
	if not s.has("bosses_defeated") or not s["bosses_defeated"] is Array:
		s["bosses_defeated"] = []
	if not s.has("boss_kills"):
		s["boss_kills"] = 0
	if not s.has("audio_on") or not s["audio_on"] is bool:
		s["audio_on"] = false
	if not s.has("music_on") or not s["music_on"] is bool:
		s["music_on"] = false
	return s


static func max_hp(s: Dictionary) -> int:
	return 70 + int(s.attrs.vitalidade) * 15 + (int(s.level) - 1) * 8


static func max_ea(s: Dictionary) -> int:
	return 35 + int(s.attrs.energia) * 10 + (int(s.level) - 1) * 4


static func xp_needed(level: int) -> int:
	var n: int = level + 2 + floori(float(level * level) / 10.0)
	return n * n + 20


static func grant_xp(s: Dictionary, amount: int) -> void:
	if amount <= 0 or int(s.level) >= MAX_LEVEL:
		return
	s.xp = int(s.xp) + amount
	while int(s.level) < MAX_LEVEL and int(s.xp) >= xp_needed(int(s.level)):
		s.xp = int(s.xp) - xp_needed(int(s.level))
		s.level = int(s.level) + 1
		s.points = int(s.points) + 3
		s.skill_points = int(s.skill_points) + 1
		s.hp = max_hp(s)
		s.ea = max_ea(s)
	if int(s.level) == MAX_LEVEL:
		s.xp = 0


static func allocate(s: Dictionary, attr: String) -> bool:
	if not ATTRS.has(attr) or int(s.points) <= 0:
		return false
	s.attrs[attr] = int(s.attrs[attr]) + 1
	s.points = int(s.points) - 1
	s.hp = mini(int(s.hp), max_hp(s))
	s.ea = mini(int(s.ea), max_ea(s))
	return true


static func damage(s: Dictionary) -> int:
	return 8 + int(s.attrs.forca) * 2 + int(s.level) * 2 + int(s.equipped.get("power", 0))


static func roll_item(rng: RandomNumberGenerator, level: int) -> Dictionary:
	var roll: int = rng.randi_range(1, 10000)
	var tier: int = 0
	while tier < WEIGHTS.size() - 1 and roll > int(WEIGHTS[tier]):
		roll -= int(WEIGHTS[tier])
		tier += 1
	return {"tier": tier, "power": maxi(1, level) + tier * 3 + rng.randi_range(1, 3)}


static func item_name(item: Dictionary) -> String:
	if item.is_empty():
		return "Sem luvas"
	return "%s +%d" % [NAMES[int(item.tier)], int(item.power)]


static func equip(s: Dictionary, index: int) -> bool:
	if index < 0 or index >= s.bag.size():
		return false
	var item: Dictionary = s.bag.pop_at(index)
	if not s.equipped.is_empty():
		s.bag.append(s.equipped)
	s.equipped = item
	return true


static func consume(s: Dictionary, kind: String) -> bool:
	if kind == "hp" and int(s.potions_hp) > 0 and int(s.hp) < max_hp(s):
		s.potions_hp = int(s.potions_hp) - 1
		s.hp = mini(max_hp(s), int(s.hp) + 60)
		return true
	if kind == "ea" and int(s.potions_ea) > 0 and int(s.ea) < max_ea(s):
		s.potions_ea = int(s.potions_ea) - 1
		s.ea = mini(max_ea(s), int(s.ea) + 40)
		return true
	return false


static func buy(s: Dictionary, kind: String) -> bool:
	if not ["hp", "ea"].has(kind) or int(s.gold) < 15 or int(s["potions_" + kind]) >= 999:
		return false
	s.gold = int(s.gold) - 15
	s["potions_" + kind] = int(s["potions_" + kind]) + 1
	return true


static func sell(s: Dictionary, index: int) -> bool:
	if index < 0 or index >= s.bag.size():
		return false
	var item: Dictionary = s.bag.pop_at(index)
	s.gold = int(s.gold) + 5 + int(item.power) * 2
	return true


static func valid_item(item: Variant) -> bool:
	if not item is Dictionary:
		return false
	return whole(item.get("tier"), 0, 5) and whole(item.get("power"), 1, 1000)


static func whole(v: Variant, low: int, high: int) -> bool:
	return (
		(v is int or v is float)
		and is_finite(float(v))
		and float(v) == floor(float(v))
		and float(v) >= low
		and float(v) <= high
	)


static func valid(s: Variant) -> bool:
	if not s is Dictionary or not whole(s.get("version"), 1, 1):
		return false
	for k in [
		"level",
		"xp",
		"gold",
		"points",
		"skill_points",
		"hp",
		"ea",
		"potions_hp",
		"potions_ea",
		"kills",
		"spell_level"
	]:
		if not whole(s.get(k), 0, 100000000):
			return false
	if (
		int(s.level) < 1
		or int(s.level) > MAX_LEVEL
		or int(s.spell_level) < 1
		or int(s.spell_level) > MAX_LEVEL
		or int(s.potions_hp) > 999
		or int(s.potions_ea) > 999
	):
		return false
	if (
		not s.get("attrs") is Dictionary
		or not s.get("bag") is Array
		or not s.get("equipped") is Dictionary
	):
		return false
	for k in ATTRS:
		if not whole(s.attrs.get(k), 1, 1000):
			return false
	if s.bag.size() > 40 or int(s.hp) > max_hp(s) or int(s.ea) > max_ea(s):
		return false
	for item in s.bag:
		if not valid_item(item):
			return false
	if not s.equipped.is_empty() and not valid_item(s.equipped):
		return false
	for k in ["x", "y"]:
		if not (s.get(k) is int or s.get(k) is float) or not is_finite(float(s[k])):
			return false
	return true
