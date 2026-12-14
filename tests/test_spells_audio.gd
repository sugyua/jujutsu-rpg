extends SceneTree
## Testes de lógica dos itens 9 (feitiços) e 10 (som) — 0.0.4.
## Só lógica, sem rodar o jogo e sem ouvir nada.
## Padrão igual a tests/test_rpg.gd: roda com
##   godot --headless -s tests/test_spells_audio.gd
const Spells = preload("res://scripts/spells.gd")
const Audio = preload("res://scripts/audio.gd")

var failures := 0


func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)


func fresh_state(level: int = 1, ea: int = 65) -> Dictionary:
	return {"level": level, "ea": ea, "spell_level": 1}


func _initialize() -> void:
	# --- 8 feitiços, sem repetição ---
	check(Spells.count() == 9, # ERRO PROPOSITAL JUJ-3 (reverter) "8 feiticos no total")
	var ids: Array = Spells.ids()
	check(ids.size() == 8, "8 ids")
	var seen := {}
	for id in ids:
		check(not seen.has(id), "id duplicado: " + str(id))
		seen[id] = true
	# Os 3 que já existiam na 0.0.3.
	for id in ["divergent", "reinforce", "black_flash"]:
		check(ids.has(id), "feitico antigo presente: " + id)
	# Os 5 novos.
	for id in ["reverse", "soul", "blood", "shrine", "domain"]:
		check(ids.has(id), "feitico novo presente: " + id)

	# --- Números preservados da 0.0.3 ---
	var div: Dictionary = Spells.get_spell("divergent")
	check(int(div.ea) == 10 and float(div.alcance) == 76.0, "divergent: EA 10, alcance 76")
	check(int(div.nivel) == 1, "divergent desbloqueia no nivel 1")
	var ref: Dictionary = Spells.get_spell("reinforce")
	check(int(ref.ea) == 12 and float(ref.duracao) == 6.0, "reinforce: EA 12, 6 s")
	var bf: Dictionary = Spells.get_spell("black_flash")
	check(int(bf.ea) == 0 and float(bf.mult) == 2.5, "black flash: sem custo, 2.5x")

	# --- Desbloqueios dos novos, em ordem crescente ---
	check(int(Spells.get_spell("reverse").nivel) == 4, "reversa nivel 4")
	check(int(Spells.get_spell("soul").nivel) == 5, "alma nivel 5")
	check(int(Spells.get_spell("blood").nivel) == 7, "sangue nivel 7")
	check(int(Spells.get_spell("shrine").nivel) == 9, "santuario nivel 9")
	check(int(Spells.get_spell("domain").nivel) == 12, "dominio nivel 12")

	# --- Sanidade da tabela: custo e recarga nunca negativos ---
	for sp in Spells.all_spells():
		check(int(sp.ea) >= 0 and float(sp.recarga) >= 0.0, "numeros validos: " + str(sp.id))
		check(String(sp.nome) != "" and String(sp.descricao) != "", "nome/descricao: " + str(sp.id))

	# --- Lançar: nível, EA e recarga bloqueiam ---
	var s: Dictionary = fresh_state(1, 65)
	var cd: Dictionary = Spells.fresh_cooldowns()
	check(Spells.can_cast(div, s, cd), "nivel 1 pode lancar divergente")
	check(not Spells.can_cast(ref, s, cd), "nivel 1 nao pode lancar reforco")
	check(Spells.block_reason(ref, s, cd).begins_with("Requer"), "motivo e nivel")
	var poor: Dictionary = fresh_state(1, 5)
	check(not Spells.can_cast(div, poor, cd), "EA 5 nao paga divergente (10)")

	# --- Lançar desconta EA, inicia recarga e devolve o efeito ---
	var res: Dictionary = Spells.cast("divergent", s, cd)
	check(bool(res.ok), "lancar divergente ok")
	check(int(s.ea) == 55, "EA 65 - 10 = 55")
	check(is_equal_approx(Spells.remaining(cd, "divergent"), 0.55), "recarga 0.55 s")
	var effect: Dictionary = res.efeito
	check(is_equal_approx(float(effect.mult), 1.9), "mult 1.7 + 0.2 * nivel 1 = 1.9")
	check(not Spells.can_cast(div, s, cd), "recarga bloqueia segundo lancamento")
	Spells.tick_cooldowns(cd, 0.55)
	check(Spells.can_cast(div, s, cd), "recarga zerada libera de novo")
	check(Spells.get_spell("nada").is_empty(), "feitico inexistente e vazio")
	check(not Spells.can_cast(Spells.get_spell("nada"), s, cd), "nao lanca feitico inexistente")

	# --- Cura: Técnica Reversa devolve 50% do HP máximo ---
	var s4: Dictionary = fresh_state(4, 65)
	var res4: Dictionary = Spells.cast("reverse", s4, Spells.fresh_cooldowns())
	check(bool(res4.ok) and int(res4.efeito.cura_pct) == 50, "reversa cura 50%")

	# --- Black Flash: só dentro da janela de timing ---
	check(Spells.black_flash_window(0.15), "janela 0.15 s acerta black flash")
	check(not Spells.black_flash_window(0.05), "0.05 s e cedo demais")
	check(not Spells.black_flash_window(0.30), "0.30 s e tarde demais")
	check(not Spells.black_flash_window(0.0), "0.0 s nao e black flash")

	# --- Domínio: acorde L2+R2 quase juntos ---
	check(Spells.domain_chord(1.0, 1.1), "L2+R2 com 0.1 s de diferenca abre dominio")
	check(not Spells.domain_chord(1.0, 1.5), "0.5 s de diferenca nao abre dominio")

	# --- Slots: 4 atalhos, domínio e Black Flash não ocupam slot ---
	var slots: Array = Spells.fresh_slots()
	check(slots.size() == 4, "4 slots equipaveis")
	check(String(slots[0]) == "divergent", "slot 0 padrao e divergente")
	check(not bool(Spells.equip_slot(slots, 0, "domain", 12).ok), "dominio nao ocupa slot")
	check(not bool(Spells.equip_slot(slots, 0, "black_flash", 12).ok), "black flash nao ocupa slot")
	check(not bool(Spells.equip_slot(slots, 3, "soul", 1).ok), "nivel 1 nao equipa alma")
	check(not bool(Spells.equip_slot(slots, 9, "soul", 5).ok), "slot 9 nao existe")
	check(bool(Spells.equip_slot(slots, 3, "soul", 5).ok), "nivel 5 equipa alma no slot 3")
	check(String(slots[3]) == "soul", "slot 3 agora e alma")
	check(Spells.hud_line(div, cd).begins_with("Punho Divergente"), "linha do HUD")

	# --- Áudio DESLIGADO por padrão ---
	var audio = Audio.new()
	check(audio.enabled == false, "som desligado por padrao")
	check(audio.music_enabled == false, "musica desligada por padrao")
	check(audio.is_on() == false, "is_on falso por padrao")
	check(not audio.play_sfx("attack"), "desligado nao toca efeito")
	check(not audio.start_music(), "desligado nao comeca musica")
	audio.set_volume(2.0)
	check(is_equal_approx(audio.volume, 1.0), "volume trava em 1.0")
	audio.set_volume(-1.0)
	check(is_equal_approx(audio.volume, 0.0), "volume trava em 0.0")
	check(audio.toggle() == true, "toggle liga")
	check(audio.toggle() == false, "toggle desliga de novo")
	audio.free()

	# --- Áudio: tabelas e geração em código ---
	check(Audio.SFX.size() == 12, "12 efeitos sonoros")
	for key in ["attack", "hit", "dodge", "black_flash", "spell", "heal", "level_up", "domain", "ui"]:
		check(Audio.SFX.has(key), "efeito presente: " + key)
	check(Audio.MUSIC_CHORDS.size() == 4, "trilha com 4 acordes")
	for chord in Audio.MUSIC_CHORDS:
		check(chord.size() == 3, "cada acorde tem 3 notas")
	check(is_equal_approx(Audio.note_freq(69), 440.0), "La 4 = 440 Hz")
	check(is_equal_approx(Audio.note_freq(57), 220.0), "La 3 = 220 Hz")
	check(is_equal_approx(Audio.envelope(0.0), 0.0), "envelope comeca em 0")
	check(Audio.envelope(0.5) > 0.0 and Audio.envelope(0.5) <= 1.0, "envelope no meio entre 0 e 1")
	check(is_equal_approx(Audio.music_note_at(0.0), 220.0), "trilha comeca em La (Am)")
	check(is_equal_approx(Audio.music_note_at(2.0), 174.61), "2 s depois e Fa (F)")
	var wav: AudioStreamWAV = Audio.render_sfx("attack")
	check(wav != null and wav.data.size() > 0, "efeito gera audio")
	check(wav.mix_rate == 22050, "taxa de amostra 22050 Hz")
	var wav2: AudioStreamWAV = Audio.render_sfx("nao_existe")
	check(wav2 != null and wav2.data.size() > 0, "efeito desconhecido usa padrao")

	print("Spells+Audio tests: ", failures, " failures")
	quit(1 if failures > 0 else 0)
