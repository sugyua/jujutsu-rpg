extends RefCounted
## Pelo menos 5 missoes (sao 6). Estados em s.quests:
## "locked" (ainda nao aceita), "active", "done" (pronta p/ entregar),
## "claimed" (recompensa entregue). Progresso em s.quest_progress.
## kind: "kills" (derrotar N inimigos num mapa), "boss" (derrotar o
## chefe), "total_kills" (derrotar N inimigos em qualquer mapa).

const RPG = preload("res://scripts/rpg.gd")

const QUESTS = [
	{
		"id": "q1_treino",
		"name": "Treino de Yuji",
		"giver": "gojo",
		"map": "training",
		"kind": "kills",
		"target": 5,
		"target_map": "training",
		"target_boss": "",
		"xp": 100,
		"gold": 50,
		"item_tier": -1,
		"requires": "",
		"text": "Derrote 5 inimigos no Campo de Treino."
	},
	{
		"id": "q2_floresta",
		"name": "Limpar a Floresta",
		"giver": "nanami",
		"map": "forest",
		"kind": "kills",
		"target": 10,
		"target_map": "forest",
		"target_boss": "",
		"xp": 250,
		"gold": 120,
		"item_tier": 2,
		"requires": "q1_treino",
		"text": "Derrote 10 inimigos na Floresta Amaldicoada."
	},
	{
		"id": "q3_mahito",
		"name": "O Chefe da Floresta",
		"giver": "nanami",
		"map": "forest",
		"kind": "boss",
		"target": 1,
		"target_map": "forest",
		"target_boss": "mahito",
		"xp": 400,
		"gold": 300,
		"item_tier": 3,
		"requires": "q2_floresta",
		"text": "Derrote Mahito, o chefe da Floresta Amaldicoada."
	},
	{
		"id": "q4_cidade",
		"name": "Socorro na Cidade",
		"giver": "aoi",
		"map": "city",
		"kind": "kills",
		"target": 8,
		"target_map": "city",
		"target_boss": "",
		"xp": 300,
		"gold": 150,
		"item_tier": 2,
		"requires": "q3_mahito",
		"text": "Derrote 8 inimigos na Cidade em Ruinas."
	},
	{
		"id": "q5_jogo",
		"name": "O Vulcao Vivo",
		"giver": "aoi",
		"map": "city",
		"kind": "boss",
		"target": 1,
		"target_map": "city",
		"target_boss": "jogo",
		"xp": 800,
		"gold": 600,
		"item_tier": 4,
		"requires": "q4_cidade",
		"text": "Derrote Jogo, o chefe da Cidade em Ruinas."
	},
	{
		"id": "q6_cacador",
		"name": "Cacador de Maldicoes",
		"giver": "gojo",
		"map": "training",
		"kind": "total_kills",
		"target": 30,
		"target_map": "",
		"target_boss": "",
		"xp": 500,
		"gold": 200,
		"item_tier": 2,
		"requires": "",
		"text": "Derrote 30 inimigos no total, em qualquer mapa."
	},
]


static func all() -> Array:
	return QUESTS


static func get_quest(quest_id: String) -> Dictionary:
	for q in QUESTS:
		if String(q["id"]) == quest_id:
			return q
	return {}


static func status(s: Dictionary, quest_id: String) -> String:
	return String(Dictionary(s.get("quests", {})).get(quest_id, "locked"))


static func progress(s: Dictionary, quest_id: String) -> int:
	return int(Dictionary(s.get("quest_progress", {})).get(quest_id, 0))


static func can_accept(s: Dictionary, quest_id: String) -> bool:
	var q: Dictionary = get_quest(quest_id)
	if q.is_empty() or status(s, quest_id) != "locked":
		return false
	var req: String = String(q.get("requires", ""))
	return req == "" or status(s, req) == "claimed"


static func accept(s: Dictionary, quest_id: String) -> bool:
	if not can_accept(s, quest_id):
		return false
	s["quests"][quest_id] = "active"
	s["quest_progress"][quest_id] = 0
	return true


## Chamado quando um inimigo comum morre. Atualiza missoes ativas.
static func progress_on_kill(s: Dictionary, map_id: String) -> void:
	for q in QUESTS:
		var qid: String = String(q["id"])
		if status(s, qid) != "active":
			continue
		var kind: String = String(q["kind"])
		if kind == "kills" and String(q["target_map"]) == map_id:
			s["quest_progress"][qid] = progress(s, qid) + 1
		elif kind == "total_kills":
			s["quest_progress"][qid] = progress(s, qid) + 1
		if progress(s, qid) >= int(q["target"]):
			s["quests"][qid] = "done"


## Chamado quando um chefe morre.
static func progress_on_boss(s: Dictionary, boss_id: String) -> void:
	for q in QUESTS:
		var qid: String = String(q["id"])
		if status(s, qid) != "active":
			continue
		if String(q["kind"]) == "boss" and String(q["target_boss"]) == boss_id:
			s["quest_progress"][qid] = 1
			s["quests"][qid] = "done"


static func can_complete(s: Dictionary, quest_id: String) -> bool:
	return status(s, quest_id) == "done"


## Entrega a recompensa: XP (respeita o cap 20 de rpg.gd), ouro e,
## quando houver, um item com raridade minima. Bolsa cheia: vira ouro.
static func complete(s: Dictionary, rng: RandomNumberGenerator, quest_id: String) -> Dictionary:
	var q: Dictionary = get_quest(quest_id)
	if q.is_empty() or not can_complete(s, quest_id):
		return {}
	RPG.grant_xp(s, int(q["xp"]))
	s["gold"] = int(s.get("gold", 0)) + int(q["gold"])
	var item: Dictionary = {}
	var tier: int = int(q.get("item_tier", -1))
	if tier >= 0:
		if s.get("bag", []).size() < 40:
			item = RPG.roll_item(rng, int(s.get("level", 1)))
			if int(item.get("tier", 0)) < tier:
				item["tier"] = tier
				item["power"] = maxi(1, int(s.get("level", 1))) + tier * 3 + rng.randi_range(1, 3)
			s["bag"].append(item)
		else:
			s["gold"] = int(s["gold"]) + 50
	s["quests"][quest_id] = "claimed"
	return {"xp": int(q["xp"]), "gold": int(q["gold"]), "item": item}


static func active_list(s: Dictionary) -> Array:
	var out: Array = []
	for q in QUESTS:
		if status(s, String(q["id"])) in ["active", "done"]:
			out.append(q)
	return out
