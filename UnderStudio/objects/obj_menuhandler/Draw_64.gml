/// @description Draw Menu Screen

var _w = display_get_gui_width();
var _h = display_get_gui_height();

var _draw_args = {
	halign: fa_left,
	valign: fa_top,
	size: 1,
	visible: 999,
	font: fnt_main,
	alpha: 1,
	color: c_white,
	effect: "none",
	letter_width: -1,
	letter_height: -1,
	letter_spacing: 0,
	line_spacing: 1,
	line_break: -1
};

switch (state) {
	case 0:
		if (hasSave && is_struct(saveInfo)) {
			var _name = saveInfo.name;
			var _lv_text = $"{dx_getdef("ui_owmenu", "stat_lv")} {saveInfo.lv}";
			var _total_seconds = saveInfo.playTimeSeconds;
			var _minutes = floor(_total_seconds / 60);
			var _seconds = floor(_total_seconds mod 60);
			var _seconds_str = (_seconds < 10) ? $"0{_seconds}" : string(_seconds);
			var _time_text = $"{_minutes}:{_seconds_str}";

			var _prev_font = draw_get_font();
			draw_set_font(fnt_main);
			var _name_size = string_width(string_copy(_name, 1, 6));
			var _lv_size = string_width(_lv_text);
			var _time_size = string_width(_time_text);
			draw_set_font(_prev_font);

			var _name_pos = 140;
			var _time_pos = 500;
			var _lv_pos = round((320 + (_name_size * 0.5)) - (_time_size * 0.5) - (_lv_size * 0.5));

			_draw_args.color = c_white;
			draw_text_extended(_name_pos, 120, _name, _draw_args);
			draw_text_extended(_lv_pos, 120, _lv_text, _draw_args);
			draw_text_extended(_time_pos - _time_size, 120, _time_text, _draw_args);
			draw_text_extended(_name_pos, 160, saveInfo.roomName, _draw_args);

			_draw_args.color = (selection == 0) ? c_yellow : c_white;
			draw_text_extended(170, 220, dx_getdef("ui_menu", "choice_continue"), _draw_args);

			_draw_args.color = (selection == 1) ? c_yellow : c_white;
			draw_text_extended(390, 220, dx_getdef("ui_menu", "choice_reset"), _draw_args);

			_draw_args.halign = fa_center;
			_draw_args.color = (selection == 2) ? c_yellow : c_white;
			draw_text_extended(320, 270, dx_getdef("ui_menu", "choice_settings"), _draw_args);
			_draw_args.halign = fa_left;
		}
		else {
			_draw_args.color = c_silver;
			draw_text_extended(170, 41, dx_getdef("ui_menu", "msg_title"), _draw_args);
			draw_text_extended(170, 102, dx_getdef("ui_menu", "msg_confirm"), _draw_args);
			draw_text_extended(170, 137, dx_getdef("ui_menu", "msg_cancel"), _draw_args);
			draw_text_extended(170, 172, dx_getdef("ui_menu", "msg_menu"), _draw_args);
			draw_text_extended(170, 207, dx_getdef("ui_menu", "msg_fullscreen"), _draw_args);
			draw_text_extended(170, 242, dx_getdef("ui_menu", "msg_quit"), _draw_args);
			draw_text_extended(170, 277, dx_getdef("ui_menu", "msg_hp"), _draw_args);

			_draw_args.color = (selection == 0) ? c_yellow : c_white;
			draw_text_extended(170, 345, dx_getdef("ui_menu", "choice_begin"), _draw_args);

			_draw_args.color = (selection == 1) ? c_yellow : c_white;
			draw_text_extended(170, 385, dx_getdef("ui_menu", "choice_settings"), _draw_args);
		}
		
		// Footer
		_draw_args.font = fnt_crypt;
		_draw_args.color = c_gray;
		_draw_args.size = 0.5;
		_draw_args.halign = fa_center;
		_draw_args.valign = fa_top;
		draw_text_extended(320, 464, MENU_FOOTER_TEXT, _draw_args);
		break;

	case 1:
		_draw_args.halign = fa_center;
		draw_text_extended(320, 60, namingHeader, _draw_args);

		_draw_args.halign = fa_left;
		draw_text_extended(280, 100, namingName, _draw_args);

		var _char_length = string_length(namingLetters);
		for (var _i = 0; _i < _char_length; _i++) {
			var _col = _i mod namingRows;
			var _row = _i div namingRows;
			var _upper_x = 120 + (64 * _col) + random_range(-0.5, 0.5);
			var _upper_y = 150 + (28 * _row) + random_range(-0.5, 0.5);
			var _lower_x = 120 + (64 * _col) + random_range(-0.5, 0.5);
			var _lower_y = 270 + (28 * _row) + random_range(-0.5, 0.5);

			_draw_args.color = (subState == 0 && selection == _i) ? c_yellow : c_white;
			draw_text_extended(_upper_x, _upper_y, string_upper(string_char_at(namingLetters, _i + 1)), _draw_args);

			_draw_args.color = (subState == 1 && selection == _i + _char_length) ? c_yellow : c_white;
			draw_text_extended(_lower_x, _lower_y, string_lower(string_char_at(namingLetters, _i + 1)), _draw_args);
		}

		_draw_args.color = (subState == 2 && selection == 0) ? c_yellow : c_white;
		draw_text_extended(120, 400, namingOptions[0], _draw_args);

		_draw_args.color = (subState == 2 && selection == 1) ? c_yellow : c_white;
		draw_text_extended(240, 400, namingOptions[1], _draw_args);

		_draw_args.color = (subState == 2 && selection == 2) ? c_yellow : c_white;
		draw_text_extended(440, 400, namingOptions[2], _draw_args);
		break;

	case 2:
	case 3:
		if (state == 2) {
			_draw_args.halign = fa_center;
			draw_text_extended(320, 60, namingHeaderConfirm, _draw_args);

			_draw_args.halign = fa_left;
			_draw_args.color = (selection == 0) ? c_yellow : c_white;
			draw_text_extended(146, 400, namingOptionsConfirm[0], _draw_args);

			_draw_args.color = (selection == 1) ? c_yellow : c_white;
			draw_text_extended(460, 400, namingOptionsConfirm[1], _draw_args);
		}

		draw_ftext(
			280 + namingNameXOffset + random(1),
			100 + namingNameYOffset + random(1),
			namingName,
			fnt_main,
			c_white,
			1,
			1 + namingNameScale,
			1 + namingNameScale,
			-random(2)
		);
		break;
}