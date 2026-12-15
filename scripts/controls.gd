extends RefCounted


static func bind(action: String, keys: Array, buttons: Array, axes: Array = []) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.38)
	for code in keys:
		var e = InputEventKey.new()
		e.physical_keycode = code
		InputMap.action_add_event(action, e)
	for code in buttons:
		var e = InputEventJoypadButton.new()
		e.button_index = code
		InputMap.action_add_event(action, e)
	for pair in axes:
		var e = InputEventJoypadMotion.new()
		e.axis = pair[0]
		e.axis_value = pair[1]
		InputMap.action_add_event(action, e)


static func setup() -> void:
	# D-pad cima/baixo = pocoes (hp/ea), NAO movimento: "up"/"down" perderam
	# JOY_BUTTON_DPAD_UP/DOWN para nao andar e beber pocao ao mesmo tempo.
	# No menu, o D-pad precisa continuar navegando: handle_menu() em arena.gd
	# deve tratar "hp" como cima e "ea" como baixo (trabalho do dono da arena).
	# No menu nao ha risco de beber pocao: _physics_process retorna depois de
	# handle_menu(), antes dos testes de "hp"/"ea".
	bind("left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], [[JOY_AXIS_LEFT_X, -1.0]])
	bind("right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], [[JOY_AXIS_LEFT_X, 1.0]])
	bind("up", [KEY_W, KEY_UP], [], [[JOY_AXIS_LEFT_Y, -1.0]])
	bind("down", [KEY_S, KEY_DOWN], [], [[JOY_AXIS_LEFT_Y, 1.0]])
	bind("attack", [KEY_J, KEY_SPACE], [JOY_BUTTON_A])
	bind("heavy", [KEY_K], [JOY_BUTTON_X])
	bind("dash", [KEY_L], [JOY_BUTTON_B])
	bind("interact", [KEY_E], [JOY_BUTTON_Y])
	bind("hp", [], [JOY_BUTTON_DPAD_UP])
	bind("ea", [], [JOY_BUTTON_DPAD_DOWN])
	bind("spell_1", [KEY_1], [JOY_BUTTON_LEFT_SHOULDER])
	bind("spell_2", [KEY_2], [JOY_BUTTON_RIGHT_SHOULDER])
	# L2/R2 NAO sao botoes no Godot 4 (nao existe JOY_BUTTON_*_TRIGGER):
	# sao os eixos analogicos JOY_AXIS_TRIGGER_LEFT/RIGHT, de 0 a 1.
	# O 1.0 aqui e a direcao do eixo; o limiar real e o deadzone 0.38
	# do bind() (InputMap.add_action), igual ao analogico esquerdo.
	bind("spell_3", [KEY_3], [], [[JOY_AXIS_TRIGGER_LEFT, 1.0]])
	bind("spell_4", [KEY_4], [], [[JOY_AXIS_TRIGGER_RIGHT, 1.0]])
	# Legado 0.0.3 (NAO remover): "divergent" (tecla 3 / analogico direito
	# para a esquerda) e "reinforce" (tecla 4 / analogico direito para a
	# direita) continuam valendo, e o combate antigo da 0.0.3 segue igual.
	# ATENCAO — risco de duplo lancamento: tecla 3 tambem dispara "spell_3"
	# (slot 2 = Tecnica Reversa, cura) e tecla 4 tambem dispara "spell_4"
	# (slot 3 = Ataque a Alma). Ou seja, apertar tecla 3 com os dois blocos
	# ativos lanca DOIS feiticos diferentes ao mesmo tempo (Punho Divergente
	# pelo caminho antigo + Tecnica Reversa pelo novo). O dono da arena
	# precisa tornar os dois caminhos exclusivos (remover os blocos antigos
	# de divergent/reinforce ou encadear com elif) antes de ligar os
	# atalhos novos — ver relatorio da integracao.
	bind("divergent", [KEY_3], [], [[JOY_AXIS_RIGHT_X, -1.0]])
	bind("reinforce", [KEY_4], [], [[JOY_AXIS_RIGHT_X, 1.0]])
	bind("menu", [KEY_ESCAPE], [JOY_BUTTON_START])
	bind("save", [KEY_F5], [JOY_BUTTON_BACK])
