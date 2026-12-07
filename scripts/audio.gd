extends Node
## Som e música do Jujutsu RPG — item 10 da 0.0.4.
##
## TUDO GERADO EM CÓDIGO. Nenhum arquivo de áudio, nenhuma música com
## copyright, nada extraído de outro jogo. Os sons são sintetizados com
## AudioStreamGenerator (ondas senoidais + ruído) e a trilha é uma
## progressão simples de acordes (Lá menor – Fá – Dó – Sol), original.
##
## DESLIGADO POR PADRÃO: enabled = false e music_enabled = false.
## O jogo começa em silêncio, como na 0.0.3. O jogador liga no menu
## de ajustes (ou pelo atalho) — e só o teste no iPhone dirá se soa bem.
## Nada aqui foi ouvido ainda: nem no PC, nem no iPhone.
##
## Uso (integração em docs/FEITICOS-SOM.md):
##   var audio = preload("res://scripts/audio.gd").new()
##   add_child(audio)            # vira filho da arena
##   audio.play_sfx("attack")    # toca um efeito
##   audio.set_enabled(true)     # liga o som
##   audio.start_music()         # começa a trilha (só se ligada)

const SAMPLE_RATE := 22050
const MIX_BUFFER := 2048

## Efeitos disponíveis. Cada um tem: tipo de onda, frequência inicial,
## frequência final (deslize), duração e volume.
## tipo: "sine" (tom limpo), "noise" (ruído, para impacto), "square" (áspero).
const SFX := {
	"attack":      {"tipo": "noise",  "f0": 900.0,  "f1": 200.0,  "dur": 0.12, "vol": 0.5},
	"heavy":       {"tipo": "noise",  "f0": 500.0,  "f1": 90.0,   "dur": 0.22, "vol": 0.7},
	"hit":         {"tipo": "sine",   "f0": 220.0,  "f1": 110.0,  "dur": 0.10, "vol": 0.6},
	"dodge":       {"tipo": "noise",  "f0": 1400.0, "f1": 600.0,  "dur": 0.14, "vol": 0.3},
	"black_flash": {"tipo": "square", "f0": 880.0,  "f1": 110.0,  "dur": 0.35, "vol": 0.8},
	"spell":       {"tipo": "sine",   "f0": 330.0,  "f1": 990.0,  "dur": 0.30, "vol": 0.5},
	"heal":        {"tipo": "sine",   "f0": 523.0,  "f1": 784.0,  "dur": 0.40, "vol": 0.5},
	"level_up":    {"tipo": "sine",   "f0": 523.0,  "f1": 1046.0, "dur": 0.50, "vol": 0.6},
	"potion":      {"tipo": "sine",   "f0": 660.0,  "f1": 440.0,  "dur": 0.20, "vol": 0.4},
	"domain":      {"tipo": "square", "f0": 110.0,  "f1": 440.0,  "dur": 0.80, "vol": 0.7},
	"ui":          {"tipo": "sine",   "f0": 880.0,  "f1": 880.0,  "dur": 0.06, "vol": 0.3},
	"error":       {"tipo": "square", "f0": 160.0,  "f1": 120.0,  "dur": 0.15, "vol": 0.4},
}

## Trilha: progressão original Lá menor – Fá maior – Dó maior – Sol maior.
## Cada acorde dura 2 s; as notas são frequências em Hz (nota MIDI -> Hz).
## Acorde = tríade; a melodia toca as notas do acorde em sequência.
const MUSIC_CHORDS := [
	[220.00, 261.63, 329.63],  ## Am: Lá, Dó, Mi
	[174.61, 220.00, 261.63],  ## F:  Fá, Lá, Dó
	[261.63, 329.63, 392.00],  ## C:  Dó, Mi, Sol
	[196.00, 246.94, 293.66],  ## G:  Sol, Si, Ré
]
const CHORD_SECONDS := 2.0
const MUSIC_VOLUME := 0.25  ## trilha mais baixa que os efeitos

var enabled: bool = false         ## DESLIGADO por padrão
var music_enabled: bool = false   ## DESLIGADO por padrão
var volume: float = 0.7           ## 0.0 a 1.0 (só vale quando ligado)
var _sfx_player: AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _music_playback: AudioStreamGeneratorPlayback
var _music_time: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.stream = _make_generator()
	_sfx_player.bus = "Master"
	add_child(_sfx_player)
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = _make_generator()
	_music_player.volume_db = linear_to_db(MUSIC_VOLUME * volume)
	add_child(_music_player)


func _make_generator() -> AudioStreamGenerator:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = SAMPLE_RATE
	gen.buffer_length = 0.5
	return gen


## Liga/desliga o som. Desligar também para a trilha.
func set_enabled(on: bool) -> void:
	enabled = on
	if not enabled:
		stop_music()


func toggle() -> bool:
	set_enabled(not enabled)
	return enabled


func set_volume(v: float) -> void:
	volume = clampf(v, 0.0, 1.0)
	if _music_player != null:
		_music_player.volume_db = linear_to_db(MUSIC_VOLUME * volume)


func is_on() -> bool:
	return enabled


## Frequência (Hz) de uma nota MIDI. Lá 4 (MIDI 69) = 440 Hz.
static func note_freq(midi_note: int) -> float:
	return 440.0 * pow(2.0, float(midi_note - 69) / 12.0)


## Envelope simples: sobe rápido, desce até zero no fim do som.
## t vai de 0.0 (início) a 1.0 (fim). Devolve 0.0 a 1.0.
static func envelope(t: float) -> float:
	if t < 0.05:
		return t / 0.05
	return 1.0 - (t - 0.05) / 0.95


## Gera as amostras de um efeito e devolve um AudioStreamWAV pronto.
## Puro (sem tocar nada): dá para testar sem ouvir.
static func render_sfx(name: String, vol: float = 1.0) -> AudioStreamWAV:
	var spec: Dictionary = SFX.get(name, SFX["hit"])
	var frames: int = int(SAMPLE_RATE * float(spec.dur))
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var phase: float = 0.0
	for i in range(frames):
		var t: float = float(i) / float(frames)
		var freq: float = lerpf(float(spec.f0), float(spec.f1), t)
		phase += TAU * freq / SAMPLE_RATE
		var sample: float = 0.0
		match String(spec.tipo):
			"noise":
				sample = rng.randf_range(-1.0, 1.0)
			"square":
				sample = 1.0 if sin(phase) >= 0.0 else -1.0
			_:
				sample = sin(phase)
		sample *= envelope(t) * float(spec.vol) * vol
		var v: int = int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


## Toca um efeito. Não faz nada se o som estiver desligado.
func play_sfx(sfx_name: String) -> bool:
	if not enabled or _sfx_player == null:
		return false
	if not SFX.has(sfx_name):
		return false
	_sfx_player.stream = render_sfx(sfx_name, volume)
	_sfx_player.play()
	return true


## Começa a trilha. Não faz nada se som ou música estiverem desligados.
func start_music() -> bool:
	if not enabled or not music_enabled or _music_player == null:
		return false
	_music_time = 0.0
	_music_playback = _music_player.get_stream_playback() as AudioStreamGeneratorPlayback
	_music_player.play()
	return true


func stop_music() -> void:
	if _music_player != null:
		_music_player.stop()
	_music_playback = null


func set_music_enabled(on: bool) -> void:
	music_enabled = on
	if on:
		start_music()
	else:
		stop_music()


## Nota da trilha no instante t (segundos): arpejo do acorde atual.
static func music_note_at(t: float) -> float:
	var chord_index: int = int(t / CHORD_SECONDS) % MUSIC_CHORDS.size()
	var chord: Array = MUSIC_CHORDS[chord_index]
	var step: int = int(fmod(t, CHORD_SECONDS) / (CHORD_SECONDS / 3.0))
	return float(chord[mini(step, chord.size() - 1)])


func _process(_delta: float) -> void:
	if _music_playback == null or not enabled or not music_enabled:
		return
	var frames: int = _music_playback.get_frames_available()
	if frames <= 0:
		return
	var phase: float = 0.0
	for i in range(mini(frames, MIX_BUFFER)):
		var freq: float = music_note_at(_music_time)
		phase += TAU * freq / SAMPLE_RATE
		var sample: float = sin(phase) * MUSIC_VOLUME * volume * 0.5
		_music_playback.push_frame(Vector2(sample, sample))
		_music_time += 1.0 / SAMPLE_RATE
