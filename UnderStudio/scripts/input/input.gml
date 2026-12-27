/// @description Initializes default input bindings and input state flags.
function input_init() {
	global.inputActionNames = ["confirm", "cancel", "menu", "up", "down", "left", "right"];
	global.inputBindings = {
		confirm: { primary: ord("Z"), secondary: vk_enter },
		cancel: { primary: ord("X"), secondary: vk_shift },
		menu: { primary: ord("C"), secondary: vk_control },
		up: { primary: vk_up, secondary: vk_nokey },
		down: { primary: vk_down, secondary: vk_nokey },
		left: { primary: vk_left, secondary: vk_nokey },
		right: { primary: vk_right, secondary: vk_nokey }
	};

	global.inputConfirm = false;
	global.inputConfirmPress = false;
	global.inputConfirmRelease = false;

	global.inputCancel = false;
	global.inputCancelPress = false;
	global.inputCancelRelease = false;

	global.inputMenu = false;
	global.inputMenuPress = false;
	global.inputMenuRelease = false;

	global.inputLeft = false;
	global.inputLeftPress = false;
	global.inputLeftRelease = false;

	global.inputRight = false;
	global.inputRightPress = false;
	global.inputRightRelease = false;

	global.inputUp = false;
	global.inputUpPress = false;
	global.inputUpRelease = false;

	global.inputDown = false;
	global.inputDownPress = false;
	global.inputDownRelease = false;
}

/// @description Checks whether either bound key for an input binding is held.
/// @param {Struct} _binding Struct containing primary and secondary keycodes.
/// @returns {Bool} True while held.
function input_check(_binding) {
	return (_binding.primary != vk_nokey && keyboard_check(_binding.primary))
		|| (_binding.secondary != vk_nokey && keyboard_check(_binding.secondary));
}

/// @description Checks whether either bound key for an input binding was pressed this frame.
/// @param {Struct} _binding Struct containing primary and secondary keycodes.
/// @returns {Bool} True on the frame pressed.
function input_check_pressed(_binding) {
	return (_binding.primary != vk_nokey && keyboard_check_pressed(_binding.primary))
		|| (_binding.secondary != vk_nokey && keyboard_check_pressed(_binding.secondary));
}

/// @description Checks whether either bound key for an input binding was released this frame.
/// @param {Struct} _binding Struct containing primary and secondary keycodes.
/// @returns {Bool} True on the frame released.
function input_check_released(_binding) {
	return (_binding.primary != vk_nokey && keyboard_check_released(_binding.primary))
		|| (_binding.secondary != vk_nokey && keyboard_check_released(_binding.secondary));
}

/// @description Polls all configured primary and secondary bindings and updates global input flags.
function input_update() {
	var _b = global.inputBindings;

	global.inputConfirm = input_check(_b.confirm);
	global.inputConfirmPress = input_check_pressed(_b.confirm);
	global.inputConfirmRelease = input_check_released(_b.confirm);

	global.inputCancel = input_check(_b.cancel);
	global.inputCancelPress = input_check_pressed(_b.cancel);
	global.inputCancelRelease = input_check_released(_b.cancel);

	global.inputMenu = input_check(_b.menu);
	global.inputMenuPress = input_check_pressed(_b.menu);
	global.inputMenuRelease = input_check_released(_b.menu);

	global.inputLeft = input_check(_b.left);
	global.inputLeftPress = input_check_pressed(_b.left);
	global.inputLeftRelease = input_check_released(_b.left);

	global.inputRight = input_check(_b.right);
	global.inputRightPress = input_check_pressed(_b.right);
	global.inputRightRelease = input_check_released(_b.right);

	global.inputUp = input_check(_b.up);
	global.inputUpPress = input_check_pressed(_b.up);
	global.inputUpRelease = input_check_released(_b.up);

	global.inputDown = input_check(_b.down);
	global.inputDownPress = input_check_pressed(_b.down);
	global.inputDownRelease = input_check_released(_b.down);
}

/// @description Converts a GameMaker virtual key or ASCII code into a readable label.
/// @param {Real} _key Virtual key constant or ASCII character code.
/// @returns {String} Display name for the key, or empty string for vk_nokey.
function input_get_key_name(_key) {
	if (_key == vk_nokey) return "";
	if (_key >= vk_f1 && _key <= vk_f12) return $"F{_key - vk_f1 + 1}";
	if (_key >= vk_numpad0 && _key <= vk_numpad9) return $"NUM{_key - vk_numpad0}";

	switch (_key) {
		case vk_enter: return "ENTER";
		case vk_shift: return "SHIFT";
		case vk_lshift: return "LSHIFT";
		case vk_rshift: return "RSHIFT";
		case vk_control: return "CTRL";
		case vk_lcontrol: return "LCTRL";
		case vk_rcontrol: return "RCTRL";
		case vk_alt: return "ALT";
		case vk_lalt: return "LALT";
		case vk_ralt: return "RALT";
		case vk_space: return "SPACE";
		case vk_escape: return "ESC";
		case vk_backspace: return "BACKSPACE";
		case vk_tab: return "TAB";
		case vk_up: return "UP";
		case vk_down: return "DOWN";
		case vk_left: return "LEFT";
		case vk_right: return "RIGHT";
		case vk_insert: return "INSERT";
		case vk_delete: return "DELETE";
		case vk_home: return "HOME";
		case vk_end: return "END";
		case vk_pageup: return "PGUP";
		case vk_pagedown: return "PGDN";
		case vk_pause: return "PAUSE";
		case vk_add: return "NUM+";
		case vk_subtract: return "NUM-";
		case vk_multiply: return "NUM*";
		case vk_divide: return "NUM/";
		case vk_decimal: return "NUM.";
	}

	if ((_key >= ord("A") && _key <= ord("Z")) || (_key >= ord("0") && _key <= ord("9"))) {
		return chr(_key);
	}

	return $"KEY{_key}";
}

/// @description Formats the localized display label for an action using its current bindings.
/// @param {String} _action_name Action key in global.inputBindings (e.g. "confirm").
/// @returns {String} Localized label such as "[Z]" or "[Z or ENTER]".
function input_get_label(_action_name) {
	var _binding = global.inputBindings[$ _action_name];
	var _primary_name = input_get_key_name(_binding.primary);
	var _secondary_name = (_binding.secondary != _binding.primary) ? input_get_key_name(_binding.secondary) : "";

	if (_primary_name != "" && _secondary_name != "") {
		return string_ext(dx_getdef("ui_global", "input_name_with_secondary"), [_primary_name, _secondary_name]);
	}
	if (_primary_name != "") {
		return string_ext(dx_getdef("ui_global", "input_name"), [_primary_name]);
	}
	if (_secondary_name != "") {
		return string_ext(dx_getdef("ui_global", "input_name"), [_secondary_name]);
	}

	return "";
}

/// @description Replaces all recognized [input:<action>] tags with localized binding labels.
/// @param {String} _text Source string containing optional [input:...] tags.
/// @returns {String} String with tags resolved.
function input_resolve_tags(_text) {
	var _prefix = "[input:";
	var _prefix_len = string_length(_prefix);
	var _search_pos = 1;

	while (_search_pos <= string_length(_text)) {
		var _start = string_pos_ext(_prefix, _text, _search_pos);
		if (_start == 0 || _start + _prefix_len > string_length(_text)) {
			break;
		}

		var _end = string_pos_ext("]", _text, _start + _prefix_len);
		if (_end == 0) {
			break;
		}

		var _action_name = string_lower(string_copy(_text, _start + _prefix_len, _end - (_start + _prefix_len)));
		if (struct_exists(global.inputBindings, _action_name)) {
			var _replacement = input_get_label(_action_name);
			var _tag_len = (_end - _start) + 1;
			_text = string_delete(_text, _start, _tag_len);
			_text = string_insert(_replacement, _text, _start);
			_search_pos = _start + string_length(_replacement);
		}
		else {
			_search_pos = _end + 1;
		}
	}

	return _text;
}