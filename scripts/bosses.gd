extends RefCounted
## Os 2 chefoes do Jujutsu RPG 0.0.4. HP, ataques e loot proprios.
## O chefe volta a aparecer ao entrar no mapa dele (para farmar),
## mas a recompensa grande (XP/ouro/item) so e dada na 1a vitoria
## de cada chefe em cada save. Depois disso, a vitoria da so XP/ouro
## menores, como um inimigo forte. Progresso em s.bosses_defeated.

const RPG = preload("res://scripts/rpg.gd")

const BOSSES = {
	"mahito":
	{
		"name": "Mahito",
		"title": "Chefe da Floresta Amaldicoada",
		"map": "forest",
		"pos": Vector2(1050, 400),
		"hp": 600,
		"damage": 18,
		"speed": 55.0,
		"xp": 400,
		"gold": 300,
		"min_tier": 3,
		"attacks": ["Golpe distorcido", "Transfiguracao", "Onda de maldicao"],
		"color": Color("7d5ba6"),
	},
	"jogo":
	{
		"name": "Jogo",
		"title": "Chefe da Cidade em Ruinas",
		"map": "city",
		"pos": Vector2(1050, 400),
		"hp": 900,
		"damage": 24,
		"speed": 48.0,
		"xp": 800,
		"gold": 600,
		"min_tier": 4,
		"attacks": ["Chama amaldicoada", "Meteoro de lava", "Erupcao"],
		"color": Color("c75b39"),
	},
}


static func ids() -> Array:
	return BOSSES.keys()


static func get_boss(boss_id: String) -> Dictionary:
	return BOSSES.get(boss_id, {})


static func boss_name(boss_id: String) -> String:
	return String(get_boss(boss_id).get("name", "Chefe"))


static func is_defeated(s: Dictionary, boss_id: String) -> bool:
	return Array(s.get("bosses_defeated", [])).has(boss_id)


## Loot do chefe: item com raridade minima garantida (Epico p/ Mahito,
## Lendario p/ Jogo), usando a mesma tabela de raridades de rpg.gd.
static func loot_item(rng: RandomNumberGenerator, level: int, boss_id: String) -> Dictionary:
	var item: Dictionary = RPG.roll_item(rng, level)
	var min_tier: int = int(get_boss(boss_id).get("min_tier", 3))
	if int(item.get("tier", 0)) < min_tier:
		item["tier"] = min_tier
		item["power"] = maxi(1, level) + min_tier * 3 + rng.randi_range(1, 3)
	return item


## Recompensa da vitoria. first_time=true so na 1a vitoria do save.
## Devolve {"xp":n, "gold":n, "item":Dictionary} e ja aplica no save.
static func grant_reward(s: Dictionary, rng: RandomNumberGenerator, boss_id: String) -> Dictionary:
	var def: Dictionary = get_boss(boss_id)
	var first_time: bool = not is_defeated(s, boss_id)
	var xp: int = int(def.get("xp", 0)) if first_time else 120
	var gold: int = int(def.get("gold", 0)) if first_time else 80
	RPG.grant_xp(s, xp)
	s["gold"] = int(s.get("gold", 0)) + gold
	var item: Dictionary = {}
	if first_time and s.get("bag", []).size() < 40:
		item = loot_item(rng, int(s.get("level", 1)), boss_id)
		s["bag"].append(item)
		s["bosses_defeated"] = Array(s.get("bosses_defeated", [])) + [boss_id]
		s["boss_kills"] = int(s.get("boss_kills", 0)) + 1
	elif first_time:
		# Bolsa cheia: o item nao some, vira ouro extra.
		s["gold"] = int(s["gold"]) + 100
		s["bosses_defeated"] = Array(s.get("bosses_defeated", [])) + [boss_id]
		s["boss_kills"] = int(s.get("boss_kills", 0)) + 1
	return {"xp": xp, "gold": gold, "item": item, "first_time": first_time}
