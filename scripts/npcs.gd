extends RefCounted
## Pelo menos 3 NPCs (sao 4), incluindo 1 comerciante com compra/venda.
## O comerciante usa o mesmo comercio de rpg.gd (pocoes 15 G, venda de
## itens da bolsa). Os outros dao missoes e contam a historia.

const NPCS = [
	{
		"id": "gojo",
		"name": "Gojo Satoru",
		"role": "Mentor",
		"map": "training",
		"pos": Vector2(200, 160),
		"shop": false,
		"quests": ["q1_treino", "q6_cacador"],
		"lines":
		[
			"Yo, Yuji! Treine aqui antes de sair por ai.",
			"Derrote inimigos, junte ouro e volte sempre para farmar.",
			"A Floresta Amaldicoada espera por voce. Nivel 2, ok?",
		]
	},
	{
		"id": "takuma",
		"name": "Takuma, o Vendedor",
		"role": "Comerciante",
		"map": "training",
		"pos": Vector2(60, 300),
		"shop": true,
		"quests": [],
		"lines":
		[
			"Pocoes fresquinhas! HP e energia, 15 G cada.",
			"Trouxe loot? Eu compro tudo que esta na sua bolsa.",
			"Volte sempre: ouro parado nao mata maldicao.",
		]
	},
	{
		"id": "nanami",
		"name": "Nanami Kento",
		"role": "Feiticeiro veterano",
		"map": "forest",
		"pos": Vector2(140, 340),
		"shop": false,
		"quests": ["q2_floresta", "q3_mahito"],
		"lines":
		[
			"Esta floresta esta cheia de maldicoes. Trabalho serio.",
			"Mahito esta no fundo da floresta. Nao va sem preparo.",
			"Derrote as maldicoes daqui e a cidade fica mais segura.",
		]
	},
	{
		"id": "aoi",
		"name": "Aoi, moradora",
		"role": "Moradora da cidade",
		"map": "city",
		"pos": Vector2(180, 600),
		"shop": false,
		"quests": ["q4_cidade", "q5_jogo"],
		"lines":
		[
			"A cidade esta em ruinas por causa de Jogo, o vulcao vivo.",
			"Por favor, ajude a gente! Os feiticeiros sumiram.",
			"Se derrotar Jogo, a cidade volta a ter paz.",
		]
	},
]


static func all() -> Array:
	return NPCS


static func get_npc(npc_id: String) -> Dictionary:
	for n in NPCS:
		if String(n["id"]) == npc_id:
			return n
	return {}


static func for_map(map_id: String) -> Array:
	var out: Array = []
	for n in NPCS:
		if String(n["map"]) == map_id:
			out.append(n)
	return out


static func is_shop(npc_id: String) -> bool:
	return bool(get_npc(npc_id).get("shop", false))


static func quests_offered(npc_id: String) -> Array:
	return get_npc(npc_id).get("quests", [])
