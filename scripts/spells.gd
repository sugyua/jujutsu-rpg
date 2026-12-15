extends RefCounted
## Feitiços do Jujutsu RPG — item 9 da 0.0.4.
##
## 8 feitiços no total. Os 3 primeiros JÁ EXISTIAM na 0.0.3 e foram
## preservados com os mesmos números de arena.gd:
##   - Punho Divergente (EA 10, alcance 76, mult 1.7 + 0.2 * spell_level)
##   - Black Flash (por timing: janela de combo 0.08–0.22 s, mult 2.5)
##   - Reforço Amaldiçoado (EA 12, 6 s, +40% de dano)
## Os 5 novos seguem a progressão do GAME_DESIGN.md (ataques à alma,
## técnica reversa, Manipulação de Sangue, Santuário, expansão de domínio).
##
## Este arquivo NÃO mexe em arena.gd, rpg.gd nem controls.gd.
## Ele só descreve as regras. A integração (chamar Spells.cast no
## _physics_process de arena.gd) está em docs/FEITICOS-SOM.md.
##
## Energia amaldiçoada (EA): mesma reserva de rpg.gd (s.ea / max_ea).
## Nível de feitiço (s.spell_level): sobe com skill_points, como na 0.0.3.

const DOMAIN_CHORD_WINDOW := 0.25  ## segundos: L2+R2 juntos = domínio
const BLACK_FLASH_MIN := 0.08  ## janela de timing (igual a arena.gd)
const BLACK_FLASH_MAX := 0.22
const MAX_SLOTS := 4  ## 4 atalhos equipáveis no controle

## Tabela dos 8 feitiços. Campos:
## id, nome, descricao, ea (custo), recarga (s), nivel (desbloqueio),
## tipo, mult (dano), alcance, duracao (s, buff/efeito), cura, dano_dot.
const SPELLS := [
	{
		"id": "divergent",
		"nome": "Punho Divergente",
		"descricao": "Soco com impacto duplo: o segundo golpe chega atrasado e atravessa a defesa.",
		"ea": 10,
		"recarga": 0.55,
		"nivel": 1,
		"tipo": "golpe",
		"mult": 0.0,
		"alcance": 76.0,
		"duracao": 0.0,
		"cura": 0,
		"dano_dot": 0,
		"atalho": "L1 (habilidade 1)",
	},
	{
		"id": "reinforce",
		"nome": "Reforço Amaldiçoado",
		"descricao": "Cobre o corpo de energia amaldiçoada: +40% de dano por 6 s.",
		"ea": 12,
		"recarga": 6.0,
		"nivel": 2,
		"tipo": "buff",
		"mult": 1.4,
		"alcance": 0.0,
		"duracao": 6.0,
		"cura": 0,
		"dano_dot": 0,
		"atalho": "R1 (habilidade 2)",
	},
	{
		"id": "black_flash",
		"nome": "Black Flash",
		"descricao":
		(
			"Golpe no instante exato do combo (janela 0.08–0.22 s): 2.5x de dano. "
			+ "Não gasta EA e não tem botão próprio."
		),
		"ea": 0,
		"recarga": 0.0,
		"nivel": 3,
		"tipo": "timing",
		"mult": 2.5,
		"alcance": 48.0,
		"duracao": 0.0,
		"cura": 0,
		"dano_dot": 0,
		"atalho": "Sem botão — acerte o ataque no tempo certo",
	},
	{
		"id": "reverse",
		"nome": "Técnica Reversa",
		"descricao": "Energia positiva que fecha os ferimentos: recupera 50% do HP máximo.",
		"ea": 20,
		"recarga": 12.0,
		"nivel": 4,
		"tipo": "cura",
		"mult": 0.0,
		"alcance": 0.0,
		"duracao": 0.0,
		"cura": 50,
		"dano_dot": 0,
		"atalho": "L2 (habilidade 3)",
	},
	{
		"id": "soul",
		"nome": "Ataque à Alma",
		"descricao":
		(
			"Golpe que atinge a alma do inimigo: 2.0x de dano e ignora metade "
			+ "da defesa (efeito fixo no jogo)."
		),
		"ea": 15,
		"recarga": 4.0,
		"nivel": 5,
		"tipo": "golpe",
		"mult": 2.0,
		"alcance": 64.0,
		"duracao": 0.0,
		"cura": 0,
		"dano_dot": 0,
		"atalho": "R2 (habilidade 4)",
	},
	{
		"id": "blood",
		"nome": "Manipulação de Sangue",
		"descricao":
		"Lâmina de sangue que corta e deixa sangrando: 1.2x de dano na hora + sangramento por 5 s.",
		"ea": 18,
		"recarga": 8.0,
		"nivel": 7,
		"tipo": "sangramento",
		"mult": 1.2,
		"alcance": 90.0,
		"duracao": 5.0,
		"cura": 0,
		"dano_dot": 6,
		"atalho": "L1 (habilidade 1) — troca com Punho Divergente",
	},
	{
		"id": "shrine",
		"nome": "Santuário Malevolente",
		"descricao":
		"Onda de energia em área ao redor de Yuji: 1.8x de dano em todos os inimigos num raio de 120.",
		"ea": 30,
		"recarga": 15.0,
		"nivel": 9,
		"tipo": "area",
		"mult": 1.8,
		"alcance": 120.0,
		"duracao": 0.0,
		"cura": 0,
		"dano_dot": 0,
		"atalho": "R2 (habilidade 4) — troca com Ataque à Alma",
	},
	{
		"id": "domain",
		"nome": "Expansão de Domínio",
		"descricao":
		(
			"Domínio de Yuji: por 10 s, todos os golpes dão 2.0x de dano e "
			+ "inimigos próximos sofrem 1.5x. Custo alto, recarga longa."
		),
		"ea": 50,
		"recarga": 60.0,
		"nivel": 12,
		"tipo": "dominio",
		"mult": 2.0,
		"alcance": 160.0,
		"duracao": 10.0,
		"cura": 0,
		"dano_dot": 0,
		"atalho": "L2 + R2 juntos (acorde, janela de 0.25 s)",
	},
]

## Atalhos padrão dos 4 slots equipáveis (GAME_DESIGN.md):
## slot 0 = L1, slot 1 = R1, slot 2 = L2, slot 3 = R2.
## O domínio NÃO ocupa slot: é o acorde L2+R2.
const DEFAULT_SLOTS := ["divergent", "reinforce", "reverse", "soul"]
const SLOT_BUTTONS := ["L1", "R1", "L2", "R2"]


static func all_spells() -> Array:
	return SPELLS.duplicate()


static func count() -> int:
	return SPELLS.size()


static func get_spell(spell_id: String) -> Dictionary:
	for sp in SPELLS:
		if sp.id == spell_id:
			return sp.duplicate()
	return {}


static func ids() -> Array:
	var out: Array = []
	for sp in SPELLS:
		out.append(sp.id)
	return out


static func unlocked(spell: Dictionary, level: int) -> bool:
	return int(spell.nivel) <= level


static func unlocked_ids(level: int) -> Array:
	var out: Array = []
	for sp in SPELLS:
		if unlocked(sp, level):
			out.append(sp.id)
	return out


## Recargas: dicionário {id_do_feitiço: segundos_restantes}.
static func fresh_cooldowns() -> Dictionary:
	return {}


static func tick_cooldowns(cooldowns: Dictionary, dt: float) -> void:
	for key in cooldowns.keys():
		cooldowns[key] = maxf(0.0, float(cooldowns[key]) - dt)


static func remaining(cooldowns: Dictionary, spell_id: String) -> float:
	return float(cooldowns.get(spell_id, 0.0))


## Motivo pelo qual NÃO pode lançar, ou "" se pode.
static func block_reason(spell: Dictionary, s: Dictionary, cooldowns: Dictionary) -> String:
	if spell.is_empty():
		return "Feitiço desconhecido."
	if not unlocked(spell, int(s.level)):
		return "Requer nível %d." % int(spell.nivel)
	if remaining(cooldowns, spell.id) > 0.0:
		return "Recarregando (%.1f s)." % remaining(cooldowns, spell.id)
	if int(s.ea) < int(spell.ea):
		return "Energia amaldiçoada insuficiente."
	return ""


static func can_cast(spell: Dictionary, s: Dictionary, cooldowns: Dictionary) -> bool:
	return block_reason(spell, s, cooldowns) == ""


## Black Flash: verdadeiro só dentro da janela de timing do combo.
## combo_clock é o mesmo relógio de arena.gd (0.48 s após ataque normal).
static func black_flash_window(combo_clock: float) -> bool:
	return combo_clock >= BLACK_FLASH_MIN and combo_clock <= BLACK_FLASH_MAX


## Domínio: verdadeiro quando L2 e R2 foram apertados quase juntos.
## l2_time e r2_time são os instantes (em segundos) de cada aperto.
static func domain_chord(l2_time: float, r2_time: float) -> bool:
	return absf(l2_time - r2_time) <= DOMAIN_CHORD_WINDOW


## Lança o feitiço: desconta EA, inicia a recarga e devolve o efeito.
## O efeito é um dicionário que arena.gd aplica (dano, cura, buff...).
## Retorno: {"ok": bool, "motivo": String, "efeito": Dictionary}
static func cast(spell_id: String, s: Dictionary, cooldowns: Dictionary) -> Dictionary:
	var spell: Dictionary = get_spell(spell_id)
	var reason: String = block_reason(spell, s, cooldowns)
	if reason != "":
		return {"ok": false, "motivo": reason, "efeito": {}}
	s.ea = int(s.ea) - int(spell.ea)
	cooldowns[spell.id] = float(spell.recarga)
	var effect: Dictionary = {
		"id": spell.id,
		"nome": spell.nome,
		"tipo": spell.tipo,
		"mult": float(spell.mult),
		"alcance": float(spell.alcance),
		"duracao": float(spell.duracao),
		"dano_dot": int(spell.dano_dot),
		"cura_pct": int(spell.cura),
	}
	# Punho Divergente cresce com o nível de feitiço (igual a arena.gd).
	if spell.id == "divergent":
		effect.mult = 1.7 + 0.2 * float(s.spell_level)
	return {"ok": true, "motivo": "", "efeito": effect}


## Slots equipáveis: 4 atalhos no controle (L1, R1, L2, R2).
## slots é um Array de 4 ids de feitiço. Domínio e Black Flash não
## ocupam slot (domínio é acorde L2+R2; Black Flash é por timing).
static func fresh_slots() -> Array:
	return DEFAULT_SLOTS.duplicate()


static func slot_spell(slots: Array, slot_index: int) -> Dictionary:
	if slot_index < 0 or slot_index >= slots.size():
		return {}
	return get_spell(String(slots[slot_index]))


static func equip_slot(slots: Array, slot_index: int, spell_id: String, level: int) -> Dictionary:
	var spell: Dictionary = get_spell(spell_id)
	if spell.is_empty():
		return {"ok": false, "motivo": "Feitiço desconhecido."}
	if spell.tipo == "dominio" or spell.tipo == "timing":
		return {"ok": false, "motivo": "Domínio e Black Flash não ocupam atalho."}
	if not unlocked(spell, level):
		return {"ok": false, "motivo": "Requer nível %d." % int(spell.nivel)}
	if slot_index < 0 or slot_index >= MAX_SLOTS:
		return {"ok": false, "motivo": "Slot inválido (0 a 3)."}
	while slots.size() < MAX_SLOTS:
		slots.append("")
	slots[slot_index] = spell_id
	return {"ok": true, "motivo": ""}


## Texto curto para o HUD / menu de feitiços.
static func hud_line(spell: Dictionary, cooldowns: Dictionary) -> String:
	var cd: float = remaining(cooldowns, spell.id)
	if cd > 0.0:
		return "%s (%.0f s) — %d EA" % [spell.nome, cd, int(spell.ea)]
	return "%s — %d EA" % [spell.nome, int(spell.ea)]
