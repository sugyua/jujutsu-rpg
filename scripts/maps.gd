extends RefCounted
## Lista dos 3 mapas do Jujutsu RPG 0.0.4 (Action RPG, visao superior).
## Mapa 1 e o de treino que ja existia. Mapas 2 e 3 sao novos.
## A cena e sempre scripts/arena.gd: ela le s.map_id e monta o mapa atual.
## Nao e arena/jogo de luta: explorar, missao, loot e voltar para farmar.

const MAPS = {
	"training":
	{
		"name": "Campo de Treino",
		"scene": "res://scenes/arena.tscn",
		"size": Vector2(1120, 720),
		"spawn": Vector2(120, 220),
		"camp": Vector2(120, 220),
		"ground": Color("323d47"),
		"walls": [Rect2(300, 120, 110, 165), Rect2(720, 410, 120, 140), Rect2(480, 510, 120, 90)],
		"enemies":
		[
			{"type": 0, "x": 470, "y": 100},
			{"type": 1, "x": 710, "y": 100},
			{"type": 2, "x": 950, "y": 100},
			{"type": 0, "x": 470, "y": 340},
			{"type": 1, "x": 710, "y": 340},
			{"type": 2, "x": 950, "y": 340},
			{"type": 0, "x": 470, "y": 580},
			{"type": 1, "x": 710, "y": 580},
			{"type": 2, "x": 950, "y": 580},
		],
		"portals":
		[
			{
				"to": "forest",
				"pos": Vector2(1060, 360),
				"label": "Floresta Amaldicoada",
				"min_level": 2
			}
		],
		"npcs": ["gojo", "takuma"],
		"boss": "",
	},
	"forest":
	{
		"name": "Floresta Amaldicoada",
		"scene": "res://scenes/map_forest.tscn",
		"size": Vector2(1280, 800),
		"spawn": Vector2(80, 400),
		"camp": Vector2(80, 400),
		"ground": Color("2c3d2f"),
		"walls":
		[
			Rect2(350, 120, 130, 150),
			Rect2(800, 500, 140, 130),
			Rect2(550, 620, 120, 90),
			Rect2(1000, 120, 110, 160)
		],
		"enemies":
		[
			{"type": 0, "x": 420, "y": 140},
			{"type": 3, "x": 640, "y": 140},
			{"type": 1, "x": 860, "y": 140},
			{"type": 4, "x": 1080, "y": 140},
			{"type": 3, "x": 420, "y": 400},
			{"type": 0, "x": 640, "y": 400},
			{"type": 4, "x": 860, "y": 400},
			{"type": 1, "x": 1080, "y": 400},
			{"type": 1, "x": 420, "y": 660},
			{"type": 4, "x": 640, "y": 660},
			{"type": 3, "x": 860, "y": 660},
			{"type": 0, "x": 1080, "y": 660},
		],
		"portals":
		[
			{"to": "training", "pos": Vector2(40, 400), "label": "Campo de Treino", "min_level": 1},
			{"to": "city", "pos": Vector2(1240, 400), "label": "Cidade em Ruinas", "min_level": 5},
		],
		"npcs": ["nanami"],
		"boss": "mahito",
	},
	"city":
	{
		"name": "Cidade em Ruinas",
		"scene": "res://scenes/map_city.tscn",
		"size": Vector2(1280, 800),
		"spawn": Vector2(100, 650),
		"camp": Vector2(100, 650),
		"ground": Color("3a3230"),
		"walls":
		[
			Rect2(350, 150, 130, 150),
			Rect2(850, 120, 120, 170),
			Rect2(500, 520, 150, 100),
			Rect2(950, 550, 130, 110)
		],
		"enemies":
		[
			{"type": 1, "x": 420, "y": 140},
			{"type": 2, "x": 640, "y": 140},
			{"type": 5, "x": 860, "y": 140},
			{"type": 2, "x": 1080, "y": 140},
			{"type": 5, "x": 420, "y": 400},
			{"type": 1, "x": 640, "y": 400},
			{"type": 2, "x": 860, "y": 400},
			{"type": 5, "x": 1080, "y": 400},
			{"type": 2, "x": 420, "y": 660},
			{"type": 1, "x": 640, "y": 660},
			{"type": 5, "x": 860, "y": 660},
			{"type": 2, "x": 1080, "y": 660},
		],
		"portals":
		[
			{
				"to": "forest",
				"pos": Vector2(40, 400),
				"label": "Floresta Amaldicoada",
				"min_level": 1
			}
		],
		"npcs": ["aoi"],
		"boss": "jogo",
	},
}

const ORDER = ["training", "forest", "city"]


static func get_map(map_id: String) -> Dictionary:
	return MAPS.get(map_id, MAPS["training"])


static func map_name(map_id: String) -> String:
	return String(get_map(map_id)["name"])


static func map_size(map_id: String) -> Vector2:
	return get_map(map_id)["size"]


static func spawn_point(map_id: String) -> Vector2:
	return get_map(map_id)["spawn"]


static func camp_point(map_id: String) -> Vector2:
	return get_map(map_id)["camp"]


static func walls_for(map_id: String) -> Array:
	return get_map(map_id)["walls"]


static func enemies_for(map_id: String) -> Array:
	return get_map(map_id)["enemies"]


static func portals_for(map_id: String) -> Array:
	return get_map(map_id)["portals"]


static func npcs_for(map_id: String) -> Array:
	return get_map(map_id)["npcs"]


static func boss_for(map_id: String) -> String:
	return String(get_map(map_id)["boss"])


static func ground_color(map_id: String) -> Color:
	return get_map(map_id)["ground"]


## Troca de mapa: devolve o id de destino ou "" quando bloqueado.
## Regra: so o nivel minimo do portal bloqueia. Derrota nao e exigida
## para voltar: o jogador sempre pode voltar para farmar.
static func travel_to(s: Dictionary, portal: Dictionary) -> String:
	if int(s.get("level", 1)) < int(portal.get("min_level", 1)):
		return ""
	return String(portal.get("to", ""))
