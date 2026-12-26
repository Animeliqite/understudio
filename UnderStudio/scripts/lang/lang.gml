/// @description Parses and returns available languages from the langs configuration file.
/// @param {Bool} [_force_reload] Whether to force a reload from disk.
/// @returns {Struct} Map of available language configuration structs.
function lang_get_available_langs(_force_reload = false) {
	if (!_force_reload
	&& is_struct(global.availableLangs)
	&& is_array(global.availableLangKeys)
	&& array_length(global.availableLangKeys) > 0) {
		return global.availableLangs;
	}

	var _langs_raw = "";
	var _lang_file = LANGS_PATH;

	if (file_exists(_lang_file)) {
		var _file = file_text_open_read(_lang_file);
		while (!file_text_eof(_file)) {
			_langs_raw += file_text_read_string(_file);
			if (!file_text_eof(_file)) {
				file_text_readln(_file);
				_langs_raw += "\n";
			}
		}
		file_text_close(_file);
	}

	var _parsed_langs = {};
	if (string_length(_langs_raw) > 0) {
		var _json = json_parse(_langs_raw);
		if (is_struct(_json)) {
			_parsed_langs = _json;
		}
	}

	var _normalized_langs = {};
	var _normalized_keys = [];
	var _normalized_entries = [];
	var _lang_names = struct_get_names(_parsed_langs);

	for (var _i = 0; _i < array_length(_lang_names); _i++) {
		var _key = _lang_names[_i];
		var _lang_data = _parsed_langs[$ _key];
		if (!is_struct(_lang_data)) continue;

		var _dxt = struct_exists(_lang_data, "dxt") ? string(_lang_data[$ "dxt"]) : "";
		if (string_length(_dxt) <= 0) continue;

		var _entry = {
			key: _key,
			dxt: _dxt,
			name: struct_exists(_lang_data, "name") ? string(_lang_data[$ "name"]) : _key,
			order: struct_exists(_lang_data, "order") ? floor(_lang_data[$ "order"]) : _i
		};

		array_push(_normalized_entries, _entry);
	}

	if (array_length(_normalized_entries) <= 0) {
		_normalized_langs = {
			en: { key: "en", dxt: "loc_en.dxt", name: "English", order: 0 }
		};
		_normalized_keys = ["en"];
	}
	else {
		array_sort(_normalized_entries, function(_entry_a, _entry_b) {
			if (_entry_a.order != _entry_b.order) {
				return _entry_a.order - _entry_b.order;
			}
			if (_entry_a.key < _entry_b.key) return -1;
			if (_entry_a.key > _entry_b.key) return 1;
			return 0;
		});

		for (var _entry_index = 0; _entry_index < array_length(_normalized_entries); _entry_index++) {
			var _sorted_entry = _normalized_entries[_entry_index];
			var _sorted_key = string(_sorted_entry.key);
			_normalized_langs[$ _sorted_key] = _sorted_entry;
			array_push(_normalized_keys, _sorted_key);
		}
	}

	global.availableLangs = _normalized_langs;
	global.availableLangKeys = _normalized_keys;

	return global.availableLangs;
}

/// @description Loads the language at the given index or key code, updating Diannex translations and localized assets.
/// @param {Real|String} [_val] The language index or string identifier.
function lang_load(_val = 0) {
	try {
		var _langs = lang_get_available_langs();
		var _lang_keys = global.availableLangKeys;

		var _lang_index = 0;
		if (is_string(_val)) {
			var _target_key = string(_val);
			for (var _i = 0; _i < array_length(_lang_keys); _i++) {
				if (_lang_keys[_i] == _target_key) {
					_lang_index = _i;
					break;
				}
			}
		}
		else {
			_lang_index = floor(_val);
		}
		_lang_index = clamp(_lang_index, 0, array_length(_lang_keys) - 1);

		var _lang_key = _lang_keys[_lang_index];
		var _lang_entry = _langs[$ _lang_key];

		var _dxt_path = string(_lang_entry.dxt);
		if (string_pos("/", _dxt_path) <= 0) {
			_dxt_path = DIANNEX_LOCALIZATION_PATH + _dxt_path;
		}

		show_debug_message($"DXB text count: {array_length(global.dxData.text)} | Loading: {_dxt_path}");
		global.dxData.loadBinaryTranslationFile(_dxt_path);
		lang_load_localized_sprites(_lang_key);
		lang_load_localized_fonts(_lang_key);

		if (is_struct(global.gameSettings)) {
			global.gameSettings.language = _lang_index;
			global.gameSettings.languageKey = _lang_key;
		}

		global.languageLoadedOnce = true;
	}
	catch (_exception) {
		var _exception_msg = string(_exception);
		if (is_struct(_exception) && struct_exists(_exception, "message")) {
			_exception_msg = string(_exception.message);
		}
		show_error("Could not load the language: " + string(_val) + "\nMore info: " + _exception_msg, false);
	}
}

/// @description Frees all dynamically loaded localized sprites from memory and clears the cache struct.
function lang_clear_localized_sprites() {
	var _keys = struct_get_names(global.localizedSprites);
	for (var _i = 0; _i < array_length(_keys); _i++) {
		var _key = _keys[_i];
		var _spr = global.localizedSprites[$ _key];
		if (!is_undefined(_spr) && sprite_exists(_spr)) {
			sprite_delete(_spr);
		}
	}

	global.localizedSprites = {};
}

/// @description Scans the sprites language directory, parses optional .ini metadata, and loads localized sprites.
/// @param {String} _lang_code The language directory name to load from.
function lang_load_localized_sprites(_lang_code) {
	lang_clear_localized_sprites();

	var _folder = SPRITES_PATH + _lang_code;
	var _mask = fa_archive | fa_readonly | fa_hidden | fa_sysfile;
	var _file = file_find_first(_folder + "/*.png", _mask);
	if (_file == "") _file = file_find_first(_folder + "/*.png", fa_archive);
	if (_file == "") _file = file_find_first(_folder + "/*.png", fa_readonly);
	if (_file == "") _file = file_find_first(_folder + "/*.png", 0);

	while (_file != "") {
		var _file_path = _file;
		if (!file_exists(_file_path)) {
			_file_path = _folder + "/" + _file;
		}

		var _filename = filename_name(_file_path);
		var _base_name = filename_change_ext(_filename, "");
		var _key_name = _base_name;
		var _imgnumb = 1;
		var _xorig = 0;
		var _yorig = 0;
		var _removeback = false;
		var _smooth = false;

		var _ini_path = _folder + "/" + _base_name + ".ini";
		if (file_exists(_ini_path)) {
			ini_open(_ini_path);
			_key_name = ini_read_string("sprite", "key", _base_name);
			if (string_length(_key_name) <= 0) _key_name = _base_name;
			_imgnumb = max(1, round(ini_read_real("sprite", "imgnumb", ini_read_real("sprite", "image_number", 1))));
			_xorig = round(ini_read_real("sprite", "xorig", ini_read_real("sprite", "xorigin", 0)));
			_yorig = round(ini_read_real("sprite", "yorig", ini_read_real("sprite", "yorigin", 0)));
			_removeback = ini_read_real("sprite", "removeback", 0) > 0;
			_smooth = ini_read_real("sprite", "smooth", 0) > 0;
			ini_close();
		}

		var _sprite = sprite_add(_file_path, _imgnumb, _removeback, _smooth, _xorig, _yorig);
		if (_sprite != -1) {
			var _old_sprite = global.localizedSprites[$ _key_name];
			if (!is_undefined(_old_sprite) && sprite_exists(_old_sprite)) {
				sprite_delete(_old_sprite);
			}
			global.localizedSprites[$ _key_name] = _sprite;
		}

		_file = file_find_next();
	}
	file_find_close();
}

/// @description Retrieves a loaded localized sprite by its key, falling back to a default sprite asset.
/// @param {String} _key The lookup key identifier for the sprite.
/// @param {Asset.GMSprite|Real} [_default] Fallback sprite asset if not found.
/// @returns {Asset.GMSprite|Real} The loaded sprite asset or fallback.
function lang_getspr(_key, _default = -1) {
	var _sprite = global.localizedSprites[$ _key];
	if (is_undefined(_sprite) || !sprite_exists(_sprite)) return _default;

	return _sprite;
}

/// @description Returns the currently active language code identifier.
/// @returns {String} The ISO/short language key code.
function lang_getcurr() {
	var _langs = lang_get_available_langs();
	var _lang_keys = global.availableLangKeys;

	if (is_struct(global.gameSettings) && struct_exists(global.gameSettings, "languageKey")) {
		var _lang_key = string(global.gameSettings.languageKey);
		if (struct_exists(_langs, _lang_key)) {
			return _lang_key;
		}
	}

	var _lang_index = 0;
	if (is_struct(global.gameSettings) && struct_exists(global.gameSettings, "language")) {
		_lang_index = floor(global.gameSettings.language);
	}
	_lang_index = clamp(_lang_index, 0, array_length(_lang_keys) - 1);

	var _fallback_key = _lang_keys[_lang_index];
	if (!struct_exists(_langs, _fallback_key)) return "en";

	return _fallback_key;
}

/// @description Frees all dynamically loaded localized fonts from memory and clears the cache struct.
function lang_clear_localized_fonts() {
	var _keys = struct_get_names(global.localizedFonts);
	for (var _i = 0; _i < array_length(_keys); _i++) {
		var _key = _keys[_i];
		var _font = global.localizedFonts[$ _key];
		if (!is_undefined(_font) && font_exists(_font)) {
			font_delete(_font);
		}
	}

	global.localizedFonts = {};
}

/// @description Scans the fonts language directory, parses .ini configuration (including AA), and loads fonts.
/// @param {String} _lang_code The language directory name to load from.
function lang_load_localized_fonts(_lang_code) {
	lang_clear_localized_fonts();

	var _folder = FONTS_PATH + _lang_code;
	var _extensions = ["*.ttf", "*.otf"];

	for (var _ext_index = 0; _ext_index < array_length(_extensions); _ext_index++) {
		var _search_pattern = _folder + "/" + _extensions[_ext_index];
		var _mask = fa_archive | fa_readonly | fa_hidden | fa_sysfile;
		var _file = file_find_first(_search_pattern, _mask);
		if (_file == "") _file = file_find_first(_search_pattern, fa_archive);
		if (_file == "") _file = file_find_first(_search_pattern, 0);

		while (_file != "") {
			var _file_path = _file;
			if (!file_exists(_file_path)) {
				_file_path = _folder + "/" + _file;
			}

			var _filename = filename_name(_file_path);
			var _base_name = filename_change_ext(_filename, "");
			var _key_name = _base_name;
			var _size = 12;
			var _bold = false;
			var _italic = false;
			var _first_char = 32;
			var _last_char = 128;
			var _aa = true;

			var _ini_path = _folder + "/" + _base_name + ".ini";
			if (file_exists(_ini_path)) {
				ini_open(_ini_path);
				_key_name = ini_read_string("font", "key", _base_name);
				if (string_length(_key_name) <= 0) _key_name = _base_name;
				_size = ini_read_real("font", "size", 12);
				_bold = ini_read_real("font", "bold", 0) > 0;
				_italic = ini_read_real("font", "italic", 0) > 0;
				_first_char = ini_read_real("font", "first", 32);
				_last_char = ini_read_real("font", "last", 128);
				_aa = ini_read_real("font", "aa", 1) > 0;
				ini_close();
			}

			font_add_enable_aa(_aa);
			var _font = font_add(_file_path, _size, _bold, _italic, _first_char, _last_char);

			if (_font != -1) {
				var _old_font = global.localizedFonts[$ _key_name];
				if (!is_undefined(_old_font) && font_exists(_old_font)) {
					font_delete(_old_font);
				}
				global.localizedFonts[$ _key_name] = _font;
			}

			_file = file_find_next();
		}
		file_find_close();
	}

	font_add_enable_aa(true);
}

/// @description Retrieves a loaded localized font by its key, falling back to a default font asset.
/// @param {String} _key The lookup key identifier for the font.
/// @param {Asset.GMFont} [_default] Fallback font asset if not found.
/// @returns {Asset.GMFont} The loaded font handle or fallback asset.
function lang_getfnt(_key, _default = fnt_main) {
	var _font = global.localizedFonts[$ _key];
	if (is_undefined(_font) || !font_exists(_font)) return _default;

	return _font;
}