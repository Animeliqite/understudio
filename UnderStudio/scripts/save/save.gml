#macro SAVE_SETTINGS_FILE "settings.ini"

/// @description Initializes flag structs, save slot tracking, and default settings.
function save_init() {
	global.saveSlot = 0;
	global.playTimeSeconds = 0;

	global.storyFlags = {};
	global.miscFlags = {};
	global.tempFlags = {};

	settings_load();
}

/// @description Returns the folder path for a given save slot index.
/// @param {Real} _slot Save slot index (0, 1, 2, ...).
/// @returns {String} Relative directory path with trailing slash.
function save_get_slot_dir(_slot) {
	return $"slot{_slot}/";
}

/// @description Checks whether a save slot contains both player.sav and flags.sav.
/// @param {Real} _slot Save slot index.
/// @returns {Bool} True if the slot is valid and loadable.
function save_slot_exists(_slot) {
	var _dir = save_get_slot_dir(_slot);
	return file_exists(_dir + "player.sav") && file_exists(_dir + "flags.sav");
}

/// @description Returns a sorted array of all existing valid save slot indices.
/// @returns {Array<Real>} Array of slot numbers found on disk.
function save_list_slots() {
	var _slots = [];
	var _entry = file_find_first("slot*", fa_directory);

	while (_entry != "") {
		if (directory_exists(_entry) && string_copy(_entry, 1, 4) == "slot") {
			var _num_str = string_delete(_entry, 1, 4);
			if (string_length(_num_str) > 0 && string_digits(_num_str) == _num_str) {
				var _slot_index = real(_num_str);
				if (save_slot_exists(_slot_index)) {
					array_push(_slots, _slot_index);
				}
			}
		}
		_entry = file_find_next();
	}
	file_find_close();

	array_sort(_slots, function(_a, _b) {
		return _a - _b;
	});

	return _slots;
}

/// @description Copies all fields from source struct into target struct without removing extra target keys.
/// @param {Struct} _target Struct receiving values (keeps defaults for missing keys).
/// @param {Struct} _source Struct loaded from JSON.
function _struct_merge(_target, _source) {
	var _keys = struct_get_names(_source);
	for (var _i = 0; _i < array_length(_keys); _i++) {
		var _key = _keys[_i];
		_target[$_key] = _source[$ _key];
	}
}

/// @description Writes a struct to a plain JSON file.
/// @param {String} _path Destination file path.
/// @param {Struct} _data Struct to serialize.
function _save_write_json(_path, _data) {
	var _file = file_text_open_write(_path);
	file_text_write_string(_file, json_stringify(_data, true));
	file_text_close(_file);
}

/// @description Reads and parses a plain JSON file into a struct.
/// @param {String} _path Source file path.
/// @returns {Struct|Undefined} Parsed struct, or undefined if the file does not exist.
function _save_read_json(_path) {
	if (!file_exists(_path)) {
		return undefined;
	}

	var _raw = "";
	var _file = file_text_open_read(_path);
	while (!file_text_eof(_file)) {
		_raw += file_text_read_string(_file);
		if (!file_text_eof(_file)) {
			file_text_readln(_file);
			_raw += "\n";
		}
	}
	file_text_close(_file);

	if (string_length(_raw) == 0) {
		return undefined;
	}

	return json_parse(_raw);
}

/// @description Converts global.playerInventory ds_list into a plain array for JSON serialization.
/// @returns {Array} Inventory item array.
function _save_serialize_inventory() {
	var _items = [];
	var _count = ds_list_size(global.playerInventory);
	for (var _i = 0; _i < _count; _i++) {
		array_push(_items, global.playerInventory[| _i]);
	}
	return _items;
}

/// @description Replaces global.playerInventory contents with items from an array.
/// @param {Array} _items Array of inventory entries loaded from JSON.
function _save_deserialize_inventory(_items) {
	ds_list_clear(global.playerInventory);
	for (var _i = 0; _i < array_length(_items); _i++) {
		ds_list_add(global.playerInventory, _items[_i]);
	}
}

/// @description Saves player stats and story/misc flags into slot<N>/player.sav and slot<N>/flags.sav.
/// @param {Real} [_slot] Target save slot index; defaults to global.saveSlot.
function save_game(_slot = global.saveSlot) {
	var _dir = save_get_slot_dir(_slot);
	if (!directory_exists(_dir)) {
		directory_create(_dir);
	}

	global.saveSlot = _slot;

	var _player_data = {
		name: global.playerName,
		hpCurr: global.playerHP._curr,
		hpMax: global.playerHP._max,
		lv: global.playerLV,
		exp: global.playerEXP,
		nextExp: global.playerNEXT,
		at: global.playerAT,
		df: global.playerDF,
		gold: global.playerGold,
		weapon: global.playerWeapon,
		armor: global.playerArmor,
		atWeapon: global.playerATWeapon,
		dfArmor: global.playerDFArmor,
		inventory: _save_serialize_inventory(),
		roomName: room_get_name(room),
		playerX: instance_exists(obj_player) ? obj_player.x : 0,
		playerY: instance_exists(obj_player) ? obj_player.y : 0,
		playTimeSeconds: global.playTimeSeconds
	};

	var _flags_data = {
		storyFlags: global.storyFlags,
		miscFlags: global.miscFlags
	};

	_save_write_json(_dir + "player.sav", _player_data);
	_save_write_json(_dir + "flags.sav", _flags_data);
}

/// @description Loads player stats and flags from the given slot, resetting global.tempFlags.
/// @param {Real} [_slot] Source save slot index; defaults to global.saveSlot.
/// @returns {Bool} True if the slot was loaded successfully.
function load_game(_slot = global.saveSlot) {
	if (!save_slot_exists(_slot)) {
		return false;
	}

	var _dir = save_get_slot_dir(_slot);
	var _player_data = _save_read_json(_dir + "player.sav");
	var _flags_data = _save_read_json(_dir + "flags.sav");

	if (!is_struct(_player_data) || !is_struct(_flags_data)) {
		return false;
	}

	global.saveSlot = _slot;

	if (struct_exists(_player_data, "name")) global.playerName = _player_data.name;
	if (struct_exists(_player_data, "hpCurr")) global.playerHP._curr = _player_data.hpCurr;
	if (struct_exists(_player_data, "hpMax")) global.playerHP._max = _player_data.hpMax;
	if (struct_exists(_player_data, "lv")) global.playerLV = _player_data.lv;
	if (struct_exists(_player_data, "exp")) global.playerEXP = _player_data.exp;
	if (struct_exists(_player_data, "at")) global.playerAT = _player_data.at;
	if (struct_exists(_player_data, "df")) global.playerDF = _player_data.df;
	if (struct_exists(_player_data, "gold")) global.playerGold = _player_data.gold;
	if (struct_exists(_player_data, "weapon")) global.playerWeapon = _player_data.weapon;
	if (struct_exists(_player_data, "armor")) global.playerArmor = _player_data.armor;
	if (struct_exists(_player_data, "atWeapon")) global.playerATWeapon = _player_data.atWeapon;
	if (struct_exists(_player_data, "dfArmor")) global.playerDFArmor = _player_data.dfArmor;
	if (struct_exists(_player_data, "inventory")) _save_deserialize_inventory(_player_data.inventory);
	if (struct_exists(_player_data, "playTimeSeconds")) global.playTimeSeconds = _player_data.playTimeSeconds;

	global.playerNEXT = player_get_next_exp();

	if (struct_exists(_flags_data, "storyFlags") && is_struct(_flags_data.storyFlags)) {
		_struct_merge(global.storyFlags, _flags_data.storyFlags);
	}
	if (struct_exists(_flags_data, "miscFlags") && is_struct(_flags_data.miscFlags)) {
		_struct_merge(global.miscFlags, _flags_data.miscFlags);
	}

	global.tempFlags = {};

	if (struct_exists(_player_data, "roomName")) {
		var _target_room = asset_get_index(_player_data.roomName);
		if (room_exists(_target_room)) {
			room_goto(_target_room);
		}
	}

	return true;
}

/// @description Reads lightweight header info for displaying a save slot in menus.
/// @param {Real} _slot Save slot index.
/// @returns {Struct|Undefined} Summary struct (name, lv, roomName, playTimeSeconds) or undefined.
function save_get_slot_info(_slot) {
	var _dir = save_get_slot_dir(_slot);
	var _player_data = _save_read_json(_dir + "player.sav");
	if (!is_struct(_player_data)) {
		return undefined;
	}

	return {
		slot: _slot,
		name: struct_exists(_player_data, "name") ? _player_data.name : "EMPTY",
		lv: struct_exists(_player_data, "lv") ? _player_data.lv : 1,
		roomName: struct_exists(_player_data, "roomName") ? _player_data.roomName : "",
		playTimeSeconds: struct_exists(_player_data, "playTimeSeconds") ? _player_data.playTimeSeconds : 0
	};
}

/// @description Formats seconds as H:MM:SS for save menu display.
/// @param {Real} _total_seconds Total elapsed seconds.
/// @returns {String} Formatted time string.
function save_format_time(_total_seconds) {
	var _secs = floor(max(0, _total_seconds));
	var _hours = _secs div 3600;
	var _mins = (_secs mod 3600) div 60;
	var _rem_secs = _secs mod 60;
	var _min_str = (_mins < 10) ? $"0{_mins}" : string(_mins);
	var _sec_str = (_rem_secs < 10) ? $"0{_rem_secs}" : string(_rem_secs);
	return $"{_hours}:{_min_str}:{_sec_str}";
}

/// @description Writes global.gameSettings and input bindings to settings.ini.
function settings_save() {
	ini_open(SAVE_SETTINGS_FILE);
	ini_write_string("general", "languageKey", global.gameSettings.languageKey);
	ini_write_real("general", "language", global.gameSettings.language);
	ini_write_real("general", "border", global.gameSettings.border ? 1 : 0);
	ini_write_real("general", "borderFullscreenOnly", global.gameSettings.borderFullscreenOnly ? 1 : 0);

	for (var _i = 0; _i < array_length(global.inputActionNames); _i++) {
		var _action = global.inputActionNames[_i];
		var _binding = global.inputBindings[$ _action];
		ini_write_real("controls", $"{_action}_primary", _binding.primary);
		ini_write_real("controls", $"{_action}_secondary", _binding.secondary);
	}
	ini_close();
}

/// @description Loads global.gameSettings and input bindings from settings.ini, keeping defaults for missing keys.
function settings_load() {
	if (!file_exists(SAVE_SETTINGS_FILE)) {
		settings_save();
		return;
	}

	ini_open(SAVE_SETTINGS_FILE);
	global.gameSettings.languageKey = ini_read_string("general", "languageKey", global.gameSettings.languageKey);
	global.gameSettings.language = ini_read_real("general", "language", global.gameSettings.language);
	global.gameSettings.border = bool(ini_read_real("general", "border", global.gameSettings.border ? 1 : 0));
	global.gameSettings.borderFullscreenOnly = bool(ini_read_real("general", "borderFullscreenOnly", global.gameSettings.borderFullscreenOnly ? 1 : 0));
	global.border = global.gameSettings.border;
	global.borderFullscreenOnly = global.gameSettings.borderFullscreenOnly;

	for (var _i = 0; _i < array_length(global.inputActionNames); _i++) {
		var _action = global.inputActionNames[_i];
		var _binding = global.inputBindings[$ _action];
		_binding.primary = ini_read_real("controls", $"{_action}_primary", _binding.primary);
		_binding.secondary = ini_read_real("controls", $"{_action}_secondary", _binding.secondary);
	}
	ini_close();
}