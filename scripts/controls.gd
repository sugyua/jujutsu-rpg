extends RefCounted

static func bind(action:String,keys:Array,buttons:Array,axes:Array=[]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action,0.38)
	for code in keys:
		var e=InputEventKey.new()
		e.physical_keycode=code
		InputMap.action_add_event(action,e)
	for code in buttons:
		var e=InputEventJoypadButton.new()
		e.button_index=code
		InputMap.action_add_event(action,e)
	for pair in axes:
		var e=InputEventJoypadMotion.new()
		e.axis=pair[0]
		e.axis_value=pair[1]
		InputMap.action_add_event(action,e)

static func setup() -> void:
	bind("left",[KEY_A,KEY_LEFT],[JOY_BUTTON_DPAD_LEFT],[[JOY_AXIS_LEFT_X,-1.0]])
	bind("right",[KEY_D,KEY_RIGHT],[JOY_BUTTON_DPAD_RIGHT],[[JOY_AXIS_LEFT_X,1.0]])
	bind("up",[KEY_W,KEY_UP],[JOY_BUTTON_DPAD_UP],[[JOY_AXIS_LEFT_Y,-1.0]])
	bind("down",[KEY_S,KEY_DOWN],[JOY_BUTTON_DPAD_DOWN],[[JOY_AXIS_LEFT_Y,1.0]])
	bind("attack",[KEY_J,KEY_SPACE],[JOY_BUTTON_A])
	bind("heavy",[KEY_K],[JOY_BUTTON_X])
	bind("dash",[KEY_L],[JOY_BUTTON_B])
	bind("interact",[KEY_E],[JOY_BUTTON_Y])
	bind("hp",[KEY_1],[JOY_BUTTON_LEFT_SHOULDER])
	bind("ea",[KEY_2],[JOY_BUTTON_RIGHT_SHOULDER])
	bind("divergent",[KEY_3],[],[[JOY_AXIS_RIGHT_X,-1.0]])
	bind("reinforce",[KEY_4],[],[[JOY_AXIS_RIGHT_X,1.0]])
	bind("menu",[KEY_ESCAPE],[JOY_BUTTON_START])
	bind("save",[KEY_F5],[JOY_BUTTON_BACK])
